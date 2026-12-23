"""The `processor` of each crate with code for AVX-512, and of the proved programs above it."""

# A proved program built by default stops with SIGILL on a machine without AVX-512 (vbmi2, vnni and vpopcntdq): build it with
# `--define=processor=x86-64-v3` there. An unproved build runs the Rattle bodies whatever this says.
PROCESSOR = select({
    "//tools:x86-64-v3": "",
    "//conditions:default": "x86-64-v4+vbmi2+vnni+vpopcntdq",
})
