#!/usr/bin/env bash
# Takes ANTT OUT PROOFS CRATE PROGRAM,.. NATIVE,.. LIBRARY=SOURCES.., and writes each program of CRATE's specs as a Rattle function,
# with the proof that it has its type.
# PROGRAM/frame is a program with one parameter, a finite relation, and its function takes the set of that relation's pairs.
# Each further /frame is one more such parameter.
# NATIVE is a compiled program of CRATE's specs/Native.antt, `A ⇀ B`, and its type of the same name in `native` runs it on
# machine values.
# Nothing here is trusted: each function's contract names the program, so a wrong one is refused when CRATE is proved.
set -euo pipefail
antt=$PWD/$1 out=$PWD/$2 proofs=$PWD/$3 crate=$4
IFS=, read -ra programs <<< "$5"
IFS=, read -ra natives <<< "$6"
shift 6
work=$(mktemp -d "$PWD/work.XXXXXX")
trap 'rm -rf "$work"' EXIT

# Splits a word of the program list into the program's name and the suffixes of its frames' names: "", 2, 3 …
parameters() { # PROGRAM/frame/frame…
    name=${1%%/*} frames=()
    local rest=${1#"$name"}
    while [[ $rest == /frame* ]]; do
        frames+=("$((${#frames[@]} + 1))")
        rest=${rest#/frame}
    done
    [[ -z $rest ]] || { echo "$1: a program is NAME, NAME/frame, NAME/frame/frame …" >&2; exit 1; }
    ((${#frames[@]} == 0)) || frames[0]=
}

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
    ((${#natives[@]} == 0)) || printf 'pub mod Native\n'
    # antt nf prints a name that is imported here without its module, as program! reads it. A name with arguments may keep
    # its module, as the `pair` and `cons` of values do; one without arguments may not, so it is imported from one module.
    printf 'from Rattle.rel.specs.Untyped use\n    Tm, app, asc, at, comp, cons, conv, diff, div, dom, est, foldl, foldr, geq, id, join, lam, last, lit, lt, meet, mem, minus, nu, outl, outr, pair, plus, range, splitAt, tab\nfrom Rattle.rel.specs.Values use Val, int, nil, one\n'
    printf 'from Rattle.rel.specs.Untyped use loop, loopʳ, op\nfrom Rattle.rel.specs.Words use Op\nfrom Rattle.rel.specs.Kernel.Op use add, divide, facos, fabs, fasin, fatan, fcos, fexp, ffloor, flog, fneg, fround, fsin, fsqrt, ftan, greater, idiv, imod, lesser, mul, sub\nfrom Rattle.rel.specs.Typed use erase\nfrom RattleIeee.Float use binary32, binary64\nfrom RattleIntegers.Integer use negsuc, pos\nuse Rattle.%s.specs as specs\n' "$crate"
    cat << 'END'

from Rattle.rel.specs.Kernel.Value use QAtomicType, u1, u8, i16, i32, i64, f32, f64, char, i8, sym, date, datetime
from Rattle.rel.specs.Typed use Obj, atom, has, ◌⊕◌, ◌⊗◌, ◌⟶◌
use Rattle.rel.specs.Typed as typed
from std.Bool use true
from std.Path use refl, ◌≡◌

-- An object as object! reads it: the constructors have the names of Rattle's types.
pub data Object : Type 0 where
  Unit : Object
  Atom : QAtomicType → Object
  Pair : Object → Object → Object
  List : Object → Object
  Set : Object → Object
  Sum : Object → Object → Object
  NonEmpty : Object → Object
  -- An object that Rattle has no type for: object! has no rule for it, so the crate does not build.
  NoType : Object

abbrev pub object : Obj → Object
object Obj.one = Unit
object (atom t) = Atom t
object (A ⊗ B) = Pair (object A) (object B)
object (Obj.L A) = List (object A)
object (Obj.P A) = Set (object A)
object (A ⊕ B) = Sum (object A) (object B)
object (Obj.L⁺ A) = NonEmpty (object A)
object _ = NoType

abbrev pub from-of : {A B : Obj} → (A ⟶ B) → Object
from-of {A} _ = object A

abbrev pub to-of : {A B : Obj} → (A ⟶ B) → Object
to-of {B = B} _ = object B

abbrev pub On-frame : {A B : Obj} {T : Type 0} → ((A ⟶ B) → T) → Type 0 → Type 0
On-frame {A} {B} _ S = (v : Val) → has (Obj.P (A ⊗ B)) v ≡ true → S

abbrev pub frame-of : {A B : Obj} {T : Type 0} → ((A ⟶ B) → T) → Object
frame-of {A} {B} _ = Set (Pair (object A) (object B))

-- Stands for a parameter where only the objects of a program matter.
abbrev pub blank : {A B : Obj} → (A ⟶ B)
blank = typed.tab nil refl
END
    for word in "${programs[@]}"; do
        parameters "$word"
        applied=specs.$name type= ends= binders= tables=
        for i in "${frames[@]}"; do
            printf '\nabbrev pub frame%s-%s : Object\nframe%s-%s = frame-of (%s)\n' "$i" "$name" "$i" "$name" "$applied"
            type+="On-frame ($applied) (" ends+=")" binders+=" frame$i ok$i" tables+=" (typed.tab frame$i ok$i)" applied+=" blank"
        done
        printf '\nabbrev pub listed-%s : %sTm%s\nlisted-%s = %serase (specs.%s%s)\n' \
            "$name" "$type" "$ends" "$name" "${binders:+λ$binders. }" "$name" "$tables"
        printf '\nabbrev pub from-%s : Object\nfrom-%s = from-of (%s)\n' "$name" "$name" "$applied"
        printf '\nabbrev pub to-%s : Object\nto-%s = to-of (%s)\n' "$name" "$name" "$applied"
    done
} > "$work/listed/Lib.antt"

# The words of `⇀` share names with those of `Tm`, so these programs have a file of their own.
if ((${#natives[@]})); then
    {
        printf 'use Rattle.%s.specs.Native as specs\n' "$crate"
        cat << 'END'
use Rattle.rel.specs.Native as words
from Rattle.rel.specs.Native use ◌⇀◌
from Rattle.rel.specs.Run.Core use L, Obj, PF, atom, fix, long, one, ◌⊗◌
from RattleIntegers.Integer use negsuc, pos, ℤ
from Prim.Native.Nat use zero

-- An object as native_data! reads it. The members of a list that a program makes stand in a `Vec`.
pub data Data : Type 0 where
  Unit : Data
  Long : Data
  Prod : Data → Data → Data
  Stack : Data → Data
  Tree : Data → Data
  -- An object that Rattle has no type for: native_data! refuses it, so the crate does not build.
  NoData : Data

abbrev pub held : Obj → Data
held one = Unit
held long = Long
held (A ⊗ B) = Prod (held A) (held B)
held (L A) = Stack (held A)
held (fix (PF.sum PF.oneF (PF.prod (PF.prod (PF.X zero) (PF.const A)) (PF.X zero)))) = Tree (held A)
held _ = NoData

-- A program without its objects but those that it makes from nothing, which Rattle can't infer, as native! reads it: the constructors have the names of Rattle's types.
pub data Native : Type 0 where
  Id : Native
  Number : ℤ → Native
  Outl : Native
  Outr : Native
  Plus : Native
  Comp : Native → Native → Native
  Both : Native → Native → Native
  Max : Native → Native → Native
  Foldr : Native → Native → Native
  Swap : Native
  Nil : Data → Native
  Cons : Native
  Null : Data → Native
  Fork : Native
  Foldl : Native → Native → Native
  Popped : Native → Native → Native
  -- A literal that Rattle has no type for: native! has no rule for it, so the crate does not build.
  NoType : Native

abbrev pub bare : {A B : Obj} → A ⇀ B → Native
bare words.id = Id
bare (words.lit {B = long} n _) = Number n
bare (words.lit _ _) = NoType
bare words.outl = Outl
bare words.outr = Outr
bare words.plus = Plus
bare (words.comp r s) = Comp (bare r) (bare s)
bare (words.pair r s) = Both (bare r) (bare s)
bare (words.max r s) = Max (bare r) (bare s)
bare (words.foldr s e) = Foldr (bare s) (bare e)
bare words.swap = Swap
bare (words.nil {B = B}) = Nil (held B)
bare words.cons = Cons
bare (words.null {B = B}) = Null (held B)
bare words.fork = Fork
bare (words.foldl s e) = Foldl (bare s) (bare e)
bare (words.popped s e) = Popped (bare s) (bare e)
END
        for name in "${natives[@]}"; do printf '\nabbrev pub listed-%s : Native\nlisted-%s = bare specs.%s\n' "$name" "$name" "$name"; done
    } > "$work/listed/Native.antt"
fi

export ANTT_CACHE_DIR=$work/cache
cd "$work/listing"
for file in "$work/listed"/*.antt; do
    said=$("$antt" check --process-memory 8GiB "$file" 2>&1) || { echo "$said" >&2; exit 1; }
done

shown() { # NAME [FILE]
    "$antt" nf --process-memory 8GiB --whole "$work/listed/${2:-Lib}.antt" "$1" 2> "$work/nf.log" || { cat "$work/nf.log" >&2; exit 1; }
}

{
    printf '//! Written by tools/programs.sh from the specs of this crate.\n\n'
    printf '#![targets("x86_64-linux")]\n#![total]\n\nuse rel::{object, program, Held, Program, Shared, Table, Tm, Value};\n\nghost { from Rattle.rel.specs.Typed use erase };\nghost { use Rattle.rel.specs.Typed as typed };\n'
    for word in "${programs[@]}"; do
        parameters "$word"
        term=$(shown "listed-$name")
        # Rust has no token for these operators, and `@object` tells an object from a term by its place.
        term=${term//⊗/*} term=${term//⊕/+} term=${term//L⁺/NonEmpty} term=${term//loopʳ/loopr} term=${term//typed./}
        from=$(shown "from-$name")
        to=$(shown "to-$name")
        values= shares= given= tables= arguments= binders=
        for i in "${frames[@]}"; do
            type=$(shown "frame$i-$name")
            values+=", frame$i: &Held<T>" shares+=", frame$i: &Shared<object!($type), T>" arguments+=", frame$i.table()"
            given+="(ok$i : _) " tables+=" (typed.tab frame$i.now ok$i)" binders+=" frame$i ok$i"
        done
        # What holds the frames is open: a program on lists and one on an engine's columns are the same text.
        over= on=
        ((${#frames[@]} == 0)) || over='<T: Table>' on=T
        term=${term#"λ$binders. "} meant="result ≡ erase specs.$name"
        [[ -z $tables ]] || meant="$given→ result ≡ erase (specs.$name$tables)"
        printf '\nfn %s_term%s(%s) -> Tm%s\n    ensures { %s }\n{\n    program!(%s)\n}\n' "$name" "$over" "${values#, }" "${on:+<$on>}" "$meant" "$term"
        printf '\npub fn %s%s(%s) -> Program<object!(%s), object!(%s)%s>\n    ensures { %s }\n{\n    Program::new(%s_term(%s))\n}\n' \
            "$name" "$over" "${shares#, }" "$from" "$to" "${on:+, $on}" "$meant" "$name" "${arguments#, }"
    done
    if ((${#natives[@]})); then
        printf '\n/// The compiled programs: `<native::NAME as Code<_>>::run` runs one.\npub mod native {\n'
        for name in "${natives[@]}"; do
            term=$(shown "listed-$name" Native)
            printf '    pub type %s = compiled::native!(%s);\n' "$name" "$term"
        done
        printf '}\n'
    fi
} > "$out"

{
    printf 'from RattleGenerated.Prelude use ThisTarget\nmod proofs ⦃this_target : ThisTarget⦄ where\n\n'
    printf 'from Rattle.core.specs.Lemmas.Auto use auto\nfrom Rattle.rel.contracts use typed-Program-kept_invariants-Hidden, typed-Program-read-Hidden, typed-Shared-kept_invariants-Hidden, typed-Shared-read-Hidden\nuse Rattle.rel.specs.Typed as typed\nuse Rattle.%s.crate.needs as needs\nuse Rattle.%s.specs as specs\n' "$crate" "$crate"
    printf '\npub ruleset default_tactic = (auto)\n'
    for word in "${programs[@]}"; do
        parameters "$word"
        # A program over any table is one over the types that hold it, which the goal takes as they are.
        hidden=
        ((${#frames[@]} == 0)) || hidden='⦃shared : typed-Shared-read-Hidden {𝓁}⦄ ⦃shared-kept : typed-Shared-kept_invariants-Hidden {𝓁}⦄ ⦃program : typed-Program-read-Hidden {𝓁}⦄ ⦃program-kept : typed-Program-kept_invariants-Hidden {𝓁}⦄ → '
        printf '\npub %s-new-requires {𝓁} : %sneeds.%s-new-requires-goal {𝓁}\n' "$name" "$hidden" "$name"
        # A shared frame knows that its value has the object, which `tab` asks for.
        if ((${#frames[@]})); then
            typed= tables= oks=
            for i in "${frames[@]}"; do
                typed+="let ok$i = known.table${i:+-$i}.ensures.has in " tables+=" (typed.tab known.table${i:+-$i}.result.now ok$i)" oks+=" ok$i"
            done
            printf '%s-new-requires _ known =\n  %s∣ (specs.%s%s, known.%s_term.ensures.value%s) ∣₁\n' "$name" "$typed" "$name" "$tables" "$name" "$oks"
            continue
        fi
        printf '%s-new-requires known = ∣ (specs.%s, known.%s_term.ensures.value) ∣₁\n' "$name" "$name" "$name"
    done
} > "$proofs"
