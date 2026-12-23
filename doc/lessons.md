# Lessons: writing rel in AnTT and Rattle

From MonoStack, the four pilots (Quicksort, Sudoku, FrameGroup, `relk`) and the lanes that ported the rest. Each entry
was met in a run. Search for the error text. Add an entry when you solve something that another file could meet;
correct one that turns out wrong.

## What the pilots settled

| Question                                         | Answer                                                          |
|--------------------------------------------------|-----------------------------------------------------------------|
| Can `fix F` be data in `Obj` and a type in AnTT? | Yes: `Obj` and `PF` in one `mutual` block, elements `std.Mu.Mu` |
| Do fold laws hold for every `F`?                 | Yes: `initial F`, with uniqueness and fusion, without `Decided` |
| Do `μ` and `ν` need choice?                      | No, but one half of each law asks `Decided`                     |
| Do table programs fit the evaluator?             | Yes, with `table` (a finite relation's pairs) and `settle`      |
| Is the list evaluator fast enough?               | No for tables: `ag` 37 ms on 1000 rows, 3.4 s on 10000          |
| Do columns help?                                 | Yes: `ag` on 10000 rows, 2888 ms to 11.7 ms, same theorem       |
| Can the Rust kernels be ported with proofs?      | Yes: 1 line of code to 3.8 lines of specs and proofs            |
| How fast are they against Rust (10^7 numbers)?   | slower: encode 1.5x, gather 1.2x, decode 3.4x (new `Vec`)       |

Times are measured on synthetic data, one thread. The evaluator spends its time in insertion sort, linear lookup and
copying values. Sorting, joining and sharing a `let` come first when the columns replace it.

## Before you call something done
- `antt check` on the specs is not the verdict. The pilots passed it while `bazel build //rel` failed on the contracts
  in `rel/src`. An unproved build says nothing about a proof. Run `bazel build` before you hand in.
- Check with `--no-cache` at the end: results from the cache are taken on trust.
- State which theorem ties the typed program to the relation of the same name, or say that there is none.
- Guards are not enough. The ties found typed programs that were wrong although every guard passed: Detab for columns
  above 27, Cylinder for members without a sum, `rsplit` for lists that an i64 can't count.
- Compare statements, not names: a definition may have the name of rel's theorem.
- After a change to a published spec, build the packages that use it. Only bazel reports a proof that no longer
  erases.

## Names
- Keep rel's paths, names, order and operators. Where AnTT forbids one, use the replacement below, never a second one.

| rel                | here                    | Reason                                                           |
|--------------------|-------------------------|------------------------------------------------------------------|
| `X.U`              | `X-U`                   | a name has no dot, and Rattle refuses `pub mod X where` in specs |
| `A × B`, `R × S`   | `A ⊗ B`, `prod R S`     | `×` is AnTT's                                                    |
| `A + B`            | `A ⊕ B`                 | `+` is taken by the numbers                                      |
| `L R`, `P R`       | `mapL R`, `mapP R`      | the objects have the names                                       |
| `[R, S]`, `⟨R, S⟩` | `junc R S`, `⟨ R │ S ⟩` | the comma is taken                                               |
| `⦇e, S⦈`           | `⦇ e │ S ⦈`             | the same                                                         |
| `PF.one`           | `oneF`                  | constructors of one `mutual` block need distinct names           |
| `Sum.LiftRel`      | `liftRel`               |                                                                  |

- A function and a constructor of one module can't share a name. Constructors of different types can.
- A binder can't have the name of a constructor in scope (`P`, `L`, `at`, `last`): rename it, or import fewer
  constructors.
- For a prefix function named `<`, rename the infix one: `use ◌<◌ as below`. For `⊥` beside the relation: `use ⊥ as
  none`.
- `final` is a keyword of Rattle: a typed program can't have that name.
- `≫`, `⊓` and `⊔` have one precedence, left to right: parenthesize every right operand that is a composite. The wrong
  reading still type checks in some places.
- A notation with several names needs a fixity line, `infixl 95 ◌⟪◌⟫`. `use ◌+◌ as other` loses the fixity.

## Laws over any allegory (`Core/Allegory`)
- A structure is a record over the hom family (`Core/Allegory/Structures`), and a parameter of the file that proves its
  laws, which has the same name (`Core/Allegory/Basic/Allegory`). It is not an instance argument: AnTT can't read it
  back from `≤`. The richer ones are records over one `𝒜`:
  `DistributiveAllegory 𝒜`, `DivisionAllegory 𝒜`, `PowerObjects 𝒜`, `PowerAllegory 𝒜`.

```
from Rattle.rel.specs.Core.Allegory.Structures use Allegory
mod Allegory {ℓ κ μ} {O : Type ℓ} {◌⟶◌ : O → O → Type κ} (𝒜 : Allegory {ℓ, κ, μ} ◌⟶◌) where

infixr 30 ◌⟶◌
open 𝒜.category use …          -- ≫ 𝟙 assoc id_comp comp_id
open 𝒜.ordered use …           -- ≤ le_refl le_trans le_antisymm comp_mono
open 𝒜 use …                   -- ⊓ ° and their axioms
from Rattle.rel.specs.Core.Cat.Ordered 𝒜.ordered use calc◌, ge_of_eq, le_of_eq, ◌=⟨◌⟩◌, ◌■, ◌≤⟨◌⟩◌
```

- Bazel refuses a named module with a body inside another file ("this module needs a file of its own"), which `antt check`
  accepts. So such a block is a file: `mod NAME PARAMS where` below the imports, then the declarations at column 0, and
  `pub mod NAME` in the parent file. Its path is that of the block. `mod _ PARAMS where` may stay in a file.
- A child file may not have the name of a record that its parent declares or takes by `use`: keep the record elsewhere.
- A law in the module of a record (`Tabulates.swap_eq`) is no field: `from …Tabulates use swap_eq`, then `swap_eq 𝒜 h`.
- A hypothesis inside a signature has explicit binders only: `(T : O) (f g : T ⟶ A) → …`.
- To use the laws at our relations, change nothing: the header of `Core/Allegory` passes the block on at `relations El`,
  `pub from Rattle.rel.specs.Core.Allegory.Basic.Allegory (Rattle.rel.specs.Core.Allegory.Model.Relations.relations El)
  use …`, a definition by `unfoldable pub from … use dom`. Add the name of a new law to that list. There is one text of
  each law. `≫`, `°`, `≤` are the operators of `Core/Rel` there, without a conversion.
- A chain of inclusions is `calc R ≤⟨ h ⟩ S =⟨ e ⟩ T ■`, over a structure and at our relations. An equality step is
  `simp (assoc, recip_comp, …)`, a monotone step `comp_mono h (le_refl _)`. A `ruleset` can't hold names that `open`
  brings in: list them in the call.
- The path of a block is written in full: `Ordered 𝒜.ordered` alone, or a block in a `use` list, is refused. `open` of a
  parameter needs the block or an enclosing `mod _`; inside a record it stands directly under the field that it opens.
- `where` takes no `abbrev`, no `unfolding` and no `_` in a type: unfold on the enclosing signature.
- An implicit is named as in the law's own signature, and the abstract laws use rel's `X Y Z`: `recip_id {X = C}`.
- lean's `≫` binds tighter than `⊓` and `⊔`; ours are all `infixl 50`: put the parentheses in.
- At `Obj`, `P` holds finite sets. `PowerObjects` holds there (`Λ R` simple, unique, `Λ R ≫ ∋ ≡ dom (Λ R) ≫ R`).
  `PowerAllegory` asks also that `Λ R` is entire, which fails for an `R` with an infinite image: state such a law over
  `PowerObjects` with `𝟙 ≤ Λ R ≫ Λ R °` as a hypothesis. A law that rel proves from `Tabular` through `P(𝟙) = 𝟙` or
  `P(R S) = P(R) P(S)` takes these two as its hypotheses: `Core/Power` proves them for the finite sets.
- An `abbrev` with an `unfolding` line unfolds only where all that the line names does. Give `powerObjects` and the like
  fields whose types match without one. `Core/Allegory/Model` has the full `PowerAllegory` for the
  relations between all types, given small propositions (`SmallProp`).

## Implicit arguments
- Implicit binders stand in the leading telescope only. Give one by name, `f {A = A}`: `f {A}` is read as a level.
- An object that signatures use is an `abbrev`. A law that has no `{A}` in its type stands outside `mod _ {A : Obj}`.
- Fold `simple R` or `Decided R` into a record (`Once` in Prelude/MeantSimple) when a lemma has to infer `R` from it.
- A pattern `{P = P}` passes `antt check` and bazel refuses it: use another name.
- `≤`, `Decided` and `El` compute, so AnTT can't read `R`, `S` or the object back from them ("implicit argument … was
  not determined"). Give `{R = …} {S = …}`, `lit {A = one} {B = one} (tt, tt)`, `settled {A = L A} e`.
- Or prove an inclusion at a point: `thm R p t h = at-same e p t (step p t h)`, with each `step : R ≤ S` typed in a
  `where`.
- "the numeral `0` takes its meaning from the type expected here": `length-replicate {A = ℕ} n 0`.
- "no instance in scope fits" for `OfNat0 long`: name the instance on the `use` line, `use long_zero`.
- `{X Y : _} → …` inside a type is refused; write `(X Y : _) → …`.

## Recursion and unfolding
- `mutual` unfolds as a whole: `abbrev mutual`, or one `unfolding` line first inside the block. A `where` helper can't
  have its own `unfolding` line: put it under the signature of the enclosing declaration.
- `unfoldable` definitions stay closed until `unfolding NAMES`. A record value written with `unfolding f` stays shut
  where `f` is closed ("ExpectedRecord"): prove the fields as lemmas, and build the record without the line.
- "NestedRecursion": put both types in one `mutual` block.
- "NotStructural", as `run (meet r s)` from `table (meet r s)`: name the step without recursion and use it in both.
- "NotExactSplit": every clause of a function takes the same number of patterns.
- A `where` helper can't call the enclosing function: `let ih = f … in …` in the clause, and pass `ih`.
- "elim needs its type here": a `where` helper by clauses.
- "no clause covers the case `f b [] x'`": add `f b [] h = absurd h`. A numeral is no pattern: write `zero`.

- A `where` definition gets its own signature with the objects written out; it is elaborated before the side that uses
  it.

## Types and syntax
- Tuples and `×` are flat: `A × B × C` is matched by `(a, b, c)`.
- `absurd` takes `Prim.⊥`; a value of `Empty` goes by `elim e [ ]`. The interval has no reversal: `sym p i`, not `p (~
  i)`.
- `omega` proves goals of ℕ and doesn't compute: `ap pos omega` for `pos (0 + m) ≡ pos m`. For ℤ use `grind (integers,
  h)`.
- std's `count` is in `std.Nat.ℕ` and Run's `occurs` in the native `ℕ`: the map `native` joins them.
- A quantifier over relations lives in `Type 1`. For a proposition in `Type 0`, quantify over tests `El A → El B →
  Bool`.
- `(ShK F).0.Shape`, with no space before the field. `∥ ((c : A) × P c) ∥₁`: parenthesize the Σ type.
- `A × ((c : B) × P c)` is `(a, (c, p))`; `A × (c : B) × P c` is `(a, c, p)`.
- `suc k` computes and `k + 1` doesn't, nor does `0 + k`: `ap (λ n. …) {x = suc k} {y = k + 1} omega`, or `subst`.
- `sup a r ≡ sup b s`: `path_j` on `a ≡ b`, with `s` and its equation inside the motive (`tree_inj` in Run/Order).
- `Perm`: `from std.List use Perm`, and `use std.List.Perm` on its own line for `Perm.refl .symm .trans .cons`.
- "NoModule" on a new file: name it with `pub mod` in its parent file.

## Proof patterns
- A word made of `π₁ π₂ ⟨│⟩ cons cat` and guards: prove `word ≡ graph f` with `maps_comp`, `maps_pair`, each guard `≡
  corefl P` with `dom_comp_cor`, then reason about lists. The theorem's statement stays rel's. This replaces a lemma
  for each guard and word.
- Equations: `≡⟨ ⟩ ∎` from `std.Path`.
- One lemma `X-iff` for each relation, `(X.rel a b).0 ↔ ∥ what it says on lists ∥₁`; prove rel's equation from two of
  them with `ext`. RemoveDupLetters and Domino need none of the greedy or tabulation laws this way. See
  `Lang/Laws/Count.antt`.
- rel is classical. Where its proof splits on a relation or chooses, take `Decided R` as a hypothesis. `mu` ranges
  over tests, so a law with a relation below a `mu` needs it too.
- `Λ R ≫ est Q` needs `Λ R` entire: `lamFlatEntire` with a `Decided R`, or `lamListedEntire` for a `Listed R` without
  one.
- A sum of 0/1 marks is a tally in ℕ (`sum_marks`). A chain of lax steps is a nest of `lax-past`. Vectors:
  `Lang/Laws/Vec`.
- Laws on bags go through `bagify_iff` and `bcons_iff`, both about `Perm`.

## Ties: `core typed.X ≡ rel.X`
- `means` and `tied` (Lemmas/Meant) hold for every program. What remains is one path for each word, in
  `Prelude/Meant*`.
- Give the program rel's own text: then a word costs one line. Another text costs a proof about lists; keep it only
  where the evaluator can't list rel's.
- State a word's tie for a list of any length and for every parameter. A bound `U` needs `core U ≤ 𝟙`.
- One tie for every size of a program: `mod _ (z : typed.Size) (fair : Fair z.game) where`, with the size's `-means`
  after it. `Fair` holds what the proof reads off the data, as `Bool` functions that `refl` settles for each size.
- The fields of a record that other modules read are `pub` in its declaration (`pub side : ℕ`).
- A list whose length is a parameter doesn't unfold: rewrite by `subst` along the theorem of its size
  (`counting-size` in `Prelude/MeantRounds.antt`).
- A guard on small data can be a theorem: `run (erase typed.X) (key A x) ≡ …` by `refl` (`edit/programs/specs/Guards.antt`).
- With a parameter such as a board, fix it and work on its fibre: one combinator for each operator
  (`Prelude/MeantFam`).
- `Λ R` has a value when `R` is finite: `fin-comp`, `fin-pair`, `fin-join` follow the program's shape
  (`Prelude/MeantFinite`).
- A bounded fold equals rel's `star` or `mu` when no chain has as many steps as rounds (`MeantWalks`, `Laws/Rounds`).
- Don't unfold down to `rel` to make two sides agree: the check stops at its step limit. Use the word's equation.
- Name both sides on the line: `unfolding spec.f Row.times stepOn`.
- `fix F`: use `initial F` (Lang/Laws/Lambek). `cata` is recursion on the tree, not a least fixed point.
- `Bag A` is the ordered list of its members, so equal bags are equal. `lt_sorted_unique` (AscOrder) gives equality of
  lists.

## The evaluator
- `run` gives the images of one value; `table` lists the pairs of a finite relation, for `°`, `dom`, `ran`, `asc` and
  `-`.
- A new constructor of `Tm` needs a clause in `den`, `run`, `exact`, `tabled`, `settle` and `settle-is`, one in
  `Typed` and `has`, and the same in `rel/src`.
- Without `settle`, a finite relation is listed again for each row. A `let` is still expanded, so shared parts run
  again.
- "`table()` is `None`": `⟨ R │ S ⟩` and `R ≫ S` are listed from their first part. Put the part with finitely many
  left ends first: `⟨ dom c │ c ⟩`. `⊤` can't be listed: test the other side's values.
- A left fold steps every value it reached, so a search grows as 2^rounds. Fold on one set, with `Λ (…)` as the step.
- A set that a program reads often: pair it with the input once and read it with `app`. Quicksort: minutes to 0.3 s.
- Arithmetic is a verb, not a fold over a list: Tex `shortest` went from 1432 ms to 14.6 ms.
- An argument that a word names n times is written out n times. "`X_term` has goals that its tactic doesn't prove" at
  29000 nodes, and passed at 5600: make the argument the parameter of a `NAME/frame` program.
- A closed table is written out at each use: `succ U` made the Chess crate 15 MB, `plus` and `minus` 0.25 MB.
- Families of rel (`W⟪mem⟫`): a relation that depends on `E` is a program `E ⊗ A ⟶ B`, with the words `◌⨾◌ fib fam
  starₑ`.
- rel's word for every number object is an `abbrev` by cases, `sum {N = long} = …`, `sum {N = f64} = …`.
- `est lt` is the least member and `est geq` the greatest: `est Q` tests the pair with the member first.
- A typed program uses only verbs that `tools/programs.sh` imports.
- A long literal needs `max_macro_depth` and `max_macro_steps` (values in `unproved.sh`).
- "no rule matches" at a constructor in `program!`: two imported modules bring the name; import it from one.

## Rattle proofs (relk)
- `omega` proves ℕ goals, and `i * w` is opaque to it: pass `ap (λ i. i * w) h` or `mul-le-mul_right w h`. For ℤ use
  `grind`, and `grind (integers, range)` for `wrapped 64 v ≡ v`.
- `++` groups to the left: `append_assoc` first. List lemmas: `Rattle.core.specs.Lemmas.Unsafe.Elements`.
- Names used in a contract come in by `ghost { from std.List use map };`, one block each, above the item.
- A spec can't have the name of a `pub mod` of specs/Lib.antt.
- Packed bits: treat the bytes as one large number (`relk/specs/Stream.antt`, `Pack.antt`).
- A new 80 MB `Vec` costs more than filling it (page faults): write kernels with `out: &mut [i64]`.
- "a value that can't be dropped is lost here": bound `A: Object + Drop`, and take `?` before the value to be lost is
  made.

- One small function for each step, with one contract that names one spec abbreviation. A long function gives every
  goal the facts of the whole path, and its branches repeat proofs.
- An answer that may be missing: `Option` with `ensures { (at : _) → result ≡ Some at → … }`. `None` claims nothing,
  and the caller falls back to the function that is proved for all.
- Mutual recursion on one value: sizes `3 * depth t + 2`, `+ 1` and `3 * depth t` for the three functions.
- Bind the `Vec` inside an enum (`Col::Long(_xs)`): `known.ranges-_xs._xs-facts.1` says that each element is an i64.
- A specs module can't have the name of a definition or type in it once Lib.antt exports both.
- Macro rules match tokens, not `expr`: an inner rule can't match an expression again.
- `Simd` compiles to AVX2. AVX-512 is only in proved `asm fn`s. Shuffles of 64-bit lanes are slow on AVX2.
- `thread::join` takes two closures. A kernel that uses it has the clause `total_if { 2 < this-call.lock_limit }`, and
  so has every caller. The size is `2 * threads`, and `2 * it.threads - 1` in the closure.
- A program can be quadratic although each kernel is linear: `tk` counted the whole table once for each row, 14.5 s
  for 10^4 rows. Running a repeated row once (`relcol/src/shared.rt`) gives 13 ms.
- SIGTRAP on a long list: a function on lists calls itself for each member. No function in `rel/src` does: walk a list
  or a set by `Rest`, or take its `members`. A match on `Value::Cons` alone compiles and misses every `Value::Set`.

## Tools and working together
- Develop in a private copy and publish once it builds. Delete the old binary before `unproved.sh`: an old one ran and
  printed success.
- Bazel builds for AVX-512 (`tools/processor.bzl`), and a proved program then stops with SIGILL on a machine without vbmi2,
  vnni and vpopcntdq: build it there with `--define=processor=x86-64-v3`. Only a program with its verdict runs the code of
  an `asm fn`: `unproved.sh`, its demos and every `proved = False` binary run the Rattle bodies on any machine.
- `antt check DIR` checks a whole library: 1112 declarations without the cache in 1.3 s.
- With `CAP_JOB=X`, `cap` writes to `/data/tmp/job/X.log` itself, and the redirected file may stay empty.
- Several bazel commands at once: `flock -o LOCK bazel build …`. Two servers on one output base break each other's
  builds, and without `-o` the server keeps the lock after the build.
- "exceeds maximum size of --experimental_ui_max_stdouterr_bytes": add that flag with 50000000, and write to a file.
- `tools/programs.sh` outside bazel: copy the specs with `rsync -aL` to a folder that no antt-project.json stands
  above.
- Before you publish a shared file, compare it with the version you started from: whole-file copies undid others'
  lemmas. Then check the whole tree with the newest files merged in: two lanes that add one name each check alone.
- One copy of each shared declaration: look first, then claim it, publish as soon as it checks, definitions before
  laws.
- Two edits of one shared file: `git merge-file mine base theirs`, with a copy from before both as base.
- Lemmas live in `rel/specs/Lemmas`, one folder for `antt` and `bazel`: with `lemmas/` beside it, `tools/programs.sh`
  missed them.
- One text for several boards: a file module `mod Name (c d : ℕ) (table : …) where`. A client re-exports it with arguments
  (`pub from Name 80 9 units use …`) only in its header, so its tables stand in a child module.
- A result worked out once behind a `&` is a `KeyedOnce` whose key is the input: `relcol::tab::Shelf` lists its column so.
- `dec-eq` and `dec-in` do not unfold: a side condition that `refl` must settle is a `Bool` function on `ltb_ℤ`.
