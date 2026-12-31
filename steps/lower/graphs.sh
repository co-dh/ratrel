#!/bin/sh
# One line a query: exit code, seconds, megabytes, and what GraphAll.antt says of it. Fails where a query has no graph or takes more than 4 seconds.
#
#     graphs.sh ANTT PROJECT [NUMBER ...]      PROJECT is a directory with the antt-project.json of steps/lower/specs
antt=$1; project=$2; shift 2
[ $# -gt 0 ] || set -- 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22
file=$(dirname "$(realpath "$0")")/specs/GraphAll.antt
cd "$project" || exit 2
out=$(mktemp) || exit 2
trap 'rm -f "$out" "$out.time"' EXIT
bad=0
for n in "$@"; do
    /usr/bin/time -f '%x %e %M' -o "$out.time" "$antt" nf --process-memory 3GiB "$file" "g$n" > "$out" 2>&1
    read -r rc seconds kib <<EOF
$(tail -n 1 "$out.time")
EOF
    said=$(grep -v ': note:' "$out" | tr '\n' ' ' | sed 's/[A-Za-z_0-9.]*\.specs\.\([A-Za-z]*\.\)*//g')
    echo "Q$n rc $rc $seconds s $((kib / 1024)) MB $said"
    case "$rc $said" in "0 graph-with"*) ;; *) bad=1 ;; esac
    awk "BEGIN { exit !($seconds <= 4) }" || { echo "Q$n takes more than 4 seconds"; bad=1; }
done
exit $bad
