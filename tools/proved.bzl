"""Programs with a verdict, on the column files of our writer."""

load("@rattle//bazel:rules.bzl", "rattle_binary")
load(":processor.bzl", "PROCESSOR")

def proved_binary(name, deps):
    """The package's program, proved: only then it runs the code of an `asm fn`.

    Its `main` has `requires trust { relk_agg.written }`, which the verdict names: what it takes for granted of the column files.
    """
    rattle_binary(
        name = name,
        o3 = True,
        processor = PROCESSOR,
        trusts_files = True,
        whole_program = True,
        deps = deps + ["@rattle//library/std"],
    )
