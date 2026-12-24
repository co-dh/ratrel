#!/usr/bin/env bash
# Takes ANTT OUT CRATE NATIVE,.. LIBRARY=SOURCES.., and writes a crate with a type in `native` for each NATIVE, a compiled program
# `A ⇀ B` of CRATE's specs/Native.antt. The type runs it on machine values.
# Nothing here is trusted: the crate that runs a type proves that its word is the program.
set -euo pipefail
antt=$PWD/$1 out=$PWD/$2 crate=$3
IFS=, read -ra natives <<< "$4"
shift 4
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
} > "$work/listed/Lib.antt"

export ANTT_CACHE_DIR=$work/cache
cd "$work/listing"
said=$("$antt" check --process-memory 8GiB "$work/listed/Lib.antt" 2>&1) || { echo "$said" >&2; exit 1; }

{
    printf '//! Written by tools/programs.sh from the specs of this crate.\n\n#![targets("x86_64-linux")]\n#![total]\n'
    printf '\n/// The compiled programs: `<native::NAME as Code<_>>::run` runs one.\npub mod native {\n'
    for name in "${natives[@]}"; do
        term=$("$antt" nf --process-memory 8GiB --whole "$work/listed/Lib.antt" "listed-$name" 2> "$work/nf.log") || { cat "$work/nf.log" >&2; exit 1; }
        printf '    pub type %s = compiled::native!(%s);\n' "$name" "$term"
    done
    printf '}\n'
} > "$out"
