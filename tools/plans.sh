#!/usr/bin/env bash
# The steps of tools/plans.bzl. STEP ANTT CACHE OUT MODULE NAMES LIBRARY=SOURCES.. computes names of MODULE, a file of the last library's specs:
#   elaborate  writes to the folder CACHE what antt has checked of the modules named, and of all that they import
#   plan       writes the text of the plan N to OUT; a fault of the plan stops it, with the fault
#   ends       writes to OUT what stands before the plans N,.. in their file, and to OUT.end what stands behind them, as steps/lower's Print.antt says
#   test       fails unless each name passes; test=SECONDS prints the time and the memory of each too, and fails where one takes longer
#   tables     writes to OUT the module Tables that says the records of MODULE, a schema, by the names of their fields
#   prove      fails unless antt admits each declaration of the modules named, which stand beside MODULE
# A plan and a test are a value of steps/meaning's Judged: `passes` with a text, or what is wrong.
# Nothing here is trusted: a plan is a program's text, which Rattle checks against steps/plan's types when it compiles it.
set -euo pipefail
limit=
[[ $1 != test=* ]] || limit=${1#test=}
step=${1%%=*} antt=$PWD/$2 out=$PWD/$4 here=$PWD tools=$(realpath "$(dirname "$0")")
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
    if [[ $library == Rattle.steps_lower.specs ]]; then lower=$specs; fi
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
if [[ -d $cache ]]; then find -L "$cache" -name '*.oantt' -exec ln -st "$work/cache" {} +; fi

# What `antt nf` prints for a name of FILE, a file of the project PROJECT.
computed() { # PROJECT FILE NAME
    (cd "$work/$1" && ${limit:+/usr/bin/time -o "$work/took" -f '%e %M'} "$antt" nf "${limits[@]}" --whole "$2" "$3" 2> "$work/said") || { cat "$work/said" >&2; stop "$3 isn't computed"; }
}
# The text of a string that antt printed, which JSON writes in the same way.
text() { jq -ers 'if length == 1 and (.[0] | type) == "string" then .[0] else error("not one text") end' || stop "$1 is no text"; }
passed() { # NAME
    local found
    found=$(computed "$library" "$specs/$module.antt" "$1")
    [[ $found == "passes "* ]] || stop "$1: $found"
    text "$1" <<< "${found#passes }"
}
case $step in
plan) passed "t$names" > "$out" ;;
ends)
    listed=$(printf '"p%s", ' "${names[@]}")
    printf 'from Prim.Native.String use String\nfrom %s.Print use file-ends\nfrom std.List use List, [], ◌∷◌\n\npub ends : String\nends = file-ends [ %s ]\n' \
        Rattle.steps_lower.specs "${listed%, }" > "$work/listed/Lib.antt"
    computed Rattle.steps_lower.specs "$lower/Print.antt" file-begins | text file-begins > "$out"
    computed listing "$work/listed/Lib.antt" ends | text ends > "$out.end"
    ;;
test)
    for name in "${names[@]}"; do
        said=$(passed "$name")
        if [[ $limit ]]; then
            read -r seconds kib < "$work/took"
            echo "$name $seconds s $((kib / 1024)) MB: $said"
            awk "BEGIN { exit !($seconds <= $limit) }" || stop "$name takes more than $limit seconds"
            continue
        fi
        echo "$name passes${said:+, but outside a pass these lines go by the rows of a table: $said}"
    done
    ;;
tables)
    # antt keeps what it checked of a module that another one imports, not of the file that it is asked for.
    echo "use $library.$module as schema" > "$work/listed/Lib.antt"
    (cd "$work/listing" && "$antt" check "${limits[@]}" "$work/listed/Lib.antt" > "$work/said" 2>&1) || { cat "$work/said" >&2; stop "$module isn't checked"; }
    "$antt" print --json "$work/cache/${library//[^a-zA-Z_]/}.$module.oantt" > "$work/schema.json"
    jq -r --arg schema "$library.$module" -f "$tools/schema.jq" "$work/schema.json" > "$out"
    ;;
prove)
    cd "$work/$library"
    for name in "${names[@]}"; do "$antt" check "${limits[@]}" "$specs/$name.antt"; done
    ;;
*) stop "no such step" ;;
esac
