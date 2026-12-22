#!/usr/bin/env bash
# Takes ANTT OUT PROOFS CRATE PROGRAM,.. LIBRARY=SOURCES.., and writes each program of CRATE's specs as a Rattle function,
# with the proof that it has its type.
# PROGRAM/frame is a program with one parameter, a finite relation, and its function takes the set of that relation's pairs.
# Nothing here is trusted: each function's contract names the program, so a wrong one is refused when CRATE is proved.
set -euo pipefail
antt=$PWD/$1 out=$PWD/$2 proofs=$PWD/$3 crate=$4
IFS=, read -ra programs <<< "$5"
shift 5
work=$(mktemp -d "$PWD/work.XXXXXX")
trap 'rm -rf "$work"' EXIT

# The libraries come with dependencies first, and each mounts those before it.
mounts=
project() { # NAME SOURCES OWN_MOUNT
    mkdir -p "$work/$1"
    printf '{"name": "%s", "src": "%s", "mounts": {%s%s}, "native-extensions": ["nat", "char", "string"]}\n' \
        "${1//[^a-zA-Z_]/}" "$2" "$mounts" "$3" > "$work/$1/antt-project.json"
}
for word; do
    name=${word%%=*}
    project "$name" "$PWD/${word#*=}" "\"$name\": \".\""
    mounts+="\"$name\": \"$work/$name\", "
done
mkdir "$work/listed" "$work/cache"
mounts=${mounts%, }
project listing "$work/listed" ""

{
    # antt nf prints a name that is imported here without its module, as program! reads it. A name with arguments may keep
    # its module, as the `pair` and `cons` of values do; one without arguments may not, so it is imported from one module.
    printf 'from Rattle.rel.specs.Untyped use\n    Tm, app, asc, at, comp, cons, conv, diff, div, dom, est, foldl, foldr, geq, id, join, lam, last, lit, lt, meet, mem, minus, nu, outl, outr, pair, plus, range, splitAt, tab\nfrom Rattle.rel.specs.Values use Val, int, nil, one\n'
    printf 'from Rattle.rel.specs.Untyped use loop, loopʳ, op\nfrom Rattle.rel.specs.Words use Op\nfrom Rattle.rel.specs.Kernel.Op use add, divide, greater, idiv, imod, lesser, mul, sub\nfrom Rattle.rel.specs.Typed use erase\nfrom RattleIntegers.Integer use negsuc, pos\nuse Rattle.%s.specs as specs\n' "$crate"
    cat << 'END'

from Rattle.rel.specs.Typed use Obj, f64, has, long, ◌⊕◌, ◌⊗◌, ◌⟶◌
use Rattle.rel.specs.Typed as typed
from std.Bool use true
from std.Path use ◌≡◌

-- An object as object! reads it: the constructors have the names of Rattle's types.
pub data Object : Type 0 where
  Unit : Object
  Long : Object
  Float : Object
  Pair : Object → Object → Object
  List : Object → Object
  Set : Object → Object
  Sum : Object → Object → Object
  NonEmpty : Object → Object
  -- An object that Rattle has no type for: object! has no rule for it, so the crate does not build.
  NoType : Object

abbrev pub object : Obj → Object
object Obj.one = Unit
object long = Long
object f64 = Float
object (A ⊗ B) = Pair (object A) (object B)
object (Obj.L A) = List (object A)
object (Obj.P A) = Set (object A)
object (A ⊕ B) = Sum (object A) (object B)
object (Obj.L⁺ A) = NonEmpty (object A)
object _ = NoType

abbrev pub from-of : {A B : Obj} → A ⟶ B → Object
from-of {A} _ = object A

abbrev pub to-of : {A B : Obj} → A ⟶ B → Object
to-of {B = B} _ = object B

abbrev pub On-frame : {A B C D : Obj} → (A ⟶ B → C ⟶ D) → Type 0
On-frame {A} {B} _ = (v : Val) → has (Obj.P (A ⊗ B)) v ≡ true → Tm

abbrev pub on-frame : {A B C D : Obj} (f : A ⟶ B → C ⟶ D) → On-frame f
on-frame f v ok = erase (f (typed.tab v ok))

abbrev pub frame-of : {A B C D : Obj} → (A ⟶ B → C ⟶ D) → Object
frame-of {A} {B} _ = Set (Pair (object A) (object B))

abbrev pub starts-of : {A B C D : Obj} → (A ⟶ B → C ⟶ D) → Object
starts-of {C = C} _ = object C

abbrev pub ends-of : {A B C D : Obj} → (A ⟶ B → C ⟶ D) → Object
ends-of {D = D} _ = object D
END
    for word in "${programs[@]}"; do
        name=${word%/frame}
        if [[ $word == */frame ]]; then
            printf '\nabbrev pub listed-%s : On-frame specs.%s\nlisted-%s = λ frame ok. on-frame specs.%s frame ok\n' "$name" "$name" "$name" "$name"
            printf '\nabbrev pub frame-%s : Object\nframe-%s = frame-of specs.%s\n' "$name" "$name" "$name"
            printf '\nabbrev pub from-%s : Object\nfrom-%s = starts-of specs.%s\n' "$name" "$name" "$name"
            printf '\nabbrev pub to-%s : Object\nto-%s = ends-of specs.%s\n' "$name" "$name" "$name"
            continue
        fi
        printf '\nabbrev pub listed-%s : Tm\nlisted-%s = erase specs.%s\n' "$name" "$name" "$name"
        printf '\nabbrev pub from-%s : Object\nfrom-%s = from-of specs.%s\n' "$name" "$name" "$name"
        printf '\nabbrev pub to-%s : Object\nto-%s = to-of specs.%s\n' "$name" "$name" "$name"
    done
} > "$work/listed/Lib.antt"

export ANTT_CACHE_DIR=$work/cache
cd "$work/listing"
said=$("$antt" check "$work/listed/Lib.antt" 2>&1) || { echo "$said" >&2; exit 1; }

shown() {
    "$antt" nf --whole "$work/listed/Lib.antt" "$1" 2> "$work/nf.log" || { cat "$work/nf.log" >&2; exit 1; }
}

{
    printf '//! Written by tools/programs.sh from the specs of this crate.\n\n'
    printf '#![targets("x86_64-linux")]\n#![total]\n\nuse rel::{object, program, Program, Shared, Tm, Value};\nuse std::sync::Arc;\n\nghost { from Rattle.rel.specs.Typed use erase };\nghost { use Rattle.rel.specs.Typed as typed };\n'
    for word in "${programs[@]}"; do
        name=${word%/frame}
        term=$(shown "listed-$name")
        # Rust has no token for these operators, and `@object` tells an object from a term by its place.
        term=${term//⊗/*} term=${term//⊕/+} term=${term//L⁺/NonEmpty} term=${term//loopʳ/loopr} term=${term//typed./}
        from=$(shown "from-$name")
        to=$(shown "to-$name")
        if [[ $word == */frame ]]; then
            printf '\nfn %s_term(frame: &Arc<Value>) -> Tm\n    ensures { (ok : _) → result ≡ erase (specs.%s (typed.tab frame.now ok)) }\n{\n    program!(%s)\n}\n' "$name" "$name" "${term#λ frame ok. }"
            printf '\npub fn %s(frame: &Shared<object!(%s)>) -> Program<object!(%s), object!(%s)>\n    ensures { (ok : _) → result ≡ erase (specs.%s (typed.tab frame.now ok)) }\n{\n    Program::new(%s_term(frame.value()))\n}\n' \
                "$name" "$(shown "frame-$name")" "$from" "$to" "$name" "$name"
            continue
        fi
        printf '\nfn %s_term() -> Tm\n    ensures { result ≡ erase specs.%s }\n{\n    program!(%s)\n}\n' "$name" "$name" "$term"
        printf '\npub fn %s() -> Program<object!(%s), object!(%s)>\n    ensures { result ≡ erase specs.%s }\n{\n    Program::new(%s_term())\n}\n' \
            "$name" "$from" "$to" "$name" "$name"
    done
} > "$out"

{
    printf 'from RattleGenerated.Prelude use ThisTarget\nmod proofs ⦃this_target : ThisTarget⦄ where\n\n'
    printf 'from Rattle.core.specs.Lemmas.Auto use auto\nuse Rattle.rel.specs.Typed as typed\nuse Rattle.%s.crate.needs as needs\nuse Rattle.%s.specs as specs\n' "$crate" "$crate"
    printf '\npub ruleset default_tactic = (auto)\n'
    for word in "${programs[@]}"; do
        name=${word%/frame}
        printf '\npub %s-new-requires {𝓁} : needs.%s-new-requires-goal {𝓁}\n' "$name" "$name"
        # A shared frame knows that its value has the object, which `tab` asks for.
        if [[ $word == */frame ]]; then
            printf '%s-new-requires known =\n  let ok = known.value.ensures.has in ∣ (specs.%s (typed.tab known.value.result.now ok), known.%s_term.ensures.value ok) ∣₁\n' "$name" "$name" "$name"
            continue
        fi
        printf '%s-new-requires known = ∣ (specs.%s, known.%s_term.ensures.value) ∣₁\n' "$name" "$name" "$name"
    done
} > "$proofs"
