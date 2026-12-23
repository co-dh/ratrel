#!/usr/bin/env bash
# usage: table.sh build | data ROWS | check ROWS | run ROWS
# The table of the column engines against rel: each query on the old engine (commit OLD, whose columns are vectors), on this tree's
# engine with plain and with compressed columns on 1 thread, 8 and all, and on rel's compiled Lean, all from the same tick and ref
# tables. Beside the times stand the cycles and cache misses of the runs, the bytes of the columns and the memory that a run took.
#   build  both engines and their proofs with bazel, the old one in a checkout of its commit under WORK; for PROCESSOR, a value
#          of tools/BUILD.bazel, which is avx512 or for a machine without it x86-64-v3
#   data   the tables of ROWS rows under WORK, cut from the CSVs in SOURCE and loaded by rel; then the same columns as plain i64
#   check  one run of each cell, no times: do the answers agree?
#   run    REPS runs of each cell, only on an idle machine; writes the table and names its file
# rel's repository is read and never written. ENGINES_BZ names the script that builds, called with TREE LOG TARGET..: it limits
# the jobs, where a bare bazel takes every CPU and the memory of whatever else runs.
# Trees share WORK/ROWS, which holds the tables and the answers of the old engine and of rel, and is not written again once it is
# made. All else that a run or a check writes is in a directory of the tree. A check runs beside other work; a run runs alone.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
OLD=b8ef257ad02d6ef16ae6f5349ab4c1c96d1f62a2
work=${WORK:-/data/tmp/ratrel-engines}
source=${SOURCE:-/data/tmp/rel-tick-bench/1e7}
rel=${REL:-$HOME/repo/rel}
reps=${REPS:-7}
max_load=2
processor=${PROCESSOR:-avx512}
many=$(nproc --all)
one=${CPU:-2} eight=${CPUS:-0-7} all=0-$((many - 1))
bin=$work/bin/$(basename "$(dirname "$root")")-$(sha256sum <<< "$root" | cut -c1-8)
bytes=8589934592 lean_bytes=25165824000
limit=${CELL_TIMEOUT:-3600}
old_tree=$work/old-${OLD:0:7}/ratrel
# What rel's own session reported on 17 December for 1e7 rows, in ms.
reported="proj=0 where=23.5 notional=14.5 last=2 bysym=22 distinct=2 join=11"

die() { echo "table.sh: $*" >&2; exit 1; }

# QUERY, the operator that it is mostly made of, the answer's files in rel's bench, comma separated, or - where that has no such query.
queries() {
    cat << 'END'
proj projection out/proj/sym,out/proj/price
where filter out/where/time,out/where/sym,out/where/price,out/where/size
notional arithmetic out/notional/val
last last-per-key out/last.csv
bysym sum-per-key out/sums.csv
distinct distinct out/distinct.csv
join lookup-join out/join/price,out/join/sector
take5 first-5-per-key out/take5.csv
rtake5 last-5-per-key out/rtake5.csv
iasc sort-grade out/iasc/val
ascsym distinct-sorted out/ascsym/val
rank rank out/rank/val
semi semijoin out/semi/time,out/semi/sym,out/semi/price,out/semi/size
cproj projection-total out/proj.chk.csv
cwhere filter-total out/where.chk.csv
cnotional arithmetic-total out/notional.chk.csv
cjoin join-total out/join.chk.csv
fo firstOcc -
gr group -
di distinct-rows -
ag aggregate-sum -
agz aggregate-sum-unsorted -
agp aggregate-sum-unsorted -
vc valueCounts -
cd countDistinct -
lo lastOcc -
co collect -
sb sortBy -
sd sortByDesc -
tk topK -
mo mode -
END
}

cpus() { # THREADS
    case $1 in 1) echo "$one" ;; 8) echo "$eight" ;; "$many") echo "$all" ;; *) die "no CPUs are set apart for $1 threads" ;; esac
}

commit() { echo "$(git -C "$root" rev-parse --short=7 HEAD)$([[ -z $(git -C "$root" status --porcelain --untracked-files=no) ]] || echo +changes)"; }

bazel_build() { # TREE LOG TARGET..
    local rc=0
    # bazel leaves a server behind, which would keep this script's locks.
    bash "$ENGINES_BZ" "$@" 7>&- 8>&- || rc=$?
    ((rc == 0)) || { tail -40 "$2" >&2; die "the build of $1 failed (rc $rc), log $2"; }
}

build() {
    [[ -f ${ENGINES_BZ:-} ]] || die "ENGINES_BZ names no file: set it to the script that builds, called with TREE LOG TARGET.."
    bazel_build "$root" "$bin/build-new.log" "--define=processor=$processor" //bench/engines:engine_run //bench/memory:memory_run
    install -m 755 "$root/bazel-bin/bench/engines/engine_run" "$bin/new"
    install -m 755 "$root/bazel-bin/bench/memory/memory_run" "$bin/memory"
    commit > "$bin/new.commit"
    echo "$processor" > "$bin/new.processor"

    # The checkout is shared too, and gets this tree's driver for as long as it builds.
    exec 7> "$work/old.lock"
    flock 7
    if [[ ! -e $old_tree/MODULE.bazel ]]; then
        rm -rf "$old_tree.part"
        mkdir -p "$old_tree.part"
        git -C "$root" archive "$OLD" | tar -x -C "$old_tree.part"
        mv "$old_tree.part" "$old_tree"
    fi
    ln -sfn "$(cd "$root/../rattle" && pwd -P)" "$old_tree/../rattle"
    mkdir -p "$old_tree/bench/engines/src"
    cp "$here/old/BUILD.old" "$old_tree/bench/engines/BUILD.bazel"
    cp "$here/src/main.rt" "$here/old/form.rt" "$old_tree/bench/engines/src/"
    bazel_build "$old_tree" "$bin/build-old.log" //bench/engines:engine_run //relcol //relk
    install -m 755 "$old_tree/bazel-bin/bench/engines/engine_run" "$bin/old"
    echo "${OLD:0:7}" > "$bin/old.commit"
    exec 7>&-
}

lean() { # THREADS CPUS QUERY REPS, in the directory of the tables
    local path=$rel/.lake/build/lib/lean p
    for p in "$rel"/.lake/packages/*/.lake/build/lib/lean; do path=$p:$path; done
    # As rel's bench/tick/run.sh runs a cell, without the profiler. Lean's threads each reserve a stack, so they get a small one.
    env LEAN_PATH="$path" LEAN_STACK_SIZE_KB=8192 TICK_Q="$3" TICK_REPS="$4" QLEAN_THREADS="$1" \
        taskset -c "$2" prlimit --as="$lean_bytes" timeout "$limit" \
        "$lean_bin" "$rel/Bench/TickRun.lean" --setup "$rel/.lake/build/ir/Bench/TickRun.setup.json" < /dev/null
}

counted=()
ours() { # BINARY ARGUMENT.., on the CPUs of on, or else on one, under the command counted
    (ulimit -s unlimited && exec "${counted[@]}" taskset -c "${on:-$one}" prlimit --as="$bytes" timeout "$limit" "$bin/$1" "${@:2}" < /dev/null)
}

data() {
    [[ -x $bin/new ]] || die "no $bin/new: run table.sh build"
    exec 7> "$work/$rows.lock"
    flock 7
    [[ ! -e $tables ]] || { echo "the tables of $rows rows are in $tables already"; return; }
    # Made beside its place and moved there whole, so that a reader needs no lock.
    local part=$tables.part
    rm -rf "$part"
    mkdir -p "$part"/plain/{tick,ref}
    head -n $((rows + 1)) "$source/tick.csv" > "$part/tick.csv"
    local got=$(($(wc -l < "$part/tick.csv") - 1))
    ((got == rows)) || die "$source/tick.csv has $got rows, not $rows"
    cp "$source/ref.csv" "$part/"
    cd "$part"
    lean 8 "$eight" load 1
    ours new "$part" plain
    mv -T "$part" "$tables"
}

gate() {
    local load waited=0
    while read -r load _ < /proc/loadavg && awk -v l="$load" -v m="$max_load" 'BEGIN { exit !(l > m) }'; do
        ((waited < ${1:-0})) || die "the load is $load, over $max_load: other programs would be in the times"
        sleep 10
        waited=$((waited + 10))
    done
}

# Appends to cells.tsv: ENGINE THREADS QUERY REP READ_US CHECK_US RUN_US WRITE_US ROWS HASH HELD PEAK, the last two in bytes and only
# of ours. rel's hash is that of its last run's files. Appends to counts.tsv: ENGINE THREADS QUERY CYCLES MISSES, of one run.
cell_ours() { # ENGINE FORM QUERY THREADS
    local on fifos=() counted=()
    on=$(cpus "$4")
    if [[ $mode == run ]]; then
        fifos=("$dir/perf.ctl" "$dir/perf.ack")
        rm -f "${fifos[@]}"
        mkfifo -m 600 "${fifos[@]}"
        counted=(perf stat -x, -o "$dir/perf.out" -e cycles:u,cache-misses --delay=-1 --control="fifo:${fifos[0]},${fifos[1]}" --)
    fi
    ours "$([[ $1 == old ]] && echo old || echo new)" "$tables" "$dir/answer" "$2" "$3" "$reps" "$4" "${fifos[@]}" > "$dir/cell.out" 2> "$dir/cell.err" ||
        { cat "$dir/cell.err" >&2; die "$1 failed on $3 with $4 threads"; }
    [[ $mode == check ]] || awk -F, -v OFS='\t' -v e="$1" -v t="$4" -v q="$3" -v reps="$reps" '
        $3 ~ /^cycles/ && $1 ~ /^[0-9]+$/ { c = $1 / reps; n++ }  $3 ~ /^cache-misses/ && $1 ~ /^[0-9]+$/ { m = $1 / reps; n++ }
        END { if (n != 2) exit 1; printf "%s\t%s\t%s\t%.0f\t%.0f\n", e, t, q, c, m }' "$dir/perf.out" >> "$counts" ||
        die "perf counted nothing for $3: $(cat "$dir/perf.out")"
    awk -v OFS='\t' -v e="$1" -v t="$4" '{ print e, t, $0 }' "$dir/cell.out" >> "$cells"
}

cell_lean() { # THREADS CPUS QUERY FILES
    lean "$1" "$2" "$3" "$reps" > "$dir/cell.out" 2>&1 || { cat "$dir/cell.out" >&2; die "rel failed on $3 with $1 threads"; }
    # What rel says of its own plan, such as a composition that it expanded, explains a slow cell.
    awk -v q="$3" '/^rel: / && !seen[$0]++ { print q ": " $0 }' "$dir/cell.out" >> "$dir/lean.said"
    local answer
    answer=$(ours new hash ${4//,/ })
    awk -v OFS='\t' -v t="$1" -v q="$3" -v a="$answer" '
        /^TICK / { split("", v); for (i = 2; i <= NF; i++) { split($i, kv, "="); v[kv[1]] = kv[2] }
                   print "lean", t, q, v["rep"], v["read_us"], "-", v["run_us"], v["write_us"], a; n++ }
        END { if (!n) exit 1 }' "$dir/cell.out" >> "$cells" || die "rel printed no time for $3: $(cat "$dir/cell.out")"
}

cells_old() {
    local q op files
    while read -r q op files; do
        [[ $mode == check ]] || gate 600
        echo "old $q" >&2
        cell_ours old plain "$q" 1
    done < <(queries)
}

cells_new() {
    local q op files t
    while read -r q op files; do
        [[ $mode == check ]] || gate 600
        echo "$q" >&2
        for t in 1 8 "$many"; do
            cell_ours plain plain "$q" "$t"
            cell_ours coc coc "$q" "$t"
        done
    done < <(queries)
}

cells_lean() {
    local q op files t
    for t in 1 8; do
        while read -r q op files; do
            [[ $files != - ]] || continue
            [[ $mode == check ]] || gate 600
            echo "Lean $q, $t" >&2
            case $files in
                *.chk.csv)
                    # one run of rel's check writes all four
                    [[ $q != cproj ]] || lean "$t" "$(cpus "$t")" check 1 > "$dir/cell.out" 2>&1 || { cat "$dir/cell.out" >&2; die "rel failed on check"; }
                    printf 'lean\t%s\t%s\t-\t-\t-\t-\t-\t%s\n' "$t" "$q" "$(ours new hash "$files")" >> "$cells" ;;
                *) cell_lean "$t" "$(cpus "$t")" "$q" "$files" ;;
            esac
        done < <(queries)
    done
}

# rel's commit, and what its files have changed since, but for its texts, on which no answer rests.
rel_version() {
    local at since
    at=$(git -C "$rel" rev-parse --short=7 HEAD) || return 1
    since=$(git -C "$rel" diff HEAD -- . ':!doc' ':!*.md') || return 1
    [[ -z $since ]] || at+=-$(sha256sum <<< "$since" | cut -c1-8)
    echo "$at"
}

# The cells of an engine whose answers can't change: they are kept beside the tables, without times. The name of the file says of
# which version, and of which driver, whose hash of an answer and list of queries they rest on. Where it is missing they run.
kept() { # NAME VERSION COMMAND
    local to=$cells cells=$dir/kept.tsv file
    file=$tables/answers/$1-$2-$(cat "$here/src/main.rt" <(queries) | sha256sum | cut -c1-8).tsv
    if [[ ! -e $file ]]; then
        : > "$cells"
        "$3"
        owed "$1" < "$cells" || die "$1 did not answer every query"
        mkdir -p "$tables/answers"
        awk -F'\t' -v OFS='\t' '{ print $1, $2, $3, "-", "-", "-", "-", "-", $9, $10 }' "$cells" > "$file.$$"
        mv "$file.$$" "$file"
    fi
    echo "$1: the answers in $file"
    cat "$file" >> "$to"
}

measure() {
    : > "$cells"
    : > "$counts"
    : > "$dir/lean.said"
    if [[ $mode == check ]]; then
        cells_new
        kept old "${OLD:0:7}" cells_old
        local rel_at
        rel_at=$(rel_version)
        kept lean "$rel_at" cells_lean
    else
        cells_old
        cells_new
        cells_lean
    fi
}

# Prints every cell without an answer that the engines of WHICH owe, of the lines of cells.tsv on stdin; fails if there is one.
owed() { # WHICH, all for every engine
    awk -F'\t' -v which="$1" -v many="$many" '
        function owe(e, t, q) { if ((which == "all" || which == e) && !((e, t, q) in had)) { print q ": no answer of " e " with " t " threads"; bad = 1 } }
        FILENAME == "-" { if ($9 ~ /^[0-9]+$/ && $10 ~ /^[0-9]+$/) had[$1, $2, $3]; next }
        { split($0, w, " "); q = w[1]; n++
          owe("old", 1, q)
          split("1 8 " many, at, " "); for (i = 1; i <= 3; i++) { owe("plain", at[i], q); owe("coc", at[i], q) }
          if (w[3] != "-") { owe("lean", 1, q); owe("lean", 8, q) } }
        END { exit bad || !n }' - <(queries)
}

# Prints every query whose answers differ; fails if there is one, or if a cell has no answer.
agree() {
    owed all < "$cells" && awk -F'\t' '
        { a = $9 " rows, hash " $10; if (!($3 in first)) { first[$3] = a; by[$3] = $1 }
          else if (first[$3] != a) { print $3 ": " $1 " with " $2 " threads has " a ", but " by[$3] " has " first[$3]; bad = 1 } }
        END { exit bad }' "$cells"
}

render() { # TITLE, the columns of cells.tsv whose sum is the time, rel's reported times
    local more=
    [[ -z $3 ]] || more=" Lean, 17 Dec (reported by rel's own session, 1 thread, not measured here) |"
    echo
    echo "$1"
    echo
    echo "| query | operator | rows | old, 1 | plain, 1 | coc, 1 | plain, 8 | coc, 8 | plain, $many | coc, $many | Lean, 1 | Lean, 8 |$more"
    echo "|---|---|---|---|---|---|---|---|---|---|---|---|${3:+---|}"
    queries | gawk -F'\t' -v many="$many" -v parts="$2" -v reported="$3" '
        function ms(us) { return us < 100000 ? sprintf("%.2f", us / 1000) : sprintf("%.0f", us / 1000) }
        function cell(e, t, q, what,    k, n, xs) {
            k = e SUBSEP t SUBSEP q
            if (!(k in count)) return "no Lean bench"
            if (!count[k]) return "not timed alone"
            split("", xs)
            for (n = 1; n <= count[k]; n++) xs[n] = time[what, k, n]
            n = asort(xs, xs, "@val_num_asc")
            return ms(xs[1]) " / " ms(n % 2 ? xs[(n + 1) / 2] : (xs[n / 2] + xs[n / 2 + 1]) / 2)
        }
        BEGIN { m = split(parts, at, " "); n = split(reported, xs, " "); for (i = 1; i <= n; i++) { split(xs[i], kv, "="); said[kv[1]] = kv[2] } }
        FILENAME != "-" {
            k = $1 SUBSEP $2 SUBSEP $3; count[k] += 0; rows[$3] = $9
            if ($5 != "-") { s = 0; for (i = 1; i <= m; i++) s += $(at[i]); time["all", k, ++count[k]] = s }
            next
        }
        { split($0, w, " "); q = w[1]
          print "| " q " | " w[2] " | " rows[q] " | " cell("old", 1, q, "all") \
                " | " cell("plain", 1, q, "all") " | " cell("coc", 1, q, "all") " | " cell("plain", 8, q, "all") " | " cell("coc", 8, q, "all") \
                " | " cell("plain", many, q, "all") " | " cell("coc", many, q, "all") \
                " | " cell("lean", 1, q, "all") " | " cell("lean", 8, q, "all") " |" \
                (reported ? " " (q in said ? said[q] : "not reported") " |" : "") }' "$cells" -
}

counters() {
    echo
    echo "## What a run reads and holds"
    echo
    echo "Each cell has the figures for 1, 8 and $many threads. held: the bytes of the columns that the query is given. peak: the most memory that a run took beside them; a peak of 8 bytes a row for a column that is held in fewer shows that it was decoded whole. cycles: those of all threads in user mode, in millions. misses: cache-misses, in thousands. check: stored of relk, the median in ms."
    echo
    echo "| query | columns | held, MB | peak, MB | cycles | misses | check |"
    echo "|---|---|---|---|---|---|---|"
    queries | gawk -F'\t' -v many="$many" '
        function three(what, f, q, form,    i, s) { s = ""; for (i = 1; i <= 3; i++) s = s (i > 1 ? " / " : "") sprintf(form, what[f, at[i], q]); return s }
        function mid(k,    xs, n) { split("", xs); for (n = 1; n <= seen[k]; n++) xs[n] = time[k, n]; n = asort(xs, xs, "@val_num_asc"); return xs[int((n + 1) / 2)] / 1000 }
        BEGIN { split("1 8 " many, at, " ") }
        FILENAME == ARGV[1] {
            if ($1 == "lean") next
            k = $1 SUBSEP $2 SUBSEP $3; held[$1, $3] = $11 / 1e6; if ($12 / 1e6 > peak[k]) peak[k] = $12 / 1e6; time[k, ++seen[k]] = $6; next }
        FILENAME == ARGV[2] { cycles[$1, $2, $3] = $4 / 1e6; misses[$1, $2, $3] = $5 / 1e3; next }
        { split($0, w, " "); q = w[1]
          for (j = 1; j <= 2; j++) { f = j == 1 ? "plain" : "coc"
              for (i = 1; i <= 3; i++) check[f, at[i], q] = mid(f SUBSEP at[i] SUBSEP q)
              print "| " q " | " f " | " sprintf("%.1f", held[f, q]) " | " three(peak, f, q, "%.1f") " | " three(cycles, f, q, "%.0f") \
                    " | " three(misses, f, q, "%.0f") " | " (f == "coc" ? three(check, f, q, "%.2f") : "-") " |" } }' "$cells" "$counts" -
}

# One row for each thread count: the rates that bound any query.
memory() {
    local t on
    echo "| threads | read, GB/s | read and write, GB/s |"
    echo "|---|---|---|"
    for t in 1 8 "$many"; do
        on=$(cpus "$t")
        ours memory "$t" | awk -F'\t' '{ print "| " $1 " | " $2 " | " $3 " |" }'
    done
}

report() {
    echo "The column engines on $rows ticks: min / median of $reps runs, in ms. Load before the runs $load_before, after them $(cut -d' ' -f1-3 /proc/loadavg)."
    echo
    echo "- old: the engine of commit $(cat "$bin/old.commit"). plain and coc: commit $(cat "$bin/new.commit"), from plain columns and from rel's compressed files. Lean: rel at $(git -C "$rel" rev-parse --short=7 HEAD)."
    echo "- Our engines are proved programs built for $(cat "$bin/new.processor"). The program that calls the old engine has no verdict; that engine is built with its proofs."
    echo "- A heading's number is the count of threads: CPU $one for 1, $eight for 8, $all for $many. The old engine takes no thread count."
    echo "- check, in the last table, is the pass over a query's compressed columns that finds a wrong bound in a file. It is in no time here: a coc run on files needs both."
    ((rows != 10000000)) || echo "- The reported times of rel are one number each; whether they include the files' reading and writing isn't recorded."
    echo "- Every file is in the page cache. Lean maps its tables, so it reads their pages in the query; ours are in memory by then."
    echo "- The answers of each row have the same hash on every engine that has a cell."
    echo
    echo "What this machine's memory gives, for a vector of 2 GiB; the second counts the bytes both ways:"
    echo
    cat "$dir/memory.md"
    # The reported times are of 1e7 rows, so they stand beside no other size.
    render "## Query only" 7 "$( ((rows != 10000000)) || echo "$reported")"
    render "## From the tables' files to the answer's file" "5 7 8" ""
    counters
    echo
    if [[ -s $dir/lean.said ]]; then
        echo "What Lean said of its plans:"
        echo
        sort -u "$dir/lean.said" | sed 's/^/- /'
        echo
    fi
    echo "Lean writes the small answers (last, bysym, distinct, take5, rtake5) as CSV, and ours are column files. Its driver runs cproj, cwhere, cnotional and cjoin together, unmarked, and its benches time none of the frame queries on stored tables."
}

mode=${1:-}
case $mode in
    build) (($# == 1)) || die "usage: table.sh build" ;;
    data | check | run) [[ ${2:-} =~ ^[1-9][0-9]*$ ]] || die "usage: table.sh $mode ROWS" ;;
    *) die "usage: table.sh build | data ROWS | check ROWS | run ROWS" ;;
esac
mkdir -p "$bin"
exec 8> "$bin/lock"
flock -n 8 || die "$bin/lock is held: another table.sh of this tree is running"
if [[ $mode == build ]]; then build; exit; fi
rows=$2 tables=$work/$2 dir=$bin/$2
cells=$dir/cells.tsv counts=$dir/counts.tsv
lean_bin=$(cd "$rel" && elan which lean)
if [[ $mode == data ]]; then data; exit; fi

[[ $mode == check ]] || gate
[[ -e $tables/plain/ref/sector ]] || die "no tables in $tables: run table.sh data $rows"
for b in new old; do [[ -x $bin/$b && -e $bin/$b.commit ]] || die "no $bin/$b: run table.sh build"; done
[[ -e $bin/new.processor ]] || die "$bin/new is of an older table.sh: run table.sh build"
[[ $(cat "$bin/new.commit") == "$(commit)" ]] || die "$bin/new is of $(cat "$bin/new.commit"), the tree is at $(commit): run table.sh build"
if [[ $mode == check ]]; then reps=1; else ((reps >= 5)) || die "REPS=$reps: at least 5"; fi
# Shared for a check, which gives no times: it only keeps a run from starting beside it, and other checks and builds go on.
exec 9> /data/tmp/bench.lock
flock -n "$([[ $mode == check ]] && echo -s || echo -x)" 9 || die "/data/tmp/bench.lock is held: a bench is running"
load_before=$(cut -d' ' -f1-3 /proc/loadavg)
mkdir -p "$dir"/{out,answer}
# rel's driver reads its tables from the directory that it runs in, and writes its answers there.
ln -sfn "$tables/tick" "$dir/tick"
ln -sfn "$tables/ref" "$dir/ref"
cd "$dir"
[[ $mode == check ]] || memory > "$dir/memory.md"
measure
agree || die "the answers differ"
if [[ $mode == check ]]; then
    echo "$rows rows: the answers of all $(queries | wc -l) queries agree (old $(cat "$bin/old.commit"), new $(cat "$bin/new.commit") for $(cat "$bin/new.processor"), plain and coc, and Lean where it has the query)"
else
    report > "$dir/table.md"
    cat "$dir/table.md"
    echo "table.sh: written to $dir/table.md" >&2
fi
