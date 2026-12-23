# Where each declaration of rel is in our specs

Written by tools/port-table.sh from rel's index, antt's answer and the file of answers beside this one. Don't edit it.
In the third column, "same" is a statement equal up to notation. A clause says how ours differs, or why there is none.

## Rel.Lang.Laws.Absorb

| rel                        | ours                      | statement |
|----------------------------|---------------------------|-----------|
| Rel.Lang.lamDen_id_iff     | Lang.Laws.Prog.tauRow     | same      |
| Rel.Lang.lamDen_id_EDen    | Lang.Laws.Prog.absorption | at S = 𝟙  |
| Rel.Lang.EDen_absorb       | Lang.Laws.Prog.absorption | same      |
| Rel.Lang.Tm.absorption_den | Lang.Laws.Prog.absorption | same      |

## Rel.Lang.Laws.Along

| rel                              | ours                                         | statement                                                                                    |
|----------------------------------|----------------------------------------------|----------------------------------------------------------------------------------------------|
| Rel.Lang.Tm.allDef_fail_den      | -                                            | the term unfolded at a pair; all_rel reads the relation                                      |
| Rel.Lang.Tm.allDef_den           | Lang.Laws.Along.all_rel                      | asks for Decided P                                                                           |
| Rel.Lang.Tm.allDef_ldiv_den      | Lang.Laws.Prog.ranLdivSdiff                  | asks for Decided P                                                                           |
| Rel.Lang.le_id_of_corefl         | -                                            | R ≤ 𝟙 is the premise everywhere here                                                         |
| Rel.Lang.Tm.pullDef_le_iff       | -                                            | no proof of ours uses it: galois_ldiv, dom_comp_self and dom_mono give the two directions    |
| Rel.Lang.Tm.anyDef_le_iff        | -                                            | no proof of ours uses it: simple_cancel_left and simple_cancel_right give the two directions |
| Rel.Lang.Tm.anyDef_inter_pullDef | Core.Allegory.Along.any_inter_pull           | same                                                                                         |
| Rel.Lang.Tm.anyDef_pullDef       | Lang.Laws.Prog.ranDomComp                    | any and pull written out with ran and dom                                                    |
| Rel.Lang.Tm.anyDef_comp          | Core.Allegory.Along.any_comp                 | same                                                                                         |
| Rel.Lang.Tm.pullDef_comp         | Core.Allegory.Along.pull_comp                | same                                                                                         |
| Rel.Lang.corefl_of_le_uni        | -                                            | a bound by the universes of terms                                                            |
| Rel.Lang.Tm.allCall_ldiv_den     | Lang.Laws.Prog.ranLdivSdiff                  | asks for Decided P                                                                           |
| Rel.Lang.Tm.anyCall_pullCall_den | Lang.Laws.Prog.ranDomComp                    | any and pull written out with ran and dom                                                    |
| Rel.Lang.any_rel                 | Core.Allegory.Along.any_eq_ran               | with ran written out                                                                         |
| Rel.Lang.pull_rel                | Core.Allegory.Basic.Allegory.dom_comp_corefl | with pull f Q written out                                                                    |
| Rel.Lang.all_rel                 | Lang.Laws.Along.all_rel                      | same                                                                                         |
| Rel.Lang.ran_inf_ldivDen         | -                                            | a bound by the universes of terms                                                            |
| Rel.Lang.any_pull_rel            | Lang.Laws.Prog.ranDomComp                    | any and pull written out with ran and dom                                                    |

## Rel.Lang.Laws.AopA10_1

| rel                                  | ours                                               | statement                                                       |
|--------------------------------------|----------------------------------------------------|-----------------------------------------------------------------|
| Rel.Lang.lamDen_le                   | Core.Allegory.Power.lam_le_recip_rdiv              | the bound (∋ / X) °; the other is the division form of Λ_eps_le |
| Rel.Lang.lamDen_comp_mem_le          | Core.Allegory.Power.Λ_eps_le                       | same                                                            |
| Rel.Lang.recip_comp_lamDen_le        | Core.Allegory.PowerLaws.recip_comp_lam_le          | same                                                            |
| Rel.Lang.recip_mem_comp_estDen_le    | Core.Allegory.Power.recip_mem_comp_est_le          | same                                                            |
| Rel.Lang.Tm.greedyDpLower_den        | Core.Initial.greedy_lower                          | same                                                            |
| Rel.Lang.Tm.greedyDpUpper_den        | Core.Initial.greedy_upper                          | same                                                            |
| Rel.Lang.lamDen_comp_graph           | Lang.Laws.AopA10_1.lamDen_comp_graph               | into sets, so f need not keep the order                         |
| Rel.Lang.greedy_disjoint             | Core.Allegory.Basic.Coproduct.Laws.greedy_disjoint | over an allegory; rel at relations under a relator              |
| Rel.Lang.greedyDisjoint_core         | Lang.Laws.AopA10_1.greedyDisjointRanges            | same                                                            |
| Rel.Lang.Tm.greedyDisjointRanges_den | Lang.Laws.AopA10_1.greedyDisjointRanges            | same                                                            |

## Rel.Lang.Laws.AopA10_3_Tardy

| rel                          | ours                             | statement                                   |
|------------------------------|----------------------------------|---------------------------------------------|
| Rel.Lang.Tm.pickBranchLe_den | Core.Cat.RelOver.comp_mono       | at the junction, with inl_junc and inr_junc |
| Rel.Lang.Tm.gInr_den         | Core.Allegory.Model.Obj.inr_junc | same                                        |

## Rel.Lang.Laws.AopA10_4_Tex

| rel                 | ours | statement                              |
|---------------------|------|----------------------------------------|
| Rel.Lang.ranArg_den | -    | a rewriting step of the generated term |

## Rel.Lang.Laws.AopA1_7_Pointfree

| rel                             | ours                                        | statement                                                                          |
|---------------------------------|---------------------------------------------|------------------------------------------------------------------------------------|
| Rel.Lang.Tm.zipNatural_den      | Lang.Laws.AopA1_7_Pointfree.zipNatural      | same                                                                               |
| Rel.Lang.cfiltL                 | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.cfilterStep         | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.cfilterBody         | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.cfilterStep_iff     | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.cfilterBody_iff     | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.cfilterCall_iff     | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.cfiltL_zip             | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.filterPointfree_den | Lang.Laws.AopA1_7_Pointfree.filterPointfree | same                                                                               |
| Rel.Lang.Tm.condT               | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.condT_iff           | -                                           | the program cfilter as a term; Lang.Laws.AopA1_7_Pointfree.cfilter is the relation |
| Rel.Lang.Tm.conditionalComp_den | Programs.Aop.A1_7_Pointfree.conditionalComp | same                                                                               |
| Rel.Lang.Tm.pairConditional_den | Programs.Aop.A1_7_Pointfree.pairConditional | same                                                                               |

## Rel.Lang.Laws.AopA2_6

| rel                         | ours                          | statement                          |
|-----------------------------|-------------------------------|------------------------------------|
| Rel.Lang.PF.alphaDen_mu     | Lang.Laws.AopA2_6.alphaDen_mu | asks that α ° ≫ φ (μ …) be decided |
| Rel.Lang.Tm.cata_cancel_den | Lang.Laws.Lambek.cata_cancel  | same                               |

## Rel.Lang.Laws.AopA5_2

| rel                                | ours                                                  | statement                    |
|------------------------------------|-------------------------------------------------------|------------------------------|
| Rel.Lang.Tm.pair_outl_den          | Lang.Laws.Prog.pairOutl                               | same                         |
| Rel.Lang.Tm.pair_outr_den          | Lang.Laws.Prog.pairOutr                               | same                         |
| Rel.Lang.Tm.pair_prodMap_den       | Programs.Aop.A5_2.pairProdMap                         | same                         |
| Rel.Lang.Tm.pair_recip_pair_den    | Lang.Laws.Prog.pairRecipPair                          | same                         |
| Rel.Lang.Tm.recip_pair_pair_le_den | Lang.Laws.Prog.recipPairPairLe                        | same                         |
| Rel.Lang.Tm.comp_pair_le_den       | Lang.Laws.Prog.compPairLe                             | same                         |
| Rel.Lang.Tm.map_comp_pair_den      | Core.Allegory.Product.OrderTop.First.simple_comp_pair | at the products of relations |

## Rel.Lang.Laws.AopA5_3

| rel                                     | ours                                               | statement                                              |
|-----------------------------------------|----------------------------------------------------|--------------------------------------------------------|
| Rel.Lang.Tm.junc                        | -                                                  | a term; Core.Rel.junc is the relation                  |
| Rel.Lang.sumMap_inter_junc_recip        | Core.Allegory.Division.Allegory.inf_comp_simple    | at each injection, after junc_comp and simple_comp_inf |
| Rel.Lang.lamDen_junc                    | Lang.Laws.Prog.lamJunc                             | same                                                   |
| Rel.Lang.Tm.junc_comp_den               | Core.Allegory.Basic.Coproduct.Laws.junc_comp       | same                                                   |
| Rel.Lang.Tm.compJoin_den                | Core.Allegory.Division.Joins.comp_sup              | same                                                   |
| Rel.Lang.Tm.joinComp_den                | Core.Allegory.Division.Joins.sup_comp              | same                                                   |
| Rel.Lang.Tm.u1_junc_den                 | Programs.Aop.A5_3.u1JuncLamEps                     | same                                                   |
| Rel.Lang.Tm.u2_junc_den                 | Programs.Aop.A5_3.u2JuncLamEps                     | same                                                   |
| Rel.Lang.Tm.junc_unique_den             | Lang.Laws.Prog.juncUnique                          | same                                                   |
| Rel.Lang.Tm.juncConv                    | -                                                  | a term; Core.Rel.junc is the relation                  |
| Rel.Lang.Tm.juncConv_den                | -                                                  | the term of the converse; ours is junc R S °           |
| Rel.Lang.Tm.junc_recip_junc_den         | Core.Allegory.Basic.Coproduct.Laws.junc_recip_junc | same                                                   |
| Rel.Lang.Tm.Λ_junc_den                  | Lang.Laws.Prog.lamJunc                             | same                                                   |
| Rel.Lang.Tm.sumMap_inter_junc_recip_den | Core.Allegory.Division.Allegory.inf_comp_simple    | at each injection, after junc_comp and simple_comp_inf |

## Rel.Lang.Laws.AopA5_5

| rel                         | ours                      | statement |
|-----------------------------|---------------------------|-----------|
| Rel.Lang.Tm.fold_fusion_den | Lang.Laws.Prog.foldFusion | same      |

## Rel.Lang.Laws.AopA5_5_Leaf

| rel                                          | ours                                                | statement    |
|----------------------------------------------|-----------------------------------------------------|--------------|
| Rel.Lang.Tm.pair_relCata_eq_relCata_pair_den | Lang.Laws.AopA5_5_Leaf.pair_relCata_eq_relCata_pair | same         |
| Rel.Lang.Tm.relCata_mapAlg_cancel_den        | Lang.Laws.AopA5_5_Leaf.relCata_mapAlg_cancel        | same         |
| Rel.Lang.Tm.relCata_pair_beta_den            | Lang.Laws.Prog.pairOutl                             | at two folds |
| Rel.Lang.Tm.pair_relCata_hom_den             | Lang.Laws.AopA5_5_Leaf.pair_relCata_hom             | same         |

## Rel.Lang.Laws.AopA5_5_TypeFunctor

| rel                        | ours                      | statement                                       |
|----------------------------|---------------------------|-------------------------------------------------|
| Rel.Lang.Tm.fmap_den       | -                         | the row map read as mapDen: mapL is mapDen here |
| Rel.Lang.Tm.fmap_id_den    | Core.Relator.mapDen_id    | same                                            |
| Rel.Lang.Tm.fmap_mono_den  | Core.Relator.mapDen_mono  | same                                            |
| Rel.Lang.Tm.fmap_recip_den | Core.Relator.mapDen_recip | same                                            |
| Rel.Lang.Tm.fmap_fold_den  | Lang.Laws.Prog.fmapFusion | same                                            |

## Rel.Lang.Laws.AopA5_6_ListCombinators

| rel                           | ours                                              | statement                                                                       |
|-------------------------------|---------------------------------------------------|---------------------------------------------------------------------------------|
| Rel.Lang.cprDen_iff           | -                                                 | the row of the primitive read at a pair; a law here takes the list as its graph |
| Rel.Lang.cplDen_iff           | -                                                 | the row of the primitive read at a pair; a law here takes the list as its graph |
| Rel.Lang.cppDen_iff           | -                                                 | the row of the primitive read at a pair; a law here takes the list as its graph |
| Rel.Lang.Tm.cprStep           | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.cprTm             | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.cprTm_iff         | -                                                 | the program as a term                                                           |
| Rel.Lang.setifyCprList        | Lang.Laws.AopA5_6_ListCombinators.setifyCpr       | same                                                                            |
| Rel.Lang.Tm.cplStep           | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.cplTm             | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.cplTm_iff         | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.setifyCprList_den | Lang.Laws.AopA5_6_ListCombinators.setifyCpr       | same                                                                            |
| Rel.Lang.setifyCplList        | Lang.Laws.AopA5_6_ListCombinators.setifyCpl       | same                                                                            |
| Rel.Lang.Tm.cppStep           | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.cppTm             | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.cppTm_iff         | -                                                 | the program as a term                                                           |
| Rel.Lang.Tm.setifyCplList_den | Lang.Laws.AopA5_6_ListCombinators.setifyCpl       | same                                                                            |
| Rel.Lang.Tm.setifyCppList_den | Lang.Laws.AopA5_6_ListCombinators.setifyCpp       | same                                                                            |
| Rel.Lang.lamDen_graph_comp    | Lang.Laws.Prog.lamFusion                          | at a graph                                                                      |
| Rel.Lang.setLamDen_transfer   | Lang.Laws.AopA5_6_ListCombinators.setLam_transfer | same                                                                            |
| Rel.Lang.Tm.setLam_transfer   | Lang.Laws.AopA5_6_ListCombinators.setLam_transfer | same                                                                            |
| Rel.Lang.Tm.setifyCpr_den     | Lang.Laws.AopA5_6_ListCombinators.setifyCpr       | same                                                                            |
| Rel.Lang.Tm.setifyCpl_den     | Lang.Laws.AopA5_6_ListCombinators.setifyCpl       | same                                                                            |
| Rel.Lang.Tm.setifyCpp_den     | Lang.Laws.AopA5_6_ListCombinators.setifyCpp       | same                                                                            |

## Rel.Lang.Laws.AopA5_7

| rel                          | ours                                 | statement |
|------------------------------|--------------------------------------|-----------|
| Rel.Lang.Tm.comp_slides_den  | Programs.Aop.A5_7.compSlides         | same      |
| Rel.Lang.Tm.union_slides_den | Core.Allegory.Division.Joins.lax_sup | same      |

## Rel.Lang.Laws.AopA6_2

| rel                  | ours                      | statement                              |
|----------------------|---------------------------|----------------------------------------|
| Rel.Lang.snocInd     | Lang.Laws.AopA6_2.snocInd | same                                   |
| Rel.Lang.ranSeed_iff | -                         | a rewriting step of the generated term |

## Rel.Lang.Laws.AopA6_3

| rel                                 | ours                                          | statement                                                             |
|-------------------------------------|-----------------------------------------------|-----------------------------------------------------------------------|
| Rel.Lang.Tm.uni_cast_den            | -                                             | the denotation of a cast that Lean leaves in a generated term         |
| Rel.Lang.Tm.oneV_uni_cast_den       | -                                             | the denotation of a cast that Lean leaves in a generated term         |
| Rel.Lang.flip_eq_den                | Core.Allegory.Basic.Allegory.recip_id         | same                                                                  |
| Rel.Lang.junc_flip_den              | Core.Allegory.Basic.Coproduct.Laws.junc_recip | same                                                                  |
| Rel.Lang.rpair_fst_comp_den         | Lang.Laws.AopA6_3.rpair_fst_comp              | same                                                                  |
| Rel.Lang.Tm.nil_snoc_recip_eq       | Lang.Laws.AopA6_3.nil_snoc_recip_eq           | same                                                                  |
| Rel.Lang.Tm.nil_snoc_recip_comp_den | Lang.Laws.AopA6_3.nil_snoc_recip_comp         | same                                                                  |
| Rel.Lang.Tm.hyloL                   | -                                             | an abbreviation for a term; hyloL_iff has the relation written out    |
| Rel.Lang.Tm.hyloStep                | -                                             | an abbreviation for a term; hyloStep_iff has the relation written out |
| Rel.Lang.Tm.hyloStep_iff            | Lang.Laws.AopA6_3.hyloStep_iff                | same                                                                  |
| Rel.Lang.Tm.hyloL_iff               | Lang.Laws.AopA6_3.hyloL_iff                   | same                                                                  |
| Rel.Lang.hyloSeed_iff               | Lang.Laws.AopA6_3.hyloSeed_iff                | same                                                                  |
| Rel.Lang.foldDen_nil_snoc           | Lang.Laws.AopA6_3.foldDen_nil_snoc            | same                                                                  |
| Rel.Lang.Tm.fold_nil_snoc_den       | Lang.Laws.AopA6_3.fold_nil_snoc               | same                                                                  |

## Rel.Lang.Laws.AopA6_6b_SortConcrete

| rel                           | ours                                              | statement                                              |
|-------------------------------|---------------------------------------------------|--------------------------------------------------------|
| Rel.Lang.Tm.snocRow           | -                                                 | a row of the primitive; Lang.Hom.snoc is the relation  |
| Rel.Lang.selectProviso_core   | Programs.Aop.A6_6b_SortConcrete.selectProviso     | at prod P 𝟙 and snoc                                   |
| Rel.Lang.Tm.selectProviso_den | Programs.Aop.A6_6b_SortConcrete.selectProviso     | same                                                   |
| Rel.Lang.Tm.selectionSort_den | Lang.Laws.AopA6_6b_SortConcrete.selectionSort     | same                                                   |
| Rel.Lang.pairwise_iff_drop    | Lang.Laws.AopA6_6b_SortConcrete.pairwise_iff_drop | a suffix is a member of suffixes, where rel drops k    |
| Rel.Lang.Tm.orderedBad        | Lang.Laws.AopA6_6b_SortConcrete.orderedBad        | same                                                   |
| Rel.Lang.Tm.orderedDef        | Lang.Laws.AopA6_6b_SortConcrete.orderedDef        | same                                                   |
| Rel.Lang.Tm.orderedDef_iff    | Lang.Laws.AopA6_6b_SortConcrete.orderedDef_iff    | asks for Decided Q                                     |
| Rel.Lang.foldDen_pairwise     | Lang.Laws.AopA6_6b_SortConcrete.orderedCata       | at the step of ordered; rel has any step that reads so |
| Rel.Lang.Tm.orderedCata_den   | Lang.Laws.AopA6_6b_SortConcrete.orderedCata       | same                                                   |

## Rel.Lang.Laws.AopA6_6e_Quicksort

| rel                      | ours                          | statement                                |
|--------------------------|-------------------------------|------------------------------------------|
| Rel.Lang.Tm.corDef       | -                             | the body or the call of a generated term |
| Rel.Lang.Tm.corCall_den  | Lang.PreludeLaws.dom_comp_cor | past a map; at 𝟙 it is rel's             |
| Rel.Lang.rdivDen_mem_iff | -                             | the row of the division read at a pair   |

## Rel.Lang.Laws.AopA6_TreeTip

| rel                          | ours               | statement                                                 |
|------------------------------|--------------------|-----------------------------------------------------------|
| Rel.Lang.PF.rel_ext          | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.Tm.gmapId_den       | Lang.Alpha.relator | its field map_id                                          |
| Rel.Lang.Tm.gmapComp_den     | Lang.Alpha.relator | its field map_comp                                        |
| Rel.Lang.PF.convIn           | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.PF.mapConv          | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.PF.convIn_den       | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.PF.mapConv_den      | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.PF.convTm_convIn    | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.PF.mapConv_lazyHead | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.PF.convTm_map       | -                  | the converse of a term, pushed inside F by the elaborator |
| Rel.Lang.Tm.gmapConv_den     | Lang.Alpha.relator | its field map_recip                                       |
| Rel.Lang.Tm.gmapMeet_den     | Lang.Alpha.relator | its field map_mono, at R ⊓ S ≤ R and R ⊓ S ≤ S            |
| Rel.Lang.Tm.gmapIdLax_den    | Lang.Alpha.relator | its field map_id                                          |

## Rel.Lang.Laws.AopA7_1

| rel                                 | ours                                  | statement                                               |
|-------------------------------------|---------------------------------------|---------------------------------------------------------|
| Rel.Lang.Tm.setMemId_iff            | Lang.Laws.Prog.member_iff             | same                                                    |
| Rel.Lang.Tm.singletonMapCompLb_den  | Programs.Aop.A7_1.singletonMapCompLb  | same                                                    |
| Rel.Lang.Tm.lamCompLb_den           | Programs.Aop.A7_1.lamCompLb           | same                                                    |
| Rel.Lang.Tm.bigUnionCompLb_den      | Programs.Aop.A7_1.bigUnionCompLb      | same                                                    |
| Rel.Lang.Tm.memLeftDivEq_den        | Programs.Aop.A7_1.memLeftDivEq        | at the members of a set; rel divides by those of a list |
| Rel.Lang.Tm.estPairTest_den         | Lang.Laws.Prog.est_cor                | same                                                    |
| Rel.Lang.Tm.lamCompEst_den          | Lang.Laws.Prog.lamEst                 | same                                                    |
| Rel.Lang.Tm.lamCompEstContext_den   | Lang.Laws.AopA7_1.lamCompEstContext   | without the premise that Λ is entire                    |
| Rel.Lang.Tm.singletonMapCompEst_den | Programs.Aop.A7_1.singletonMapCompEst | same                                                    |
| Rel.Lang.Tm.powerRelMapCompEst_den  | Lang.Laws.AopA7_1.powerRelMapCompEst  | same                                                    |

## Rel.Lang.Laws.AopA7_2

| rel                                      | ours                                       | statement                                                                             |
|------------------------------------------|--------------------------------------------|---------------------------------------------------------------------------------------|
| Rel.Lang.greedyLe_den                    | Lang.Laws.AopA7_2.greedyLe                 | T ≤ S and S ° ≫ T ≤ (Q ⊔ 𝟙) ° in place of rel's least seed and step, over any relator |
| Rel.Lang.Tm.greedy_den                   | Lang.Laws.AopA7_2.greedy                   | same                                                                                  |
| Rel.Lang.Tm.den_lam_eq                   | -                                          | unfolds the denotation of a term                                                      |
| Rel.Lang.Tm.mem_den                      | -                                          | unfolds the denotation of a term                                                      |
| Rel.Lang.Tm.fmapEstCompLeFmapEpsComp_den | Programs.Aop.A7_2.fmapEstCompLeFmapEpsComp | same                                                                                  |
| Rel.Lang.distributesOfPres_core          | Lang.Laws.AopA7_2.distributesOfPres        | same                                                                                  |
| Rel.Lang.Tm.distributesOfPres_den        | Lang.Laws.AopA7_2.distributesOfPres        | same                                                                                  |

## Rel.Lang.Laws.AopA7_3_Party

| rel                              | ours                                     | statement                   |
|----------------------------------|------------------------------------------|-----------------------------|
| Rel.Lang.Tm.prodR                | -                                        | an abbreviation for a term  |
| Rel.Lang.Tm.prodC                | -                                        | an abbreviation for a term  |
| Rel.Lang.Tm.prodC_den            | Lang.Laws.Prog.prodRecip                 | same                        |
| Rel.Lang.Tm.crossId              | -                                        | an abbreviation for a term  |
| Rel.Lang.Tm.chooseT              | -                                        | an abbreviation for a term  |
| Rel.Lang.Tm.chooseRMonotonic_den | Programs.Aop.A7_3_Party.chooseRMonotonic | same                        |
| Rel.Lang.Tm.fmapT                | -                                        | an abbreviation for a term  |
| Rel.Lang.branchMonotonic_core    | Lang.Laws.AopA7_3_Party.branchMonotonic  | same                        |
| Rel.Lang.prodRConvOutr_core      | Lang.Laws.Prog.prodCompSnd               | at R °                      |
| Rel.Lang.excludeMonotonic_core   | Lang.Laws.AopA7_3_Party.excludeMonotonic | same                        |
| Rel.Lang.pairMonotonic_core      | Lang.Laws.AopA7_3_Party.pairMonotonic    | same                        |
| Rel.Lang.Tm.branchMonotonic_den  | Lang.Laws.AopA7_3_Party.branchMonotonic  | same                        |
| Rel.Lang.Tm.prodRConvOutr_den    | Lang.Laws.Prog.prodCompSnd               | at R °                      |
| Rel.Lang.Tm.includeMonotonic_den | Lang.Laws.AopA7_3_Party.branchMonotonic  | at g = π₂, with prodCompSnd |
| Rel.Lang.Tm.excludeMonotonic_den | Lang.Laws.AopA7_3_Party.excludeMonotonic | same                        |
| Rel.Lang.Tm.pairMonotonic_den    | Lang.Laws.AopA7_3_Party.pairMonotonic    | same                        |
| Rel.Lang.Tm.partyMono_den        | Programs.Aop.A7_3_Party.partyMono        | same                        |
| Rel.Lang.Tm.graphLeLamEst_den    | Lang.Laws.AopA7_3_Party.graphLeLamEst    | same                        |

## Rel.Lang.Laws.AopA7_7_Filter

| rel                           | ours                                   | statement                                                   |
|-------------------------------|----------------------------------------|-------------------------------------------------------------|
| Rel.Lang.filtStepNil          | Lang.Laws.Prog.foldR_nil               | same                                                        |
| Rel.Lang.filtStepCons         | Lang.Laws.Prog.foldR_cons              | same                                                        |
| Rel.Lang.filtSubseq_fix       | Lang.Laws.AopA7_7_Filter.filterAlgComm | same                                                        |
| Rel.Lang.filtRanNil           | -                                      | the seed of a fold is a relation from one here, without ran |
| Rel.Lang.Tm.subseqC           | -                                      | an abbreviation for a term                                  |
| Rel.Lang.Tm.filtStep          | -                                      | an abbreviation for a term                                  |
| Rel.Lang.Tm.closedNil_iff     | -                                      | the seed of a fold is a relation from one here, without ran |
| Rel.Lang.Tm.nil_iff           | -                                      | unfolds the denotation of a term                            |
| Rel.Lang.Tm.filtStep_iff      | -                                      | unfolds the denotation of a term                            |
| Rel.Lang.Tm.subseqStep_iff    | -                                      | unfolds the denotation of a term                            |
| Rel.Lang.Tm.filterAlgComm_den | Lang.Laws.AopA7_7_Filter.filterAlgComm | same                                                        |
| Rel.Lang.Tm.keepFst           | -                                      | an abbreviation for a term                                  |
| Rel.Lang.Tm.keepFst_iff       | -                                      | unfolds the denotation of a term                            |
| Rel.Lang.Tm.filterMono_den    | Programs.Aop.A7_7_Filter.filterMono    | same                                                        |

## Rel.Lang.Laws.AopA7_7_TakeWhile

| rel                         | ours                                           | statement                                                        |
|-----------------------------|------------------------------------------------|------------------------------------------------------------------|
| Rel.Prog.discNil            | Lang.Laws.AopA7_7_TakeWhile.discNil            | same                                                             |
| Rel.Prog.prefC              | Lang.Laws.AopA7_7_TakeWhile.prefC              | same                                                             |
| Rel.Prog.nil_iff            | Lang.Laws.AopA7_7_TakeWhile.nil_iff            | same                                                             |
| Rel.Prog.prefC_nil          | Lang.Laws.AopA7_7_TakeWhile.prefC_nil          | same                                                             |
| Rel.Prog.prefC_cons         | Lang.Laws.AopA7_7_TakeWhile.prefC_cons         | same                                                             |
| Rel.Prog.prefC_nilAll       | Lang.Laws.AopA7_7_TakeWhile.prefC_nilAll       | same                                                             |
| Rel.Prog.twStep_iff         | -                                              | no proof of ours uses it: the step of takewhile read at elements |
| Rel.Prog.prefix_iff         | Lang.Laws.AopA7_7_TakeWhile.prefix_iff         | same                                                             |
| Rel.Prog.idLePrefix         | Lang.Laws.AopA7_7_TakeWhile.idLePrefix         | same                                                             |
| Rel.Prog.nilAt              | Lang.Laws.AopA7_7_TakeWhile.nilAt              | same                                                             |
| Rel.Prog.consPrefixRecip    | Lang.Laws.AopA7_7_TakeWhile.consPrefixRecip    | same                                                             |
| Rel.Prog.prefixNil          | Lang.Laws.AopA7_7_TakeWhile.prefixNil          | same                                                             |
| Rel.Prog.prefixCons         | Lang.Laws.AopA7_7_TakeWhile.prefixCons         | same                                                             |
| Rel.Prog.prefixPrefC        | Lang.Laws.AopA7_7_TakeWhile.prefixPrefC        | same                                                             |
| Rel.Prog.takewhileNil       | Lang.Laws.AopA7_7_TakeWhile.takewhileNil       | same                                                             |
| Rel.Prog.takewhileCons      | Lang.Laws.AopA7_7_TakeWhile.takewhileCons      | same                                                             |
| Rel.Prog.takewhileAlg       | Lang.Laws.AopA7_7_TakeWhile.takewhileAlg       | same                                                             |
| Rel.Prog.takewhileMonoDisc  | Lang.Laws.AopA7_7_TakeWhile.takewhileMonoDisc  | same                                                             |
| Rel.Prog.takewhileMonoSlide | Lang.Laws.AopA7_7_TakeWhile.takewhileMonoSlide | same                                                             |
| Rel.Prog.nilTop             | Lang.Laws.AopA7_7_TakeWhile.nil_iff            | read at both sides                                               |
| Rel.Prog.nilKeep            | Lang.Laws.AopA7_7_TakeWhile.nilKeep            | same                                                             |
| Rel.Prog.takewhileSimple    | Lang.Laws.AopA7_7_TakeWhile.takewhileSimple    | same                                                             |
| Rel.Prog.suffix_iff         | Lang.Laws.AopA7_7_TakeWhile.suffix_iff         | same                                                             |
| Rel.Prog.lamSuffixEntire    | Lang.Laws.AopA7_7_TakeWhile.lamSuffixEntire    | same                                                             |
| Rel.Prog.sumNil             | Lang.Laws.AopA7_7_TakeWhile.sumNil             | same                                                             |
| Rel.Prog.geqTrans           | Lang.Laws.AopA7_7_TakeWhile.geqTrans           | same                                                             |
| Rel.Prog.prefixSumMax       | Lang.Laws.AopA7_7_TakeWhile.prefixSumMax       | same                                                             |
| Rel.Prog.scanFold_iff       | Lang.Laws.AopA7_7_TakeWhile.scanFold_iff       | asks for dom ⦇ e │ f ⦈ʳ ≡ 𝟙 too                                  |
| Rel.Prog.scanLemma          | Lang.Laws.AopA7_7_TakeWhile.scanLemma          | same                                                             |
| Rel.Prog.lamEstSimple       | Lang.Laws.AopA7_7_TakeWhile.lamEstSimple       | same                                                             |
| Rel.Prog.lamEst_iff_of      | Lang.Laws.AopA7_7_TakeWhile.lamEst_iff_of      | same                                                             |
| Rel.Prog.geqAntisym         | Lang.Laws.AopA7_7_TakeWhile.geqAntisym         | same                                                             |
| Rel.Prog.geqTotal           | Lang.Laws.AopA7_7_TakeWhile.geqTotal           | same                                                             |
| Rel.Prog.snoc_iff           | Lang.Laws.AopA7_7_TakeWhile.snoc_iff           | same                                                             |
| Rel.Prog.snocEntire         | Lang.Laws.AopA7_7_TakeWhile.snocEntire         | same                                                             |
| Rel.Prog.consEntire         | Lang.Laws.AopA7_7_TakeWhile.consEntire         | same                                                             |
| Rel.Prog.consSimple         | Lang.Laws.AopA7_7_TakeWhile.consSimple         | same                                                             |
| Rel.Prog.snocSimple         | Lang.Laws.AopA7_7_TakeWhile.snocSimple         | same                                                             |
| Rel.Prog.snocInj            | Lang.Laws.AopA7_7_TakeWhile.snocInj            | same                                                             |
| Rel.Prog.termCutR_          | Lang.Laws.AopA7_7_TakeWhile.cutR               | a definition; a local notation in rel                            |
| Rel.Prog.cutIff             | Lang.Laws.AopA7_7_TakeWhile.cutIff             | same                                                             |
| Rel.Prog.properPrefixIff    | Lang.Laws.AopA7_7_TakeWhile.properPrefixIff    | same                                                             |
| Rel.Prog.cutLastIff         | Lang.Laws.AopA7_7_TakeWhile.cutLastIff         | same                                                             |
| Rel.Prog.cutLam             | Lang.Laws.AopA7_7_TakeWhile.cutLam             | asks for Decided P                                               |
| Rel.Prog.cutShortest        | Lang.Laws.AopA7_7_TakeWhile.cutShortest        | asks for Decided P                                               |

## Rel.Lang.Laws.AopA9_1

| rel                           | ours                         | statement                |
|-------------------------------|------------------------------|--------------------------|
| Rel.Lang.Tm.presOfCost_den    | -                            | no proof of ours uses it |
| Rel.Lang.Tm.presInContext_den | Core.Initial.pres_in_context | same                     |

## Rel.Lang.Laws.AopA9_2_Edit

| rel                               | ours                                     | statement                                    |
|-----------------------------------|------------------------------------------|----------------------------------------------|
| Rel.Lang.editStep                 | Lang.Laws.AopA9_2_Edit.editStep          | same                                         |
| Rel.Lang.dropStep                 | Lang.Laws.AopA9_2_Edit.dropStep          | same                                         |
| Rel.Lang.dropFold_fst             | Lang.Laws.AopA9_2_Edit.dropFold_fst      | same                                         |
| Rel.Lang.editDrop_core            | Lang.Laws.AopA9_2_Edit.editDrop_core     | same                                         |
| Rel.Lang.foldrDen_fun             | Lang.Laws.AopA9_2_Edit.foldrDen_fun      | same                                         |
| Rel.Lang.Tm.foldrRan_fun          | Lang.Laws.AopA9_2_Edit.foldrDen_fun      | the seed is a relation from one, without ran |
| Rel.Lang.Tm.nilPairSeed_iff       | -                                        | unfolds the denotation of a term             |
| Rel.Lang.Tm.editStepT             | -                                        | an abbreviation for a term                   |
| Rel.Lang.Tm.dropStepT             | -                                        | an abbreviation for a term                   |
| Rel.Lang.Tm.editStepT_iff         | -                                        | unfolds the denotation of a term             |
| Rel.Lang.Tm.dropStepT_iff         | -                                        | unfolds the denotation of a term             |
| Rel.Lang.dropFold_cons            | Lang.Laws.AopA9_2_Edit.dropFold_cons     | same                                         |
| Rel.Lang.dropStepS                | Lang.Laws.AopA9_2_Edit.dropStepS         | same                                         |
| Rel.Lang.dropFoldS_fst            | Lang.Laws.AopA9_2_Edit.dropFoldS_fst     | same                                         |
| Rel.Lang.editDropS_core           | Lang.Laws.AopA9_2_Edit.editDropS_core    | same                                         |
| Rel.Lang.Tm.dropStepST            | -                                        | an abbreviation for a term                   |
| Rel.Lang.Tm.dropStepST_iff        | -                                        | unfolds the denotation of a term             |
| Rel.Lang.iterSuffix               | Lang.Laws.AopA9_2_Edit.iterSuffix        | same                                         |
| Rel.Lang.editTgtStep_rel          | Lang.Laws.AopA9_2_Edit.editTgtStep       | same                                         |
| Rel.Lang.editSrcStep_rel          | Lang.Laws.AopA9_2_Edit.editSrcStep       | same                                         |
| Rel.Lang.editDropTgt_rel          | Lang.Laws.AopA9_2_Edit.editDropTgt       | same                                         |
| Rel.Lang.dropTgtLe_rel            | Lang.Laws.AopA9_2_Edit.dropTgtLe         | same                                         |
| Rel.Lang.editSuffixRight_rel      | Lang.Laws.AopA9_2_Edit.editSuffixRight   | the premise is W ≤ prod suffix suffix        |
| Rel.Lang.editSuffixLeft_rel       | Lang.Laws.AopA9_2_Edit.editSuffixLeft    | the premise is W ≤ prod suffix suffix        |
| Rel.Lang.editVrecip_rel           | Lang.Laws.AopA9_2_Edit.editVrecip        | same                                         |
| Rel.Lang.editV_rel                | Lang.Laws.AopA9_2_Edit.editV             | same                                         |
| Rel.Lang.editThinCondition_rel    | Lang.Laws.AopA9_2_Edit.editThinCondition | same                                         |
| Rel.Lang.Tm.nilPairSeed_any       | -                                        | unfolds the denotation of a term             |
| Rel.Lang.Tm.editF                 | -                                        | an abbreviation for a term                   |
| Rel.Lang.Tm.editDropTgt_den       | Lang.Laws.AopA9_2_Edit.editDropTgt       | same                                         |
| Rel.Lang.Tm.editTailSnd_den       | Lang.Laws.AopA9_2_Edit.editDropTgt       | followed by comp_mono at the second premise  |
| Rel.Lang.Tm.dropTgtLe_den         | Lang.Laws.AopA9_2_Edit.dropTgtLe         | same                                         |
| Rel.Lang.Tm.editSuffixRight_den   | Lang.Laws.AopA9_2_Edit.editSuffixRight   | the premise is W ≤ prod suffix suffix        |
| Rel.Lang.Tm.editSuffixLeft_den    | Lang.Laws.AopA9_2_Edit.editSuffixLeft    | the premise is W ≤ prod suffix suffix        |
| Rel.Lang.Tm.editVrecip_den        | Lang.Laws.AopA9_2_Edit.editVrecip        | same                                         |
| Rel.Lang.Tm.editV_den             | Lang.Laws.AopA9_2_Edit.editV             | same                                         |
| Rel.Lang.Tm.editThinCondition_den | Lang.Laws.AopA9_2_Edit.editThinCondition | same                                         |
| Rel.Lang.edit_mono                | Lang.Laws.AopA9_2_Edit.edit_mono         | same                                         |

## Rel.Lang.Laws.AopA9_3_Bracket

| rel                    | ours                             | statement |
|------------------------|----------------------------------|-----------|
| Rel.Lang.Tm.gFnInl_den | Core.Allegory.Model.Obj.inl_junc | same      |

## Rel.Lang.Laws.AopA9_4_Code

| rel                              | ours                                    | statement                                                        |
|----------------------------------|-----------------------------------------|------------------------------------------------------------------|
| Rel.Lang.Tm.snocBi               | -                                       | an abbreviation for a term; the relation is liftRel 𝟙 (prod V U) |
| Rel.Lang.Tm.snocBi_comp_den      | Lang.Laws.AopA9_4_Code.snocBi_comp      | same                                                             |
| Rel.Lang.Tm.snocBi_comp_left_den | Lang.Laws.AopA9_4_Code.snocBi_comp_left | same                                                             |

## Rel.Lang.Laws.AopS2_10

| rel                                    | ours                                   | statement |
|----------------------------------------|----------------------------------------|-----------|
| Rel.Lang.fun_of_simple                 | Core.Allegory.simple_out               | same      |
| Rel.Lang.Tm.recip_inter_den            | Core.Allegory.Basic.Allegory.recip_inf | same      |
| Rel.Lang.Tm.recip_mono_den             | Core.Cat.RelOver.recip_mono            | same      |
| Rel.Lang.Tm.dom_inter_den              | Lang.Laws.Prog.domInter                | same      |
| Rel.Lang.Tm.eq_of_le_entire_simple_den | Programs.Aop.S2_10.eqOfLeEntireSimple  | same      |

## Rel.Lang.Laws.AopS2_40

| rel                          | ours                      | statement |
|------------------------------|---------------------------|-----------|
| Rel.Lang.Tm.lam_simple_den   | Lang.Laws.Prog.lamSimple  | same      |
| Rel.Lang.Tm.lam_id_monic_den | Lang.Laws.Prog.lamIdMonic | same      |
| Rel.Lang.Tm.lam_of_map_den   | Lang.Laws.Prog.lamOfMap   | same      |

## Rel.Lang.Laws.Bag

| rel                    | ours                        | statement                                    |
|------------------------|-----------------------------|----------------------------------------------|
| Rel.Lang.bagify_entire | Lang.Laws.Bag.bagify_entire | same                                         |
| Rel.Lang.bagify_simple | Lang.Laws.Bag.bagify_simple | same                                         |
| Rel.Lang.bagify_surj   | Lang.Laws.Bag.bagify_surj   | same                                         |
| Rel.Lang.bagify_perm   | Lang.Laws.Bag.bagify_perm   | same                                         |
| Rel.Lang.snag_den      | Lang.Laws.Bag.snag_den      | the bag with a put in is ⟨ π₂ │ π₁ ⟩ ≫ bcons |

## Rel.Lang.Laws.Cylinder

| rel                              | ours                            | statement                                |
|----------------------------------|---------------------------------|------------------------------------------|
| Rel.Lang.Tm.nonEmptyCall         | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.nonEmptyBody_den     | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.nonEmptyCall_den     | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.nonEmptyConvCall     | -                               | the body or the call of a generated term |
| Rel.Lang.alTm                    | -                               | the body or the call of a generated term |
| Rel.Lang.alConvTm                | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.nonEmptyConvCall_den | -                               | the body or the call of a generated term |
| Rel.Lang.alTm_inl                | -                               | the body or the call of a generated term |
| Rel.Lang.alTm_inr                | -                               | the body or the call of a generated term |
| Rel.Lang.alConvTm_iff            | -                               | the body or the call of a generated term |
| Rel.Lang.toList_toNonEmpty_den   | Lang.Laws.Prog.toListToNonEmpty | same                                     |
| Rel.Lang.toNonEmpty_toList_den   | Lang.Laws.Prog.toNonEmptyToList | same                                     |
| Rel.Lang.Tm.Fcomp_den            | Lang.Laws.Prog.mapL_comp        | same                                     |
| Rel.Lang.Tm.upBody               | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.upCall               | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.downBody             | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.downCall             | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.upCall_den           | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.downCall_den         | -                               | the body or the call of a generated term |
| List.Forall₂.snoc_right          | Lang.Laws.Prog.unsnocL          | same                                     |
| Rel.Lang.ranNil                  | -                               | the body or the call of a generated term |
| Rel.Lang.Tm.tauEstPt_den         | Lang.Laws.Prog.tauEstPt         | same                                     |

## Rel.Lang.Laws.Ecomp

| rel                | ours                      | statement            |
|--------------------|---------------------------|----------------------|
| Rel.Lang.EDen_comp | Lang.Laws.Prog.absorption | at S = elems ≫ ∋ ≫ S |

## Rel.Lang.Laws.Elems

| rel                         | ours                               | statement                                                   |
|-----------------------------|------------------------------------|-------------------------------------------------------------|
| Rel.Lang.set_ext            | AscOrder.lt_sorted_unique          | a set is its ascending list                                 |
| Rel.Lang.set_of_list        | Lang.Laws.Prog.setOf               | gives the set as data                                       |
| Rel.Lang.elemsDen_memDen    | Lang.Laws.Prog.member_iff          | same                                                        |
| Rel.Lang.elemsDen_comp_conv | Lang.Laws.Elems.elemsDen_comp_conv | same                                                        |
| Rel.Lang.elemsDen_conv_comp | Lang.Laws.Elems.elemsDen_conv_comp | same                                                        |
| Rel.Lang.lamDen_elems       | Lang.Laws.Elems.lamDen_elems       | same                                                        |
| Rel.Lang.lamDen_elems_assoc | Lang.Laws.Elems.lamDen_elems       | same                                                        |
| Rel.Lang.lamElems           | -                                  | a Lean simproc                                              |
| Rel.Lang.elemsDen_setify    | Core.Allegory.Power.eq_lam         | at f = 𝟙, with lamFusion                                    |
| Rel.Lang.setify_of_asc      | Lang.Den.lamSet_iff                | at T = ∋; AscOrder.lt_sorted_unique makes the two lists one |
| Rel.Lang.lamDen_setify      | Core.Allegory.Power.eq_lam         | at f = 𝟙, with lamFusion, after Λ T                         |
| Rel.Lang.Tm.lam_elems_den   | Lang.Laws.Elems.lamDen_elems       | same                                                        |

## Rel.Lang.Laws.EstMap

| rel                    | ours                     | statement |
|------------------------|--------------------------|-----------|
| Rel.Lang.estMap_den    | Programs.Aop.A7_1.estMap | same      |
| Rel.Lang.Tm.estMap_den | Programs.Aop.A7_1.estMap | same      |

## Rel.Lang.Laws.EstPoly

| rel                              | ours                                            | statement                                                                                |
|----------------------------------|-------------------------------------------------|------------------------------------------------------------------------------------------|
| Rel.Lang.mapDen_exists           | Lang.Laws.Vec.f2ex                              | same                                                                                     |
| Rel.Lang.RotMoves                | -                                               | up ⊔ 𝟙 ⊔ down written out at two lists, for the count of moves_length                    |
| Rel.Lang.Tm.rotMoves_den         | -                                               | up ⊔ 𝟙 ⊔ down written out at two lists, for the count of moves_length                    |
| Rel.Lang.RotMoves.length_eq      | -                                               | a tuple has its length in its type here: moves is a relation from vec n A to P (vec n A) |
| Rel.Lang.Tm.upDom_den            | Lang.Laws.Prog.lamListedEntire                  | at Lang.Laws.Vec.listed-up                                                               |
| Rel.Lang.Tm.downDom_den          | Lang.Laws.Prog.lamListedEntire                  | at Lang.Laws.Vec.listed-down                                                             |
| Rel.Lang.Tm.moves_length         | -                                               | a tuple has its length in its type here: moves is a relation from vec n A to P (vec n A) |
| Rel.Lang.Tm.transE               | -                                               | an abbreviation for a term                                                               |
| Rel.Lang.Tm.transStep            | -                                               | an abbreviation for a term                                                               |
| Rel.Lang.Tm.transCall            | -                                               | an abbreviation for a term                                                               |
| Rel.Lang.Tm.transCall_iff        | -                                               | unfolds the denotation of a call                                                         |
| Rel.Lang.TransCols               | Lang.Laws.Vec.TSpec                             | on tuples of one length                                                                  |
| Rel.Lang.TransCols.unique        | Lang.Laws.Vec.transSpec                         | on tuples of one length: the fold says TSpec, which determines the sets                  |
| Rel.Lang.Tm.transSeed            | -                                               | an abbreviation for a term                                                               |
| Rel.Lang.Tm.transStep_iff        | Lang.Laws.Vec.transSpec                         | on tuples of one length: the fold says TSpec, which determines the sets                  |
| Rel.Lang.Tm.transCols_of_fold    | Lang.Laws.Vec.transSpec                         | on tuples of one length: the fold says TSpec, which determines the sets                  |
| Rel.Lang.Tm.transFold_exists     | Lang.Laws.Vec.transTotal                        | on tuples of one length                                                                  |
| Rel.Lang.Tm.transFold_iff        | Lang.Laws.Vec.transDen                          | on tuples of one length                                                                  |
| Rel.Lang.Tm.transLax_den         | Lang.Laws.Vec.transLax                          | on tuples of one length; followed by movesLax                                            |
| Rel.Lang.Tm.nonEmptyMap          | -                                               | an abbreviation for a term; the relation is sect                                         |
| Rel.Lang.Tm.nonEmptyLaxFold_den  | Lang.Laws.Prog.foldLax                          | same                                                                                     |
| Rel.Lang.Tm.setifyLaxP_den       | Lang.Laws.Vec.setifyLaxP                        | same                                                                                     |
| Rel.Lang.Tm.collectEst_den       | Lang.Laws.Prog.mapEstSetify                     | same                                                                                     |
| Rel.Lang.Tm.nComp_den            | Lang.Laws.Vec.N_comp                            | same                                                                                     |
| Rel.Lang.Tm.nMono_den            | Lang.Laws.Prog.vecRelator                       | its field map_mono                                                                       |
| Rel.Lang.Tm.nConv_den            | Lang.Laws.Prog.vecRelator                       | its field map_recip                                                                      |
| Rel.Lang.Tm.cpTotal_den          | Lang.Laws.Prog.lamSectDom                       | same                                                                                     |
| Rel.Lang.Tm.alImage_den          | Core.Allegory.PowerLaws.powerRel_le_existsImage | for any simple relation, as powerRel T ≤ E T                                             |
| Rel.Lang.Tm.alImageLift_den      | -                                               | the law of alImage_den below mapL, for a rewriting step of the generated term            |
| Rel.Lang.Tm.consNonEmpty_den     | Lang.Laws.Prog.fmapNonEmpty                     | with consNat for cons                                                                    |
| Rel.Lang.Tm.alpha713Set_den      | Lang.Laws.Vec.alpha713                          | on L⁺ A, whose lists are not empty by their type                                         |
| Rel.Lang.Tm.alpha713NonEmpty_den | Lang.Laws.Vec.alpha713                          | on L⁺ A, whose lists are not empty by their type                                         |

## Rel.Lang.Laws.EstUnion

| rel                        | ours                             | statement                                   |
|----------------------------|----------------------------------|---------------------------------------------|
| Rel.Lang.exists_max        | Lang.Laws.EstUnion.exists_max    | same                                        |
| Rel.Lang.estDen_iff'       | Lang.Laws.Prog.member_iff        | the definition of est, read on the members  |
| Rel.Lang.est_union_ext     | Lang.Laws.EstUnion.est_union_ext | same                                        |
| Rel.Lang.estUnion_den      | Lang.Laws.EstUnion.estUnion_den  | asks for Decided T; without the premise hex |
| Rel.Lang.Tm.estUnionAt_den | Lang.Laws.EstUnion.estUnion_den  | asks for Decided T; without the premise hex |

## Rel.Lang.Laws.Eunion

| rel                    | ours                           | statement                                                              |
|------------------------|--------------------------------|------------------------------------------------------------------------|
| Rel.Lang.EDen_iff      | Lang.Laws.Prog.lam_iff         | same                                                                   |
| Rel.Lang.pw_tie_free   | Run.Order.key_inj              | every key is injective here, so no list is asked for                   |
| Rel.Lang.pw_eq         | AscOrder.lt_sorted_unique      | same                                                                   |
| Rel.Lang.arr_key_inj   | Run.Order.key_inj              | every key is injective here                                            |
| Rel.Lang.lt_trans'     | Run.Order.lt_trans             | same                                                                   |
| Rel.Lang.ins_pw        | Lang.Laws.Eunion.ins_pw        | same                                                                   |
| Rel.Lang.sort_pw       | Lang.Laws.Prog.setOf           | every key is injective here, so nothing is asked of the list           |
| Rel.Lang.lamDen_unique | Lang.Laws.Prog.lamSimple       | as Λ R ° ≫ Λ R ≤ 𝟙                                                     |
| Rel.Lang.images        | -                              | a step of EDen_comp; ours is absorption, whose proof reads the one set |
| Rel.Lang.EDen_union    | Lang.Laws.Prog.Eunion          | same                                                                   |
| Rel.Lang.Tm.Eunion_den | Lang.Laws.Prog.Eunion          | same                                                                   |
| Rel.Lang.lamDen_total  | Lang.Laws.Eunion.lamDen_total  | asks to decide T a b; it gives the set as data                         |
| Rel.Lang.arr_lt_append | Lang.Laws.Eunion.arr_lt_append | same                                                                   |
| Rel.Lang.arr_lt_take   | Lang.Laws.Eunion.arr_lt_take   | same                                                                   |
| Rel.Lang.lamDen_eq     | Lang.Laws.Eunion.lamDen_eq     | same                                                                   |
| Rel.Lang.lamDen_inits  | Lang.Laws.Eunion.lamDen_inits  | the prefixes are the recursion inits                                   |

## Rel.Lang.Laws.Fam

| rel              | ours                  | statement                                          |
|------------------|-----------------------|----------------------------------------------------|
| Rel.Prog.fibIso  | Lang.Laws.Fam.fibIso  | the order of families is written out at each index |
| Rel.Prog.fibFam  | Lang.Laws.Fam.fibFam  | same                                               |
| Rel.Prog.famMono | Lang.Laws.Fam.famMono | the order of families is written out at each index |
| Rel.Prog.famInf  | Lang.Laws.Fam.famInf  | same                                               |

## Rel.Lang.Laws.FoldUP

| rel                           | ours                                                 | statement                                                                          |
|-------------------------------|------------------------------------------------------|------------------------------------------------------------------------------------|
| Rel.Lang.foldF                | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldrF               | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldC                | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldrC               | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldH                | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldrH               | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldStep_eq          | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldrStep_eq         | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.foldWf               | -                                                    | Lean's well-founded recursion; the recursion here is on the list                   |
| Rel.Lang.foldrWf              | -                                                    | Lean's well-founded recursion; the recursion here is on the list                   |
| Rel.Lang.listSnoc             | Lang.Laws.FoldUP.listSnoc                            | same                                                                               |
| Rel.Lang.listSnocCp           | -                                                    | no proof of ours uses it: an instance of Core.Initial.ListCp                       |
| Rel.Lang.inl_cpL              | Core.Allegory.graph_comp                             | both sides are the graph of one function                                           |
| Rel.Lang.inr_cpL              | Core.Allegory.graph_comp, Lang.Laws.Count.mapL_graph | both sides are the graph of one function                                           |
| Rel.Lang.listCons             | Lang.Laws.FoldUP.listCons                            | same                                                                               |
| Rel.Lang.foldUP               | Lang.Laws.FoldUP.listSnoc                            | its fold_cancel and fold_unique, with foldLInitial                                 |
| Rel.Lang.fold_eq_hylo         | Core.Initial.fold_eq_mu                              | at listSnoc; asks for a Decided fold                                               |
| Rel.Lang.foldDen_eq_fold      | Lang.Laws.FoldUP.foldLInitial                        | same                                                                               |
| Rel.Lang.foldr_eq_hylo        | Core.Initial.fold_eq_mu                              | at listCons; asks for a Decided fold                                               |
| Rel.Lang.foldrDen_eq_fold     | Lang.Laws.FoldUP.foldrInitial                        | same                                                                               |
| Rel.Lang.Tm.closedNil         | -                                                    | an abbreviation for a term                                                         |
| Rel.Lang.Tm.closedNil_den     | -                                                    | the seed of a fold is a relation from one here, without ran                        |
| Rel.Lang.foldSeed_den         | -                                                    | the seed of a fold is a relation from one here, without ran                        |
| Rel.Lang.pairComp_den         | Core.Relator.rpair_comp_eq_rprodMap                  | same                                                                               |
| Rel.Lang.fold1StepDen         | Lang.Laws.Prog.from-last                             | same                                                                               |
| Rel.Lang.fold1Den             | Programs.Prelude.Words.fold1                         | same                                                                               |
| Rel.Lang.fold1StepDen_iff     | Lang.Laws.Prog.fold1Row                              | same                                                                               |
| Rel.Lang.fold1Den_inl         | Lang.Laws.Prog.fold1Tag                              | one statement for every list                                                       |
| Rel.Lang.fold1Den_nil         | Lang.Laws.Prog.fold1Tag                              | one statement for every list                                                       |
| Rel.Lang.fold1Den_cons        | Lang.Laws.Prog.fold1Tag                              | one statement for every list                                                       |
| Rel.Lang.fold1Den_tau         | Lang.Laws.Prog.fold1Tau                              | same                                                                               |
| Rel.Lang.fold1Den_unique      | Lang.Laws.Prog.fold1UP                               | same                                                                               |
| Rel.Lang.fold1Den_UP          | Lang.Laws.Prog.fold1UP                               | same                                                                               |
| Rel.Lang.fold1Den_nonEmpty    | Lang.Laws.Prog.fold1NonEmpty                         | same                                                                               |
| Rel.Lang.fold1Den_consNE      | Lang.Laws.Prog.fold1Cons                             | same                                                                               |
| Rel.Lang.fold1Den_fmap        | Lang.Laws.Prog.fold1Fmap                             | same                                                                               |
| Rel.Lang.fold1Den_lax         | Lang.Laws.Prog.fold1Lax                              | same                                                                               |
| Rel.Lang.alphaNonEmptyEl_inj  | Lang.Laws.Prog.alAlConv                              | same                                                                               |
| Rel.Lang.alphaNonEmptyEl_onto | Lang.Laws.Prog.alConvAl                              | same                                                                               |
| Rel.Lang.plusF                | -                                                    | the polynomial functor and its algebra as codes; summand and comp give the relator |
| Rel.Lang.plusWf               | -                                                    | Lean's well-founded recursion; the recursion here is on the list                   |
| Rel.Lang.listPlus             | Lang.Laws.Prog.listPlus                              | same                                                                               |
| Rel.Lang.listPlusCp           | -                                                    | no proof of ours uses it: an instance of Core.Initial.ListCp                       |
| Rel.Lang.alphaParam           | Lang.Laws.Thinning.paramEl                           | same                                                                               |
| Rel.Lang.alphaParam_inj       | -                                                    | a step to the initiality of listParam, which is given here by its fold             |
| Rel.Lang.alphaParam_onto      | -                                                    | a step to the initiality of listParam, which is given here by its fold             |
| Rel.Lang.paramWf              | -                                                    | Lean's well-founded recursion; the recursion here is on the list                   |
| Rel.Lang.listParam            | Lang.Laws.Thinning.listParam                         | same                                                                               |

## Rel.Lang.Laws.GreedyFold

| rel                        | ours                              | statement                                  |
|----------------------------|-----------------------------------|--------------------------------------------|
| Rel.Lang.Extr              | Lang.Laws.GreedyFold.Extr         | same                                       |
| Rel.Lang.estDen_lam        | Lang.Laws.GreedyFold.estDen_lam   | same                                       |
| Rel.Lang.exists_ext        | Lang.Laws.EstUnion.exists_max     | asks for Q b b, where rel leaves out c = u |
| Rel.Lang.ext_step          | Lang.Laws.GreedyFold.ext_step     | same                                       |
| Rel.Lang.greedyFold_den    | Lang.Laws.GreedyFold.greedyFold   | same                                       |
| Rel.Lang.foldDen_extr      | Lang.Laws.GreedyFold.foldDen_extr | same                                       |
| Rel.Lang.greedyFoldL_den   | Lang.Laws.GreedyFold.greedyFoldL  | same                                       |
| Rel.Lang.qtDen_estQ        | Lang.Laws.PairTest.pairTest_back  | same                                       |
| Rel.Lang.Tm.greedyFold_den | Lang.Laws.GreedyFold.greedyFold   | same                                       |
| Rel.Prog.greedyFoldL       | Lang.Laws.GreedyFold.greedyFoldL  | same                                       |
| Rel.Prog.foldLCongr        | Lang.Laws.GreedyFold.foldLCongr   | same                                       |

## Rel.Lang.Laws.Iasc

| rel                             | ours                                  | statement                                       |
|---------------------------------|---------------------------------------|-------------------------------------------------|
| Rel.Prog.range_self_iff         | Lang.Laws.Iasc.range_iff              | off the diagonal too                            |
| Rel.Prog.dom_self_iff           | Lang.PreludeLaws.domIff               | same                                            |
| Rel.Prog.ran_self_iff           | -                                     | unfolding ran; no proof here names it           |
| Rel.Prog.lam_elems_comp         | -                                     | one step inside grade_iff here, with lam_iff    |
| Rel.Prog.gtRel                  | Lang.Laws.Iasc.gtRel                  | same                                            |
| Rel.Prog.gtRel_iff              | Lang.Laws.Iasc.gtRel_iff              | same                                            |
| Rel.Prog.succ_toInt_of_le_id    | Lang.Laws.Iasc.succ_toInt_of_le_id    | without 0 ≤ u                                   |
| Rel.Prog.lengthFold_toInt       | Lang.Laws.Iasc.lengthFold_toInt       | without length < 2^63                           |
| Rel.Prog.lengthFold_of_le       | Lang.Laws.Iasc.lengthFold_of_le       | same                                            |
| Rel.Prog.ltConvId               | Lang.Laws.Iasc.ltConvId               | same                                            |
| Rel.Prog.gradePerm              | Lang.Laws.Iasc.gradePerm              | same                                            |
| Rel.Prog.gradeIsPerm            | Lang.Laws.Iasc.gradeIsPerm            | same                                            |
| Rel.Prog.gradeAsc               | Lang.Laws.Iasc.gradeAsc               | same                                            |
| Rel.Prog.gradeAscCol            | Lang.Laws.Iasc.gradeAscCol            | asks for Decided (dom c), where rel uses choice |
| Rel.Prog.iascCorefl             | Lang.Laws.Iasc.iascCorefl             | same                                            |
| Rel.Prog.termGradeOf__          | Lang.Laws.Iasc.gradeOf                | a definition; a local notation in rel           |
| Rel.Prog.termKeyLt_             | Lang.Laws.Iasc.keyLt                  | a definition; a local notation in rel           |
| Rel.Prog.succ_toInt             | Lang.Laws.Iasc.succ_toInt             | same                                            |
| Rel.Prog.lengthFold_toInt_range | Lang.Laws.Iasc.lengthFold_toInt_range | same                                            |
| Rel.Prog.pairLt                 | Run.Order.lt_pair_iff                 | same                                            |
| Rel.Prog.keyLt_iff              | Lang.Laws.Iasc.keyLt_iff              | same                                            |
| Rel.Prog.gradeCount             | Lang.Laws.Iasc.gradeCount             | same                                            |
| Rel.Prog.gradeLt                | Lang.Laws.Iasc.gradeLt                | same                                            |
| Rel.Prog.gradeSimple            | Lang.Laws.Iasc.gradeSimple            | same                                            |
| Rel.Prog.gradeInj               | Lang.Laws.Iasc.gradeInj               | same                                            |
| Rel.Prog.gradeKey               | Lang.Laws.Iasc.gradeKey               | same                                            |

## Rel.Lang.Laws.LamTotal

| rel                      | ours                           | statement                                                       |
|--------------------------|--------------------------------|-----------------------------------------------------------------|
| Rel.Lang.fin_bv          | -                              | Lean carriers; Lang.Laws.LamTotal.fin_of_flat lists the objects |
| Rel.Lang.fin_of_surj     | -                              | Lean carriers; Lang.Laws.LamTotal.fin_of_flat lists the objects |
| Rel.Lang.fin_carrier     | -                              | Lean carriers; Lang.Laws.LamTotal.fin_of_flat lists the objects |
| Rel.Lang.Obj.fin_of_flat | Lang.Laws.LamTotal.fin_of_flat | the list is data                                                |
| Rel.Lang.lamDen_of_flat  | Lang.Laws.Prog.lamFlatEntire   | asks for Decided R                                              |
| Rel.Lang.Tm.fuseLam_den  | -                              | the rewriting of a term by the compiler                         |

## Rel.Lang.Laws.Lambek

| rel                          | ours                                                                | statement                                                                       |
|------------------------------|---------------------------------------------------------------------|---------------------------------------------------------------------------------|
| Rel.Lang.PF.join             | -                                                                   | rel holds a tree as the list of its labels, which these cut and join            |
| Rel.Lang.PF.split_join       | -                                                                   | rel holds a tree as the list of its labels, which these cut and join            |
| Rel.Lang.PF.join_split       | -                                                                   | rel holds a tree as the list of its labels, which these cut and join            |
| Rel.Lang.trees_eq            | -                                                                   | rel holds a tree as the list of its labels, which these cut and join            |
| Rel.Lang.PF.alpha_injective  | Lang.Laws.Lambek.alpha_injective                                    | same                                                                            |
| Rel.Lang.PF.alpha_surjective | Lang.Laws.Lambek.alpha_surjective                                   | same                                                                            |
| Rel.Lang.PF.alpha_bijective  | Lang.Laws.Lambek.alpha_injective, Lang.Laws.Lambek.alpha_surjective | the two halves                                                                  |
| Rel.Lang.PF.toEl_injective   | -                                                                   | a cast between the two types that rel has for the value of a polynomial functor |
| Rel.Lang.PF.el_eq            | -                                                                   | a cast between the two types that rel has for the value of a polynomial functor |
| Rel.Lang.PF.toEl_heq         | -                                                                   | a cast between the two types that rel has for the value of a polynomial functor |
| Rel.Lang.PF.map_den_cast     | -                                                                   | a cast between the two types that rel has for the value of a polynomial functor |
| Rel.Lang.PF.mem_split        | -                                                                   | rel holds a tree as the list of its labels, which these cut and join            |
| Rel.Lang.PF.alpha_wf         | -                                                                   | the induction on a tree is the eliminator of fix F                              |
| Rel.Lang.PF.initial          | Lang.Laws.Lambek.initial                                            | same                                                                            |
| Rel.Lang.PF.alphaDen_initial | -                                                                   | a cast between the two types that rel has for the value of a polynomial functor |
| Rel.Lang.Tm.cataBody_den     | -                                                                   | the denotation of the body of a generated term                                  |
| Rel.Lang.Tm.cataUP_den       | Lang.Laws.Lambek.initial                                            | its field fold_unique                                                           |

## Rel.Lang.Laws.ListDen

| rel                      | ours                                | statement                              |
|--------------------------|-------------------------------------|----------------------------------------|
| Rel.Lang.mapDen_graph    | Lang.Laws.Count.mapL_graph          | same                                   |
| Rel.Lang.foldDen_sublist | Lang.Laws.RemoveDup.Lists.subseqIff | at the seed nil and the step snoc ⊔ π₁ |

## Rel.Lang.Laws.ListFix

| rel                           | ours                                                                                   | statement                                                   |
|-------------------------------|----------------------------------------------------------------------------------------|-------------------------------------------------------------|
| Rel.Lang.ranRange             | Core.Allegory.Top.OrderTop.top_comp_ran_le, Core.Allegory.Top.OrderTop.le_top_comp_ran | the two inclusions, at the unit one                         |
| Rel.Lang.foldrDen_seed        | -                                                                                      | the seed of a fold is a relation from one here, without ran |
| Rel.Lang.nilDen_foldrDen      | Lang.Laws.Prog.foldRNil                                                                | same                                                        |
| Rel.Lang.consDen_foldrDen     | Lang.Laws.Prog.foldRCons                                                               | same                                                        |
| Rel.Lang.foldrDen_fusion_eq   | Lang.Laws.Prog.foldrFusion                                                             | same                                                        |
| Rel.Lang.consPrim_den         | -                                                                                      | unfolds the denotation of a row                             |
| Rel.Lang.Tm.foldrNil_den      | Lang.Laws.Prog.foldRNil                                                                | same                                                        |
| Rel.Lang.Tm.topNil_den        | Lang.Laws.Prog.topNil                                                                  | same                                                        |
| Rel.Lang.Tm.foldrCons_den     | Lang.Laws.Prog.foldRCons                                                               | same                                                        |
| Rel.Lang.Tm.foldr_fusion_den  | Lang.Laws.Prog.foldrFusion                                                             | same                                                        |
| Rel.Lang.Tm.typeFunctor_den   | Lang.Laws.Prog.typeFunctor                                                             | same                                                        |
| Rel.Lang.Tm.prodCross_den     | Lang.Laws.Prog.prodComp                                                                | the right side is prod R S, without the domains             |
| Rel.Lang.Tm.prodCrossR_den    | Lang.Laws.Prog.prodComp                                                                | the right side is prod R S, without the domains             |
| Rel.Lang.Tm.zipLax2_den       | Lang.Laws.Prog.zipLax                                                                  | same                                                        |
| Rel.Lang.Tm.zipLax_den        | Lang.Laws.Prog.zipLax                                                                  | at S = 𝟙                                                    |
| Rel.Lang.Tm.tauNat_den        | Lang.Laws.Prog.tauNat                                                                  | same                                                        |
| Rel.Lang.Tm.fold1Step         | -                                                                                      | an abbreviation for a term; the relation is fold1           |
| Rel.Lang.Tm.fold1Of           | -                                                                                      | an abbreviation for a term; the relation is fold1           |
| Rel.Lang.Tm.fold1Body         | -                                                                                      | an abbreviation for a term; the relation is fold1           |
| Rel.Lang.Tm.fold1Call         | -                                                                                      | an abbreviation for a term; the relation is fold1           |
| Rel.Lang.Tm.fold1Call_den     | -                                                                                      | unfolds the denotation of a term                            |
| Rel.Lang.Tm.fold1Of_den       | -                                                                                      | unfolds the denotation of a term                            |
| Rel.Lang.Tm.fold1Fmap_den     | Lang.Laws.Prog.fold1Fmap                                                               | same                                                        |
| Rel.Lang.Tm.fold1Lax_den      | Lang.Laws.Prog.fold1Lax                                                                | same                                                        |
| Rel.Lang.Tm.nonEmptyLax_den   | Lang.Laws.Prog.fold1Lax                                                                | the premise as one square for each summand                  |
| Rel.Lang.Tm.fold1NonEmpty_den | Lang.Laws.Prog.fold1NonEmpty                                                           | same                                                        |
| Rel.Lang.Tm.fold1Tau_den      | Lang.Laws.Prog.fold1Tau                                                                | same                                                        |
| Rel.Lang.Tm.fold1Cons_den     | Lang.Laws.Prog.fold1Cons                                                               | same                                                        |
| Rel.Lang.Tm.fold1UP_den       | Lang.Laws.Prog.fold1UP                                                                 | same                                                        |
| List.Forall₂.split_append     | Lang.Den.maps-split                                                                    | same                                                        |
| Rel.Lang.Tm.catNat_den        | Lang.Laws.Prog.catNat                                                                  | same                                                        |
| Rel.Lang.Tm.concatFold_den    | Lang.PreludeLaws.concat_graph                                                          | same                                                        |
| Rel.Lang.Tm.mapAll2           | -                                                                                      | unfolds the denotation of a row                             |
| Rel.Lang.Tm.headLax_den       | Lang.Laws.Prog.atLax                                                                   | at the position 0                                           |
| Rel.Lang.Tm.dropOneLax_den    | Lang.Laws.Prog.tailLax                                                                 | same                                                        |
| Rel.Lang.Tm.dropLastLax_den   | Lang.Laws.Prog.initLax                                                                 | same                                                        |
| Rel.Lang.Tm.lastLax_den       | Lang.Laws.Prog.lastLax                                                                 | same                                                        |
| Rel.Lang.Tm.catFork_den       | Programs.Aop.A5_2.pairProdMap, Lang.Laws.Prog.catNat                                   | the two laws one after the other                            |
| Rel.Lang.toListConv_den       | Lang.Hom.toNonEmpty                                                                    | toList ° by definition                                      |
| Rel.Lang.toNonEmptyConv_den   | Lang.Hom.toNonEmpty                                                                    | toList ° by definition                                      |
| Rel.Lang.Tm.fmapNonEmpty_den  | Lang.Laws.Prog.fmapNonEmpty                                                            | same                                                        |
| Rel.Lang.alConvAl_den         | Lang.Laws.Prog.alConvAl                                                                | same                                                        |
| Rel.Lang.alAlConv_den         | Lang.Laws.Prog.alAlConv                                                                | same                                                        |
| Rel.Lang.alBridge_den         | Lang.Laws.Prog.alBridge                                                                | same                                                        |

## Rel.Lang.Laws.Map

| rel                        | ours                      | statement                                                     |
|----------------------------|---------------------------|---------------------------------------------------------------|
| Rel.Lang.dom_of_entire     | Lang.Laws.Prog.dom_in     | same                                                          |
| Rel.Lang.simple_of_fun     | -                         | the premise R ° ≫ R ≤ 𝟙 read at its points                    |
| Rel.Lang.Tab.entire_of_one | -                         | a table of rows                                               |
| Rel.Lang.Tab.simple_of_one | -                         | a table of rows                                               |
| Rel.Lang.Tm.dom_single     | -                         | a table of rows                                               |
| Rel.Lang.tacticRows_decide | -                         | a table of rows                                               |
| Rel.Lang.Tab.mem_of_rep    | -                         | a table of rows                                               |
| Rel.Lang.Tm.corefl_tab     | -                         | a table of rows                                               |
| Rel.Lang.Tm.simple_tab     | -                         | a table of rows                                               |
| Rel.Lang.alpha_mapDen      | Lang.Laws.Prog.snocNat    | the nil leg is Lang.Laws.Prog.nilNat                          |
| Rel.Lang.mapDen_eq_fold    | Lang.Laws.Prog.fmapFusion | at ⦇ nil │ snoc ⦈, which is 𝟙; typeFunctor has the right fold |
| Rel.Lang.mapDen_foldDen    | Lang.Laws.Prog.fmapFusion | the seed is one ⟶ V                                           |

## Rel.Lang.Laws.MssEst

| rel                          | ours                            | statement                                                                                            |
|------------------------------|---------------------------------|------------------------------------------------------------------------------------------------------|
| Rel.Lang.Tm.estTest_den      | Lang.Laws.Prog.est_cor          | the test at a pair is a step of its proof                                                            |
| Rel.Lang.Tm.geq_den          | -                               | unfolds the denotation of a call or a table                                                          |
| Rel.Lang.Tm.sets_den         | -                               | the change from a set of sets to a list of lists in the generated term                               |
| Rel.Lang.Tm.geqTm            | -                               | an abbreviation for a term                                                                           |
| Rel.Lang.Tm.setsTm           | -                               | an abbreviation for a term                                                                           |
| Rel.Lang.tacticAtom_mem      | -                               | a tactic                                                                                             |
| Rel.Lang.estUnionSum_den     | Lang.Laws.EstUnion.estUnion_den | rel at the sums of prefixes; ours at any T whose sets are ordered; asks for Decided T                |
| Rel.Lang.Tm.zeroIn_den       | -                               | unfolds the denotation of a call or a table                                                          |
| Rel.Lang.Tm.setsSetTm        | -                               | an abbreviation for a term                                                                           |
| Rel.Lang.lamDen_elems_mem    | -                               | the change from a set of sets to a list of lists in the generated term                               |
| Rel.Lang.Tm.estUnionList_den | Lang.Laws.EstUnion.estUnion_den | rel at the sums of prefixes; ours at any T whose sets are ordered; asks for Decided T                |
| Rel.Lang.Tm.estUnion_den     | Programs.Aop.A7_1.estUnion      | rel at the sums of prefixes; ours at any S, P and Q, with entire Λ and a greatest member as premises |

## Rel.Lang.Laws.MssFuse

| rel                      | ours                                                                                   | statement                           |
|--------------------------|----------------------------------------------------------------------------------------|-------------------------------------|
| Rel.Lang.Tm.topSeed_den  | Lang.Laws.Prog.topComp                                                                 | same                                |
| Rel.Lang.Tm.topSeed_rel  | Lang.Laws.Prog.topComp                                                                 | same                                |
| Rel.Lang.Tm.ran_seed_iff | Core.Allegory.Top.OrderTop.top_comp_ran_le, Core.Allegory.Top.OrderTop.le_top_comp_ran | the two inclusions, at the unit one |

## Rel.Lang.Laws.MssFused

| rel                       | ours                        | statement                                                              |
|---------------------------|-----------------------------|------------------------------------------------------------------------|
| Rel.Lang.Tm.safeTm        | Lang.Laws.MssSafeTm.safe    | same                                                                   |
| Rel.Lang.Tm.outerSetJ     | -                           | an abbreviation for a term                                             |
| Rel.Lang.Tm.outerListJ    | -                           | an abbreviation for a term                                             |
| Rel.Lang.Tm.outerTm       | -                           | an abbreviation for a term                                             |
| Rel.Lang.elemsDen_lamDen  | Lang.Laws.Prog.lamFusion    | at f = elems                                                           |
| Rel.Lang.Tm.outerSetJ_den | -                           | the change from a set of sets to a list of lists in the generated term |
| Rel.Lang.Tm.safeComp_den  | Lang.Laws.MssFused.safeComp | asks for a Decided domain of the sum                                   |
| Rel.Lang.tacticBnd_size   | -                           | a tactic                                                               |
| Rel.Lang.Gen.atom_bnd     | -                           | a bound on the words of a generated table                              |

## Rel.Lang.Laws.MssGreedy

| rel                         | ours                             | statement                                   |
|-----------------------------|----------------------------------|---------------------------------------------|
| Rel.Lang.Tm.guardLam_den    | Lang.Laws.Prog.absorption        | at S = 𝟙                                    |
| Rel.Lang.Tm.uni_iff         | -                                | unfolds the denotation of a call or a table |
| Rel.Lang.Tm.mssR            | -                                | an abbreviation for a term                  |
| Rel.Lang.Tm.mssR_den        | -                                | unfolds the denotation of a call or a table |
| Rel.Lang.Tm.uni_one_comp    | -                                | unfolds the denotation of a call or a table |
| Rel.Lang.Tm.estMap_uni_den  | Programs.Aop.A7_1.estMap         | same                                        |
| Rel.Lang.Tm.dom_lam_i64     | Lang.Laws.Prog.lamLongEntire     | asks for a Decided relation                 |
| Rel.Lang.Tm.foldr_den_congr | -                                | a congruence, which is ap                   |
| Rel.Lang.Tm.mssS            | -                                | an abbreviation for a term                  |
| Rel.Lang.Tm.mssS_iff        | Lang.Laws.MssGreedy.mssS_iff     | same                                        |
| Rel.Lang.Tm.mssEst          | -                                | an abbreviation for a term                  |
| Rel.Lang.foldr_prefix       | Lang.Laws.MssGreedy.foldr_prefix | same                                        |
| Rel.Lang.Tm.greedyMss_den   | Lang.Laws.MssGreedy.greedyMss    | for any seed                                |

## Rel.Lang.Laws.MssSafe

| rel                    | ours                            | statement                                                              |
|------------------------|---------------------------------|------------------------------------------------------------------------|
| Rel.Lang.FI            | -                               | an abbreviation for a fold over the prefixes                           |
| Rel.Lang.Bnd           | -                               | a bound on the words of a generated table                              |
| Rel.Lang.arithAdd_iff  | -                               | unfolds the sum under a table of bounds; plus is the sum by definition |
| Rel.Lang.foldAdd_facts | Lang.Laws.Ysum.foldL_plus       | the sum only; over all of long the facts on TU hold trivially          |
| Rel.Lang.SumGood       | Lang.Laws.MssSafe.SumGood       | same                                                                   |
| Rel.Lang.SumGood.infix | Lang.Laws.MssSafe.sumGood_infix | same                                                                   |
| Rel.Lang.SumGood.tail  | Lang.Laws.MssSafe.sumGood_tail  | same                                                                   |

## Rel.Lang.Laws.MssSafeTm

| rel                      | ours                                   | statement                            |
|--------------------------|----------------------------------------|--------------------------------------|
| Rel.Lang.Prim.den_prefix | Lang.Laws.AopA7_7_TakeWhile.prefix_iff | same                                 |
| Rel.Lang.Tm.safeG_den    | Lang.Laws.MssSafeTm.safeG              | asks for a Decided domain of the sum |
| Rel.Lang.Tm.sumTm        | -                                      | an abbreviation for a term           |
| Rel.Lang.Tm.sumTm_den    | Lang.Laws.AopA7_7_TakeWhile.sum_fold   | same                                 |

## Rel.Lang.Laws.MssShape

| rel                             | ours                                  | statement                                                                   |
|---------------------------------|---------------------------------------|-----------------------------------------------------------------------------|
| Rel.Lang.toShape_rel            | Programs.Aop.A7_1.estUnion            | the union law is proved, a premise of rel; the greatest member is a premise |
| Rel.Lang.lamSuffixLam_total     | Lang.Laws.MssShape.lamSuffixLam_total | same                                                                        |
| Rel.Lang.Tm.toShape_den         | Programs.Mss.mssShape                 | same                                                                        |
| Rel.Lang.Tm.outerJ_congr        | Lang.Laws.MssShape.outerJ_congr       | same                                                                        |
| Rel.Lang.foldrDen_inv           | Lang.Laws.MssShape.foldrDen_inv       | same                                                                        |
| Rel.Lang.foldrDen_congr_inv     | Lang.Laws.MssShape.foldrDen_congr_inv | same                                                                        |
| Rel.Lang.Tm.outerSetJ_congr     | -                                     | a congruence, which is ap                                                   |
| Rel.Lang.Tm.outerFoldSeed_congr | -                                     | a congruence, which is ap                                                   |
| Rel.Lang.Tm.safeSuffixImage_den | Lang.Laws.MssShape.safeSuffixImage    | same                                                                        |

## Rel.Lang.Laws.NatFold

| rel                 | ours                       | statement                                                          |
|---------------------|----------------------------|--------------------------------------------------------------------|
| Rel.Lang.natF       | Lang.Hom.natF              | same                                                               |
| Rel.Lang.natC       | -                          | the converse of alphaDen natF                                      |
| Rel.Lang.natWf      | -                          | Lean's well-founded recursion; the recursion here is on the number |
| Rel.Lang.natDen     | Lang.Hom.foldN             | same                                                               |
| Rel.Lang.natUP      | Lang.Laws.Lambek.initial   | at natF, its fields fold_cancel and fold_unique                    |
| Rel.Lang.natDen_iff | Lang.Laws.Lambek.cata_roll | at natF                                                            |

## Rel.Lang.Laws.NextGreater

| rel                     | ours                                            | statement                                                                             |
|-------------------------|-------------------------------------------------|---------------------------------------------------------------------------------------|
| Rel.Prog.lamEst_iff     | Lang.Laws.NextGreater.lamEst_iff                | asks for Decided R                                                                    |
| Rel.Prog.lamEstSwap     | Lang.Laws.NextGreater.lamEstSwap                | same                                                                                  |
| Rel.Prog.lamEstInj      | Core.Allegory.Division.Shrink.shrink_inj        | with lamShrink on both sides                                                          |
| Rel.Prog.lamEstPair     | Core.Allegory.Division.Shrink.shrink_pair_along | at f = 𝟙, with lamShrink on both sides                                                |
| Rel.Prog.lamEst_congr   | Lang.Laws.Prog.lam_iff                          | equal images make one set                                                             |
| Rel.Prog.lamCaseEst     | -                                               | no proof of ours uses it: a choice by cases of a decided test                         |
| Rel.Prog.lamEstDominate | Lang.Laws.NextGreater.lamEstDominate            | same                                                                                  |
| Rel.Prog.lamFun         | Lang.Laws.Prog.lamFusion                        | same                                                                                  |
| Rel.Prog.lamFunEst      | Core.Allegory.Division.Shrink.shrink_of_simple  | at Q ⊔ 𝟙, with lamShrink                                                              |
| Rel.Prog.compRanComp    | -                                               | no proof of ours uses it: the range of R ≫ T holds the targets of R for a reflexive T |
| Rel.Prog.lamEstLex      | Lang.Laws.NextGreater.lamEstLex                 | asks for Decided, where rel uses classical logic                                      |
| Rel.Prog.lamEstConj     | Lang.Laws.NextGreater.lamEstConj                | asks for Decided, where rel uses classical logic                                      |
| Rel.Prog.IsRec          | Lang.Laws.NextGreater.IsRec                     | same                                                                                  |
| Rel.Prog.FirstGt        | Lang.Laws.NextGreater.FirstGt                   | same                                                                                  |
| Rel.Prog.NextGt         | Lang.Laws.NextGreater.NextGt                    | same                                                                                  |
| Rel.Prog.firstGt_iff    | Lang.Laws.NextGreater.firstGt_iff               | asks for Decided R                                                                    |
| Rel.Prog.firstGt_get    | -                                               | no proof of ours uses it: FirstGt read at the places of a list                        |
| Rel.Prog.nextGt_get     | -                                               | no proof of ours uses it: NextGt read at the places of a list                         |
| Rel.Prog.nextGt_suffix  | Lang.Laws.NextGreater.nextGt_suffix             | same                                                                                  |
| Rel.Prog.termCandB_     | Lang.Laws.NextGreater.cand                      | a definition; a local notation in rel                                                 |
| Rel.Prog.termFirstInB_  | Lang.Laws.NextGreater.firstIn                   | a definition; a local notation in rel                                                 |
| Rel.Prog.termNextInB_   | Lang.Laws.NextGreater.nextIn                    | a definition; a local notation in rel                                                 |
| Rel.Prog.termRecsB_     | Lang.Laws.NextGreater.recs                      | a definition; a local notation in rel                                                 |
| Rel.Prog.cand_iff       | Lang.Laws.NextGreater.cand_iff                  | same                                                                                  |
| Rel.Prog.firstIn_iff    | Lang.Laws.NextGreater.firstIn_iff               | asks for Decided R                                                                    |
| Rel.Prog.nextIn_iff     | Lang.Laws.NextGreater.nextIn_iff                | asks for Decided R                                                                    |
| Rel.Prog.recs_mem       | Lang.Laws.NextGreater.recs_mem                  | same                                                                                  |
| Rel.Prog.stackNil       | Lang.Laws.NextGreater.stackNil                  | same                                                                                  |
| Rel.Prog.stackCons      | Lang.Laws.NextGreater.stackCons                 | asks for Decided R                                                                    |
| Rel.Prog.nextInLink     | Lang.Laws.NextGreater.nextInLink                | asks for Decided R and Decided s                                                      |

## Rel.Lang.Laws.Order

| rel                  | ours | statement                                                            |
|----------------------|------|----------------------------------------------------------------------|
| Rel.Lang.Tm.geq_refl | -    | about a call at a table of values; ◌≥◌ relates each number to itself |

## Rel.Lang.Laws.PMap

| rel                          | ours                                            | statement                                        |
|------------------------------|-------------------------------------------------|--------------------------------------------------|
| Rel.Lang.pSimpleDen          | Core.Allegory.PowerLaws.powerRel_le_existsImage | with powerRel, which is mapP by powerRel_eq_mapP |
| Rel.Lang.pMapDen             | Core.Allegory.PowerLaws.powerRel_eq_existsImage | with powerRel, which is mapP by powerRel_eq_mapP |
| Rel.Lang.alphaNonEmpty_shape | -                                               | a term and its table                             |
| Rel.Lang.Prim.mapAt_den      | -                                               | a term and its table                             |
| Rel.Lang.Tm.isMap_one        | -                                               | a term and its table                             |
| Rel.Lang.Defs.isMap_one      | -                                               | a term and its table                             |
| Rel.Lang.Tm.isMap_den        | -                                               | a term and its table                             |
| Rel.Lang.Tm.pMap_den         | Core.Allegory.PowerLaws.powerRel_eq_existsImage | with powerRel, which is mapP by powerRel_eq_mapP |

## Rel.Lang.Laws.PairTest

| rel                          | ours                             | statement                                               |
|------------------------------|----------------------------------|---------------------------------------------------------|
| Rel.Lang.Tm.Test             | -                                | the terms that `test` builds; C ≤ 𝟙 is the premise here |
| Rel.Lang.Tm.Test.den_le      | -                                | the terms that `test` builds; C ≤ 𝟙 is the premise here |
| Rel.Lang.Tm.onPairs_den      | Lang.Laws.PairTest.onPairs       | same                                                    |
| Rel.Lang.Tm.onPairs_diff_den | Lang.Laws.PairTest.onPairs_diff  | same                                                    |
| Rel.Lang.Tm.pairTest_back    | Lang.Laws.PairTest.pairTest_back | same                                                    |
| Rel.Lang.back_iff            | Lang.Laws.PairTest.back_iff      | same                                                    |
| Rel.Lang.id_back             | Lang.Laws.PairTest.id_back       | same                                                    |
| Rel.Lang.inf_back            | Lang.Laws.PairTest.inf_back      | same                                                    |
| Rel.Lang.sup_back            | Lang.Laws.PairTest.sup_back      | same                                                    |
| Rel.Lang.sdiff_back          | Lang.Laws.PairTest.sdiff_back    | same                                                    |
| Rel.Lang.Tm.swap_back        | Lang.Laws.PairTest.swap_back     | same                                                    |
| Rel.Lang.Tm.testPre_back     | Lang.Laws.PairTest.testPre_back  | same                                                    |
| Rel.Lang.Tm.testPost_back    | Lang.Laws.PairTest.testPost_back | same                                                    |
| Rel.Lang.Tm.divTest_back     | Lang.Laws.PairTest.divTest_back  | asks for Decided C                                      |
| Rel.Lang.Tm.ldivTest_back    | Lang.Laws.PairTest.ldivTest_back | asks for Decided C                                      |

## Rel.Lang.Laws.PartyCostSem

| rel                      | ours                                           | statement                                                                                             |
|--------------------------|------------------------------------------------|-------------------------------------------------------------------------------------------------------|
| Rel.Lang.forestStep      | Lang.Laws.Forest.grow                          | with the universe as a factor                                                                         |
| Rel.Lang.forestStep_iff  | Lang.Laws.Forest.grow_iff                      | with the universe as a factor                                                                         |
| Rel.Lang.forestStep_mono | Lang.Laws.Forest.grow_mono                     | same                                                                                                  |
| Rel.Lang.forest_unfold   | Lang.Laws.Forest.forest_unfold                 | asks that K be deterministic and K and S be listed, over a flat A                                     |
| Rel.Lang.forestM         | -                                              | the step as a hylomorphism, for rel's induction; forest_ind is proved from the rounds                 |
| Rel.Lang.forestStep_eq   | -                                              | the step as a hylomorphism, for rel's induction; forest_ind is proved from the rounds                 |
| Rel.Lang.forest_ind      | Lang.Laws.Forest.forest_ind                    | asks that K be deterministic and K and S be listed, over a flat A                                     |
| Rel.Lang.forest_cut_le   | -                                              | between a fold cut to the universe and one that is not; the universe is a factor of the one step here |
| Rel.Lang.forest_cut      | -                                              | between a fold cut to the universe and one that is not; the universe is a factor of the one step here |
| Rel.Lang.mapDen_nil_nil  | -                                              | Maps is defined by these equations                                                                    |
| Rel.Lang.mapDen_nil_iff  | -                                              | Maps is defined by these equations                                                                    |
| Rel.Lang.mapDen_cons_iff | -                                              | Maps is defined by these equations                                                                    |
| Rel.Lang.mapDen_choice   | Lang.Laws.Vec.f2ex                             | same                                                                                                  |
| Rel.Lang.mapDen_mem      | Lang.Den.maps-from                             | same                                                                                                  |
| Rel.Lang.mapDen_mem_left | Lang.Laws.Forest.maps-image                    | same                                                                                                  |
| Rel.Lang.mapDen_corefl   | -                                              | a step to the cost of a list, which costIff takes inside its induction                                |
| Rel.Lang.mapDen_imp      | Lang.Laws.Forest.maps-on                       | same                                                                                                  |
| Rel.Lang.intStep_greater | -                                              | unfolds the kernel of rel's max; ours is Native.larger                                                |
| Rel.Lang.forest_cut_iff  | -                                              | between a fold cut to the universe and one that is not; the universe is a factor of the one step here |
| Rel.Lang.CostI           | Lang.Laws.PartyCostSem.CostI                   | same                                                                                                  |
| Rel.Lang.costI_nil       | -                                              | CostI is defined by these equations                                                                   |
| Rel.Lang.costI_cons      | -                                              | CostI is defined by these equations                                                                   |
| Rel.Lang.costI_append    | Lang.Laws.PartyCostSem.costI_append            | from the parts to the whole; costI-cut is the other direction                                         |
| Rel.Lang.costI_fun       | Lang.Laws.PartyCostSem.costI_fun               | same                                                                                                  |
| Rel.Lang.costI_nonneg    | Lang.Laws.PartyCostSem.costI-least             | the ratings are in N, which has no negative number                                                    |
| Rel.Lang.CH              | Programs.PartyCalc.choose                      | same                                                                                                  |
| Rel.Lang.SX              | Programs.PartyCalc.S                           | same                                                                                                  |
| Rel.Lang.SX_iff          | Lang.PartyDen.incl_iff, Lang.PartyDen.flat_iff | one for each component                                                                                |
| Rel.Lang.SF              | Programs.PartyCalc.S                           | same                                                                                                  |
| Rel.Lang.sumN            | Programs.PartyCalc.cost                        | same                                                                                                  |
| Rel.Lang.sumN_iff        | Lang.Laws.PartyCostSem.costIff                 | same                                                                                                  |
| Rel.Lang.MX              | Lang.Laws.PartyCostSem.larger-of               | same                                                                                                  |
| Rel.Lang.MX_iff          | Lang.Laws.PartyCostSem.largerIff               | same                                                                                                  |
| Rel.Lang.ST              | Programs.PartyCalc.tally                       | same                                                                                                  |
| Rel.Lang.ST_iff          | Lang.Laws.PartyCostSem.tallyIff                | same                                                                                                  |
| Rel.Lang.PA              | Lang.Laws.PartyCostSem.Tight                   | same                                                                                                  |
| Rel.Lang.inc_bound       | Lang.Laws.PartyCostSem.top-flat                | one law for both components                                                                           |
| Rel.Lang.exc_bound       | Lang.Laws.PartyCostSem.top-flat                | one law for both components                                                                           |
| Rel.Lang.attain          | Lang.Laws.PartyCostSem.collect                 | for one component at a time                                                                           |
| Rel.Lang.tally_best      | Lang.Laws.PartyCostSem.c-tight                 | K is Λ (B °); asks for Decided B and Decided r                                                        |
| Rel.Lang.tally_total     | Lang.Laws.PartyCostSem.c-total                 | K is Λ (B °); asks for Decided B and Decided r                                                        |
| Rel.Lang.Cost            | Lang.Laws.PartyCostSem.CostI                   | the total in N is said beside it                                                                      |
| Rel.Lang.cMax_sem        | Programs.Aop.A7_3_Party.cMax                   | asks for Decided B and Decided r                                                                      |

## Rel.Lang.Laws.PartyGuestsSem

| rel                     | ours                                 | statement                                                                   |
|-------------------------|--------------------------------------|-----------------------------------------------------------------------------|
| Rel.Lang.termFB         | -                                    | a local notation in Lean                                                    |
| Rel.Lang.termCB         | -                                    | a local notation in Lean                                                    |
| Rel.Lang.GP             | Lang.Laws.PartyGuestsSem.Good        | for one component at a time                                                 |
| Rel.Lang.attainG        | Lang.Laws.PartyGuestsSem.guests-good | asks for Decided B and Decided r                                            |
| Rel.Lang.guests_fold    | Lang.Laws.PartyGuestsSem.guests-good | asks for Decided B and Decided r                                            |
| Rel.Lang.tally_fun      | Lang.Laws.PartyGuestsSem.tight_fun   | of the tight pair, which the fold lies in; asks for Decided B and Decided r |
| Rel.Lang.guestsBest_sem | Programs.Aop.A7_3_Party.guestsBest   | one inclusion; asks for Decided B and Decided r                             |
| Rel.Lang.QC             | Lang.Laws.PartyCostSem.Costs         | same                                                                        |
| Rel.Lang.estR           | Programs.Prelude.Words.est           | at R r °                                                                    |
| Rel.Lang.PK             | Lang.Laws.PartyCostSem.pick          | same                                                                        |
| Rel.Lang.SG             | Lang.Laws.PartyCostSem.greedy-step   | same                                                                        |
| Rel.Lang.termFB_1       | -                                    | a local notation in Lean                                                    |
| Rel.Lang.termCB_1       | -                                    | a local notation in Lean                                                    |
| Rel.Lang.estR_iff       | Lang.Laws.PartyCostSem.best-iff      | asks for Decided B                                                          |
| Rel.Lang.GQ             | Lang.Laws.PartyCostSem.Greedy        | same                                                                        |
| Rel.Lang.pick_cost      | Lang.Laws.PartyCostSem.pick-top      | asks for Decided B and Decided r                                            |
| Rel.Lang.greedy_list    | Lang.Laws.PartyCostSem.top-flat      | same                                                                        |
| Rel.Lang.greedy_fold    | Lang.Laws.PartyCostSem.gfold-greedy  | asks for Decided B and Decided r                                            |
| Rel.Lang.gfoldBest_sem  | Programs.Aop.A7_3_Party.gfoldBest    | asks for Decided B and Decided r                                            |

## Rel.Lang.Laws.PartySetSem

| rel                    | ours                               | statement                                              |
|------------------------|------------------------------------|--------------------------------------------------------|
| Rel.Lang.UnderR        | Programs.PartyCalc.under           | same                                                   |
| Rel.Lang.PlusR         | Lang.Laws.PartySetSem.plus-under   | same                                                   |
| Rel.Lang.SimpleR       | -                                  | written out as B ° ≫ B ≤ 𝟙                             |
| Rel.Lang.IndepL        | Lang.Laws.PartySetSem.Indep        | same                                                   |
| Rel.Lang.under_mono    | Lang.Laws.MuRounds.star-mono       | the step at any J, here B °; asks for Decided J        |
| Rel.Lang.under_iff     | Lang.Laws.PartySetSem.under_iff    | asks for Decided B                                     |
| Rel.Lang.under_refl    | Lang.Laws.PartySetSem.under_refl   | same                                                   |
| Rel.Lang.under_step    | Lang.Laws.PartySetSem.under_step   | same                                                   |
| Rel.Lang.under_ind     | Lang.Laws.PartySetSem.under_ind    | asks for Decided B                                     |
| Rel.Lang.under_trans   | Lang.Laws.PartySetSem.under_trans  | same                                                   |
| Rel.Lang.under_last    | Lang.Laws.PartySetSem.under_last   | asks for Decided B                                     |
| Rel.Lang.plus_under    | Lang.Laws.PartySetSem.plus-le      | asks for Decided B                                     |
| Rel.Lang.under_cmp     | Lang.Laws.PartySetSem.under_cmp    | asks for Decided B                                     |
| Rel.Lang.under_disj    | Lang.Laws.PartySetSem.under_disj   | asks for Decided B                                     |
| Rel.Lang.under_cross   | Lang.Laws.PartySetSem.flat_part    | a part of its proof; asks for Decided B                |
| Rel.Lang.indep_flatten | Lang.Laws.PartySetSem.flat_part    | its second half; asks for Decided B                    |
| Rel.Lang.termFB        | -                                  | a local notation in Lean                               |
| Rel.Lang.kids_iff      | Lang.PartyDen.kidsIff              | one law for both                                       |
| Rel.Lang.kids_ne       | Lang.PartyDen.kidsIff              | one law for both                                       |
| Rel.Lang.forest_acyc   | Lang.Laws.PartySetSem.forest_inv   | the first component of ForestInv                       |
| Rel.Lang.ForestInv     | Lang.Laws.PartySetSem.ForestInv    | same                                                   |
| Rel.Lang.forest_inv    | Lang.Laws.PartySetSem.forest_inv   | asks for Decided B                                     |
| Rel.Lang.mapDen_build  | Lang.Laws.PartySetSem.collect      | at the sets that a list m cuts out; asks for Decided B |
| Rel.Lang.forest_ofSet  | Lang.Laws.PartySetSem.forest_ofSet | at the sets that a list m cuts out; asks for Decided B |
| Rel.Lang.partySet_sem  | Lang.Laws.PartySetSem.partySet_sem | asks for Decided B                                     |

## Rel.Lang.Laws.PermConv

| rel                  | ours                        | statement |
|----------------------|-----------------------------|-----------|
| Rel.Lang.permDen     | Programs.Prelude.Words.perm | same      |
| Rel.Lang.permDen_iff | Lang.PreludeLaws.permIff    | same      |

## Rel.Lang.Laws.Power

| rel                             | ours                                                   | statement                                                                                |
|---------------------------------|--------------------------------------------------------|------------------------------------------------------------------------------------------|
| Rel.Lang.pDen                   | Lang.Hom.mapP                                          | same                                                                                     |
| Rel.Lang.pDen_iff               | Lang.Laws.Prog.powerMap_iff                            | same                                                                                     |
| Rel.Lang.Tm.setMem              | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.pBody               | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.pCall               | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.pBody_den           | Lang.Laws.Prog.powerMap_iff                            | read at two sets                                                                         |
| Rel.Lang.Tm.pCallAt_den         | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.pCall_den           | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.pDen_comp              | Lang.Laws.Prog.mapP-comp                               | same                                                                                     |
| Rel.Lang.pDen_id                | Lang.Laws.Prog.powerRelator                            | its map_id                                                                               |
| Rel.Lang.Tm.toSet               | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.fromSet             | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.toSet_iff_of_asc    | Lang.Den.lamSet_iff                                    | at T = ∋; AscOrder.lt_sorted_unique makes the two lists one                              |
| Rel.Lang.Tm.toSet_iff           | -                                                      | `setify` as a row of the elaborated Λ; ours is Λ R = lamDen R ≫ elemsDen ° by definition |
| Rel.Lang.Tm.lam_setify_den      | -                                                      | `setify` as a row of the elaborated Λ; ours is Λ R = lamDen R ≫ elemsDen ° by definition |
| Rel.Lang.lamDen_setifyRow       | -                                                      | `setify` as a row of the elaborated Λ; ours is Λ R = lamDen R ≫ elemsDen ° by definition |
| Rel.Lang.lamDen_setifyRow_assoc | -                                                      | `setify` as a row of the elaborated Λ; ours is Λ R = lamDen R ≫ elemsDen ° by definition |
| Rel.Lang.Tm.dom_lam_toSet       | -                                                      | `setify` as a row of the elaborated Λ; ours is Λ R = lamDen R ≫ elemsDen ° by definition |
| Rel.Lang.Tm.fromSet_iff         | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.setMem_iff          | Lang.Laws.Prog.member_iff                              | same                                                                                     |
| Rel.Lang.Tm.setLam              | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.setLam_iff          | Lang.Laws.Prog.lam_iff                                 | same                                                                                     |
| Rel.Lang.lamSet_dom             | Lang.Laws.Prog.listedOf, Lang.Laws.Prog.lamBoundEntire | the two directions; the second asks for Decided R                                        |
| Rel.Lang.Tm.dom_lam_id_den      | Lang.Laws.Prog.lamSimpleEntire                         | at 𝟙                                                                                     |
| Rel.Lang.lamDen_eq_lam          | Lang.Laws.Elems.Λ_elems                                | Λ has the finite sets here                                                               |
| Rel.Lang.estDen_eq_est          | Core.Allegory.Power.Λ_comp_est, Lang.Laws.Prog.est_cor | the two halves: est of a transpose, and Row.est, are ∋ ⊓ ((Q ⊔ 𝟙) / ∋) °                 |
| Rel.Lang.Tm.lamDom_of_bound     | Lang.Laws.Prog.lamBoundEntire                          | asks for Decided R                                                                       |
| Rel.Lang.Tm.setLamMemDom_den    | Lang.Laws.Thinning.lamSetMemDom                        | same                                                                                     |
| Rel.Lang.Tm.lpMap               | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.lpMap_inl           | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.lpMap_inr           | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.lpMapLamDom_den     | Lang.Laws.Prog.lamListedEntire                         | at the junction, whose list search finds                                                 |
| Rel.Lang.Tm.pairTest_den        | Lang.PreludeLaws.dom_comp_cor                          | at a pair                                                                                |
| Rel.Lang.Tm.collect             | -                                                      | the body or the call of a generated term                                                 |
| Rel.Lang.Tm.collect_iff         | Lang.Laws.Prog.lam_iff                                 | at ∋                                                                                     |

## Rel.Lang.Laws.Prog

| rel                                                                      | ours                                                                                   | statement                                                                                                          |
|--------------------------------------------------------------------------|----------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------|
| Rel.Prog.le_eq_lt_sup_id                                                 | Lang.Laws.Prog.le_eq_lt_sup_id                                                         | same                                                                                                               |
| Rel.Prog.lt_inf_gt_le_bot                                                | Lang.Laws.Prog.lt_inf_gt_le_bot                                                        | same                                                                                                               |
| Rel.Prog.ltCotrans                                                       | Lang.Laws.Prog.ltCotrans                                                               | same                                                                                                               |
| Rel.Prog.linBodyMono                                                     | Core.Allegory.Basic.DistributiveAllegory.sup_le_sup                                    | at S, and comp_mono at R                                                                                           |
| Rel.Prog.idLeOfEntire                                                    | Lang.Laws.Prog.idLeOfEntire                                                            | same                                                                                                               |
| Rel.Prog.divMap                                                          | Lang.Laws.Prog.divMap                                                                  | same                                                                                                               |
| Rel.Prog.ldivMap                                                         | Lang.Laws.Prog.ldivMap                                                                 | same                                                                                                               |
| Rel.Prog.ldivRdiv                                                        | Lang.Laws.Prog.ldivRdiv                                                                | same                                                                                                               |
| Rel.Prog.lamDen_total                                                    | Lang.Laws.Eunion.lamDen_total                                                          | asks for T decided at the point and for a list that holds the image                                                |
| Rel.Prog.elemsEntire                                                     | Lang.Laws.Prog.elemsEntire                                                             | same                                                                                                               |
| Rel.Prog.elemsSimple                                                     | Lang.Laws.Prog.elemsSimple                                                             | same                                                                                                               |
| Rel.Prog.lamSimple                                                       | Lang.Laws.Prog.lamSimple                                                               | same                                                                                                               |
| Rel.Prog.lamIdMonic                                                      | Lang.Laws.Prog.lamIdMonic                                                              | same                                                                                                               |
| Rel.Prog.lam_eq                                                          | Lang.Laws.Prog.lam_eq                                                                  | asks for SmallProp, the propositions of the model of all types in Type 0                                           |
| Rel.Prog.lam_elems_subsingleton                                          | Lang.Laws.Prog.lam_elems_subsingleton                                                  | asks for SmallProp, and to decide whether a set has a member (rel: by_cases)                                       |
| Rel.Prog.lamSimpleEntire                                                 | Lang.Laws.Prog.lamSimpleEntire                                                         | asks for Decided (dom R)                                                                                           |
| Rel.Prog.lamEps                                                          | Lang.Laws.Prog.lamEps                                                                  | same                                                                                                               |
| Rel.Prog.lamFusionDom                                                    | Lang.Laws.Prog.lamFusionDom                                                            | same                                                                                                               |
| Rel.Prog.lamFusion                                                       | Lang.Laws.Prog.lamFusion                                                               | same                                                                                                               |
| Rel.Prog.lamOfMap                                                        | Lang.Laws.Prog.lamOfMap                                                                | same                                                                                                               |
| Rel.Prog.absorption                                                      | Lang.Laws.Prog.absorption                                                              | same                                                                                                               |
| Rel.Prog.Eunion                                                          | Lang.Laws.Prog.Eunion                                                                  | same                                                                                                               |
| Rel.Prog.lamJunc                                                         | Lang.Laws.Prog.lamJunc                                                                 | same                                                                                                               |
| Rel.Prog.lamBoundEntire                                                  | Lang.Laws.Prog.lamBoundEntire                                                          | asks for Decided R                                                                                                 |
| Rel.Prog.lamLongEntire                                                   | Lang.Laws.Prog.lamLongEntire                                                           | asks for Decided R                                                                                                 |
| Rel.Prog.lamFlatEntire                                                   | Lang.Laws.Prog.lamFlatEntire                                                           | asks for Decided R                                                                                                 |
| Rel.Prog.lamDomBound                                                     | Lang.Laws.Prog.listedOf                                                                | its list, which holds the images and nothing else                                                                  |
| Rel.Prog.lamListMemDom                                                   | Lang.Laws.Prog.lamListMemDom                                                           | same                                                                                                               |
| Rel.Prog.elemsSetify                                                     | Core.Allegory.Power.eq_lam                                                             | at f = 𝟙, with lamFusion                                                                                           |
| Rel.Prog.lamCompDom                                                      | Lang.Laws.Prog.lamCompDom                                                              | same                                                                                                               |
| Rel.Prog.lamSectDom                                                      | Lang.Laws.Prog.lamSectDom                                                              | same                                                                                                               |
| Rel.Prog.lamUnionDom                                                     | Lang.Laws.Prog.lamUnionDom                                                             | same                                                                                                               |
| Rel.Prog.mapInter                                                        | Lang.Laws.Prog.mapInter                                                                | same                                                                                                               |
| Rel.Prog.memLax                                                          | Lang.Laws.Vec.memLax                                                                   | same                                                                                                               |
| Rel.Prog.powerRelator                                                    | Lang.Laws.Prog.powerRelator                                                            | same                                                                                                               |
| Rel.Prog.powerMembership                                                 | Lang.Laws.Prog.powerMembership                                                         | same                                                                                                               |
| Rel.Prog.powerMap_iff                                                    | Lang.Laws.Prog.powerMap_iff                                                            | same                                                                                                               |
| Rel.Prog.lamLax                                                          | Lang.Laws.Vec.lamLax                                                                   | same                                                                                                               |
| Rel.Prog.estComp                                                         | Lang.Laws.Prog.estComp                                                                 | same                                                                                                               |
| Rel.Prog.maxEntire                                                       | Lang.Laws.Prog.maxEntire                                                               | same                                                                                                               |
| Rel.Prog.foldP_iff                                                       | Lang.Laws.Prog.foldP_iff                                                               | same                                                                                                               |
| Rel.Prog.foldRP_iff                                                      | Lang.Laws.Prog.foldRP_iff                                                              | same                                                                                                               |
| Rel.Prog.foldRP_up                                                       | Lang.Laws.Prog.foldRP_up                                                               | same                                                                                                               |
| Rel.Prog.catRP_iff                                                       | Lang.Laws.Prog.catRP_iff                                                               | same                                                                                                               |
| Rel.Prog.catRow                                                          | Lang.Laws.Prog.catRow                                                                  | same                                                                                                               |
| Rel.Prog.catEntire                                                       | Lang.Laws.Prog.catEntire                                                               | same                                                                                                               |
| Rel.Prog.catSimple                                                       | Lang.Laws.Prog.catSimple                                                               | same                                                                                                               |
| Rel.Prog.catMem                                                          | Lang.Laws.Prog.catMem                                                                  | same                                                                                                               |
| Rel.Prog.snocRow                                                         | Lang.Laws.Prog.snocRow                                                                 | same                                                                                                               |
| Rel.Prog.snocNat                                                         | Lang.Laws.Prog.snocNat                                                                 | same                                                                                                               |
| Rel.Prog.fold1Tag                                                        | Lang.Laws.Prog.fold1Tag                                                                | same                                                                                                               |
| Rel.Prog.fold1Row                                                        | Lang.Laws.Prog.fold1Row                                                                | same                                                                                                               |
| Rel.Prog.tauRow                                                          | Lang.Laws.Prog.tauRow                                                                  | same                                                                                                               |
| Rel.Prog.fold1Fmap                                                       | Lang.Laws.Prog.fold1Fmap                                                               | same                                                                                                               |
| Rel.Prog.fold1Lax                                                        | Lang.Laws.Prog.fold1Lax                                                                | same                                                                                                               |
| Rel.Prog.fold1Tau                                                        | Lang.Laws.Prog.fold1Tau                                                                | same                                                                                                               |
| Rel.Prog.fold1UP                                                         | Lang.Laws.Prog.fold1UP                                                                 | same                                                                                                               |
| Rel.Prog.nonEmptyRow                                                     | Lang.Laws.Prog.nonEmptyRow                                                             | same                                                                                                               |
| Rel.Prog.consAt                                                          | Lang.Laws.Prog.consAt                                                                  | same                                                                                                               |
| Rel.Prog.consLeAt                                                        | Lang.Laws.Prog.consLeAt                                                                | same                                                                                                               |
| Rel.Prog.atLeCons                                                        | Lang.Laws.Prog.atLeCons                                                                | same                                                                                                               |
| Rel.Prog.wrapAt                                                          | Lang.Laws.Prog.wrapAt                                                                  | same                                                                                                               |
| Rel.Prog.atSimple                                                        | Lang.Laws.Prog.atSimple                                                                | same                                                                                                               |
| Rel.Prog.atComp                                                          | -                                                                                      | for #rel_compile: there at is a word on (list, long), here a relation for each count                               |
| Rel.Prog.atZeroMem                                                       | Lang.Laws.Prog.atZeroMem                                                               | same                                                                                                               |
| Rel.Prog.domAtMem                                                        | Lang.Laws.Prog.domAtMem                                                                | same                                                                                                               |
| Rel.Prog.consRecipCons                                                   | Lang.Laws.Prog.consRecipCons                                                           | same                                                                                                               |
| Rel.Prog.fold1NonEmpty                                                   | Lang.Laws.Prog.fold1NonEmpty                                                           | same                                                                                                               |
| Rel.Prog.fold1Cons                                                       | Lang.Laws.Prog.fold1Cons                                                               | same                                                                                                               |
| Rel.Prog.toListToNonEmpty                                                | Lang.Laws.Prog.toListToNonEmpty                                                        | same                                                                                                               |
| Rel.Prog.toNonEmptyToList                                                | Lang.Laws.Prog.toNonEmptyToList                                                        | same                                                                                                               |
| Rel.Prog.toListNonEmpty                                                  | Lang.Laws.Prog.toListNonEmpty                                                          | same                                                                                                               |
| Rel.Prog.fmapNonEmpty                                                    | Lang.Laws.Prog.fmapNonEmpty                                                            | same                                                                                                               |
| Rel.Prog.alConvAl                                                        | Lang.Laws.Prog.alConvAl                                                                | same                                                                                                               |
| Rel.Prog.alAlConv                                                        | Lang.Laws.Prog.alAlConv                                                                | same                                                                                                               |
| Rel.Prog.alBridge                                                        | Lang.Laws.Prog.alBridge                                                                | same                                                                                                               |
| Rel.Prog.foldDen                                                         | Lang.Laws.Prog.foldRow                                                                 | same                                                                                                               |
| Rel.Prog.foldRow                                                         | Lang.Laws.Prog.foldRow                                                                 | same                                                                                                               |
| Rel.Prog.foldCancel                                                      | Lang.Laws.Prog.foldCancel                                                              | same                                                                                                               |
| Rel.Prog.foldUP                                                          | Lang.Laws.Prog.foldUP                                                                  | same                                                                                                               |
| Rel.Prog.foldReflect                                                     | Lang.Laws.Prog.foldReflect                                                             | same                                                                                                               |
| Rel.Prog.foldLax                                                         | Lang.Laws.Prog.foldLax                                                                 | same                                                                                                               |
| Rel.Prog.lplusRelator                                                    | Lang.Laws.Prog.lplusRelator                                                            | same                                                                                                               |
| Rel.Prog.alNat                                                           | Lang.Laws.Prog.alNat                                                                   | same                                                                                                               |
| Rel.Prog.lplusTypeFunctor                                                | Lang.Laws.Thinning.lplusTypeFunctor                                                    | same                                                                                                               |
| Rel.Prog.lamLplusDom                                                     | Lang.Laws.Thinning.lamLplusDom                                                         | same                                                                                                               |
| Rel.Prog.arrRelator                                                      | Core.Relator.listRelator                                                               | rel copies its list relator onto Obj; ours is on Obj                                                               |
| Rel.Prog.toListN                                                         | Lang.Hom.toListN                                                                       | same                                                                                                               |
| Rel.Prog.vecRelator                                                      | Lang.Laws.Prog.vecRelator                                                              | same                                                                                                               |
| Rel.Prog.toListNNat                                                      | Lang.Laws.Prog.toListNNat                                                              | same                                                                                                               |
| Rel.Prog.toListNConvNat                                                  | Lang.Laws.Prog.toListNConvNat                                                          | same                                                                                                               |
| Rel.Prog.bagifyRecipComp                                                 | Lang.Laws.Prog.bagifyRecipComp                                                         | same                                                                                                               |
| Rel.Prog.bagifyPermNat                                                   | Lang.Laws.Prog.bagifyPermNat                                                           | same                                                                                                               |
| Rel.Prog.bagRelator                                                      | Lang.Laws.Prog.bagRelator                                                              | same                                                                                                               |
| Rel.Prog.bagifyNat                                                       | Lang.Laws.Prog.bagifyNat                                                               | same                                                                                                               |
| Rel.Prog.bagifyT                                                         | Lang.Laws.Prog.bagifyT                                                                 | same                                                                                                               |
| Rel.Prog.snocBagify                                                      | Lang.Laws.Prog.snocBagify                                                              | same                                                                                                               |
| Rel.Prog.consBagify                                                      | Lang.Laws.Prog.consBagify                                                              | same                                                                                                               |
| Rel.Prog.graphId                                                         | Lang.Laws.Prog.graphId                                                                 | same                                                                                                               |
| Rel.Prog.prodGraph                                                       | Lang.Laws.Prog.prodGraph                                                               | same                                                                                                               |
| Rel.Prog.bconsSwap                                                       | Lang.Laws.Prog.bconsSwap                                                               | same                                                                                                               |
| Rel.Prog.snocBcons                                                       | Lang.Laws.Prog.snocBcons                                                               | same                                                                                                               |
| Rel.Prog.bagifyRecipSnoc                                                 | Lang.Laws.Prog.bagifyRecipSnoc                                                         | same                                                                                                               |
| Rel.Prog.foldR_iff                                                       | Lang.Laws.Prog.foldR_iff                                                               | same                                                                                                               |
| Rel.Prog.foldrUP                                                         | Lang.Laws.Prog.foldrUP                                                                 | same                                                                                                               |
| Rel.Prog.foldRCancel                                                     | Lang.Laws.Prog.foldRCancel                                                             | same                                                                                                               |
| Rel.Prog.foldRCons                                                       | Lang.Laws.Prog.foldRCons                                                               | same                                                                                                               |
| Rel.Prog.foldRNil                                                        | Lang.Laws.Prog.foldRNil                                                                | same                                                                                                               |
| Rel.Prog.foldRId                                                         | Lang.Laws.Prog.foldRId                                                                 | same                                                                                                               |
| Rel.Prog.foldRPair                                                       | Lang.Laws.Prog.foldRPair                                                               | same                                                                                                               |
| Rel.Prog.foldP_up                                                        | Lang.Laws.Prog.foldP_up                                                                | same                                                                                                               |
| Rel.Prog.foldNP_iff                                                      | Lang.Laws.Prog.foldNP_iff                                                              | same                                                                                                               |
| Rel.Prog.foldNP_up                                                       | Lang.Laws.Prog.foldNP_up                                                               | same                                                                                                               |
| Rel.Prog.foldNCancel                                                     | Lang.Laws.Prog.foldNCancel                                                             | same                                                                                                               |
| Rel.Prog.hyloL_up                                                        | Lang.Laws.Prog.hyloL_up                                                                | asks for Decided, where rel uses classical logic                                                                   |
| Rel.Prog.foldRP_fusion                                                   | Lang.Laws.Prog.foldRP_fusion                                                           | same                                                                                                               |
| Rel.Prog.foldRFusion                                                     | Lang.Laws.Prog.foldRFusion                                                             | same                                                                                                               |
| Rel.Prog.foldRSimple                                                     | Lang.Laws.Prog.foldRSimple                                                             | same                                                                                                               |
| Rel.Prog.foldREntire                                                     | Lang.Laws.Prog.foldREntire                                                             | same                                                                                                               |
| Rel.Prog.litOneEntire                                                    | Lang.Laws.Prog.litOneEntire                                                            | same                                                                                                               |
| Rel.Prog.litOneSimple                                                    | Lang.Laws.Prog.litOneSimple                                                            | same                                                                                                               |
| Rel.Prog.domSupEntire                                                    | Lang.Laws.Prog.domSupEntire                                                            | same                                                                                                               |
| Rel.Prog.topCompEntire                                                   | Lang.Laws.Prog.topCompEntire                                                           | same                                                                                                               |
| Rel.Prog.foldrFusion                                                     | Lang.Laws.Prog.foldrFusion                                                             | same                                                                                                               |
| Rel.Prog.fmapFusion                                                      | Lang.Laws.Prog.fmapFusion                                                              | same                                                                                                               |
| Rel.Prog.lamDen_bot_iff                                                  | Lang.Laws.Prog.lamDen_bot_iff                                                          | same                                                                                                               |
| Rel.Prog.nilGraph                                                        | Lang.Laws.Prog.nilGraph                                                                | same                                                                                                               |
| Rel.Prog.topRan                                                          | Core.Allegory.Top.OrderTop.top_comp_ran_le, Core.Allegory.Top.OrderTop.le_top_comp_ran | the two inclusions, at the unit one, with ran e, which rel writes out                                              |
| Rel.Prog.juncNilSnoc                                                     | Lang.Laws.Prog.juncNilSnoc                                                             | same                                                                                                               |
| Rel.Prog.foldBody                                                        | Lang.Laws.Prog.foldBody                                                                | same                                                                                                               |
| Rel.Prog.foldLCancel                                                     | Lang.Laws.Prog.foldLCancel                                                             | same                                                                                                               |
| Rel.Prog.foldLe                                                          | Lang.Laws.Prog.foldLe                                                                  | same                                                                                                               |
| Rel.Prog.leFold                                                          | Lang.Laws.Prog.leFold                                                                  | same                                                                                                               |
| Rel.Prog.nilSnocRecip                                                    | Lang.Laws.Prog.nilSnocRecip                                                            | same                                                                                                               |
| Rel.Prog.foldLFusion                                                     | Lang.Laws.Prog.foldLFusion                                                             | same                                                                                                               |
| Rel.Prog.compLeFold                                                      | Lang.Laws.Prog.compLeFold                                                              | same                                                                                                               |
| Rel.Prog.foldFusion                                                      | Lang.Laws.Prog.foldFusion                                                              | same                                                                                                               |
| Rel.Prog.foldLReflect                                                    | Lang.Laws.Prog.foldLReflect                                                            | same                                                                                                               |
| Rel.Prog.foldLSimple                                                     | Lang.Laws.Prog.foldLSimple                                                             | same                                                                                                               |
| Rel.Prog.nilBagifyRecip                                                  | Lang.Laws.Prog.nilBagifyRecip                                                          | same                                                                                                               |
| Rel.Prog.hyloFix                                                         | Lang.Laws.Prog.hyloFix                                                                 | same                                                                                                               |
| Rel.Prog.hyloLe                                                          | Lang.Laws.Prog.hyloLe                                                                  | same                                                                                                               |
| Rel.Prog.leIdComp                                                        | Lang.Laws.Prog.leIdComp                                                                | same                                                                                                               |
| Rel.Prog.tauNat                                                          | Lang.Laws.Prog.tauNat                                                                  | same                                                                                                               |
| Rel.Prog.tauEstPt                                                        | Lang.Laws.Prog.tauEstPt                                                                | same                                                                                                               |
| Rel.Prog.atLax                                                           | Lang.Laws.Prog.atLax                                                                   | same                                                                                                               |
| Rel.Prog.tailRP_iff                                                      | Lang.Laws.Prog.tailRP_iff                                                              | same                                                                                                               |
| Rel.Prog.tailLax                                                         | Lang.Laws.Prog.tailLax                                                                 | same                                                                                                               |
| Rel.Prog.lamBotElems_iff                                                 | Lang.Laws.Prog.lamBotElems_iff                                                         | same                                                                                                               |
| Rel.Prog.foldrNil                                                        | Lang.Laws.Prog.foldrNil                                                                | same                                                                                                               |
| Rel.Prog.topNil                                                          | Lang.Laws.Prog.topNil                                                                  | same                                                                                                               |
| Rel.Prog.nilNat                                                          | Lang.Laws.Prog.nilNat                                                                  | same                                                                                                               |
| Rel.Prog.consNat                                                         | Lang.Laws.Prog.consNat                                                                 | same                                                                                                               |
| Rel.Prog.typeFunctor                                                     | Lang.Laws.Prog.typeFunctor                                                             | same                                                                                                               |
| Rel.Prog.zipLax                                                          | Lang.Laws.Prog.zipLax                                                                  | same                                                                                                               |
| Rel.Prog.unsnocL                                                         | Lang.Laws.Prog.unsnocL                                                                 | same                                                                                                               |
| Rel.Prog.lastLax                                                         | Lang.Laws.Prog.lastLax                                                                 | same                                                                                                               |
| Rel.Prog.initLax                                                         | Lang.Laws.Prog.initLax                                                                 | same                                                                                                               |
| Rel.Prog.sumRelator                                                      | Core.Relator.sum                                                                       | its map is this junction by junc_inl_inr_eq_liftRel                                                                |
| Rel.Prelude.«_aux_Rel_Lang_Laws_Prog___macroRules_Rel_Prelude_term_⊕__1» | -                                                                                      | the macro of a Lean notation                                                                                       |
| Rel.Prelude.«term_⊕_»                                                    | -                                                                                      | a Lean notation                                                                                                    |
| Rel.Prog.junc_inl_eq_liftRel                                             | Lang.Laws.Vec.sectRelator                                                              | its map at T is sect T by definition                                                                               |
| Rel.Prog.snocBase                                                        | Lang.Laws.GreedyFold.snocBase                                                          | same                                                                                                               |
| Rel.Prog.sectRelator                                                     | Lang.Laws.Vec.sectRelator                                                              | same                                                                                                               |
| Rel.Prog.sectSup                                                         | Lang.Laws.Prog.sectSup                                                                 | same                                                                                                               |
| Rel.Prog.recipInter                                                      | Core.Allegory.Basic.Allegory.recip_inf                                                 | same                                                                                                               |
| Rel.Prog.domInter                                                        | Lang.Laws.Prog.domInter                                                                | same                                                                                                               |
| Rel.Prog.lamEstDom                                                       | Lang.Laws.Prog.lamEstDom                                                               | same                                                                                                               |
| Rel.Prog.lamEst                                                          | Lang.Laws.Prog.lamEst                                                                  | the right side is S ⊓ (S ° \ ((Q ⊔ 𝟙) °))                                                                          |
| Rel.Prog.lamEstIff                                                       | Lang.Laws.Prog.lamEstIff                                                               | asks for Decided, where rel uses classical logic                                                                   |
| Rel.Prog.longGreatest                                                    | Lang.Laws.Prog.longGreatest                                                            | asks for Decided, where rel uses classical logic                                                                   |
| Rel.Prog.lamSimpleEst                                                    | Lang.Laws.Prog.lamSimpleEst                                                            | same                                                                                                               |
| Rel.Prog.lamIndicatorEst                                                 | Lang.Laws.Prog.lamIndicatorEst                                                         | asks for Decided, where rel uses classical logic                                                                   |
| Rel.Prog.mapComplDom                                                     | Lang.Laws.Prog.mapComplDom                                                             | same                                                                                                               |
| Rel.Prog.corefComplDom                                                   | Lang.Laws.Prog.corefComplDom                                                           | same                                                                                                               |
| Rel.Prog.domIdem                                                         | Lang.Laws.Prog.domIdem                                                                 | same                                                                                                               |
| Rel.Prog.domFst                                                          | Lang.Laws.Prog.domFst                                                                  | same                                                                                                               |
| Rel.Prog.simpleDomComp                                                   | Lang.Laws.Prog.simpleDomComp                                                           | same                                                                                                               |
| Rel.Prog.domId                                                           | Lang.Laws.Prog.domId                                                                   | same                                                                                                               |
| Rel.Prog.lamSetMemDom                                                    | Lang.Laws.Thinning.lamSetMemDom                                                        | same                                                                                                               |
| Rel.Prog.domLeId                                                         | Lang.Laws.Prog.domLeId                                                                 | same                                                                                                               |
| Rel.Prog.domCompDomSup                                                   | Lang.Laws.Prog.domCompDomSup                                                           | same                                                                                                               |
| Rel.Prog.mapEntire                                                       | Lang.Laws.Prog.mapEntire                                                               | same                                                                                                               |
| Rel.Prog.compTopEntire                                                   | Lang.Laws.Prog.compTopEntire                                                           | same                                                                                                               |
| Rel.Prog.mapBranch                                                       | Lang.Laws.Prog.mapBranch                                                               | same                                                                                                               |
| Rel.Prog.rangeLeId                                                       | Lang.Laws.Prog.rangeLeId                                                               | same                                                                                                               |
| Rel.Prog.rangeIdem                                                       | Core.Allegory.Basic.Allegory.corefl_comp_self                                          | at rangeLeId                                                                                                       |
| Rel.Prog.ranConv                                                         | Core.Allegory.Basic.Allegory.dom_comp_self                                             | at R °                                                                                                             |
| Rel.Prog.pairOutl                                                        | Lang.Laws.Prog.pairOutl                                                                | same                                                                                                               |
| Rel.Prog.pairOutr                                                        | Lang.Laws.Prog.pairOutr                                                                | same                                                                                                               |
| Rel.Prog.outlEntire                                                      | Lang.Laws.Prog.outlEntire                                                              | same                                                                                                               |
| Rel.Prog.outrEntire                                                      | Lang.Laws.Prog.outrEntire                                                              | same                                                                                                               |
| Rel.Prog.topOneSimple                                                    | Lang.Laws.Prog.topOneSimple                                                            | same                                                                                                               |
| Rel.Prog.outrSimple                                                      | Lang.Laws.Prog.outrSimple                                                              | same                                                                                                               |
| Rel.Prog.outlSimple                                                      | Lang.Laws.Prog.outlSimple                                                              | same                                                                                                               |
| Rel.Prog.domSimple                                                       | Lang.Laws.Prog.domSimple                                                               | same                                                                                                               |
| Rel.Prog.pairDomOutl                                                     | Lang.Laws.Prog.pairDomOutl                                                             | same                                                                                                               |
| Rel.Prog.prodSupLeft                                                     | Lang.Laws.Prog.prodSupLeft                                                             | same                                                                                                               |
| Rel.Prog.prodEntire                                                      | Lang.Laws.Prog.prodEntire                                                              | same                                                                                                               |
| Rel.Prog.prodRecip                                                       | Lang.Laws.Prog.prodRecip                                                               | same                                                                                                               |
| Rel.Prog.prodCompFst                                                     | Lang.Laws.Prog.prodCompFst                                                             | same                                                                                                               |
| Rel.Prog.prodCompSnd                                                     | Lang.Laws.Prog.prodCompSnd                                                             | same                                                                                                               |
| Rel.Prog.prodCompFstEntire                                               | Lang.Laws.Prog.prodCompFstEntire                                                       | same                                                                                                               |
| Rel.Prog.prodSimple                                                      | Lang.Laws.Prog.prodSimple                                                              | same                                                                                                               |
| Rel.Prog.simpleComp                                                      | Core.Allegory.Basic.Allegory.simple_comp                                               | same                                                                                                               |
| Rel.Prog.simpleCover                                                     | Lang.Laws.Prog.simpleCover                                                             | same                                                                                                               |
| Rel.Prog.prodCompSndEntire                                               | Lang.Laws.Prog.prodCompSndEntire                                                       | same                                                                                                               |
| Rel.Prog.lamIdEntire                                                     | Programs.Aop.A7_1.lamIdEntire                                                          | same                                                                                                               |
| Rel.Prog.wrapMem                                                         | Lang.Laws.Prog.wrapMem                                                                 | same                                                                                                               |
| Rel.Prog.snocMem                                                         | Lang.Laws.Prog.snocMem                                                                 | same                                                                                                               |
| Rel.Prog.consMem                                                         | Lang.Laws.Prog.consMem                                                                 | same                                                                                                               |
| Rel.Prog.prodAssocNat                                                    | Lang.Laws.Prog.prodAssocNat                                                            | same                                                                                                               |
| Rel.Prog.prodComp                                                        | Lang.Laws.Prog.prodComp                                                                | same                                                                                                               |
| Rel.Prog.prodId                                                          | Lang.Laws.Prog.prodId                                                                  | same                                                                                                               |
| Rel.Prog.pairProdAssocr                                                  | Lang.Laws.Prog.pairProdAssocr                                                          | same                                                                                                               |
| Rel.Prog.prodInterchange                                                 | Lang.Laws.Prog.prodInterchange                                                         | same                                                                                                               |
| Rel.Prog.foldRP_fmapFusion                                               | Lang.Laws.Prog.foldRP_fmapFusion                                                       | same                                                                                                               |
| Rel.Prog.catNat                                                          | Lang.Laws.Prog.catNat                                                                  | same                                                                                                               |
| Rel.Prog.concatNat                                                       | Lang.Laws.Prog.concatNat                                                               | same                                                                                                               |
| Rel.Prog.foldDropFusion                                                  | Lang.Laws.Prog.foldDropFusion                                                          | same                                                                                                               |
| Rel.Prog.pairRecipPair                                                   | Lang.Laws.Prog.pairRecipPair                                                           | same                                                                                                               |
| Rel.Prog.recipPairPairLe                                                 | Lang.Laws.Prog.recipPairPairLe                                                         | same                                                                                                               |
| Rel.Prog.compPairLe                                                      | Lang.Laws.Prog.compPairLe                                                              | same                                                                                                               |
| Rel.Prog.pairFstLe                                                       | Lang.Laws.Prog.pairFstLe                                                               | same                                                                                                               |
| Rel.Prog.pairSndLe                                                       | Lang.Laws.Prog.pairSndLe                                                               | same                                                                                                               |
| Rel.Prog.pairFstSnd                                                      | Lang.Laws.Prog.pairFstSnd                                                              | same                                                                                                               |
| Rel.Prog.mapCompPairGe                                                   | Lang.Laws.Prog.mapCompPairGe                                                           | same                                                                                                               |
| Rel.Prog.pairSup                                                         | Lang.Laws.Prog.pairSup                                                                 | same                                                                                                               |
| Rel.Prog.pairIdDom                                                       | Lang.Laws.Prog.pairIdDom                                                               | same                                                                                                               |
| Rel.Prog.pairIdCover                                                     | Lang.Laws.Prog.pairIdCover                                                             | same                                                                                                               |
| Rel.Prog.pairIdCorefDom                                                  | Lang.Laws.Prog.pairIdCorefDom                                                          | same                                                                                                               |
| Rel.Prog.pairIdPairFst                                                   | Lang.Laws.Prog.pairIdPairFst                                                           | same                                                                                                               |
| Rel.Prog.simpleCompDomPair                                               | Lang.Laws.Prog.simpleCompDomPair                                                       | same                                                                                                               |
| Rel.Prog.pairIdDomFst                                                    | Lang.Laws.Prog.pairIdDomFst                                                            | same                                                                                                               |
| Rel.Prog.swapSwap                                                        | Lang.Laws.Prog.swapSwap                                                                | same                                                                                                               |
| Rel.Prog.swapConv                                                        | Lang.Laws.Prog.swapConv                                                                | same                                                                                                               |
| Rel.Prog.swapSimple                                                      | Lang.Laws.Prog.swapSimple                                                              | same                                                                                                               |
| Rel.Prog.swapEntire                                                      | Lang.Laws.Prog.swapEntire                                                              | same                                                                                                               |
| Rel.Prog.swapFst                                                         | Lang.Laws.Prog.swapFst                                                                 | same                                                                                                               |
| Rel.Prog.swapSnd                                                         | Lang.Laws.Prog.swapSnd                                                                 | same                                                                                                               |
| Rel.Prog.swapCompSup                                                     | Lang.Laws.Prog.swapCompSup                                                             | same                                                                                                               |
| Rel.Prog.topCompSimple                                                   | Lang.Laws.Prog.topCompSimple                                                           | same                                                                                                               |
| Rel.Prog.pairTopFst                                                      | Lang.Laws.Prog.pairTopFst                                                              | same                                                                                                               |
| Rel.Prog.pairTopSnd                                                      | Lang.Laws.Prog.pairTopSnd                                                              | same                                                                                                               |
| Rel.Prog.pairTopSimple                                                   | Lang.Laws.Prog.pairTopSimple                                                           | same                                                                                                               |
| Rel.Prog.pairTopEntire                                                   | Lang.Laws.Prog.pairTopEntire                                                           | same                                                                                                               |
| Rel.Prog.prodFstInfSnd                                                   | Lang.Laws.Prog.prodFstInfSnd                                                           | same                                                                                                               |
| Rel.Prog.prodPairTopTag                                                  | Lang.Laws.Prog.prodPairTopTag                                                          | same                                                                                                               |
| Rel.Prog.juncUnique                                                      | Lang.Laws.Prog.juncUnique                                                              | same                                                                                                               |
| Rel.Prog.juncEq                                                          | Lang.Laws.Prog.juncEq                                                                  | same                                                                                                               |
| Rel.Prog.inlInlRecip                                                     | Lang.Laws.Prog.inlInlRecip                                                             | same                                                                                                               |
| Rel.Prog.inlSimple                                                       | Lang.Laws.Prog.inlSimple                                                               | same                                                                                                               |
| Rel.Prog.inrSimple                                                       | Lang.Laws.Prog.inrSimple                                                               | same                                                                                                               |
| Rel.Prog.inrInrRecip                                                     | Lang.Laws.Prog.inrInrRecip                                                             | same                                                                                                               |
| Rel.Prog.inlInrRecip                                                     | Lang.Laws.Prog.inlInrRecip                                                             | same                                                                                                               |
| Rel.Prog.inrInlRecip                                                     | Lang.Laws.Prog.inrInlRecip                                                             | same                                                                                                               |
| Rel.Prog.juncEqLeft                                                      | Lang.Laws.Prog.juncEqLeft                                                              | same                                                                                                               |
| Rel.Prog.juncEqRight                                                     | Lang.Laws.Prog.juncEqRight                                                             | same                                                                                                               |
| Rel.Prog.permSimple                                                      | Lang.Laws.Prog.permSimple                                                              | same                                                                                                               |
| Rel.Prog.permInj                                                         | Lang.Laws.Prog.permInj                                                                 | same                                                                                                               |
| Rel.Prog.permDom                                                         | Lang.Laws.Prog.permDom                                                                 | same                                                                                                               |
| Rel.Prog.permRan                                                         | Lang.Laws.Prog.permRan                                                                 | same                                                                                                               |
| Rel.Prog.recipRdiv                                                       | Lang.Laws.Prog.recipRdiv                                                               | same                                                                                                               |
| Rel.Prog.ldivId                                                          | Lang.Laws.Prog.ldivId                                                                  | same                                                                                                               |
| Rel.Prog.ldivMono                                                        | Lang.Laws.Prog.ldivMono                                                                | same                                                                                                               |
| Rel.Prog.ldivCancel                                                      | Core.Allegory.Division.DivisionAllegory.comp_ldiv_self_le                              | same                                                                                                               |
| Rel.Prog.ldivTrans                                                       | Core.Allegory.Division.DivisionAllegory.comp_ldiv_self_le                              | then R ≫ R ≤ R, under galois_ldiv                                                                                  |
| Rel.Prog.supIdTrans                                                      | Core.Allegory.Basic.DistributiveAllegory.sup_id_comp_sup_id_le                         | same                                                                                                               |
| Rel.Prog.litDiagLe                                                       | Lang.Laws.Prog.litDiagLe                                                               | same                                                                                                               |
| Rel.Prog.ranDomComp                                                      | Lang.Laws.Prog.ranDomComp                                                              | same                                                                                                               |
| Rel.Prog.ranLdivSdiff                                                    | Lang.Laws.Prog.ranLdivSdiff                                                            | asks for Decided P                                                                                                 |
| Rel.Prog.nuLdivFix                                                       | Lang.Laws.Prog.nuLdivFix                                                               | asks that A and B be flat and s, U, V, R, S decided                                                                |
| Rel.Prog.Row.est_cor                                                     | Lang.Laws.Prog.est_cor                                                                 | same                                                                                                               |
| Rel.Prog.flatten_le_concat                                               | Lang.Laws.Prog.flatten_le_concat                                                       | same                                                                                                               |
| Rel.Prog.estConcat                                                       | Lang.Laws.Relator.estConcat                                                            | same                                                                                                               |
| Rel.Prog.cons713                                                         | Lang.Laws.Prog.cons713                                                                 | same                                                                                                               |
| Rel.Prog.mapEstSetify                                                    | Lang.Laws.Prog.mapEstSetify                                                            | same                                                                                                               |
| Rel.Prog.greedyCons                                                      | Lang.Laws.GreedyFold.greedy                                                            | at F(X) = 1 + D × X; asks for Decided (Λ H ≫ est R), and not for the premise dom (Λ T) = 𝟙, which rel does not use |
| Rel.Prog.greedySnoc                                                      | Lang.Laws.GreedyFold.greedy                                                            | at F(X) = 1 + X × D; asks for Decided (Λ H ≫ est R), and not for the premise dom (Λ T) = 𝟙, which rel does not use |
| Rel.Prog.greedySnocContext                                               | Lang.Laws.GreedyFold.greedySnocContext                                                 | asks for Decided C (rel's P) and Decided (Λ H ≫ est R)                                                             |
| Rel.Prog.greedyConsContext                                               | Lang.Laws.GreedyFold.greedyConsContext                                                 | asks for Decided C (rel's P) and Decided (Λ H ≫ est R)                                                             |
| Rel.Prog.sectId                                                          | Lang.Laws.Vec.sectRelator                                                              | its field map_id                                                                                                   |
| Rel.Prog.foldInitial                                                     | Lang.Laws.Thinning.foldInitial                                                         | same                                                                                                               |
| Rel.Prog.foldRPInitial                                                   | Lang.Laws.Thinning.foldRPInitial                                                       | same                                                                                                               |
| Rel.Prog.lamThin                                                         | Lang.Laws.Thinning.lamThin                                                             | same                                                                                                               |

## Rel.Lang.Laws.Relator

| rel                                  | ours                                          | statement                                             |
|--------------------------------------|-----------------------------------------------|-------------------------------------------------------|
| Rel.Lang.PF.mapDen                   | Lang.Alpha.relator                            | its field map                                         |
| Rel.Lang.PF.toEl_surj                | Lang.Alpha.toEl_ofEl                          | toEl has an inverse                                   |
| Rel.Lang.PF.map_den                  | -                                             | a term and its relation                               |
| Rel.Lang.forall₂_graph               | Lang.Laws.Count.mapL_graph                    | same                                                  |
| Rel.Lang.mapDen_eq_listRelator       | -                                             | Core.Relator.listRelator has mapDen as its map        |
| Rel.Lang.Prim.den_mapRow_listRelator | -                                             | Core.Relator.listRelator has mapDen as its map        |
| Rel.Lang.snocRelator                 | Lang.Laws.Prog.snocNat                        | the source of the naturality is written out with prod |
| Rel.Lang.nilNat_den                  | Lang.Laws.Prog.nilNat                         | same                                                  |
| Rel.Lang.consNat_den                 | Lang.Laws.Prog.consNat                        | same                                                  |
| Rel.Lang.snocNat_den                 | Lang.Laws.Prog.snocNat                        | same                                                  |
| Rel.Lang.alphaNat                    | Lang.Laws.Prog.snocNat, Lang.Laws.Prog.nilNat | the two legs apart                                    |
| Rel.Lang.junc_inl                    | Core.Allegory.Model.Obj.inl_junc              | read at a pair                                        |
| Rel.Lang.junc_inr                    | Core.Allegory.Model.Obj.inr_junc              | read at a pair                                        |
| Rel.Lang.PF.mem                      | Lang.Laws.Relator.PF.mem                      | same                                                  |
| Rel.Lang.PF.memT                     | Lang.Laws.Relator.PF.memT                     | same                                                  |
| Rel.Lang.listMem_lax                 | Lang.Laws.Relator.listMem_lax                 | same                                                  |
| Rel.Lang.PF.mem_lax                  | Lang.Laws.Relator.PF.mem_lax                  | same                                                  |
| Rel.Lang.listMembership              | Lang.Laws.Relator.listMembership              | same                                                  |
| Rel.Lang.listMem_flatten             | Lang.Laws.Relator.listMem_flatten             | same                                                  |
| Rel.Lang.listMemTrans                | Lang.Laws.Relator.listMem_lax                 | with Core.RelatorCat.Basic.laxNat                     |
| Rel.Lang.PF.memT_lax                 | Lang.Laws.Relator.PF.memT_lax                 | same                                                  |
| Rel.Lang.PF.mapDen_local             | Lang.Laws.Relator.PF.mapDen_local             | same                                                  |
| Rel.Lang.PF.memT_local               | Lang.Laws.Relator.PF.memT_local               | same                                                  |
| Rel.Lang.PF.membership               | Lang.Laws.Relator.PF.membership               | same                                                  |

## Rel.Lang.Laws.RemoveDup

| rel                              | ours                                                      | statement                                                            |
|----------------------------------|-----------------------------------------------------------|----------------------------------------------------------------------|
| Rel.Prog.RemoveDup.key           | -                                                         | Mathlib's WithTop as a key; Least compares the lists themselves here |
| Rel.Prog.RemoveDup.Lt            | Lang.Laws.RemoveDup.Lists.Lt                              | same                                                                 |
| Rel.Prog.RemoveDup.Cand          | Lang.Laws.RemoveDup.Lists.Cand                            | same                                                                 |
| Rel.Prog.RemoveDup.Least         | Lang.Laws.RemoveDup.Lists.Least                           | same                                                                 |
| Rel.Prog.RemoveDup.before_trans  | Lang.Laws.RemoveDup.Lists.before_trans                    | same                                                                 |
| Rel.Prog.RemoveDup.before_irrefl | Lang.Laws.RemoveDup.Lists.before_irrefl                   | same                                                                 |
| Rel.Prog.RemoveDup.before_asymm  | Lang.Laws.RemoveDup.Lists.before_asymm                    | same                                                                 |
| Rel.Prog.RemoveDup.lt_ext        | Lang.Laws.RemoveDup.Lists.lt_ext                          | same                                                                 |
| Rel.Prog.RemoveDup.lt_diff       | Lang.Laws.RemoveDup.Lists.lt_diff                         | same                                                                 |
| Rel.Prog.RemoveDup.shape         | Lang.Laws.RemoveDup.Lists.shape                           | same                                                                 |
| Rel.Prog.RemoveDup.split_sub     | Lang.Laws.RemoveDup.Lists.split_sub                       | same                                                                 |
| Rel.Prog.RemoveDup.cand_keep     | Lang.Laws.RemoveDup.Lists.cand_keep                       | same                                                                 |
| Rel.Prog.RemoveDup.cand_drop     | Lang.Laws.RemoveDup.Lists.cand_drop                       | same                                                                 |
| Rel.Prog.RemoveDup.least_mem     | Lang.Laws.RemoveDup.Lists.least_mem                       | same                                                                 |
| Rel.Prog.RemoveDup.least_dom     | Lang.Laws.RemoveDup.Lists.least_dom                       | asks for Decided R                                                   |
| Rel.Prog.RemoveDup.cand_tops     | Lang.Laws.RemoveDup.Lists.cand_tops                       | same                                                                 |
| Rel.Prog.RemoveDup.least_sub     | Lang.Laws.RemoveDup.Lists.least_sub                       | same                                                                 |
| Rel.Prog.RemoveDup.least_self    | Lang.Laws.RemoveDup.Lists.least_self                      | same                                                                 |
| Rel.Prog.RemoveDup.lex_cons_iff  | -                                                         | Mathlib's List.Lex; Lt is a definition by cases here                 |
| Rel.Prog.RemoveDup.lex_key       | Lang.Laws.RemoveDup.Lists.lex_key                         | same                                                                 |
| Rel.Prog.RemoveDup.cand_len      | Lang.Laws.RemoveDup.Lists.cand_len                        | same                                                                 |
| Rel.Prog.RemoveDup.pairwiseIff   | Lang.Laws.RemoveDup.Lists.pairwiseIff                     | same                                                                 |
| Rel.Prog.RemoveDup.setifyEq      | Lang.Laws.RemoveDup.Lists.setifyEq                        | same                                                                 |
| Rel.Prog.RemoveDup.candIff       | Lang.Laws.RemoveDup.Rows.candIff                          | same                                                                 |
| Rel.Prog.RemoveDup.termCandR     | Lang.Laws.RemoveDup.Rows.candR                            | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termBeforeR   | Lang.Laws.RemoveDup.Rows.beforeR                          | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termLaterR    | Lang.Laws.RemoveDup.Rows.laterR                           | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termGuardR    | Lang.Laws.RemoveDup.Rows.guardR                           | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termGstepR    | Lang.Laws.RemoveDup.Rows.GstepR                           | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termAboveR    | Lang.Laws.RemoveDup.Rows.aboveR                           | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termOnStR     | Lang.Laws.RemoveDup.Rows.onStR                            | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termCutR      | Lang.Laws.AopA7_7_TakeWhile.cutR                          | at aboveR; a local notation in rel                                   |
| Rel.Prog.RemoveDup.termTopsR     | Lang.Laws.RemoveDup.Rows.topsR                            | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termHR        | Lang.Laws.RemoveDup.Rows.HR                               | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termKeepR     | Lang.Laws.RemoveDup.Rows.keepR                            | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.termInvR      | Lang.Laws.RemoveDup.Rows.invR                             | a definition; a local notation in rel                                |
| Rel.Prog.RemoveDup.GstepIff      | Lang.Laws.RemoveDup.Rows.GstepIff                         | same                                                                 |
| Rel.Prog.RemoveDup.catIff        | Lang.Laws.RemoveDup.Rows.catIff                           | same                                                                 |
| Rel.Prog.RemoveDup.beforeIff     | Lang.Laws.RemoveDup.Rows.beforeIff                        | same                                                                 |
| Rel.Prog.RemoveDup.tailsIff      | Lang.Laws.RemoveDup.Rows.tailsIff                         | same                                                                 |
| Rel.Prog.RemoveDup.tails_ne      | Lang.Laws.RemoveDup.Rows.tails_ne                         | same                                                                 |
| Rel.Prog.RemoveDup.LaterL        | Lang.Laws.RemoveDup.Rows.LaterL                           | same                                                                 |
| Rel.Prog.RemoveDup.laterIff      | Lang.Laws.RemoveDup.Rows.laterIff                         | same                                                                 |
| Rel.Prog.RemoveDup.setifyMem     | Lang.Laws.RemoveDup.Rows.setifyMem                        | same                                                                 |
| Rel.Prog.RemoveDup.setifyTotal   | Lang.Laws.RemoveDup.Rows.setifyTotal                      | same                                                                 |
| Rel.Prog.RemoveDup.laterL_map    | Lang.Laws.RemoveDup.Rows.laterL_map                       | same                                                                 |
| Rel.Prog.RemoveDup.laterL_split  | Lang.Laws.RemoveDup.Rows.laterL_split                     | the conclusion says setify (heads zs) R                              |
| Rel.Prog.RemoveDup.cand_snoc     | Lang.Laws.RemoveDup.Lists.cand_snoc                       | same                                                                 |
| Rel.Prog.RemoveDup.foldCand      | Lang.Laws.RemoveDup.Rows.foldCand                         | same                                                                 |
| Rel.Prog.RemoveDup.laterL_total  | Lang.Laws.RemoveDup.Rows.laterL_total                     | same                                                                 |
| Rel.Prog.RemoveDup.setify_unique | Lang.Laws.RemoveDup.Rows.setify_unique                    | same                                                                 |
| Rel.Prog.RemoveDup.laterL_unique | Lang.Laws.RemoveDup.Rows.laterL_unique                    | same                                                                 |
| Rel.Prog.RemoveDup.guardIff      | Lang.Laws.RemoveDup.Rows.guardIff                         | same                                                                 |
| Rel.Prog.RemoveDup.Inv           | Lang.Laws.RemoveDup.Rows.Inv                              | same                                                                 |
| Rel.Prog.RemoveDup.candSwap      | Lang.Laws.RemoveDup.Rows.candSwap                         | same                                                                 |
| Rel.Prog.RemoveDup.candFold      | Lang.Laws.RemoveDup.Rows.candFold                         | same                                                                 |
| Rel.Prog.RemoveDup.laterSimple   | Lang.Laws.RemoveDup.Rows.laterSimple                      | same                                                                 |
| Rel.Prog.RemoveDup.laterEntire   | Lang.Laws.RemoveDup.Rows.laterEntire                      | same                                                                 |
| Rel.Prog.RemoveDup.guardLe       | Lang.Laws.RemoveDup.Rows.guardLe                          | same                                                                 |
| Rel.Prog.RemoveDup.guardInit     | Lang.Laws.RemoveDup.Rows.guardInit                        | same                                                                 |
| Rel.Prog.RemoveDup.beforeTotal   | Lang.Laws.RemoveDup.Rows.beforeTotal                      | same                                                                 |
| Rel.Prog.RemoveDup.beforeTrans   | Lang.Laws.RemoveDup.Rows.beforeTrans                      | same                                                                 |
| Rel.Prog.RemoveDup.beforeAsymm   | Lang.Laws.RemoveDup.Rows.beforeAsymm                      | same                                                                 |
| Rel.Prog.RemoveDup.foldNodup     | Lang.Laws.RemoveDup.Rows.foldNodup                        | same                                                                 |
| Rel.Prog.RemoveDup.nilLam        | Lang.Laws.RemoveDup.Lists.nilLam                          | Listed, a list for each input as data; rel says that there is one    |
| Rel.Prog.RemoveDup.GstepLam      | Lang.Laws.RemoveDup.Rows.GstepLam                         | Listed, a list for each input as data; rel says that there is one    |
| Rel.Prog.RemoveDup.foldLam       | Lang.Laws.RemoveDup.Rows.foldLam                          | at a list whose members are the image, in place of lamDen            |
| Rel.Prog.RemoveDup.supOneIff     | Lang.Laws.NextGreater.or_one                              | asks for a reading that can be decided                               |
| Rel.Prog.RemoveDup.estStep       | Lang.Laws.RemoveDup.Rows.estStep                          | same                                                                 |
| Rel.Prog.RemoveDup.greedyMono    | Lang.Laws.RemoveDup.Rows.greedyMono                       | same                                                                 |
| Rel.Prog.RemoveDup.foldLeast     | Lang.Laws.RemoveDup.Rows.foldLeast                        | same                                                                 |
| Rel.Prog.RemoveDup.keepIff       | Lang.Laws.RemoveDup.Rows.keepIff                          | same                                                                 |
| Rel.Prog.RemoveDup.topsIff       | Lang.Laws.AopA7_7_TakeWhile.cutIff                        | at aboveR, the first part of the pair that tops gives                |
| Rel.Prog.RemoveDup.topsSnocIff   | Lang.Laws.RemoveDup.Rows.topsSnocIff                      | same                                                                 |
| Rel.Prog.RemoveDup.HIff          | Lang.Laws.RemoveDup.Rows.HIff                             | same                                                                 |
| Rel.Prog.RemoveDup.topsSnocLam   | Lang.Laws.RemoveDup.Rows.topsSnocLam                      | Listed, a list for each input as data; rel says that there is one    |
| Rel.Prog.RemoveDup.HLam          | Lang.Laws.RemoveDup.Rows.HLam                             | Listed, a list for each input as data; rel says that there is one    |
| Rel.Prog.RemoveDup.keepLam       | Lang.Laws.RemoveDup.Rows.keepLam                          | Listed, a list for each input as data; rel says that there is one    |
| Rel.Prog.RemoveDup.invIff        | Lang.Laws.RemoveDup.Rows.invIff                           | same                                                                 |
| Rel.Prog.RemoveDup.beforeTr      | Lang.Laws.RemoveDup.Rows.beforeTr                         | same                                                                 |
| Rel.Prog.RemoveDup.beforeAnti    | Lang.Laws.RemoveDup.Rows.beforeAnti                       | same                                                                 |
| Rel.Prog.RemoveDup.HGle          | Lang.Laws.RemoveDup.Rows.HGle                             | same                                                                 |
| Rel.Prog.RemoveDup.GHdom         | Lang.Laws.RemoveDup.Rows.GHdom                            | same                                                                 |
| Rel.Prog.RemoveDup.topsLam       | Lang.Laws.RemoveDup.Rows.topsLam                          | Listed, a list for each input as data; rel says that there is one    |
| Rel.Prog.RemoveDup.topsShorter   | Lang.Laws.RemoveDup.Rows.topsShorter                      | same                                                                 |
| Rel.Prog.RemoveDup.stackInv      | Lang.Laws.RemoveDup.Rows.stackInv                         | same                                                                 |

## Rel.Lang.Laws.Tree

| rel                                                                  | ours                        | statement                    |
|----------------------------------------------------------------------|-----------------------------|------------------------------|
| Rel.Prog.tipF                                                        | Lang.Laws.Tree.tipF         | same                         |
| Rel.Prog.nodeF                                                       | Lang.Laws.Tree.nodeF        | same                         |
| Rel.Obj.tipTree                                                      | Lang.Laws.Tree.tipTree      | same                         |
| Rel.Obj.nodeTree                                                     | Lang.Laws.Tree.nodeTree     | same                         |
| Rel.Prog.foldTip                                                     | Lang.Laws.Tree.foldTip      | same                         |
| Rel.Prog.«_aux_Rel_Lang_Laws_Tree___macroRules_Rel_Prog_term⦇_⦈_1_1» | -                           | the macro of a Lean notation |
| Rel.Prog.«term⦇_⦈_1»                                                 | -                           | a Lean notation              |
| Rel.Prog.foldNode                                                    | Lang.Laws.Tree.foldNode     | same                         |
| Rel.Prog.tip                                                         | Lang.Laws.Tree.tip          | same                         |
| Rel.Prog.bin                                                         | Lang.Laws.Tree.bin          | same                         |
| Rel.Prog.null                                                        | Lang.Laws.Tree.null         | same                         |
| Rel.Prog.fork                                                        | Lang.Laws.Tree.fork         | same                         |
| Rel.Prog.tipFold                                                     | Lang.Laws.Tree.tipFold      | same                         |
| Rel.Prog.binFold                                                     | Lang.Laws.Tree.binFold      | same                         |
| Rel.Prog.foldNodeHylo                                                | Lang.Laws.Tree.foldNodeHylo | same                         |

## Rel.Lang.Laws.Vec

| rel                                 | ours                                                                                           | statement                                                              |
|-------------------------------------|------------------------------------------------------------------------------------------------|------------------------------------------------------------------------|
| Rel.Programs.ListFix.f2get          | Lang.Laws.Vec.f2get                                                                            | same                                                                   |
| Rel.Programs.ListFix.f2ex           | Lang.Laws.Vec.f2ex                                                                             | same                                                                   |
| Rel.Programs.ListFix.vecMap_iff     | Lang.Laws.Vec.vecMap_iff                                                                       | same                                                                   |
| Rel.Programs.ListFix.tau_iff        | Lang.Laws.Vec.tau_iff                                                                          | same                                                                   |
| Rel.Programs.ListFix.setInsert_iff  | Lang.Laws.Vec.setInsert_iff                                                                    | same                                                                   |
| Rel.Programs.ListFix.zipN_iff       | Lang.Laws.Vec.zipN_iff                                                                         | same                                                                   |
| Rel.Programs.ListFix.setifyNLax     | Lang.Laws.Vec.setifyNLax                                                                       | same                                                                   |
| Rel.Programs.ListFix.TSpec          | Lang.Laws.Vec.TSpec                                                                            | same                                                                   |
| Rel.Programs.ListFix.transSpec      | Lang.Laws.Vec.transSpec                                                                        | same                                                                   |
| Rel.Programs.ListFix.transTotal     | Lang.Laws.Vec.transTotal                                                                       | same                                                                   |
| Rel.Programs.ListFix.transDen       | Lang.Laws.Vec.transDen                                                                         | same                                                                   |
| Rel.Programs.ListFix.transLax       | Lang.Laws.Vec.transLax                                                                         | same                                                                   |
| Rel.Programs.ListFix.toListNT       | Lang.Laws.Vec.toListNLax                                                                       | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.toListNConvT   | Lang.Laws.Vec.toListNConvLax                                                                   | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.upT            | Programs.ListFixCalc.upLax                                                                     | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.downT          | Programs.ListFixCalc.downLax                                                                   | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.upNLax         | Lang.Laws.Vec.upNLax                                                                           | same                                                                   |
| Rel.Programs.ListFix.downNLax       | Lang.Laws.Vec.downNLax                                                                         | same                                                                   |
| Rel.Programs.ListFix.lamIdDom       | Programs.Aop.A7_1.lamIdEntire                                                                  | one proof: the module Vec exports it as lamIdDom                       |
| Rel.Programs.ListFix.toListNDom     | Lang.Laws.Prog.lamListedEntire                                                                 | at the graph toListN                                                   |
| Rel.Programs.ListFix.toListNConvDom | Lang.Laws.Prog.lamListedEntire                                                                 | at Lang.Laws.Vec.listed-ofListN                                        |
| Rel.Programs.ListFix.upDom          | Lang.Laws.Prog.lamListedEntire                                                                 | at Lang.Laws.Vec.listed-up                                             |
| Rel.Programs.ListFix.downDom        | Lang.Laws.Prog.lamListedEntire                                                                 | at Lang.Laws.Vec.listed-down                                           |
| Rel.Programs.ListFix.movesDom       | Lang.Laws.Vec.movesDom                                                                         | same                                                                   |
| Rel.Programs.ListFix.movesStep      | Lang.Laws.Vec.movesStep                                                                        | same                                                                   |
| Rel.Programs.ListFix.movesLax       | Lang.Laws.Vec.movesLax                                                                         | same                                                                   |
| Rel.Programs.ListFix.setifyT        | Lang.Laws.Vec.setifyNLax                                                                       | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.transT         | Lang.Laws.Vec.transLax                                                                         | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.movesT         | Lang.Laws.Vec.movesLax                                                                         | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.zipNLax        | Lang.Laws.Vec.zipNLax                                                                          | same                                                                   |
| Rel.Programs.ListFix.zipFLax        | Lang.Laws.Vec.zipFLax                                                                          | same                                                                   |
| Rel.Programs.ListFix.zipFT          | Lang.Laws.Vec.zipFLax                                                                          | the square; laxNat makes the transformation                            |
| Rel.Programs.ListFix.estMem         | Lang.Laws.Prog.member_iff                                                                      | the definition of est, read on the members                             |
| Rel.Programs.ListFix.pMemLax        | Lang.Laws.Prog.powerMembership                                                                 | its field lax                                                          |
| Rel.Programs.ListFix.pMemLaxRecip   | Core.Allegory.Division.DivisionAllegory.recip_comp_powerRel_le                                 | at elems ≫ ∋, with powerRel, which is mapP by powerRel_eq_mapP         |
| Rel.Programs.ListFix.pMin           | Lang.Laws.Prog.powerMembership, Core.Allegory.Division.DivisionAllegory.recip_comp_powerRel_le | one for each part of the meet: the field lax, and the law at elems ≫ ∋ |
| Rel.Programs.ListFix.pEst           | Lang.Laws.Vec.pEst                                                                             | same                                                                   |
| Rel.Programs.ListFix.alpha713       | Lang.Laws.Vec.alpha713                                                                         | same                                                                   |
| Rel.Programs.ListFix.nLe            | Lang.Laws.Vec.nLe                                                                              | same                                                                   |
| Rel.Programs.ListFix.zipFLaxSect    | Lang.Laws.Vec.zipFLax                                                                          | after sect X                                                           |

## Rel.Lang.Laws.Ysum

| rel                  | ours                       | statement |
|----------------------|----------------------------|-----------|
| Rel.Lang.ysum        | Lang.Laws.Ysum.ysum        | same      |
| Rel.Lang.ysum_cons   | Lang.Laws.Ysum.ysum_cons   | same      |
| Rel.Lang.ysum_snoc   | Lang.Laws.Ysum.ysum_snoc   | same      |
| Rel.Lang.ysum_append | Lang.Laws.Ysum.ysum_append | same      |
| Rel.Lang.ysum_nonneg | Lang.Laws.Ysum.ysum_nonneg | same      |
| Rel.Lang.sumDen_nn   | Lang.Laws.Ysum.sumDen_nn   | same      |

## Counts

| what                                                         | count |
|--------------------------------------------------------------|------:|
| same                                                         |   733 |
| the statement differs                                        |   275 |
| no counterpart                                               |   248 |
| constructors, which Lean makes                               |     7 |
| other declarations that Lean makes, with no place in a file  |   104 |
| all that the index has                                       |  1367 |
