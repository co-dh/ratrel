#!/usr/bin/env bash
# usage: run.sh DATA QUERY cold|hot|once [WORK]
# One cell of rel's tick bench: out/tick_run in WORK (default /data/tmp/ratrel-tick-bench/SIZE), which gets links to DATA's
# tick.csv and ref.csv, so nothing is written to DATA. The query "load" makes the tables that the others read.
# cold and once: one run; hot: three. rel also evicts the files for cold; here each query reads its tables once, so nothing does.
# A cell past TICK_TIMEOUT seconds (600) is killed. Prints the TICK lines; the whole log is WORK/QUERY-MODE.log.
# rel's fourth argument, the number of threads, has no counterpart: the evaluators run on one.
set -euo pipefail
root=$(cd "$(dirname "$0")/../.." && pwd)
data=$(cd "$1" && pwd) query=$2 mode=$3
work=${4:-/data/tmp/ratrel-tick-bench/$(basename "$data")}
case $mode in cold | once) reps=1 ;; hot) reps=3 ;; *) echo "mode $mode: cold, hot or once" >&2; exit 2 ;; esac
mkdir -p "$work/out"
ln -sf "$data/tick.csv" "$data/ref.csv" "$work/"
cd "$work"
# The evaluators walk a list by recursion.
ulimit -s 4000000
exec 9> /data/tmp/bench.lock
flock -x 9
log=$work/$query-$mode.log
status=0
TICK_Q=$query TICK_REPS=$reps nice taskset -c ${TICK_CPU:-2} prlimit --as=${TICK_BYTES:-8000000000} \
    timeout "${TICK_TIMEOUT:-600}" "$root/out/tick_run" > "$log" 2>&1 || status=$?
if ((status)); then
    cat "$log" >&2
    exit "$status"
fi
grep '^TICK ' "$log"
