#!/usr/bin/env bash
# usage: table.sh build | data ROWS | check ROWS | run ROWS
# The table of the column engines against rel: each query on the old engine (commit OLD, whose columns are vectors), on this tree's
# engine with plain and with compressed columns, and on rel's compiled Lean, all from the same tick and ref tables.
#   build  both engines and their proofs with bazel, the old one in a checkout of its commit under WORK
#   data   the tables of ROWS rows under WORK, cut from the CSVs in SOURCE and loaded by rel; then the same columns as plain i64
#   check  one run of each cell, no times: do the answers agree?
#   run    REPS runs of each cell, only on an idle machine; writes WORK/ROWS/table.md
# rel's repository is read and never written. Set ENGINES_BZ to a script that takes TREE LOG TARGET.. to build another way.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
OLD=b8ef257ad02d6ef16ae6f5349ab4c1c96d1f62a2
work=${WORK:-/data/tmp/ratrel-engines}
source=${SOURCE:-/data/tmp/rel-tick-bench/1e7}
rel=${REL:-$HOME/repo/rel}
reps=${REPS:-7}
max_load=2
one=${CPU:-2} eight=${CPUS:-0-7}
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

commit() { echo "$(git -C "$root" rev-parse --short=7 HEAD)$([[ -z $(git -C "$root" status --porcelain --untracked-files=no) ]] || echo +changes)"; }

bazel_build() { # TREE LOG TARGET..
    local rc=0
    if [[ ${ENGINES_BZ:-} ]]; then
        bash "$ENGINES_BZ" "$@" || rc=$?
    else
        (cd "$1" && bazel build "${@:3}") > "$2" 2>&1 || rc=$?
    fi
    ((rc == 0)) || { tail -40 "$2" >&2; die "the build of $1 failed (rc $rc), log $2"; }
}

build() {
    mkdir -p "$work/bin"
    # The proved crates are targets of their own: the program has no verdict, so building it alone proves nothing.
    bazel_build "$root" "$work/build-new.log" //bench/engines:engine_run //relcol //relk
    install -m 755 "$root/bazel-bin/bench/engines/engine_run" "$work/bin/new"
    commit > "$work/bin/new.commit"

    if [[ ! -e $old_tree/MODULE.bazel ]]; then
        rm -rf "$old_tree.part"
        mkdir -p "$old_tree.part"
        git -C "$root" archive "$OLD" | tar -x -C "$old_tree.part"
        mv "$old_tree.part" "$old_tree"
    fi
    ln -sfn "$(cd "$root/../rattle" && pwd -P)" "$old_tree/../rattle"
    mkdir -p "$old_tree/bench/engines/src"
    cp "$here/BUILD.bazel" "$old_tree/bench/engines/"
    cp "$here/src/main.rt" "$here/old/form.rt" "$old_tree/bench/engines/src/"
    bazel_build "$old_tree" "$work/build-old.log" //bench/engines:engine_run //relcol //relk
    install -m 755 "$old_tree/bazel-bin/bench/engines/engine_run" "$work/bin/old"
    echo "${OLD:0:7}" > "$work/bin/old.commit"
}

lean() { # THREADS CPUS QUERY REPS, in the directory of the tables
    local path=$rel/.lake/build/lib/lean p
    for p in "$rel"/.lake/packages/*/.lake/build/lib/lean; do path=$p:$path; done
    # As rel's bench/tick/run.sh runs a cell, without the profiler. Lean's threads each reserve a stack, so they get a small one.
    env LEAN_PATH="$path" LEAN_STACK_SIZE_KB=8192 TICK_Q="$3" TICK_REPS="$4" QLEAN_THREADS="$1" \
        taskset -c "$2" prlimit --as="$lean_bytes" timeout "$limit" \
        "$lean_bin" "$rel/Bench/TickRun.lean" --setup "$rel/.lake/build/ir/Bench/TickRun.setup.json" < /dev/null
}

ours() { # BINARY ARGUMENT.., on the CPUs of on, or else on one
    (ulimit -s unlimited && exec taskset -c "${on:-$one}" prlimit --as="$bytes" timeout "$limit" "$work/bin/$1" "${@:2}" < /dev/null)
}

data() {
    [[ -x $work/bin/new ]] || die "no $work/bin/new: run table.sh build"
    mkdir -p "$dir"/{out,answer,plain/tick,plain/ref}
    head -n $((rows + 1)) "$source/tick.csv" > "$dir/tick.csv"
    local got=$(($(wc -l < "$dir/tick.csv") - 1))
    ((got == rows)) || die "$source/tick.csv has $got rows, not $rows"
    cp "$source/ref.csv" "$dir/"
    cd "$dir"
    lean 8 "$eight" load 1
    ours new "$dir" plain
}

gate() {
    local load waited=0
    while read -r load _ < /proc/loadavg && awk -v l="$load" -v m="$max_load" 'BEGIN { exit !(l > m) }'; do
        ((waited < ${1:-0})) || die "the load is $load, over $max_load: other programs would be in the times"
        sleep 10
        waited=$((waited + 10))
    done
}

# Appends to cells.tsv: ENGINE THREADS QUERY REP READ_US CHECK_US RUN_US WRITE_US ROWS HASH. rel's hash is that of its last run's files.
cell_ours() { # ENGINE FORM QUERY THREADS
    ours "$([[ $1 == old ]] && echo old || echo new)" "$dir" "$dir/answer" "$2" "$3" "$reps" "$4" > "$dir/cell.out" 2> "$dir/cell.err" ||
        { cat "$dir/cell.err" >&2; die "$1 failed on $3"; }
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

measure() {
    : > "$cells"
    : > "$dir/lean.said"
    local q op files t cpus
    while read -r q op files; do
        [[ $mode == check ]] || gate 600
        echo "$q" >&2
        cell_ours old plain "$q" 1
        cell_ours plain plain "$q" 1
        cell_ours coc coc "$q" 1
        # rel has one query for the four totals, and marks no phase in it.
        case $files in - | *.chk.csv) ;; *) cell_lean 1 "$one" "$q" "$files" ;; esac
    done < <(queries)
    for t in 1 8; do
        [[ $t == 1 ]] && cpus=$one || cpus=$eight
        while read -r q op files; do
            # Of our engines only the check of the columns takes the threads.
            ((t == 1)) || on=$cpus cell_ours coc coc "$q" "$t"
            case $files in
                -) ;;
                *.chk.csv)
                    # one run of rel's check writes all four
                    [[ $q != cproj ]] || lean "$t" "$cpus" check 1 > "$dir/cell.out" 2>&1 || { cat "$dir/cell.out" >&2; die "rel failed on check"; }
                    printf 'lean\t%s\t%s\t-\t-\t-\t-\t-\t%s\n' "$t" "$q" "$(ours new hash "$files")" >> "$cells" ;;
                *) ((t == 1)) || cell_lean "$t" "$cpus" "$q" "$files" ;;
            esac
        done < <(queries)
    done
}

# Prints every query whose answers differ; fails if there is one, or if a cell has no answer.
agree() {
    awk -F'\t' -v want="$(queries | wc -l)" '
        { a = $9 " rows, hash " $10; if (!($3 in first)) { first[$3] = a; by[$3] = $1; n++ }
          else if (first[$3] != a) { print $3 ": " $1 " with " $2 " threads has " a ", but " by[$3] " has " first[$3]; bad = 1 } }
        END { if (n != want) { print n " queries have an answer, not " want; bad = 1 }; exit bad }' "$cells"
}

render() { # TITLE, the columns of cells.tsv whose sum is the time, rel's reported times
    local more=
    [[ -z $3 ]] || more=" Lean, 17 Dec (reported by rel's own session, 1 thread, not measured here) |"
    echo
    echo "$1"
    echo
    echo "| query | operator | rows | old | plain | coc | check, 1 thread | check, 8 threads | Lean, 1 thread | Lean, 8 threads |$more"
    echo "|---|---|---|---|---|---|---|---|---|---|${3:+---|}"
    queries | gawk -F'\t' -v parts="$2" -v reported="$3" '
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
            if ($5 != "-") { s = 0; for (i = 1; i <= m; i++) s += $(at[i]); time["all", k, ++count[k]] = s; time["check", k, count[k]] = $6 }
            next
        }
        { split($0, w, " "); q = w[1]
          print "| " q " | " w[2] " | " rows[q] " | " cell("old", 1, q, "all") " | " cell("plain", 1, q, "all") \
                " | " cell("coc", 1, q, "all") " | " cell("coc", 1, q, "check") " | " cell("coc", 8, q, "check") \
                " | " cell("lean", 1, q, "all") " | " cell("lean", 8, q, "all") " |" \
                (reported ? " " (q in said ? said[q] : "not reported") " |" : "") }' "$cells" -
}

report() {
    echo "The column engines on $rows ticks: min / median of $reps runs, in ms. Load before the runs $load_before, after them $(cut -d' ' -f1-3 /proc/loadavg)."
    echo
    echo "- old: the engine of commit $(cat "$work/bin/old.commit"). plain and coc: commit $(cat "$work/bin/new.commit"), from plain columns and from rel's compressed files. Lean: rel at $(git -C "$rel" rev-parse --short=7 HEAD)."
    echo "- The programs that call our engines have no verdict of their own; the engines below them, relcol and relk, are built with their proofs."
    echo "- check: check_long of relk, the pass over a query's compressed columns that finds a wrong bound in a file. It is in no other cell: a coc run on files needs coc and check."
    echo "- Our engines evaluate on 1 thread and take no thread count, so only their check has a cell for 8 threads. CPU $one for 1 thread, $eight for 8."
    ((rows != 10000000)) || echo "- The reported times of rel are one number each; whether they include the files' reading and writing isn't recorded."
    echo "- Every file is in the page cache. Lean maps its tables, so it reads their pages in the query; ours are in memory by then."
    echo "- The answers of each row have the same hash on every engine that has a cell."
    # The reported times are of 1e7 rows, so they stand beside no other size.
    render "## Query only" 7 "$( ((rows != 10000000)) || echo "$reported")"
    render "## From the tables' files to the answer's file" "5 7 8" ""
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
    build) (($# == 1)) || die "usage: table.sh build"; build; exit ;;
    data | check | run) [[ ${2:-} =~ ^[1-9][0-9]*$ ]] || die "usage: table.sh $mode ROWS" ;;
    *) die "usage: table.sh build | data ROWS | check ROWS | run ROWS" ;;
esac
rows=$2 dir=$work/$2 cells=$work/$2/cells.tsv
lean_bin=$(cd "$rel" && elan which lean)
if [[ $mode == data ]]; then data; exit; fi

[[ $mode == check ]] || gate
[[ -e $dir/plain/ref/sector ]] || die "no tables in $dir: run table.sh data $rows"
for b in new old; do [[ -x $work/bin/$b && -e $work/bin/$b.commit ]] || die "no $work/bin/$b: run table.sh build"; done
[[ $(cat "$work/bin/new.commit") == "$(commit)" ]] || die "$work/bin/new is of $(cat "$work/bin/new.commit"), the tree is at $(commit): run table.sh build"
if [[ $mode == check ]]; then reps=1; else ((reps >= 5)) || die "REPS=$reps: at least 5"; fi
exec 9> /data/tmp/bench.lock
flock -n 9 || die "/data/tmp/bench.lock is held: another bench is running"
load_before=$(cut -d' ' -f1-3 /proc/loadavg)
cd "$dir"
measure
agree || die "the answers differ"
if [[ $mode == check ]]; then
    echo "$rows rows: the answers of all $(queries | wc -l) queries agree (old $(cat "$work/bin/old.commit"), new $(cat "$work/bin/new.commit"), plain and coc, and Lean where it has the query)"
else
    report > "$dir/table.md"
    cat "$dir/table.md"
fi
