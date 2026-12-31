"""Plans that steps/lower derives from the specs of queries, as Rattle modules, and the tests of what derives them."""

load("@rattle//bazel:logic.bzl", "LogicInfo")
load("@rattle//bazel:rules.bzl", "rattle_library")
load(":programs.bzl", "libraries_of")

_LOWERED = {
    # Rattle doesn't export this repository to other modules, so this is its canonical name.
    "_antt": attr.label(default = "@@rattle++antt_src+antt_src//:antt", executable = True, cfg = "target"),
    "_script": attr.label(default = "//tools:plans.sh", allow_single_file = True, executable = True, cfg = "exec"),
    "crates": attr.label_keyed_string_dict(doc = "The files of each crate whose specs are read, with dependencies first."),
    "elaborated": attr.label(allow_single_file = True, doc = "The `_elaborated` of these crates."),
    "module": attr.string(mandatory = True, doc = "The module of the last crate's specs that has the names."),
    "_logic": attr.label(default = "@rattle//bazel:logic"),
}

# The arguments of a step of tools/plans.sh, and what it reads. `path` gives a file's path where the step runs.
def _step(ctx, step, output, names, path):
    logic = ctx.attr._logic[LogicInfo]
    folder = lambda file: path(file).rpartition("/")[0]
    layout = ["%s=%s" % (name, folder(root)) for name, root in logic.roots.items()]
    files = []
    for target, name in ctx.attr.crates.items():
        specs = [it for it in target.files.to_list() if "/specs/" in it.path and it.extension == "antt"]
        layout.append("Rattle.%s.specs=%s" % (name, folder(sorted(specs, key = lambda it: len(it.path))[0])))
        files += specs
    cache = [ctx.file.elaborated] if ctx.file.elaborated else []
    return struct(
        arguments = [step, path(ctx.executable._antt), path(cache[0]) if cache else output, output, ctx.attr.module, ",".join(names)] + layout,
        inputs = depset(files + cache, transitive = [logic.sources]),
    )

def _run(ctx, step, output, others, names, message):
    it = _step(ctx, step, output.path, names, lambda file: file.path)
    ctx.actions.run(
        executable = ctx.executable._script,
        arguments = it.arguments,
        inputs = it.inputs,
        tools = [ctx.executable._antt],
        outputs = [output] + others,
        mnemonic = "RelPlan",
        progress_message = message,
    )

def _elaborated_impl(ctx):
    cache = ctx.actions.declare_directory(ctx.label.name)
    _run(ctx, "elaborate", cache, [], [ctx.attr.module], "Elaborating what lowers %{label}")
    return [DefaultInfo(files = depset([cache]))]

_elaborated = rule(implementation = _elaborated_impl, attrs = _LOWERED)

def _plans_impl(ctx):
    pieces = []
    for query in ctx.attr.queries:
        pieces.append(ctx.actions.declare_file("%s.p%d" % (ctx.label.name, query)))
        _run(ctx, "plan", pieces[-1], [], [str(query)], "Planning Q%d for %%{label}" % query)
    begin = ctx.actions.declare_file(ctx.label.name + ".begin")
    end = ctx.actions.declare_file(ctx.label.name + ".begin.end")
    _run(ctx, "ends", begin, [end], [str(it) for it in ctx.attr.queries], "Listing the plans of %{label}")
    output = ctx.actions.declare_file(ctx.label.name + ".rt")
    ctx.actions.run_shell(
        command = 'out=$1; shift; cat "$@" > "$out"',
        arguments = [output.path] + [it.path for it in [begin] + pieces + [end]],
        inputs = [begin] + pieces + [end],
        outputs = [output],
        mnemonic = "RelPlans",
    )
    return [DefaultInfo(files = depset([output]))]

_plans = rule(
    implementation = _plans_impl,
    attrs = _LOWERED | {"queries": attr.int_list(mandatory = True, allow_empty = False)},
)

def _plan_test_impl(ctx):
    it = _step(ctx, ctx.attr.step, "-", ctx.attr.names, lambda file: file.short_path)
    script = ctx.actions.declare_file(ctx.label.name)
    words = [ctx.executable._script.short_path] + it.arguments
    ctx.actions.write(script, "#!/bin/sh\nexec %s\n" % " ".join(["'%s'" % word for word in words]), is_executable = True)
    files = ctx.runfiles([ctx.executable._script, ctx.executable._antt], transitive_files = it.inputs)
    return [DefaultInfo(executable = script, runfiles = files)]

_plan_test = rule(
    implementation = _plan_test_impl,
    test = True,
    attrs = _LOWERED | {
        "names": attr.string_list(mandatory = True, allow_empty = False),
        "step": attr.string(default = "test"),
    },
)

def _lowered(module, crates):
    return dict(crates = libraries_of("codecol") | {"//rel_laws:rel_laws_files": "rel_laws"} | crates, module = module)

_MEANING = {"//tpch:q3spec_programs_files": "q3spec_programs", "//steps/meaning:steps_meaning_files": "steps_meaning"}
_LOWER = _MEANING | {"//steps/lower:steps_lower_files": "steps_lower"}

# Where a module's names are looked up: the crates up to its own, and what antt has checked of them.
_OF = {
    "meaning": (_MEANING, "//steps/lower:elaborated"),
    "lower": (_LOWER, "//steps/lower:elaborated"),
    "graph": (_LOWER | {"//steps/graph:steps_graph_files": "steps_graph"}, "//steps/graph:elaborated"),
}

def _run_test_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name)
    words = [ctx.executable.program.short_path] + ctx.attr.arguments
    ctx.actions.write(script, "#!/bin/sh\nexec %s\n" % " ".join(["'%s'" % word for word in words]), is_executable = True)
    return [DefaultInfo(executable = script, runfiles = ctx.runfiles([ctx.executable.program]))]

run_test = rule(
    implementation = _run_test_impl,
    test = True,
    doc = "A test that this program ends without a fault on these arguments.",
    attrs = {
        "arguments": attr.string_list(),
        "program": attr.label(mandatory = True, executable = True, cfg = "target"),
    },
)

def plans_elaborated(name, of = "lower", module = "Queries"):
    """What antt has checked of a module of steps/lower or steps/graph and of all that it imports, once for all that reads it."""
    _elaborated(name = name, visibility = ["//visibility:public"], **_lowered(module, _OF[of][0]))

def rel_plans(name, queries, of = "lower"):
    """A crate with the plan `pN` of each query N, and `all` of them. NAME.source is its text.

    A query that no rule takes to its end, or whose plan has a fault, stops the build with the reason. It needs a package of its own, as a
    crate takes the specs/ beside it.
    """
    _plans(name = name + ".source", queries = queries, elaborated = _OF[of][1], **_lowered("Queries", _OF[of][0]))
    rattle_library(
        name = name,
        root = name + ".source",
        srcs = [name + ".source"],
        const_eval = True,
        visibility = ["//visibility:public"],
        deps = ["//steps/plan:steps_plan"],
    )

def plan_test(name, module, names, of = "lower", elaborated = None, seconds = None):
    """A test that each of `names` passes, as steps/meaning's Judged has it. The module is steps/lower's, steps/meaning's or steps/graph's.

    With `seconds` it prints what antt takes for each name, and fails where one takes longer.
    """
    _plan_test(name = name, step = "test=%d" % seconds if seconds else "test", names = names, elaborated = elaborated or _OF[of][1], **_lowered(module, _OF[of][0]))

def proof_test(name, modules, of):
    """A test that antt admits every declaration of these modules, at the step limit of tools/plans.sh, not a crate's own."""
    _plan_test(name = name, step = "prove", names = modules, elaborated = _OF[of][1], **_lowered("Queries", _OF[of][0]))
