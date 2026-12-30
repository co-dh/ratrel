#!/usr/bin/env bash
# usage: ran.sh query=17,21 project=ANTT-PROJECT.json antt=ANTT [draft=FILE] [out=DIR]
# Holds what the kernels of each query do against its plan: the passes over each stored table, the sets and tables made of keys, and the guesses
# of how many keys there are. A way that gave up, for which another ran, is always a difference. Without query= all 22. The draft runs once a
# query, at scale 1 on one thread, where every event has its piece.
# The counts go into out/specs/Lib.antt, which RanTest.antt of tpch/brackets compares by the jobs that give the plan its price. The file is made
# anew each time and is not to be committed. A query that isn't its plan is printed with the plan's number, the run's, and the pieces of both.
# It ends with 1 where the queries that are their plan aren't those that `passing` of RanTest.antt names.
# project= is the project file of //tpch/brackets, whose mounts are used. draft= was built with --define=told=1; without it, $BUILD builds it.
set -euo pipefail
BUILD=${BUILD:-bazel}
here=$(cd "$(dirname "$0")" && pwd)
. "$here/data.sh"
die() { echo "ran.sh: $*" >&2; exit 2; }
query=$(seq -s, 22) project= antt= draft= out=
for a; do
    case $a in
        query=?* | project=?* | antt=?* | draft=?* | out=?*) printf -v "${a%%=*}" %s "${a#*=}" ;;
        *) sed -n '2s/^# //p' "$0" >&2; die "$a is no NAME=VALUE of these" ;;
    esac
done
[ -f "$project" ] && [ -x "$antt" ] || { sed -n '2s/^# //p' "$0" >&2; die "project= and antt= are needed"; }
[[ $query =~ ^[0-9]+(,[0-9]+)*$ ]] || die "query=$query is no list of numbers"
dir=$DATA/symbols/sf1
[ -d "$dir" ] || die "no tables in $dir"
if [ -z "$draft" ]; then
    cd "$here/../.."
    "$BUILD" build --define=told=1 //bench/draft/q3spec:q3spec_draft >&2
    draft=$PWD/bazel-bin/bench/draft/q3spec/q3spec_draft
fi
grep -q 'a draft that reports what it does' "$draft" || die "$draft was not built with --define=told=1"
[ -n "$out" ] || out=$(mktemp -d -p "${TMPDIR:-/data/tmp}" ran.XXXXXX)
mkdir -p "$out/specs"
of=${project%/*}
# A mount that is a relative path starts at the folder of its project file.
jq --arg of "$(cd "$of" && pwd)" '
    (.mounts | map_values(if startswith("/") then . else $of + "/" + . end)) as $m
    | {name: "ran", src: "specs", mounts: ($m + {"Rattle.tpch_brackets.specs": $of}),
       "native-extensions": .["native-extensions"]}' "$project" > "$out/antt-project.json"
{
    cat <<'EOF'
-- What a run did beside its plan, written by bench/draft/ran.sh for one check. Not to be committed.
use native.Decide
from Prim.Native.Nat use ℕ
from Rattle.code.specs.Pieces use mark
from Rattle.codecol.specs.Ran use Beside, cells, climb, found, gave-up, guessed, pass, ran, search, set, table
from Rattle.q3spec_programs.specs.Units use as-long
from Rattle.rel.specs.Run.Has use has
from Rattle.rel.specs.Typed use Obj, P, ◌⊗◌
use Rattle.tpch_brackets.specs.RanTest as plans
from std.Bool use true
from std.List use [], ◌∷◌
from std.Option use none, some
from std.Path use refl, ◌≡◌

mod _ (ok : (A B : Obj) (k : ℕ) → has (P (A ⊗ B)) (mark k) ≡ true) where
EOF
    for n in ${query//,/ }; do
        rm -f "$out/p$n"
        rc=0
        (ulimit -v 4000000; TOLD_RAN=$out/p$n exec timeout 20 "$draft" "p$n" "$dir" 1 1) > "$out/p$n.rows" 2> "$out/p$n.told" || rc=$?
        [ $rc = 0 ] || die "p$n ended with $rc: $(tail -c 300 "$out/p$n.told")"
        [ -s "$out/p$n" ] || die "p$n told no count"
        printf '\n  abbrev beside%s : Beside\n  beside%s = plans.against%s ok (\n' "$n" "$n" "$n"
        sed 's/^/  /' "$out/p$n"
        printf '    [])\n'
    done
    printf '\n  as-recorded : plans.unrecorded ok ('
    for n in ${query//,/ }; do printf '(%s, beside%s) ∷ ' "$n" "$n"; done
    printf '[]) ≡ []\n  unfolding as-long native.Decide.ℕ_discrete std.List.any\n  as-recorded = refl\n'
} > "$out/specs/Lib.antt"
cd "$out"
echo "$out"
rc=0
"$antt" check specs/Lib.antt > "$out/check.log" 2>&1 || rc=$?
for n in ${query//,/ }; do
    "$antt" nf --whole specs/Lib.antt "beside$n" > "$out/beside$n" 2> "$out/beside$n.err" || die "the comparison of Q$n has no value: $(head -c 600 "$out/beside$n.err")"
    sed 's/Rattle\.codecol\.specs\.Ran\.//g; s/^λ ok\. //' "$out/beside$n"
    echo
done
[ $rc = 0 ] || echo "ran.sh: these runs aren't as \`passing\` of RanTest.antt says, or the check failed: $out/check.log" >&2
exit $rc
