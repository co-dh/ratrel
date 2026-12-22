#!/usr/bin/env bash
# Builds a program without proofs, for tests: unproved.sh PROGRAM CRATE=SOURCE,DEPENDENCY.. Its dependencies come first.
# unproved.sh demo pilot=pilot/src/lib.rt
# -O3 --whole-program: its programs are timed against release builds; without them nothing is inlined across crates.
# unproved.sh mss_demo rel=rel/src/lib.rt mss_programs=bazel-bin/mss/programs/src/lib.rt,rel mss=mss/src/lib.rt,rel,mss_programs
# The last one needs `bazelisk build //mss/programs:mss_programs.source` first.
set -euo pipefail
cd "$(dirname "$0")"
rattle=../rattle/rattle
lib=$rattle/library
program=$1
shift
crates=() names=
for word; do
    name=${word%%=*} source=${word#*=}
    root=${source%%,*} deps=${source#"$root"}
    crates+=("$name=$root,core,std$deps")
    names+=,$name
done
mkdir -p out
nice -n 19 taskset -c 0-17 "$rattle/build/rattle" build -O3 --whole-program --unproved --threads 12 --max-macro-depth 4096 --max-macro-steps 268435456 --crate-name "$program" --output "out/$program" \
    --library-crates core,os,access,heap,global,alloc,std \
    core="$lib/core/src/lib.rt" os="$lib/os/src/lib.rt,core" access="$lib/access/src/lib.rt,core,os" \
    heap="$lib/heap/src/lib.rt,core,os,access" global="$lib/global/src/lib.rt,core" \
    alloc="$lib/alloc/src/lib.rt,core,global" std="$lib/std/src/lib.rt,core,os,access,heap,global,alloc" \
    "${crates[@]}" "$program=$program/src/main.rt,core,std$names"
