#!/usr/bin/env bash
# Builds a program without proofs, for tests, as out/PROGRAM: unproved.sh sort_demo
# Its crates are the deps of its target. `bazel build //sort_demo` does the same, with the program in bazel-bin.
set -euo pipefail
cd "$(dirname "$0")"
[[ $# == 1 ]] || { echo "usage: unproved.sh PROGRAM, a target of its package such as sort_demo: the BUILD files name its crates" >&2; exit 2; }
[[ -f ${ENGINES_BZ:-} ]] || { echo "ENGINES_BZ names no file: set it to the script that builds, called with TREE LOG TARGET.., or run \`bazel build //$1\`" >&2; exit 2; }
mkdir -p out
# An old program would run and look like the new one.
rm -f "out/$1"
rc=0
bash "$ENGINES_BZ" "$PWD" "$PWD/out/$1.log" "//$1" || rc=$?
((rc == 0)) || { tail -40 "out/$1.log" >&2; echo "the build of $1 failed (rc $rc), log out/$1.log" >&2; exit "$rc"; }
install -m 755 "bazel-bin/$1/$1" "out/$1"
