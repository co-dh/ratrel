"""The check of the goals' length, which every `bazel run` of a crate's .dev goes through (.bazelrc)."""

def _goals_impl(ctx):
    script = ctx.actions.declare_file(ctx.label.name)
    ctx.actions.write(script, "#!/usr/bin/env bash\nexec \"$0.runfiles/%s/%s\" \"$0.runfiles/%s/%s\" %d \"$@\"\n" % (
        ctx.workspace_name,
        ctx.file._script.short_path,
        ctx.workspace_name,
        ctx.executable._antt.short_path,
        ctx.attr.limit,
    ), is_executable = True)
    files = ctx.runfiles([ctx.file._script, ctx.executable._antt])
    return DefaultInfo(executable = script, runfiles = files)

goals = rule(
    implementation = _goals_impl,
    executable = True,
    attrs = {
        "limit": attr.int(mandatory = True, doc = "The most characters of a goal that is written out in full."),
        # Rattle doesn't export this repository to other modules, so this is its canonical name.
        "_antt": attr.label(default = "@@rattle++antt_src+antt_src//:antt", executable = True, cfg = "target"),
        "_script": attr.label(default = ":goals.sh", allow_single_file = True),
    },
)
