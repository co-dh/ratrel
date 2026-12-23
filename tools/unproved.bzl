"""Programs that are built without proofs, for tests and trials."""

load("@rattle//bazel:rules.bzl", "rattle_binary")

def unproved_binary(name, deps):
    """The package's program, with a contract checked by nobody.

    It is compiled whole at O3, since these are timed against release builds and nothing is inlined across crates otherwise.
    """
    rattle_binary(
        name = name,
        o3 = True,
        proved = False,
        whole_program = True,
        deps = deps + ["@rattle//library/std"],
    )
