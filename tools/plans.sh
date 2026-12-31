#!/usr/bin/env bash
# The steps of tools/plans.bzl. STEP ANTT CACHE OUT MODULE NAMES LIBRARY=SOURCES.. computes names of MODULE, a file of the last library's specs:
#   elaborate  writes to the folder CACHE what antt has checked of the modules named, and of all that they import
#   plan       writes the text of the plan N to OUT; a fault of the plan stops it, with the fault
#   ends       writes to OUT what stands before the plans N,.. in their file, and to OUT.end what stands behind them, as Print.antt says
#   equal      fails unless each name gives verdicts, and all of them are `equal`
#   empty      fails unless each name gives an empty list
# Nothing here is trusted: a plan is a program's text, which Rattle checks against steps/plan's types when it compiles it.
set -euo pipefail
step=$1 antt=$PWD/$2 out=$PWD/$4 here=$PWD
work=$(mktemp -d "${TEST_TMPDIR:-$PWD}/work.XXXXXX")
trap 'rm -rf "$work"' EXIT
stop() { echo "tools/plans.sh $step: $1" >&2; exit 1; }

cache=$PWD/$3 module=$5
IFS=, read -ra names <<< "$6"
shift 6
# The libraries come with dependencies first, and each mounts those before it.
mounts=
project() { # NAME SOURCES OWN_MOUNT
    mkdir -p "$work/$1"
    printf '{"name": "%s", "src": "%s", "mounts": {%s%s}, "native-extensions": ["nat", "char", "string"]}\n' \
        "${1//[^a-zA-Z_]/}" "$2" "$mounts" "$3" > "$work/$1/antt-project.json"
}
for word; do
    library=${word%%=*} specs=$here/${word#*=}
    project "$library" "$specs" "\"$library\": \".\""
    mounts+="\"$library\": \"$work/$library\", "
done
mounts=${mounts%, }
mkdir "$work/cache" "$work/listed"
project listing "$work/listed" ""
export ANTT_CACHE_DIR=$work/cache
# antt takes a cached module only at the limit that it was checked with, so every step has this one.
limits=(--process-memory 12GiB --step-limit 4000000000)

if [[ $step == elaborate ]]; then
    cd "$work/$library"
    for name in "${names[@]}"; do
        said=$("$antt" check "${limits[@]}" "$specs/$name.antt" 2>&1) || { echo "$said" >&2; exit 1; }
    done
    find "$work/cache" -name '*.oantt' -exec mv -t "$cache" {} +
    exit
fi
find -L "$cache" -name '*.oantt' -exec ln -st "$work/cache" {} +

# What `antt nf` prints for a name of FILE, a file of the project PROJECT.
computed() { # PROJECT FILE NAME
    (cd "$work/$1" && "$antt" nf "${limits[@]}" --whole "$2" "$3" 2> "$work/said") || { cat "$work/said" >&2; stop "$3 isn't computed"; }
}
# The same for a string, which is all that may be printed.
text() { # PROJECT FILE NAME
    computed "$@" > "$work/printed"
    jq -ers 'if length == 1 and (.[0] | type) == "string" then .[0] else error("not one text") end' "$work/printed" || stop "$3 is no text"
}
# Whether that is the empty list, whose name antt writes with its module where the file doesn't import it.
none() { [[ $1 =~ ^(std\.List\.)?\[\]$ ]]; }
case $step in
plan)
    faults=$(computed "$library" "$specs/$module.antt" "f$names")
    none "$faults" || stop "the plan of Q$names has faults: $faults"
    text "$library" "$specs/$module.antt" "t$names" > "$out"
    grep -q "^pub static p$names: Steps = " "$out" || stop "$(cat "$out")"
    ;;
ends)
    listed=$(printf '"p%s", ' "${names[@]}")
    printf 'from Prim.Native.String use String\nfrom %s.Print use file-ends\nfrom std.List use List, [], ◌∷◌\n\npub ends : String\nends = file-ends [ %s ]\n' \
        "$library" "${listed%, }" > "$work/listed/Lib.antt"
    text "$library" "$specs/Print.antt" file-begins > "$out"
    text listing "$work/listed/Lib.antt" ends > "$out.end"
    ;;
equal)
    for name in "${names[@]}"; do
        found=$(computed "$library" "$specs/$module.antt" "$name")
        # A verdict is a constructor, with what it holds behind it.
        kinds=$(grep -oE '\b(equal|differs|fails|no-plan|no-rows)\b' <<< "$found" | sort -u) || stop "$name has no verdict: $found"
        [[ $kinds == equal ]] || stop "$name: $found"
        echo "$name: equal"
    done
    ;;
empty)
    for name in "${names[@]}"; do
        found=$(computed "$library" "$specs/$module.antt" "$name")
        none "$found" || stop "$name: $found"
        echo "$name: none"
    done
    ;;
*) stop "no such step" ;;
esac
