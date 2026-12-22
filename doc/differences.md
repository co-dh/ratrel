# Differences between rel's statements and ours: the programs and Aop

Each theorem of rel with a counterpart of the same name, and each definition of the programs, was compared by reading both. A name that is not
here is the same up to notation. The library (Core, Lang, Run, Programs/Prelude) is in differences-library.md.
Two bodies differ in spelling only and are not listed one by one: `X-U` for `X.U`, `est ◌<◌` for `est (· ≤ ·)` (est adds 𝟙 to its order
in both), `◌<◌ ⊔ 𝟙` for `· ≤ ·`. The index gives Bench/{Blocks,Chess,Quicksort}.lean for those three programs; ours follow Rel/Programs, whose data is smaller.

Why a `Decided` hypothesis is there: an element of `P A` is a finite list and `mu` ranges over tested relations, so `Λ R` holds at a point only
when the set there can be listed, and a relation enters `mu` only when it can be tested. rel gets both from choice; we use none.

## Weaker, with that reason

| name                 | rel                                                                             | ours adds                                          |
|----------------------|---------------------------------------------------------------------------------|----------------------------------------------------|
| Aop.starLeOfPreorder | 𝟙 ≤ X, X ≫ X ≤ X, R ≤ X → star R ≤ X                                            | Decided X                                          |
| Aop.starSimulation   | B ≫ A' ≤ C ≫ B → B ≫ star A' ≤ star C ≫ B                                       | Decided (star C ≫ B)                               |
| Aop.estMap           | S ° ≫ S ≤ 𝟙 → Λ S ≫ est Q = S                                                   | Decided (dom S)                                    |
| Aop.filterStep       | the two laws of Q → the step's equation                                         | Decided (dom (π₂ ≫ p))                             |
| Aop.takewhileStep    | the two laws of Q → the step's equation                                         | Decided (dom (π₁ ≫ p))                             |
| Aop.mssStep          | e ° ≫ e ≤ 𝟙 → Λ [e, S] ≫ est Q = [e, Λ S ≫ est Q]                               | Decided (dom e)                                    |
| Aop.paraLaws         | the greedy laws of ok, Q, R → the program ≤ Λ (fold (spec ok)) ≫ est R          | Decided (dom ok)                                   |
| Aop.entabLaws        | the laws of T, α, detab, R → P ≫ mu … ≤ Λ (detab °) ≫ est R                     | Decided C (rel's P), Decided (Λ (detab °) ≫ est R) |
| Aop.Tardy.tardyLaws  | the laws of cost, penalty, bmax → mu … ≤ Λ (bagify °) ≫ est R                   | Decided (Λ (bagify °) ≫ est (R cost ge))           |
| Aop.texLaws          | the laws of T, H, R, P → U ≫ interval ≫ mu … ≤ Λ (intern °) ≫ est R             | Decided C (rel's P), Decided (Λ H ≫ est R)         |
| Aop.cMax             | the laws of B, r → E.U ≫ c B r ≫ … ≫ max ≫ N.U = E.U ≫ best B r ≫ cost r        | Decided B, Decided r                               |
| Aop.partySet         | the laws of B → E.U ≫ party B ≫ setify = E.U ≫ Λ (under B) ≫ elems ≫ subseq ≫ … | Decided B                                          |
| Aop.gfoldBest        | the laws of B, r → E.U ≫ gfold B r ≫ Λ choose ≫ est (R r)° ≤ E.U ≫ best B r     | Decided B, Decided r                               |
| Aop.guestsBest       | the laws of B, r → E.U ≫ Λ (guests B r) ≤ E.U ≫ best B r ≫ setify               | Decided B, Decided r                               |
| MonoStack.nxtSpec    | s simple, R antisymmetric and total → s ° ≫ firstAbove R s ≫ s = nxt R s        | Decided R, Decided s                               |

## Weaker in one hypothesis, stronger in another

| name                     | ours adds                                                   | ours does without                           |
|--------------------------|-------------------------------------------------------------|---------------------------------------------|
| Aop.Tardy.tardyLawsLong  | Decided (Λ (bagify °) ≫ est (R cost (leq (range lo hi) °))) | -9223372036854775808 < lo: long has no null |
| OddEvenJump.ascTransport | Decided c                                                   | dom c ≤ I.U                                 |
| OddEvenJump.jumpNxt      | Decided c                                                   | dom c ≤ I.U                                 |
| OddEvenJump.specOej      | Decided a                                                   | dom a ≤ I.U and dom (a ≫ neg) ≤ I.U         |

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

1010 obligations have no declaration of the same name: 490 name another declaration of ours, 520 give a reason.
Each named answer was read against rel's statement. Reasons with one cause were judged as a group; each that says "only" or "nothing uses it"
was checked against rel's use sites from the index. The table has the answers found wrong or missing.

| names                                                                      | wrong or missing                                                        | state                                                           |
|----------------------------------------------------------------------------|-------------------------------------------------------------------------|-----------------------------------------------------------------|
| Lang.foldIDen, loopDen, stepDen, sumDen, catDen and their laws (Domino)    | the answer was sum_marks or cpl_graph, which state one sum and cpl only | fixed: foldI, loop_iff, loop_graph, Steps, sum_fold, nonNullAll |
| Prog.longGreatest (Domino)                                                 | the answer was greatest_order, which gives no greatest number           | fixed: fewest-exists                                            |
| Prog.lamDomBound (Domino, CylinderList)                                    | the answer was lamFlatEntire, the converse direction                    | fixed: a set is a finite list                                   |
| DivisionAllegory.powerRel_*, Prog.powerRelator, Lang.pDen_* (CylinderList) | "no law takes P as a relator": pMemLax and lamLax are such laws         | fixed: they are stated with mapP, at elements                   |
| Allegory.pair_prod_recip_le (3 programs)                                   | the answer was rpair_rprodMap, another law                              | fixed: a step of rel's proof of it                              |
| RemoveDup.topsIff, topsSnocIff, HIff, Prog.cutLam                          | the answer was popIff, where the run is the longest; rel's is any run   | fixed: only rel's algebraic derivation reads them               |
| Lang.ordRelDen (all programs with an order)                                | the answer Lang.Hom.below is an import's local name                     | fixed: Core.Rel.◌<◌                                             |
| Core.Membership, thm63_unique and 4 more (Aop-A1-A6)                       | "only a comment names it": listPlus, listParam, foldUP use it           | fixed: uniqueness by induction, Lambek.initial and foldL_iff    |
| X.U of Knapsack, PartyCalc, Detab, and Aop.old (Aop-A1-A6)                 | "none needed", but they are translated                                  | fixed: X-U, A7_5_Van.old                                        |
| Obj.set, Prog.L (Domino, ListFixCalc, Selsort)                             | no line                                                                 | fixed: P, mapL                                                  |
| 727 names that only A7-A10 of Aop use                                      | 390 of them had no answer in any file                                   | fixed: Aop-library.txt                                          |
| Aop.partySet, Aop.cMax                                                     | the declarations are missing                                            | fixed                                                           |
