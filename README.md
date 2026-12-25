# ratrel

Relation programs in Rattle, a port of rel from Lean: a program is a relation, and it is compiled. The laws of the
relations are proved in AnTT, and a compiled program's contract says that its answers are the relation's. Tables are held as
compressed columns, on kernels whose code is proved too.

## Building

ratrel needs branch `ratrel` of [co-dh/rattle](https://github.com/co-dh/rattle) beside it, as `../rattle`:
`MODULE.bazel` takes the module from `../rattle/rattle`. Branch `main` of anthropics/rattle is not enough. It lacks the
library `mapped`, which reads a column file in place, the flag `kept_caches` that `.bazelrc` sets, and some AVX-512
instructions.

```
git clone --branch ratrel https://github.com/co-dh/rattle.git ../rattle
```

Its compiler is built from source first (hours; see `../rattle/rattle/README.md`). Bazel's version is pinned in
`.bazelversion`.

```
bazel build //...
```

A build checks the proofs; one that passes is the verdict. The demos have none: `bazel build
//sort_demo` builds one without a proof, and so does `unproved.sh sort_demo`, with the script that `ENGINES_BZ` names.

## Processor

Programs are built for x86-64-v4 with vbmi2, vnni and vpopcntdq (AVX-512). On a machine without them a proved program stops with
SIGILL. Build it for x86-64-v3 instead:

```
bazel build --define=processor=x86-64-v3 //...
```

The choice is in `tools/BUILD.bazel`.

## Where things are

| Path                             | What                                                            |
|----------------------------------|-----------------------------------------------------------------|
| `rel`                            | the terms, their typed and untyped meaning, the values          |
| `rel_typed`                      | rel's typed programs and the tables that they run on            |
| `rel_laws`                       | the laws, and what rel's programs mean                          |
| `compiled`                       | the words of compiled programs, each a loop on machine values   |
| `max_tree`                       | LeetCode 654: calculated in rel, compiled, proved to its spec   |
| `relcol`                         | the operators on columns                                        |
| `code`, `codecol`                | what compiled programs are made of, on values and on columns    |
| `relk`                           | the kernels and the compressed columns                          |
| `relk_sort`                      | the sorts of those columns, their groups and the join           |
| `relk_agg`                       | their scans and folds, and the files that hold them             |
| `tick`, `framegroup`, ..         | programs, one directory for each file of rel                    |
| `tick/programs`                  | the definitions of a directory's programs, without proofs       |
| `tick/tied`                      | the proofs that these programs are rel's relations              |
| `bench/engines/table.sh`         | the engines against rel, query by query                         |
| `bench/nested/run.sh`            | a nested list with its ends and its items compressed            |
| `doc/lessons.md`                 | what was met while porting; read it before writing a proof here |
| `doc/differences.md`             | where the port differs from rel                                 |
| `doc/ratrel-architecture.zh.pdf` | the design, in Chinese                                          |

`specs/` holds what a contract names or a crate above uses. Everything else goes to `proofs/`, lemmas to `proofs/Lemmas/`,
because a `pub` name in `specs/` re-proves every crate above.
