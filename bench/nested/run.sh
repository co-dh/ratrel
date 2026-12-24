#!/usr/bin/env bash
# usage: run.sh BINARY WORDS NUMS OUT
# A nested list whose ends and items are coc columns, on two files: WORDS is a text, read as the bytes of
# each word and as the word lengths of each line, NUMS has numbers in lines. BINARY is a proved build of //bench/nested.
# Each cell is REPS runs in one process, and perf counts the runs alone. The cells go to OUT/cells.tsv, the tables to
# OUT/table.md. Run it on an idle machine; the CPUs are those of bench/engines/table.sh.
set -euo pipefail
bin=$1 words=$2 nums=$3 out=$4
reps=${REPS:-7} many=$(nproc --all)
die() { echo "run.sh: $*" >&2; exit 1; }
exec 9> /data/tmp/bench.lock
flock -n 9 || die "/data/tmp/bench.lock is held: a bench is running"
read -r load _ < /proc/loadavg
awk -v l="$load" 'BEGIN { exit !(l <= 2) }' || die "the load is $load, over 2: other programs would be in the times"
mkdir -p "$out"
cells=$out/cells.tsv
: > "$cells"
ctl=$out/perf.ctl ack=$out/perf.ack

cell() { # CPUS FILE KIND TASK THREADS
    rm -f "$ctl" "$ack"
    mkfifo -m 600 "$ctl" "$ack"
    perf stat -x, -o "$out/perf.out" -e cycles:u,cache-misses:u --delay=-1 --control="fifo:$ctl,$ack" -- \
        taskset -c "$1" prlimit --as=8589934592 "$bin" "${@:2:3}" "$reps" "$5" "$ctl" "$ack" > "$out/cell.out" 2> "$out/cell.err" || die "failed: $*: $(cat "$out/cell.err")"
    awk -F, -v reps="$reps" '
        $3 ~ /^cycles/ && $1 ~ /^[0-9]+$/ { c = $1 / reps; n++ }
        $3 ~ /^cache-misses/ && $1 ~ /^[0-9]+$/ { m = $1 / reps; n++ }
        END { if (n != 2) exit 1; printf "%.0f\t%.0f\t", c, m }' "$out/perf.out" >> "$cells" ||
        die "perf counted nothing: $(cat "$out/perf.out")"
    cat "$out/cell.out" >> "$cells"
}

for set in "$words words" "$words widths" "$nums nums"; do
    read -r file kind <<< "$set"
    for task in scan pick; do
        for t in "1 2" "8 0-7" "$many 0-$((many - 1))"; do
            read -r threads on <<< "$t"
            cell "$on" "$file" "$kind" "$task" "$threads"
        done
    done
done

# A cell: cycles misses kind task threads rows items ends-bytes items-bytes check ns..
awk -F'\t' -v many="$many" '
    function mid(i,    xs, n, j) { n = 0; for (j = 11; j <= NF; j++) xs[++n] = $j; asort(xs); return i ? xs[1] : xs[int((n + 1) / 2)] }
    { k = $3 SUBSEP $4
      if ((k in all) && all[k] != $10) { print "run.sh: the check differs between threads: " $0 > "/dev/stderr"; bad = 1 }
      all[k] = $10
      if (!($3 in rows)) { kinds[++nk] = $3; rows[$3] = $6; items[$3] = $7 }
      e[$3] = $8; x[$3] = $9
      v[$3, $4, $5] = sprintf("%.2f / %.2f | %.1f | %.0f", mid(0) / 1e6, mid(1) / 1e6, $1 / 1e6, $2 / 1e3) }
    END {
        if (bad) exit 1
        split("scan pick", tasks, " ")
        for (i = 1; i <= nk; i++) { q = kinds[i]
            printf "\n## %s: %d rows, %d items\n\n", q, rows[q], items[q]
            print "| task | ends, MB | items, MB | 1: ms, median / least | Mcycles | kmisses | 8: ms | Mcycles | kmisses | " many ": ms | Mcycles | kmisses |"
            print "|---|---|---|---|---|---|---|---|---|---|---|---|"
            for (t = 1; t <= 2; t++)
                printf "| %s | %.1f | %.1f | %s | %s | %s |\n", tasks[t], e[q] / 1e6, x[q] / 1e6, v[q, tasks[t], 1], v[q, tasks[t], 8], v[q, tasks[t], many] } }' "$cells" > "$out/table.md"
cat "$out/table.md"
