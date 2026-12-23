"""Rattle crates whose programs are written in AnTT."""

load("@rattle//bazel:logic.bzl", "LogicInfo")
load("@rattle//bazel:rules.bzl", "rattle_library")

def _source_impl(ctx):
    logic = ctx.attr._logic[LogicInfo]
    layout = ["%s=%s" % (name, root.dirname) for name, root in logic.roots.items()]
    files = []
    for target, name in ctx.attr.crates.items():
        specs = [it for it in target.files.to_list() if "/specs/" in it.path and it.extension == "antt"]
        root = sorted(specs, key = lambda it: len(it.path))[0]
        layout.append("Rattle.%s.specs=%s" % (name, root.dirname))
        files += specs
    output = ctx.actions.declare_file("src/lib.rt")
    proofs = ctx.actions.declare_file("proofs/Lib.antt")
    ctx.actions.run(
        executable = ctx.executable._script,
        arguments = [ctx.executable._antt.path, output.path, proofs.path, ctx.attr.crate, ",".join(ctx.attr.programs)]
                    + [",".join(ctx.attr.natives)] + layout,
        inputs = depset(files, transitive = [logic.sources]),
        tools = [ctx.executable._antt],
        outputs = [output, proofs],
        mnemonic = "RelPrograms",
        progress_message = "Writing the programs of %{label}",
    )
    return [DefaultInfo(files = depset([output])), OutputGroupInfo(proofs = depset([proofs]))]

_source = rule(
    implementation = _source_impl,
    attrs = {
        "crate": attr.string(mandatory = True),
        "crates": attr.label_keyed_string_dict(doc = "The files of each crate whose specs the script reads, with dependencies first."),
        "natives": attr.string_list(),
        "programs": attr.string_list(mandatory = True),
        # Rattle doesn't export this repository to other modules, so this is its canonical name.
        "_antt": attr.label(default = "@@rattle++antt_src+antt_src//:antt", executable = True, cfg = "target"),
        "_logic": attr.label(default = "@rattle//bazel:logic"),
        "_script": attr.label(default = "//tools:programs.sh", allow_single_file = True, executable = True, cfg = "exec"),
    },
)

def rel_programs(name, programs, natives = []):
    """A crate with a function for each of `programs`, which the package's specs/Lib.antt defines.

    The function's contract says that it gives the program of its name. Each of `natives` is a program `A ⇀ B` of
    specs/Native.antt, compiled to a type of the module `native`.
    """
    _source(
        name = name + ".source",
        crate = name,
        crates = {
            "@rattle//library/core:core_files": "core",
            "//pilot:pilot_files": "pilot",
            "//rel:rel_files": "rel",
            name + "_files": name,
        },
        natives = natives,
        programs = programs,
    )
    native.filegroup(
        name = name + ".proofs",
        srcs = [name + ".source"],
        output_group = "proofs",
    )
    rattle_library(
        name = name,
        root = name + ".source",
        srcs = [name + ".source"],
        proofs = [name + ".proofs"],
        # Only compiled programs need the crate of their words.
        deps = ["//pilot", "//rel", "@rattle//library/std"] + (["//compiled"] if natives else []),
    )
