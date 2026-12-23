# Differences between rel's statements and ours: the library (Lang, Lang/Laws, Programs/Prelude)

The programs and Aop are in differences.md, and Core is in core-of-rel.md, declaration by declaration.
A name with a counterpart that is not here is the same up to notation.
Read by lane frames: every pair with the same last name part. Read by lane lists: the pairs where ours has another name, and
again both statements of the weaker, stronger and defective ones below.

Why a hypothesis is added: an element of `P A` is a finite list and `mu` ranges over tested relations, so `Λ R` holds at a point
only when the set there can be listed, and a relation enters `mu` only when it can be tested. rel gets both from choice; we use none.

## Weaker, with that reason

| names                                                            | ours adds                                  |
|------------------------------------------------------------------|--------------------------------------------|
| Prog.lamEst_iff, lamLongEntire, lamFlatEntire, lamBoundEntire    | Decided R                                  |
| Prog.lamSimpleEntire                                             | Decided (dom R)                            |
| Lang.lamDen_of_flat (ours: lamFlatEntire)                        | Decided S                                  |
| Prog.lamEstIff (ours: lamEst_iff_of)                             | a set of the images at the point           |
| Prog.ranLdivSdiff                                                | Decided P                                  |
| Prog.nuLdivFix                                                   | A and B flat; s, U, V, R, S decided        |
| Prog.firstIn_iff, nextIn_iff, stackCons                          | Decided R                                  |
| Prog.nextInLink                                                  | Decided R, Decided s                       |
| Prog.lamEstLex                                                   | c, P, Q, R decided                         |
| Prog.lamEstConj                                                  | g, P, Q, Q' decided                        |
| Prog.greedySnocContext, greedyConsContext                        | Decided C (rel's P), Decided (Λ H ≫ est R) |
| Prelude.iasc_count, Prog.gradeAscCol                             | Decided (dom c)                            |
| Paragraph.paraDom                                                | Decided (dom ok)                           |
| Lang.orderedDef_iff, orderedCata (AopA6_6b_SortConcrete)         | Decided Q                                  |
| Lang.PF.alphaDen_mu                                              | Decided (α ° ≫ φ (μ …))                    |
| Lang.forest_ind, forest_unfold                                   | flat A, K deterministic, K and S listed    |
| Prog.scanFold_iff                                                | dom ⦇ e │ f ⦈ʳ ≡ 𝟙                         |
| Prog.firstGt_iff, RemoveDup.least_dom                            | Decided R                                  |
| Lang.safeG, safeComp (ours at any sum Sm)                        | Decided (dom Sm)                           |
| Lang.partySet_sem, forest_inv, forest_ofSet and the under_* laws | Decided B                                  |

## Weaker in one hypothesis, stronger in another

| name              | ours adds                                           | ours does without              |
|-------------------|-----------------------------------------------------|--------------------------------|
| Lang.lamDen_total | T decided at the point; the bound holds the members | equal keys give equal elements |
| Lang.estUnion_den | Decided T                                           | the premise hex                |

## Stronger

| names                                       | how                                               |
|---------------------------------------------|---------------------------------------------------|
| Prog.geqTrans, geqAntisym, geqTotal         | at every object, not only long                    |
| Detab.succRange, Prelude.maxMono, maxMonoGe | no lower bound on the range: long has no null     |
| Lang.lamCompEstContext                      | does not ask that Λ is entire                     |
| Prelude.maxIdem                             | no range at all                                   |
| Prelude.iasc_simple, iasc_inj, iasc_key     | no simple column and no bound on its domain asked |
| Obj.fin_of_flat                             | the list is given, not only known to exist        |

## Represented differently

| names                                                 | rel                                                       | ours                                                                  |
|-------------------------------------------------------|-----------------------------------------------------------|-----------------------------------------------------------------------|
| Obj, QAtomicType                                      | atoms by bit width, with nulls; general, nat              | atom t over a table of bounds, no null; neither general nor nat       |
| Bag, bagify, bcons                                    | Mathlib's multiset                                        | a sorted list, compared by how often each element occurs              |
| Lang.nat, zer, suc, foldN                             | ℕ                                                         | the least fixed point of natF                                         |
| Lang.PF                                               | indexed                                                   | not indexed                                                           |
| Lang.listPlus, listParam                              | through the parameter functor                             | direct                                                                |
| Lang foldStep, foldrStep, foldDen_*, fold1Den*        | folds over Lean lists                                     | FoldsL, Folds, Folds1 by recursion, with their iff laws               |
| Lang leqDen, ltDen, ordRelDen, inU and their iff laws | one denotation each                                       | leq, <, below                                                         |
| Lang.powerRel, pDen                                   | the power relator                                         | mapP at elements                                                      |
| RemoveDup.Lt                                          | List.Lex on keys that end in a top                        | recursion, a proper prefix after                                      |
| RemoveDup before_*, cand_*, least_*                   | theorems with their hypotheses                            | module parameters                                                     |
| Lang.ins_pw                                           | one theorem                                               | split into ins, ins_pw, ins-in, ins-out                               |
| Prelude.maxIff                                        | m = max and m ≠ null                                      | m = max                                                               |
| Prog.lplusTypeFunctor, lamLplusDom                    | lplusRelator.map R                                        | toList ≫ mapL R ≫ toNonEmpty                                          |
| Lang.bagify_perm, ListFix.transDen, Detab.hCorefl     | an equation or iff of relations                           | the same at elements, or as ≤ 𝟙                                       |
| SymId                                                 | a UInt64, ordered as Int64                                | an i64: the ids are below 2^63                                        |
| Lang.castDen                                          | a null of an integer has no image                         | the least number is an element, so it has one                         |
| `<`, `≤`, `asc` at sym                                | the front end asks for `dictionary D` and puts in rank(D) | geqAt, ltAt have no instance; a program names rank D; asc numbers ids |

## Tables on disk (Rel/Run/Table.lean is relcol/src/table.rt, Schema.lean is schema.rt, TableIO.lean is specs/TableIO.antt)

The files are the same, byte for byte.

| what                                                                           | rel                                              | ours                                                                       |
|--------------------------------------------------------------------------------|--------------------------------------------------|----------------------------------------------------------------------------|
| a summand whose lists lie in two shapes, as an append of two sum columns makes | stored                                           | `write` refuses the rows: `shape` in table.rt has one column for a summand |
| Bag and fix in a column                                                        | stored                                           | no such object                                                             |
| two columns with one file                                                      | the later one overwrites: `a : A×B` beside `a.1` | `write` refuses the schema                                                 |
| a null in a file                                                               | refused where the column has none                | the same                                                                   |
| `write` of rows that are no side                                               | the type rules it out                            | refused before the first file is written                                   |
| `rank` of a dictionary                                                         | `writeDict` works it out                         | the caller gives it to `write_dict`, `write_lib` and `writeOwn`            |
| `read`, `readKeyed`                                                            | the schema gives the table's type                | the program gives it: `read::<A>` refuses a schema of another object       |
| `intern`, `unenum`, `symAsc`, `ofRun`                                          | there                                            | not ported                                                                 |

## Our counterpart states less: the general law is absent, its use is proved directly

| names                                            | ours                                    |
|--------------------------------------------------|-----------------------------------------|
| Relator.powerOf and its laws                     | mapP; pMemLax and lamLax at elements    |
| Prog.foldRP_fusion, foldRP_fmapFusion, foldRP_up | catRP_graph, their one use              |
| Prog.gradeAsc                                    | iasc_count, at positions only           |
| Prog and Prelude helpers of Domino               | the steps inside its proof, at elements |

## Defects

| name                | rel                                   | ours was                                 | state            |
|---------------------|---------------------------------------|------------------------------------------|------------------|
| Prog.lamEst_iff_of  | a set of the images at the point a    | lamEst_iff_of asked one at every point   | fixed            |
| Prog.nilNat         | at any source X                       | at the source one                        | fixed            |
| RemoveDup.lex_key   | lists of equal length                 | no repeats and the same members          | fixed            |
| Prog.stackNil       | any R                                 | Decided R, which the proof does not need | fixed            |
| Prog.lamBoundEntire | a bounding list exists at each point  | the bounding list had to be given        | fixed            |
| exists_max          | the laws of the order for the members | for all elements                         | fixed, by greedy |

## Names that match by the last part only

IsCoproduct.swap, BinThin.f₁ f₂ le Q R, knapsack.D f₁ f₂, PF.join, companyParty.stepIff, Bitonic.I and Bitonic.startEl: ours of that last name is
something else, and Aop-library.txt has their answers. Sorting.spec is in Bitonic.txt.

## The float functions of the scans

`relk` calls `core`'s `exp`, `ln`, `powf` and trigonometric functions, the crate calls the C library (glibc). Each cell is
the number of values whose result differs, and in brackets the largest difference in units in the last place (ulp). Two
NaN answers count as equal, whatever their bits. p is the price column as a double (10^7 rows), q = p * 10^-4.

| function | p, of 10^7 | q, of 10^7 | every sign and exponent, of 2048000 | 30 special values |
|----------|------------|------------|-------------------------------------|-------------------|
| exp      | 0 (0)      | 5524 (1)   | 5 (1)                               | 0 (0)             |
| ln       | 180 (1)    | 314 (1)    | 5 (1)                               | 0 (0)             |
| sin      | 2038 (1)   | 14953 (1)  | 1400 (1)                            | 0 (0)             |
| cos      | 3436 (1)   | 21186 (1)  | 1439 (1)                            | 0 (0)             |
| tan      | 22367 (1)  | 28843 (1)  | 2554 (1)                            | 0 (0)             |
| asin     | 0 (0)      | 154 (1)    | 59 (1)                              | 0 (0)             |
| acos     | 0 (0)      | 102 (1)    | 6 (1)                               | 0 (0)             |
| atan     | 0 (0)      | 32508 (1)  | 91 (1)                              | 0 (0)             |

| pow(a, x)                                  | values  | differ (ulp)               |
|--------------------------------------------|---------|----------------------------|
| a = p, x = q                               | 10^7    | 5487 (1)                   |
| a = 1.0001, x = p                          | 10^7    | 1658 (1)                   |
| a = p, x = 2.5                             | 10^7    | 1520 (1)                   |
| a and x of every sign and exponent         | 2048000 | 9 (1)                      |
| a in 2^-8 .. 2^8, x in 2^-4 .. 2^6, signed | 2048000 | 1292 (1)                   |
| all pairs of the 30 special values         | 900     | 6 (1) and one special case |

The special values are +-0, the least and greatest subnormals, the least normal, +-0.5, +-1, +-2, +-3, the neighbours of 1,
pi/2, pi, the ends of `exp`'s range, 2^52 + 1, 2^53, about 10^308, the greatest finite values, +-infinity and three NaN.

No difference is larger than 1 ulp. The one case where the answers are not both NaN or both equal is pow(1, x) with x a
signalling NaN (bits `7ff0000000000001`): ours is 1, glibc's is NaN. A quiet NaN gives 1 in both.
