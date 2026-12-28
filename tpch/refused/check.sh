#!/usr/bin/env bash
# Checks that antt refuses each file of this folder, for the reason in its second line.
#   tpch/refused/check.sh ANTT PROJECT    PROJECT: a folder with an antt-project.json for tpch/specs
# They stand outside of specs/, as every module of a library has to pass.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd) antt=$1 project=$(cd "$2" && pwd)
work=$(mktemp -d); trap 'rm -r "$work"' EXIT
jq --arg p "$project" '{name: "refused", src: ".", mounts: (.mounts | with_entries(if .value == "." then .value = $p else . end)),
    "native-extensions": .["native-extensions"]}' "$project/antt-project.json" > "$work/antt-project.json"
bad=0
for f in "$here"/*.antt; do
    cp "$f" "$work/Lib.antt"
    reason=$(sed -n 2p "$f"); reason=${reason#-- }; rc=0
    said=$(cd "$work" && "$antt" check Lib.antt 2>&1) || rc=$?
    if [ "$rc" = 0 ] || [[ $said != *"$reason"* ]]; then
        echo "$f: not refused with \"$reason\" (exit $rc):"; echo "$said"; bad=1
    else echo "$(basename "$f"): refused"; fi
done
exit "$bad"
