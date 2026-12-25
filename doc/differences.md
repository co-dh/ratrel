# Differences between rel and this port

- First the statements of the programs and of Aop. The library's are in differences-library.md.
- Then what rel runs and this port does not, and what the column engine refuses. The kernels one by one are in
  kernels.md.

# The statements of the programs and Aop

Each theorem of rel with a counterpart of the same name, and each definition of the programs, was compared by reading
both. A name that is not here is the same up to notation. The library (Core, Lang, Run, Programs/Prelude) is in
differences-library.md. Two bodies differ in spelling only and are not listed one by one: `X-U` for `X.U`, `est ◌<◌` for
`est (· ≤ ·)` (est adds 𝟙 to its order in both), `◌<◌ ⊔ 𝟙` for `· ≤ ·`. The index gives
Bench/{Blocks,Chess,Quicksort}.lean for those three programs; ours follow Rel/Programs, whose data is smaller.

Why a `Decided` hypothesis is there: an element of `P A` is a finite list and `mu` ranges over tested relations, so
`Λ R` holds at a point only when the set there can be listed, and a relation enters `mu` only when it can be tested. rel
gets both from choice; we use none.

## Weaker, with that reason

| name                | rel                                                                             | ours adds                                          |
|---------------------|---------------------------------------------------------------------------------|----------------------------------------------------|
| Aop.starSimulation  | B ≫ A' ≤ C ≫ B → B ≫ star A' ≤ star C ≫ B                                       | Decided (star C ≫ B)                               |
| Aop.estMap          | S ° ≫ S ≤ 𝟙 → Λ S ≫ est Q = S                                                   | Decided (dom S)                                    |
| Aop.filterStep      | the two laws of Q → the step's equation                                         | Decided (dom (π₂ ≫ p))                             |
| Aop.takewhileStep   | the two laws of Q → the step's equation                                         | Decided (dom (π₁ ≫ p))                             |
| Aop.mssStep         | e ° ≫ e ≤ 𝟙 → Λ [e, S] ≫ est Q = [e, Λ S ≫ est Q]                               | Decided (dom e)                                    |
| Aop.paraLaws        | the greedy laws of ok, Q, R → the program ≤ Λ (fold (spec ok)) ≫ est R          | Decided (dom ok)                                   |
| Aop.entabLaws       | the laws of T, α, detab, R → P ≫ mu … ≤ Λ (detab °) ≫ est R                     | Decided C (rel's P), Decided (Λ (detab °) ≫ est R) |
| Aop.Tardy.tardyLaws | the laws of cost, penalty, bmax → mu … ≤ Λ (bagify °) ≫ est R                   | Decided (Λ (bagify °) ≫ est (R cost ge))           |
| Aop.texLaws         | the laws of T, H, R, P → U ≫ interval ≫ mu … ≤ Λ (intern °) ≫ est R             | Decided C (rel's P), Decided (Λ H ≫ est R)         |
| Aop.cMax            | the laws of B, r → E.U ≫ c B r ≫ … ≫ max ≫ N.U = E.U ≫ best B r ≫ cost r        | Decided B, Decided r                               |
| Aop.partySet        | the laws of B → E.U ≫ party B ≫ setify = E.U ≫ Λ (under B) ≫ elems ≫ subseq ≫ … | Decided B                                          |
| Aop.gfoldBest       | the laws of B, r → E.U ≫ gfold B r ≫ Λ choose ≫ est (R r)° ≤ E.U ≫ best B r     | Decided B, Decided r                               |
| Aop.guestsBest      | the laws of B, r → E.U ≫ Λ (guests B r) ≤ E.U ≫ best B r ≫ setify               | Decided B, Decided r                               |
| MonoStack.nxtSpec   | s simple, R antisymmetric and total → s ° ≫ firstAbove R s ≫ s = nxt R s        | Decided R, Decided s                               |

## Weaker in one hypothesis, stronger in another

| name                    | ours adds                                                   | ours does without                           |
|-------------------------|-------------------------------------------------------------|---------------------------------------------|
| Aop.Tardy.tardyLawsLong | Decided (Λ (bagify °) ≫ est (R cost (leq (range lo hi) °))) | -9223372036854775808 < lo: long has no null |

## Defects

| name           | rel                                                            | ours                                                                    | state |
|----------------|----------------------------------------------------------------|-------------------------------------------------------------------------|-------|
| Detab.h        | (Col.U × Col.U) × Ch.U ≫ (…)                                   | without that guard: relates columns and characters outside their ranges | fixed |
| Detab.k        | (Col.U × Col.U) × Ch.U ≫ π₁ ≫ π₂ ≫ succ Col.U                  | without the guard                                                       | fixed |
| Detab.tc       | (Col.U × Col.U) × Ch.U ≫ (…)                                   | without the guard: a newline at column 100 gives (0, 0), in rel nothing | fixed |
| Detab.count    | Col.U × Ch.U ≫ (…)                                             | without the guard: a newline at column 100 gives 0, in rel nothing      | fixed |
| Aop.gfoldBest  | a theorem: E.U ≫ gfold B r ≫ Λ choose ≫ est … ≤ E.U ≫ best B r | the name was only PartyCalc's definition                                | fixed |
| Aop.guestsBest | a theorem: E.U ≫ Λ (guests B r) ≤ E.U ≫ best B r ≫ setify      | the name was only PartyCalc's definition                                | fixed |

## Answers for names of rel with no counterpart of the same name

Where rel's name has no declaration of ours with the same name, the answer names another one or gives a reason; the
tables end with their counts. Each named answer was read against rel's statement. Reasons with one cause were judged as
a group; each that says "only" or "nothing uses it" was checked against rel's use sites from the index. The table has the
answers found wrong or missing.

| names                                                                      | wrong or missing                                                        | state                                                           |
|----------------------------------------------------------------------------|-------------------------------------------------------------------------|-----------------------------------------------------------------|
| Lang.foldIDen, loopDen, stepDen, sumDen, catDen and their laws (Domino)    | the answer was sum_marks or cpl_graph, which state one sum and cpl only | fixed: foldI, loop_iff, loop_graph, Steps, sum_fold, nonNullAll |
| Prog.longGreatest (Domino)                                                 | the answer was greatest_order, which gives no greatest number           | fixed: Prog.longGreatest                                        |
| Prog.lamDomBound (Domino, CylinderList)                                    | the answer was lamFlatEntire, the converse direction                    | fixed: listedOf gives the list                                  |
| DivisionAllegory.powerRel_*, Prog.powerRelator, Lang.pDen_* (CylinderList) | "no law takes P as a relator": powerMembership and lamLax are such laws | fixed: they are stated with mapP, at elements                   |
| Allegory.pair_prod_recip_le (3 programs)                                   | the answer was rpair_rprodMap, another law                              | fixed: a step of rel's proof of it                              |
| RemoveDup.topsIff, Prog.cutLam                                             | the answer was popIff, where the run is the longest; rel's is any run   | fixed; topsIff is answered by cutIff at aboveR                  |
| Lang.ordRelDen (all programs with an order)                                | the answer Lang.Hom.below is an import's local name                     | fixed: Core.Rel.◌<◌                                             |
| Core.Membership, thm63_unique and 4 more (Aop-A1-A6)                       | "only a comment names it": listPlus, listParam, foldUP use it           | fixed: uniqueness by induction, Lambek.initial and foldL_iff    |
| X.U of Knapsack, PartyCalc, Detab, and Aop.old (Aop-A1-A6)                 | "none needed", but they are translated                                  | fixed: X-U, A7_5_Van.old                                        |
| Obj.set, Prog.L (Domino, ListFixCalc, Selsort)                             | no line                                                                 | fixed: P, mapL                                                  |
| 727 names that only A7-A10 of Aop use                                      | 390 of them had no answer in any file                                   | fixed: Aop-library.txt                                          |
| Aop.partySet, Aop.cMax                                                     | the declarations are missing                                            | fixed                                                           |

## splitOn by its meaning

"a,b" at "," is ["a", "b"], as "a," then "b," is "a,b" and the separator once more. `splitOn s` says that: the least
list of pieces whose members, each with the separator after it, give the text with the separator after it.

- rel's `splitOn` is a left fold that cuts the last piece where it ends in the separator. Here that fold is
  `splitFold`, the program. `split-is` in rel_laws/specs/Programs/FrameCalc/Split.antt proves the two equal for every
  separator that is one list and not empty.
- They differ at the empty separator. For "ab", rel's fold cuts after each letter: ["a", "b", ""]. The specification
  has no answer, as any number of empty pieces can stand between two letters and an infinite set has no list. A program
  with an empty separator still compiles and gives what the fold gives, but no theorem covers it.

## The as-of join by its meaning

`Programs.FrameJoinCalc.asof` is not in rel. rel's `aj`, which we have unchanged, counts the right rows of a key up to each
time and joins on the counts. `asof` says what a kernel has to answer: the last right row of the key with a time `≤ t`.

- The two are equal where the right side's times ascend by position inside each key. A table that is cut by the key and
  sorted by the time has that. The equality is not proved. rel's evaluator gave equal answers on four small random
  frames with that order.
- `Typed` has a constructor `asof` that rel doesn't have. It holds the expression of the matches and means that
  expression, so every law still applies. The compiler maps it to the as-of kernel. A program `latest` gives the place
  of each match, and a program `beside` reads the right rows there. `asofJoin-is` proves that the two compose to
  `asof`. The word isn't named `aj`, because `aj` is rel's join by counts.
- The contract of a compiled `latest` has the premise `Trusted`: the right file's times ascend inside each key, as our
  writer leaves them. A right table that isn't cut by its key is an error that names the column.
- Elsewhere they differ. With the right rows 0 (A, 4) and 1 (A, 3), the left row (A, 5) gets row 0 from `aj`, the greatest
  time, and row 1 from `asof`, the last position.

# What rel runs and this port does not

## The CSV reader

- rel reads a CSV or TSV file straight into encoded columns: `Db.csvRead`, by `crate/src/csv.rs`.
- Here no function opens a CSV file or answers a table from one. `relk_csv` has the parts below, and no program uses it.

| step of rel's reader                              | here                                                         |
|---------------------------------------------------|--------------------------------------------------------------|
| map the file                                      | missing                                                      |
| split the records, count, find the blocks (`lex`) | `lex`, proved                                                |
| check the separator, the schema and the header    | `dialect`, `schema`, `header` in specs/Csv.antt, no code     |
| read a field as an atom's word                    | `cell`, proved                                               |
| fill a column's parts, by threads (`fill`)        | `fill_split`: the first part only, no text column, no caller |
| the first refusal in order (`refusal`)            | missing                                                      |
| intern the symbol columns                         | missing                                                      |

## The CSV writer

`relk_csv::csv::csv_text` answers the text of rel's model `csvText`, or the model's refusal, and is proved. `write` puts
the same rows into a file and differs from rel's `write` in this:

| what                       | rel                                        | ours                                              |
|----------------------------|--------------------------------------------|---------------------------------------------------|
| the target                 | a path; the missing directories are made   | a file that the caller has opened                 |
| a refusal                  | the old file stays: a temporary is renamed | after `check`, the rows before it are in the file |
| lengths and positions      | checked in `write`                         | checked by `check`, which `write` requires        |
| separator, schema          | checked before the write                   | not checked                                       |
| number of parts            | checked before the write                   | required by the contract; `arity` has no caller   |
| no memory                  | the program stops                          | `Why::Room` with its `NoRoom`                     |
| what is proved of the file | nothing; tests run it beside the model     | nothing: `std::fs` has no contract                |

## Columns of row numbers

- Both compute such a column from the loop index and store nothing.
- rel's `Enc.pos` is `0 … n-1` only. rel writes no file for it.
- Ours is a line from any number, up or down: row `i` is `from + i` or `from - i`.

## The first n, where there are fewer

For `[45, 44, 43]`, `take 10` is the whole list. rel's `take` cuts at 10, and a list of 3 has no such cut: it gives no list,
and a program that uses it an empty table with no error. TPC-H 18 finds 57 orders and asks for 100.

| word                                                | rel, fewer than n | ours                   |
|-----------------------------------------------------|-------------------|------------------------|
| `take`, `rtake`                                     | no list           | the whole list         |
| `Take`, `RTake`, `topBy`, `topK`, `range`, `sample` | no rows           | all the rows there are |
| `takeK`, `rtakeK`                                   | the group is lost | the group's rows       |

- The count is capped in `take` alone (`capped` in rel_laws/specs/Programs/Prelude/Words.antt). The others are made of it.
- `Drop` and `RDrop` give no rows where n passes the count, which is right. The list words `drop` and `rdrop` stay as rel's:
  `rdrop 1` is the list without its last member, and the empty list has none.
- A negative n gives nothing, as in rel.

## The windows of the last w rows

For rows 0, 1 and 3 and w = 2, the window of row 3 is {1, 3}. rel's is {3}, because it looks 0 and 1 positions back and row 2
is not there. The same holds with a key: the window is the last w rows of that key, as q's `msum` counts them in a group.

| frame or w                 | rel                                                   | ours                       |
|----------------------------|-------------------------------------------------------|----------------------------|
| rows 0 … n-1, w > 0        | the last w rows                                       | the same                   |
| a row with fewer before it | the fold of those that are there                      | the same                   |
| a frame with gaps          | the rows less than w back, by distances that are rows | the last w rows            |
| w = 0                      | no row                                                | the fold of the empty list |
| w < 0                      | no row                                                | no row                     |

- A distance in rel is itself a row number of the frame, so a frame of rows 5 and 6 has no windows for w = 2. Ours are {5} and
  {5, 6}.
- A sum takes O(log w) for each row. It takes O(w) where w is over 1024, a block has several keys or its numbers are wide.

## The sum of a list of floats

Every addition rounds, so another order of the additions gives other last digits.

| what             | rel                                      | ours                                                                         |
|------------------|------------------------------------------|------------------------------------------------------------------------------|
| the order        | one after the other, from the first      | 1024 rows at a time in 16 lanes, halves added, then the chunks left to right |
| where it says so | `Rel.Lang.fsumDen`, a fold in f64 from 0 | `total` in rel/specs/Kernel/Total.antt                                       |

- Row `i` of a chunk goes to lane `i mod 16`. The upper 8 lanes are added to the lower 8, then 4 to 4, 2 to 2 and 1 to 1.
- The order goes by the places in the list only: neither the number of threads nor the way a column is stored changes a sum.
- The sums of integers are the same as rel's.
- A running sum of floats by key, `scansBy leftSum`, adds as rel does: row `i` is the row of its key before it plus `x`, as lanes
  would have to be joined again at every row. The last row of a key can differ from the key's `total` in the last digits.

## The statistics of integers

A statistic of a column of integers takes exact sums and rounds at the end. rel casts each row to a float and adds the
floats, so the last digits differ. The words are in rel_typed/specs/Programs/ExactStatCalc.antt, what they mean in
rel/specs/Kernel/Exact.antt. A column of floats keeps rel's program.

| statistic          | rel, in floats              | ours, n rows with exact sums Σ                                  | roundings |
|--------------------|-----------------------------|-----------------------------------------------------------------|-----------|
| mean               | the sum of the casts / n    | Σx / n                                                          | 1         |
| covariance         | E[xy] − E[x] E[y]           | (n Σxy − Σx Σy) / n²; of a sample / (n (n − 1))                 | 1         |
| variance           | the covariance of x and x   | the same                                                        | 1         |
| standard deviation | the root of the variance    | the same                                                        | 2         |
| correlation        | covariance / the deviations | C / √(X Y), of C = n Σxy − Σx Σy and X, Y the same of each side | 6         |

- The z-score of a row x is (n x − Σx) / (n s), with s the deviation of the sample. The difference is exact, so a row near
  the mean keeps its digits. It has no answer (`Overflow`) where n x leaves an i64.
- The correlation is at most 1 and at least -1: a result that the roundings bring past an end is that end.
- The mean has no answer (`Overflow`) where Σx leaves an i64; rel's has one, because it adds floats.
- The others are refused (`Wide`) where the rows of a list, times the span of a side, are 2^63 or more, or the rows are
  more than 2^36. The span is that of the whole column, from the blocks' metadata.

# What the column engine refuses

relcol answers a column or a reason (`relcol/src/failed.rt`). No refusal falls back to the lists of the proofs.

| reason     | text                                          | whose limit   |
|------------|-----------------------------------------------|---------------|
| `Overflow` | overflow: no i64 holds a number of the answer | the program's |
| `Memory`   | memory: no room for a column of the answer    | the engine's  |
| `Wide`     | wide: N rows of the first side span R: …      | the engine's  |
| `Missing`  | missing: OPERATOR on CASE                     | the engine's  |

`Memory` is also the answer where a column would pass the number of rows that the engine counts.

Each row has its list's members to itself, so n rows that share a list of m members take n * m places: 10^6 rows beside a
list of 1000 need 8 GB for the places alone. `gather` adds the lengths first and refuses before it allocates.

`Missing` by the shape of the column. CASE is one of: a column of units, a column of numbers, a column of pairs whose
sides have other shapes, a column of lists, a column of several shapes. The operators that can answer it:

| kind          | operators                                                                                  |
|---------------|--------------------------------------------------------------------------------------------|
| relations     | converse, dom, composition, pair, div, asc                                                 |
| pairs, sums   | outl, outr, "back from a sum"                                                              |
| lists         | cons, app, reverse, mem, last, at, splitAt, splits, look, length                           |
| folds         | fold, foldr, sum                                                                           |
| numbers       | plus, minus, lt, geq, add, sub, mul, divide, lesser, greater, idiv, imod, mix, power, cast |
| other scalars | "a verb on floats", "a function of a float", "a function of values", ymd, total            |

`Missing` by another cause:

| operator      | case                                                               |
|---------------|--------------------------------------------------------------------|
| fold          | a step that isn't a function of two numbers, with or without nulls |
| fold          | a start that isn't one value                                       |
| fold          | a null that the step doesn't take                                  |
| fold          | members that are neither a number nor a null                       |
| foldr         | a member without just one image                                    |
| div, matching | ranks that lie far apart                                           |
| sort          | a column whose groups do not show                                  |
| keys          | lists whose least member has the least number as its key           |
| keys          | members of several shapes                                          |
| distinct      | no rows                                                            |
| a literal     | a list that does not end in nil                                    |

A shortcut that does not apply is no answer: the general way runs next. One that finds no room returns `Memory`.

Where no room still ends the program, because the standard library has no form that refuses:

- the stack of a new thread;
- zeros of more than 4 MiB, if another thread takes the room between the check and the allocation;
- one node of a list (`Arc::new`), so a long list of values;
- `Tab::listed`, a column read back as a list: rel's `Table::listed` returns the list itself and no reason.
