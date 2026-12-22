# Differences between rel's statements and ours: the library (Core, Lang, Lang/Laws, Programs/Prelude)

The programs and Aop are in differences.md. A name with a counterpart that is not here is the same up to notation.
Read by lane frames: every pair with the same last name part. Read by lane lists: the pairs where ours has another name, and
again both statements of the weaker, stronger and defective ones below.

Why a hypothesis is added: an element of `P A` is a finite list and `mu` ranges over tested relations, so `Λ R` holds at a point
only when the set there can be listed, and a relation enters `mu` only when it can be tested. rel gets both from choice; we use none.

## Weaker, with that reason

| names                                                                                    | ours adds                                                                      |
|------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------|
| Rel.mu_le, Rel.le_nu                                                                     | Decided Y                                                                      |
| Rel.mu_fix, Rel.nu_fix                                                                   | Decided (φ (mu φ)), Decided (φ (nu φ))                                         |
| Rel.compKstarEqMu                                                                        | Decided (S ≫ R∗)                                                               |
| Rel.kstarCompLe, Rel.compKstarLe                                                         | Decided S                                                                      |
| Rel.muLeKstarComp, Rel.starLinear                                                        | Decided (R∗ ≫ S)                                                               |
| Rel.mu_rolling                                                                           | Decided (φ (μY : ψ(φ Y))), Decided (ψ (μX : φ(ψ X)))                           |
| Rel.theta_zero_left                                                                      | Decided (S ≫ T∗)                                                               |
| Rel.mu_keyOf, Rel.star_keyOf                                                             | Decided (mu (Ψ i)), Decided ((F i)∗), at each i                                |
| Rel.mu_eq_sInf, Rel.nu_eq_sSup                                                           | the bound is over tests: greatest under the prefixed, least over the postfixed |
| Prog.lamEst_iff, lamLongEntire, lamFlatEntire, lamBoundEntire                            | Decided R                                                                      |
| Prog.lamSimpleEntire                                                                     | Decided (dom R)                                                                |
| Lang.lamDen_of_flat (ours: lamFlatEntire)                                                | Decided S                                                                      |
| PowerAllegory.Λ_comp_est, Prog.lamEstIff (ours: lamEst_iff_of)                           | a set of the images at the point                                               |
| PowerAllegory.lam_sup_comp_est                                                           | dom (Λ (U ≫ R ⊔ S)) = 𝟙                                                        |
| Prog.ranLdivSdiff                                                                        | Decided P                                                                      |
| Prog.nuLdivFix                                                                           | A and B flat; s, U, V, R, S decided                                            |
| Prog.firstIn_iff, nextIn_iff, stackCons                                                  | Decided R                                                                      |
| Prog.nextInLink                                                                          | Decided R, Decided s                                                           |
| Prog.lamEstLex                                                                           | c, P, Q, R decided                                                             |
| Prog.lamEstConj                                                                          | g, P, Q, Q' decided                                                            |
| Prog.greedySnocContext, greedyConsContext                                                | Decided C (rel's P), Decided (Λ H ≫ est R)                                     |
| hyloInd, hyloLax, hyloFusion                                                             | the bound, or the fold of the bound, decided                                   |
| InitialAlgebra.dynamic_programming, dynamic_programming_thin, greedy                     | Decided (lam H ≫ est Q), and lam H entire                                      |
| InitialAlgebra.greedy_context                                                            | Decided (D \ (lam H ≫ est Q)), and lam H entire                                |
| InitialAlgebra.lam_fold, thinning, thinning_est; lemma81, sortedAlg_fusion, thinningList | the transposes and images they take are entire                                 |
| InitialAlgebra.ofWf                                                                      | the solutions of the fold's equation are given                                 |
| Sorting.spec, spec_thinL_dup, spec_merge_dup, tau_le_dup_cat_thinL, dup_cat_le_merge     | every list has its set, and lam holds where the images are a set               |
| Membership.map_comp_lam                                                                  | the transposes are entire; a set is given by its members                       |
| Prelude.iasc_count, Prog.gradeAscCol                                                     | Decided (dom c)                                                                |
| Paragraph.paraDom                                                                        | Decided (dom ok)                                                               |
| Lang.orderedDef_iff, orderedCata (AopA6_6b_SortConcrete)                                 | Decided Q                                                                      |
| Lang.partySet_sem, forest_inv, forest_ofSet and the under_* laws                         | Decided B                                                                      |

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
| Prelude.maxIdem                             | no range at all                                   |
| InitialAlgebra.fold_simple                  | no well-founded membership asked                  |
| Prelude.iasc_simple, iasc_inj, iasc_key     | no simple column and no bound on its domain asked |
| Obj.fin_of_flat                             | the list is given, not only known to exist        |

## Represented differently

| names                                                 | rel                                | ours                                                                               |
|-------------------------------------------------------|------------------------------------|------------------------------------------------------------------------------------|
| Rel.mu, Rel.nu                                        | meet and join over all relations   | over tested relations                                                              |
| InitialAlgebra                                        | α a function, the fold a `mu`      | α a function, the fold a field with its laws; fold_eq_mu where the fold is decided |
| Rel.graph_comp (ours: graph_comp_graph)               | graph f ≫ graph g                  | the same; our graph_comp reads graph f ≫ R at a point                              |
| Allegory pair, prod and their laws                    | from a tabulation                  | rpair, rprodMap at elements                                                        |
| IsCoproduct, junc                                     | a universal property               | cases on the sum                                                                   |
| Obj                                                   | atoms by bit width, with nulls     | long and f64, no null                                                              |
| Bag, bagify, bcons                                    | Mathlib's multiset                 | a sorted list, compared by how often each element occurs                           |
| Lang.nat, zer, suc, foldN                             | ℕ                                  | the least fixed point of natF                                                      |
| Lang.PF                                               | indexed                            | not indexed                                                                        |
| Lang.listPlus, listParam                              | through the parameter functor      | direct                                                                             |
| Lang foldStep, foldrStep, foldDen_*, fold1Den*        | folds over Lean lists              | FoldsL, Folds, Folds1 by recursion, with their iff laws                            |
| Lang leqDen, ltDen, ordRelDen, inU and their iff laws | one denotation each                | leq, <, below                                                                      |
| Lang.powerRel, pDen                                   | the power relator                  | mapP at elements                                                                   |
| RemoveDup.Lt                                          | List.Lex on keys that end in a top | recursion, a proper prefix after                                                   |
| RemoveDup before_*, cand_*, least_*                   | theorems with their hypotheses     | module parameters                                                                  |
| Lang.ins_pw                                           | one theorem                        | split into ins, ins_pw, ins-in, ins-out                                            |
| Prelude.maxIff                                        | m = max and m ≠ null               | m = max                                                                            |
| Prog.lplusTypeFunctor, lamLplusDom                    | lplusRelator.map R                 | toList ≫ mapL R ≫ toNonEmpty                                                       |
| Lang.bagify_perm, ListFix.transDen, Detab.hCorefl     | an equation or iff of relations    | the same at elements, or as ≤ 𝟙                                                    |

## Our counterpart states less: the general law is absent, its use is proved directly

| names                                            | ours                                    |
|--------------------------------------------------|-----------------------------------------|
| Relator.powerOf and its laws                     | mapP; pMemLax and lamLax at elements    |
| Rel.mu_eq_sInf, nu_eq_sSup                       | mu_prefixed, nu_postfixed               |
| Prog.foldRP_fusion, foldRP_fmapFusion, foldRP_up | catRP_graph, their one use              |
| Prog.gradeAsc                                    | iasc_count, at positions only           |
| Prog and Prelude helpers of Domino               | the steps inside its proof, at elements |

## Defects

| name                               | rel                                   | ours was                                 | state            |
|------------------------------------|---------------------------------------|------------------------------------------|------------------|
| Prog.lamEst_iff_of                 | a set of the images at the point a    | lamEst_iff_of asked one at every point   | fixed            |
| Prog.nilNat                        | at any source X                       | at the source one                        | fixed            |
| InitialAlgebra.greedy_context      | h ° ≫ (…) ≫ h ≤ Q °                   | (…) ≫ a ≤ a ≫ R ° and a ° ≫ a ≤ 𝟙        | fixed            |
| RemoveDup.lex_key                  | lists of equal length                 | no repeats and the same members          | fixed            |
| Prog.stackNil                      | any R                                 | Decided R, which the proof does not need | fixed            |
| Prog.lamBoundEntire                | a bounding list exists at each point  | the bounding list had to be given        | fixed            |
| exists_max                         | the laws of the order for the members | for all elements                         | fixed, by greedy |
| Rel.recip_comp_graph_of_surjective | f surjective                          | a section of f is asked                  | fixed            |

## Names that match by the last part only

IsCoproduct.swap, BinThin.f₁ f₂ le Q R, knapsack.D f₁ f₂, PF.join, companyParty.stepIff, Bitonic.I and Bitonic.startEl: ours of that last name is
something else, and Aop-library.txt has their answers. Sorting.spec is in Bitonic.txt.
