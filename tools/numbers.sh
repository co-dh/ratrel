#!/usr/bin/env bash
# Takes ANTT OUT CRATE NAME,.. LIBRARY=SOURCES.., the crate's own specs last, and writes a crate with a constant for each NAME, a number that
# these specs define: `unpack` gives `UNPACK`.
set -euo pipefail
antt=$PWD/$1 out=$PWD/$2 crate=$3
IFS=, read -ra names <<< "$4"
last=${*: -1}
specs=$PWD/${last#*=}
work=$(mktemp -d "$PWD/work.XXXXXX")
trap 'rm -rf "$work"' EXIT

printf '{"name": "%s", "src": "%s", "mounts": {}, "native-extensions": ["nat", "char", "string"]}\n' "$crate" "$specs" > "$work/antt-project.json"
export ANTT_CACHE_DIR=$work/cache
cd "$work"
said=$("$antt" check --process-memory 8GiB "$specs/Lib.antt" 2>&1) || { echo "$said" >&2; exit 1; }
{
    printf '//! Written by tools/numbers.sh from the specs of this crate, which say what each number is.\n\n#![targets("x86_64-linux")]\n#![total]\n\n'
    for name in "${names[@]}"; do
        number=$("$antt" nf --process-memory 8GiB "$specs/Lib.antt" "$name" 2> "$work/nf.log") || { cat "$work/nf.log" >&2; exit 1; }
        [[ $number =~ ^[0-9]+$ ]] || { echo "\`$name\` of $crate is no number: $number" >&2; exit 1; }
        constant=${name^^}
        printf 'pub const %s: usize = %s;\n' "${constant//-/_}" "$number"
    done
} > "$out"
