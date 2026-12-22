#!/usr/bin/env bash
# usage: matrix.sh DATA [WORK]
# Every cell of the tick bench on one DATA directory, one at a time: the load, then each query cold and hot. Appends one line per cell to
# WORK/cells.txt: size query mode rc (124 = past TICK_TIMEOUT) TICK lines or the error. A rerun keeps the cells that are there.
# rel's cells for q and for several threads have no counterpart here.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
size=$(basename "$1") work=${2:-/data/tmp/ratrel-tick-bench/$(basename "$1")}
mkdir -p "$work"
cells=$work/cells.txt
touch "$cells"
failed=0
cell() { # QUERY MODE
    if grep -q "^$size $1 $2 " "$cells"; then return; fi
    local rc=0 lines
    lines=$(bash "$here/run.sh" "$data" "$1" "$2" "$work" 2>&1) || rc=$?
    ((rc == 0)) || failed=1
    echo "$size $1 $2 rc=$rc $(tr '\n' ' ' <<< "$lines")" >> "$cells"
}
data=$1
cell load once
for query in proj where notional last bysym distinct join take5 rtake5 iasc ascsym rank semi check; do
    cell "$query" cold
    cell "$query" hot
done
exit "$failed"
