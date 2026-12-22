"""The `processor` of each crate with code for AVX-512, and of the proved programs above it."""

# The default is portable: an unproved build runs the Rattle bodies whatever this says, and a proved one with AVX-512
# stops with SIGILL on a machine without it.
PROCESSOR = select({
    "//tools:avx512": "x86-64-v4+vbmi2+vnni+vpopcntdq",
    "//conditions:default": "",
})
