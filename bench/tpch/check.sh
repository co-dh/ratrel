#!/usr/bin/env bash
# usage: check.sh DB DIR ENGINE
# Whether the column files that load.sh made in DIR have the rows of DuckDB's TPC-H database DB: each column as many, with the same sum, a text
# with as many bytes. `ENGINE check` names each that differs, and DuckDB's figures stay in DIR.sums.
set -euo pipefail
[ $# -eq 3 ] || { sed -n '2,4s/^# \{0,1\}//p' "$0" >&2; exit 2; }
db=$(realpath -e "$1") dir=$(realpath -e "$2") engine=$(realpath -e "$3") here=$(dirname "$(realpath "$0")")
duckdb -no-agent -bail -cmd "attach '$db' as tpch (read_only)" -cmd ".read '$here/load.sql'" \
    -c "copy (from sums) to '$dir.sums' (delimiter '\t', quote '')"
"$engine" check "$dir" "$dir.sums"
