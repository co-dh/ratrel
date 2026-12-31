#!/usr/bin/env bash
# Takes ANTT LIMIT PROGRAM ARGUMENT.. and runs the program. Of a crate's .dev it also measures the goals, which the check keeps as terms
# before it proves them: it names the longest, and stops the check if that is over LIMIT characters. A type that holds a whole calculation
# as its parameter is written out in every goal about it, and the prover then works for half an hour with nothing to see.
set -euo pipefail
antt=$1 limit=$2
shift 2
[[ $1 == *.dev ]] || exec "$@"

# Writes for each checked file the length of each of its goals, written out in full; - for one that antt finds too long to write out. Each
# has its own answer in $work/lengths, also where it states no goal: lines of two processes in one file would be cut into each other.
lengths() {
    local file rc own
    own=$(mktemp -d "$work/XXXXXX")
    for file; do
        "$antt" print --json "$file" | jq -r '.holds[].name | select(endswith("-goal"))' > "$own/names" \
            || { echo "goals: the names in $file can't be read" >&2; return 1; }
        [[ -s $own/names ]] || { : > "$work/lengths/$file"; continue; }
        rc=0
        "$antt" print "$file" > "$own/listing" 2> "$own/said" || rc=$?
        # 3: some item is too long to write out, and stands in a comment.
        [[ $rc == 0 || $rc == 3 ]] || { cat "$own/said" >&2; return 1; }
        # An item begins in the first column, with its module's name and its own (antt/docs/listing.md).
        gawk -v module="$(basename "$file" .oantt)" '
            NR == FNR { goals["\"" module "." $0 "\""] = $0; next }
            /^--/ { next }
            /^[^ \t]/ { at = ($1 in goals) ? goals[$1] : "" }
            at != "" { length_of[at] += length($0) + 1 }
            END { for (g in goals) print (goals[g] in length_of) ? length_of[goals[g]] : "-", goals[g] }
        ' "$own/names" "$own/listing" > "$own/lengths" || { echo "goals: the goals of $file can't be measured" >&2; return 1; }
        mv "$own/lengths" "$work/lengths/$file"
    done
    rm -r "$own"
}
export -f lengths

# Fails if a goal is over the limit, or can't be measured. Errexit is off here, as in all that stands before `||`.
check() {
    local longest
    # The module of the goals names its parts; older parts can lie beside them.
    "$antt" print --json "$needs" | jq -r '.module as $m | $m, (.imports[].module | select(startswith($m + ".")))' > "$work/modules" || return 1
    (cd "$cache"; sed 's/$/.oantt/' "$work/modules" | tr '\n' '\0' | xargs -0 -n 4 -P "$(nproc)" bash -c 'set -euo pipefail; lengths "$@"' _) \
        || { echo "goals: the goals of $crate can't be measured" >&2; return 1; }
    # The modules are asked for and not the answers, so that a missing answer is an error.
    (cd "$work/lengths"; sed 's/$/.oantt/' "$work/modules" | tr '\n' '\0' | xargs -0 cat --) > "$work/all" \
        || { echo "goals: a module of $crate has no answer" >&2; return 1; }
    gawk '!/^(-|[0-9]+) [^ ]+$/ { print "goals: no length and name of a goal: " $0; bad = 1; exit } END { exit bad }' "$work/all" >&2 || return 1
    [[ -s $work/all ]] || { echo "goals: $crate has none"; return 0; }
    longest=$(sed 's/^-/inf/' "$work/all" | sort -rg | sed -n 1p)
    echo "goals: the longest of $(wc -l < "$work/all") in $crate has ${longest%% *} characters (limit $limit): ${longest#* }"
    [[ ${longest%% *} != inf ]] && ((${longest%% *} <= limit)) && return 0
    echo "goals: $crate has goals over the limit of $limit characters. A type in them holds too much: name the parts that it needs." >&2
    sed 's/^-/inf/' "$work/all" | sort -rg | gawk -v limit="$limit" '$1 == "inf" || $1 > limit { print "  " $0 } NR == 10 { exit }' >&2
    return 1
}

cache=$1.state/theorem.cache crate=$(basename "$1" .dev)
work=$(mktemp -d)
export antt work
trap 'rm -rf "$work"' EXIT
mkdir "$work/lengths"
touch "$work/began"

find_needs() { needs=$(find "$cache" -maxdepth 1 -name '*-crate-needs.oantt' "$@"); }

# A group of its own, so that the prover stops with the script that started it.
set -m
"$@" &
run=$! checked=
set +m
trap 'kill -- "-$run"; exit 130' INT TERM
while kill -0 "$run" 2> /dev/null; do
    sleep 1
    [[ -z $checked && -d $cache ]] || continue
    find_needs -newer "$work/began"
    [[ -n $needs ]] || continue
    checked=1
    check || { if kill -0 -- "-$run" 2> /dev/null; then kill -- "-$run"; fi; wait "$run" || true; exit 1; }
done
rc=0
wait "$run" || rc=$?
if [[ -z $checked ]]; then
    [[ -d $cache ]] && find_needs || needs=
    # A crate that is refused before its goals are stated has none to measure.
    if [[ -n $needs ]]; then check || exit 1; else echo "goals: none were stated for $crate"; fi
fi
exit "$rc"
