"""Rattle crates whose programs are written in AnTT."""

load("@rattle//bazel:logic.bzl", "LogicInfo")
load("@rattle//bazel:rules.bzl", "rattle_library")
load(":told.bzl", "TOLD_FLAG", "TOLD_ONLY")

def _source_impl(ctx):
    output = ctx.actions.declare_file("src/lib.rt")
    done = [DefaultInfo(files = depset([output]))]
    if not ctx.attr.natives:
        ctx.actions.write(output, "//! The specs alone.\n\n#![targets(\"x86_64-linux\")]\n#![total]\n")
        return done
    logic = ctx.attr._logic[LogicInfo]
    layout = ["%s=%s" % (name, root.dirname) for name, root in logic.roots.items()]
    files = []
    for target, name in ctx.attr.crates.items():
        specs = [it for it in target.files.to_list() if "/specs/" in it.path and it.extension == "antt"]
        root = sorted(specs, key = lambda it: len(it.path))[0]
        layout.append("Rattle.%s.specs=%s" % (name, root.dirname))
        files += specs
    ctx.actions.run(
        executable = ctx.executable.script,
        arguments = [ctx.executable._antt.path, output.path, ctx.attr.crate, ",".join(ctx.attr.natives)] + layout,
        inputs = depset(files, transitive = [logic.sources]),
        tools = [ctx.executable._antt],
        outputs = [output],
        mnemonic = "RelPrograms",
        progress_message = "Writing the programs of %{label}",
    )
    return done

_source = rule(
    implementation = _source_impl,
    attrs = {
        "crate": attr.string(mandatory = True),
        "crates": attr.label_keyed_string_dict(doc = "The files of each crate whose specs the script reads, with dependencies first."),
        "natives": attr.string_list(),
        # Rattle doesn't export this repository to other modules, so this is its canonical name.
        "_antt": attr.label(default = "@@rattle++antt_src+antt_src//:antt", executable = True, cfg = "target"),
        "_logic": attr.label(default = "@rattle//bazel:logic"),
        "script": attr.label(default = "//tools:programs.sh", allow_single_file = True, executable = True, cfg = "exec"),
    },
)

def rel_numbers(name, numbers):
    """A crate with a constant for each of `numbers`, which the package's specs/Lib.antt defines and says where they come from."""
    _source(name = name + ".source", crate = name, crates = {name + "_files": name}, natives = numbers, script = "//tools:numbers.sh")
    rattle_library(name = name, root = name + ".source", srcs = [name + ".source"], visibility = ["//visibility:public"])

# CRATE_specs is what antt reads of a crate. That of one with a module that is written from its schema is tools/plans.bzl's `rel_schema`.
def _specs_of(name, tables):
    if not tables:
        native.alias(name = name + "_specs", actual = name + "_files", visibility = ["//visibility:public"])
        return {}
    return {"specs": native.glob(["specs/**/*.antt", "lemmas/**/*.antt"], allow_empty = True) + [name + ".tables"]}

def rel_programs(name, natives = [], laws = False, planned = False, tables = False):
    """A crate of the programs that the package's specs/Lib.antt defines, which `rel_code` compiles.

    Each of `natives` is a program `A ⇀ B` of specs/Native.antt, compiled to a type of the module `native`.
    With `laws` the specs may import rel's laws, and `rel_code` needs `laws = True` too. With `planned` they name the kernels of columns.
    With `tables` the package has a `rel_schema` too.
    """
    _source(
        name = name + ".source",
        crate = name,
        crates = {
            "@rattle//library/core:core_files": "core",
            "//pilot:pilot_files": "pilot",
            "//rel:rel_files": "rel",
            "//rel_typed:rel_typed_files": "rel_typed",
            name + "_files": name,
        } | ({"//rel_laws:rel_laws_files": "rel_laws"} if laws else {}),
        natives = natives,
    )
    rattle_library(
        name = name,
        root = name + ".source",
        srcs = [name + ".source"],
        # Only compiled programs need the crate of their words.
        deps = ["//pilot", "//rel", "//rel_typed", "@rattle//library/std"] + (["//compiled"] if natives else []) + (["//rel_laws"] if laws else []) + (["//code", "//codecol", "//relcol"] if planned else []),
        **_specs_of(name, tables)
    )

def rel_tied(name, programs, deps = [], tables = False):
    """A crate whose specs/ proves that the programs of the crate `programs` are rel's relations.

    It stands apart so that no compiled program depends on rel's laws. `deps` are the crates besides rel's that its specs read.
    With `tables` the package has a `rel_schema` too.
    """
    _source(name = name + ".source", crate = name)
    rattle_library(
        name = name,
        root = name + ".source",
        srcs = [name + ".source"],
        deps = [programs, "//pilot", "//rel", "//rel_laws", "//rel_typed", "@rattle//library/std"] + deps,
        **_specs_of(name, tables)
    )

# Runs tools/compile.sh, for the programs of `_compiled` or for what `_elaborated` keeps of the libraries.
def _compile(ctx, cache, names, inputs, outputs, mnemonic, message, told = False):
    logic = ctx.attr._logic[LogicInfo]
    layout = ["%s=%s" % (name, root.dirname) for name, root in logic.roots.items()]
    files = []
    for target, name in ctx.attr.crates.items():
        specs = [it for it in target.files.to_list() if "/specs/" in it.path and it.extension == "antt"]
        root = sorted(specs, key = lambda it: len(it.path))[0]
        layout.append("Rattle.%s.specs=%s" % (name, root.dirname))
        files += specs
    ctx.actions.run(
        executable = ctx.executable._script,
        arguments = [ctx.executable._antt.path, cache.path] + names + layout,
        inputs = depset(files + inputs, transitive = [logic.sources]),
        tools = [ctx.executable._antt],
        outputs = outputs,
        env = {"TOLD": "1"} if told else {},
        mnemonic = mnemonic,
        progress_message = message,
    )

def _elaborated_impl(ctx):
    cache = ctx.actions.declare_directory(ctx.label.name)
    _compile(ctx, cache, ["", "", "", "", "", ctx.attr.machine, "", "", "", "", ""], [], [cache], "RelElaborate", "Elaborating the libraries of %{label}")
    return [DefaultInfo(files = depset([cache]))]

def _compiled_impl(ctx):
    outputs = [ctx.actions.declare_file(it) for it in ["src/lib.rt", "specs/Lib.antt", "proofs/Lib.antt"]]
    names = [it.path for it in outputs] + [ctx.attr.specs, ctx.attr.crate, ctx.attr.machine, ",".join(ctx.attr.programs), ",".join(ctx.attr.listed), "laws" if ctx.attr.laws else "", ",".join(ctx.attr.unfolds), ctx.attr.ways]
    _compile(ctx, ctx.file.libraries, names, [ctx.file.libraries], outputs, "RelCompile", "Compiling the programs of %{label}", ctx.attr.told)
    return [
        DefaultInfo(files = depset(outputs[:1])),
        OutputGroupInfo(specs = depset(outputs[1:2]), proofs = depset(outputs[2:])),
    ]

# Files of one name need a configuration each, and Rattle finds a crate's proofs by their names in the package.
part = rule(implementation = lambda ctx: [], build_setting = config.int(), doc = "Which part of its crate a `_compiled` writes, or 0.")
_FLAG = str(Label("//tools:part"))
_in_part = transition(implementation = lambda settings, attr: {_FLAG: attr.part}, inputs = [], outputs = [_FLAG])
_in_none = transition(implementation = lambda settings, attr: {_FLAG: 0}, inputs = [], outputs = [_FLAG])

_COMPILES = {
    "crates": attr.label_keyed_string_dict(doc = "The files of each crate whose specs the script reads, with dependencies first."),
    "machine": attr.string(mandatory = True, values = ["code", "codecol"]),
    # Every part shares one antt.
    "_antt": attr.label(default = "@@rattle++antt_src+antt_src//:antt", executable = True, cfg = _in_none),
    "_logic": attr.label(default = "@rattle//bazel:logic"),
    "_script": attr.label(default = "//tools:compile.sh", allow_single_file = True, executable = True, cfg = "exec"),
}

_elaborated = rule(implementation = _elaborated_impl, cfg = _in_none, attrs = _COMPILES)

_compiled = rule(
    implementation = _compiled_impl,
    cfg = _in_part,
    attrs = _COMPILES | {
        "part": attr.int(),
        "crate": attr.string(mandatory = True),
        "laws": attr.bool(doc = "Whether the crate depends on rel's laws."),
        "libraries": attr.label(mandatory = True, allow_single_file = True, doc = "The machine's `_elaborated`."),
        "programs": attr.string_list(mandatory = True),
        "listed": attr.string_list(doc = "The programs that give their table too."),
        "specs": attr.string(mandatory = True, doc = "The crate whose specs define the programs."),
        "told": attr.bool(doc = "Whether each piece reports what it was asked: tools/told.bzl."),
        "unfolds": attr.string_list(doc = "Names of the specs that the programs need opened to be computed."),
        "ways": attr.string(doc = "The name of the specs that gives the ways of a plan."),
    },
)

def _joined_impl(ctx):
    output = ctx.actions.declare_file("src/lib.rt")
    ctx.actions.write(output, "//! The programs of its parts.\n\n#![targets(\"x86_64-linux\")]\n#![total]\n\n" + "".join(["pub use %s::*;\n" % it for it in ctx.attr.parts]))
    return [DefaultInfo(files = depset([output]))]

_joined = rule(implementation = _joined_impl, attrs = {"parts": attr.string_list(mandatory = True)})

def libraries_of(machine):
    return {
        "@rattle//library/core:core_files": "core",
        "//pilot:pilot_files": "pilot",
        "//rel:rel_files": "rel",
        "//rel_typed:rel_typed_files": "rel_typed",
        "//code:code_files": "code",
    } | ({"//units:units_files": "units", "//relcol:relcol_files": "relcol", "//codecol:codecol_files": "codecol"} if machine == "codecol" else {})

def rel_elaborated():
    """The libraries of each machine as antt has elaborated them, once for all crates of `rel_code`."""
    for machine in ["code", "codecol"]:
        _elaborated(name = "elaborated_" + machine, crates = libraries_of(machine), machine = machine, visibility = ["//visibility:public"])

# The theorem of a crate holds the proofs of all its programs at once, and one on columns has about a hundred.
_MOST = 12

def rel_code(name, specs, programs, listed = [], machine = "code", laws = False, unfolds = [], ways = ""):
    """A crate with a type `P: Code<A>` for each program `P` that the specs of the crate `specs` define.

    Each of `listed`, some of the programs, is `Listed` too: `table()` gives its pairs. One that has no table doesn't build.

    With `machine = "codecol"` each is a function from the program's tables, held as columns, to the table that it gives.

    A program with `less` needs `machine = "codecol"` and `laws = True`: `table` refuses it, so its contract states the pairs that it
    means, and the proof of that cites rel's laws.

    Each of `unfolds` is a name of the specs, such as `Units.as-long`, that a program needs opened to be computed.

    `ways` names what gives the ways of a plan, such as `Plan.Ways.ways`: its sums and look-ups by key are then made by these alone.

    It needs a package of its own, since its specs/ is written too.
    """
    if machine == "code" or len(programs) <= _MOST:
        _crate(name, specs, programs, listed, machine, laws, unfolds, ways, 0)
        return
    parts = []
    for start in range(0, len(programs), _MOST):
        parts.append("%s_%d" % (name, len(parts) + 1))
        _crate(parts[-1], specs, programs[start:start + _MOST], listed, machine, laws, unfolds, ways, len(parts))
    _joined(name = name + ".source", parts = parts)
    rattle_library(name = name, root = name + ".source", srcs = [name + ".source"], deps = parts + _deps(specs, machine, laws))

def _deps(specs, machine, laws):
    return [specs, "//code", "//rel", "@rattle//library/std"] + (["//rel_laws"] if laws else []) + (["//codecol", "//relcol"] if machine == "codecol" else [])

def _crate(name, specs, programs, listed, machine, laws, unfolds, ways, part):
    crate = Label(specs).name
    _compiled(
        name = name + ".source",
        crate = name,
        crates = libraries_of(machine) | ({"//rel_laws:rel_laws_files": "rel_laws"} if laws else {}) | {specs + "_specs": crate},
        laws = laws,
        libraries = "//tools:elaborated_" + machine,
        listed = listed,
        machine = machine,
        part = part,
        programs = programs,
        specs = crate,
        told = TOLD_FLAG,
        unfolds = unfolds,
        ways = ways,
    )
    for group in ["specs", "proofs"]:
        native.filegroup(name = name + "." + group, srcs = [name + ".source"], output_group = group)
    rattle_library(
        name = name,
        root = name + ".source",
        srcs = [name + ".source"],
        specs = [name + ".specs"],
        proofs = [name + ".proofs"],
        # Each list of pairs that a process keeps is a static, which starts as an empty cell.
        const_eval = machine == "code",
        deps = _deps(specs, machine, laws) + TOLD_ONLY,
    )
