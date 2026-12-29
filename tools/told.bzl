"""Whether a draft reports what it does.

`--define=told=1` on the build of an `unproved_binary` makes it print, on the standard error,

    thread, us since the start, us since the thread's line before, W64 grid: left 5843 of 800000, 36026 us

for each piece that the generated program enters: the rows asked and left, and its microseconds with all that it called, which stand
above it, further in. W64 is a type of the generated src/lib.rt. A piece that gives no answer says so, and one that is made twice
stands there twice. On the way of a sum by key a kernel that gives up says why, and the one that ran says so, each with the rows that
it read and those left.
After a kernel that gave up the later ones are not reached: mend the first reason, then ask again.

The clock stands while a line is counted and printed, but it is a build of its own: read its times, never compare them.
With `TOLD_RAN=FILE` it also writes what it counts as terms, which `bench/draft/ran.sh` holds against the plan.
A proved build with the flag is refused, since printing is IO. Without it, no generated text has such a line, and `//told/quiet`
makes `()` of those in the kernels.
"""

# For the `deps` of a crate that says `use told::{gave_up, ran};`.
TOLD = select({
    "//tools:told-1": ["//told/loud:told"],
    "//conditions:default": ["//told/quiet:told"],
})

# For the crate of a generated program, whose text names `told` only with the flag.
TOLD_ONLY = select({
    "//tools:told-1": ["//told/loud:told"],
    "//conditions:default": [],
})
TOLD_FLAG = select({
    "//tools:told-1": True,
    "//conditions:default": False,
})
