#!/usr/bin/env bash
# usage: load.sh DB DIR LOAD..
# Makes the column files DIR/TABLE and the words DIR/symbols of all Symbol columns from DuckDB's TPC-H database DB. `LOAD.. CSV DIR/NAME` makes the
# folder of one file: `engine_run load` does. DIR must be new, so that no folder mixes the files of two runs.
set -euo pipefail
[ $# -ge 3 ] || { sed -n '2,4s/^# \{0,1\}//p' "$0" >&2; exit 2; }
db=$(realpath -e "$1") here=$(dirname "$(realpath "$0")")
mkdir "$2"
dir=$(realpath "$2")
shift 2
mkdir "$dir/csv"
# DuckDB's `copy` takes a path from its folder, and a database in memory is enough for the types.
(cd "$dir" && duckdb -bail -cmd "attach '$db' as tpch (read_only)" < "$here/load.sql")
for csv in "$dir"/csv/*.csv; do
    name=$(basename "$csv" .csv)
    "$@" "$csv" "$dir/$name"
    rm "$csv"
done
rmdir "$dir/csv"
