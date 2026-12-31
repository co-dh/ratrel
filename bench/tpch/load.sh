#!/usr/bin/env bash
# usage: load.sh DB DIR ENGINE
# Makes the column files DIR/TABLE and the words DIR/symbols of all Symbol columns from DuckDB's TPC-H database DB, by `ENGINE load`, and checks
# them with check.sh. ENGINE is engine_run. DIR must be new, so that no folder mixes the files of two runs. The CSVs stay where a step fails.
set -euo pipefail
[ $# -eq 3 ] || { sed -n '2,4s/^# \{0,1\}//p' "$0" >&2; exit 2; }
db=$(realpath -e "$1") engine=$(realpath -e "$3") here=$(dirname "$(realpath "$0")")
mkdir "$2"
dir=$(realpath "$2")
mkdir "$dir/csv"
# DuckDB's `copy` takes a path from its folder, and a database in memory is enough for the types.
(cd "$dir" && duckdb -bail -cmd "attach '$db' as tpch (read_only)" -cmd ".read '$here/load.sql'" -c ".read '$here/csv.sql'")
for csv in "$dir"/csv/*.csv; do
    "$engine" load "$csv" "$dir/$(basename "$csv" .csv)"
done
"$here/check.sh" "$db" "$dir" "$engine"
rm "$dir"/csv/*.csv
rmdir "$dir/csv"
