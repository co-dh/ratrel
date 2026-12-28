#!/usr/bin/env bash
# usage: time.sh query=p6,p14 scale=1 [runs=8] [threads=8] [rounds=3] [old=TPCH_RUN] [draft=FILE]
# Times queries of the draft beside each other: prints the least of all runs and the least first run of a process, in ms. The first run
# opens the tables. Without draft= it builds the draft from the clone that this script lies in, with $BUILD (bazel).
# old= is a proved program, asked q6 where the draft is asked p6, in turn with it.
# A draft has the compiler's own code for the asm kernels, up to 8 times slower than the asm that a proved program has. So the asm of the
# proved programs in $DONORS goes in first (asmin.cpp). A kernel changed since they were built would answer by its old asm: the rows
# must be those of the draft as it was built.
# $DATA has symbols/sfSCALE for the draft and strings/sfSCALE for the old program. One program at a time runs on the machine: $LOCK.
set -euo pipefail
BUILD=${BUILD:-bazel} DATA=${DATA:-/data2/tmp/rel-compiler} LOCK=${LOCK:-/data/tmp/bench.lock}
DONORS=${DONORS:-/data/tmp/rel-compiler/speed/main270/tpch_run /data/tmp/rel-compiler/speed/main270/frame_bench}
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "time.sh: $*" >&2; exit 2; }
query= scale= runs=8 threads=8 rounds=3 old= draft=
for a; do
    case $a in
        query=?* | scale=?* | runs=?* | threads=?* | rounds=?* | old=?* | draft=?*) printf -v "${a%%=*}" %s "${a#*=}" ;;
        *) sed -n '2s/^# //p' "$0" >&2; die "$a is no NAME=VALUE of these" ;;
    esac
done
[ -n "$query" ] && [ -n "$scale" ] || { sed -n '2s/^# //p' "$0" >&2; die "query= and scale= are needed"; }
for n in "$scale" "$runs" "$threads" "$rounds"; do [[ $n =~ ^[1-9][0-9]*$ ]] || die "$n is no count"; done
new_dir=$DATA/symbols/sf$scale old_dir=$DATA/strings/sf$scale
[ -d "$new_dir" ] || die "no tables in $new_dir"
[ -z "$old" ] || { [ -x "$old" ] || die "no program $old"; [ -d "$old_dir" ] || die "no tables in $old_dir"; }
if [ -z "$draft" ]; then
    cd "$here/../.."
    "$BUILD" build //bench/draft/q3spec:q3spec_draft >&2
    draft=$PWD/bazel-bin/bench/draft/q3spec/q3spec_draft
fi
[ -x "$draft" ] || die "no program $draft"
! grep -q 'a draft that reports what it does' "$draft" || die "$draft was built with --define=told=1, which costs time"
work=$(mktemp -d -p "${TMPDIR:-/data/tmp}" time.XXXXXX)
trap 'rm -rf "$work"' EXIT
${CXX:-c++} -std=c++17 -O1 -o "$work/asmin" "$here/asmin.cpp"
cp -L "$draft" "$work/draft" && chmod u+w "$work/draft"
nm -S "$work/draft" > "$work/draft.syms"
pairs=() i=0
for d in $DONORS; do i=$((i + 1)); nm -S "$d" > "$work/$i.syms"; pairs+=("$d" "$work/$i.syms"); done
"$work/asmin" "$work/draft" "$work/draft.syms" "${pairs[@]}" > "$work/map" || die "$(grep '^no room' "$work/map")"
tail -1 "$work/map"

limit=4000000
[ "$scale" -eq 1 ] || limit=14000000
run() { # NAME PROGRAM QUERY DIR RUNS: the times go to NAME.us, the rows to NAME.rows
    local rc=0
    (ulimit -v $limit; exec timeout 20 "$2" "$3" "$4" "$5" "$threads") > "$work/out" 2> "$work/err" || rc=$?
    [ $rc = 0 ] || die "$1 $3 ended with $rc: $(head -c 300 "$work/err")"
    head -n "$5" "$work/out" >> "$work/$1.us"
    head -n 1 "$work/out" >> "$work/$1.first"
    tail -n +$(($5 + 1)) "$work/out" > "$work/$1.rows"
}
ms() { sort -n "$1" | awk 'NR == 1 { printf "%.2f", $1 / 1000 }'; }
echo "scale $scale, threads $threads, least of $rounds x $runs runs, ms: least / first run"
for q in ${query//,/ }; do
    rm -f "$work"/*.us "$work"/*.first
    exec 9> "$LOCK"
    flock -w 900 9 || die "$LOCK was held for 900 s"
    SECONDS=0
    run bare "$draft" "$q" "$new_dir" 1
    for ((r = 0; r < rounds; r++)); do
        [ $SECONDS -lt 80 ] || die "$q holds the lock too long: ask for fewer rounds"
        run new "$work/draft" "$q" "$new_dir" "$runs"
        [ -z "$old" ] || run old "$old" "q${q#p}" "$old_dir" "$runs"
    done
    exec 9>&-
    cmp -s "$work/bare.rows" "$work/new.rows" || die "$q gives other rows with the asm in it: a kernel changed since \$DONORS were built"
    line="$q new $(ms "$work/new.us") / $(ms "$work/new.first")"
    [ -z "$old" ] || line+=", old $(ms "$work/old.us") / $(ms "$work/old.first")"
    echo "$line, rows $(wc -l < "$work/new.rows"), load $(cut -d' ' -f1 /proc/loadavg)"
done
