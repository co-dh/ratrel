#!/usr/bin/env bash
# usage: run.sh BINARY WORDS NUMS OUT
# The four forms of a nested list (ends, items; p is plain, c is coc) on two files: WORDS is a text, read as the bytes of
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

cell() { # CPUS FILE KIND FORM TASK THREADS
    rm -f "$ctl" "$ack"
    mkfifo -m 600 "$ctl" "$ack"
    perf stat -x, -o "$out/perf.out" -e cycles:u,cache-misses:u --delay=-1 --control="fifo:$ctl,$ack" -- \
        taskset -c "$1" prlimit --as=8589934592 "$bin" "${@:2:4}" "$reps" "$6" "$ctl" "$ack" > "$out/cell.out" 2> "$out/cell.err" || die "failed: $*: $(cat "$out/cell.err")"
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
            for form in pp cp pc cc; do cell "$on" "$file" "$kind" "$form" "$task" "$threads"; done
        done
    done
done

# A cell: cycles misses kind form task threads rows items ends-bytes items-bytes check ns..
awk -F'\t' -v many="$many" '
    function mid(i,    xs, n, j) { n = 0; for (j = 12; j <= NF; j++) xs[++n] = $j; asort(xs); return i ? xs[1] : xs[int((n + 1) / 2)] }
    { k = $3 SUBSEP $5
      if (!((k, $6) in check)) check[k, $6] = $11; else if (check[k, $6] != $11) { print "run.sh: the check differs: " $0 > "/dev/stderr"; bad = 1 }
      if ((k in all) && all[k] != $11) { print "run.sh: the check differs between threads: " $0 > "/dev/stderr"; bad = 1 }
      all[k] = $11
      if (!($3 in rows)) { kinds[++nk] = $3; rows[$3] = $7; items[$3] = $8 }
      e[$3, $4] = $9; x[$3, $4] = $10
      v[$3, $5, $4, $6] = sprintf("%.2f / %.2f | %.1f | %.0f", mid(0) / 1e6, mid(1) / 1e6, $1 / 1e6, $2 / 1e3) }
    END {
        if (bad) exit 1
        split("pp cp pc cc", forms, " "); split("scan pick", tasks, " ")
        for (i = 1; i <= nk; i++) { q = kinds[i]
            printf "\n## %s: %d rows, %d items\n\n", q, rows[q], items[q]
            print "| task | ends, items | ends, MB | items, MB | 1: ms, median / least | Mcycles | kmisses | 8: ms | Mcycles | kmisses | " many ": ms | Mcycles | kmisses |"
            print "|---|---|---|---|---|---|---|---|---|---|---|---|---|"
            for (t = 1; t <= 2; t++) for (f = 1; f <= 4; f++) { g = forms[f]
                printf "| %s | %s | %.1f | %.1f | %s | %s | %s |\n", tasks[t], g, e[q, g] / 1e6, x[q, g] / 1e6, v[q, tasks[t], g, 1], v[q, tasks[t], g, 8], v[q, tasks[t], g, many] } } }' "$cells" > "$out/table.md"
cat "$out/table.md"
