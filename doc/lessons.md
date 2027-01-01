# Lessons: writing rel in AnTT and Rattle

Each entry was met in a run. A rule stands with its reason; search for the error text. What `skills/rattle` and
`skills/antt` of the Rattle repository say is not repeated here. Add an entry when you solve something that another file
could meet, and correct one that turns out wrong.

- [Specs and loop invariants](#specs-and-loop-invariants)
- [Proofs](#proofs)
- [Build and tools](#build-and-tools)
- [Fast code](#fast-code)
- [Packed columns](#packed-columns)
- [Measuring](#measuring)
- [Working beside other lanes](#working-beside-other-lanes)
- [Kernels: what to ask before a pass, and its price](#kernels-what-to-ask-before-a-pass-and-its-price)
- [Kernels: scans, runs, hashes and joins by ranges](#kernels-scans-runs-hashes-and-joins-by-ranges)
- [Planner: normal form and first rules](#planner-normal-form-and-first-rules)
- [Words of the specifications](#words-of-the-specifications)
- [Planner and compiler: marks, conditions, claims, drafts](#planner-and-compiler-marks-conditions-claims-drafts)

What was learnt on the old TPC-H and frame programs, mostly why they are fast, stands in
[lessons-old-programs.md](lessons-old-programs.md): read it before you make a query as fast as its old program.

## Specs and loop invariants

### Contracts in `.rt` files
- Give each step, a loop included, its own small function with one contract that names one spec abbreviation, because a
  long function gives every goal the facts of the whole path. A fast path is then one `if` between two functions with
  one contract.
- A result that is worked out once behind a `&` is a `KeyedOnce` whose key is the input (`relcol::tab::Shelf`), because a
  contract sees its key, and so says what it holds, where it sees nothing of a `OnceCell`.
- An answer that may be missing is an `Option` with `ensures { (at : _) → result ≡ Some at → … }`, because `None`
  claims nothing and the caller falls back to the function that is proved for all. A kernel's way of running is no such
  answer: the plan names it, and a trait without `Option` holds it, because a silent second way makes the run differ from its plan.
- Write the contracts of a draft before you extend it, also where all its answers are right: the 22 queries of TPC-H passed
  a chain that summed an image at two rows twice, where a set has it once, that lost an image of a key with two rows, and
  that took the ranks under two filters for one column. Keep a small program for each.
- A law about rows that a test keeps asks only of these rows (`maps-picks`, `folds-tally`), because a block that keeps no
  row is not read, so nothing is known about its rows.
- A kernel's word in `codecol/specs/Terms.antt` takes its type argument first (`{F : Type 0} → Tm → F → Tm → Tm`), because
  `Own Chained` needs a type in `Type 0`. A trial of codecol doesn't show it, only one of a compiled program does.
- A helper's `requires` carries the row equality its loop reads, not a summary of it, because a loop invariant can't
  recover it. A method called in a loop needs its `requires` from facts in scope, not from another `ensures`.
- State facts about rows that a probe loop needs as a `requires` of insert and find, and derive it from the table spec
  by one lemma at each caller.
- A loop that rewrites a slice (`for x in v.iter_mut()`) has `left.new ≡ map word left.old → whole.new ≡ map word
  whole.old` with `left = now.x-iterator.rest` and `whole = now.x-iterator-initial.rest`; `grind_qf` proves it.
- Write row bounds in `relk` as `j < 65536` or `nb ≤ 65536`, because a block has up to 65536 rows (`MAX_LG` is 16).
- A proof about a float after a rounding needs `canonicalize result ≡ canonicalize x` in the contract, because equal
  ranks lose the sign of zero. Widening an `f32` is `RattleFloats.Proofs.Narrowing.widened`.
- A generic function on threads states its totals for every call, because the default is at `this-call` and
  `run_map-allowed` or `-ends` stays open: `total_if { .. × ((call : _) (g : _) (k : ℕ) → F-Tr.m-total_if call g k) }`,
  or `spec { λ run. total_if (λ call .. ) .. panics_only_if .. requires run ensures }` (`relk/src/sink.rt`).
- A written `panics_only_if` needs every clause the inferred one has, `bounds-panic` included, or each callee leaves an
  open `-allowed` goal. `p.zz` prints the inferred sum, with `Lift ⊥` last.
- A `total_if` on a generic function loses "bound methods end" and a trait method can't carry one: quantify the method
  as above. Recursive closures need it too, with `panics_only_if { ⊤ }`.
- A closure takes no `spec`, `#[partial]` or `bounds-end`: to call a trait's methods inside `thread::join`, put the work
  behind a trait of one method (`relk/src/sink.rt` `Lay`), and the closure's totals name that method alone.
- A kernel that uses `thread::join` has `total_if { 2 < this-call.lock_limit }`, and so has every caller. Only the
  second closure may recurse, because the first runs with `lock_limit - 1`: write a threaded recursion as a chain, where
  one closure does one share and the other recurses.
- A pass with two outputs or an answer recurses over `pool::cut` and `thread::join`, because `Fill` has one output.
  State each part relative to its first row and add one append lemma (`relk_agg/src/scatter.rt` `count_from`).
- Start every crate root with `#![targets("x86_64-linux")]`, or each goal has to hold for a 32-bit `usize` too.

### Rust that Rattle reads differently
- Write `(x & 0xff) as u8`, because a cast that truncates in Rust leaves a fit goal. Write `if b { 1 } else { 0 }` for
  `b as u8`, which leaves a `converted` term that no import names.
- Rust's saturating `x as i64` of an `f64` is `core::num::casts::FloatCast::cast(x)`, because `as` asks for a whole
  value.
- Wrap both sides of an operator that can give a NaN, `MaybeNan::new(a) - MaybeNan::new(b)`. It also gives deterministic
  bits (`to_bits`), which the `f64` operators do not.
- Pointer casts for wide loads and stores are `core::slice::copy_chunk_at` and `chunk_at_mut` with
  `from_le_bytes`/`to_le_bytes`.
- Const generics work (`fn f<const W: usize>`), so a macro per width can stay a generic. A trait's clause needs a
  `ghost` member, and an impl can't add one.
- A trait over element types is a record to the proof: answer its `wrap`, `bits` and `load` goals with
  `record { is = e; low = e' }` (`relk/src/pod.rt`).
- A generic function's contract reads a bool const generic as
  `bool_parameter {𝓁} generics.REM (RattleGenerated.Logic.Constants)`.
- An enum that holds a slice of itself has no transparent constructors: give each level its own type. Keep a type's
  methods in one `impl` block, because a second one renames every goal of the first.
- Macro rules match tokens, not `expr`: an inner rule can't match an expression again.

### Names

Keep rel's paths, names, order and operators. Where AnTT forbids one, use one replacement, never a second one.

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

- A function and a constructor of one module can't share a name; constructors of different types can.
- A binder can't have the name of a constructor in scope (`P`, `L`, `at`, `last`): rename it, or import fewer
  constructors.
- `final` is a keyword of Rattle, so a typed program can't have that name. For a prefix function named `<`, rename the
  infix one (`use ◌<◌ as below`); for `⊥` beside the relation, `use ⊥ as none`.
- A spec file or module can't have the name of a `pub mod` of `specs/Lib.antt`, of a name that a `use *` there brings,
  or of a definition in it that `Lib.antt` also exports. A module hides a spec of its name.
- A spec named like an enum variant anywhere in the crate breaks contracts, with "must list named fields in order" at
  the function. It can show only after a merge: prefix helper names with their module.
- Two enum variants of one name in a crate can't both be named in a contract: `types.Cell` is one of them.
- A constructor applied to an argument is named by `pattern abbrev pub long = atom i64`, because a plain `abbrev` in a
  pattern binds a variable. `t.name` is a projection where a local `t` hides the module.
- All `from` lines of an `.antt` file stand above every declaration: move the imports of an appended invariant up.

### AnTT syntax and types
- `≫`, `⊓` and `⊔` have one precedence, left to right (all `infixl 50`, unlike Lean): parenthesize every right operand
  that is a composite, because the wrong reading still type checks in some places.
- A notation with several names needs a fixity line, `infixl 95 ◌⟪◌⟫`. `use ◌+◌ as other` loses the fixity.
- "expected a λ binder" at an arrow is a lambda written with `→` (it is `λ x y. e`); at a name it is a reserved word
  (`unit`).
- A pattern doesn't fit a product behind an abbreviation: nest it, `(_, (_, cuts, len))`, with one name for every part,
  because there is no "rest". A parenthesised group stays one component: `A × ((c : B) × P c)` is `(a, (c, p))`.
- A clause can't quantify over predicates in `Type 0`: state it on data, and quantify in a lemma in specs. A quantifier
  over relations lives in `Type 1`; in `Type 0`, quantify over tests `El A → El B → Bool`.
- `{X Y : _} → …` inside a type is refused; write `(X Y : _) → …`.
- `InRange` and `EachItem` in a type want a level: use `Word v` of `specs/MetaLoops.antt`.
- AnTT has no numeral patterns, so a match on op codes in a spec is a table, `pick op default ((3, ..) ∷ ..)`
  (`specs/Eval.antt`). It computes at a literal code, and a numeral in a clause is written `zero` and `suc`.
- A `pub` recursive spec doesn't unfold outside its module: write `unfolding NAME` under the signature, and
  `elim (f x) [` with the scrutinee in parentheses.
- `absurd` takes `Prim.⊥`; a value of `Empty` goes by `elim e [ ]`. The interval has no reversal: `sym p i`, not
  `p (~ i)`.
- std's `count` is in `std.Nat.ℕ` and Run's `occurs` in the native `ℕ`: the map `native` joins them.
- `Perm` needs `from std.List use Perm` and, on its own line, `use std.List.Perm` for `.refl .symm .trans .cons`.
- "NoModule" or `import cycle` on a new file: it lacks its `pub mod` line in the parent. A lemma that needs two modules
  goes into the later one, and the cycle error names the chain.
- A hypothesis inside a signature has explicit binders only: `(T : O) (f g : T ⟶ A) → …`.
- A `where` definition gets its own signature with the objects written out, takes no `abbrev`, `unfolding` or `_` in a
  type, and is elaborated before the side that uses it.

### Programs
- `run` gives the images of one value and `table` lists the pairs of a finite relation, for `°`, `dom`, `ran`, `asc`
  and `-`.
- A new constructor of `Tm` needs a clause in `den`, `run`, `exact` and `tabled`, one in `Typed` and `has`, and a piece in
  `code/specs/Pieces.antt` and `code/src`.
- "`table()` is `None`": `⟨ R │ S ⟩` and `R ≫ S` are listed from their first part, so put the part with finitely many
  left ends first, `⟨ dom c │ c ⟩`. `⊤` can't be listed: test the other side's values.
- `est lt` is the least member and `est geq` the greatest: `est Q` tests the pair with the member first.
- rel's word for every number object is an `abbrev` by cases, `sum {N = long} = …`, `sum {N = f64} = …`.
- Families of rel (`W⟪mem⟫`): a relation that depends on `E` is a program `E ⊗ A ⟶ B` (`◌⨾◌ fib fam starₑ`).
- State a premise about a table, such as a unique key, only of the columns that the program takes: the others are blank in its
  frame, so `unique (orderId △ lineId)` is false there, and a contract with it says nothing. Give the program a `Db` whose other
  columns are empty, prove that a `Db` with the same taken columns has the same answer, and test the premises on such a frame.
- Write an order as `lessAt t e`, not as `π₁ ° ≫ ltAt t e ≫ π₂`: `settled` knows only the first.
- A typed program uses only verbs that `tools/compile.sh` imports. A long literal needs `max_macro_depth` and
  `max_macro_steps` (values in `.bazelrc`).
- "no rule matches" at a constructor of a compiled program: two imported modules bring the name; import it from one.
- Ask of a word that is partial what its callers get where it has no image: `take 10` of 3 rows gave no list, so `topK 10`
  gave an empty table with no error. Mend the lowest word that no caller needs partial: `rdrop` stays, as `rdrop 1` of the
  empty list must have no image.
- State "another row of the same key differs" as a count of distinct values above 1: the relation of all such pairs has
  no room at 6 million rows.
- Write `dom R ≫ ⟨ 𝟙 │ R ⟩`, not `⟨ 𝟙 │ R ⟩`, for a table on one side of a join: `𝟙` has no list of its rows.

## Proofs

### Reading a goal
- Probe a known fact with `let z : ℕ = known.X in ?h`, which prints its type. Ask for all you need in one trial.
- A proof that is left out of `proofs/Lib.antt` prints the same facts with their types, and the goal.
- Binding a call with `let` renames its record (`fill_of` becomes `fill_of-fill`), a `return` added in a branch renames
  every goal below it, and a generic goal name moves with them: split the old body into its own function instead. A test
  of the arguments added to `main` of `bench/decode` broke a goal further down; in a function `check` it didn't.
- Bind a field in the arm of a `match` on an enum with an invariant (`Due::Of { a: _a, .. } => ()`), because an arm that
  binds none has no fact of the invariant.
- Two derefs of one `Box` are two results in `known` (`deref-c`, `deref-c-in-Long`): `subst` along the one the goal
  names.
- A borrow's final value is linked per match branch (`way.end-value`, `way.end-o`), not at top level. The write back of
  `v.as_mut_slice().split_at_mut(at).1` is `as_mut_slice.ensures.after ∙ end-value-2 ∙
  split_at_mut.ensures.writes_back`, then `ap₂ ◌++◌`; a second value of a kind is `value-2`.
- For a `Vec` inside an enum, bind it first (`Col::Long(_xs)`): `known.ranges-_xs._xs-facts.1` bounds its elements.
- A later goal gets the invariant of a struct built earlier by applying that proof,
  `F-invariant_of-s known.at-invariant_of-s`. Two goals of one function may have different `known-N`: state their shared
  lemma on the common `known.before`.
- A result `&'static str` is a reference: `elim result [ | Ok v ↦ .. | Err e ↦ .. e.now .. ]`, its text `bytes ".."`.

- A call that moves into a `match` arm takes its facts along, to `known.match-x.branch`: prove by one `elim` a tuple of what
  both arms give, with its type written, and the rest of the old proof stays as it was.
- State "the ends bound the answers" once, as "the function doesn't fall between these ranges" (`specs.Grows`), because each
  verb then needs one short lemma. Subtraction falls in its second number and has its own case.
- One more `return` can join all of a function's results into one goal with a branch for each. Put the new way in a function of
  its own and end it with `return if c { f(..) } else { Ok(None) }`: `totals` in codecol/src/groups.rt kept a goal for each.

### Steps that do not go through
- "`omega`: the goal is not yet determined" as an argument of `ap₂`: name all four ends, `ap₂ f {x = …} {y = …} {u = …}
  {v = …} omega omega`, because `omega` doesn't choose them.
- `omega` does not compute and takes a product as opaque: `ap pos omega` for `pos (0 + m) ≡ pos m`;
  `ap (λ i. i * w) h` or `mul-le-mul_right w h`; `mod-eq_of_lt` for `b + 1 ≡ (b + 1) % address_space t`.
- `grind (integers, range)` proves `wrapped 64 v ≡ v`. Bit operations are opaque to `grind`, so its counterexamples are
  spurious: `elim` on the branch record instead, and give an `elim` in a `let` its type.
- **Put arithmetic in a small lemma over natural variables where `known` is large** — `omega` breaks off on a big record or on
  a term like `reach … 1024` in reach, while the lemma holds only what the step needs.
- `omega` doesn't read `ltb a b ≡ false` after a jump: put `(ltb-eq-false_iff _ _).0 h` in a `let`. Bound a loop counter
  below 2^64 by a `requires` on the rows.
- A record of sums that several loops carry gets one predicate over (function, from, count), `Sums-over`, and lemmas for
  one more piece, for the same rows counted from another place, and for a list that ends. The loops then hold no sum of
  their own (`relcol/proofs/Lemmas/Moments.antt`).
- `suc k` computes and `0 + c` with an open `c` doesn't: `omega`. `some_inj` is an iff (`some_inj.0 e`); `Err_inj` and
  `Ok_inj` don't exist, so take the field by `ap` of an `elim`.
- `zip_with` stays closed: add `unfolding zip_with` under the signature.
- "the numeral `0` takes its meaning from the type expected here": `length-replicate {A = ℕ} n 0`. "no instance in scope
  fits" for `OfNat0 long`: name it on the `use` line, `use long_zero`.
- The level of a lemma over `converted {𝓁}` is never inferred: write `as-size {𝓁} ..`.
- A goal at a concrete `T = i64` keeps `int_of` as a member of the trait impl, and `unfolding` is refused: state the
  list with that member (import from `..contracts`) and prove `(x) → int_of x ≡ x = λ x. refl`.
- A `_` left open makes `grind` wait: bind its facts in a `let` before it.
- A `-size` in `Invariants.antt` takes the generics and each trait's members first, a closure's one more.
- In a `thread::join` proof a closure's pre is `record { lower = (tuple) }` and its ensures are `joined.0.lower`.
- A loop that reads blocks gives the read one helper with `length` and `rows` clauses (`relcol/src/prefix.rt` `read`),
  so each number is one `seen` step. `specs.Scatter.at-bound` turns `get_elem? xs i ≡ some x` into `i < length xs`.
- Packed bits: treat the bytes as one large number (`relk/specs/Stream.antt`, `Pack.antt`).
- Floats by value: `HasValue x s a c` with `add-is`, `mul-is`, `div-is`, `lt-is`, `eq-is` of
  `relk/specs/WholeFloats.antt` turns an operation into `round` of a fraction or a test on ℕ; `round_exact` and
  `round_whole` give the value back. `bits-back` and `add-canonical` of `specs/Eval.antt` drop a canonicalize.
- An `asm fn` has the goal `<module>-<fn>-asm-by_hand` and its named requires come as one record; after `cmp` the state
  differs by its flags, so rebuild the progress record field by field. One asm serves every width if it computes its
  shuffle indices, shifts and mask from the width at entry (`relk/src/simd512.rt`), and every lane size or operation if
  its body takes them as a parameter (`comparing : Size → Body`), because `run` computes with them left open. An
  argument after the sixth is `within 3 i`, because area 3 is the stack. Rattle has no `vpshrdvq`.
- A proof that needs an assumption still passes when the assumption grows: state as a theorem what is not needed
  (Rattle's `only_a_mapping_needs_a_file`), then loosen the clause by hand and see it fail for that reason. A trial
  with 15 refused declarations showed nothing, because a name was not in scope.
- A new field of a record that proofs build needs every place that builds one, and a copy, `record { .. }`, doesn't
  name the field: search for the record's name in all crates.
- In a contract of a method with `&self`, write `self.now.field`: "record `…RefValue` has no field" means that `self` is
  the reference.
- A fixed array loaded to lanes rejoins the list by a `Spelled l j s` helper (`relk_agg/proofs/Scan.antt`).
- `omega integers` stops at 64 facts, so it proves sums of integers but not an identity with several products. Use the
  ring laws in `Rattle.core.specs.Lemmas.Numbers.Integers.Ring` on plain variables, then rewrite with the result.

### Recursion and unfolding
- `mutual` unfolds as a whole: `abbrev mutual`, or one `unfolding` line first inside the block. A `where` helper can't
  have its own: put it under the signature of the enclosing declaration.
- `unfoldable` definitions stay closed until `unfolding NAMES`, and a record written with `unfolding f` stays shut where
  `f` is closed ("ExpectedRecord"): prove the fields as lemmas and build the record without the line.
- An `abbrev` with an `unfolding` line unfolds only where all that the line names does: give record fields types that
  match without one.
- "NestedRecursion": put both types in one `mutual` block. "NotStructural": name the step without recursion and use it
  in both places. "NotExactSplit": every clause takes the same number of patterns.
- "elim needs its type here": a `where` helper by clauses. "no clause covers the case `f b [] x'`": add
  `f b [] h = absurd h`.
- Mutual recursion on one value takes sizes `3 * depth t + 2`, `+ 1` and `3 * depth t` for three functions.
- `sup a r ≡ sup b s`: `path_j` on `a ≡ b`, with `s` and its equation inside the motive (`tree_inj`).
- `dec-eq` and `dec-in` do not unfold: a side condition that `refl` must settle is a `Bool` function on `ltb_ℤ`.

### Implicit arguments
- Implicit binders stand in the leading telescope only. Give one by name, `f {A = A}`, because `f {A}` is read as a
  level. A pattern `{P = P}` passes `antt check` and Bazel refuses it: use another name.
- `≤`, `Decided` and `El` compute, so AnTT can't read `R`, `S` or the object back ("implicit argument … was not
  determined"): give `{R = …} {S = …}`, or prove the inclusion at a point, `thm R p t h = at-same e p t (step p t h)`
  with each `step : R ≤ S` typed in a `where`.
- An object that signatures use is an `abbrev`. A law with no `{A}` in its type stands outside `mod _ {A : Obj}`.
- Fold `simple R` or `Decided R` into a record (`Once`) when a lemma has to infer `R` from it.

### Laws over any allegory (`rel_laws/specs/Core/Allegory`)
- A structure is a record over the hom family, passed to the file that proves its laws as a parameter, not an instance
  argument, because AnTT can't read it back from `≤`. `DistributiveAllegory 𝒜`, `DivisionAllegory 𝒜`, `PowerObjects 𝒜`
  and `PowerAllegory 𝒜` are records over one `𝒜`.

```
from Rattle.rel_laws.specs.Core.Allegory.Structures use Allegory
mod Allegory {ℓ κ μ} {O : Type ℓ} {◌⟶◌ : O → O → Type κ} (𝒜 : Allegory {ℓ, κ, μ} ◌⟶◌) where

infixr 30 ◌⟶◌
open 𝒜.category use …          -- ≫ 𝟙 assoc id_comp comp_id
open 𝒜.ordered use …           -- ≤ le_refl le_trans le_antisymm comp_mono
open 𝒜 use …                   -- ⊓ ° and their axioms
from Rattle.rel_laws.specs.Core.Cat.Ordered 𝒜.ordered use calc◌, ge_of_eq, le_of_eq, ◌=⟨◌⟩◌, ◌■, ◌≤⟨◌⟩◌
```

- Bazel refuses a named module with a body inside another file ("this module needs a file of its own"), which
  `antt check` accepts. Put `mod NAME PARAMS where` in its own file and `pub mod NAME` in the parent; `mod _ PARAMS
  where` may stay. A child file may not have the name of a record that its parent declares or takes by `use`.
- A law in the module of a record is no field: `from …Tabulates use swap_eq`, then `swap_eq 𝒜 h`.
- There is one text of each law. `Core/Allegory` passes the block on at `relations El` (`pub from … use …`, a definition
  by `unfoldable pub from … use dom`): add the name of a new law to that list.
- A chain of inclusions is `calc R ≤⟨ h ⟩ S =⟨ e ⟩ T ■`: an equality step is `simp (assoc, recip_comp, …)`, a monotone
  step `comp_mono h (le_refl _)`. A `ruleset` can't hold names that `open` brings in: list them in the call.
- The path of a block is written in full (`Ordered 𝒜.ordered` alone, or in a `use` list, is refused). `open` of a
  parameter needs the block or an enclosing `mod _`; inside a record it stands directly under the field that it opens.
- An implicit is named as in the law's own signature, and the abstract laws use rel's `X Y Z`: `recip_id {X = C}`.
- At `Obj`, `P` holds finite sets: `PowerObjects` holds, `PowerAllegory` does not, because `Λ R` is not entire for an
  `R` with an infinite image. State such a law over `PowerObjects` with `𝟙 ≤ Λ R ≫ Λ R °` as a hypothesis, and one that
  rel proves through `P(𝟙) = 𝟙` or `P(R S) = P(R) P(S)` with those two as hypotheses. `Core/Allegory/Model` has the full
  `PowerAllegory` for relations between all types, given `SmallProp`.

### Relations and ties (`core typed.X ≡ rel.X`)
- Ties stand in the crate `X_tied`, beside `X_programs`: every compiled program and kernel depends on the latter, and would
  be built again after an edit of a law.
- A word made of `π₁ π₂ ⟨│⟩ cons cat` and guards: prove `word ≡ graph f` with `maps_comp`, `maps_pair`, each guard
  `≡ corefl P` with `dom_comp_cor`, then reason about lists. This replaces a lemma for each guard and word.
- One lemma `X-iff` for each relation, `(X.rel a b).0 ↔ ∥ what it says on lists ∥₁`, then rel's equation from two of
  them by `ext` (`Lang/Laws/Count.antt`). Equations on paths are `≡⟨ ⟩ ∎` from `std.Path`.
- rel is classical: where its proof splits on a relation or chooses, take `Decided R` as a hypothesis; `mu` ranges over
  tests, so a law with a relation below a `mu` needs it too. `Λ R ≫ est Q` needs `Λ R` entire: `lamFlatEntire` with a
  `Decided R`, or `lamListedEntire` for a `Listed R`.
- A sum of 0/1 marks is a tally in ℕ (`sum_marks`); a lax law is a `Square`, and a chain of them is `h ⨟ k`;
  vectors are in `Lang/Laws/Vec`; laws on bags go through `bagify_iff` and `bcons_iff`, both about `Perm`.
- `means` and `tied` (`Lemmas/Meant`) hold for every program, so only one path for each word remains. Give the program
  rel's own text, which costs one line a word; another text costs a proof about lists.
- State a word's tie for a list of any length and every parameter, because a bound `U` needs `core U ≤ 𝟙`. One tie for
  every size is `mod _ (z : typed.Size) (fair : Fair z.game) where`, where `Fair` holds as `Bool` functions what the
  proof reads off the data. With a parameter such as a board, work on its fibre.
- A list whose length is a parameter doesn't unfold: `subst` along the theorem of its size. A guard on small data can
  be a theorem by `refl`. Don't unfold down to `rel` to make two sides agree, because the check stops at its step limit:
  use the word's equation, `unfolding spec.f Row.times stepOn`.
- Fields that other modules read are `pub` in the record (`pub side : ℕ`).
- `Λ R` has a value when `R` is finite (`fin-comp`, `fin-pair`, `fin-join`). A bounded fold equals rel's `star` or `mu`
  when no chain has as many steps as rounds (`MeantWalks`, `Laws/Rounds`).
- `fix F` can be data in `Obj` and a type in AnTT (`Obj` and `PF` in one `mutual` block, elements `std.Mu.Mu`): use
  `initial F` of `Lang/Laws/Lambek`, which needs no `Decided`. One half of each `μ`/`ν` law asks `Decided`. `cata` is
  recursion on the tree, not a least fixed point.
- A law about the rows of a table may fail for a relation with gaps or repeated numbers. Ask `Rows n x`, one row at
  each of 0 ... n - 1, and get it from `table-rows`: its premise `table (erase t) ≡ some (numbered 0 vs)` holds by
  `refl` for a generated table, 1000 rows in 0.2 s.
- rel's joins number their rows with an `i64`, so a law that does without the join needs `fits (pos (n * suc m))`:
  write it as a premise with this reason, because rel has no answer for more rows.
- `Bag A` is the ordered list of its members, so equal bags are equal; `lt_sorted_unique` gives equality of lists.
- A law about groups takes no `flat C`, because whether a row is the first with its key is decided from the row's one image and not
  by trying every key: `dec-first` asks `image`. So the ties cover a query that groups by a text (Q21 by `s_name`).

## Build and tools

- A fact under a quantifier is given at its arguments before `grind_qf` is called (`tools/compile.sh`, `opened`), because it
  decides first-order facts only. With `has-all [ "Customer", "Complaints" ]` a piece's fact and goal differ by the equation of
  the literal list, and the whole fact was "outside". Only programs with literal texts get such an answer.
- The generated `hull` goal of a kernel says "for each row an image within these bounds": it takes the call's claim at the row and
  gives the tactic the equation alone. Left whole, `grind_qf` stopped at its limit for a `Masked` of Q12, where the other
  hull goals had passed.
- A generated `…-drop-value-ends` goal is answered by `grind_qf only`, because the goal unfolds to a truth about the nested type
  alone; with the facts of the function in reach `grind` reads those first and breaks off at its limit.
- A part without order (TPC-H 11 sorts by value alone) changes places between two runs of DuckDB, so `answers.sh` asks for a
  second key; else a right answer fails now and then.
- `antt check` on the specs is not the verdict: specs passed it while `bazel build //rel` failed on the contracts of
  `rel/src`, and an unproved build says nothing about a proof. Run `bazel build` before you hand in.
- Name a new test module in `unproved_tests` of its BUILD.bazel, or prove it, because `bazel test` passes without and
  only the build with proofs says "has goals that proofs/ doesn't answer".
- "LOG_DIR_CLEANUP_FAILURE" (rc 36) is a full disk: each clone has its own output base, up to 36 GB. Run `bazel clean
  --expunge` in a clone that is finished, because the disk cache makes it again.
- A build trusts the results that AnTT kept (`.bazelrc`). `--config=fresh` proves everything again: only on request,
  because it does all the work of the caches anew.
- After a change to a published spec, build the packages that use it: only Bazel reports a proof that no longer erases.
  In Rattle, build the `_theorem_test` targets of the crates that cite it
  (`bazel query 'kind("_theorem_test rule", //pkg:*)'`): `bootstrap/proof` admitted all 51879 declarations while 10 of
  11 theorem tests failed to build.
- State which theorem ties a typed program to the relation of the same name, or that none does. Passing guards are not
  enough: ties found wrong programs that passed every guard. Compare statements, not names.
- After a goal list ends with rc 0 sooner than expected, falsify one argument in an `ensures` and check again: the run
  must name the goal. A trial limited to some goals does not report the unproved ones.
- A dev run lists goals only once every proof file elaborates; before that it shows one syntax error a file.
- Build a package's `.dev` target once and then run its binary with `--only PREFIX`, which takes seconds without Bazel.
  Build again after adding or removing a file. It checks only the modules that a chosen goal uses, so rc 0 says nothing
  of a new lemma file until the proof of such a goal imports it: one with a hole passed.
- Bazel reads the tree while it builds: draft the next step in a copy of the specs with its own `antt-project.json`, and
  copy it in when the build ends. To check specs alone, a folder with `antt-project.json` whose `src` links to them and
  `antt check --allow-holes src/X.antt` takes seconds.
- `antt` is not on `PATH`: it is `build/cargo/release/antt` of the Rattle repository. `antt fmt` sorts and wraps
  imports, but needs an `antt-project.json` above the file.
- `bazel` is bazelisk: run it only under a `.bazelversion`, even for `--version` or `shutdown`, because elsewhere it
  fetches the newest release from the network.
- Several Bazel commands at once: `flock -o LOCK bazel build …`, because two servers on one output base break each
  other's builds and without `-o` the server keeps the lock.
- "exceeds maximum size of --experimental_ui_max_stdouterr_bytes": add that flag with 50000000, and write to a file.
- `tools/compile.sh` outside Bazel: copy the specs with `rsync -aL` to a folder that no `antt-project.json` stands
  above.
- Bazel builds for AVX-512 (`tools/processor.bzl`), and a proved program then stops with SIGILL on a machine without
  vbmi2, vnni and vpopcntdq: build there with `--define=processor=x86-64-v3`. A crate that has or calls an `asm fn` for
  AVX-512 needs `processor = PROCESSOR`, or the build refuses it.
- Finish every edit under Rattle's `logic` before you bootstrap, because the compiler holds a hash of it: "this compiler
  was built with another logic". `./bootstrap.sh OLD_COMPILER` took 895 s on 16 threads; without an old compiler
  Rattle's README says four to six hours.
- After a change of Rattle's model, repair with `antt check` in the project and in the mounts of its dependents, with
  one `ANTT_CACHE_DIR`: 0.3-5 s once it is warm, where Bazel takes minutes. A second checkout needs `build/mounts`,
  `build/x86-model` and `build/call-table` copied from a fresh one, not mounts of another checkout.
- Bootstrapping writes `build/mounts/linux` without three modules that the tests of `refinement/linux` read: copy the
  folder first and put it back.
- Declare a new system call in `std` (`src/os/mapping.rt`) and use it from there, because Rattle accepts
  `#[system_call]` only in `core`, `alloc`, `os` and `std`.

### Checks that exit with 0 and check nothing
- Check a crate by `bazel run X.dev`, never by `bazel build X.dev`, because the build only writes the script that checks:
  a hand-in with every `.dev` "green" had a crate with 8 open goals and 13 failed price tests.
- A change of the way that a kernel runs has a told draft of all 22 beside its `.dev`, because a way that is missing for some
  data shows only in a run: an order whose image holds a text had no bounds, and Q2 and Q21 stopped there.
- When a new wrapper comes into the plan (`Lone`, `Among`), look through `tools/compile.sh` for every place that asks for
  an older one by its name, because the script picks the proof of a goal by that name and leaves the new one without.

## Fast code
- Derive what the query must read and in what order before trimming a profile, because a program can be quadratic with
  every kernel linear: `tk` counted the whole table once for each row, 14.5 s for 10^4 rows, and 13 ms when a repeated
  row ran once (`relcol/src/shared.rt`).
- A kernel fills `out: &mut [T]`, because a new 80 MB `Vec` costs more in page faults than filling it. After a parallel
  scatter, hand each chunk its own `&mut` pieces of the output instead of joining temporary buffers.
- Read a filtered or picked column in place, block by block, and don't decode it whole: at 10^7 rows (three queries, 1
  and 8 threads) in place missed the cache 19-59% less and wrote no 80 MB column, at more instructions and between 10%
  less and 11% more cycles. Where the places are random and many (`Among`, `pick`, list columns) keep `whole()`: reading
  in place there cost 9-25% more cycles.
- The same holds for what is computed from a filtered column: a filter commutes with a function of one row, so arithmetic,
  the packing of two keys, a key's words and the test for ascending rows read the rows through the filter (`&Nums` as a
  `Producer`, `Nums::close`), and only the result is packed. Store the kept rows only for what reads them more than once
  or out of order, such as a sort of several passes.
- Where a filter leaves most rows, compute on the rows as they were stored and pick from the answers: gathering the
  kept rows of each input costs more than the few answers nobody reads. It needs the blocks' ends to show that no row
  overflows, also the rows that the filter took out (`calc::calc`, `Nums::under`). TPC-H Q1 keeps 98.6% of its lines:
  60.3 → 55.5 ms.
- Share out sums of lists by chunks of 1024 rows, with a place for each list and each chunk (`relcol/src/totals.rt`),
  because a share of output rows leaves a long list to one thread, and a share of member rows leaves many short lists
  to one: a million lists of one row beside one long list went from 4.6 to 18.7 ms. `variance` on price went from 19.3
  to 13.1 ms on 8 threads at 10^7 rows. One thread, and lists below 16 rows on average, keep the direct way.
- Copy kept rows by runs, not one by one: in a filter of 10^7 rows, 707503 kept rows stood in 6925 runs.
- Measure a kernel's share of a program before writing its asm, and count the unpacking that feeds it: comparing alone
  was 15-20% of a filter by time, and its port was put off for a gain of 3%. A kernel that unpacks and compares in one
  pass then took a range test of 1024 rows of `price` from 597 to 22 ns.
- Look for the better algorithm before the wider vector: with an exact multiplier (Granlund and Montgomery), `div` by
  one number needs no correction, and 1024 rows of `time` went from 963 to 143 ns in lanes of 4. AVX-512 then gave 117.
- Take a C prototype as a reason to try, not as the result: 1.35x for `price + size` became 1.17x in the proved kernel.
- Time the whole verb after a kernel, because the rest then dominates: a running sum of a block went from 552 to 142 ns
  (prototype), all of `prefix::sums` from 3097 to 1646.
- In `est q`, a member still unbeaten may be dropped only after it has faced every member of its list, the beaten ones
  included, because `q` need not be transitive: a member that is already dropped can be the only one that beats a
  survivor. So rounds are sound only if each faces the next members of the whole list, never of the survivors.
  Rounds also avoid building all m*m pairs of a list at once.
- An argument that a word names n times is written out n times, and a closed table at each use (one made a crate 15 MB
  instead of 0.25 MB): make it the parameter of a `NAME/frame` program. A goal left unproved in `X_term` at 29000 nodes
  passed at 5600.
- `Simd` compiles to AVX2 and its shuffles of 64-bit lanes are slow: AVX-512 is only in proved `asm fn`s. A processor
  without it, and an unproved build, runs the Rattle body, which can be slower than the loop that it replaced: the
  strict order of `time` took 8.9 ms there and 3.6 before.
- An `asm fn` can't be generic: share one term, prove it over numbers (`src : ℕ → ℕ`), and give each element type an
  `asm fn` with a few lines of proof. Its reference body must not go through the trait method that calls it. A new
  method of `Elt` adds a case to every `...-allows` and `...-total_if` list.
- In a proof about asm, `run` stops at a jump: after a branch to a label write `run (...)` again. `omega` can't read a
  flag: use `(ltb-eq-true_iff _ _).0 h`.
- Put the test of an asm loop at its end. A loop over 64 bytes takes one more cache line in some builds, by where the
  function lands: 0.8 cycles a turn.
- Let a block that its metadata doesn't settle cost one block, because `grade::bounds` turns it into a read of the whole
  column: a float cast to itself went from 1.7 to 0.01 ms at 10^7 rows, on one thread.
- Pass `worth` the blocks that will be read, not those still to be looked at, because threads are started for blocks
  that the metadata settles: the same cast took 0.049 ms on 8 threads and 0.010 on one.
- A step's time on the main thread is that of its own leaves in the profile. A leaf that steps share, such as `unpack_add`, goes half
  to the step before it and half to the one after. Check a draft's gain against that sum: it was 28 ms where a table had 59.
- Let the number of threads follow the work (`pool::hands`): each start costs the caller 19 us, so `k` threads take `k` starts and
  a `k`th of the work, least where `k * k` starts are the work. A filter of 0.2 ms gets 3 threads, not 8.
- Before a step gets threads, count its calls and the length of the longest, not only its sum: 16.8 ms of `widened` over
  the 22 queries of TPC-H are calls of 0.28 ms and less, which take 3 threads at most and save 8 ms, not 15.
- Make a block's scratch only on the path that uses it, as an `Option<&mut _>`, because zeroing 7 KB for each block
  showed in a running sum: `cumSum` went from 12.58 to 11.84 ms without it (10^7 rows, one thread).
- With scattered writes, keep each `&mut [T]` whole in a `Vec` and count in a `Vec<usize>` beside it
  (`to[v][c[v]] = x`), because cutting a slice for every row stores four words more.
- `vec![0; n]` gives new 4 KiB pages: good for threads that fill it once, bad for one thread or many random passes (page
  table misses). Measure both. Where most cells may stay empty, take `noroom::zeroed` and not `vec_of`, which writes
  every cell and so touches every page.
- A `Vec` or `Box` that gets no memory stops the program with SIGTRAP (rc 133) and no message, so a step that multiplies
  rows asks first with `room` of `relcol/src/col.rt`, which touches no page. It sees `ulimit -v`, not the
  kernel's overcommit.
- `match room(..) { Ok(_) => ..` keeps the probed vector until the arm ends, so the step needs twice the memory: name it
  and drop it first. A test of a refusal asks for more than 2^47 bytes, because a machine without `ulimit` grants 2^35.
- A failure returns its reason, also from a shortcut: "does not apply" is `None`, "found no room" is an error, so a
  shortcut answers `Result<Option<_>, _>`. A fallback that hides the reason made programs run on lists unseen.
- A new form of a column makes every `match` on the old one decline: search all readers of the old constructor before
  the merge, and give each a demo row that asserts an answer. The first rows of keys declined a filtered column of rows;
  once they looked under the mask, an intersection of 5·10^6 with 5·10^6 rows went from 100.7 to 54.4 ms.
- The order of the additions is a part of what a sum of floats means: fix it in the spec by place in the list (sixteen
  lanes, `rel`), so that neither threads nor blocks change the answer, before you write the kernel.
- Subtract integers before rounding: `(x - mean) / deviation` with a rounded mean was off by up to 911309 units of the
  last place for a row near the mean (10^7 prices by symbol), and `(n x - Σx) / (n deviation)` loses no digit there.
- Distinct keys from few in many rows: a sieve of 65536 slots, each with the last word of its hash, drops nearly all
  repeats in one pass, and a sort of the rest is short. `di` on sym, price went from 20.7 to 8.4 ms at 10^7 rows.
- SIGTRAP on a long list is also a function on lists that calls itself for each member: walk a list or a set by `Rest`,
  or take its `members`. A match on `Value::Cons` alone compiles and misses every `Value::Set`.
- A table keyed by (key, row number) and looked up in itself has each row at its own place, since the row numbers alone
  differ: `matching` asks `order::distinct` for one such column. A running sum by key went from 13.7 to 0.73 billion
  instructions at 10^7 rows, because three sorts went away.
- The columns of a cut table are picks of slots. Run a kernel over the slots and answer with the same picks, instead of taking
  the rows out first: a running sum by key went from 3.6 to 1.9 billion instructions for five runs at 10^7 rows. Questions
  about order can be asked of the slots too, since picks of a column that never falls never fall.
- A left fold that a sort only serves can run in the order in which the rows already lie, with one cell for each key: a running
  sum by a key whose rows lie apart went from 1.6 s to 0.034 s (10^7 rows, one thread). The places climb, so the rows of a key up
  to a row are its images in order. State the cells by the tally's own spec with "the rows so far" for "all rows": its laws
  then serve as they are.
- When a second way into a proved function shifts the names of its goals (`spare-2`, `spare-3`), give the new way its own
  method: the old proofs stay, and the new one has one goal.
- Before you prove a shortcut, break on the slow function with `gdb` and read which columns enter it. A first shortcut for
  two `Nums::Stored` was proved in full and never ran, because the columns were `Nums::At`.
- A try that may end in None must not do the work of the other way first. `written` asked an order for its whole table to
  make a grid, 60 ms for the first 10 of 10^7 rows, and the table way that followed asked for ten ranks. The piece's `reads`
  tells beforehand that it goes by an order.
- **An unread text still costs when its table is opened: count the calls that grow with the characters, not with the rows.** A comment
  beside the numbers of `orders` made Q22 of TPC-H 4.0 → 11 ms, though Q22 never reads it. Opening asked of each of 72.8 million
  characters whether it is one, in a mask with a bit a character, and called `picks.ends` 144,889 times against 2,772. The bounds of the
  whole column answer that without a mask. A breakpoint that prints the caller found it at once; the profile showed four functions of
  5 to 10 % that every query has.
- **An unread column costs nothing only when it is never opened, and what stands in its place is the worst case of every
  early exit.** A program now says which columns it takes, by `need` of its compiled term, and the others are zeros.
  Real columns leave the test "is every row one number?" at the first block. Zeros go through all 5,860 blocks of
  `lineitem`, and Q19 asked 95 times or more: 21% of its instructions. The test is now one loop without a branch over
  the bases and the widths, 2%. Q8 fell from 457 to 279 million.
- **A tool that parses a term by its first `∷` loops for ever on a list.** `compile.sh` cut an entry inside the patterns of a `like`,
  the brackets no longer closed, and the search for the depth never ended. It looked like a slow equality of terms, which takes 0.3 s.

- A calculated column in a pass is a step, not a column: read as a column it is worked out for all 1024 rows of a block, also
  where a set leaves 40 of them. Split it into registers, which hold only the rows left. Behind its end a column reads as 0, so
  the split asks first whether the word makes 0 of 0 and 0.
- A program that ends in `fold ≫ f` missed the one pass by group, because the recogniser wants the fold last. Move `f` out of the
  fold's way by a law for any `f` (`codecol/specs/Regroup.antt`), not by a kernel for each `f`: the average by size went
  from 112 to 19 ms on one thread and from 69 to 7 on eight.
- `⟨ π₁ │ s ≫ h ⟩ = ⟨ π₁ │ s ⟩ ≫ ⟨ π₁ │ π₂ ≫ h ⟩` holds of `run` on pairs only: off pairs the right side gives nothing where `h` may
  fail on the left. State it after a `⟨ p │ q ⟩`.
- A rewriting that `compile.sh` runs is computed in the program's proof too, where a table is a variable. Decide by patterns on
  constructors: comparing a term with its rebuilt copy never ends at the table. The trial build doesn't show it, only the proved one.
- A rule that needs two parts of a term to be the same (`⟨ dom r │ r ⟩`) reads the answer off the same program on numbered
  tables, and the proof gives one `refl` for all the parts (`asks` in `codecol/specs/Rowwise.antt`). A table can't be compared
  there: `mark k` has no proof that it is well typed, so `stand k` takes its place.
- Sum squares of distances from the middle of a column, not from its low end, and move the sums back in 128 bits: from the low
  end the prices' squares of 10^7 rows came to 1.18 * 2^63, from the middle that the metadata gives to 0.75 * 2^63.
- A fetch by row number tells `calc::offered` or `fetched` what a row costs, 2 ns near the last one and 12 more for a miss
  (`col::pace`, `By::COST`), and `pool::hands` makes the threads follow from it. By rows alone it split only from 262,144 on,
  and fetches took 84 ms of the 22 TPC-H queries at 8 threads, nearly all on one (scale 1, timed in an unproved build).
  Rows that a filter left are priced by the rows they are picked from (`Nums::cost`): all those blocks are decoded.
- Where both sides of a meet give each row one number, two comparisons of whole blocks say which rows are equal. A loop that
  asks each row for its member took 46 of 168 ms, and the bits need no list of ends (10^7 rows, one thread, unproved build).
- To add up rows in parts, implement `Parts` (`relcol/src/parts.rt`): it cuts the rows, gives a thread to each part and joins the parts,
  for any type of cells. A kernel proves what one part holds and that two parts join. Give `joined` what a row costs: at the
  price of an addition `run_map` kept one thread for kernels of 2 ns a row that `hands` had given eight.
- A hash table beyond the cache costs a miss for each word. Mix the words by an odd factor, split them by their upper bits with
  the stable radix pass, and give each part a table of its own: 5 million (time, price) words took 101 ms instead of 242 on one
  thread, and 58 instead of 213 on eight. While the one table is 16 MB or less, the split gains nothing. The factor has an
  inverse modulo 2^64, so the words come back by one more product, and the pass needs no hash of its own and no new proof.
- Let a unit return a list of its own (`Fill<Result<Vec<_>, _>>`) where the parts differ in length: the proof of slices of one
  shared list had to say what each write leaves alone, and a list for each part says only what it holds.
- Take the price of a row from a proved build where assembly does the work: an unproved one runs the reference bodies, and
  said 4 ns for reading and sifting a row of (sym, price) that takes 0.9.
- A search in texts is priced by its characters, not by its rows: `like` over the order comments of query 13 took 12 ms
  on one thread. A dictionary would save 1.2% (1,482,071 of 1,500,000 differ). Given a range of rows, `like` became a
  `Parts` with no new loop, and the query went from 24.2 to 15.8 ms on eight threads (scale 1).
- Where a column is known to be in order, ask what the next step throws away: `totals` found the groups of an ascending key and
  then sent the program to gather each key's rows by a search. The runs of the groups are the answer to that search.
- Let a sum over groups answer a key that no row has with no image, and don't refuse the whole question for it.
  `folded` holds only for keys that a row has, so one order-less customer sent all of them to the general way, which
  lists the rows of each key. `gaps::named` marks the cells of the keys, asks for the others alone and says by a cut
  where each key's image stands. Time a proved kernel once more: my contract allowed a key beyond the cells to count
  as asked, which the kernel refuses, so everything went the slow way again (42 ms, not 8) with every proof done and
  every answer right.
- Ask for one end of a list by `Λ ∋ ≫ est`, never by `Λ ∋ ≫ elems ≫ at 0` or `last`, because the second text makes the machine
  sort the list. `AOP/Ends.antt` proves them equal. The kernel reads the block with the best bound first, and then only the
  blocks whose bound is better than that: 1 block of 9766 for `price` (`describe`, 10^7 rows: 228 ms to 8.3 ms).
- Make windows of w rows by two scans over stretches of w rows (van Herk, Gil-Werman): a window is the end of one stretch and the start
  of the next, so a row costs two joins whatever w and the keys are, any associative join does, and a block that lies in a window gives its
  sum unread. Doubling by the binary digits of w (`segments/src/rolling.rt`) is faster only for a few rows of one key, w = 2, 3, 7
  (`cost::doubles`), and the walk over each window is for sums that the metadata doesn't show to be small.
- A running greatest moves one way, so a block whose greatest is not above the number that it starts from is that number in each
  row: one constant block, with no loop over its rows. The first pass knows both numbers. By symbol at 10^7 rows, one thread, 1,507
  of 10,037 blocks raise the greatest, and the answer went from 24 to 7 ms. Reading the greatest from the metadata, with no row
  decoded, was not built: the decoding is about 6% of the samples of a
  run, and half of all are in the operating system.
- What `Known.antt` reads may name no Rattle type: `tools/compile.sh` runs it on the specs alone, and `//codecol` builds all the
  same. Name the fold by its term there, and tie it to the kernel's enum in a module of its own (`relcol/specs/Windows.antt`).
- **Where all rows of a block stay, go from its lanes to the cells, and choose the lane's width outside the loop** — a sum by key wrote each
  key and number out as an `i64` first, though its residuals lay in bytes: the most frequent of 27 k keys took 13.8 ms on one thread and
  takes 7.1. A `match` on the lane inside the loop stopped the vectors; one generic loop for each width has them.
- **Judge "few cells" by the block, not by the table** — a table of 27 k groups has blocks in which each key has one number, and those are
  one cell: their rows are a dot product and one addition. The test reads only the forms of the keys, so other blocks pay nothing.
- **Give each thread a range of the cells once the cells outgrow the last cache, and let it read all rows** — with cells of their own the
  threads fill memory together and join them in the end: 10 M rows of 2 M keys took 40 ms on 8 threads and take 25, 60 M rows 142 and 61.
  To deal the rows out to their threads first was slower on 8 threads (records of 10 bytes 28.8 ms, of 4 bytes 24.5, all rows read 20.4),
  because a row that is only looked at costs 2 cycles and one that is written and read again costs more.
- **Group the rows of a rising key in the pass that folds them, and put the keys in their own order after it** — `Chained` folded only where
  one key stood at every row and left the sources of order lines to three passes. `grouped` lists keys by their first rows, but a set of
  sources rises, so a draft with `grouped` alone gave the right rows in the wrong order as soon as a key came back. `distinct` puts them
  in order, and where they rise already it looks at them once: 11620 sums by order took 11.3 ms and take 4.9, that look included.
- **A piece that keeps its pairs answers for its images from them too** — the sums by order were asked for as a table by the sort and for
  their images by the result, and only a `Forked` was `Shared`, named by its kernel. So the pass over 6 M lines ran twice. The compiler now
  reads off the piece whether a search in its list is its meaning (`Tabled` of `relcol/specs/Lookup.antt`), whatever kernel makes it: Q3 as
  one term 11.0 -> 6.5 ms, and Q17 at scale 10 18.5 -> 14.4. Look for the same pass twice in a profile before you speed the pass up.
- **Compare and move together in one pass, not through a mask that is stored** — of 10 M rows by 2 M keys on 8 threads, a mask and then two
  squeezes over it took 26.2 ms and one pass over cells and rows 25.7, from 28.2 row by row; of 60 M rows 64.9 and 59.2, from 84.6. A row
  looked at fell from 2 cycles to 0.55. The rest of the time is the cells' own misses, which no vector shortens.
- **Fit the prices of one choice together, on one thread and over sizes on both sides of the cache** — a cell cost 47 cycles as long as the
  misses of the rows were counted in it. With a price of its own for a miss it is 28, and the sum of both had sent 14 M cells to a hash.
- **Eight loads put together in one vector are quicker than the processor's gather** — `vpgatherqq` of eight words takes 40 micro-ops on Zen 5 (uops.info), and eight `vmovq`, four `vpunpcklqdq`, two
  `vinserti128` and one `vinserti64x4` are 15 (counted). The seven that put together stand once, with what they hold, in relk/specs/Together.antt; the loads may be from any places. `in_set`, which asks a set for
  the bit of each key, was one bit at a time. Scale 10, one thread, millions of cycles a run, that code, a gather, eight loads: Q17 92, 87, 77; Q20 101, 92, 84; Q5 68, 78, 58.

## Packed columns
A block holds `base + scale * r` for each row, with the residuals `r` packed. Times are for 1024 rows of the real tick
table, one thread, proved builds, unless a line says otherwise.

- Answer from the metadata first, then from `r`, and unpack to 64 bits last. A linear function changes only base and
  scale; the sum of n rows is `n * base + scale * sum of r`.
- Work in the narrowest lane that holds the width, because the lane decides the time: a range test took 13 ns in lanes
  of 8 bits and 85 in lanes of 64 (prototype).
- Decide overflow for the block from base, scale and width, not in each row, because the test costs more than the sum:
  `time + size`, which had a test a row, went from 672 to 192 ns, `price + size` without one from 290 to 205.
- Divide integers as floats where both have at most 53 bits: one division of floats rounds as the exact quotient does
  (`quotient-said`). The z-score of 10^7 prices took 278 ms with a wide division for each row, and 48 in lanes.
- `widen` has no image where a float would round, and a row without one is left out of the answer without an error. Where
  rounding is meant, write `ratio` over 1.
- A scale saves room, not time: `price` takes 9.6 MB with it and 17.7 without, and a scan 718 and 713 ns. So a computed
  column keeps the scale 1, and whatever writes a file searches (`calc::packed`). The writers once took computed columns
  as they were, and rows 100 apart took 17 bits and not 10: check the scales in the file, because the answers are right.
- Find a scale from the block's ends and 16 rows, then prove it by one pass of exact division. That pass in AVX-512 took
  the encoding of `price` from 1020 to 402 ns.
- A tally pays also where the keys are sparse: with random keys and up to two cells a row it took 0.3 to 0.6 of the
  general path's time on 1, 8 and 24 threads, though it ran on one.
- Don't check a block that you only move: slicing 9765 blocks took 3.24 ms with the check and 0.53 without. The slice
  then can't claim proved sums, so its sum went from 0.03 to 0.29 ms.

### Column files
- Take of two equivalent forms the one whose value needs no second number: a list column keeps the ends after the first
  (`0 ∷ hi`), not the starts and a count (`lo ++ [ m ]`), and the writer's law `cells-write` proves its reader.
- Look for a list of places as long as the members before you add a kernel over a text column: `read_cells` made 8 bytes
  a character, 582 MB for `o_comment`, only to learn that the cells follow each other.
- Keep one form of a file, also where a second is smaller: a kind for columns of one scale saved 8 bytes a block and cost
  a case in the writer, the reader and each proof.
- Align a file's parts to 64 bytes when you write them, because a mapped part can't be moved: one that starts at byte
  584 has every AVX-512 load across two cache lines.
- Replace a file by writing a new one and renaming it over the old, never by `cp` or a truncation in place, because a
  mapping sees the change: a read past the new end is SIGBUS, and bytes that a proof takes as constant differ. The
  contract assumes that nobody does this; no check finds it.
- Read `takes_frame` in the generated `lib.rt` of a slow stage first: `Takes::Whole` means that the program opens and carries
  every column. `relcol/specs/Needs.antt` had no case for `𝟙 - dom R`, so two filters by what a row is not carried all ten
  columns of `part`, one of them lists, through each filter: 5.9 → 1.8 ms.
- Test what can be wrong with a file before you map it, each with its own error, because the call answers only a
  negative number.
- Read a file's header with a read, not through a map of the file, because the unmap costs by the file's size, whatever
  was read of it: the 22 queries of TPC-H mapped 8 GB for headers of 72 bytes.
- Unmap a file in runs below 256 KiB, because Rattle's runtime discards a longer run first and the proved model of Linux
  takes file pages back only in shorter ones.
- State what a function of a block needs row by row (`Calc::on`), as the reader of a side promises it (`Due::fill`), not as
  an equality with `blockOf`: the caller's proof lost the way from rows to a block and back.
- Read the answer of a timed query, not only whether two builds agree on it: query 12 on a folder whose unused columns were links to
  another column gave no row, so its -16% said nothing of the query. On the real columns it was -7%.
- Take a column's view (`Enc::coc`) once for a loop and not in each block, because it looks at all seven parts, each in a
  buffer or in a file: a sum that only the metadata answers went from 42 to 23 us at 10^7 rows.
- Expect the first run over a mapped column to pay for its pages: `last` takes 0.09 ms longer, after an open that is 2.4 ms
  shorter. Time the open and the run together.
- Try a new reader with `proved = False` on a real file before its proofs, because that takes seconds and shows a wrong
  design. Take the line out again: such a build checks no contract.
- `like` over 72.8 M characters in 1.5 M rows spent 53% of 10.8 ms on scalar code for each row, and looked for the
  second pattern in every row. Now a hit finds its row, the later patterns are looked for in those rows alone, and the
  answer is written as a bit a row, which `Picks` takes as it is: 7.3 ms (two patterns, one thread). Unpacking and one
  scan without a hit take 4.8.
- `Parts::part` is asked for whole blocks only, so say in `sums` that a part begins with a multiple of 64 or has no
  rows: `join` may then append words of bits, and neither the trait nor its other users change.
- **What a cost needs to know of a whole column is counted once, by the writer** — a plan's price needs the number of keys, runs and rows of a day,
  and a sample found them anew in each run. Version 12 of a column file has a fourth part of 576 bytes (32 for texts): nulls,
  distinct, runs, most, least, greatest, 64 bounds, and the two ends that the blocks' metadata give. `Stored::stats` hands it out. The
  writer sorts a copy of the column: 121 files of scale 10, 4.7 GB, in under 22 s with 4 processes.
- **A cost may rest on a number that no proof has seen, an answer may not** — so no contract speaks of the numbers in `Stats`, and a kernel must never
  take a row's place, a size of memory or an answer from it. The bytes of a text column (`.e`) carry the counts of its texts.
- **Write files of a new version from the data, then compare them with the old ones byte for byte** — no reader takes two versions. For
  version 14 only the version and the marks of rising columns differed, in 121 files of TPC-H at scale 1.
- **`bench/decode`, `bench/engines` and their like pull in the frame programs, whose theorems take minutes** — build a bench's own `.dev`
  to see whether it still holds, never `//bench/...:all`.
- **Give what only the writer knows of a file to `main` as a trust, not to the opening as a loop** — `check_coc` read 9 bytes a block and
  `coc::view` read them again with the steps, so that `AllInside` could be proved. `relk_agg.written` says it of the file's bytes, `main`
  names it (`requires trust { … }`, `trusts_files = True`), and `image` proves that each file of our writer meets it.
- **A proved program that maps a column file needs two lines** — `requires trust { relk_agg.written }` on `main` (with `ghost { use
  Rattle.relk_agg.specs as relk_agg };`), and `trusts_files = True`, which `proved_binary` of tools/proved.bzl gives. Without them the
  verdict refuses it and names both. A test that a wrong width, offset or step is refused can't stay: such a file breaks the trust.
- **A stored "rises" of a column saves the reading of a key, not a check** — the checks that a column rises (`grade::strict`, `grade::rising`) take at most 0.9 % of a query
  (Q22: 0.30 of 32.0 ms, then 0.3 %), measured on the first run of each of the 22 at scale 10 in memory. What exists is `Climb` in
  relcol/src/facts.rt: a loader that declares `up` or `strictly up` of a column gets it checked when the table is written, and
  `Known::sorted` then answers without a row. The load of TPC-H declares none. What such a fact can save is the reading itself: a key column
  that rises strictly and has as many rows as numbers between its ends is x₀ + i, and is not read: Q7 at scale 10, in memory, 8 threads,
  34.6 to 27.7 ms. So version 13 of a column file says it in 8 bytes more of the fourth part, 584. `Stats::of` finds it in the pass that
  it makes anyway and proves it (`Rises`), and it is the one word of `Stats` that an answer may rest on.
- **What is written down and trusted belongs to one premise, and the writer refuses what it can't vouch for** — an opened column said `exact_sums: false`, so a copy of
  it was encoded a second time and no kernel could use the sums and the greatest rows that its file has. `written` says now of a file of version 13 that each block's
  base, greatest row and sum are its rows', and that the rows rise where the fourth part says so. `image` refuses a column whose `exact_sums` is false, so a file older
  than version 13 has to be encoded anew from its rows, and `stored` takes `exact_sums` from the version alone, without a block read.
  So the promise of a version 13 file is: each block's offset, width, base, greatest row and sum are those of its rows, and a column that says "rises" rises strictly.
  The file of a cut table (kind 7) promises less: some of its slots are no row and its sums leave them out, so it is read with `exact_sums: false`. The proofs were
  green while `image` refused every such table: a contract of the form "if it answers, the file is right" holds of a writer that always refuses. Only relcol_test saw it. All else in `Stats` only guides a choice.
- **Ask the number that the file has before storing another** — that no block is flagged follows from a null count of 0 (`written`), so a column
  without nulls opens with one word read, not a byte of each block. `image` refuses to write a count of 0 beside a flagged block, and a
  writer that knows nothing else of a column (a cut table's slots) stores the 0 alone. Files without a count are still walked. Measured by
  the pages of a column that Q6 touches before it asks: 7 at scale 1 and at scale 10, where it was 31 and 251.
- **Count touched pages with nothing cached and no reading ahead** — with a warm file the kernel maps 16 pages around each touch, and another
  program's read of the same file adds its own, so the first counts differed between the scales though the program read the same places.
- Ask the metadata whether a block has one value before a pass reads its keys: the kernel of the first rows skipped a block whose word is that
  of the row before it, and the first pass by symbol went from about 12 to 2 ms (10^7 rows, 468 symbols, one thread).

## Measuring
- An unproved program is timed with `-O3 --whole-program` (`tools/unproved.bzl` sets it): at the default level a hash join
  ran 1.7-2.2 times slower, because nothing is inlined across crates.
- Time against the Rust crate built with `-C target-cpu=native`: the generic build is 2 to 4 times slower where blocks
  are packed or unpacked. Set both sides to the same number of threads.
- Check a new writer of column files byte for byte against the old one on real data (`diff -r` of two folders). TPC-H's files are
  made at scale 10 by a streaming writer, because `engine_run load` holds the whole table, and at scale 1 the two give the same.
- Write each join of a benchmark both ways round, because a rule may know a term in one order only: ticks joined to orders took
  3 ms and orders joined to ticks 42, as a row's number then stood behind a lookup.
- Compare `OWN_VERSION` of `relk_agg/src/own.rt` with byte 8 of the column files before you build a timing program,
  because a build refuses the files of another version.
- Count only the query: `perf stat --delay=-1 --control=fifo:CTL,ACK` as `bench/engines/table.sh` does, because
  `engine_run` loads, writes and hashes in each repetition.
- A benchmark refuses a task or a source that it doesn't know: `decode open 5 width 8 1000` ran a scan, and its time
  passed for that of opening a file.
- Share a check among the threads before you keep its answer beside the column: whether the 15 M keys of `o_orderkey` rise
  took 0.8 ms on one thread and 0.2 to 0.35 on 8, so a kept answer would save less than its field costs in every proof.
- Count only the samples of the main thread when you compare 8 threads with one, because `perf` gives a thread that just
  started too many.
- Read cache misses and instructions beside cycles on a loaded machine: unchanged code differed by up to 25% in cycles
  between two runs, so only the sign over several interleaved runs says something.
- Find who allocates a column with `gdb -batch -ex 'rbreak ^std::slice::impl-ToVec' -ex run -ex 'bt 6'` where `perf -g`
  shows only `0x1`. `perf record -g` may need `-m 32`.
- For the main thread's share of a run on several threads, record with `--no-inherit`, because perf sets up its events
  again for each thread that starts: thread starts read 28 ms with inheritance and 19 ms without (22 TPC-H queries).
- Compare a way with the cheapest of all others, not with the next one, and time its step on several real columns: 50 keys were
  compared with each block because hashing cost a little more, while the set of bits cost a hundredth, and one block compared was
  put at 900 cycles where columns of 1 to 8 bits take 300 to 550.
- **A step that prepares a benchmark must stop when it fails** — the machine code was to be put in a draft from a binary that had been
  deleted; the message was cut off, the plain bodies ran, and a level query looked 5 times slower. Count the bodies put in, and throw
  on an exit code or an answer that differs.
- **Check the answers at each scale that is timed, against the database and not against stored answers of an older build** — Q20 held
  61013..63139 for 'forest%', which are the numbers of these names at scale 1. At scale 10 they are 'aquamarine salmon ..' to
  'aquamarine steel ..', so the query gave 224 rows for 1804, and its times passed for good ones. A number that stands for a string is
  looked up in the data at run time. `bench/tpch/answers.sh TPCH_RUN DB DIR` compares every value of the 22 answers.

## Working beside other lanes
- Keep one copy of each shared declaration: look first, claim it, publish as soon as it checks, definitions before laws.
- Merge `proofs/Lib.antt` and `Invariants.antt` by taking main's file and adding only your branch's new `use` names and
  definitions, because a line merge conflicts on every list. For other files, `git merge-file mine base theirs`.
- Lemmas live in `specs/Lemmas` of rel, rel_laws and relcol, one folder for `antt` and Bazel: a second folder beside it was
  missed by `tools/compile.sh`. A crate's `proofs/` can't be imported from another crate, so a lemma that both need moves
  there, and the old module exports it on (`pub from .. use ..`): no user of it changes.
- One text for several boards is a file module `mod Name (c d : ℕ) (table : …) where`; a client re-exports it with
  arguments only in its header, so its tables stand in a child module.
- A second checkout needs its own Bazel output base, where a script names it after a directory both share, or it stops
  the first one's build.

## Kernels: what to ask before a pass, and its price

- **A list of more than 32 MiB costs new pages each time, a smaller one mostly doesn't** — the library's heap keeps freed
  blocks for the next request, but only one between 32 and 64 MiB. Q21 before the mend of its order wrote a list of 8
  bytes for each of 6,001,215 lines, 48 MB, twice, and two of 3.8 M rows that grew to 42 MB: 38,466 new pages a run and
  144 M cycles in the operating system. After it the lists have 2.9 M rows, 23 MB: 4,203 pages and 17 M. A list that is as long as
  the rows that enter a step is what a test asked too late costs, more than the test.
- **A text that is read at a place costs a read for each end and each byte** — the bytes lie in a packed column of their own, so
  `gather` lands on each. One thread takes 1,090 to 1,840 cycles for a comment of an order, 48 bytes, and 500 to 1,310 for the
  name of a part, 33 bytes, where one row in 8 to 200 is asked; an empty text takes 55 to 58 (at 5.2 GHz). So a test of a
  text's first 2 bytes is 4 reads, and a whole comment is 50: ask the number first.
- **A kernel that is cut into ranges still runs alone where `hands` says so** — at 8 threads Q9 works alone for 60 % of its time,
  and its largest kernel there, `offers::Gives::fill`, takes ranges already. 800,000 rows at 12 bytes are 2.3 starts of a
  thread, and a second thread needs 4. Read `hands` and `worth` before you write a cut.
- **Not all of a price is divided by the threads** — at 8 threads one thread works alone for 57 % of Q21's time, 58 % of
  Q8's, 70 % of Q22's and 90 % of Q2's (`perf record --latency`, `perf report --sort latency,parallelism`). A pass over
  blocks is divided; the ends of runs, a walk beside another table, the bits of a kept list and rows gathered by their
  place aren't, nor is memory given back.
- **A key of two columns is asked one column at a time first** — a row that finds a pair finds each half of it, so neither test drops a
  wanted row, and each needs only a bit for a number. 6 M lines asked for the offers (part, supplier) of the parts of size 15: the first
  halves leave few lines, and only those look their pair up. 11.3 ms with the offers written as a table, now 1.2 (8 threads, scale 1,
  draft). Whether the second half is asked is a question of price, by the rows counted when the first set is made.
- Ask whether a table is worth its pass before you make it. For Q4 a table by `l_orderkey` was filled with the 60 million lines
  that ask nothing, only to meet a key twice: 380 ms against 100 ms once the metadata and the first 16 blocks answer that.
- Whether a set is worth making hangs on the counts, which no rule on the terms sees: TPC-H's queries 12 and 17 are
  one program, but 12 asks 15 million orders of few lines and 17 asks 2,044 parts of 60 million lines. `hit` made the
  bits of the 60 million on one thread. Now the join's own search answers where few are asked: query 17 went from 69
  to 34 ms, 20 from 126 to 53.
- Size a table by its keys before you share it. Query 7 made a table of 4,194,304 places three times for keys up to 1.5 million,
  as the range came from the widths of blocks. To keep the first table for the next lookup needed a type and an argument, and
  saved 2 % of the cycles. To read the least and the greatest key saved as many, with three lines.
- A test that only comes before the exact one needs one half of a proof: a row that would be kept keeps its bit. Then a set of
  keys needs no ranks, no key that is there once, and no rising keys inside a block (`relcol/src/band.rt`).
- Weigh a choice by the rows that are left, not by those that are tested. A pass over 60 M rows left 1.15 M for 1.5 M keys, was
  weighed as 60 M, and gave each of 8 threads its own cells: query 10 took 88 ms. 64 blocks spread over the table tell the rows
  left within 6 % for 0.7 ms, and with the sort the query takes 36 ms. Count the pass too: with cells for one thread, one
  thread runs all of it.
- A price has to be that of the way really taken, and only of what the choice spares. A join on two sorted columns was priced as a table,
  though it walks through both: 3.5 -> 38 ms. The table of the keys counted as spared, though both ways make it: 12 -> 22 ms.
- A count that is only compared with 0 is a mark, and a mark is a byte: 27,305 counts of 8 bytes are 218 KB, their marks
  27 KB, which the first-level cache holds. Each row left of a block touches its cell's count beside its sum, so on one
  thread the sums of price and size by 27,305 keys go from 22 to 17 ms. The proof asked no count either: only which cells
  have a row.
- A method that doesn't pay may be a method that isn't used: on dense ticks with 6 keys the set of keys was 6 % slower because its price
  was too high by the factor 7 and it was declined block by block. Count how often it runs before you look for its cost.
- A guess that picks which way is tried first costs a whole pass where it is wrong, though the answer stays right. "The first
  block ends no higher than the last begins" holds for a column of one key, and also for `price%100`, whose blocks all begin
  at 50: the sums of 50 keys went from 3.7 to 5.4 ms, because the runs were tried before the cells. Where the metadata can
  tell the case exactly, ask that: every block has the same one number.

- **To judge a limit that chooses between two ways, build it at both extremes and count user instructions on one thread first** — because
  the count doesn't move with the load of the machine, so it shows the few cases where the way changes, and only those need times.
- State a contract by the function that a structure answers, not by the way it lies in memory. A table was modelled as the list
  of its places, so a hash table could not stand for it, and joins on ids in 2^40 listed their pairs: 190 ms, now 9.

- Orders first with 50 keys far apart: to write the pairs in a pass and sort them back by the left row takes 18.3 ms, the plan by
  runs 15.6, because the scattered read stays. A sum needs only the least pair of each group, which would be one more fold.
- The step that is chosen and the step that is made must ask the same question of the metadata. `rises` read the greatest number of
  each block and the climb what its width can hold, so a climb was planned, refused, and the rows were read one by one: 1 s, now 5 ms.
- The width's bound of a block can touch the next block although the keys are apart: keys in steps of 5 end at 10225, the width holds
  10235, the next block begins there. Read such a block before a plan is refused; the climb then answers in half the time.

- **Split a slowdown by forcing each half of the change in a throwaway draft, before mending a price** — because TPC-H's query 12
  got 7 % slower by a new order of its tests, and two guesses (the price of a comparison, the cost of the samples) were mended and
  taken back; the written order forced took the old time, which cleared the samples, and each swap alone showed its part.
- **Keep an order that was learnt from the data where each thread keeps its scratch room, and let the answer hold for any order** —
  because then no contract names it, and one loop serves every reader of a mask. `Seen::words` (relcol) asks the tests by the order in
  `Lent` and gives each place a last turn behind it, so the proof needs no permutation. Two masks that share a room need an order each.
- Sample a pass for its order by cost, not by count of blocks: one full test of a block for each 40 times its price that was spent. Samples
  then stay under 3 %, come again as the table goes on, and tests that drop the same rows are judged on the rows that are left.
- Count what a loop over tests does a block beside the kernels: walking the tree of tests to each test and past the last took 880
  instructions, 9 % of a pass of three tests. The count of the tests stands in the tree now, and 3 % are left.
- A price a place hides two things that vary, how wide a place is and how many there are. 5.4 M places of 2 bytes were charged as 8.4 M
  of 4: 34 M cycles for 7 M. One thread's rows outweighed that; on 8 threads their price shrinks, the table's doesn't, and a hash won.
- One column without a chain gives up the grid of the whole join, and 10 M rows are then written as tables. Its pairs were listed and kept
  already: where the lookup in them is the relation's meaning for every value, they answer, and only the plan had to know it.
- A number that the caller chooses is a table `one ⟶ long` among a program's frames, not a constant in its spec: the proof then
  holds for every number. Run the caller too: a helper that refused every such table by a check passed its proof.
- A filter that declines a grid because a key has many rows may only need to know whether there is one. `dom (r >> s)` asks for no
  image, so one answer for each row is enough and the rows stay in the pass (`Rows::met`): 3.0 -> 2.0 ms for the trades of the
  symbols with a large one.
- **Force every order of a filter's tests before blaming their shares** — counting a test's share among the rows that the tests before
  it leave won nothing in seven filters over real ticks and in TPC-H's query 12. What was wrong was a price: `bid < ask`, true of 28 %
  of the rows, took about 10 cycles a row in a loop with a branch, not the half a cycle of its price, and asked first it doubled 14 ms. A kernel that
  compares 64 rows at a time made the price true.
- An unproved draft runs the Rattle body of a new `asm fn`, and grafting says "0 not" though no donor has the new one: look for its
  name among those put in. Before a proved program has it, assemble the listing with `gcc -c` and give its bytes as a donor.
- **Trace the steps before pricing a lookup** — rows that wait for a hash were thought dear because each program asks it again. A trace
  of `either` (half of 10 M fills are left) showed one build of 0.3 ms and one pass of 16 ms on 8 threads; the other 100 ms went to a
  list of groups for ids that rise anyway (34), one thread joining the parts of the others (29), and writing the columns again (11).
- Look at the profile before building what a gap seems to ask for. The ten greatest of 10 M rows took 4.2 ms and were to get blocks opened by
  their max; `order.rt` did that already, in 1 % of the time. The time went to walking a falling line, `from - i`, to see that it falls.

- **A difference fails wherever its second part fails, also on a row that the first part drops, so ask both parts on all rows** — asking the
  second one only on the rows that are left looks like less work, but its contract can't be proved, since the relation is strict there.
- The rows without an image are the complement of the domain: one pass marks what the semi join keeps, and the bits are turned. An anti
  join listed the keys that were left and looked them up again: a sum over 10 M rows took 12.0 ms on unsorted keys, now 2.3.
- A trait method with a default body can't carry `total_if`, so a generated wrapper can't show that it ends. Give it no default and let a
  macro write it with its clauses, as `no_core!`; and prove one generated package when `compile.sh` changes, for `//codecol` has none.
- **A sum of no rows is an answer: a table without keys. Give it from the pass that found none** — it was refused as a key without a row, and
  the program as it is written did the whole join again: 34.9 ms became 83.6 where no row of 10 M is left, and is 42.0 now.
- **Where only the answer yes or no is asked of a lookup, price a set of the keys against the step that finds the row** — the tests of the
  small table are then made once for each of its rows, and a packed block reads its bits without being unpacked: a sum over the rows of
  10 M that have a partner went from 8.4 to 1.2 ms on skewed keys.
- **Ask for a set before anything makes a table** — a set of bits is cheaper than a table of the same keys in each step, but the pass chose
  between the two after the table was there, which only showed that no two rows have one key. `dom` needs no such proof, so it asks for
  the set first: an anti join against 1 M keys that lie close took 7.7 ms and takes 2.8. A function of `cost.rt` had nothing to weigh
  there: keys that rise make no table either, and leaving those to the pass changed no query.
- **Count a row's number, don't read it** — a hash table of all rows kept the list 0, 1, 2, … beside its seats, and each row found paid a
  second miss of the cache for it: 10 M rows against 1 M strewn keys took 840 M cycles, now 620. The values are a stored column, which
  counts such a list.
- A time that is the same on 1 and on 8 threads, and the same for 3 rows as for 10, is fixed work. Sort the trace by what each step depends
  on: half of the 1.7 ms of a top ten were steps of all rows (a bit for each member, a weight added at each row) that a constant column
  or a line answers in one step.
- **A part that starts inside a run rebuilds its state from the run's start, and claims it only for the rows from there** — the set of bits
  started with the leading part of the row before its thread's first one, so the lower rows in that block looked like a fall, the part gave
  up and the slow way answered: right answers, 4.0 instead of 1.6 ms. Time the form that is proved too, not only the draft before it.
- **Ask the metadata before the threads start** — "are all numbers one?" ran on 8 threads over a sorted column of symbols, whose second block
  already differs, and the bits of the symbols were set row by row, though 96 % of the blocks have one symbol: the average for each of 468
  symbols over 10 M rows took 2.6 ms on 8 threads and takes 0.54. `perf` showed the threads only as time in the kernel; counting the
  threads that a run starts showed them.
- **Hand a block on in the width that the next step works in** — picked rows were widened to 64 bits, put in a buffer, scanned for their
  least and greatest and narrowed again to be packed. In lanes of 32 bits over the blocks' own base, unpacking, picking and packing stay
  in 16 lanes: 4.9 -> 3.0 ms to store 10 M rows. Where a block has few picked rows, reading
  each by itself is cheaper: under 8 of a stored column, under 16 of one that is worked out first, by the figures in cost.rt.
- **A block's greatest row says more than its width** — the width says only "below 2^width above the base", so the ten greatest of 60 M rows
  could rule out no block whose width allowed a greater one: 48 ms. By the maximum that the file stores of each block it takes 2.2.
- **Give a new trait method no default body where a caller has `never_panics`** — a default says neither that it ends nor that it doesn't
  panic, so each caller has to show it. Write it in every impl, by a macro where all are alike, and last in the trait: proofs name methods
  by position.
- **Time the filter apart from the join before blaming the join** — the count of a join of 10 M rows with 50 keys took 28 ms on one thread, and
  the look-ups were not the cost: 26 went into asking each unpacked row whether its key is among the 50. The packed test existed, but only for
  sets that have 32 more words behind a block's least key, so a small set fell out of it. Such a set is now copied into 32 words: 3.6 ms.
- **A filter stays a test of the rows' numbers until a reader asks for its bits** — a join whose keys come from a constant table answered with
  the ends of the images of all 10 M rows, so its reader unpacked every block to learn which rows stay, also where it adds up 4,000 of them.
  The keys are made into a set instead, and the test goes along with the other tests of the pass: the sum by a wide key 4.7 -> 3.0 ms.
- **Drop what the parts have twice when they are joined, don't limit the parts** — each thread let the first row of every key through again, so
  a limit kept the threads away where keys were many: 10 M rows by price ran on one thread. A later part hands its rows' words on, the
  join looks them up in the first part's bits, and the pass runs on all threads: 6.0 -> 2.0 to 2.6 ms. The words have to be handed on: read
  again from the packed column, one row at a time, they made the join slower than the whole pass had been, 12.4 ms.
- **A try that has another way behind it must not write** — asking a program whether it can answer in one way made it write a table of images, and
  then the other way was taken. `By::trying` hands the try a `By` that writes no table.
- **Ask what a pass finds out, and whether somebody knew it already** — a count of distinct parts for each supplier made a set of 8 M pairs only to
  learn that no pair comes twice, which is what a key says. A table now declares its facts once (`parted`, `up`, `strictly up`, `key`), the
  writer checks them, a reader asks `facts.rt`: 103 -> 10 ms, and counting 60 M order lines by line number 344 -> 12. What isn't declared is
  unknown, not false: such a table goes the old way, 97 -> 91 ms.
- **Cap a column where a test reads it, and only if a block gains** — a test by the stored maximum (`Due::Lowered`) hides the packed column
  from its readers. Three costs followed: rows numbered by the test as it was made the filter up to 6 times slower, until the numbers followed
  the capped test; a copy of the column's `Arc` for each row made 8 threads slower than one, 1668 against 884 ms; and the look at each row's
  maximum still cost a join 9 % where no block was settled. `sharper` asks the metadata first whether some block gains.
- **Cap the rows of a pass last, when its sums are laid on them** — capped first, the grid numbers its rows by the capped test, the columns of
  the sum still by the plain one, so the pass gave up and the general way ran, 1.7 to 2.7 times slower. `Mask::sharpened` caps only the test,
  after `weighed`, and only where the key and the summed columns stand at the capped rows too.
- **Tell the writer each block's bounds, then every thread packs in place** — a running sum knew the start and the stored sum of each block,
  but gave the writer no bounds, so the threads packed parts that one thread then copied together: 10 M rows took 3.4 ms, with bounds 2.1.
- **Ask whether two columns are the same one before you append them** — rows that look for their own keys had the key column written twice, 20 M
  rows, only to compare each key with itself.
- **A sum over a join needs no pair of rows** — its value is, for each key, one table's sum times the other's count. Where both tables have a
  key in many rows, the pairs were listed: 415 ms on 8 threads for the count of 10 M rows by 100 keys against 1000 rows. Grouping both tables
  first takes 2.7. Group both and not the long one only: 30 against 44 ms on one thread with 10^6 keys.
- **A lookup in runs answers with runs, and the rows' order is never written** — keys sought in a table of 50 runs whose symbol numbers don't
  ascend had the order of all 10 M rows packed, unpacked and written once more, all but the first on one thread: 34 ms, most of it page faults
  and copies. Each key is now sought among the runs, and runs that are neighbours become one: 0.67 ms, as where the symbols ascend. Ask what
  form the answer has before you make the reader of a large intermediate column faster.
- **Leave a scratch array as the step before made it, and let its threads touch its pages first** — the rows of 10 M prices by size took 64 ms on
  8 threads, of which the sort was about 5. The rest was one thread's: zeros for the sort's output, the packed order unpacked again, and
  the rows copied in the order of the groups. Now the pages come from `pod::zeroed`, the order stays unpacked, and the lookup only says which
  places of it make up the answer, so all threads write that: 17 ms, and 38 instead of 87 on one thread. Where 8 threads gain little, look
  in the profile for page faults before you change the algorithm.
- **Rows that no kernel can group where they lie are written down once and grouped there** — TPC-H 10 at scale 10 adds up 1.15 of 60 M lines by 381,105 customers. The price of cells counted the look-ups of a
  second pass, a thread's hash has 65,536 places, so the pass gave up and the rows of each customer were listed and added up on a second way, about 60 ms. `by_written` in `relcol/src/grouped.rt` writes key and
  numbers of the rows left side by side, and deals these, wherever cells would pay for those rows alone. Groups depend on what stands at the rows left, not on where these lie (`written-groups`). And a thread's
  hash sees its own share of the rows, so `strewn` compares twice that share with the room, not all rows left.
  Drafts, 8 threads, load 9: Q10 62.7 to 36.0 ms at scale 10, 7.4 to 4.7 at scale 1.
- **Whether a sum fits is asked of the total, not of what was added on the way** — `folds::sums` added in `i64` and refused 2^62, 2^62, -2^62
  with "no i64 holds a number of the answer", though 2^62 is the answer. It adds in `i128`, reads each total as an `i64` at its end, and
  names the total that none holds. A tally that keeps `i64` cells still asks for a bound before it adds, and gives the group up to this way.
- **Bound the number of a kept row by how many are kept, not by how many there are** — a key (part, supplier) whose rows were looked up among
  8,000 kept of 800,000 offers was numbered below 800,000, so the pass took a hash for what dense cells hold. `Side::counted` counts the
  kept rows once before the way is chosen; a table that no set can be made of keeps the old bound.
- **A test that a kernel adds by itself stands in no plan, so it goes** — a lookup by two keys priced a set of the second keys beside the pair
  (`Found::second`). In the 22 queries at scale 1 that price was asked three times (Q1 once, Q9 twice), and the set never paid. Where it does pay, as in
  a sum by offer whose suppliers mostly have none, the plan has to write it as a condition, `dom ((a, b) ≫ T) ⊆ dom (b ≫ T₂)`: then a step names
  the set, and its price is seen. `Grid::looked` and `among` lost 98 lines of code and proof with it.
- **A test that one result has for itself is a number 0 or 1, no mask of the pass** — `Grid::filled` over a constant gives
  `c ⊔ v` by a register, so the other results of the pass keep their rows and share the register of `v`. As a value under a mask
  (`Side::Else`) `v` was a pass of its own. A set that holds the key 0 can't be asked by key there, as a column reads 0 behind its
  end: its rows are taken once and asked by number.
- **A union `(P ≫ X) ⊔ ((𝟙 - P) ≫ Y)` needs one kernel for every `P`** — `Either` knew only comparisons of two numbers, so a test by a
  set of parts was written down and asked twice. `Masked` asks only that the chain of `P` gives its own row back.
- **Conditions in one mask follow shares that change on the way, the steps of a chain don't** — `turns.rt` measures again whenever the tests
  have cost 40 times a sample, `ordered.rt` once before the pass. Made orders of real lines, Q12, one thread: where the year keeps 96 % and the
  modes 1 %, and from the middle on the reverse, the first sample behind the middle turns the order, within 45 blocks and 25 us (6.0 ms, 5.9
  mixed). Where `ship < commit` and `commit < receipt` change places, the chain sees 50 % and 50 %, and half of the table has the wrong one first:
  0.4 to 0.5 ms of 10.6 for 950,000 lines, 0.5 ns a line, and nothing that can be measured with 8 threads.
- **The least work behind the tests goes by the rows left, not by the blocks** — Q7 at scale 10 has 117,014 rows left in 48,330 blocks, 2.4 a block, and began each of 51 steps
  48,330 times. `Run::more` lists such rows and works 1,024 of them as one block, 115 batches. Least ms in memory, one thread and 8: Q7 104.2 to 71.3 and 26.8 to
  23.0, Q8 61.5 to 46.5 and 15.2 to 13.7, Q9 262 to 204 and 48.3 to 44.6, Q10 90.6 to 70.1 and 30.4 to 28.6 (unproved with asm).
- **When to hold rows back is a price, not a number of rows** — `cost::waits`: the steps a block would begin against the rows it would list. The count comes from the block, so Q5,
  whose blocks keep many rows, holds none back. The price of a step begun was tried as 70 and 120 cycles, and no query changed by more than the noise: near the bound the two ways cost the same.
- **A batch of rows from many blocks is a block behind a function** — column `c` at row `p` of the batch is `c` at the row's number, so what is proved of a step stays true
  behind `p ↦ row p` (`made-by-row`), and no step is proved twice. The batch differs in one register, which holds the rows' numbers.
- **A new way in gets a function of its own beside the old one** — `packed` with a case for waiting rows changed the contract for three callers that never have any. `packed_more` keeps theirs.

## Kernels: scans, runs, hashes and joins by ranges

- **Ask for the shape that a way can't serve, not for one that hints at the shape it can** — `falls` (a block's least number below that of the
  block before) missed the runs of 100 rows, since most blocks of a mixed table hold a low key: 93 ms. `!rises` finds them: 47 ms.
- **A pass is priced by the blocks that it will read, not by its rows** — sums over the runs of a rising key asked for 8 threads for 10 M rows,
  though the metadata answers for 95 % of the blocks: starting the threads cost more than the sums. 64 blocks, spread evenly, now tell the
  price from their base, maximum, step and width, by the rule that later chooses the way: `valueCounts` 150 -> 112 us.
- **A smaller set isn't a faster one** — distinct pairs clear a set of all prices on each thread. Slots with tags, a few KB that never need
  clearing, gave the same answers and took 10 % longer on one thread, 5 more instructions for each row that differs from the last, and
  gained nothing on 8.
- **Store the rows that a line is of, not the line** — `key + 1` on the picked rows was worked out row by row as `i64`s and packed again, though
  its residuals are those of `key`. The picked rows of `key` are stored as lanes, and the line is their blocks' numbers moved.
- **Give a column of two numbers to the writer as bits** — the tags of a left join were written as 10 M `i64`s and then packed to one bit a row,
  half of the program's time on one thread. A block of 0 and 1 is its bitmap.
- **Write "this or that by a test" as the sum of two columns, each 0 at the other's rows** — a case whose second value varies was refused by the
  pass, so both images were built as lists and joined: 41 ms for a signed sum by symbol over 10 M rows, 32 as one pass (8 threads: 17 and 7).
  Neither term is ever added to anything but 0, so the sum needs no room that the chosen number doesn't.
- **Keys in no order fill a set on every thread too** — each thread marks a set of its own and the sets are joined by OR, while they are small
  against the rows: a semi join with 10 M strewn keys below 15 M took 30 ms, and 3.8 with 8 threads. Price the clearing and the joining of each set, or a set of
  12 MB is made eight times for nothing.
- **Count the kinds of a run over the run's length, not in one block** — ticks repeat their price from row to row, so one block of 1024 rows
  shows few of a symbol's prices, and the rule for distinct pairs took slots that were too full. It costs 32 blocks read instead of 8.
- **When a new way changes no time, print which way each program takes** — the first draft was never reached, because the row numbers
  beside the cut columns are a line of numbers and not picked. A trace of the calls in gdb found it at once.
- **Test a bit before you store it only in a small set** — there the test is foretold wrongly once a bit at most. In a large one it is a coin
  flip while the set fills, and a plain store was 1.7 times faster. Neighbours that share a word are gathered and stored once.
- **Before a new way for a join, ask which side the planner starts from** — lines with their order went over the rows of the lines and took
  45 ms on 8 threads; orders with their lines wrote the whole join on one thread first and took 954, though both keys ascend and the fast way
  was there. A way that writes nothing is tried before one that writes: 102 ms, and no new kernel.
- **A hash for each thread, as large as its part of the last cache, comes before a sort** — keys that lie too far apart for a cell each were
  sorted, however few there were: 10 M ticks by price took 18.6 ms on 8 threads, and now 8.8. On keys that lie close it loses to cells, 285
  against 172 ms by part, so `cost::shares` is asked first, and the hash runs only where it refuses the cells.
- **Where each thread's hash is full, start over by parts of the keys** — each thread then reads all keys and keeps those of its part, so nothing
  is joined: 1 M strewn keys in 10 M rows took 260 ms on 8 threads, and now 42. At most one pass of a hash that fits the cache is lost, 34 against
  21 ms where the hash fills only at the last rows. Handing the full hashes on instead saved that, and cost every other run up to 11 ms.
- **A second pass costs its tests again, so price it before the first** — starting over by parts was measured on keys read straight from a
  column. Behind ten steps of tests and lookups each of 8 threads repeated them: 60 G instructions for 6 G, and a grouping of 60 M lines
  went from 31 ms to 173. `cost::again` weighs the pass and the rows that it leaves against a sort. Sums by runs, which stop at the first
  key that falls, come before any hash.
- **Try keys that start at 1, not only at 0** — a block's base is added to its residuals where it fits, so its line starts at 0, below the least
  key, and `laned::digit` refused it: every grouping by such a key left the lanes unseen. The trial tables' keys began at 0. One subtraction
  that turns past the last cell took 200 k keys in 10 M rows from 17.0 to 11.9 ms on 1 thread.
- **Turn a number so that an empty cell loses every comparison** — a least number in a cell needs a start that no value has, and an `i64` has none
  to spare. As `v ^ i64::MAX` for the least and `v ^ i64::MIN` for the greatest, both ways keep the greater `u64` and start from the zeros that
  `calloc` gives. Whether a cell has a row is told by its mark, never by its value. A greatest number by `time % 100`: 82 ms -> 11.
- **A fold whose answer depends on the order needs the rows of a key side by side, not sorted** — a sum of floats adds a list by chunks of 1024
  rows in 16 lanes, so a running sum in a cell gives other last digits, and every such grouping sorted its rows. Counting the rows of
  each key gives each its place in one array, in one pass, and the cells already know the keys and their first rows, so placing pays for the
  names, the counts and the ends as well. Summing 10 M floats by `time % 100`: 98 ms -> 27. A program that numbered the keys, placed them and
  then turned the answers in three more passes took 33 ms by 100 keys and 158 by 1 M, and the one pass 25 and 97.
- **Join two tables by a parted column and a rising one through the blocks' ends, not through pairs of rows** — the blocks of one table whose
  times end before a block of the other begins are passed over by their base and maximum, and only where two blocks overlap are rows read.
  Merging row by row lost to a look for each row; ranges win while the keys are few, since each key costs a search: `cost::sought`.
- **Recognise a join from the derived program's own terms, and count who gets its premise first** — `capping_codecol` marks a sum over a join
  on a key of two columns, whose file ends are trusted. A mark on every `Chained` would have put that premise into 38 contracts of programs
  that can't reach the kernel, as their keys are one column.
- **What a file tells may make a number wrong, never a column malformed** — under a premise about files a kernel's result has no shape to rely
  on. Two tests of lengths after it give the shape back without the premise, and no other contract changes.
- **Look for a repeated key before a table by two columns too** — a table of rows needs keys that differ, and a key of one column was looked
  at in 16 blocks first, one of two columns was not. Where a program tries several plans each made a set of 10 M keys in vain: 5 sets, 40 %
  more time than the way it fell back to.
- **Ask the plan that may be refused before anything is built, and time a table whose keys never repeat** — the join by ranges was asked after
  a table of 10 M keys had been made, which its refusal threw away to make again: 204 ms -> 328. Every timed table had repeated keys, where no
  such table is ever finished, so nothing showed it. Asked first, a refusal costs what reading the blocks' ends costs.
- **A join by ranges loses at most one run of itself, on a table that is nearly sorted** — times that fall only inside a block aren't seen in
  its ends, so the join is given up when that block is read. 10 M trades of which 101 near the end fall, 468 keys, no pair repeated: 144 ms
  -> 198. It is accepted. If a program ever has such data, sort that block in memory, so that only the ends can refuse; an order check of the
  whole column first is a pass over all rows.

- **A generic impl that nests, such as `Both`, states `panics_only_if` for each of its methods** — without it a method may panic with whatever
  any method of any type parameter may, so the cases multiply with the depth: `Folds` got a third method, and TPC-H's query 1, with six folds side
  by side, left six `-allowed` goals, while programs with two passed. A change of such a trait is proved with //codecol/tpch:tpch_cols_1.
- **Sum the floats of a few keys in lanes in the keys' cells, not from lists** — the sum of a list is fixed as chunks of 1024 of sixteen lanes,
  so a row's lane is its place in its own key's list. The counts at each part's first row, which the lists need anyway, give that place, and
  only the chunks that go over the end of a part keep their rows. Summing 10 M floats by 100 keys on 8 threads: 13.1 ms -> 3.1. A cell of 160
  bytes on each thread pays while all fit the last cache: `cost::in_lanes`.
- **Keep the words of a set of rows only as far as its last row** — a line of numbers cut by a number, such as `row number < 100`, keeps the first
  rows, and a mask of all 10 M rows was written, counted and read for 100 of them. Readers ask `Picks::tile` or `word`, which answer 0 past
  the words, so a new reader never indexes `words` itself. The invariant is `length ws ≤ ceil n 6`, no contract of a caller changed.
- **Read the ends of all blocks as two lists, before any block is asked for** — the first rows of an order took 5 us for the ends of 10 k blocks,
  one call for each block and column; `picks::listed` gives the stored least and greatest numbers as slices, and one loop goes over them.
- **Judge how many rows of a join find a key by the blocks whose ends meet the other table's keys** — neither the number of keys over their
  span nor the overlap of the two spans tells it: on prices one outlier stretches both. The rows of the blocks that may have a key are an upper
  bound that costs a look at each block's ends, and the choice has to win against the least that grouping can cost, not against its estimate.
- **Hold a hash of each thread against cells by what a row uses, and try it by its odds** — 10 M rows by price use 27,305 of 9.7 M cells, and
  dealing the cells took 28 ms on 8 threads and 15 on 1, where hashes take 6. The round that brought dealing missed it, since none of its shapes
  had few keys over many cells: time a sum by a real sparse key on 1 and 8 threads, and a sum slower on 8 is a wrong choice. No sample tells how
  many keys stand further on (prices stand together: 2,200 met, 317,000 extrapolated), so `cost::hashes` weighs what a fitting hash saves
  against what a full one loses, and the cells are taken after all. A cell without a row costs only the look at its mark. Hold a new way against
  every other, not only the one that it is meant to replace: without the sort in it TPC-H's query 10 tried a hash in vain, 32 ms -> 56.
- **Add products over a join up by ranges of blocks, one column of each table at a time** — the sum of price x size over trades x quotes was
  added over the listed pairs. The pairs of one time come to the row's number times the sum of the other table's run, so a product costs what a
  sum of one column costs: 267 ms -> 63 on 10 M x 10 M rows. A sum's bound needs the number of pairs, which only the pass tells: pairs x the
  greatest product passed an `i64` where each table has several rows a time, and the pass was thrown away, 702 ms -> 771. Hold that bound
  against each range only, and add the ranges up with checks: where all products have one sign no part of the sum is beyond the whole, 61 ms.
- **Add up by the key of a join first, then join the sums** — the sum of `v` over a join by a group that the key or the other table's row tells is
  the sum of the key's sums: `s = Σ v by k`, and with several right rows a key, `s · count`. Size by price over 10 M trades x 10 M quotes asked for
  56 G places and was refused; it takes 40 ms. Each partial sum may be too great where the numbers have both signs, so the bound is the greatest
  number x the pairs of the group with the most, which the pass counts. How many keys occur is told by a sample of 1024 rows (Chao).
- **A test that goes through `cost` calls `Caches::read()` first** — without it the last cache has 0 bytes, every table counts as beyond it, and
  the test takes the other way without saying so.
- **Give the range of no row a case of its own where ends are reckoned with** — the least of nothing is the greatest `i64` and the greatest
  the least, which is true of every row and overflows in the first sum of ends, so an empty table loses its fast way without a wrong answer.
- **A new `Op` needs an arm in `op` of `relcol/src/verbs.rt`** — without it the program builds with its proof, since a kernel may refuse, and
  every run says "missing". Only a run shows it: Q14 and Q17 stopped so when `sum` became a word.
- **A pass that hands back lists is cut by `apart`, and its lists are joined behind the first** — `peaks::each` (the best member of each list) and
  `walk::walked` (the lookup in two ascending columns) ran on one thread and were 14 and 7 % of Q21 with one thread at work. A part has its own ends from 0;
  `col::chain` moves them by what is before, and `runs-chained` says that the runs of two parts are those of one pass. An invariant over the parts that
  are left is `Rest-in`, with `rest-first` and `rest-next`. The walk needs no state from the part before: its first row is found by binary search.
  Q21, scale 1, 8 threads, 60 runs in turn with asm put in: least 41.9 → 34.5 ms, median 44.7 → 38.0; on one thread least 92.9 → 93.5.
- **A draft without the hand-written asm says nothing about main** — the compiler's code for these kernels is up to 8 times slower, so Q21 took
  87 ms in a draft and 42 with asm put in. Time as `bench/draft/time.sh` does.

## Planner: normal form and first rules

- **Rewrite a word without a list into one that the kernels know, by laws, before the compiler sees the program** — `settled` turns
  `placed ≫ less ≫ the 9204 °` into the pair test `⟨ placed │ 9204 ⟩ ≫ lt`, and `settled-is` proves both equal, so no kernel and no rule of
  the compiler is new. What it leaves of the rest matters too: `dom (r ⊓ the 1)` ran as a table of its own where `r ≫ {(1, ())}` is one
  lookup, and the query took 6.5 ms for 3.6 until the converse of a constant became that one-row table.
- **Put the side that has a list first in a pair, and test one program with each side bounded** — `table` lists `⟨ r │ s ⟩` from `r`, so
  `amount > 3` written by `less °` as `⟨ 3 │ amount ⟩ ≫ lt` compiled to images of a given column instead of a table, and only a test that
  wanted the table showed it. `comparing` and `beside` of `Settled` begin with the amounts, by proved laws.
- **Give a word its atom as an argument, with the evidence that the atom has an order** — `less` was `long ⟶ long`, so `ordered ≫ less` on a
  column of dates had no type. `lessAt t e` serves every atom with an order, and no place that takes it asks which one. Only a proof whose `t` is a
  variable needs a step more: `row.lt` tests `has-order t` first and is stuck there, so `lt-is` rewrites by `e` once and the rest follows.
- **Sort by the number that is stored with each thing, not by the thing's row** — Q3's sums by the row of the order need a lookup for each line and one
  more for each result: 18.9 ms. Summed by `line.orderId` and sorted by the key `⟨ -1 - revenue │ placed │ id ⟩` it takes 12.0, on one thread.
- **Ask the first `n` places of the list, not of the numbers** — `𝟙 < the n` holds every negative number, so nothing lists it. `dom (dom list < the n) ≫ list`
  means the same before `list` and has a list.
- **Read a decision that needs equal terms off the same query on tables that are numbers** — a table that is a variable equals nothing, not even itself, by
  computation. Ask that marker before the term is matched too: `orders ≫ field 1` matched for a sum's shape gets stuck at `orders`, and only the proof
  shows it (`needs` stays a `cond`), since the program is compiled by another evaluator.
- **State that two objects are equal as data, `Same A B` with one constructor** — a rewrite by an equation of objects doesn't compute, even where the
  equation is `refl`, so the planned term would hold a `subst` that no compiler reads. A match on `same` computes.
- **A program that compares objects needs their names opened in its proof** — the planner asks whether `Order` is `Order`, and the proof that the
  program returns what its term says stops at `Order`, which the generated file doesn't open. `unfolds` of `rel_code` names what to open. Such a
  program compiles and answers right without it: only the proved build shows the gap, so run that before calling a query done.
- **A planner is local rules and one traversal, never a match on the whole pipeline** — the first `plan` knew `list ≫ sort ≫ select`, so the sort of a table's own
  rows, or a query inside another's condition, fell through to `unplanned`. Each rule in `tpch/specs/Plan/Steps.antt` now looks at one place, and `Rules.antt`
  carries it through every constructor. Add a query to `Combos.antt` with `counts … ≡ false` for each new way to combine the steps.
- **Give the traversal's marker the same step as its term** — `asc` had `second m` beside its part where the part is `first m`: it type-checks, the proof holds, and
  the rules silently don't fire below. Only a test that the sort is gone shows it.
- **Which columns are keys comes from the schema, not from the query's shape** — a column that the query leads back from needn't be unique, and the plan would then
  ask for a premise that is false.
- **Number the rows of a group of values, not those of a stored key** — with its rows numbered by `asc (dom flags)` Q1 is one tally (4.5 ms, today's program 4.4 ms); Q3's
  orders have a stored number, and numbered by first rows it takes 47 ms against 13.- **Read a sort's key from the table that holds the sums** — read from `distinct` beside it, the keys are a second pass that isn't done by blocks: 182 ms against 4.5. That asks
  that each group has its sums, which only fails where a sum leaves the `i64`.
- **A step that a planner must see is a constructor, not a shape** — `is-sort` knew a sort by its unfolded term and found the column with `down 8`, so any other
  wording of `sort` in `Core.antt` would have left it unplanned without a word. `sortedBy w c o u` keeps the rows, the column and the order beside the places `u`.
- **A constructor that only names something still erases to one fixed head** — `sortedBy … t` first erased to `erase t`, and every proof that asks what stands under a
  pair got stuck on it. It carries the places `u` and means `u °`, so it is a converse to all that reads the raw term.
- **Bring a query into one normal form before any rule looks at it** — `only (inOrder ≫ old) ≫ shipped group inOrder` and `old ≫ (shipped group inOrder)` ask the
  same, and a rule written for one missed the other. `Plan/Normal.antt` makes both one block (a sorted list of conditions, then one way), with one theorem, `formed-is`.
- **A condition that the way itself implies has to go too** — `x ≫ old ≫ total` asks only rows with an `x`; left as a condition, that is a second text of the same
  query. `needed` drops a condition that starts the way after it.
- **Keep a schema's key one step in the normal form** — a link like `inOrder` is itself made of two columns; taken apart, it is no longer among the known keys and no
  condition passes through it.
- **Give a tactic only the facts that the goal needs** — "where the inner piece may stop, so may this one" follows from two clauses, but with the facts of Q1's eight sums beside
  them `grind_qf` broke off at its limit. `grind_qf only` proves it for every kept piece.
- **A rule that leaves a term as it was has not fired** — counted as fired, it kept the planner from looking inside, and a sort that stood in a condition stayed
  unplanned without a word. `changing` in `Plan/Rules.antt` asks whether the marked term changed.
- **What is read of a pair's part stays one step behind the projection** — `(π₁ ≫ a) ≫ b` hid the `mapL c` that the program generator looks for, which then
  took a kernel that floats can't use (47 errors). The normal form keeps `π₁ ≫ (a ≫ b)`.
- **Fold one list once: `Z ≫ f` and `Z ≫ g` are the parts of `Z ≫ ⟨ f │ g ⟩`** — Q1 reads each group's rows for eight sums and averages, and planned as written
  that took 23.1 ms; joined it takes 11.7. The law asks nothing, as a pair has no value where one of its parts has none.
- **Say of each thing a plan asks who answers it** — one nested heap of facts, equal marks and "this can be listed" was too much for `search`, and the last kind was
  found by its place. `onto facts`, `onto claims` and `onto lists` give one flat list each.
- **An order read from the summed groups isn't the order of the groups** — a group whose sum leaves 64 bits has no row there, and all places behind it move up. So
  a table of the groups holds each one's value in a set, empty where there is none (`dom R ≫ Λ X`): it has every group, the order is read
  from it, and one pass fills it. Q1 went from 11.7 to 4.03 ms, with no premise about sums.
- **Match one thing at a time in a planner's function** — one `joint` that matched both ways at once took 9.5 s and 2.2 GB to check and left Q3's
  facts beyond `search`; the same function in two steps, first the last step of the way and then the way before it, takes 0.4 s.
- **Say what a pass gives in one clause where the proofs share their facts** — "the keys are all of the relation's" as a clause of its own is a goal of its own, and
  its proof would repeat the ten steps that read the key; as the second half of `value` it takes the facts that stand there.

## Words of the specifications

- **Let `filter` take any relation, not only one to `one`** — "an offer at its part's least cost" is `filter cost ⊓ (offerPart ≫ least)` and "every customer that exists" `filter customer.id`: `dom`
  needs no end point, and with the narrow type each of these wanted `≫ ⊤` or a word of its own. The price: `the 15 °` inside a `filter` has no known end, so such a set has its own typed definition.
- **Give a module that all queries read its table as a header, `mod Links (db : Db) where`** — a query then writes `from Links db use inOrder, buyer` once, where Q3 repeats a definition with its type for each way.
- **Let `<` compare two columns of one row, and give the order of two rows its own word** — `commit < receipt` and `ship < date 1998 9 3` are then one definition (`compare lt`), and only `sort` uses `lt` between rows. With one sign for both, `filter commit < receipt` related each line to other lines.
- **Test a specification by leaving out one `filter` at a time** — each time the small table must give another answer. All queries passed at first, yet ten filters could go unnoticed: in Q19 no line had the right box and the wrong brand, in Q21 no order had come wholly in time, and in Q18 the filter was needless.
- **Write `filter order.id`, never `𝟙`, for "every row"** — `𝟙` on `Customer` holds every number that a row could have, and `count` gives 0 for each: Q13 with `𝟙` has endless customers without an order.
- **Let `the` read its constant by the type** — `the 100` and `the "EUROPE"` are one word, as a class gives the type of the sign (`Written`); one definition an equality, and `like` is left for patterns.
- **Give an ungrouped table the type `one ⟶ A`, not `A ⟶ A`** — `sum price lines` over a whole table needed `group ⊤` as long as `filter` gave a part of `𝟙`: the set of its rows is already "one group", so every aggregation `(K ⟶ A) → (K ⟶ C)` serves both, and `group` only changes `K`.
- **Choose between two readings of a word by an instance on the type** — `sort` puts the keys of a grouped table in order and the rows of any other; `by-key` and `by-row` say so, and Q1 and Q3 keep their text.
- **Say an order of lists by a constructor of `By`, not by a second `sort`** — `sort` looks at `By` alone, so `words` and its `order-of` give texts, pairs with texts and `neg` of them at once.
- **A column beside a constant is a condition on the column** — `c < d` relates the pair of both, so `inOrder ≫ placed < date 1995 3 15` hid its first step `inOrder` in a pair and
  no longer went to the orders. The normal form turns it to `c ≫ lt ≫ date °` (`Plan/Compared.antt`); two real columns stay a pair.
- **Look at the parts of a term one at a time, through a type of views** — a clause with `π₂ ⊓ (π₁ ≫ n)` in place "cannot solve `B ⊗ y = y`"; `later` looks at the right part,
  `compared` at the whole, each for free ends.
- **A sort by the group's own key is no sort** — the pass that groups writes its keys in rising order, so `asc` of the keys is the list (`Plan/Rising.antt`); it holds for a key of
  several columns in the same order and for more behind the key, and it is proved from the order of the values, not told by a mark that nobody checks.
- **Test that a rule does not fire too** — a check that read `asc (ran ..)` as "no sort" passed for every query; only the query sorted by the count, which has to keep its sort, showed it.
- **Put the query in the reader's own language into the head of its specification** — the user knows q, and asked of Q4 "why define `orders`?" as soon as the q text, `select count i by urgency`, stood above the steps.
- **Let a step hand on the group, not only its keys** — `sort` gave `Rank ⟶ Symbol`, so `select` had to name the orders again (`count orders`). `Core.sort` hands on the places and the table, and `count` reads it from there; the unfolded term is the old one.
- **Give what waits for a table a type without the key in it** — AnTT looks up no instance whose type has a blank. `sum net` as a function `(K ⟶ Line) → (K ⟶ long)` leaves `K` blank until `select` meets it; the record `Aggregate Line long` has none.
- **Keep the `𝟙` of `sort key` in the term** — then a law can see that the sort is by the group's own key and drop it, with nothing to mark in the query.
- **Read a named table by the step that reads any other** — `sum net lines` beside `select sum net` were two words `sum` and two imports; `lines select sum net` needs neither. The type of the column says which is read:
  `price` in each row, `sum price` in the group, and the group of an ungrouped table is `one`. `price △ count` on rows has no instance, so it is refused with both types named.
- **Let one `△` make a pair of columns, or a pair that waits, by the types of its two sides** — a `△` that always waited could not stand in `offerPart ≫ (brand △ type)`. Its sides must then have known types:
  `π₁ △ neg π₂` in Q9 became two typed definitions, and `within a △ b` one operator of three operands.
- **Remember that `t select count` answers for every key, with 0 where the group is empty** — Q8, Q12 and Q13 need that 0. So the relation `K ⟶ long` alone does not say which keys the table has.
- **Let the written type of a definition choose between two readings of one step** — `lines select count` is a column with a 0 for every empty group (`K ⟶ long`, Q13's `orders`), and the answer's lines by rising key (`Rank ⟶ K ⊗ long`, Q4).
  The relation `K ⟶ long` can't be turned into the lines later, as a sum of 0 looks like no group. The class has the result's type as a parameter; the value's type, which only the column knows, is
  compared by a premise `Is c.Value C`, since AnTT refuses an instance whose `C` stands only in a computed place. The price: a `select` inside `△` or `listed` has no written type, so it gets a definition of its own.
- **Test the first characters of a text where the text lies** — `take 2 ≫ is-one-of [ "13", .. ]` as it stands copies the characters of
  each row and compares lists. One load of 8 bytes, a mask and a compare answer it, and only where these 8 agree is the rest of a longer
  pattern read. The test is the search of `like` with another question a row, so its blocks, threads and bits serve both.
- **Pass on what a query needs through one module** — Q21 had five `use` lines, one of them empty, for words of the relation algebra. `Core` now has `pub from .. use` for them, and `unfoldable pub from` for `Symbol`, since
  a proof that runs a query has to see the `long` in it. The types of a column stand in `Units`, so another schema takes `Core` as it is.
- **Expect at least one import line in a query file** — a glob `from M use *` is refused unless `M` lies below the file, a child file does not see its parent's names, and `open words use` wants a list, brings no fixity and needs a path.
  Only a block `mod Q4 where` inside the file that has the words sees them all.
- **Give a type no order where its order would answer wrongly** — a Symbol is a number, so `<` between the words of two columns compiled and compared their places in the list `symbols`: a wrong answer with exit 0. `sort`, `min` and
  `max` read one column and are right. So `<`, `>` and `within` ask for a class of their own, `Compared`, which is made of the order and has no instance for Symbol: AnTT refuses the comparison and names the type.
- **Keep all Symbol columns in one list of words, each column's words together and in order** — one table `symbols` then gives every symbol its text and two columns of one meaning share numbers, while a block's base keeps the numbers narrow:
  Q1, Q4 and Q12 are as fast on the shifted numbers. The list as a whole is in no order, so a word is found by its text.
- **Write a text's equality as a test of its first letters, one more than the longest word has** — `take 9 ≫ is-one-of [ "BUILDING" ]` reaches the kernel of the first characters, which compares 8 bytes at a time, where comparing whole texts is a join of
  texts (33.8 ms against 25.6 ms for Q3 at scale 10). `spelled-is` proves it for every text and every list of words, `begins-is` the like for `"PROMO*"`, there only for a text whose length is a number, since `take` counts the letters.
- **Give a table's record its row type as a field** — `line.Row ⟶ long` needs no second name `Line` for the rows of `line`. With `db` a variable, `line.Row` and `order.Row` differ by themselves, so `line.price` on an
  `order.Row` is refused; in a stored table both are `long`, and a proof needs no `unfolding` for them. What numbers the rows, such as Q1's hand-written plan, asks for the columns of a stored table, `LineColumns long`.
- **Give the rows of a result a type of their own** — while they were `long`, `group orderId select key △ count` was read as a column of every number (`long ⟶ long ⊗ long`). `Row` is shut, so it is refused; `tpch/refused` checks that.
- **Never replace a name in a file without its strings in mind** — `Customer` to `customer.Row` also changed the pattern `"*Customer*Complaints*"` of Q16, which still type-checked. The term compared with the old one by `refl`, or the small table, shows it.
- **Write a constant where it is used, behind `is`** — `asia = the "ASIA" °`, used once, sent the reader away from the filter. `filter region.name ≫ the "ASIA" °` alone is refused: a constant can start anywhere, so nothing says where `°` leads.
  `is c = c °` starts at `one`: `region.name ≫ is (the "ASIA")`, `mode ≫ is (the "MAIL" ⊔ the "SHIP")`, and the term is the old one.
- **Try a new type on a query that reads another query's result** — no query of TPC-H sorts a result again, so only `Combos.twice` showed that `Row`, once it was no `long`, had no order.
- **Let one word take a second type by a class with the operations that differ** — `sum` and `avg` read `long` and `f64` through `Number` (sum, difference, product, quotient, sum of a list), and so do `+`, `-` and `*`. The type of the column chooses, and for `long` the
  term stays the old one, so no plan changed. `cov`, `var` and `cor` are then sums, counts and averages of one group: one pass over the table with no rule of their own.
- **An operator between two `select`s must say their type itself** — `/` on `long` and `f64` by the same class refused Q14: in `(promoted select sum net) / (lines select sum net)` neither side has a type until `/` gives one, and AnTT looks up no
  instance with a blank. So `/` takes `long` alone, and a quotient of `f64` columns is a word of its own that waits, as `float size wavg price`.
- **Expect a line of the answer to go away with one missing value** — a pair has no image where one side has none, so `cor` of a symbol with one trade takes the whole line of the symbol with it, where q shows a null.
- **Ask an aggregation for a class of lists, not for a word of its own** — `sums`, `mins` and `maxs` are `sum`, `min` and `max` over `up-to`, the rows of a key that are not later, and `aj` is the last of `up-to` in another
  table. The first form of `runningSize` gave 0 for each number that is no trade; `dom k` in front leaves these out.
- **Declare the order in which a table stands beside its key, never read it off the data's place** — `Stands k c` says that for two rows of one key the order of `c` and the place agree. A spec means the same without it; only the plan
  that goes by the place asks for it. A small table proves it with `stands-by _ _ refl`; trades out of order are refused there.

## Planner and compiler: marks, conditions, claims, drafts

- **Ask that each part's sum has a value before you take the total from the parts** — sums of the symbols, then of the sector: ibm's 2^63 and kx's
  -2^62 are 2^62 together, which a `long` holds, but ibm's sum has no value, so the sector would get kx's alone.
  `in-two-steps` (`Laws/TwoSteps.antt`) has it as a premise. A row that belongs to two keys counts twice on one side:
  `T ≫ T ° ≤ 𝟙` is the other premise.

- **A law about totals of groups is the law of lists, `sum (flatten xss) = sum (map sum xss)`.** The first proof of `in-two-steps` proved the
  parts by hand, with whole numbers between two folds. With `sum-append` and `foldr-eq` from std only one thing was left to prove, that the rows
  of `S ≫ T` are the keys' rows in another order: 269 lines instead of 357, both formatted, and one law instead of two.

- **A choice between two `Option`s was written nine times, once per type that a rule finds.** `or-that` twice,
  `or-gap`, `or-turned`, `or-fold`, `or-in`, `first-of`, `first-some` and `or-else` all give the first answer or else
  the second. std's `or` holds types of the lowest level only, so each file made its own. `or-else {ℓ}` in
  `Plan/Facts` holds for every level, as `decided` there does for every test. Look for a copy by the shape of its body
  (`none q = q`), since the names all differ.
- **A path to a part of the key had two types, one per rule that walked it.** The sort's rule had `Way` (a term, its
  proof that it has one value, its proof that it is whole, its marks) and the key's rule had `Part` (first, second,
  all). For the key `(a △ b) △ c` both said "the first of the first". `Part` stays, since it is data and the term, the
  mark and the function are read off it; that the term is the function (`part-is`) then gives "one value" and "whole"
  for every part at once. A rule that carries a proof beside each step of a path is a sign that the path should be
  data. `Part`'s term is bracketed from the left, as the normal form is, or a need between the two is refused from the
  third column on.
- **A map that climbs keeps a sorted list, once for every sort.** `asc (dom F) ≫ F = asc (ran F)` for an `F` that
  gives one value, and a greater one to a greater thing (`rel_laws/specs/Lang/Laws/Climbs.antt`). Three proofs each
  built the list again by hand: groups that lie in the order of their keys (Rising), a key that holds the thing's
  number (Own), a set sorted by itself (`asc_corefl`). Asked of `dom F` instead of a separate set, the premise "has a
  value everywhere" falls away, and the way back is the same law for `F°`. Choose the `F` that climbs without a case:
  from the key to the pair `(v, part v)`, not from the pair to the key.
- **An order that only makes equal lists equal still says what is asked first** — `one-order` fell back to the code of
  the term. So Q21 asked whether an order has a late line of a Saudi supplier, a set made through four tables, before
  it asked the order's own status. `earlier` now asks the condition that goes through more tables last, and the code
  decides only between equals. Q21 at scale 1, 8 threads, drafts, least of 8: 75 ms before, 38 with it; Q2 3.7 and
  2.4, Q22 3.2 and 1.7, Q19 2.2 and 1.7.
- **A cause read off two plans is a guess until that one change is timed** — Q8 had gone from 5.5 to 8.5 ms and its
  conditions stood in a new order, so the order was named as the cause. The old order put back, it took 8.3 ms. The
  told reports of both builds, side by side, show it: the grouping now stays in the pass over all lines and makes its
  look-ups for each form that it tries.
- **A condition of a chain is compared with what follows it, whichever stands first** — `drop-first` in `Under` looked
  at the first condition only. Q5's `only (X ⊓ Y)` went while it stood first and stayed when the order put it last,
  straight before `X ⊓ Y`. A new order that makes a plan longer shows a rule that depends on the place: mend the rule,
  not the order.
- **After a change of the plans' form, check every spec file, not only the tests that name plans** — `Few.antt` states
  a plan as well, and only the build found it.
- **Ask of each of the 22 where its program is proved, not of each crate whether it passes** — Q4's plan was proved
  and its draft gave the answer, but its code stood in `trial/`, which is built without proofs, so a build with every
  crate green said nothing about it. The reason in the file, "while it is slower", had been gone for some time. `c4`
  passed at the first build.
- **A rule that only moves brackets is not a rule of the planner** — `beside-map` turned `(groups ≫ map) ≫ sum` into `groups ≫ (map ≫ sum)` so that
  one pass does both. `regroup` does that before the cut for every chain. Without the rule eight plans had other brackets (Q2, Q11, Q15 to Q20),
  and after `regroup` all 22 are the same terms. Compare plans after `regroup`, not before it.
- **Look for a law by its statement, not by its name** — `Normal` proved `dom w ≫ v = v` over its ways by six helpers (`Starts`), and `Implied` had it as `within` on terms, with
  more cases. One call through `way-is` replaces the six; the 22 plans are the same text.
- **A law takes relations, not the option type of its first caller** — `both-through` spoke of `Tests`, so every reader had to know that type and prove two empty cases.
- **After a rule takes over, look at what the old result type still carries** — `Rows` held "the way to the rows, the tests left at the group, a proof for each".
  With the conditions moved by one rule there is never a test left, so `listed-by-key` and `planned` need neither the record nor the premise `Single` of the link: 161 lines.
- **A rule that returns its own result drops what the rule before it did** — `in-order` took the result of the other rules as an argument and, where it moved
  a bracket, returned `along r s` of the term as it was before them. Each step now works on the result of the last, through `then-under`.
- **A half turned bracket hides a condition** — `along` made `((p ≫ o) ≫ s) ≫ t` into `(p ≫ o) ≫ (s ≫ t)`, so `p` was compared with `o` alone and not with what follows.
  Q5 kept `only (meet)` in front of rows that end in the same `meet`. `along` now turns both sides.
- **`(only k) °` is a set that is made once, not another way to write `only k`** — written as `only k` everywhere, 14 of the 22 plans changed. It is dropped where it is
  known already, and otherwise left alone.
- A rule may go when the one rule reaches the same rows in the other direction: `(only (f ≫ p) ≫ f) °` was read as
  `only p ≫ f °` by `group-rule`, and is now `f °` over the rows whose key is among those that pass `p`. The test states the
  new form, because it stands for "asked of each shop once", not for one way of writing it.
- Compare two plans with their brackets: a comparison of terms with the brackets taken out called Q11 repaired, whose
  total stood as `((• ≫ G) ≫ 𝟙) ≫ fold` and was listed for each of 29,818 parts, 944,634,240 places, where
  `• ≫ ((G ≫ 𝟙) ≫ fold)` finds one result. Q15 stopped and Q18 was slow for the same reason.
- **Compare the generated texts of all crates before a proved build** — one proof hint that Q1's table of eight sums needed went to every piece, so the proofs of 29 crates had a
  new text though no program had changed. Written only where a piece is `Boxed`, it leaves them as they were proved.
- **Read antt's warning on a variable spelled like a constructor as an error** — `Obj` has a constructor `L`, so `Rises {L}` passed antt with a warning and stopped the proved build. A left side
  that names the implicit argument writes `{L = J}`.
- **Tell a program's fact about empty tables for each of its tables** — `q4-empty` asked only for the orders, on which Q4's key rests, and `compile.sh` gives every table with its proof, so the lines stood where a proof was due.
- **Check every file of a crate, not its root alone** — `antt check Lib.antt` passed while `DatesTest`, which no other file uses, was broken by a changed class; only the proved build said so.
- **Keep a stored table apart from the test of its text when a rule cuts a way** — `((symbols ≫ take 9) ≫ is-one-of ws)` gives the right answer without the kernel for first letters: Q3 by name took 28.8 ms at scale 10, and 24.7 ms
  as `symbols ≫ (take 9 ≫ is-one-of ws)`, beside 24.5 ms by number. `Asked.front` therefore moves a way through nothing stored in one piece (`a-word`); it had cut Q3's, Q14's and Q17's.
- **Give two rules that rewrite each other's output one normal form** — `only (c ≫ (only q) °)` was opened by one rule (a question goes to the side that stores the key) and made by another (a table's rows are asked
  once), so in the other order Q2, Q8 and Q17 read more tables. `Settled.settle` opens the set first and does both in one walk; at the first or the last place among the rules it gives the same 22 plans.
- **Reverse a list of rules to see whether its order decides anything, and name the plan that needs a boundary between two lists** — a total was taken apart before folds were shared, for a reason about an old kernel,
  and Q14 read `lines` twice; with `nothing-rule` among the folds it reads them once. The boundaries left stand in `Steps.antt`, each with the query that gets worse without it.
- **Fewer reads in a plan can mean that a rule didn't fire: look at the term before you call it better** — with `bounds` before `rules` Q19 read `parts` 3 times and not 4, because the question asked before the
  "or" was gone, and every line went into the "or". The smallest test of an "or" of two conditions found it, the counts of the 22 queries did not.
- **One pass for two sums of one key beats two only where the step looks a column up for the rows left** — Q14: 1.03 ms against 1.51 ms on `cells2`, 8 threads; before that kernel the look into `parts` for every row was the dearer way.
- **Let a rule split a relation only as far as its mark splits** — on marks a table is one number, on the real tables a variable whose `≫` can be matched too. `Asked.front` matched the term alone and rewrote one side further than the other.
- **Bracket the reads of a column to the right: `T ≫ (π₁ ≫ (π₁ ≫ π₂))`** — written `((T ≫ π₁) ≫ π₁) ≫ π₂`, two columns of one table share the text `(T ≫ π₁) ≫ π₁`, which
  the compiler cuts out as a table that it looks up and keeps. Q3 took 100 ms so and 70 with the other brackets (scale 10, one thread), 54 and 25 on 8 threads.
- **Compare two slow and fast terms by what the compiler keeps** — the profile showed only a few percent more in many functions. The count of kept pieces in the generated
  file (10 against 7) named the cause at once.
- **Ask of several sort columns first only the first one** — `Plan/Ties.antt`: the later columns decide only among rows that tie with one of the first n, so only
  those rows need them looked up. The rule there applies the law where a later column is looked up in another
  table: planned Q3 went from 6.38 to 5.19 ms (scale 1, one thread), 3.37 to 2.37 (8 threads) and 27.7 to 17.2 (scale 10, 8 threads).
- **Take the premise of a rewrite from the terms, not from the schema** — the law needs that each row with the first column has the others. `shows` in `Plan/Implied.antt` reads that off the first column: an order with
  a revenue was reached through its stored key, so its date is there. Where that can't be read, the rule doesn't fire.
- **After a rebase, look at the answer of one known query before timing** — `Stored.antt` read a new layout of the column files while the test's directory held the old one: Q3 gave 0 rows after 1 s,
  or ran past its limit, with and without the change under test, and a round of timings was lost.
- **Put a row test in its place where the tests are joined, not where they are read** — `met` (`relcol/src/grid.rt`) promises only which rows stay, so it may keep the
  tests by rows dropped for their price, and no other contract changes. A price above 102,000 and a day after 1995-03-15 took 17.0 ms one way round and 18.8 the other
  (scale 10, one thread); now both take the first time. A block that the first test empties is not read for the second.
- **Judge a condition by the metadata of 64 blocks, never of all** — the ends of a whole column are found by a pass over its blocks: 14 million instructions of Q6's 589. With 64
  blocks spread over the column 21 of the 22 queries run as many instructions as before, and Q16 1.5 % fewer.
- **Count instructions when the machine is loaded** — over all 22 queries the times said up to 14 % slower, but `perf stat -e instructions:u` was equal to four digits.
- **Look at what a goal comes to before giving a tactic more room** — "this grid may stop where the inner one may" of Q1's table of eight sums came to "no case of a long sum holds", every case empty. So it was
  only long: `grind_qf only` broke off at 4,000,000 steps and closes within 12,800,000, the most it takes. A table of many more sums will stop the build there, and needs a lemma for each part.
- **A question about how a program runs must not run it** — whether a sort is put off was asked by `reads`, which listed the pairs of the relation to say so. The rows of Q1 were so
  written before its fold could go over them with the test of the ship date left undone: 10.5 ms and now 8.2 (scale 10, 8 threads). `by.trying()` marks a question that may list nothing.
- **Before asking for what `covers` compares, ask whether it can hold** — `Comp`'s grid had the look-ups of its right part made, threw them away as the left part had dropped rows, and made them again.
  Q3's set of customers was built twice. The pieces were equal and nothing had to be kept: the first asking was in vain.
- **Log which pieces run, in order, before reading the compiler** — breakpoints on all pieces that print the stack pointer give the tree of calls of a program without a rebuild. It showed in a
  second that Q1's grid was never asked, after a profile and the generated text had left the cause open.
- **Keep a word shut where another definition has to read its argument** — `unique c` was an `abbrev` and opened to `core (c ≫ c °) ≤ 𝟙`, from which antt can't find `c`, so the planner's list of keys wrote the eight columns again.
  `unfoldable`, it stays `unique c`, and `key-column db.order.key` reads the column off the declaration. Only the proofs that go inside it name it on their `unfolding` line.
- **Hand out a premise only where somebody can meet it** — the planner asked "one value" of every word that it didn't know, also of the word that gives each end of a text, so `like "*gr*"` was cut into a test for `g` and one for `r`,
  each free to use another end: `gxr` passed. `Facts.single` now gives `none` there and the tests stay behind the word. `Splits.antt` compares rows, since a plan with a false premise still passes antt.
- **Run the plan on the small tables, not only the query** — `listed (plan ..).to ≡ listed query` over 16 queries took 12 s and showed that ten plans did not agree with their query before this change, and six after it.
- **A constant is known by its form, not by its text** — `discount within the 5 △ the 7` hands on its bounds as parts of a pair, `⟨ 5 │ 7 ⟩ ≫ π₁`, and the rule for a column beside a constant looked for a written
  constant, so both bounds stayed in one step that no kernel reads. The planner now takes a part of a pair (`pair-first`) and asks the column's form whether it is one constant.
- **A plan that antt admits is not yet a program: compile and run every query before calling it planned** — of 15 stored drafts of the TPC-H specs, 5 compiled. Seven of the ten refusals have a condition that
  begins at no table in front of a relation whose converse is asked for: `only (the group's sum ≫ …)` (Q11, Q15, Q18) or `𝟙 - …` (Q7, Q12, Q21, Q22). `listed` (`rel/specs/Settled.antt`) looks at the first factor alone.
- **Reduce a projection of two constants before the kernels are chosen** — `within a △ b` reaches the compiler as `⟨ x │ ⟨ a │ b ⟩ ≫ π₁ ⟩ ≫ …`, so no kernel sees a bound: Q6 has the right answer
  after 195 ms where the program with bare bounds takes 1.6 (scale 1, 8 threads).
- **What a rule takes apart and does not use, it must look at** — the sort rule read `sorted (rows ≫ x)` as sorted rows and left `x` to a claim that no one had proved: with `x` = "more than 300 pieces" the plan
  was antt's to admit, listed every order, and only its claim was false. A plan is right once its claims are proved, as `Planned3` does with `refl`; a draft that doesn't prove them is checked by its answer alone.
- **Read a group's fold from one table of all groups** — TPC-H 11 asks for each part the total of all stock, and the plan led every part to a list of its own: `gather: no room for the 944634240 elements`,
  29,818 parts times 31,680 offers. The normal form moves `only` to the front, so `only (r ≫ s) ≫ r ≫ fold s` hides that the fold is `r ≫ (only s ≫ fold s)`, one table that `r` looks up (`Plan/Groups.antt`).
- **A condition may skip the empty groups when it fails on an empty list** — "more than 300 pieces" is false of no lines. `run (erase (settled g)) nil ≡ some []` decides it on the closed program, with no list of functions that behave so.
  Run it with `π₂` as the fold's step: `settled` asks the whole program for what is to be settled, and doesn't compute on a column of a table that is a variable, so `Claims.antt` refused Q18.
- **"At most" is one comparison, never "less or equal" as two tests** — `(less ⊔ 𝟙) ≫ 7 °` reached the kernels as the union of two filters, so none of them saw a bound, decided a block by its least and
  greatest number or compared compressed numbers. The planner now writes `dom (⟨ 7 │ 𝟙 ⟩ ≫ geq)` (`Plan/Bounds.antt`), which the kernels had taken all along: Q6 from 59.7 to 1.7 ms, Q14 from 44.8 to
  3.9 (drafts, scale 1, 8 threads). Reading the generated code beside that of the fast program showed it at once; no profile was needed.
- **Make conditions of what is turned, not of everything that ends at the one point** — `(p ≫ ⊤) °` read as conditions gives a plan that starts at the table; read from its end it starts at the constant.
  The same rule for every relation to the one point also took a comparison inside a key apart, and the plan of Q3 lost its key.
- **State a plan's theorem on tables that are variables, for every query, in a record with a field each** — `tpch/specs/Claims.antt`: on small tables all 22 plans gave the right rows, but
  Q2, Q5 and Q18 didn't compute to a term on variable ones. A direct key is `𝟙`, the path of a column ends in `𝟙`, so the key seemed to occur in the column and the reader looked into the table.
- **A comparison that is empty on both sides says nothing** — `listed` gives `none` for a query without groups, so Q6, Q14, Q17 and Q19 agreed whatever the plan did; their total is compared.
- **A sort by a text needs a law, not a kernel** — "by the first letter that differs" is the order that lists have (`Plan/Lettered.antt`), so `asc` takes the text as its key; without it the plan
  counted the smaller ones for each row.
- **What a condition says is a fact for the terms behind it** — a plan filtered the orders by the sum of their lines from one table, then asked for the same sum again of a second table, grouped by the order's row
  and looked up for each line. `Plan/Under.antt` rewrites a term under what the terms before it let through (behind `only`, a sort, a key, or in a list's step), so both places read one table: Q18 from 123.5 to
  81.6 ms, and Q11, which asked for 944,634,240 places, runs in 6.8 (today's program 1.6; drafts, scale 1, 8 threads).
- **One value for the whole query needs its own `only`** — `⊤ ≫ Λ s₀ ≫ total` is read by the kernels as a list for each row, `⊤ ≫ only s₀ ≫ Λ s₀ ≫ total` as one table with one group. The group isn't empty,
  since the row that asks has a thing in it.
- **Look for a factor at any depth of a composition** — the stored key of `(only p ≫ (line.supplierId ≫ supplier.id °)) °` is two brackets down; a pattern for `(x ≫ b °) °` found it only where no condition stood.
- **What a claim says of the things sorted, look for among the columns that are read** — Q5, Q20 and Q21 asked "each nation, part or supplier has a value to sort by" of the stored tables, which no
  schema says. The select reads the same columns, so a thing without a value has no line in the answer anyway: `within` in `Plan/Implied.antt` finds that by the parts, and no premise on the tables is left.
- **Prove a large claim with one `search` for each part** — for Q21 one `search` ran out of steps and said only "no proof was found", which reads like a false claim; `search` for each part proved all.
- **The least of what the group's key already tells is that part of the key** — `sort min seller, max year` in a group by `seller & year` folded each group's rows twice to find one value.
  `Plan/Least.antt` finds the column as a part of the key by its form and proves it once, for `least` and `greatest`. Until `single` knew that a cast gives one number the rule stayed silent, without an error: read the plan.
- **Let a rule hand over the proof of what it built, and claim only what it matched** — a claim that compared the sort with its form compared the whole column again and ran out of 50 million steps; the form's rows alone are enough.
- **Ask the compiler's own test of every plan in antt before a build** — `left-over` of the 22 plans on marks takes 4 s and names the queries that `compile.sh` would refuse. It showed that nine refusals
  had two causes: conditions were ordered by marks alone, so "no order" came before "the code is 13", and no law said that a cast has one value, so a sort by the year stayed a bare `less`.
- **A list that is printed from its end is ordered from its end** — `one-more` writes the rest of the conditions first. Putting the conditions with a table at the head of the list made four more plans refused.
- **Choose a plan's form from the marks, and look at the tables' own term only in the proof** — the sort of Q9 took its column from a search on tables that are variables, and each later look at the plan did
  the search again: one claim passed 2,000 million steps. The marks are closed and say at once that the column is the whole key; the proof then asks the search once, by a match (`key-need`), not by an equation.
- **Accepted by the compiler is not yet able to run** — Q11, Q15 and Q21 compile, and at scale 1 they ask for 0.9 to 3.6 billion places: Q15's 2,259,540,000 are its lines times all 10,000 suppliers. A new plan is run at
  scale 1 with a limit on memory before it is called planned; the small tables can't show a product.
- **Make the test on a fold in the table of the groups, and begin at the keys that pass** — `only (order.id ≫ sum of the order's lines ≫ > 300)` looked
  up the sum of each of 1.5 million orders to keep 57. As `only ((only (sum ≫ > 300) ≫ order.id °) °)` Q18 went from 82.8 to 66.7 ms (scale 1, 8
  threads). It is still 58.1 ms with no table shared at all (the rules for it left out), so sharing a table isn't always a gain: time each query with and
  without a new rule.
- **A rule must know its own result** — the test in the table of its groups was read as a test with `only s` as the way to the table, and got a second `only s`;
  the one-pass rule then took that for another reader of the keys and boxed every sum (141 ms).
- **The best of a list by its definition is a comparison of all pairs** — `max` is "a member with none above it", `∋ - (∋ ≫ less °)`, so Q15 asked for
  10,000 x 10,000 pairs of revenues. `Plan/Best.antt` writes it `Λ ∋ ≫ est geq`, which the kernel `Peak` reads in one pass; `min` with `lt` likewise. The kernel was there: look at the
  exact form that `Known.antt` accepts before a kernel is thought missing.
- **"Another one in the group" is a question about the least and the greatest** — "a late line whose order has a line of another supplier" joined the lines
  with themselves through the order: 3.6 billion places. `Plan/Others.antt` says it for any column with an order: another value is in the group unless the least and the greatest are both
  the row's own; "no other" is the complement. Q21 runs within 4 GB.
- **Group only what the rows left ask for, also where the group is of only some rows** — the least and greatest supplier were taken of all 1.5 million orders. That the key is among the keys
  of the rows left is a condition on the key, so it is one more use of the law for narrowed groups (now in `Plan/Under.antt`), not a new law.
- **A row is in its own group: don't ask whether the group is empty** — the rule for "another" asks that there is a row at all, and it was looked up for all lines, twice. A condition that the
  conditions before it answer is dropped (`tidy`, `Plan/Under.antt`). Q21's draft takes 183 ms, 363 with the law alone, and 9.4 is today's proved program (scale 1, 8 threads).
- **Two rules that undo each other hide what stands inside** — one dropped the condition `only s` before `Λ s`, another put it back, so every round changed the outer term and no rule reached
  the sort: the plan had one part in two forms and read it twice. The head of a group is left alone.
- **A rule matches the mark before the term** — a table is a variable in the proof, so a pattern on the term stops there though it passes on marks. The error came far away, as a list of claims
  that "is not a `×` type" and as a `search` out of steps.
- **Bracket a fold to the map before it, not to the groups** — `(groups ≫ map quantity) ≫ sum` first made a list of each order's lines, 6 million numbers in 1.5 million lists; `groups ≫ (map quantity ≫ sum)`
  is one pass (`Chained`). Q18 went from 66.0 to 16.3 ms (scale 1, 8 threads; 56.6 with no shared table). The kernels read one bracketing only, so a rule that builds a term ends with the bracketing that they read.
- **A refused size names its cause: divide it by the rows** — Q13 stopped at 4,052,407,008 places, which looked like groups written out. It is the sum of
  n·(n + 1) over the 1,500,000 order comments: `like "*special*requests*"` listed every split of every text at each star. The law that this is one search was proved
  (`Texts.antt`), but no rule of the planner used it, and a rule that did at first never fired, because a String column is its own text and the pattern
  stands behind an `𝟙`. A test on the planned term (`searched-once`, `Splits.antt`) says that a rule fires; that all files check doesn't.
- **The order of conditions is part of the plan: a group's fold is asked last** — the normal form put conditions in the order of a code, so that two texts have
  one order, and Q17 asked "less than a fifth of the average" before "the brand is 23": it folded the 6,001,215 lines of all 200,000 parts for 204 of them
  (465 ms; 18 ms after). `rank` in `Plan/Normal.antt` puts a condition that needs whole groups after the others; the code decides between the rest, so the
  place in the text still doesn't matter. No kernel changed: `any` folds only what it is asked.
- **The planner orders only what the run can't** — the order also had "own columns before rows that point at the thing", for speed. A mask holds
  both in either order (`with` and `has`, `relcol/src/grid.rt`) and the pass orders its tests by the rows it samples, so that part is gone: of the 22 plans only Q4's
  text changed, by the place of two conditions, and it takes 1.80 ms with either (scale 1, 8 threads): the pass asks the days first in both. Where `among` gives up a set of keys, the rows are matched step by step and the written order still counts. What stays has another
  reason: only what has a list can be gone through, a group's fold belongs to a later pass, and equal conditions must meet in one normal form. Ask of each part of a
  static order which of these it serves; speed within a pass is none of them.
- **A fold is no sign of a group** — the first `cost` counted every fold as dear, and Q17 was as slow as before: the length of a text is a fold too. What is
  dear is a list made of a table's rows (`Λ` over a table).
- **Two questions to one thing are asked in one pass** — Q17's brand and container each led all 6,001,215 lines through the part's key. The law was there for groups
  (`both-through`, `Plan/Asked.antt`); `Plan/Together.antt` uses it for any two neighbouring conditions behind the same key: Q17 18.4 to 10.9 ms, Q5 50 to 36, Q10 54 to 39.
  Look for the same way twice in a plan before a kernel is looked at.
- **Ask "has it a row" by the thing's own key** — Q4's plan led every late line to its order's row, and only then looked which orders are asked for: 26 ms. The converse of
  `line ≫ key °` is `key ≫ line °`, by `recip_comp` alone, and then the kernel compares the keys of the orders that are left: 2.9 ms (`by-key`, `Plan/Groups.antt`,
  which runs when the plan is finished). No cost choice was needed in the planner: the kernel weighs the counts itself once both sides stand before it.
- **A rule that rewrites a condition can hide it from a rule that reads it** — an early rule, `pointed-rule`, turned Q11's "this part has an offer in Germany" into "its key is a key of
  the offers left". `any-from` (`Plan/Implied.antt`) then no longer saw that the total has a row, and the plan listed the total's rows for each part: 29,818 × 31,680 = 944,634,240
  places, more than 4 GB. `by-key` makes the same turn when the plan is finished, so the early rule is gone. After a rule is added, ask whether an older one still changes any text.
- **Compare the plans, not the binaries, to see whom a rule touches** — `antt nf` of the 22 plans with and without the rule takes a minute and named Q4, Q11, Q15 and Q22; building all drafts takes five.
- **A total stands apart from what it is without rows** — Q6's sum was worked out by the slow general fold, because the total of no rows is 0 and one pass gives no value there.
  `Plan/Nothing.antt` puts the total in a set, `T`, that is empty where there are no rows: one pass answers `T` and with it whether there are rows, beside the fold of nothing.
  Q6 1.6 to 0.42 ms, Q14 4.4 to 1.2 (scale 1, 8 threads, unproved drafts on 3d56b3bc). It needs only that the fold gives one value: no list, no answer of the program.
- **One pass over a table pays where the rows' own columns say which rows are left, and what is summed** — the pass asks both of every row. Q17's first condition looks into the
  parts: 3.5 to 5.5 ms with one pass.
- **A union of two values has no chain, so a fold that adds one up writes its rows down** — `(P ≫ g) ⊔ ((𝟙 - P) ≫ 0)` is such a union. Q14's two sums as one fold took 6.5 ms and as two
  passes 2.4 (scale 1, 8 threads, unproved drafts on 0493f1b2, no asm put in). The told report of the one pass has the date first ("W10 grid: left 75983 of 6001215"), then "gave up weighed: what is
  added up is no column on these rows", then "W31 any: asked 75983" twice, as each arm of the union asks whether it is a promotion. One pass is no more work once `P` is a mask over the rows left.
- **Take a condition away from the rows only after every reader of its groups has it** — `dom T` beside a fold over `T` is asked twice for one answer, and `Plan/OneFold.antt` puts it before the groups.
  Q11 asks `dom T` in its filter and folds over `T` in the filter, the sort key and the output. While its readers did not have the
  condition yet, the last two lost it and got a branch for "no rows". Compare all 22 plans, not only the one the rule is for.
- **Prove a rule on lists through the law with one number as its cell** — "a sum over the rows that pass `P` adds 0 for the others" took the planner 118 lines of induction over the list of values,
  as that list has other lengths on the two sides. With the total as the cell both sides end in the same cell, so `sum-inside` (`RunningTotal.antt`) is `fold-filter` and 0 + u = u.
- **A rule that finds its term and changes nothing answers with that term, not with "no"** — on "no" the walk goes on into the parts, and there it stands before a table that is a variable. In `Plan/OneFold.antt` the
  sum of Q8 that has no condition of its own first gave `none`: the plan on marks was the same to the letter, and the proof of Q8 found no premises. Check the claims as well as the plans.
- **Two rules that lead a condition to the groups are one walk with another test of the groups** — the rule for Q8's pair and the one for Q20's `dom T` differed in how they know the groups, so `Asked` holds that
  test and both use `led`. With the joining of folds in the same file, `Folds` and `Inside` are gone, and the plans of the other 21 queries are the same to the letter.
- **A rule that rarely applies says so from the marks first** — the same rule matched the typed terms of every chain before it gave up, and Q21's proof, whose plan it doesn't change, ran out of `search` steps.
- **Measure a rule's limit again after the compiler has changed** — a total was split only where the query starts, because Q22's average took 79 to 504 ms when split. A total is kept now, so the split
  costs nothing there: Q22 11.5 and 11.4 ms, Q19 5.6 and 5.7 (scale 1), 138 and 136, 53 and 53 (scale 10). The limit is gone, and `at-start` with it.
- **A limit that looks like a choice by counts may hide a gap in the compiler** — Q13 split by groups takes 13.6 to 61 ms because the table of 99,995 groups is built nine times. Q17's total in one pass takes 3.5 to
  7.0 ms because `run` asks the 6,001,215 lines in 7.6 ms where the list has `any` ask the same lines in 1.6. No count turns either of them round. Read a told draft of both forms before you build a choice.
- **Go through a query with `until-done`, not `everywhere`** — where nothing changes it gives back the term itself, while `everywhere` leaves a proof of every node. With `everywhere` in `plan` the claims
  of Q9 and Q18 went over the step limit, though neither plan had changed.
- **First see which premise a law needs, then ask who proves it** — "the groups can be listed" had no proof for a program, and "the program gave an answer" is not what its contract says.
  Neither was needed: without a value the set would be the empty one, so only a thing without a row has no set.
- **Two folds over nearly the same rows are one pass, the difference inside** — a sum over the rows that pass `P` is a sum over all of them of `P ≫ g ⊔ (𝟙 - P) ≫ 0`. `Plan/OneFold.antt` keeps the conditions
  that both share as the rows and puts the rest into the fold, so the lines of Q8, Q12 and Q14 are read once; `Chained` already folds any number of columns. Look first at what the kernel folds, then lead the plan there.
- **Share folds only once the conditions are settled** — asked together with the other rules, the law fired before conditions had moved to their place and found too few in common. It has its own phase (`shares`), after the rules.
- **A union has one value where its sides start apart** — `dom` of one side within `E`, of the other within `𝟙 - E` (`Plan/Keeps.antt`, used by `single` in `Facts.antt`). Without the fact each rule behind such a value stayed silent.
- **Compare all claims of a plan by one `refl`, never by a tuple of them** — `Claims.antt` wrote `(refl, (refl, …))` for each query, so a rule that asked one claim more
  broke 18 of 22 proofs though every plan was right. `lefts` and `rights` (`Plan/Facts.antt`) put the two sides of every claim side by side, `settled-by` gives each claim back
  from the one equation, and `by-comparing` is the same line for every query.
- **What a plan asks has to compute, so an `abbrev` in it has no `unfolding` line of its own** — `goes-back` had one and stayed stuck inside `needs`, which refused 11 queries.
  Its proof is now a lemma beside it, `back-has`. The refusal names such a word after "waits for"; it doesn't name a claim that is false or a table that is not in the list `known`.
  Those two are named by `antt nf Claims.antt unmet` (8 s for all 22): the number of the query and its first need that isn't met. A `[]` beside a refusal means a stuck word.
- **Keep the two terms of a claim, not only the type that they make** — `claim (t ≃ u)` had become an equation of relations, of which nothing can be printed or compared. `t ≐ u` in `Plan/Facts.antt` holds the
  terms, so `first-gap` compares their marks; and the instances that had to find the two sides again from the type are gone.
- **Join the equations of a long literal before the tactic sees them** — a table with "DELIVER IN PERSON" is made letter by letter, 17 facts, and `grind_qf` ran out of steps with everything at hand.
  `compile.sh` states the whole table as one equation and gives the tactic that and the call's fact: the time no longer grows with what else is known.
- **A goal exists only where there is something to prove** — `…-drop-value-ends` of a shared `Boxed` is asked if the piece holds a value (a `Lit`), not otherwise, and an answer to a goal that doesn't exist is an error too.
  The theorem step alone knows the names, so the condition is the reason for the goal, checked against the `needs` that a failed step leaves in its cache.
- **Group only what a condition on the group's key let pass** — the old Q17 first took the 6,088 lines of the 204 wanted parts and grouped these; the new plan tested the
  part of each line and still grouped all 6,001,215 lines, because the fold stood behind its own way to the group. `Plan/Under.antt` groups what passed, by the key that the
  row holds: Q17 11.7 to 4.9 ms in unproved drafts, 3.5 ms proved. No cost is compared: the condition is asked of every row either way.
- **One of several words is one question, however the query writes it** — `is (the "13" ⊔ the "31" ⊔ …)` was planned as seven tests, each letter by letter over a list, for all
  150,000 customers. `Plan/Words.antt` reads any union of constants as one look-up in a table of the words (`joined-is`, `Texts.antt`), which the kernel `Begins` already took. A text that
  the query has cut (`first 2 phone`) isn't cut again. Numbers, days and symbols by their number go the same way (`joined-among`): Q16's eight sizes were eight tests
  for each row, 54.1 ms, and are one look-up, 21.1 (unproved drafts).
- **A term's type doesn't say what it is** — the normal form took every `String ⟶ one` for a test of a text and left it unread. The groups that a sort wants have that type too when
  the key is a text, so in Q22 all filters stayed unread below it. A test of a text reads no table; asking that brought Q22's draft from 64 to 13 ms.
- **Ask behind the group's key only where that saves a look-up** — a condition on the key was always asked behind it, so Q12 looked the order up for lines whose ship mode, a stored
  column, wasn't wanted. It goes there only if the key or the test looks something up (`looks-up`, `Plan/Asked.antt`).
- **Don't list a condition's pairs to ask it of the rows that are left** — "its order is urgent" was shared, so Q12 made its pairs for all 6,001,215 lines, though the common conditions had left
  about 30,000; the list was then dropped, since it answers only if every row has a pair. A shared piece that can lack an image is asked of the batch's own rows (`drops` in
  `tools/compile.sh`, `lists` in `codecol/src/kept.rt`); the list behind it, here the urgent orders, is still made once.
- **A group that a key leads to is the key, then the rows by the number that they hold** — the orders of a customer were `(orders ≫ customerId ≫ id °) °`: each of 1.5 million
  orders was led to its customer, to be turned back from there. The converse of a composition is the same relation without that look-up, `id ≫ (orders ≫ customerId) °`
  (`by-key`, `Plan/Groups.antt`): Q13 172.9 to 23.6 ms (unproved drafts). It asks no premise, not even that the key names one row.
- **Time each half of a hand-written form apart** — Q13 written by hand had the opened converse and the union for customers without an order. The union was the reason looked for, and
  it made the plan slower (33 to 64 ms); the converse alone was the whole gain. So no law for a constant fold was written.
- **What the group's key has looked up is read from the key** — Q7 asks that seller and buyer be of two nations, and groups by both names: each line walked to both nations for
  the condition and again for the key. A condition that reads only columns which the key has stands behind the key, `(𝟙 - only w) ≫ f = f ≫ (𝟙 - only u)` for a single `f`
  (`Plan/Carried.antt`, for any key and column). It comes after the rules that take conditions to their tables.
- **A rule that looks for a condition asks every factor, in any brackets** — the rule above matched only `(rows ≫ condition)` with the condition last, and Q7's rows were `only ship ≫ (only ship ≫ (… ≫
  (𝟙 - only w)))`: it answered nothing, no test said so, and this file claimed Q7's look-ups were saved. `moved` now goes down both sides of `≫`; of the 22 plans only Q7's changed. A lesson that names a query
  is checked in that query's plan.
- **What the parts of a step begin with is worked out once: `⟨ h ≫ f │ h ≫ g ⟩ = h ≫ ⟨ f │ g ⟩` for an `h` that leads to one thing** — `year` is written with its day number, so each year added 719,468 in 105
  places; the last phase (`Plan/Once.antt`) leaves 3, in Q7, Q8 and Q9, and Q21 looks one supplier up once for `⟨ x │ x ⟩`. The kernels run `h` once where it stands (`Comp (Ref W140) …` in the generated text).
  It is the last phase because the rules before it look for a column where a query writes it. The gain is small: Q7 9.7 to 9.1 ms, Q8 8.15 to 7.99, Q9 none. The 5 ms expected of it came from a told report
  without the asm kernels, whose steps cost several times their product time: read a step's share from a draft with the asm in it.
- **A part that stands beside what it is made from is not shared by that law** — a year's `turn` is still worked out 4 times, in `⟨ 𝟙 │ turn ≫ f ⟩` and what follows: that asks for `⟨ 𝟙 │ turn ⟩` in front, which
  carries one more column and so needs a cost.
- **What two look-ups share is the way to the row, not the column read there** — `sizeBySector` asks a stock whether it is halted and groups by its sector: the key holds no `halted`, so a rule that looks for the condition's column in the key found nothing.
  The condition is asked behind the part of the key that leads to the stock, `only (c ≫ (only p ≫ b) °) ≫ (c ≫ b °) = (c ≫ b °) ≫ only p`. A part that looks nothing up doesn't count: with it Q16 moved a condition behind `offer.partId` and saved no look-up.
- **A rule that moves one condition has to leave a term it can read again** — Q16 asks a part's size, brand and type and groups by the three. The rule stopped at the first condition that couldn't move ("no complaints", asked of the
  supplier) and knew no "not" on the way to the row. With both, only "not that type" moved: the result `(r ≫ (f ≫ asks)) ≫ s` hid the way `f` from the next round. `longer` (`Plan/Carried.antt`) keeps `r ≫ ((f ≫ asks) ≫ s)`,
  and all three move. The told report has 200,000 parts asked for three sets before, and now the 799,680 offers without complaints asked at their part (127,249 left after the size). Drafts with their asm kernels, scale 1, 8 threads,
  least of 24 runs, twice in turn: Q16 11.37 and 11.27 to 8.94 and 9.25 ms. No other of the 22 plans changes.
- **Several obstacles stand one behind the other: take all of them away in a trial before one is judged** — Q9's sum by nation and year was made by lists for three reasons: a pass had no cast
  of a day to a number, a look-up that may drop a row stopped the sum, and with 8 threads the hash was refused for its 320,743 rows though they have at most 57,440 keys. The first one gone,
  or the first two, no time was gained; all three gone it fell from 135 to 22 ms (unproved drafts, scale 1).
- **Trace with the threads that you time with** — with one thread the same pass took the sums that it gave up with 8, since the ways of a sum are priced by the threads. A trace at one thread
  showed a fast plan and the clock a slow one.
- **A sum of all rows whose images may lack one asks whether one does** — `all_stay` in `codecol/src/groups.rt` marks the rows that the look-up drops (`outside`), and no bit left means none.
  No pass takes a fill (`Side::Else`), so a count in the same pass isn't to be had without a new step. The second pass costs 5 of 24 ms at scale 1 and about 46 of 124 at scale 10.
- **A rule that merges two must take what it made** — `Plan/Together.antt` put two conditions behind one key together only where each was a single `only a`. A range is two already, so in Q19 the
  size stood apart from brand and container in each of three branches: six look-ups, now three. The union of the branches still leaves the one pass.
- **Ask whether a claim counts images before it is proved** — two conditions joined by "or" were first said to lead a row to itself or to nothing. `run (join r s)` gives a row that passes both sides
  twice, so the claim is false, though no answer of Q19 showed it: no part has two brands. `only (a ⊔ b)` says what is meant, "it has an image, one or many", and `met` answers just that.
- **What all parts of an "or" ask behind one key is asked before it, once** — the old Q19 finds the parts of the three deals first, 1 in 412, and looks each line's part up once; the new plan did it in each of the
  three branches. The laws are `r ≫ p ⊔ r ≫ q = r ≫ (p ⊔ q)` (`comp_sup`) and `dom (R ⊔ S) = dom R ⊔ dom S` (`dom_sup`), with no premise: `bound-rule` in `Plan/Together.antt`. By itself it was slower, since each
  branch still went over all blocks for the few rows left. `Join::met` now marks the rows once, and asks the rows that are left as a list where they are fewer than the blocks (5,074 of 60 million lines).
  Q19 at scale 10, 8 threads, drafts with their asm kernels, least of 16 runs: 45.8 ms before, 41.3 to 44.1 with the kernel alone, 26.6 with both. The hand trial had judged the law by a kernel that couldn't use it.
- **After a merge look whether each rule of your side still stands** — the merge 3383c0d3 took the other side's older text of `Together.antt`, so "conditions behind one key are put together however many they are" was
  lost, and Q19 had six look-ups again instead of three. No test failed, because the plan was still right, only slower.
- **Time a draft with `bench/draft/time.sh query=p6 scale=1 old=TPCH_RUN`, never by hand** — it builds the draft, puts the proved programs' asm kernels in, runs both in turn in one hold of the lock and prints
  the least and the first run. By hand two faults gave Q6 as 3.7 ms where it is 0.41: a draft as bazel builds it has the compiler's own code for the 50 asm kernels (3.05), and the program's bare
  `1 8` was read as scale 1 and 8 threads, while it is 1 run and 8 threads: one cold run (1.3 to 1.8 for the old Q6, 0.44 for the least of eight).
- **Ask a draft which kernel gave up before you open a debugger** — `--define=told=1` (`tools/told.bzl`) prints each piece with its rows and microseconds and, on the way of a sum by key, each
  kernel that gave up and why. On 36abde27 it names Q9's three reasons, one a run, since the first hides the others: `"cast"` on 6,001,215 rows; a look-up that may drop rows; 320,743 rows left
  for a hash with room for 65,536. In Q20 it shows the same grid made twice, 36 and 39 ms of 88.
- **A line for a trial belongs in a crate of two texts, not in the kernel** — a contract in Rattle forbids printing, and there is no `cfg` but `test`. `//told/quiet` turns the line into `()` and never
  reads its numbers, so they may cost a pass; `//told/loud` prints, and a proof of anything above it is refused.
- **A clock that leaves out its own reports belongs to one thread** — `//told/loud` had one sum of pauses for all threads: A took its time,
  B added the microseconds of its own line, A's next time lay below its first, and the draft stopped with "attempt to subtract with overflow".
  Now each thread has its pauses, its line before and its depth; only the start is shared, and a line names its thread.
- **A price is told where it is compared, and a report ends with the time that no kernel tells of** — a report said "gave up" and left the
  prices to be worked out by hand. `cost::less!` prints both prices and gives the comparison, while the choices
  for each block or row stay silent. The outermost piece adds up the time between a kernel's last line and its piece's. In Q20's one-pass plan that is 2.1 ms of 26.5,
  of which `W46 run`, the lookup by two keys, has 0.5. Where a proof names the comparison by its label, a `ran!` line stands beside it.
- **The left part of a composition is compiled for its pairs, though mostly its images are asked** — so `chosen` in `codecol/specs/Known.antt` gave `Columns` only on the right, and a table of 16 columns
  asked for one column on the left of a turned relation fetched all 16. `Columns` hands every other question on, so it stands on both sides. Drafts, scale 1, 8 threads: Q5 11.0 to 7.7 ms, Q12 7.2 to 5.5,
  Q8 4.8 to 4.4; the others within the noise.
- **A kernel that declines says so in the report, also where the caller has another way** — `codecol::written` gave None for Q21's
  grid of 4,141 of 73,089 rows as soon as a look-up was left in it, and said nothing. `kept::made` then calculated the whole relation
  again: "W365 grid: 22 ms of its own" and right after it "W365 table: 22,526 us". `relcol::written::laid` makes such look-ups for the
  rows that are left. Asked there too, Q21 goes from 31.7 to 22.1 ms at scale 1 and from 273 to 187 at scale 10 (8 threads, drafts
  with asm on de83915b). Q10 and Q18 take the same path for 37,967 and 1,500,000 rows; their times stay. When a report has the same
  piece twice, look for the None between the two.
- **A step of a bare told draft is a reason, never a gain: time every query that you name before you claim it** — Q21 asked "late", "order finished" and "supplier in Saudi Arabia" one after the other, since
  `tools/compile.sh` kept a condition that only another condition repeats, and `codecol::written` gave a grid up where two columns are compared. Asked in one pass, the told draft's step fell from 62 to 3.4 ms and the
  told Q5 and Q7 fell by 2 to 4 ms too. With asm kernels (scale 1, 8 threads, least of 16 to 24 runs) Q21 goes from 86.9 to 73.3 ms, and Q5 (10.8) and Q7 (11.8) don't move.
- **A part before a condition that reads a fold keeps its rows** — Q20 asks which offers have half the sum of their lines. No pass goes on from rows left to a set made for each row (`Lam` has no chain), so
  the composition refused the grid of 5,843 offers that took 38 ms, and asked the same part for its pairs, another 38. `tools/compile.sh` now marks what reads a fold (`folds`) and gives the part before
  such a condition its cell (`back`), and `kept::made` lists a grid that it has through `written`, also where the grid compares two columns. With asm kernels, scale 1, 8 threads: Q20 61 to 31 ms;
  Q2, the only other text that changes, stays at 41 to 47. Kept before every condition, also those that never refuse, Q21 listed 1.8 M rows again that its next test drops.
  The part that stands first counts whatever stands around it: in Q20's `(Dom offers) ≫ (Dom (… sum by offer …))` it stood in a `Dom`, and the
  sum was a `Grouped`, which shows no fold in its text. So the grid of 8,508 offers was made and dropped, and the names of 200,000 parts were
  read twice in a run: 8.7 and 10.8 ms told. Marked, they are read once, and the told run fell from 65.8 to 59.0 ms.
- **A pass that no longer refuses can lose at the next step: time the two together** — a chain for "two columns of a row are equal" makes Q7's join one pass (told draft, 20 to 7 ms), and yet the query goes from
  12 to 16 ms: `relcol/src/grouped.rt` then goes over all 6,001,215 rows three times, to count, by runs and by a hash, for the 5,924 that are left. The chain waited for that: see the next.
- **One sample settles how rows are grouped, before any pass** — `relcol/src/grouped.rt` tried cells, runs and a hash in turn, and each that gave up had cost a pass over all rows: Q10 for the 109,875 rows left
  of 37,967 keys, Q7 for 5,924. Now one sample, at most 1/16 of the blocks, tells the rows left, the count of keys and whether the keys fall, for every way at once; the functions of `cost.rt` choose as
  before, and where keys fall no pass by runs is begun. With it "two columns of a row are equal" has its chain (`agreed` in `codecol/src/sets.rt`: neither number is less than the other). Drafts with asm
  kernels, scale 1, 8 threads, 20 runs of each in turn at load 13: Q7 10.8 to 9.9 ms, Q10 10.2 to 8.6, Q5 6.9 to 7.4, a small loss; Q1, Q3, Q12 and Q18 don't move.
- **A choice by counts belongs to the look-up, not to the one kernel that had it first** — Q10 looks 114,705 order numbers, which rise, up among 1.5 M orders that rise too. A pass climbs both columns there
  (`climb.rt`), but a look-up outside a pass filled a table of 1.5 M numbers on one thread, 3.6 ms, and one for 11,723 keys unpacked every order. `look::in_turn` now climbs wherever `cost::in_turn` says that
  it costs less than the table. Scale 1, 8 threads, drafts with their asm kernels, least of 48 runs in turn: Q10 13.2 to 9.7 ms, Q5 11.7 to 8.5, Q7 13.5 to 12.1; Q3, Q4, Q9, Q12 and Q18 don't move.
- **"Out of memory" at the same place twice is a limit, not a busy machine** — `cap` gives a process 12 GB of addresses, and relcol's theorem needs more now, though it holds 8 GB at most. `CAP_MEM_MB=18432` before it.
- **A rule that only moves brackets comes after the rules that read the brackets** — TPC-H 15 takes the greatest revenue of the suppliers that have a line, so `passed` may ask the table of revenues that one pass
  makes. `beside-map` ran in the same phase and turned `(list ≫ map) ≫ max` into `list ≫ (map ≫ max)`, where `passed` finds no list: each supplier's lines were listed and added up a second time, 3.6 of 5.7 ms.
  It now runs one phase later, and no other query's text changes. Drafts with their asm kernels, 8 threads, least of 32 runs in turn: Q15 5.71 to 2.15 ms at scale 1, 52.9 to 17.5 at scale 10.
- **What a table lists for a key says whether a key that is missing has no answer** — `Chained` makes one table of all groups and looks the keys up in it. Where a key wasn't in it, it threw the table away and
  asked the program as written, which listed the rows of each key: TPC-H 11 asks 200,000 parts, 29,818 have a group, and it paid 0.45 ms for the table and then 3.4 ms for the lists. But only a `pair` on the way
  can hide an answer that a look-up would give (its second side may have none), so `Meant`, asked when the kernel is chosen, makes a missing key an empty answer. No text changes. Drafts with their asm kernels,
  8 threads, least of 32 runs in turn: Q11 4.73 to 1.97 ms at scale 1, 33.9 to 13.2 at scale 10; Q13, Q15 and Q22 don't move.
- **A column that says nothing new still takes its bits** — a sort adds the thing's own number to its key, and Q10's key ends with that number by itself: revenue, customer, customer. Over 64 bits together,
  the kernel for the first ranks can't take it, and 37,967 rows were sorted whole, two times, for 20. Where a column of the key is the thing's number (`Shared κ 𝟙`, wherever it stands), `own-rule` lists by the key
  alone and reads the thing from it. Scale 1, 8 threads, drafts with their asm kernels, least of 64 runs in turn, load 29: Q10 9.31 to 7.95 ms, Q3 2.22 to 2.05.
- **A test that can't be simplified is still a test** — Q12 asks for two ship modes among lines whose dates are compared column with column. `Conv::met` made the set of the modes and then wanted all tests of the rows
  as tests of one column each. Two columns compared never are, so the set was dropped, and 108,434 rows were written before the mode was asked; 30,988 passed. Where the tests don't settle, the rows are now
  returned with the look-up in their tests, and the pass asks it. Scale 1, 8 threads, drafts with their asm kernels, least of 24 runs in turn: Q12 6.46 to 3.52 ms, and the other 21 queries don't move.
- **Whether to list a table is asked with the count of rows that ask** — `shared` listed every pair as soon as several pieces asked: the text of 800,000 offers' suppliers for 460 rows. `Reads::rows` says how many
  rows the list is made from, and `cost::fans` compares. Drafts, scale 1, 8 threads: Q2 42.0 to 3.7 ms, Q21 65.6 to 29.7.
- **A kernel's form that needs a premise may have a sister that needs none** — the first letters by `take n` count the text, so `like "PROMO*"` was equal to it only behind a test of the length. `splitAt n` and its
  first part is the same test where every word has n letters, and the equation holds for every text. Drafts, scale 1: Q14 1.20 to 1.00 ms, Q20 23.1 to 21.6, Q16 8.9 to 8.6.
- **What one kernel answers stands together, the column before it apart** — Q22's `first 2 phone` had the column inside the cut and an identity before its words, so `Begins` didn't see its form and 136,308 texts were
  copied. The word of the spec and the rule now write c ≫ (cut ≫ words), by `𝟙 ≫ s = s` and the brackets of `≫`; the kernel learned no new shape. Drafts, scale 1, 8 threads: 10.2 to 3.3 ms.
- **A step that no longer refuses asks its next one for all rows, not for those left** — once "equal columns" had a chain, Q21's condition on the least and greatest supplier went on from the pass over 6,001,215 lines, and
  its part was listed for all of them: Q21 from 36 to 77 ms. `share_chain` lists nothing for rows whose tests aren't counted yet, where the list is no shorter than the rows; they are written, and `shared` decides by
  their count, 75,871. Drafts, scale 1, 8 threads: 77 to 36 ms, as before that merge.
- **Conditions join conditions, not whatever stands before them** — `dom p ≫ (dom q ≫ s) = (dom p ≫ dom q) ≫ s` in `Regroup.antt`: Q21 listed 3.8 M late lines to look 73,089 orders up,
  now one pass asks both. With any `r` for `dom p`, Q15's fold of revenues got a source of its own and was made twice (2.1 to 3.6 ms).
- **Ask what the pass does with a condition after the brackets are right** — `Conv::met` had a grid of the 73,089 orders, but their numbers came by a look-up, no key for a set, so the pass listed
  all the same. `lacks` and `repays` say when they are written first. Drafts, scale 1, 8 threads: Q21 30.1 to 23.7 ms, Q19 2.9 to 1.7 by the same two.
- **Leaving out a second grouping doesn't leave out the walks over its lists** — Q21's folds over the late lines are taken from the lists of all lines
  (`passing p` before the fold). Antt counts 175.7 M cycles before and 125.0 M after, at scale 1. At scale 10 with one thread the least of 8 runs falls from 586 to 479 ms,
  not by the 240 ms that were derived: the second fold still fetches the lists of 707,593 of 734,523 keys, and gathers and folds the late members alone.
- **Two conditions on one row over the same list are asked of the list made once** — `dom q` moves behind `J = ⟨ 𝟙 │ list ⟩`: `c ≫ dom q = dom (J ≫ c' ≫ q')`, where `q = J ≫ q'` and
  `c ≫ J = J ≫ c'`. Q21 made the lists of its orders for "another supplier" and again for "no other late one". Scale 10, in memory, least of 8 runs, mean of three rounds in turn:
  469 to 411 ms on one thread, 162 to 120 on 8. The price takes the share of rows that the first condition leaves as 1, since that condition reads no new table: it counts the walk that goes.
  By the told lines the joined form is the cheaper one while more than about 3 rows in 10 are left; Q21 keeps 707,593 of 734,523.
- **A rule stands behind the one that makes what it looks for** — the lists of Q21 appear only once `known-under` has run, so the rule above never fired among `shares`. A new rule that changes no plan is first moved, then doubted.
- **Match the mark before the term, for every factor in front as well** — a stored table is a variable in Claims, and a clause that matches the key first leaves the plan stuck: `refl` is refused while `unmet` is empty.
- **`long` has no unit for least and greatest in the meaning** — a law with "else 0" is right for sums only. For any other fold the members that fail are taken out of the
  list first, by the prelude's own fold, so the fold itself, its `mapL` and their kernels stay as they are, and a list with no member left has no value.
- **A kernel's name has to stand in `tools/compile.sh` too** — else the program's text has it with its whole path, and the macro `rows!` matches no rule.
- **A told report runs each step again to print it** — Q14 showed 13 `ran turns` lines of 20 ms and the program itself takes 31.6 ms. Count passes by the plan and time
  by a program without told; of a told report only the rows and the way taken count.
- **Fill what has no rows after the pass, never inside it** — a customer without an order has the count 0, and the fold over a list of all customers looked each one's orders up. By the power transpose,
  `Λ(b ≫ s') = b ≫ Λ s'`, the groups are one pass by the stored key, and `Filled` puts the fold's value for the empty list where a key has none: Q13 13.96 to 6.63 ms at scale 1, 155 to 60 at scale 10.
- **Before a rule splits off the things without rows, ask whether the plan has any left** — Q20 keeps only offers that shipped something, so filling them made two passes over 909,455 lines for 5,843 offers:
  30.5 ms and not 21.8. `key-rule` stays away where the plan holds the condition `dom s`.
- **Look for a condition below a sort too** — `occurs` didn't go into `asc`, so that check found nothing in Q20 and changed no text, without any error.
- **A test on a group's total belongs into the pass that adds it up, also for whoever only reads the total** — Q18 keeps 57 of 1,500,000 orders by `sum > 300`, and its answer read the total by the order's number
  from a second, untested fold, which wrote all 1,500,000 sums. `dom (t ≫ p) ≫ t = t ≫ dom p` for a single `t` makes both readers the same tested fold, and `Tested` drops an order where its lines end. Drafts,
  scale 1, 8 threads, least of 32 runs: 9.49 to 0.83 ms; the old program 0.85.
- **A rule that adds a test asks whether the test can fail** — a sort by `neg total` also says `t ≫ p` of the answer's rows, and the first form of the rule put that into Q3 and Q21, where it drops nothing.
  `can-fail` wants a converse, a test, a meet or a difference in `p`.
- **`Regroup` may look only at patterns, never compare parts** — `ready-same` holds by `refl` between marks and tables that are variables. A condition that calls `chaining` compares a table with itself there and stays
  stuck, so the crate's last proof fails although the program runs.
- **Count the look-ups beside the passes** — Q12 has one pass over its lines, as few as possible, and still asks the order of the same 30,988 lines four times, once for each branch of its two sums. A count of passes alone
  calls such a plan done. A told draft (`--define=told=1`) names each piece with the rows it was asked for, so the same piece with the same rows twice is work done twice.
- **A filter goes into a fold's step for any step, not for sums alone** — `Inside` proved it for `sum` by adding 0 for a row that fails, which
  a least value has no use for. `skip p f` passes the cell on unchanged, so nothing is asked of `f`: no neutral value, no order of the rows that
  doesn't matter. The only thing used is that `elems` lists by rising keys, and that a part of a rising list is rising
  (`rel_laws/specs/Lang/Laws/Banana.antt`).
- **State a law on several folds over a data type of what is asked, never on a list of terms** — `Results` has a filter, a start, a step and a reading,
  or two of these side by side, and `one-fold` follows by its two cases. `sum-of`, `count-of`, `avg-of`, `min-of` and `max-of` of `t ≫ dom p` are
  `apart` of such a value by `refl`.
- **A key without rows and a key whose rows all fail are two things** — over the unfiltered groups both have the start value from the one fold, but
  `𝟙 - dom T` holds only the first. A rule that fills must ask `dom T` of the groups that the pass reads, not of `T ≫ dom p`.
- **What is known of a thing goes to the rows of its group as one set of keys, and needs no single value** — `k ≫ w ≫ (d ≫ v)°` is
  `k ≫ w ≫ (only (v ≫ (k ≫ w)°) ≫ d ≫ v)°` for any `k ≤ 𝟙`. In Q20 the offers' set reaches the lines this way (`Plan/Under`).
- **A condition that itself looks through a group is not sent on** — Q20's "has a line of 1994" would be asked of each of those lines again.
- **Test a mark for being a table before the match on the term, not inside the clause** — `(raw.diff a b) (r - s)` already takes the term
  apart, and a table there is a variable: the plan prints well on marks, and its needs are stuck in the proof.
- **"Every row with `a` has `b`" is one question, `dom a ≤ dom b`, with one search** — the sort asked it as `Within`, the first places as `Covers`,
  the one rule as `Implies`, and each search missed what another found: only `Covers` took a pair apart, only `Implies` knew that a thing is in
  its own group. `shows` takes both terms apart; the planner's other files ask it.
- **Ask whether a factor is a table before a clause names its form** — `(only p ≫ s)` as one clause beside `(r ≫ s)` is stuck where `r` is a
  table that is a variable: the plans on marks were right, and most of the claims could not be read. A helper on `r`, after `stored`, matches there.
- **Move the laws out of a file that is to be deleted before the new file imports it** — `Implied` was copied with Passed's import block, which
  named 26 things of Groups and Narrowed; its text used three. A copied import block hides that, since AnTT reports no unused name here.
- **In a term, match `only p` at an end by a helper on the whole relation** — `r ≫ only p` in one clause beside other compositions makes
  AnTT ask for one index twice ("state the function at two different indices"); `tidy-last` takes `s : M ⟶ B` and matches there.
- **A claim that is slow at 50 million steps may never end** — run that one file with a larger `--step-limit` once, then switch the new clauses off
  one at a time: it names the clause, where the message names only the one `refl` for all claims.
- **Read a plan's passes in its term before a run, each with what limits it and how often it is made** — a number alone let two bad plans
  through that the merge of d14b55b8 brought. Q11's passes over the offers fell from 3 to 2, and the sum of all 31,680 German offers was made again
  for each of 29,818 parts ("no room for the 944634240 elements"; 1.97 ms before). Q21's lines fell from 5 to 4, and one of the four groups
  the late lines of all 1.5 M orders: 91.7 ms, 23.7 before (scale 1, 8 threads, unproved drafts). `Passes.scans` now writes
  `again (for-each "parts") (offers [ "suppliers" ])` and `lines [ "lines" ]` for them.
- **Count what runs: an equal list in another place is made again** — Q20's plan has the set of forest parts at the offers and at the lines. A
  count of equal lists as one said 1, the report has it twice, 9,033 and 8,225 us of 27,416. Only a table of groups is kept. That is why
  `Passes` counts lists by the list that they stand in.
- **Test a set of tests by turning each rule off, and compare terms, not counts** — of 25 rules in `Steps` (all but `totals`) 12 could go
  without a failure while `PlanTest` only counted passes. The terms of the 22 plans told them apart: 11 of the 12 change a plan (`best`
  Q2, Q15 and Q21, `tested` Q18, `few` Q21, ...), and only `before-group` changed none. Each of the others has its smallest plan in `PlanTest` now.
- **An example's condition must be able to fail** — `only c ≫ q` with a column `c : long ⟶ one` of the table that `q` reads asks nothing,
  since each row has the one value; `known-under` drops it, rightly, and a test that was to show a filter shows none. Use `days > the 7`.
- **A time at scale 1 says nothing against one at scale 10** — Q20's draft takes 23.2 ms at scale 1 with the part's condition first, 24.2
  without, and 20.5 on 28acc2a0 (8 threads, asm kernels in). The old program's 28.4 ms are at scale 10, and there the draft is not measured yet.
- **`sortedBy` erases to a turned relation** — a rule that matches `(raw.conv A a) (r °)` passes it by in silence, so it runs after the sort rule.

- **A recursive rule in AnTT looks one level into the term, and what it knows goes down as data.** A clause of `under` for `r ≫ ⦇ e │ f ⦈ʳ` that
  called `under` on `f` checked in seconds by itself, but Q20's proof stopped at 600,000,000 steps, whatever the clause did with the result. The
  same call from a clause for `⦇ e │ f ⦈ʳ` alone costs nothing that shows. So `r` tells what it knows of the list's things as a condition on the
  list (`all c`), and the clause for the fold reads that. For the same reason `after` has no clause for `s ≫ elems` beside the one for `r ≫ s`: a
  helper that isn't recursive looks at the last step.
- **A term that enters in two forms is brought to one where it enters, not in each rule.** The schema wrote `offer.partId` as a path that ends in
  `≫ 𝟙`, and a rule that had normalised it wrote it without, so `is` took them for two columns and Q20's parts reached the lines through a set of
  offers. `Stored.back` now ends in the last step.
- **What a thing is known by must not be thrown away because it can't be sent on.** A supplier with lines of the quarter is a condition that looks
  through rows, so it isn't asked of other rows; but at the one group of all things it is what says that the group isn't empty, and without it Q15
  and Q11 lost the table form. "Known" and "worth asking elsewhere" are two questions.
- **A rule that is true can still undo another** — `(only q) ° = only q` made every customer's text be compared, where the set of the wanted words had been
  found once. All claims were proved; only the count of passes showed it. A comparison of plans that treats two forms as one hides just that.
- **A pattern on a term needs its mark beside it** — `below` matched `only p ≫ t` on the term alone and got stuck on a stored column, a variable. On
  marks it computed, so seven of the 22 claims were refused with no word of the cause.
- **"Looks through a group's rows" asks for a table** — `many` took every converse for one, so also `(the 15) °`, and Q2's `size = 15` never reached the
  offers. Its opposite: `⊤` leaves nothing out, so `selects` must refuse it, or `only (⊤ ≫ ⊤ °)` comes into Q11's total.
- **A test states its tables as the schema does** — `Few` had a column that was a table of its own, a shape no query has, and failed for that as well.
- **Two key sets on the "many" side can make a second pass out of one list** — Q20's test "was shipped at all" and its sum were one group of lines, and
  only the sum's group was given the parts and suppliers, so the lines were read twice. A row of the narrower group is a row of the wider one, so the
  test follows from the narrower group's own: `Implied.below`. It showed in PlanTest's count at once, and in no comparison of the key sets.
- **Conditions need one bracketing: `A ≫ (B ≫ t)`** — the spec wrote `(A ≫ B) ≫ t`, a rule put its condition last in the same brackets, and a rule that
  reads the first step then missed what stands behind it. `tidy` turns the brackets once, for all rules.
- **A key put first (`(x ≫ b °) °` as `b ≫ x °`) is not a better form by itself**: tried on every turned term it left Q15 as it was and took from Q13
  the fill for customers without orders, because the rule for the fill reads the other form.
- **Add up in a type that holds every total, and ask only the reading whether a `long` does** — with 8 bits 100 + 50 - 60 = 90 fits and
  100 + 50 doesn't, so a fold with `long`'s + loses an answer that the spec has. The kernels' contracts state their sums in ℤ; as an object ℤ is
  `nat ⊕ nat`, and no `atom` can be it, because each atom is one interval (`rel_laws/specs/Lang/Laws/RunningTotal.antt`).
- **A kernel's room test asks more than that the total fits** — `grown` adds up the largest absolute values, so with 8 bits 100, 50, -60 needs
  room for at least 210 and is refused, though the total 90 fits. The contracts allow it, as they speak only of an answer that is given. So
  `as-long` can't be read off a refusal: "no value" is a fact on the total, and a refusal is not.
- **Try the one rule without its helper rule before writing a further law** — `tested` stood for 1,064 lines (`Passed`, `Narrowed`), and one query
  needed it: Q18, whose answer reads the total that its filter has tested. `with-test` in `Plan/Under.antt` says it of any fold: a value that is read
  has the tests that its thing has passed. All 22 plans came out as before, letter for letter.
- **A law that never applies gives no error** — `meet` had no case for a set `P A`, so nothing that is known of a key reached its group. It answered
  `none`, as for two objects that differ. Print what is known after each step of one real term; reading the rule showed nothing.
- **What always leads on is no condition** — `⟨ π₁ │ π₂ ≫ negated ⟩` counted as one, and Q9's list then read other groups than its sort did, so the
  lines were read twice (PlanTest). A constant leaves something out only turned round (`selects`, `fixed`).
- **A rule goes only when its replacement gives the same term or a better one, on every plan** — `few` was deleted for `Plan/Under.antt`, and Q21 then grouped all
  1.5 M orders' late lines where it had grouped only those of the lines left: 23.7 -> 91.7 ms. `Few.antt` still passed, since its condition goes through
  the key by itself. Under now sends the keys of the rows left into the group, unless the group's own rows were asked all of it.
- **What is known passes "all but those"** — `𝟙 - only q` lets a thing through or not, as a filter does. Under knew nothing behind it, so Q21's second
  group got no condition at all, not even the order's status.
- **The sides of a pair know what each other asks** — a pair needs both. In `⟨ a part's stock │ the total ⟩` the part's group says that a German offer
  exists, and the total didn't know it, so Q11 added up all stock again for each of 29,818 parts and ran out of memory. A group that is known to have a
  thing is read from the one table of its groups, also the one group of all things.
- **An aggregate reads its columns from the table that it groups, or the row numbers are another table's** — `aggregate π₁ (mapL (x ≫ size) ≫ sum)
  (filterBy p x)` has a proper type and adds the sizes of the wrong rows: for the kept rows 2 and 5 it reads rows 1 and 3 of `x`. A hand answer on
  eight rows showed it, not the measurements of two versions of one program. In Core `sum size` takes the rows of its group.
- **Ask a second domain of the planner before it is called general** — the two frame programs needed no change in `plan`: the tables and keys are
  arguments. Only `key-column` was private. Their first plan showed a look-up that is made twice: once for the filter, once for the group.
- **A list asked for by an order is gone through for each row** — "the trades of my symbol, without the later ones" (`sym ≫ sym ° ∖ (at ≫ lt ≫ at °)`)
  has no list that is made twice, so `Passes` first said once for each. But each trade reaches all later ones. A converse behind an order now
  counts as `for-each`. None of the 22 plans changed by it: no TPC-H query compares the rows of a table with each other by an order.
- **What an order limits is of one row, not of a key** — with `dom sym` in front, `Passes` took "the trades up to mine" for a group of a table that is made once, as its left ends are all asked for, and said once. A group with
  an order in it is now counted for each row, also where the order stands behind the converse, outside of any list.
- **A declared order names the columns, not the relation "before"** — `Stands sym (time △ id)` can be found by its mark in the list that already
  carries the keys, so one value says all that a schema declares and no rule that asks for keys sees a change. As a relation it held the
  spec's own `lt`, and a law then had to be stated again for each way to write that order.
- **A law about words of Core takes the order as an argument with "it is the values' own"** — with `⦃o : Ord T⦄` it can't be used by a rule, which
  knows the object of a column and nothing of an instance.
- **Two rules that seem to undo each other: ask first whether one of them is needed** — `tested` and `fold-rule` could not stand in one list
  (Q8: lines twice). `known-under` already gave what `tested` gave, so there was one form too many, not an order to find. With `tested` gone
  `own-table` stands in `shares`, and the phase `own-groups` is no more.
- **One pass for two sums is no gain by itself** — `fold-rule` asks the shared condition `d` of every row before the own tests. For "day 1 and
  a green part" beside "day 2 and a green part", `d` is the look-up of the part: one pass looks up every line, two passes only those of two days.
  That is read from the rule, not measured; cost has to choose between the two forms.
- **Equal plans in other brackets give other generated text** — `compile.sh` cuts the pieces along the brackets, so Q5's word filter was one piece
  or two. PlanTest counts passes and does not see it. Compare the sources (`q3spec_cN.source`) and run the queries whose text differs once.
- **A count of passes does not say that a plan compiles** — with the rules of `by-keys` in `shares` each query kept its line in `PlanTest`, but
  `compile.sh` refused Q3 ("nothing lists the sources of a relation whose converse is asked for") and Q7, Q10, Q18 and Q21 had other texts.
  Before a phase goes, build the sources of all queries with `-k` and read the exit status: the files of an older build stay in `bazel-bin`.
- **Compare a term with a law's left side in the planner's own form, not as it came in** — the rules before had put the fold of `sums` in brackets of its own, `Λ up-to ≫ elems ≫ (mapL size ≫ sum)`, so the rule for the
  running sum didn't fire though it did on the spec itself. `Plan/InPlace` brings both sides into `normal`, and the proof goes through both.
- **Prove a new rule's plan on any stored tables, beside its passes** — antt accepts a rule whose needs nobody can meet. `frame/specs/Claims` states for the two programs by time that `refl` answers all needs; what the tables declare is
  a premise there, and PlanTest shows that without it both plans stay as they are written.
- **An order that a normal form gives holds only until the next phase puts a condition in** — `normal` orders the conditions of the text, then
  `known-under` hands those that an offer has passed to the group of its part, last known first: Q2 had `dom part ≫ dom supplier` in the filter and
  `dom supplier ≫ dom part` in the group. Equal sets were two terms, so the rows left were made twice (4.7 ms; 3.4 ms with one order, scale 1, 8
  threads). `one-order`, the last phase, lets two neighbours change places by the same `earlier`; the brackets stay. After `known-under` it was too
  early: `heads` puts one more in for Q19. It changes the terms of Q2, Q3, Q7, Q8, Q10, Q19, Q20 and Q21, and no line of `Passes`
  but the place of Q8's two passes over orders.
- **A rule that calls another needs no entry beside it** — `fold-rule` asks `one-fold` itself. Without `one-fold`'s own entry in `rules` no plan of the 22
  and no example changed.
- **One bracketing is made in one place, before the cut, whatever the rules before it wrote** — Q11's total stood as `((u ≫ G) ≫ 𝟙) ≫ fold`: the cut
  kept the groups as a table of sets and copied 31,680 offers to each of 29,818 parts. `u ≫ (G ≫ fold)` makes the total once. A repair in the rule
  that wrote the brackets leaves the next rule to do it again. `regroup` now lists the factors, drops `𝟙`, groups what one kernel takes and writes
  every plan in that form, so the kernels' matchers read one form. `tpch/brackets` turns every bracket of the 22 plans and gets the same term.
- **`𝟙` at the front of a chain is not nothing** — `𝟙 ≫ k` has `k`'s images but lists no pairs, since nobody lists all of a type. `k ≫ 𝟙` is `k` for
  both, as what a term lists are pairs (`codecol/specs/Unit.antt`). So `opened` keeps a front `𝟙` and drops the others.
- **Bracket a typed chain by a tree that its untyped shadow gives** — groups found by matching typed terms need an equation of types at each step.
  `regroup` computes a `Tree` from the erased factors, and `take-is` proves for any tree that the term stays the same, so a new group is a new
  clause and no new proof.
- **A function on plans treats a table and its number alike** — a plan stands once with its tables (`raw.tab v`) and once with numbers for
  them (`raw.asof … (raw.tab nil)`), and the crate's proof compares the two by `refl`. `sticks` asked for `raw.tab` only, so `T ≫ π₁` was one
  group with the table and two with the number, and Q18's proof failed after a build. `Marks (…) = refl` with variables for the tables, asked
  of antt alone, shows the same in two seconds: 18 of 19 plans failed so. `tpch/brackets/specs/Marks.antt` asks it of all 22 plans, so check
  that crate before the proof of a query. `stored` answers for both.
- **antt mounts every crate, bazel only the dependencies** — a test in `tpch/specs` that reads `codecol` was green in antt and unknown to the
  build. It has a crate of its own (`rel_tied` with `deps`), so that a change of a kernel doesn't check all plans again.
- **Time the query that a change is for before the commit** — every bracket test was green while Q11 still stopped: its total is
  `⊤ ≫ (Λ G ≫ elems ≫ fold)`, with no condition before `Λ G`, and the rule took only gatherings that begin with one.
- **Ask what a plan does of its pieces, not of its term** — Q15 and Q18 had more passes over `lines` in their pieces than in their terms:
  rows that are kept and then read for each sum are a pass each. Q14 did too, until `Masked` made both its sums in one. `codecol/specs/Passes.antt` reads the list that
  `tools/compile.sh` writes out, so a test and a run speak of the same pieces.
- **Number the tables before a cut is compared, and put their values in last** — with a table as a variable, `eqb` on two pieces is stuck and no
  piece equals another. `mark k` is a value, so the cut runs through, and `steps-of-plan` puts the tables in where the text is printed.
- **A mark of a part is taken from the term that is cut** — `ready` moves conditions side by side, so Q20's sum on the planner's term isn't a part of
  what `pieces` cuts, while those of Q1 and Q18 are. The ways are therefore a function of the planner (`Plan/Ways.antt`) that is applied to
  the term after `ready`: a list that was made before would name parts that aren't there.
- **A question has no contract, a way has one** — `Rises`, `Pays` or `Repeats` only choose, and each way states the same sums. So a tree of
  questions needs no law of its own, and a kernel that chose inside itself had its proof mixed with the prices.
- **A question that can't be answered says no** — a sample that names no keys tells nothing of their order, and Q1 read it as "rises": 12.6 ms of
  runs before the cells that it was sure of. Each question says what it knows, and the plan's order holds the attempts.
- **A piece that keeps a form answers every question from it** — of the methods of a kept `Listing` only `met` ran the relation itself, so Q20
  searched the parts' names twice. When a piece seems to run twice, look for the method that goes past its cell before inventing a word
  for the plan.
- **A test of a plan is cut with the ways that the compiler gets** — the list of passes was read with `known`, so it said `Chained` for every sum and
  not by which tree. `passes-of` takes the plan's `ways` as `compile.sh` does, and needs no second list of folds beside it.
- **What several ways read is made once, before the first question** — sample, runs and hashes of Q9's sum each made the chain with its look-ups anew
  (18.1 ms; 13.3 with one chain; Q8 9.6 -> 6.0). A way takes the chain as an argument, so a further attempt costs its own pass and no more.
- **A way that is handed a chain promises for any rows that the chain was made for** — `Chain-of … ks us` stands left of the arrow in `ensures`, with `ks` and `us`
  bound there, so no way takes the grid as an argument only for its proof, and the proofs of cells and runs kept their bodies. The rows
  written down are one more such chain, and the way behind `Written` needs no proof of its own.
- **A kernel that leaves `Known` also leaves `Passed`** — `boxing` had moved to the planner's file, so `lean` no longer kept the tests of `dom r ≫ Λ …`,
  the two `r` differed and Q7 lost the kernel: 10.8 -> 22.7 ms with the same rows. The generated text shows it: count each kernel's name.
- **A price needs the rows that ask, not the rows of the table** — a table of the answers for 1.5 M orders was made for 2,603 lines of 6,001,215: Q8 took
  20.2 ms on one thread, and 9.6 with the number that the tests leave. At 8 threads the wrong price chose the same: time one thread as well.
- **A choice between two calls with one contract is made before the call** — `keyed` called `planned` or `grouped` in two arms, and each fact of
  the result needed a split in three proofs. With the way chosen first there is one call, one step, and the old proofs hold under its name.
- **What is proved of a listed table is said of the table** — `met_in` promises for any pairs that its column lists. The converse adds in one line
  that these are its own, and a kept piece the same, so the six goals were moved and not doubled.
- **A test that one kernel can't take as a set must say so, and be mended for every nesting** — `Mask::marked` compared two columns only where the
  comparison stood on top. Q21's wanted orders had it below two look-ups, so `among` answered None without a line, and the listing wrote 2,901,744
  rows before it asked for the 75,871 orders: the pass, which orders its tests by `turns.rt`, never saw that one. Now each nesting is taken, the comparison last
  at the rows that the others leave: 222.6 → 163.3 ms at scale 10 on 8 threads, 622 → 586 on one; scale 1: 22.9 → 20.2 and 63.5 → 60.6.
- **A number about a whole column is found at the first ask and stands with the column** — `grade::around` went over the metadata of every block each
  time: Q7 asked it 710 times of 30 columns, 544 times of one, 34 us each at scale 10, on one thread. Now a stored column has a `KeyedOnce` for
  its range, whose key is the column, so the contract of `around` is as before and no caller changed; a computed column works its own out from its
  leaves. Q7 at scale 10 on 8 threads 75.5 → 48.5 ms, Q9 82.1 → 74.3, Q8 29.3 → 25.8; scale 1: 9.6 → 7.0, 10.9 → 10.2, 5.2 → 4.2. Ask
  `around` for the range of a column, and never go over the blocks for it yourself.
- **Count the calls of a function that a profile names, before you make it faster** — 34 us a call looked cheap; the 710 calls were the cost.
- **A told report's own counts cost time** — `left 2901744` of a chain makes the set to count it, seven times in Q21, 45 ms that no product
  spends. A line that stands behind later ones by its time was counted so; take the shares of such a query from `perf` on the plain draft.
- **A price of a plan names each count that it has not** — `codecol/specs/Price.antt` prices the list of `Passes` with counts that the test
  gives, and `against` answers `unknown [rows-of "orders" []]` where one is missing: a default would order two plans by a made up number.
- **Before a kernel's name stands for a number of rows, find the line that counts them** — the price said that `Chained` looks up an order for
  all 6,001,215 lines of Q8. The kernel looks up only for the 2,603 lines left; `maker.rt` chose a table of all orders because it was told the
  number of all lines. With that number put right in the kernel, a price by the name would have stayed wrong and still have proved.
- **A mask that is kept is no pass where a fold goes over its table** — Q12's urgent lines are kept, and told says 42 us: the sum asks the mask at
  the rows it leaves. The rows that are not urgent took 4,287 us, since `outside` goes over all rows to turn a mask round. `Passes` lists that as a pass now.
- **Not each complement is a pass** — with every `Diff _ (Dom _)` listed as one, Q16, Q21 and Q22 had 6 more, and their told reports had none: a
  condition of that form is asked at the rows left. Only the arm of a `Masked` is turned round for all rows. Run the told build on each query
  whose list changes, not on the one that the rule was made for.
- **A block has two prices: one where a key asks for it, one where a pass comes to it** — `unpack`, 1700, was measured on scattered blocks and stood for
  the columns of every fold, so Q14 cost 16.8 ms against 3.1 and Q6 10.3 against 2.7. `cost.rt` had the other price already, `READ` and `ALONE`:
  3.4 and 4.1 ms. Before a unit is used for a second step, read how it was measured.
- **A condition is priced by the columns that it reads, not by its tables** — Q12 compares four columns of lines and was priced for one compare. `Pass.tests`
  has the numbers of the columns, so a mask doesn't pay again for one that the asking pass has read: 13.6 ms against 15.0.
- **A price is held against a run with the asm in it** — without it one thread took 49.4 ms for Q12 and 116 for Q1, with it 15.0 and 4.5, so the
  first prices were judged by the compiler's own loops. `time.sh threads=1 draft=FILE` puts it in. The same goes for the shares in a told report.
- **A cost formula stands once, in `relcol/specs/Cost.antt`, with the machine's largest number taken at every step** — `m ⊕ n = min (m + n) largest`, `⊛` alike. Cut off
  only at the end, the formula isn't the code's: after a sum that was cut off, a division by 5 gives less than the same division without the cut. With `⊕` and `⊛` the
  contracts of `over`, `climbed`, `unpacked` and `turned` need no lemma and no proof by hand, and a formula with 9 for 8 is refused.
  What the machine gives is an argument of the formula, so a function that read `last()` inside gets it from its caller: `put`, `row`, `added`.
- **A guard's failure must say what grew, and antt's error can't** — two types that need a plan print as "more than 200000 steps". So `nowN` is a value beside the
  claim `priceN`, and `antt nf PlanTest.antt now12` prints `grew "Q12" 38398783 70914712` with the pass. One claim for all 22 plans met antt's step
  limit of 50 M; one for each query takes the file 3 s.
- **With sorts, cells, sets and patterns counted, 20 of the 21 plans that have a price are within 2 of the measured time** (one thread, scale 1; the price is derived,
  the times measured). Q15 is at 0.44, cause not found; the units aren't tuned to it. Before, Q18 was 15.8 ms against 1.6 and Q1 12.6 against 4.5: a row added to one of
  few cells, or in a run, takes 4 cycles and not 8, and a block that a least sum refuses is never unpacked. `cost.rt` has no such lower cost of few cells: its `row` says 8
  there, and `summed` 1 for rows that rise. Q2 has no price, as it lacks how often its least price is found again.
- **A price says when it rests on an estimate** — `about n` instead of `cycles n` where a count is derived, and `against` then answers `close` for a gap below 2. It takes
  out the parts that both plans have first, or an estimate that both share would blur each pair.
- **A total function has no pairs to keep** — Q16's count `Λ R ≫ elems ≫ count` stands in two pieces and is made for each. `Kept.antt` can't
  share it: it answers 0 for each key that `R` lacks, so no list has all its pairs. `Total` makes it in one pass: the pass has the keys of `R`,
  and every other value gets the fold of no image. Look at what the term gives for a key without a row before you search the cut for a gap.
- **A total over a literal key gets no pass by key** — all rows are the images of the one value, and `Total` in front of them took Q17 from 28 to 57 ms.
- **A shape whose path misses says nothing** — a wrong path in `Known.antt` gives `Lit NoType nil` and no error there; the build refuses it later, far from the
  cause. After a new shape, look for `NoType` in the text that `:NAME.source` writes.
- **A sum of ones can count a set** — `weighed` says that the ones of any n rows come to n (`Tallies`), so a pass by key over the distinct images needs no kernel
  of its own: `relcol::distinct` counts them, and `Chained` takes the count as the sum. The kernel for one shape of one frame program went.
- **A number that both Rattle and AnTT read stands in AnTT, and its crate is written from there** — `units/specs` holds the units that a plan's
  price needs, `rel_numbers` writes `units::UNPACK` and the like, and `relcol/src/cost.rt` uses them. The other way round, a Rattle constant
  is known to AnTT only inside a build, so `PlanTest` could no longer be checked by antt alone.
- **Time the second plan by hand before a mechanism that chooses between two** — Price put Q8 with its orders looked up for the lines left at 35.9 M cycles
  against 58.3 M with all orders tested first. One thread at scale 1 took 8.6 ms for both. A price that is within 2 of the time can't rank plans that lie within 2.
- **A chain of steps stops where no row of the block is left** — `flow::worked` left the rows in place where 8 or fewer came in, and so ran every step for them,
  also when all were gone. With Q8's orders looked up for the lines left, 7.5 rows a block pass the parts, and 2,757 of the 5,857 blocks have none in the end:
  8.98 ms with all steps, 7.60 with the stop (one thread, scale 1). Q8 as planned today, Q12, Q14, Q17 and Q19 took as long as before.
- **`answered` is only for a kernel that knows a term by its tests** — the fold of Q16's count was one of its terms, so `lean` left it as written, its rows got
  another name than those of the sort list, and offers was read twice: 16.8 ms instead of 10.8 (one thread, scale 1). Price had it right, 24 M cycles more.
  After a new shape, compare the passes in `PlanTest` before the times, and time on one thread too: 8 threads at scale 10 hid it.
- **A before and after are two builds of one base** — Q16, Q17 and Q19 were timed against another branch's draft, and the gain of Q17 and Q19 wasn't there.
- **A look-up is priced at the rows that ask it, not at those of the pass that stands next in the list** — Q8 with its orders looked up for the lines left was
  priced 0.002 M cycles for that look-up, for one row of `words`. Measured: 6.34 M. `Pass.asker` now says who asks and which conditions stand before: 43,693 lines
  of the wanted parts, 6.12 M. The same holds for a set: the second one is asked for the rows that the first leaves, 14.0 M for both of Q8 and not 29.9
  (measured 18.9), and what goes into a set are the rows left, not all rows. All 21 plans that have a price are within 2 of the time (0.51 to 1.92, one
  thread, scale 1; the price derived, the times measured once).
- **Where the run takes the cheaper of two ways, the price takes the lesser of the two costs** — Q16's look-ups in parts were priced 84.3 of 131 M cycles, 24.3 ms
  for a query of 10.8. The told report has "ran a set: 31826, 262144, 1": the run tests all parts and asks the 800,000 offers by a set. With `cost.put` and
  `cost.sieved` the parts are 2.6 M and the query 9.1 ms, or 11.9 with its count by key priced twice, as it runs.
- **Run a draft query once and look at its rows before timing it, and check that the copy of a build succeeded** — copies of Q8 on `part.size` answered no row,
  since the draft's tables name only the columns that Q8 reads, and took 1.0 to 2.7 ms. The mended builds were then copied over read-only files, which failed unseen.
- **A chain pays for each block that it comes to** — 730 cycles before it reads a column, and 120 for each column at a row or two: `units.enter`, from chains of
  1, 2, 4 and 8 columns with one row left in each block of the lines at scale 1.
- **A hand-in quotes the told line of the new pass, not the plan** — the plan of Q16 listed the count of suppliers as one pass, and the hand-in said so. The told report
  of 8 threads at scale 10 had no line `images`: `Total` turned the pass down, as 27,840 keys asked for are fewer than one in 16 of 1,186,602 rows, and counted key by key.
- **How many keys are asked for says nothing without the rows of a key** — these 27,840 keys are all that the list has, so all its rows are read either way. `Total` now
  compares two prices, `cost::at_once`: one pass and a look-up of each key, against the rows of the keys asked for sought and sorted. The keys come from a sample of the list,
  29,657 by it. Told: `ran images: rows, and keys with the count of their distinct values: 1186602, 27840`. Q16, scale 10, drafts with their asm in turn, load 18:
  76.9 and 69.6 ms to 60.4 and 51.1 on 8 threads, 152 to 123 on one.
- **An estimate that falls back in silence decides wrongly** — the first try matched only a grid whose mask stands by itself. The list was chained to its suppliers, so the
  keys were taken for as many as the rows, and the pass was turned down again. The report now says how many keys were reckoned with.
- **A law of a row of conditions must not ask that two of them stand beside each other** — conditions commute, so a rule that looks only at neighbours depends
  on the order in which the query's other conditions happen to be sorted. `together-rule` joined the dates and the customer of an order in one of Q8's two sums
  and not in the other, where the supplier stood between them, as soon as the parts were asked for a size and not for a type: two sums of unlike rows, and lines
  and orders read again. `size within 1 and 2` took 49.0 ms, and takes 9.0 now that the partner is sought in the whole row (`partner`, `commute`); 1 to 25
  took 142.4 and takes 13.4; Q8 itself 9.3 and 6.4 (one thread, scale 1, in memory, least of 20). `PlanTest` holds the plan of an equality, a range, a list and
  a not-equal against Q8's.
- **A cell that is filled may still not be used** — `share` took a row's images from the kept table only where every row asked had some. Of 200,000 parts
  29,818 have offers left, so a trial plan of Q11 filled the cell, found parts without a sum and summed the offers again: 2.80 ms instead of 1.46. No
  pass list said so, the told report did. Where the relation is `Meant` (relcol/specs/Lookup.antt), a row without a pair has no image: `share` is told.
- **A generated proof counts what the generated code names, so a changed call needs its proof counted again** — `share_chain` takes the piece twice,
  as rows and as `Whole`. Only a `Listing` had its premises twice, so Q9 and Q10 ran and passed every check but the proved build. The drop of the
  `Whole` was answered for five methods by name, and Q1's `chain` wasn't one of them. A draft that runs isn't proved: before a hand-in, prove each
  program that got the changed call, `cols` with Q1 and Q3 too.
- **Count a piece that isn't kept once for each time it is asked** — `Passes` joined all who ask one into one pass, and that plan cost 9.7 M cycles
  by the list and 27.1 M with every asking counted, against 12.2 M of today's plan. Of the 22 only Q16's price changed, by 15.1 M: its count by key
  was priced once, and the told report has it twice (5.6 and 5.2 ms, one thread, scale 1).
- **A table's "or `d`" speaks for the rows whose key it has, not for those that a mask keeps** — a draft made one step of `Side::Else` over a look-up
  for any mask, and an answer for a row that the mask dropped for another reason would have been the table's value and not `d`. No test saw it, the proof did (relcol_tests/src/elses_tests.rt sees it now):
  `Asked::elses` makes the step only where the mask is all rows with a key found (`Mask::Finding` over `Kept::All`). A premise about all rows of a pass
  went into a call of its own before `side`, so `side`'s contract, which speaks of whatever rows arrive, stayed as it was.
- **A number that is right only under a condition carries the condition in its type** — a sum over a look-up is right where no row went without
  a partner. `Weights::made` had returned the column, and two of its callers would have had to look at the count beside it. It returns an `Option` now,
  and the contract speaks only of `Some`: a caller that forgets the count doesn't compile. Q9, scale 10, in memory, least of 12 on 8 threads:
  79.6 ms to 50.6; one thread, least of 6: 447 to 266. Told: `ran weighed: rows, and look-ups that count those that they don't find: 59986052, 1`.
- **What a sort's key carries is read from the key** — Q16 sorts by the count of suppliers and shows it, and the row worked it out again from the thing: its plan
  ended `⟨ π₂ │ π₁ ≫ T ⟩` behind a list by `T`, and the told report had the count twice. `row-rule` (`Plan/Own.antt`) reads such a column there, turned back
  where the sort falls. Drafts with their asm kernels, scale 1, in memory, least of 3 in turn: Q16 10.44 to 7.49 ms on one thread, 7.93 to 5.63 on 8. The plans of
  Q2, 3, 5, 10, 11, 13, 20 and 21 change too, and none of their times by more than 7 %.
- **One search finds a column in a key** — `Carried` had its own (`reads-itself`, `reads-first`, `reads-second`) beside `in-key` of `Plan/Least.antt`, and the new rule
  would have been a third. `part-in` now answers all of them, so each finds a column that stands turned round in the key as well.
- **Tried, no gain: a fold that says that its rows are the whole list** — with `whole` in `Reads`, `shared` would keep what `cost::fans` turns down. 20 queries at scale 1,
  on 1 and 8 threads, didn't move: Q9's sum was kept already, and `fans` turned down no other shared fold whose run makes the whole list anyway.
- **Check the function that makes a test's cases by one case made by hand** — `turned-round` (tpch/specs/Wordings.antt) left the rows inside a `sort` as they
  were, since `Rules.inner` doesn't go into `sortedBy`. All tests of the plan passed all the same. Only `turns-round`, which holds its term for Q3 against
  Q3 with its filters reversed by hand, showed it.
- **Ask a query in another form before trusting its plan** — Q9 with parts of size 1 to 5 instead of a pattern in the name goes over lines 5 times more: priced
  282 M cycles against 149 M at the same, estimated, count of rows left. A size in a list of two has Q9's plan. The order of the filters changed nothing in Q3.
- **A plan holds for the wording that it was made for until other wordings are asked** — the 18 queries with two filters or more keep their planned term when the
  filters are reversed or moved on by one. With one condition in another form, 24 of 72 forms go over lines, orders or offers in other passes. Q5 with regions "ASIA" or "EUROPE" makes
  2 more passes over lines: its nation is the meet of the supplier's and the customer's, and only an equality is taken to one side of a meet. Asked of the
  supplier's nation alone, the same list has the user's plan.
- **A "not" is one more form of a condition, not a rule of its own** — Q3 without the segment "BUILDING" went over lines and orders in other passes, as the rule
  that joins two conditions behind one key knew no "not". `dom (F ≫ C) ≫ (𝟙 - dom (F ≫ D)) = dom (F ≫ C ≫ (𝟙 - dom D))` for an `F` with one end is now the
  same law with a flag (`asked-once` in Plan/Together.antt). It writes the "not" as `only (𝟙 - …)`, so every rule that reads a condition reads it. Q16's three
  conditions on a part became one: 63.6 M cycles by the price, 64.2 M before; no other plan of the 22 changed. The first version had clauses for "or" and rows too:
  left out one at a time they changed no form, and 32 lines for a "not" without a partner mended Q20's only, so both went.
- **`not (F ≫ D)` isn't `F ≫ not D`** — the first keeps an offer whose supplier isn't there. Q2 and Q21 have a list that reads nothing of the supplier, so there the
  two are other queries, and only the second has the user's passes. No law makes them one while the schema doesn't say that a stored key always leads somewhere.
- **A condition at the end of a way is asked where the way before it starts, whatever its form** — Q5 with the regions "ASIA" or "EUROPE" as a list took 2 more passes
  over lines, as the list was asked behind the meet of the supplier's and the customer's nation, and the equality of the supplier's nation alone. The normal form
  stepped past a constant only, and an equality happened to end in one. `dom (R ≫ T) = dom (R ≫ dom T)` makes any step to the one point a condition, and the
  law of the meet that was there takes it to one side. No other plan of the 22 changed.
- **A thing that passed a condition is the same thing, so its key says as much, whatever form the condition has** — Q9 with parts of size 1 to 5 cost 282 M cycles by
  the price against 149 M for the pattern: `in-key` stepped past one `dom` before a key, and a range is a row of two. It asks `Keeps.condition` now, as the
  other rules do, and Q9 with a range or a "not" has the user's passes.
- **A hand-in that touches `Plan/` or `Priced.antt` checks three tests by antt alone** — `tpch/brackets/specs/PlanTest.antt`, `tpch/brackets/specs/WordingTest.antt`
  and `frame/specs/PlanTest.antt`; the last holds our only plans of queries outside the 22. f4ac1362 gave `Pass` the field `tests`, and 7 of its 10 tests
  were refused from then on with nobody noticing, as only the first test got `bare`, which leaves out what the price alone counts. The planned terms of the
  6 frame programs were the same to the letter from ca85f8f2, where all 10 passed, to here.
- **What a rule writes for "the other rows" is a "not" of its step's condition, and that may be a "not" itself** — Q12's second sum counts the lines that are not
  urgent, and its fold stood as `(𝟙 - (𝟙 - C)) ≫ 0`: a pass of its own that was made anew. `𝟙 - (𝟙 - p) = p` holds here only where `p` holds or doesn't, so the
  rule asks the tables `p ⊔ (𝟙 - p) = 𝟙`, as `others-rule` did already. The pass is a loop that is kept now, and Q12 with an equality, a range or a "not" has it too.
- **A changed condition is changed wherever the query says it, or the test asks another question** — Q12 asks `c` in one sum and `not c` in the other. With one of them
  changed there are three conditions, and three forms stood on the list of failures for that. An order without lines passes the "not" of Q18, so that form left the
  list too.
- **Whether a piece drops rows is asked of its term, not of what stands before the first name in a list of its parts** — `ship < date` is `dom (⟨ship │ date⟩ ≫ <)`,
  and `drops` took the pair inside the condition for a pair of images, so Q1's rows had the mark `whole`, while `ship = date` hadn't. `share` lists the
  pairs only of what is whole. The four other forms of Q1's filter have the query's passes now; the mark changed in Q1 and in Q19, in no other of the 22.
- **Tried, not kept: Q11's other forms by a second walk or by brackets put right before the walk** — a condition of two parts comes to `known-under` as
  `(dom a ≫ dom b) ≫ T` and leaves it as `dom a ≫ (dom b ≫ T)`, so the first walk doesn't find that a group is known to have rows. To put the brackets right
  before the walk mends Q11's range and "not", but Q2 then asks the condition on its parts twice in a row, and has two passes more over offers. A second walk
  changes Q2, Q18 and Q21, and the last two no longer hold their price. To compare the texts without their brackets in `told` and `kept-way` changed no plan.
- **A choice, a default and a step on an answer have their words in std, and a last clause covers all the cases that say the same** — `choose`, `pick` and `one-of` in
  Normal.antt were `cond` at three types, nine functions only passed `none` on, which is `opt.map`, and `leads-on`'s ways were listed one by one where the proof
  asks only that one isn't `here`. `has-either` was a second walk through a term beside `any-in`, which had missed the parts of a fold, and Together had its own
  copy of `over`. 137 lines went out of `Plan/`; the plans of the 22 are the same to the letter, by `antt nf --whole` before and after.
- **`ulimit -v` counts the addresses that a program reserves, not the memory that it uses** — WordingTest.antt stopped at 14 GB of them and got 22, and was said to need
  22 GB of memory. On one thread without that limit it takes 1.9 GB at its peak and 58 s: `antt check -j 1 --process-memory 8GiB FILE`, where the second
  option bounds what is really used.
- **An answer with the facts it needs is `Judged`, whatever it says** — `Starts`, `Follows`, `Implied` and `Within` were each a record of `needs` and `holds`, with
  `opt.map` over both fields at each use, because `Judged` took only a proposition of the lowest level and a law between arrows is one level up.
  `Judged`, `sure` and `from-one` now take any level, and the four are gone: ask first whether the general record only lacks a level.
- **Price a rule at two ends before you make a choice at run time of it, and look at the passes before you believe a factor** — with one rule left out at a time, only
  `settled` is dearer at one end and cheaper at the other, by more than 2 (`doc/choice-of-plan.md`). Factors as large came from the price: Q18 "loses" 5 by
  `own-table` where nearly all orders are left, as the sort is counted in one plan and not in the other, and a `Grouped` is priced as a sort where its kernel takes cells.
- **A look-up from one row to many is priced by the rows that it finds, and a price below half gets one draft before a mechanism** — Q4 with its lines looked up was
  priced at 14.2 M cycles against 52.1 for the set of the late lines. The price had one search for each of the 57,218 orders and nothing for the commit and receipt
  days of the 228,918 lines found: `Asker.columns` was 0, because it looked only for a table that no condition had named yet, and both conditions name orders. It is
  24.3 M now. The clock gave no gain: 75 ms for both on one thread, 23.2 against 37.0 on eight (scale 10, in memory, unproved with asm), so no choice at run time was built.
- **Ask what a zero in a price means before you correct the factor beside it** — "one line for each order" was how the fault looked, but `landed` was multiplied by 0
  columns. The key alone had also counted as a condition: Q10's customers, which no condition reads, were priced as a set of all customers.
- **`When` never comes back from the way that it chose, so each way has to answer for all rows it can be given** — when the choice moved from `grouped` into a tree, a full thread hash (524,288 cells, 1,049,586
  keys) no longer went on to parts of the keys. `Otherwise` put a second way behind it at first; now `Strewn` goes on by parts itself, and `Otherwise` is gone. Nobody ran `//relcol_tests`, which showed the
  fault: a hand-in that touches `relcol` or `Plan/Ways.antt` builds and runs `//relcol_tests:relcol_test` beside `//relcol`, `//codecol` and `//tpch/brackets:tpch_brackets`.
- **Equal prices don't say that a rule is needless** — with `ties-rule` left out, no price record of the 22 changes, as Price doesn't see which rows a later sort column
  is looked up for. Two texts change, Q3 and Q21. Q3, scale 10, in memory: 14.2 to 86.1 ms on 8 threads, 51.8 to 166.5 on one; at scale 1 4.83 to 5.34 on one. Told, one
  run: the orders and customers of all 114,003 groups are looked up without the rule, those of 10 with it. Q21 doesn't move. The rule
  stays, also since 10 keys in no order are looked up without a table (`climbing`): 18.1 ms without it, 13.6 with it.
- **Marking an "or" of conditions as one condition made Q19 slower** — `either-rule` put `only` round the "or" of the parts, which a set by key answers as it stands. Without it, main's draft
  against the new one, in memory, least of 3: 3.14 to 2.70 ms on one thread at scale 1; at scale 10 13.5 to 9.7 on 8 threads and 32.3 to 28.7 on one. The rule is gone.
- **Ask the mark whether a factor is a condition before it is matched** — `divide` went into a key's own column, a table and so a variable in the proof: Q21's plan printed well on marks
  and `p21-means` was stuck. `unmet` gave `[]`; the normal form of `(planned query21 t keys).needs` named `divide`. `conditions` on the mark comes first now.
- **A choice may ask more than the kernel needs: read the kernel's contract before you write another one** — `climbing` in maker.rt took a climb only for keys that rise, and
  made a table of all 15,000,000 orders for the 10 that Q3 without `ties-rule` asks for. `Near::climb` is right for keys in any order; those that don't rise only read a block each.
  With that price Q3 without the rule went from 83 to 18.1 ms on 8 threads and from 168 to 59.9 on one (scale 10, in memory); no kernel was added.
- **A guess that multiplies two shares pays only where being wrong is cheap** — the first price of this climb used the guess of `asking`, 1,672 rows for Q7, where 117,014 ask, as two
  look-ups ask the same of a nation: 190 to 212 ms on one thread. So a block for each key has to cost less than the table for the most rows that may ask, which
  only the tests of their own columns limit: 189 again.
- **"But not those" reads its rows twice, so they are chosen before both sides** — Q7 keeps the pairs of nations that differ. The test for the equal ones and the pass
  behind it each asked all lines for the date and both nations: 83 and 87 ms of 208 on one thread. `outside::once` marks them first: 204, 213, 204, 208 to 174, 182, 171, 179 ms
  (scale 10, in memory). Marking every shared piece was wrong: Q12 went from 143 to 155, since the second reader in its text is the way of a fold that isn't taken.
- **A condition goes into a group by more than one rule, so taking one out measures nothing** — a trial let the look-up in a group choose its rows by the keys it is asked, and Under
  no longer sent them (`sent known K`). Q21 went from 416 and 400 to 446 and 493 ms on one thread, Q17 from 102 and 95 to 108 and 124. The told report shows why: `sets O rm K` in the
  same branch still put the keys in, as `dom W142`, a second list of the lines left (107 ms told). Read the plan's text for the condition before you time such a trial.
- **The complement of comparisons is one more comparison, so "but not those" needs no pass of its own** — Q7 drops the pairs of equal nations. That a row passes `a = b` is a
  number, 1 or 0 (`Rule::Lower`, `Rule::Unless`), so "it doesn't" is `that number < 1`, a test like any other. `Grid::unless` adds it to the tests of the pass that comes behind,
  where `outside` ran a pass that looked up both nations of each row and the fold looked them up again: 57 to 74 ms before, 34 to 38 after (scale 10, 8 threads, in memory), and
  185, 160, 184, 176 to 107, 109, 108, 108 on one thread. Rows are marked first only where the second side asks something else, as a look-up that may fail.
- **Let the cut say what each piece is asked for, and read the price from that list** — Price.antt found the passes out of the pieces a second time and gave Q3's look-up of the 10 orders
  that are left the price of 30,519 keys: 3,009,323 cycles, where the kernel tells 17,170. `Step` now has a `Task`: the rows for which others ask the piece, and its own steps on them.
  compile.sh and Priced.antt read the same list. Q3's crate stays the same to the byte, and 7 of its steps, in 6 pieces, turn out to have no formula: arithmetic for each row, the first 10 of a sort, and a set of strewn keys.
- **The set of a condition is asked for whole blocks** — Q3's lines are asked for a set of orders by all 6,001,215 rows, though a comparison of dates leaves 3,241,776:
  the told price of the set has 2 cycles for each of all rows. A price by the rows left was 5.5 M cycles too low.
- **Hold each piece's price against its time before the price chooses anything** — Q3's whole price was 1.3 times its time, which looked good, but two of its pieces were 2.5 times too dear:
  the look at a set that is made packed for keys that lie close, and dates of 12 bits, for which the unit `compare` was never measured. The table is in doc/choice-of-plan.md.
- **A profile of a build with grafted asm names the wrong functions** — `perf report` gave the time of a grafted kernel to the dead body it lay over. Bin the addresses by the graft's own map.
- **A unit of a block's test needs the width of its numbers** — `compare` was 500 cycles for every column, where 1 bit takes 83 and 26 bits 355, and a set was priced 2 cycles a row
  where a block of 11 bits or fewer takes 240 in all. By width the price of Q3 is 0.98 times its time, and it was 1.3. The kernels read the width too: of a whole column by where its first and last block stand.
- **What a kernel asks for each block must cost nothing** — the mean width of a column, worked out anew at each block for the order of the tests, took 5 % of Q3 (47.6 to 49.9 ms, scale 10, one thread).
  The block's own width stands in the metadata that is read there anyway.
- **A set that doesn't begin where a block does is moved, not refused** — `among` unpacked a block of 11 bits wherever its first key lay inside a word of the set. Two shifts of 32 words put it right: Q3 55.1 to
  49.1 ms, Q10 96.6 to 87.9 (scale 10, one thread, in memory, unproved with asm).
- **Ask what a thing passed by the form that it was left in, not by the one that it was written in** — Q11 with two conditions on the nation (a range, a "not") lost the table of its groups:
  what the first side of a pair said was the planned term, the second side's group was looked up as written, and two conditions stand in other brackets there. `under` now asks for both forms.
- **A constant behind a condition is a step of its own** — `Bounds` gave `only p ≫ ⊤` as one step, so `asking`, which drops a constant at the end of a way, never saw it. With the set of values alone
  Q19 makes 3 passes over the parts fewer, 458,640 cycles by the price. A condition that ends a way has to be asked behind the way, as a step to one is, or
  Q5 by a range goes from the lines to the region twice.
- **Two tests of one sum are one test before the plan is split, not after** — `Once` had the law, but as the last rule. By then one bound of Q18's range stood in the table of the sums and the other
  had its own sum. For what a fold makes the same rule now runs among the first.
- **A block can be tested packed wherever its first key lies in the set** — the test of 11-bit keys looked at 32 words of the set from the word of the least key, and a key 2047 above it can lie in
  a 33rd word, so 47 % of the blocks of Q3's lines were unpacked. The 32 words begin at the key's own bit now. Scale 10, in memory, unproved with asm, least of 24, on one thread:
  Q3 55.1 to 49.1 ms, Q5 113.0 to 108.0, Q10 96.6 to 87.9; on 8 threads 18.0 to 17.0, 39.4 to 38.0, 36.0 to 32.7.
- **Equal passes don't mean an equal program: compare the texts of the crates** — two tests of one column, as in every range of dates, became one test when two conditions on a row were joined.
  PlanTest showed Q19 alone, but compile.sh writes 11 of the 22 crates anew: Q4 to Q8, Q10, Q12, Q14, Q15, Q19, Q20. Scale 10, in memory, unproved with asm, on one thread: Q8 72.0 to 62.3 ms,
  Q7 187.4 to 172.7, Q14 31.0 to 29.6, the others within 4 %. On 8 threads Q8 21.9 to 19.7, Q7 66.9 to 64.2. The 3 passes fewer give Q19 nothing that the clock shows: 28.5 to 28.3 and 9.8 to 9.9.
- **A part that others ask too is listed by its own `table`, one that nobody else asks from the grid that was begun (`Listed::KEEPS`)** — `Comp::table` wrote the rows of a grid that it had made for a chain (`standing`), so a shared
  piece never saw them: Q17 chose its 61,385 of 59,986,052 lines twice, 25,356 and 25,735 us in the told report, and now once ("W32 table: left 61385, 27922 us", then "0 us" for the next one who asks). The first mend asked every part
  for its table, and one that keeps nothing made its grid a second time for that. `Dom`, `Conv` and `Columns` read their table off their part's, so they answer as it does: Q17's piece is asked through a `Dom`, and without that line
  the pass was made twice as before. Scale 10, in memory, unproved with asm: 102.2 to 64.7 ms on one thread, 29.1 to 20.4 on 8. A mark on every grid that is shared gave Q17 the same, but Q12 lost 11 % and Q8 5 %, whose rows
  are read once: look first for the caller that throws the rows away, before a price says which of them to mark.
- **Two numbers and a count don't tell that a column is a line** — 2, 1, 3 has the least, the greatest and the count of 1, 2, 3. It takes that the column rises strictly, and then the first and the last row are enough.
- **A constant means the same on either side of a comparison, so `comparing` in Settled treats it the same on both** — "300 < sum" became a column and then a test of its number,
  but "size < 6" a test of the pair `⟨ size │ 6 ⟩`. So `size < 6` and `size > 0` weren't one loop, the pieces weren't `kept`, and Q19 written with "less than" made 3 passes more.
  Two bounds of one column have one shape now. A source that passed a test is left alone: "the first n rows" stays a test of the pair, which the choice of a cut reads.
- **Bring a condition to its shape where it is made, not where it is read** — a bound left as a way to a constant was one test for a date and no test after a look-up: Q5 with "region.id within
  the 2 △ the 3" went to the region twice for each line. Now `Normal` takes
  each bound as a way of two steps, first to the number and then to one, so it is joined with others wherever it stands. As one step `only (x ≫ 6 °)` it left `dom (dom x)`, and Q18 made its sums again.
- **Read a told report by the time that a piece gives as its own, never by the clock beside it, and read all of it** — Q19 asks the parts once for each branch of its "or". I first said that no loop
  goes over them, then that they take 6.3 of 28.0 ms, which was the time of the clock and counts the telling. By their own time they take 2.0 ms: `W53 table: left 781, 636 us`, `W82 table: left 1578,
  680 us`, `W111 table: left 2395, 637 us` (scale 10, one thread, second run). The lines take 23.3 of the 28.0. The query needs the parts once.
- **"But not those" has a price: one test more, where only comparisons are dropped** — `Passes` counted none, so Q7 stood at 57.9 instead of 60.2 million cycles. What another table's rows drop is a mask.
- **A piece's number is no part of what a test expects** — `size < 6` for `6 > size` numbered Q3's 24 pieces anew, and its 24 lines all changed though no work did. The list says tables by name and pieces in order.
- **A lookup's price needs to know whether its keys come in order** — the list of jobs priced every lookup as keys found in turn, which reads each block once. Keys picked from here and there each read a
  block of their own, so a table is often the cheaper way: for Q5's 1,825,042 lines and 100,000 suppliers the kernel told "price of keys found in turn, of a table: 31192314, 11628018" (scale 10, one thread).
  The job now says it, and `found` in Cost.antt takes the lesser of the two ways. The told lookup itself (piece 67) took 3.265 ms, 17.0 million cycles,
  1.46 times its price; the 6.9 ms that stand after the price line read the picked lines' suppliers, which any program must.
- **What a kernel asks again as it was written is no work of the plan** — `Boxed` keeps the general term beside its loop, and `Filled` a constant beside its images. A list of jobs follows the loop and the
  images, and Q4, Q5, Q6, Q10, Q11, Q13 and Q20 have no piece without a formula any more.
- **One count of askings is enough, if a kept piece asks its parts once** — Kept.antt had three. The two that made a difference kept a condition inside a kept condition, such as TPC-H 12's test of
  orders, which no plan's price needs. Without them 9 lists of passes keep less. What was slower then, Q12 by 5 ms, was another fault: `1 - (1 - p)` had left the arms of a "not" in the other order, so
  no kernel took them in one pass and the test ran 4 times. Scale 10, in memory, unproved with asm, 8 threads, least of 3: Q12 33.1 to 19.9 ms.
- **The form as it is written counts as an asking** — a kernel that gives up runs it, and it asks a listing for its pairs and again for their images. Not counting it cost Q5 113 ms for 42 and Q22 33 for 13.
- **What a try has found is kept for the next try** — "but not those" asked a test of a text of all rows, saw that no comparison came of it, and asked it again. Q13 68.9 to 58.9 ms, as above.
- **A shorter proof is taken when the texts of the crates stay the same** — agy shortened 31 files of proofs with rw and laws that stood already. The 19 generated texts didn't change by a letter, so no timing was needed.
- **A fact in the file changes a plan only through a kernel that asks for it: hold the told reports side by side before you read times** — new files (version 13, with blocks' ends trusted and
  "rises") against old ones, scale 10, in memory, unproved with asm: the times of one round differed by up to 1.49, and 40 runs in turn took nearly all of it away (Q18 6.6 and 7.5 ms, medians 8.3 and 8.2, 8 threads).
  The told reports have the same pieces in nearly all queries. Only Q16 tests more groups of blocks by 4 columns in place of 3 (66.5 to 52.7 ms, one thread).
- **A counted column is known without its rows, and so is every lookup by it** — a key that rises strictly over n rows, with last - first = n - 1, is first + i at row i, so the row of key k is k - first:
  one subtraction and one comparison of bounds, no table, no scan. `counting` (relcol/src/nums.rt) is the only place of the law; `filed` asks it once, where a file's column is opened, so every reader has it.
- **A better form can lose where a kernel asks the old one: name the function before you doubt the form** — the counted keys first made three queries slower, and both causes were faults that stood there before.
  `Side::stays` asked the mask whether it holds a lookup that `Mask::has` leaves out because every row finds one, so a difference of two masks was marked over all rows by a pass of its own (Q7).
  `look::tabled` wrote a start for each of 2 M counted keys to answer a few askers (Q2, Q18); the starts of a line are counts of the picked rows, 64 at a time, and no key is read.
  Scale 10, in memory, unproved with asm, one thread, least of 15, before the change and with both mended: Q7 109.7 to 86.6 ms, Q2 18.0 to 15.3, Q18 16.9 to 14.7,
  Q10 93.6 to 71.9, Q5 106.0 to 96.8; Q9 and Q21 the same. An empty difference of two told reports doesn't show an equal path: `outside::once` told nothing of the pass that it makes. It does now.
- **A price that holds for one method may lose the comparison it was measured for** — a table's lookup is 1.46 times dearer than priced where the places found are written down. A unit for that in `told` turned
  Q11 from its table to keys in turn: 22.0 to 43.4 ms (scale 10, one thread, in memory, unproved drafts). It was taken back: the price of keys in turn is too low as well, and one side alone must not be mended.
- **What a piece without a formula asks for is unknown, not nothing** — it asked "no rows", which cost 0, so a plan with an unknown piece got a sum. Its rows are `untold` now and have no price.
- **A lookup's price depends on the rows that are asked, which the told report says** — Q12's list looked all 6 million lines up in the orders, 112 million cycles; the kernel asked 31 thousand
  ("W61 any: asked 310803" at scale 10), for a condition that keeps nothing is asked for the rows that are left. Q5's list missed that the lines' order numbers rise. Prices of 21 queries fell, at most to a third.
- **A view of a plan names every job, also the one it can't place** — the new list of what a plan does left out the jobs it had no word for, and so hid that `commit < receipt` had no job at all: Q4 went
  over the lines in the old list and not in the new one, and its price lacked 2.6 M cycles. Two columns held against each other are a number worked out for each row now. The comparison of the old lists with
  the new, table by table, showed it; the checks had all passed.
- **"A column, then a bound" is the same test as "a bound on a column"** — Q6's discount was priced as read, unpacked and worked out, 4.5 M cycles a bound, since only the second form was known. The fact
  that a test holds a number against given ones stands with the piece now, so its form no longer matters.
- **"Not c" is another query, and may be asked in another order** — the quarter keeps 57 thousand of 1.5 M orders and its "not" the others, so it is asked after what keeps less. A test of wordings claims the
  same plan for equal ones only; of a "not" it claims the same sums.
- **A test that is made weaker hides what it no longer asks** — the test of wordings left out reads and comparisons, and passed. Compared by price again, 43 of 70 forms differed, and three causes were faults of
  the price itself: the rows behind a "not" counted as picked one by one (Q1 with "not": 310 M cycles for 54), the test against a list that the query gives had no job, and a set by the one value of `one` was made
  for each row that asks it, where the run asks it once ("W34 run: asked 1", under 419,974 rows). Q13 fell from 87 to 55 M cycles, Q16 from 52.8 to 50.4, Q22 from 27.4 to 24.6.
- **How often a table is gone through is counted by who asks, not by what is named** — a condition's rows that three pieces ask for are gone through three times. Q15's list said "lines once"; its told report has
  "ran a set: 2265714" four times, the set of one quarter's suppliers made again for each that asks. A loop is a job of its own now, from the walk that gives the other jobs, and Q15 shows 3.
- **A list that a program is made from holds only what the program needs** — the jobs of a piece stood in the list that `compile.sh` prints, which drops them. When the loops came in, Q1 ran into the
  limit of 50 M steps and nothing compiled, while the plan tests passed: they work out one price natively, the print writes every job out. The jobs stand beside the list now, and one compiled program is a check
  of a change to `codecol/specs`.
- **What the kernel no longer reads costs nothing in the plan either** — `s_suppkey` counts its rows, so its row is the key less one. Such a lookup is a probe for each asker, and its column isn't read: Q2 22.3 to
  16.8 M cycles, Q18 48.3 to 44.5, Q7 64.4 to 58.9. The four wrong prices (Q9, Q11, Q18, Q19) stay as wrong: this wasn't their cause.
- **What still differs between wordings is a fault with a name** — it stands in WordingTest beside the forms.
- **A wrong price is a wrong number of rows, seldom a wrong unit** — four prices of 22 were 6 to 8 times what the query takes, and each part of that stood in the told report as another count. Scale 1 priced,
  scale 10 told, one thread, in memory, M cycles (a time is times 5.2 GHz, a tenth of it for scale 1): Q9 642 to 91 (takes 123), Q11 64 to 7.1 (11), Q18 44.5 to 6.2 (7.6),
  Q19 114 to 17 (at most 15, with what the telling takes). The causes, each a rule for all queries:
  - Values worked out row by row were taken for a table that is made whole once. Q9's offers were looked up for 6 M lines, 350 M cycles; told: "few rows left, worked together: … [58581, 3261613, 3273]". Only a
    list, an order or a sum is made whole. With this Q9 goes over the lines once and not twice, as it does.
  - A sum held against a bound, over rows that rise by its key, passes over the blocks that can't reach the bound (Q18, 28 M cycles for 5.5).
  - Two keys at once had no kind of key, so they were priced as a hash of all offers (Q9, 94 M cycles for 14).
  - A sum opened all its cells, 200,000, where 32,000 rows can open that many at most (Q11, 6.4 M for 1.9).
  - The rows left by all conditions weren't counted in the test, so a step after them was priced for the whole table (Q11's sort 40 M, Q19's lookups 48 M). `about` marks such a price: list the marked jobs first.
- **A row's own number is a place** — a lookup by it needs no table and no hash (Q11: 304,774 rows told, 0.4 ms).
- **Before you call a "not" cheaper, look which side lacks a count** — Q11's and Q21's came out cheaper than their plain forms, because the plain one asked for suppliers by nation, which nobody had counted.
- **Before you write a law for a dearer plan, read in the told report whether the kernel does the dearer thing** — a range was priced as two comparisons, and a law was to make one of them. Q6's told report has three
  tests for five bounds, and a range costs there what a bound costs ([130, 110, 190] a block): `tighter` in grid.rt joins them. So the price was wrong, not the plan: the rows left by a condition name the columns
  that were held against a least or greatest number for it, and a second bound on such a column is free. Q6 20.1 to 15.5 M cycles, and ten wordings became equal without a rule.
- **One comment for five faults is a guess for four of them** — "behind a not the column is read once more" stood at Q2, Q11, Q19, Q20 and Q21. A told draft of Q11 with the "not" shows a real second look: W11 asks
  whether the nation of each of 100,000 suppliers is there, "asked 100000, left 100000", and W27 asks the same column again for the one nation, "left 4049". `together-rule` joins two conditions behind one key, but
  knows "the key leads somewhere" only with a condition of its own. In Q19 the kernel does the same work for both forms, and only the price differs.
- **Eight loads beat a gather, and the guard for them is one comparison** — rows that rise and whose eighth lies in the first one's block are eight loads of 8 bytes, one shift and one mask by lanes:
  `numbers` asks only that before it calls `fetch512::eights`, which proves the other seven itself. Scale 10, one thread, in memory, unproved with asm, least of 5 x 14 in turn, on a machine with
  other work: Q9 203.2 to 190.7 ms, Q10 61.0 to 57.1, Q16 41.6 to 38.0; Q7, Q19 and Q21 the same. Told, Q16: `W62 table: left 1186602` 13979 to 11896 us.
- **A test program holds the Rattle body of an `asm fn`, not its asm** — with it as the donor of a draft the reader seemed slower (Q21 367 to 396 ms). The asm is in a proved program only, as
  `NAME::asm-code`: `//bench/tally:tally_bench` is a small one that builds in seconds beside a proved relcol.
- **A query that asks "is it there, and is it not so" asks once: look for every form in which a rule hides the pair** — a key that leads somewhere is a condition that asks nothing of what it finds, so
  `together-rule` takes it as the partner of a "not" behind the same key (`past-without`, already in Branches.antt). Three later things still kept the forms of Q2, Q11, Q20 and Q21 apart. A left-over `𝟙 ≫` hid
  the condition from the rules after it. `head-rule` put the rows of the table before the "not" while Q21's sum was not yet recognised as its own sort key, so it now runs with `one-order`, after `heads`. And
  `dom T` of a table `T` was priced as a condition that drops rows. That last one had made Q13 too cheap by 0.4 M cycles: its text search runs over all 1,500,000 comments, not over the 1,483,918 orders left.
- **A lemma written out inside an `abbrev` may close it to its users** — in place, `both-whole` needed an `unfolding` line on `in-parts`, and with it `in-parts` no longer unfolds elsewhere: `refl` failed in
  Combos.antt, which no planner test reads. A proof goes in place only inside another proof, and a change of Plan/ is checked over every module of tpch/specs and frame/specs, not only the tests.
- **A count that nobody could take says so, and a guess never stands in for it** — Q16 groups 1,186,602 offers
  by brand, kind and size, which stand behind look-ups. The sample of 0dc13b8b read columns only, so it had no
  row to read and gave 526,336 keys, the product of what the three numbers could be; 27,840 are there. One pass
  over the list was priced 26.8 M cycles against 16.9 and turned down. No later commit touched the sample: `git
  log -S` names none, the key had come to stand behind look-ups in the plan. `occurring` (`relcol/src/pairing.rt`)
  now reads the key of a sampled row by `numbers`, the reader that every `Side` has, only at rows that are left,
  and gives an `Option`: who asks writes down what it reckons with then, and the told report says why nothing was
  counted. Q16 at scale 10, in memory, unproved with asm, least of 3 x 12 in turn: 33.9 to 25.8 ms on 8 threads,
  66.9 to 57.9 on one; Q9 stays (47.1 and 47.9, 231.4 and 229.6).
- **Numbers of a pair are mixed again after the second part** — `G a + b` for a pair, taken again for `(a,
  (b, c))`, is `G (a + b) + c`, so brand 1 of kind 2 was brand 2 of kind 1 and the sample told 1,179 keys instead
  of 27,840. The time didn't show it, the told line did.
- **What is made again and again is asked past its cell** — Q21's set of the 7,309,184 orders with status F stood ten times in the told report ("ran a set: … 7309184"), although the plan names the piece once.
  `met` of a shared piece asked the relation itself and never the grid that the piece keeps, so each asker had new marks. It asks the kept grid now (`share_met`), as `chain` did already: ten sets are two,
  and Q15's 2265714 stands once for four times. A cell in each lookup was built first, proved with 200 lines and thrown away: with the kept grid asked, the report has as many sets without it.
  Scale 10, in memory, unproved with asm, least of 3 x 5 in turn: Q21 392.0 to 305.2 ms on one thread, 126.2 to 106.8 on eight; Q8, Q9, Q17 the same within noise.
- **A quick draft can't show that a rule needs a premise** — the draft let every shared piece answer by its kept pairs, with the right answers in all 22. The proof refused it: a row finds its images in the pairs only where
  the relation is read off a table (`Meant`). The rule is taken for these pieces alone, and Q21 has the same time.
- **Pairs that a reader has listed stand for the tests that made them** — a kept grid whose rows are tested by a lookup ran its tests again for the next reader, although a reader before had written the pairs. `grid` gives the
  written ones then. In Q21 60 M lines are tested once less.
- **A report runs nothing** — the count of rows left was made by the report itself: it ran the tests, filled cells, and so changed what it told of. It prints "some of N" now where no marks are made.
- **Q4 ran without the planner's ways** — its BUILD.bazel alone lacked `ways = "Plan.Ways.ways"`. With it, 74.9 and 75.6 ms on one thread, 23.6 and 24.6 on eight: the same within noise (least of 4 x 5 in turn).
- **Measure a threshold over its whole range before you keep one** — `pull` unpacked a block where more than 16 of its rows were asked. By the eight-row reader a block's rows cost 420, 2030 and 3700 cycles
  for 128, 512 and 1024 of them at 12 bits, and by the unpacked block 1200, 3200 and 5400, so there is no crossing: a packed column goes to the reader always. The unpacking itself is 390 cycles, and the
  loop that then copies row by row costs 5 a row. Queries, scale 10, one thread, in memory, unproved with asm, least of 6 x 10 to 14: Q21 355 to 349 ms, Q3, Q7, Q9, Q10, Q16, Q18 and Q19 the same.
- **State a result by what it is, not by how the first kernel made it, and a cheaper way can give it** — `By-source` said that the groups were first brought together in the order of their first
  rows and then put in order, so a kernel whose cells stand in the order of the keys had no way to meet it. It now says: each key once, rising, of a row that has it (`Each-key`).
  Q13 counts the orders of each customer. The least that it must do is one pass over the kept orders with one cell a customer, and no sort. Now it does that. Scale 10, in memory, unproved with asm,
  least of 3 rounds in turn on a machine with a load of 9: 165.0 to 128.2 ms on one thread, 66.9 to 34.2 on 8; Q4 stays (76.0 and 75.2, 23.0 and 22.0). Told, one thread:
  "ran counted: a cell for each number that a key may take: 15000000, 1499999, 1", 16.1 ms. No other query of the 22 changes its way.
- **A price that counts adds may miss that they wait on each other** — Q13's second grouping counts 1,500,000 rows in 46 cells. The price says 14,490,601 cycles by bytes and 14,491,788 by the
  cheapest other way, but the bytes took 1.36 ms and the other way 0.87: likely rows behind each other add to the same cell, and each add waits for the one before (not profiled). On 8 threads it is 0.5 ms.
- **Whether a law pays by a look-up is a question to the kernel, not to the shape of the schema** — `Under` sent
  nothing on to the rows behind a stored key, "for its rows aren't gone through". That holds for a key that is one
  number, a row's own. An offer is found by its part and its supplier together: the kernel makes a table of all
  offers first, 8,000,000 at scale 10, though a line that asks has a green part already. Now the offers of green
  parts alone go in, 435,128. Q9 at scale 10, in memory, unproved with asm, least of 3 x 12 in turn: 222.3 to
  146.6 ms on one thread, 46.0 to 30.1 on 8. The text of no other query changes.
- **A price that is wrong by 3 may charge the right work to the wrong rows** — `Cost.paired` read the value at the
  rows that ask; the table holds the value, so it is read for each row of the table. Untold profiles of the two
  plans gave the cycles that one more row of the table costs (37), and the formula says 31 now.
- **A "not" is a condition like the one it stands around** — `not (partId ≫ X)` stopped at the lines, so Q9 without the
  green parts made its table of all offers. It isn't `partId ≫ not X`, which also asks that the part exists; but both
  rows have the same key, so from a line without an `X` the way leads to an offer whose key has none: `Under.antt`'s
  `not-left`. Each wording keeps its own meaning, and WordingTest's `other9` has the same work for both.
- **Hold a run against its plan by numbers, never by reading a report** — `bench/draft/ran.sh query=17` runs the told draft at scale 1 and
  `codecol/specs/Ran.antt` compares: Q17's plan makes the set of 204 parts once, the run twice (W104 and W32). The plan's side comes from the
  jobs that give the price, and what no number was held against stands in the result (`jobs-unseen`, `passes-unplaced`, `loops-silent`).
- **A report must not do the work that it counts** — the told report ran the tests that were still due to print "left 6088 of 6001215", so Q17
  seemed to pass over the lines 16 times and to make its set 16 times. The program passes twice. `told::counted` now ends a run whose report does so.
- **A piece in a run is where the work was asked for, not where the plan has it** — kernels put work off, so W104 passes over the lines where the
  plan has the loop in W5. Compare a query's totals by table and by number of keys, and give the pieces of both sides beside them.
- **Counts under numbers are a table by place, for whoever asks the number** — Q13 made a list of the 999,979 counted customers and a table of keys,
  then looked each of 1,500,000 customers up in it. `Chained::placed` keeps the cells: the count of a key is read at the key's place, 0 or no row where
  the cell is 0. It asks only facts: the asker's keys are numbers whose ends the metadata has, and `cells_of` makes a cell for all of them.
- **A pass that gives 0 for a key without rows must not be passed on as one that drops the key** — `Total` gives the bare count, 0 included, and
  `Chained` only the counts from 1 on. One edit for both had given `Total` the way of `Chained`, and `Leads` would have been false for it.
- **A price must follow the kernel when the kernel gets better** — the plan said that Q9 goes twice through the parts for the green ones,
  once for the lines and once for the offers. Both askings are one piece, and since the kept grid is asked (`share_met`) the run makes its
  pairs once: "left 108782" stands once a run. `Kept.antt` still took each piece that drops rows as made anew for each that asks. Now the
  kind of asking decides, as in the kernel: the pairs come from the kept grid, each asker still makes its set of their keys, and the
  images of the rows that are left are worked out anew. Passes by the plan, before and now: Q7 nations 2 to 1, Q9 parts 2 to 1, Q15
  lines 3 to 1, Q16 offers 2 to 1, Q20 parts and words 2 to 1, Q22 customers 5 to 4. One price changes, Q15's suppliers from 3.2 to 1.6 M
  cycles, and no program's text.
  Held against the runs by `ran.sh`: Q9 and Q20 have the parts right now, Q15's run passes the lines twice where the plan says once, and
  Q7 and Q16 pass more often than the plan says too: why is open.
- **An answer with no row is an error in a run that is timed** — Q11's fraction is a ten thousandth *by the scale*, and the draft asked it for
  scale 1 at every scale. At scale 10 that is ten times too much, so no part passed: no row, exit 0, and a time without a sort. The C++ loop
  copied it, and so the two agreed. The caller takes the scale from the suppliers now (10,000 times the scale), and draft and loop refuse an
  empty answer. Both give DuckDB's 1,048 rows at scale 1 and 8,685 at scale 10. The scale is a number of the query's text, so each scale is
  a program of its own (`p11`, `p11_10`), as SQL has it written into the query; another scale is refused with its count of suppliers.
- **`dom (r ≫ s)` works out no image of `s`** — the price asked a condition for its pairs, images and all, while the
  kernel's `starts` asks the last part by `met`, that is only whether an image is there. `Jobs.antt` has that asking
  now, and it goes on through a shared piece. In 8 of the 22 queries a step's price falls, most in Q7's customers,
  1,098,524 to 348,524 cycles, and none rises; no plan changes.
- **A key without an image keeps its row by its own law** — `dom K ≫ Λ(K ≫ s) ≫ f` groups `K ≫ s` and has to know which keys of `K` it
  lost. Q16 did this with a second pass: its 1,186,602 rows were read once for the counts and once more for the keys. One
  pass does both where the step loses no row. A kernel of its own, `Covered`, first counted the marks for that at run time; since the step is a
  foreign key, the schema says it, and the last rule of `plan` makes the condition that of the groups: a plain `Chained`, and `Covered` is
  gone. Before a kernel gets a test of the data, ask whether the schema or a law already answers it. Scale 10, in memory, least of 36 runs in turn: 8
  threads 21.6 -> 15.0 ms (old program 17.2), one thread 43.5 -> 27.6 (old 32.0).
- **A rule is idle only if every generated text stays the same without it** — the plan tests compare loops over tables and prices, and
  both leave steps out. `tests-rule` seemed idle by them and was deleted: Q21 asked its two conditions on an order's other lines apart,
  so 734,523 orders and then 707,593 of them looked up their list, and it took 172.6 ms for 135.4 (scale 10, 8 threads) at the same price.
  Compare all generated `lib.rt` with main's before a hand-in.
- **Rows are the same only if the same conditions left them** — `same` in `Jobs.antt` compared the tables that the conditions read. Q21's
  734,523 orders and the 707,593 of them that a second condition leaves read the same five tables, so the second look-up of their lists passed
  for the first. Rows name the pieces of their conditions now, and a grouping that is asked by keys has a job for the look-up. Q21's price is
  89.1 M cycles with `tests-rule` and 93.3 M without (scale 1), so `PlanTest` refuses the plan without it.
- **An equality that is too coarse hides other faults** — once `same` was right, Q17 lost its second pass over the lines and Q15 gathered its
  sums twice, in the price only. Loops were counted by the askings that `same` had merged; now by what is made: a kept list once. And `by-rows`
  took a piece that reads a sum for one that is worked out row by row, against `Kept.antt` and the run; a sum needs all of its rows. Three
  wordings of Q19 and Q22 that `WordingTest` had marked as priced wrong cost the same as the plain form now.
- **A price that takes the cells for the keys charges for rows that aren't there** — a dense count has 187,500 cells, but no more keys
  than the rows that it sums (118,324 in Q16). `keys-of` in `Priced.antt` takes the smaller of both.
- **A loop of n rows is no pass over the table of n rows** — the report counted Q7's loops over 10,000 marks as eight passes over the suppliers,
  and three were some. A loop now says itself whether it read a stored column (`told::opens!`, at the place where the block is read), and else it
  is a "loop over made numbers". A column read beside the loop's own rows is a climb.
- **Old test tables make faults that no plan has** — the files of `bench/draft` were written before a column file had statistics, so no key was known
  to count its rows, and Q7 made two sets of all 150,000 customers that drop nothing: 29.3 ms, and 22.0 with files as our writer makes them today
  (one run each, one thread, in memory, unproved told draft). `bench/draft/data.sh` names the tables for both scripts, and the report says
  "no statistics in the file of a column".
- **Ask each side of a "but not" once: an answer may cost a whole set** — `apart` asked the second side for its rows, dropped the answer where `unless` had none, and `left` asked again. In Q22 the customers
  of 15,000,000 orders were made a set twice (8.2 and 9.1 ms). Now `rest` uses the answer in hand: one pass chooses the first side's rows, and these alone are asked the other tests. Q22 on one thread
  at scale 10: 37.6 and 29.3 ms, both by the plan of the next lesson, which first asks that way. A `met` for `Dom` was tried with it and taken out: Q17 then passed over its 60,000,000 lines twice, 54 and 80 ms.
- **What one kernel answers keeps its own tests, but the relations inside it are programs of their own** — `lean` left a sum by key as it was, down to the relation that it groups. So a join inside
  it asked for all rows of the other side where only "is there one" was needed, and a test that the rest of the program shares stood there in another form and ran twice. `turned` now makes each
  converse inside lean, the same at each place. Price of Q21's lines at scale 1, before and after: 129.6 and 77.8 million
  cycles, and Q20 passes over suppliers and nations once, not twice. The times did not follow the price: Q21 took 400 and 403 ms at scale 10 on one thread.
- **A map is no loop of its own where a fold reads it** — the rules took `(lines ≫ map price) ≫ sum` for a list of prices that a sum reads later, so Q17's average, a sum and a count of the same rows, made
  two lists and put them in order (`sorted`). `read-rule` brackets first: `(l ≫ f) ≫ s = l ≫ (f ≫ s)` as far as `f` gives a list. It is only associativity, and the rule "one fold for two" then does
  Q17's and Q22's averages in one pass; the clauses for the other brackets went. A condition on the sum stays outside, where other rules look for it.
- **Fewer sets can be the slower plan: time both before a `dom` is dropped** — `lean` writes `dom (r ≫ dom s°)` for `dom (r ≫ s°)`. Without the inner `dom`, `met` answers and Q22 makes no set of its
  99,996 customers, and Q7 and Q21 one set less. But at scale 10 on one thread, with and without it: Q15 72 and 112 ms, Q16 45 and 48, Q17 80 and 86, Q21 403 and 440, Q22 32 and 38. So it stays.
  Open: the two forms mean the same and should cost the same.
- **What is kept of a shared piece is its pairs, not the set of their keys** — Q21's run makes the set of its 729,413 orders with status F three times where the plan says twice and once is enough. It is one mark,
  read by three pieces, and each asker makes the set anew from the kept pairs. A kernel would have to keep the set beside the pairs. Open.
- **A test on what a group comes to is made in the groups' table, so what the row leads to is read for the groups that pass** — `only (h ≫ t) = only ((only t ≫ h °) °)`, where `t`
  begins with the list of a group (`groups-tested`, Plan/Once.antt). Q11's plan went over the parts twice, once to ask each of 200,000 parts for its sum; now once, for the 1,048 that pass.
  Of the 22 it fires in Q11 and Q18. Q2, Q17 and Q20 compare with a value of the row itself, so they have no such test.
- **Keys that count up answer "is this one of yours" by their two ends** — if the first is f and there are n, every number from f to f + n - 1 is a key, so a column whose least and greatest lie between
  is all in, and nobody reads a row (`sought::ranged`; the least and the greatest stand in the file). Q5 and Q10 asked 4.6 and 3.9 million cycles for that at scale 1. Where a bound
  doesn't hold, the test runs as before. The other set tests of the 22 ask a filtered table, or a key that doesn't count up (`orders.id`), and need their test.
- **A test on finished groups is priced for all groups, and what comes after it for those that pass** — `chosen` in Jobs.antt keeps the two apart. Q11's test was priced for the 1,048 parts that pass and
  runs over the 31,829 that have a sum.
- **A filter that the next test says again may still cost nothing** — Q15 asks "has a line in the quarter" and then tests a sum that only such suppliers have. With the first filter dropped and the test
  turned to the groups' keys, Q15's price rose from 16.25 to 16.31 million: `most` asks for the same set of suppliers, so it is made anyway. What costs 1.58 million is that this set is
  made from the keys of 243,150 lines, where the table of the sums has the 10,000 keys already. With `groups-tested` among `heads` Q13 also got six times dearer. Open.
- **"A way, or none" is one type with one set of functions** — `Lead` in Plan/Asked.antt has `way`, `lead-on` and `reach`. Carried, Planned, Steps, Once and Groups each had a copy under another name.
- **A condition on a value that one row passes holds for all rows of the value** — Q21 groups the late lines with status F by order, and the group's key set asked "status F" of the order a second time, as the planner
  only knew what a row says of itself. In `(r ≫ k) °` where `k` is a stored column, `k` has one value, so what `r` says of `k` holds for the value (`has-value`, `held` in Implied.antt). Orders 2 to 1 pass in the plan. At
  scale 10, before and after: 339 and 296 ms on one thread, 110 and 91 ms on eight. The told run still makes two passes over orders and four over lines, where the plan has one and three: a kernel asks one test twice.
- **Match on the mark before the term, and check with tables that are variables** — a function of the planner that looks into a term first is stuck on a table that is a variable. `PlanTest` has tables with marks and passed, but
  `Claims` failed for 19 queries: "the two types can't be computed". `Claims.antt` belongs to the first check of any change in Plan/.
- **A price that falls unseen is as wrong as one that rises** — PlanTest refused only a dearer plan, so seven recorded prices stood too high, and a price that forgot a step would have passed. Now a
  price is the recorded one to the cycle, table by table. Q5, Q7, Q8 and Q10 had fallen by the test on the ends of keys that count up, Q11 because a sum has no more keys than rows; Q15 and Q22 by
  the first too, less the 128 and 48,510 cycles of a look-up that had stood in no price.
- **Whether a result is kept is said in one place** — `does` of Jobs.antt asked `by-rows` after Kept.antt had decided, and once the two disagreed: Q15's sums stood twice in the price. Now `steps` of
  Kept.antt asks it, and `does` only writes the jobs of what was decided. No price changed.
- **A foreign key is a fact of the schema, and two laws use it** — `offer.partId refers part.id` says that every value of the one is a value of the other, as `key : unique id` says that none comes twice; both
  are premises of the program's contract and nothing is scanned for them. The partner's key is read from the row itself for any key (`r ≫ k ° ≫ k ≫ s = r ≫ ran k ≫ s`), and the foreign key drops the
  test `ran k` that is left. Q10 and Q21 lost their test for a customer and a supplier, Q2 a look-up of rows in the same rows.
- **A row's look-up of its partner keeps the rows as they are, and with a foreign key that count is exact** — `sought` hands on the rows that ask. Only a test for a partner made them fewer in the estimate,
  and it was a guess: `dom (c ≫ k °) = dom c`, not 1, as a row number without a row has no value of `c`.
- **A plan's text may grow where its work shrinks** — `only r ≫ Λ r` is the one kept table of the groups, so Q2's text went from 3,137 to 4,171 letters with two look-ups fewer. Compare the jobs.
- **A rule that changes a group's key needs its key sets compared with what the rows ask already** — with `offer.partId` as the key itself Q2's condition on parts was put a second time, and Q21 got a set of
  44 million rows more, because the test was one of the partner's rows before and is one behind the key now. Both sides have to stand in one nesting first.
- **A test may leave for what the very next step says, not for what stands further behind** — in Q2 the group of a part says that the part is
  wanted, but the suppliers' test stands before the look-up of the group. Without the parts' test all 800,000 offers asked for their supplier,
  with it 2,988. The text was shorter and the price higher. `asked-next` in `Under.antt` gives a filter only what the next filter asks; it holds
  for a filter by itself too, as what is known from the end stands behind that one.
- **Which clause of the planner is still needed is found by leaving it out, one at a time, over the 22 plans** — 257 clauses in 25 minutes, by
  antt only. 62 lines went whole: a thing in its own group (`in-group`), the empty side of an "or" (`empty`) and `in-order`, whose work `line-rule`
  does before. Compare the plan's own line of the output: the notes above it differ by run, and at first they made every clause look needed.
- **Two rounds of times don't decide a difference of a millisecond** — with the foreign keys Q18 at scale 10 on eight threads looked 25 % slower
  after two rounds in turn (best 5.19 and 6.49 ms, load 10). Five more rounds gave medians of 7.32 and 7.33, and the told report has the same steps
  above 0.1 ms in both. Read the told report before you call a small difference a fault, and give the times of all rounds.
- **What is made more than once stands in the plan's jobs, so no run is needed to find it** — `does` gives the jobs by the asking that they are done for, and `again` (Priced.antt) lists each result that
  two askings of a piece make alike, with its price each time and once. A result is the rows that a condition or a set leaves, a column, a set, a table, sums or an order. In five of the 22 one is
  worth keeping: Q9 a set of parts (99,640 cycles saved at scale 1), Q20 two sets, Q21 and Q3 an order, Q7 a set of two nations. The largest, Q21's set of orders with 5.9 M, went with its second pass.
- **To keep a column costs more than to read it twice, at 8 bytes written a row** — the first form of the formula let numbers be kept for nothing and named columns in Q17, Q19 and Q21. A packed column is
  unpacked for less than a cycle a row, and a new byte of memory takes one (`units.clean`): the 6,001,215 lines asked for once whole and once for 2,603 rows take 2.6 M cycles, and kept 50 M.
- **A run that isn't its plan says which way** — `made-again`: a kernel makes a result twice that the plan has once. `no-job`: the price leaves a step out. `idle-job`: the price has a step too many. Each
  asks for another repair, and one word for all three hid that.
- **A way that gives up may read no row and still hides that the plan isn't what runs** — a condition of Q6 on 6,001,215 lines had no answer to `met` and none to `pairs` before `chain` ran, and `RanTest` had
  Q6 among the runs that are their plan. A draft counts each `gave_up!` now, and the report names what ran instead.
- **A way without an Option in its result can have no other one behind it** — `chain`, `met` and `pairs` may answer "none", so each caller needs a next one. `Goes` and `Lies` (codecol/src/goes.rt) are traits
  that a piece has only where its parts have them: a plan that names a wrong way doesn't compile, and rows that it can't take are a `Failed::Missing` with the operator and the case.
- **"No row is left" is an answer, not a reason to give up** — `added` said "none" both for a column that is looked up and for a sum of no row, so the program as it is written had to stand behind the pass.
  It gives the number of keys now, one or none, and `chain::summed` proves what none means: no row is kept.
- **Which pieces a run goes through is worked out before the values of the tables stand in them** — Q14 reads the ship date in two conditions, so that column was kept, and the search through the kept piece found
  no way for its sums.
- **A parameter that nobody reads any more is found where the answer became simpler, not where it was changed** — `by-key` stopped asking which fold it is, and five words of Known.antt still handed the fold on.
  antt warns of an unused import, not of an unused argument: follow each argument to its last reader when a choice loses a case.
- **A test that asks for no answer pins the old way** — `extremes_tests` wanted none for keys that rise, as "the program as it is written" had them. A test of a kernel compares its answer with a loop over the
  rows, and which way ran stands in the told report.
- **A wrapper names the parts that it holds, never a whole pass as one type parameter behind a trait** — `Lone<P: Sole>` stood around `Chained<R, F, G>`, so each goal of a piece spelled out every trait of
  every part again. In Q1, whose sum has six columns, one goal that a value ends was 3.1 million characters long; 30 goals stayed open, and nobody saw it for half an hour, as Q18 with one column had passed.
  With `Lone<R, F, G>` and `LoneBoxed<R, F, G, H>` none is open. So before a second query gets a new type, run `.dev -- --only` on the largest piece that will have it (Q1's W173 for a sum) and look at the
  longest goal: if it is more than twice as long as before, change the type, and don't give the prover more time, threads or memory.
- **What the price and the compiler ask of a plan has to be asked with the same terms** — the compiler numbers the tables of the schema's keys and of the program alike, but the price numbered those of the
  program only. So no key was known there, no look-up by one had its way, and nobody saw it while a kernel could fall back. Q16's pass was in the program and not in its price: 140.8 M cycles for 45.9 M.
- **A missing way stops the compiler with the piece and the condition** — `lone` left a sum without its pass as it was, so Q21's W428 ran "no answer, as written" and only reading its text showed it. It is
  `refused` in its step now, and `tools/compile.sh` stops and says "no pass adds up this sum by key: the relation of its keys neither stands on the rows of a table nor is written out".
- **A set answers "is this key in it" and can't list its keys** — the rule that names a set put it in each place where the keys of a piece stood, also where a sum over one group lists them
  (`codecol/onepass`), so the program didn't compile. None of the 22 has that shape; `//relcol_tests:relcol_test` showed it. `by-sets` of Kept.antt now goes down with the question whether the place asks or
  lists. A rule that names a way is tried on a program outside the 22 before it is merged.
- **Whether a value has one row at most is in the schema, not in the rows** — a look-up of a line's order by its `id` tried several shapes in turn. `ways-by` reads the keys of the schema and says `Unique`, and a
  key that isn't unique is an error that names it.
