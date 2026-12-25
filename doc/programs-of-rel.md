# Where each declaration of rel is in our specs

Written by tools/port-table.sh from rel's index, antt's answer and the file of answers beside this one. Don't edit it.
In the third column, "same" is a statement equal up to notation. A clause says how ours differs, or why there is none.
A theorem with open parameters is a law and no program, so no code is made for it.

## Bench.Chess

| rel        | ours                | statement                                                                         |
|------------|---------------------|-----------------------------------------------------------------------------------|
| chess.Sq   | Programs.Chess.Sq   | same                                                                              |
| chess.Sq.U | Programs.Chess.Sq-U | same                                                                              |
| chess.Pc   | Programs.Chess.Pc   | same                                                                              |
| chess.Pc.U | -                   | no program or proof of ours reads this order; it is that of long                  |
| chess.Bd   | Programs.Chess.Bd   | same                                                                              |
| chess.on   | Programs.Chess.on   | same                                                                              |
| chess.h    | Programs.Chess.h    | same                                                                              |
| chess.rt   | Programs.Chess.rt   | same                                                                              |
| chess.lf   | Programs.Chess.lf   | same                                                                              |
| chess.up   | Programs.Chess.up   | same                                                                              |
| chess.dn   | Programs.Chess.dn   | same                                                                              |
| chess.ur   | Programs.Chess.ur   | same                                                                              |
| chess.ul   | Programs.Chess.ul   | same                                                                              |
| chess.dr   | Programs.Chess.dr   | same                                                                              |
| chess.dl   | Programs.Chess.dl   | same                                                                              |
| chess.K    | Programs.Chess.K    | same                                                                              |
| chess.N    | Programs.Chess.N    | same                                                                              |
| chess.X₀   | Programs.Chess.X₀   | same                                                                              |
| chess.X₁   | Programs.Chess.X₁   | same                                                                              |
| chess.S₀   | Programs.Chess.S₀   | same                                                                              |
| chess.S₁   | Programs.Chess.S₁   | same                                                                              |
| chess.e    | Programs.Chess.e    | same                                                                              |
| chess.k    | Programs.Chess.k    | same                                                                              |
| chess.f    | Programs.Chess.f    | same                                                                              |
| chess.r    | Programs.Chess.r    | same                                                                              |
| chess.ρ    | Programs.Chess.ρ    | same                                                                              |
| chess.p    | Programs.Chess.p    | same                                                                              |
| chess.q    | Programs.Chess.q    | same                                                                              |
| chess.sw   | Programs.Chess.sw   | same                                                                              |
| chess.dw   | Programs.Chess.dw   | same                                                                              |
| chess.W    | Programs.Chess.W    | same                                                                              |
| chess.B    | Programs.Chess.B    | same                                                                              |
| chess.Pin  | Programs.Chess.Pin  | same                                                                              |
| chess.M    | Programs.Chess.M    | same                                                                              |
| chess.a    | Programs.Chess.a    | same                                                                              |
| chess.i    | Programs.Chess.i    | same                                                                              |
| chess.mem  | Programs.Chess.mem  | same                                                                              |
| chess.b    | Programs.Chess.b    | same                                                                              |
| chess.kb   | Programs.Chess.kb   | same                                                                              |
| chess.fb   | Programs.Chess.fb   | same                                                                              |
| chess.Bb   | Programs.Chess.Bb   | same                                                                              |
| chess.Wb   | Programs.Chess.Wb   | same                                                                              |
| chess.Pinb | Programs.Chess.Pinb | same                                                                              |
| chess.Ω    | Programs.Chess.Ω    | same                                                                              |
| chess.c    | Programs.Chess.c    | same                                                                              |
| chess.A    | Programs.Chess.A    | same                                                                              |
| chess.mv   | Programs.Chess.mv   | same                                                                              |
| chess.j    | Programs.Chess.j    | same                                                                              |
| chess.k₁   | Programs.Chess.k₁   | same                                                                              |
| chess.f₁   | Programs.Chess.f₁   | same                                                                              |
| chess.B₁   | Programs.Chess.B₁   | same                                                                              |
| chess.W₁   | Programs.Chess.W₁   | same                                                                              |
| chess.Pin₁ | Programs.Chess.Pin₁ | same                                                                              |
| chess.mate | Programs.Chess.mate | same                                                                              |
| chess.m    | Programs.Chess.m    | same                                                                              |
| chess.m₀   | Bench.Chess.m₀      | same                                                                              |
| chess.prog | -                   | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                           | ours                   | how                                   |
|-----------------------------------------------------------------|------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog                                | -                      | checks the messages of rel's compiler |
| #guard (prog.m₀.map Tab.toList).toOption == some [((1, 57), 3)] | chess_demo/src/main.rt | asserted                              |

## Bench.CmpMeet

| rel          | ours                    | statement                                                                         |
|--------------|-------------------------|-----------------------------------------------------------------------------------|
| CmpMeet.D    | Lang.TestFrameScale.D   | same                                                                              |
| CmpMeet.ten  | Lang.TestFrameScale.ten | same                                                                              |
| CmpMeet.d2   | Bench.CmpMeet.d2        | same                                                                              |
| CmpMeet.d4   | Bench.CmpMeet.d4        | same                                                                              |
| CmpMeet.d5   | Bench.CmpMeet.d5        | same                                                                              |
| CmpMeet.P    | Bench.CmpMeet.P         | same                                                                              |
| CmpMeet.R0   | -                       | no proof of ours uses it                                                          |
| CmpMeet.c0   | Bench.CmpMeet.c0        | same                                                                              |
| CmpMeet.cge  | Bench.CmpMeet.cge       | same                                                                              |
| CmpMeet.clt  | Bench.CmpMeet.clt       | same                                                                              |
| CmpMeet.eq0  | Bench.CmpMeet.eq0       | same                                                                              |
| CmpMeet.prog | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                            | ours                    | how      |
|------------------------------------------------------------------|-------------------------|----------|
| #guard (prog.c0.map Tab.toList).toOption == some [((), 100000)]  | frames_demo/src/main.rt | asserted |
| #guard (prog.cge.map Tab.toList).toOption == some [((), 50000)]  | frames_demo/src/main.rt | asserted |
| #guard (prog.clt.map Tab.toList).toOption == some [((), 100000)] | frames_demo/src/main.rt | asserted |
| #guard (prog.eq0.map Tab.toList).toOption == some [(0, 0)]       | frames_demo/src/main.rt | asserted |

## Bench.CompProf

| rel               | ours | statement                                                      |
|-------------------|------|----------------------------------------------------------------|
| FuseComp.encBytes | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.gen      | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.tabOf    | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.tb       | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.ioE      | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.timeN    | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.pairsOf  | -    | an IO harness that times the runtime of rel; ours is comp_prof |
| FuseComp.run      | -    | an IO harness that times the runtime of rel; ours is comp_prof |

## Bench.FrameBench

| rel             | ours                 | statement                                                                         |
|-----------------|----------------------|-----------------------------------------------------------------------------------|
| FrameBench.li3  | Bench.FrameBench.li3 | same                                                                              |
| FrameBench.od3  | Bench.FrameBench.od3 | same                                                                              |
| FrameBench.cu3  | Bench.FrameBench.cu3 | same                                                                              |
| FrameBench.a1   | Bench.FrameBench.a1  | same                                                                              |
| FrameBench.a3   | Bench.FrameBench.a3  | same                                                                              |
| FrameBench.a4   | Bench.FrameBench.a4  | same                                                                              |
| FrameBench.a6   | Bench.FrameBench.a6  | same                                                                              |
| FrameBench.a13  | Bench.FrameBench.a13 | same                                                                              |
| FrameBench.li4  | Bench.FrameBench.li4 | same                                                                              |
| FrameBench.od4  | Bench.FrameBench.od4 | same                                                                              |
| FrameBench.cu4  | Bench.FrameBench.cu4 | same                                                                              |
| FrameBench.c1   | Bench.FrameBench.c1  | same                                                                              |
| FrameBench.c3   | Bench.FrameBench.c3  | same                                                                              |
| FrameBench.c4   | Bench.FrameBench.c4  | same                                                                              |
| FrameBench.c6   | Bench.FrameBench.c6  | same                                                                              |
| FrameBench.c13  | Bench.FrameBench.c13 | same                                                                              |
| FrameBench.f3   | Bench.FrameBench.f3  | same                                                                              |
| FrameBench.prog | -                    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how                                   |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog                                                                                         | -                       | checks the messages of rel's compiler |
| #guard (prog.a1.map Tab.toList).toOption == some [(0, ((0, 0), (2100, (24550, (2343400, 100))))), (1, ((0, 1), (2600, (… | frames_demo/src/main.rt | asserted                              |
| #guard (prog.a3.map Tab.toList).toOption == some []                                                                      | frames_demo/src/main.rt | asserted                              |
| #guard (prog.a4.map Tab.toList).toOption == some [(0, (0, 2)), (1, (1, 2)), (2, (2, 2)), (3, (3, 2))]                    | frames_demo/src/main.rt | asserted                              |
| #guard (prog.a6.map Tab.toList).toOption == some [((), 31880)]                                                           | frames_demo/src/main.rt | asserted                              |
| #guard (prog.a13.map Tab.toList).toOption == some [(0, (3, 30)), (1, (1, 10)), (2, (0, 10))]                             | frames_demo/src/main.rt | asserted                              |
| #guard (prog.c1.map Tab.toList).toOption == some [(0, ((0, 0), (21000, (4745500, (453184000, 1000))))), (1, ((0, 1), (2… | frames_demo/src/main.rt | asserted                              |
| #guard (prog.c3.map Tab.toList).toOption == some [(0, (945, 4397960)), (1, (944, 4393310)), (2, (943, 4388660)), (3, (8… | frames_demo/src/main.rt | asserted                              |
| #guard (prog.c4.map Tab.toList).toOption == some [(0, (0, 20)), (1, (1, 20)), (2, (2, 20)), (3, (3, 20))]                | frames_demo/src/main.rt | asserted                              |
| #guard (prog.c6.map Tab.toList).toOption == some [((), 8418800)]                                                         | frames_demo/src/main.rt | asserted                              |
| #guard (prog.c13.map Tab.toList).toOption == some [(0, (3, 300)), (1, (1, 100)), (2, (0, 100))]                          | frames_demo/src/main.rt | asserted                              |
| #guard (prog.f3.map Tab.toList).toOption == some [(0, (9945, 46247960)), (1, (9944, 46243310)), (2, (9943, 46238660)), … | frames_demo/src/main.rt | asserted                              |

## Bench.FrameBound

| rel             | ours                    | statement                                                                         |
|-----------------|-------------------------|-----------------------------------------------------------------------------------|
| FrameBound.D    | Lang.TestFrameScale.D   | same                                                                              |
| FrameBound.ten  | Lang.TestFrameScale.ten | same                                                                              |
| FrameBound.d2   | Bench.FrameBound.d2     | same                                                                              |
| FrameBound.E    | Bench.FrameBound.E      | same                                                                              |
| FrameBound.x    | Bench.FrameBound.x      | same                                                                              |
| FrameBound.m10  | -                       | no proof of ours uses it                                                          |
| FrameBound.cnt  | Bench.FrameBound.cnt    | same                                                                              |
| FrameBound.sm   | Bench.FrameBound.sm     | same                                                                              |
| FrameBound.ag   | Bench.FrameBound.ag     | same                                                                              |
| FrameBound.prog | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how      |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (prog.cnt.map Tab.toList).toOption == some [((), 5000)]                                                           | frames_demo/src/main.rt | asserted |
| #guard (prog.sm.map Tab.toList).toOption == some [((), 22500)]                                                           | frames_demo/src/main.rt | asserted |
| #guard (prog.ag.map Tab.toList).toOption == some [(0, 500), (1, 500), (2, 500), (3, 500), (4, 500), (5, 500), (6, 500),… | frames_demo/src/main.rt | asserted |

## Bench.FrameQuery

| rel             | ours                  | statement                                                                         |
|-----------------|-----------------------|-----------------------------------------------------------------------------------|
| FrameQuery.c4   | Bench.FrameQuery.c4   | same                                                                              |
| FrameQuery.c4E  | Bench.FrameQuery.c4E  | same                                                                              |
| FrameQuery.c4t  | Bench.FrameQuery.c4t  | same                                                                              |
| FrameQuery.c4tE | Bench.FrameQuery.c4tE | same                                                                              |
| FrameQuery.prog | -                     | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                    | ours                    | how      |
|----------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (do pure ((← prog.c4.map Tab.toList).isPerm (← prog.c4E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.c4t.map Tab.toList).isPerm (← prog.c4tE.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | asserted |

## Bench.FrameScale

| rel              | ours                   | statement                                                                         |
|------------------|------------------------|-----------------------------------------------------------------------------------|
| FrameScale.x4    | Bench.FrameScale.x4    | same                                                                              |
| FrameScale.cXf4  | Bench.FrameScale.cXf4  | same                                                                              |
| FrameScale.cJ4   | Bench.FrameScale.cJ4   | same                                                                              |
| FrameScale.sJ4   | Bench.FrameScale.sJ4   | same                                                                              |
| FrameScale.ag4   | Bench.FrameScale.ag4   | same                                                                              |
| FrameScale.ag4E  | Bench.FrameScale.ag4E  | same                                                                              |
| FrameScale.t4    | Bench.FrameScale.t4    | same                                                                              |
| FrameScale.dr4   | Bench.FrameScale.dr4   | same                                                                              |
| FrameScale.r4    | Bench.FrameScale.r4    | same                                                                              |
| FrameScale.cs4   | Bench.FrameScale.cs4   | same                                                                              |
| FrameScale.cs4E  | Bench.FrameScale.cs4E  | same                                                                              |
| FrameScale.fi4   | Bench.FrameScale.fi4   | same                                                                              |
| FrameScale.fi4E  | Bench.FrameScale.fi4E  | same                                                                              |
| FrameScale.aj4   | Bench.FrameScale.aj4   | same                                                                              |
| FrameScale.tk4   | Bench.FrameScale.tk4   | same                                                                              |
| FrameScale.sb4   | Bench.FrameScale.sb4   | same                                                                              |
| FrameScale.sb4E  | Bench.FrameScale.sb4E  | same                                                                              |
| FrameScale.M5    | Bench.FrameScale.M5    | same                                                                              |
| FrameScale.M5.U  | Bench.FrameScale.M5-U  | same                                                                              |
| FrameScale.zM5   | Bench.FrameScale.zM5   | same                                                                              |
| FrameScale.xM5   | Bench.FrameScale.xM5   | same                                                                              |
| FrameScale.yM5   | Bench.FrameScale.yM5   | same                                                                              |
| FrameScale.xL5   | Bench.FrameScale.xL5   | same                                                                              |
| FrameScale.yL5   | Bench.FrameScale.yL5   | same                                                                              |
| FrameScale.cXfM5 | Bench.FrameScale.cXfM5 | same                                                                              |
| FrameScale.cJM5  | Bench.FrameScale.cJM5  | same                                                                              |
| FrameScale.sJM5  | Bench.FrameScale.sJM5  | same                                                                              |
| FrameScale.agM5  | Bench.FrameScale.agM5  | same                                                                              |
| FrameScale.agM5E | Bench.FrameScale.agM5E | same                                                                              |
| FrameScale.x5    | Bench.FrameScale.x5    | same                                                                              |
| FrameScale.cXf5  | Bench.FrameScale.cXf5  | same                                                                              |
| FrameScale.cJ5   | Bench.FrameScale.cJ5   | same                                                                              |
| FrameScale.sJ5   | Bench.FrameScale.sJ5   | same                                                                              |
| FrameScale.ag5   | Bench.FrameScale.ag5   | same                                                                              |
| FrameScale.ag5E  | Bench.FrameScale.ag5E  | same                                                                              |
| FrameScale.t5    | Bench.FrameScale.t5    | same                                                                              |
| FrameScale.dr5   | Bench.FrameScale.dr5   | same                                                                              |
| FrameScale.r5    | Bench.FrameScale.r5    | same                                                                              |
| FrameScale.cs5   | Bench.FrameScale.cs5   | same                                                                              |
| FrameScale.cs5E  | Bench.FrameScale.cs5E  | same                                                                              |
| FrameScale.fi5   | Bench.FrameScale.fi5   | same                                                                              |
| FrameScale.fi5E  | Bench.FrameScale.fi5E  | same                                                                              |
| FrameScale.aj5   | Bench.FrameScale.aj5   | same                                                                              |
| FrameScale.tk5   | Bench.FrameScale.tk5   | same                                                                              |
| FrameScale.sb5   | Bench.FrameScale.sb5   | same                                                                              |
| FrameScale.sb5E  | Bench.FrameScale.sb5E  | same                                                                              |
| FrameScale.prog  | -                      | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                      | ours                    | how      |
|------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (prog.cXf4.map Tab.toList).toOption == some [((), 5000)]                                            | frames_demo/src/main.rt | asserted |
| #guard (prog.cJ4.map Tab.toList).toOption == some [((), 5000)]                                             | frames_demo/src/main.rt | asserted |
| #guard (prog.sJ4.map Tab.toList).toOption == some [((), 127500)]                                           | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.ag4.map Tab.toList).isPerm (← prog.ag4E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (prog.t4.map Tab.toList).toOption == some [((), 12497500)]                                          | frames_demo/src/main.rt | asserted |
| #guard (prog.dr4.map Tab.toList).toOption == some [((), 37497500)]                                         | frames_demo/src/main.rt | asserted |
| #guard (prog.r4.map Tab.toList).toOption == some [((), 149955004)]                                         | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.cs4.map Tab.toList).isPerm (← prog.cs4E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.fi4.map Tab.toList).isPerm (← prog.fi4E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (prog.aj4.map Tab.toList).toOption == some [((), 49009950)]                                         | frames_demo/src/main.rt | asserted |
| #guard (prog.tk4.map Tab.toList).toOption == some [(0, (99, 9999)), (1, (98, 9998)), (2, (97, 9997))]      | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.sb4.map Tab.toList).isPerm (← prog.sb4E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (prog.cXfM5.map Tab.toList).toOption == some [((), 5000)]                                           | frames_demo/src/main.rt | asserted |
| #guard (prog.cJM5.map Tab.toList).toOption == some [((), 5000)]                                            | frames_demo/src/main.rt | asserted |
| #guard (prog.sJM5.map Tab.toList).toOption == some [((), 127500)]                                          | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.agM5.map Tab.toList).isPerm (← prog.agM5E.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | asserted |
| #guard (prog.cXf5.map Tab.toList).toOption == some [((), 50000)]                                           | frames_demo/src/main.rt | asserted |
| #guard (prog.cJ5.map Tab.toList).toOption == some [((), 50000)]                                            | frames_demo/src/main.rt | asserted |
| #guard (prog.sJ5.map Tab.toList).toOption == some [((), 1275000)]                                          | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.ag5.map Tab.toList).isPerm (← prog.ag5E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (prog.t5.map Tab.toList).toOption == some [((), 1249975000)]                                        | frames_demo/src/main.rt | asserted |
| #guard (prog.dr5.map Tab.toList).toOption == some [((), 3749975000)]                                       | frames_demo/src/main.rt | asserted |
| #guard (prog.r5.map Tab.toList).toOption == some [((), 14999550004)]                                       | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.cs5.map Tab.toList).isPerm (← prog.cs5E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.fi5.map Tab.toList).isPerm (← prog.fi5E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |
| #guard (prog.aj5.map Tab.toList).toOption == some [((), 4990054950)]                                       | frames_demo/src/main.rt | asserted |
| #guard (prog.tk5.map Tab.toList).toOption == some [(0, (99, 99999)), (1, (98, 99998)), (2, (97, 99997))]   | frames_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.sb5.map Tab.toList).isPerm (← prog.sb5E.map Tab.toList))).toOption == some true   | frames_demo/src/main.rt | asserted |

## Bench.MuGrow

| rel         | ours           | statement                                                                         |
|-------------|----------------|-----------------------------------------------------------------------------------|
| MuGrow.B    | Bench.MuGrow.B | same                                                                              |
| MuGrow.B.U  | -              | no proof of ours uses it                                                          |
| MuGrow.r    | Bench.MuGrow.r | same                                                                              |
| MuGrow.g    | Bench.MuGrow.g | same                                                                              |
| MuGrow.prog | -              | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                            | ours                  | how                                              |
|----------------------------------|-----------------------|--------------------------------------------------|
| #guard_msgs in #rel_compile prog | Bench.MuGrow.no-table | a theorem: no program that means g gives a table |

## Bench.Quicksort

| rel                 | ours                      | statement                                                                         |
|---------------------|---------------------------|-----------------------------------------------------------------------------------|
| quicksort.N         | Programs.Quicksort.N      | same                                                                              |
| quicksort.x         | Programs.Quicksort.x      | same                                                                              |
| quicksort.y         | Programs.Quicksort.y      | same                                                                              |
| quicksort.z         | Programs.Quicksort.z      | takes the list to sort as a parameter                                             |
| quicksort.e         | Programs.Quicksort.e      | same                                                                              |
| quicksort.join      | Programs.Quicksort.join   | same                                                                              |
| quicksort.check'    | Programs.Quicksort.check' | same                                                                              |
| quicksort.split     | Programs.Quicksort.split  | same                                                                              |
| quicksort.c         | Programs.Quicksort.c      | same                                                                              |
| quicksort.sort'     | Programs.Quicksort.sort'  | same                                                                              |
| quicksort.C         | Programs.Quicksort.C      | takes the list to sort as a parameter                                             |
| quicksort.D         | Programs.Quicksort.D      | takes the list to sort as a parameter                                             |
| quicksort.xs        | Bench.Quicksort.xs        | same                                                                              |
| quicksort.ys        | Bench.Quicksort.ys        | same                                                                              |
| quicksort.zs        | Bench.Quicksort.zs        | same                                                                              |
| quicksort.es        | Bench.Quicksort.es        | same                                                                              |
| quicksort.graphSort | Bench.Quicksort.graphSort | same                                                                              |
| quicksort.graphSpec | Bench.Quicksort.graphSpec | same                                                                              |
| quicksort.prog      | -                         | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                 | ours                       | how      |
|-----------------------------------------------------------------------|----------------------------|----------|
| #guard prog.xs.map Tab.toList == .ok [((), [1, 2, 3])]                | quicksort_demo/src/main.rt | asserted |
| #guard prog.ys.map Tab.toList == .ok [((), [1, 2, 2])]                | quicksort_demo/src/main.rt | asserted |
| #guard prog.zs.map Tab.toList == .ok [((), [1, 2, 3, 4, 5])]          | quicksort_demo/src/main.rt | asserted |
| #guard prog.es.map Tab.toList == .ok [((), [])]                       | quicksort_demo/src/main.rt | asserted |
| #guard prog.graphSort.map Tab.toList == prog.graphSpec.map Tab.toList | quicksort_demo/src/main.rt | asserted |

## Bench.SudokuPC9

| rel               | ours                    | statement                                                                         |
|-------------------|-------------------------|-----------------------------------------------------------------------------------|
| sudokupc9.Cell    | Bench.SudokuPC9.Cell    | same                                                                              |
| sudokupc9.Cell.U  | Bench.SudokuPC9.Cell-U  | same                                                                              |
| sudokupc9.Unit    | Bench.SudokuPC9.Unit    | same                                                                              |
| sudokupc9.Unit.U  | Bench.SudokuPC9.Unit-U  | same                                                                              |
| sudokupc9.D       | Bench.SudokuPC9.D       | same                                                                              |
| sudokupc9.D.U     | Bench.SudokuPC9.D-U     | same                                                                              |
| sudokupc9.unit    | Bench.SudokuPC9.unit    | same                                                                              |
| sudokupc9.g       | Bench.SudokuPC9.g       | same                                                                              |
| sudokupc9.peer    | Bench.SudokuPC9.peer    | same                                                                              |
| sudokupc9.s₀      | Bench.SudokuPC9.s₀      | same                                                                              |
| sudokupc9.s       | Bench.SudokuPC9.s       | same                                                                              |
| sudokupc9.rows    | Bench.SudokuPC9.rows    | same                                                                              |
| sudokupc9.cols    | Bench.SudokuPC9.cols    | same                                                                              |
| sudokupc9.boxes   | Bench.SudokuPC9.boxes   | same                                                                              |
| sudokupc9.row     | Bench.SudokuPC9.row     | same                                                                              |
| sudokupc9.col     | Bench.SudokuPC9.col     | same                                                                              |
| sudokupc9.box     | Bench.SudokuPC9.box     | same                                                                              |
| sudokupc9.nonpeer | Bench.SudokuPC9.nonpeer | same                                                                              |
| sudokupc9.K₀      | Bench.SudokuPC9.K₀      | same                                                                              |
| sudokupc9.sup     | Bench.SudokuPC9.sup     | same                                                                              |
| sudokupc9.pc      | Bench.SudokuPC9.pc      | same                                                                              |
| sudokupc9.K       | Bench.SudokuPC9.K       | same                                                                              |
| sudokupc9.s'      | Bench.SudokuPC9.s'      | same                                                                              |
| sudokupc9.prog    | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                | ours                    | how                                   |
|------------------------------------------------------------------------------------------------------|-------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog                                                                     | -                       | checks the messages of rel's compiler |
| #guard (prog.nonpeer.map fun t => t.toList.length).toOption == some 4860                             | sudoku_demo/src/main.rt | asserted                              |
| #guard match prog.s', prog.s with \| .ok a, .ok b => a.toList.all b.toList.contains \| _, _ => false | sudoku_demo/src/main.rt | asserted                              |

## Bench.Tick

| rel            | ours                 | statement                                                                         |
|----------------|----------------------|-----------------------------------------------------------------------------------|
| Tick.Tick      | Bench.Tick.Tick      | same                                                                              |
| Tick.time      | Bench.Tick.time      | same                                                                              |
| Tick.sym       | Bench.Tick.sym       | same                                                                              |
| Tick.price     | Bench.Tick.price     | same                                                                              |
| Tick.size      | Bench.Tick.size      | same                                                                              |
| Tick.amt       | Bench.Tick.amt       | same                                                                              |
| Tick.proj      | Bench.Tick.proj      | same                                                                              |
| Tick.wh        | Bench.Tick.wh        | same                                                                              |
| Tick.notional  | Bench.Tick.notional  | same                                                                              |
| Tick.lastPx    | Bench.Tick.lastPx    | same                                                                              |
| Tick.bySym     | Bench.Tick.bySym     | same                                                                              |
| Tick.dist      | Bench.Tick.dist      | same                                                                              |
| Tick.joined    | Bench.Tick.joined    | same                                                                              |
| Tick.takeK     | Bench.Tick.takeK     | same                                                                              |
| Tick.rtakeK    | Bench.Tick.rtakeK    | same                                                                              |
| Tick.take5     | Bench.Tick.take5     | same                                                                              |
| Tick.rtake5    | Bench.Tick.rtake5    | same                                                                              |
| Tick.gradePx   | Bench.Tick.gradePx   | same                                                                              |
| Tick.ascSym    | Bench.Tick.ascSym    | same                                                                              |
| Tick.rankPx    | Bench.Tick.rankPx    | same                                                                              |
| Tick.semi      | Bench.Tick.semi      | same                                                                              |
| Tick.row0      | Bench.Tick.row0      | same                                                                              |
| Tick.cProj     | Bench.Tick.cProj     | same                                                                              |
| Tick.cWhere    | Bench.Tick.cWhere    | same                                                                              |
| Tick.cNotional | Bench.Tick.cNotional | same                                                                              |
| Tick.cJoin     | Bench.Tick.cJoin     | same                                                                              |
| Tick.t₁        | Bench.Tick.t₁        | same                                                                              |
| Tick.r₁        | Bench.Tick.r₁        | same                                                                              |
| Tick.tw        | Bench.Tick.tw        | same                                                                              |
| Tick.proj₁     | Bench.Tick.proj₁     | same                                                                              |
| Tick.wh₁       | Bench.Tick.wh₁       | same                                                                              |
| Tick.notional₁ | Bench.Tick.notional₁ | same                                                                              |
| Tick.lastPx₁   | Bench.Tick.lastPx₁   | same                                                                              |
| Tick.bySym₁    | Bench.Tick.bySym₁    | same                                                                              |
| Tick.dist₁     | Bench.Tick.dist₁     | same                                                                              |
| Tick.joined₁   | Bench.Tick.joined₁   | same                                                                              |
| Tick.cJoin₁    | Bench.Tick.cJoin₁    | same                                                                              |
| Tick.take₁     | Bench.Tick.take₁     | same                                                                              |
| Tick.rtake₁    | Bench.Tick.rtake₁    | same                                                                              |
| Tick.take₂     | Bench.Tick.take₂     | same                                                                              |
| Tick.tg        | Bench.Tick.tg        | same                                                                              |
| Tick.gradePx₁  | Bench.Tick.gradePx₁  | same                                                                              |
| Tick.ascSym₁   | Bench.Tick.ascSym₁   | same                                                                              |
| Tick.rankPx₁   | Bench.Tick.rankPx₁   | same                                                                              |
| Tick.semi₁     | Bench.Tick.semi₁     | same                                                                              |
| Tick.prog      | -                    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                  | ours                  | how      |
|------------------------------------------------------------------------------------------------------------------------|-----------------------|----------|
| #guard (prog.proj₁.map Tab.toList).toOption == some [(0, (0, 10)), (1, (1, 20)), (2, (0, 30))]                         | tick_demo/src/main.rt | asserted |
| #guard (prog.wh₁.map Tab.toList).toOption == some [(0, (((36000000001, 0), 10), 2)), (1, (((39599999999, 0), 30), 4))] | tick_demo/src/main.rt | asserted |
| #guard (prog.notional₁.map Tab.toList).toOption == some [(0, 20), (1, 60), (2, 120)]                                   | tick_demo/src/main.rt | asserted |
| #guard (prog.lastPx₁.map Tab.toList).toOption == some [(0, (0, 30)), (1, (1, 20))]                                     | tick_demo/src/main.rt | asserted |
| #guard (prog.bySym₁.map Tab.toList).toOption == some [(0, ((0, 140), 6)), (1, ((1, 60), 3))]                           | tick_demo/src/main.rt | asserted |
| #guard (prog.dist₁.map Tab.toList).toOption == some [(0, 0), (1, 1)]                                                   | tick_demo/src/main.rt | asserted |
| #guard (prog.joined₁.map Tab.toList).toOption == some [(0, (10, 5)), (1, (20, 7)), (2, (30, 5))]                       | tick_demo/src/main.rt | asserted |
| #guard (prog.cJoin₁.map Tab.toList).toOption == some [(0, (3, 17))]                                                    | tick_demo/src/main.rt | asserted |
| #guard (prog.take₁.map Tab.toList).toOption == some [(0, (0, 10)), (1, (1, 20))]                                       | tick_demo/src/main.rt | asserted |
| #guard (prog.rtake₁.map Tab.toList).toOption == some [(0, (0, 30)), (1, (1, 20))]                                      | tick_demo/src/main.rt | asserted |
| #guard (prog.take₂.map Tab.toList).toOption == some [(0, (0, 40))]                                                     | tick_demo/src/main.rt | asserted |
| #guard (prog.gradePx₁.map Tab.toList).toOption == some [(0, 1), (1, 3), (2, 2), (3, 0)]                                | tick_demo/src/main.rt | asserted |
| #guard (prog.ascSym₁.map Tab.toList).toOption == some [(0, 0), (1, 1)]                                                 | tick_demo/src/main.rt | asserted |
| #guard (prog.rankPx₁.map Tab.toList).toOption == some [(0, 2), (1, 0), (2, 1), (3, 0)]                                 | tick_demo/src/main.rt | asserted |
| #guard (prog.semi₁.map Tab.toList).toOption == some [(0, (((1, 1), 30), 2)), (1, (((3, 1), 20), 4))]                   | tick_demo/src/main.rt | asserted |

## Bench.TickRun

| rel        | ours | statement                                                                      |
|------------|------|--------------------------------------------------------------------------------|
| Tick.L64   | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.tickS | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.refS  | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.spS   | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.psS   | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.sumsS | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.nS    | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.chkS  | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.cols  | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.tick  | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.ref   | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.ioOf  | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |
| Tick.run   | -    | schemas and the driver that times the programs of Bench.Tick; ours is tick_run |

## Rel.Lang.Alpha

| rel          | ours                | statement                                             |
|--------------|---------------------|-------------------------------------------------------|
| PF.relator   | Lang.Alpha.relator  | same                                                  |
| PF.El        | Lang.Alpha.ofEl     | the type is El (app F A)                              |
| PF.toEl      | Lang.Alpha.toEl     | same                                                  |
| PF.split     | Lang.Alpha.ofEl     | a shape and its elements, of the right number by type |
| PF.split_len | Lang.Alpha.ofEl     | a shape and its elements, of the right number by type |
| PF.alpha     | Lang.Alpha.alphaDen | same                                                  |
| PF.alphaDen  | Lang.Alpha.alphaDen | same                                                  |

## Rel.Lang.Den

| rel                                  | ours                                                      | statement                                                                                                            |
|--------------------------------------|-----------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------|
| Sem                                  | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Callee                               | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Callee.none                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val                                  | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.v                                | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.δ                                | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| instCoeFunValForallNatForallForallEl | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.ext                              | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.ext_iff                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.empty                            | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.bind                             | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.bind_ne                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.bind_same                        | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.bind_apply                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.bind_le                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| ldivDen                              | Core.Cat.RelOver.◌\◌                                      | the operator itself; no domains beside it                                                                            |
| rdivDen                              | Core.Cat.RelOver.◌/◌                                      | the operator itself; no domains beside it                                                                            |
| ldivDen_iff                          | Core.Cat.RelOver.◌\◌                                      | the operator itself; no domains beside it                                                                            |
| rdivDen_iff                          | Core.Cat.RelOver.◌/◌                                      | the operator itself; no domains beside it                                                                            |
| ldivDen_dom                          | -                                                         | no proof of ours uses it: a division reads its numerator on the domain of its denominator                            |
| rdivDen_ran                          | -                                                         | no proof of ours uses it: a division reads its numerator on the domain of its denominator                            |
| ldivDen_recip_comp_le                | Core.Allegory.Division.DivisionAllegory.rdiv_comp_self_le | at the composites that rel writes out                                                                                |
| symDivDen                            | Lang.Den.symDivDen                                        | without the two bounds that rel gives its evaluator                                                                  |
| inU                                  | Core.Allegory.Basic.Allegory.dom                          | as a predicate on points                                                                                             |
| inU_iff                              | Core.Allegory.Basic.Allegory.dom                          | as a predicate on points                                                                                             |
| nilDen                               | Lang.Laws.Prog.nilGraph                                   | same                                                                                                                 |
| atDen                                | Lang.Hom.at                                               | at a natural number                                                                                                  |
| atDen_iff                            | Lang.Hom.at                                               | at a natural number                                                                                                  |
| atOn                                 | Lang.Hom.at                                               | at a natural number                                                                                                  |
| atOn_iff                             | Lang.Hom.at                                               | at a natural number                                                                                                  |
| cutDen                               | Lang.Den.cutDen                                           | same                                                                                                                 |
| splitOn                              | Lang.Den.cutDen                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| fordAt                               | Run.Core.lt                                               | the order of each type; rel has a second one as the kernel tests it                                                  |
| wordOut                              | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| wordOut_eq_some                      | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| iordAt                               | Run.Core.lt                                               | the order of each type; rel has a second one as the kernel tests it                                                  |
| ltAt                                 | Run.Core.lt                                               | the order of each type; rel has a second one as the kernel tests it                                                  |
| leAt                                 | Run.Core.lt                                               | the order of each type; rel has a second one as the kernel tests it                                                  |
| leqDen                               | Lang.Hom.leq                                              | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| leqDen_iff                           | Lang.Hom.leq                                              | ours is the relation itself: the statement is its unfolding                                                          |
| ltDen                                | Lang.Hom.<                                                | on the types that have <                                                                                             |
| ltDen_iff                            | Lang.Hom.<                                                | on the types that have <                                                                                             |
| stepOpt                              | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| stepDen                              | Lang.Den.stepOn                                           | says the integer result where i64 holds it; rel also says how wrap-around shows                                      |
| stepDen_iff                          | Lang.Den.stepOn                                           | says the integer result where i64 holds it; rel also says how wrap-around shows                                      |
| succOpt                              | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| succStep                             | Lang.Den.succOn                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| succStep_iff                         | Lang.Den.succOn                                           | ours is the relation itself: the statement is its unfolding                                                          |
| succStep_toInt                       | Lang.Den.succOn                                           | ours is the relation itself: the statement is its unfolding                                                          |
| succDen                              | Lang.Den.succOn                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| succDen_iff                          | Lang.Den.succOn                                           | ours is the relation itself: the statement is its unfolding                                                          |
| fstepDen                             | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| pickAt                               | Lang.Hom.Row.max, Lang.Hom.Row.min                        | a word each, at long, f64 and one ⊕ long                                                                             |
| pickAt_apply                         | Lang.Hom.Row.max, Lang.Hom.Row.min                        | a word each, at long, f64 and one ⊕ long                                                                             |
| stepAt                               | Lang.Den.stepOn                                           | says the integer result where i64 holds it; rel also says how wrap-around shows                                      |
| fstepDen_iff                         | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| arithDen                             | Lang.Den.stepOn                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| foldStep                             | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldDen                              | Lang.Laws.Prog.foldL_iff                                  | ours is the word itself; the law named here reads it on a list                                                       |
| foldrStep                            | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldrDen                             | Lang.Laws.Prog.foldR_iff                                  | ours is the word itself; the law named here reads it on a list                                                       |
| foldStep_mono                        | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldrStep_mono                       | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldDen_empty                        | Lang.Laws.GreedyFold.foldL_nil                            | same                                                                                                                 |
| foldDen_snoc                         | Lang.Laws.GreedyFold.foldL_snoc                           | same                                                                                                                 |
| foldrDen_empty                       | -                                                         | no proof of ours uses it                                                                                             |
| foldrDen_cons                        | -                                                         | no proof of ours uses it                                                                                             |
| foldChain_snoc                       | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldDen_iff                          | Lang.Laws.Prog.foldL_iff                                  | the run is an inductive type, where rel has the list or the function of its states                                   |
| foldrChain_cons                      | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldrDen_iff                         | Lang.Laws.Prog.foldR_iff                                  | the run is an inductive type, where rel has the list or the function of its states                                   |
| foldIDen                             | Programs.Prelude.Words.foldI                              | same                                                                                                                 |
| foldIDen_iff                         | Programs.Prelude.Words.foldI                              | ours is the relation itself: the statement is its unfolding                                                          |
| flatDen                              | Programs.Prelude.Words.flat                               | same                                                                                                                 |
| flatDen_iff                          | Programs.Prelude.Words.flat                               | ours is the relation itself: the statement is its unfolding                                                          |
| flatDen_le                           | -                                                         | no proof of ours uses it                                                                                             |
| listMem                              | Lang.Den.memDen                                           | same                                                                                                                 |
| memDen                               | Lang.Den.memDen                                           | same                                                                                                                 |
| qtDen                                | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| qtDen_iff                            | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| estDen                               | Lang.Den.estDen                                           | same                                                                                                                 |
| estDen_iff                           | Lang.Laws.Prog.member_iff                                 | the definition of est, read on the members; on lists by estList                                                      |
| elemsDen                             | Lang.Den.elemsDen                                         | same                                                                                                                 |
| lamDen                               | Lang.Den.lamDen                                           | same                                                                                                                 |
| lamDen_iff                           | Lang.Den.lamDen_iff                                       | same                                                                                                                 |
| lamSet_iff                           | Lang.Den.lamSet_iff                                       | same                                                                                                                 |
| lamDen_symDiv                        | -                                                         | no proof of ours uses it                                                                                             |
| lamDen_absorb                        | Lang.Laws.Prog.absorption                                 | E written as Λ (∋ ≫ T)                                                                                               |
| mapDen                               | Lang.Den.mapDen                                           | same                                                                                                                 |
| mapDen_iff                           | Lang.Den.mapDen                                           | by definition the pointwise relation Maps                                                                            |
| upToDen                              | Lang.Den.upToDen                                          | same                                                                                                                 |
| fwideDen                             | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| fwideDen_iff                         | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| faddDen                              | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| faddDen_iff                          | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| froundDen                            | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| froundDen_iff                        | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| fsumDen                              | Lang.Den.sumDen                                           | at f64                                                                                                               |
| fsumDen_seed                         | Lang.Den.sumDen                                           | at f64                                                                                                               |
| inDom                                | Core.Allegory.Basic.Allegory.dom                          | as a predicate on points                                                                                             |
| nulAt                                | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| catDen                               | Programs.Prelude.Words.catMaybes                          | same                                                                                                                 |
| sumDen                               | Lang.Den.sumDen                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| sumsDen                              | Lang.Den.sumsDen                                          | same                                                                                                                 |
| sumsAt                               | Lang.Den.sumsAt                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| sumAt                                | Lang.Den.sumAt                                            | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| groupDen                             | Lang.Den.groupDen                                         | same                                                                                                                 |
| byDen                                | Lang.Den.byDen                                            | same                                                                                                                 |
| lastByDen                            | Lang.Den.lastByDen                                        | same                                                                                                                 |
| sumByDen                             | Lang.Den.sumByDen                                         | same                                                                                                                 |
| groupsDen                            | Lang.Den.groupDen                                         | the group of a row; rel lists the whole group                                                                        |
| EDen                                 | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| frontDen                             | Programs.Prelude.Words.front                              | defined by Λ and difference                                                                                          |
| frontDen_iff                         | Programs.Prelude.Words.front                              | defined by Λ and difference                                                                                          |
| Sem.one                              | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sem.two                              | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.args                             | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| toListDen                            | Lang.Hom.toList                                           | same                                                                                                                 |
| bagifyDen                            | Lang.Hom.bagify                                           | same                                                                                                                 |
| alphaNonEmptyEl                      | Lang.Hom.Row.alphaNonEmptyEl                              | same                                                                                                                 |
| RowCode                              | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.sym                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.ty                           | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| σ₁                                   | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| σ₂                                   | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| RowCode.toList                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.toNonEmpty                   | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.alphaNonEmpty                | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.alphaNonEmptyConv            | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.tau                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.cons                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.map                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.filter                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.takewhile                    | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.thinL                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.merge                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.loop                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.uncons                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.length                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.sum                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.inits                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.tails                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.prefix                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.suffix                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.concat                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.cat                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.uncat                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.star                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.zip                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.snoc                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.unsnoc                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.setify                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.positions                    | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.asc                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.iasc                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.distinct                     | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.lastBy                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.sumBy                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.groups                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.sums                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.flat                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.cast                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.ymd                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.foldI                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.dom                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.pull                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.ran                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.nil                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.est                          | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.front                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.elems                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| RowCode.bagify                       | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| ymdDen                               | Lang.Den.ymdDen                                           | at L char and date as in rel: a code, and a day count                                                                |
| ymdDen_iff                           | -                                                         | no proof of ours uses it                                                                                             |
| castDen                              | Lang.Den.castDen                                          | between any two atoms that hold a number; here an integer's least number is no null, so it has its image             |
| castDen_iff                          | Lang.Den.castDen                                          | between any two atoms that hold a number; here an integer's least number is no null, so it has its image             |
| floatDen                             | Lang.Den.floatDen₁, Lang.Den.floatDen₂                    | a function on Float, at f64, f32 and to long; rel has a table of kernel operations                                   |
| floatDen_iff₁                        | Lang.Den.floatDen₁, Lang.Den.floatDen₂                    | a function on Float, at f64, f32 and to long; rel has a table of kernel operations                                   |
| floatDen_iff₂                        | Lang.Den.floatDen₁, Lang.Den.floatDen₂                    | a function on Float, at f64, f32 and to long; rel has a table of kernel operations                                   |
| nulOpt                               | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| nulOpt_order                         | -                                                         | how the kernel holds a null, a NaN and a rounded float in 64 bits; our float words are stated on Float               |
| nulStep                              | Lang.Den.nulStep                                          | the null is the left of the sum; rel holds it as the word 2⁶³                                                        |
| nulStep_iff                          | -                                                         | no proof of ours uses it                                                                                             |
| stepOn                               | Lang.Den.stepOn                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| succOn                               | Lang.Den.succOn                                           | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| mixOn                                | Lang.Hom.Row.mixOn                                        | one relation for each kind of number, by instance; rel has one function over all types, empty where it means nothing |
| ordDen                               | Lang.Den.ltOn                                             | the strict one; ≤ is leq                                                                                             |
| ordDen_iff                           | Lang.Den.ltOn                                             | the strict one; ≤ is leq                                                                                             |
| ordRelDen                            | -                                                         | no proof of ours uses it                                                                                             |
| RowDen                               | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| splitDen                             | Programs.Prelude.Words.suffix                             | suffix and prefix are the parts of a cut                                                                             |
| splitDen_iff                         | Programs.Prelude.Words.suffix                             | suffix and prefix are the parts of a cut                                                                             |
| loopDen                              | Lang.Laws.Count.loop_iff                                  | ours is the word itself; the law named here reads it on a list                                                       |
| loopDen_iff                          | Lang.Laws.Count.loop_iff                                  | the run is an inductive type, where rel has the list or the function of its states                                   |
| lengthDen                            | Lang.PreludeLaws.Counts.lengthWord_iff                    | ours is the word itself; the law named here reads it on a list                                                       |
| lengthDen_iff                        | Lang.PreludeLaws.Counts.lengthWord_iff                    | the bound is part of the type long                                                                                   |
| rowDens                              | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den                             | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Prim.den_of_sym                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Tm.den                               | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.argDen                            | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.fib                              | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.uni_comp_den                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.uni_den                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_cast                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.uni_cast_comp_den                 | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Prim.den_domRow                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_pullRow                     | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_domRow_id                   | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_ranRow                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_starRow                     | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_nilRow                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_elemsRow                    | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_setify                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Tm.dom_den                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.entire_of_dom                     | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.ran_den                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.ran_den'                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.constRun_den                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.const_den                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Prim.den_estRow                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Tm.est_den                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Prim.den_succRow                     | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_plusRow                     | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Tm.cut1_succ_den                     | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.prod_den                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_mu                            | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_nu                            | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.rdiv_den_id                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.ldiv_den_id                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.prodUni_den                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.prodUni_dom_comp_den              | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Defs.den                             | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Callee.Has                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Callee.Tab                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.call_den                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Callee.Holds                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Callee.Holds.has                     | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_congr                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Defs.den_get                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.key_den                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.unkey_den                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.fib_bind                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| mu_fam                               | -                                                         | no proof of ours uses it                                                                                             |
| nu_fam                               | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldDen_key                          | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| foldrDen_key                         | -                                                         | a step from the kernel loop to the fold; ours is defined by recursion on the list                                    |
| Prim.KeyLifts                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.starRow_keyLifts                | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.domRow_keyLifts                 | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.ranRow_keyLifts                 | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.keyLifts_ok                     | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_foldIRow                    | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Tm.liftRanDom_den                    | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.liftDomK_den                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.liftK_closed_den                  | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.liftK_and                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.ldivFam_den                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Prim.ConvArg                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.starRow_convArg                 | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.convArg_ok                      | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Subst.den                            | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_subst                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_subst.Subst.den_erase         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.applyAll_den_arg                  | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.applyAll_den_call                 | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.ofList_fv                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.off_fv                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.off_zero                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.off_args                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.derived_den                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.unkeyed_fib                    | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| mu_orderIso                          | Core.Fix.mu_rolling                                       | at φ = e, ψ = f ∘ e⁻¹                                                                                                |
| keyIso                               | -                                                         | no proof of ours uses it                                                                                             |
| Tm.lift_den                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Schema.proj_nat                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Schema.proj_den                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.pi_den                            | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.args                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.argDen_spine                      | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.args_fv                        | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Subst.den_args                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_call                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.Grow                             | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| sle                                  | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| Val.Grow.congr                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.Grow.bind                        | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Val.Grow.of_le                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| comp_le'                             | Core.Cat.RelOver.comp_mono                                | same                                                                                                                 |
| conv_le'                             | Core.Cat.RelOver.recip_mono                               | same                                                                                                                 |
| ldiv_le                              | Core.Allegory.Division.DivisionAllegory.ldiv_mono         | without the carriers U and V, which ours has in the types                                                            |
| rdiv_le                              | Core.Allegory.Division.DivisionAllegory.rdiv_mono         | without the carriers U and V, which ours has in the types                                                            |
| pair_le                              | Core.Allegory.Product.OrderTop.First.pair_mono            | same                                                                                                                 |
| est_le                               | -                                                         | no proof of ours uses it                                                                                             |
| ordRelDen_le                         | -                                                         | no proof of ours uses it                                                                                             |
| foldr_le                             | -                                                         | no proof of ours uses it                                                                                             |
| fold_le                              | -                                                         | no proof of ours uses it                                                                                             |
| foldI_le                             | -                                                         | no proof of ours uses it                                                                                             |
| Sems.le                              | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sems.le.objs                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sems.sle                             | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sems.sle.nil                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sems.sle.cons                        | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sem.one_mono                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Sem.two_mono                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| rowDens_mono                         | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_mono                        | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| sle.refl                             | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.of_eq                            | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.map1                             | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.map2                             | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.anti2                            | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.map3                             | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.lfp                              | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| sle.gfp                              | -                                                         | the order that the compiler proves about terms, with a flag for the direction                                        |
| Tm.den_pol_spine                     | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_pol                           | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_mono                          | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_linIn                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| mapDen_all2                          | Lang.Den.mapDen                                           | by definition the pointwise relation Maps                                                                            |
| List.Forall₂.local_iff               | -                                                         | a fact about the Forall₂ of Lean lists                                                                               |
| Tm.den_memAt                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Prim.den_map_congr                   | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Prim.den_dom_congr                   | -                                                         | the row that the compiler has for a primitive, and its code; our words are the relations themselves                  |
| Tm.den_local                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.den_comp_eq                       | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.Assoc.den                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.Fills.den                         | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |
| Tm.Fills.den_fresh                   | -                                                         | the meaning of a term, with its substitutions and valuations; our words are the relations themselves                 |

## Rel.Lang.DetabDen

| rel             | ours                    | statement                             |
|-----------------|-------------------------|---------------------------------------|
| Detab.succRange | Lang.DetabDen.succRange | same                                  |
| Detab.zSimple   | Lang.DetabDen.zSimple   | same                                  |
| Detab.zEntire   | Lang.DetabDen.zEntire   | same                                  |
| Detab.hDom      | Lang.DetabDen.hBL       | ours says the character; with hCorefl |
| Detab.hCorefl   | Lang.DetabDen.hCorefl   | as h ≤ 𝟙                              |
| Detab.hBL       | Lang.DetabDen.hBL       | same                                  |
| Detab.tcSimple  | Lang.DetabDen.tcSimple  | same                                  |
| Detab.tcCount   | Lang.DetabDen.tcCount   | same                                  |
| Detab.zInv      | Lang.DetabDen.zInv      | same                                  |
| Detab.countInv  | Lang.DetabDen.countInv  | same                                  |

## Rel.Lang.Hom

| rel                                                                  | ours                                           | statement                                                                                           |
|----------------------------------------------------------------------|------------------------------------------------|-----------------------------------------------------------------------------------------------------|
| Rel.Prog.Hom                                                         | Core.Cat.RelOver.◌⟶◌                           | same                                                                                                |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_⟶__1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_⟶_»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term𝟙_1»           | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term𝟙»                                                     | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_≫__1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_≫_»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_°_1»          | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_°»                                                    | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_×__1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_×_»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_+__1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_+_»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_/__1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_/_»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_\__1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_\_»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.diff                                                        | Core.Rel.◌-◌                                   | same                                                                                                |
| Rel.Prog.elabDiff                                                    | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.dom                                                         | Lang.Hom.dom                                   | same                                                                                                |
| Rel.Prog.ran                                                         | Lang.Hom.ran                                   | same                                                                                                |
| Rel.Prog.domRow_den                                                  | -                                              | the row that the compiler has for a primitive, and its code; our words are the relations themselves |
| Rel.Prog.ranRow_den                                                  | -                                              | the row that the compiler has for a primitive, and its code; our words are the relations themselves |
| Rel.Prog.elems                                                       | Lang.Hom.elems                                 | same                                                                                                |
| Rel.Prog.Λ                                                           | Lang.Hom.Λ                                     | same                                                                                                |
| Rel.Prog.L                                                           | Lang.Hom.mapL                                  | same                                                                                                |
| Rel.Prog.pair                                                        | Lang.Hom.⟨◌│◌⟩                                 | same                                                                                                |
| Rel.Prog.junc                                                        | Core.Rel.junc                                  | same                                                                                                |
| Rel.Prog.prod                                                        | Lang.Hom.prod                                  | same                                                                                                |
| Rel.Prog.π₁                                                          | Lang.Hom.π₁                                    | same                                                                                                |
| Rel.Prog.π₂                                                          | Lang.Hom.π₂                                    | same                                                                                                |
| Rel.Prog.inl                                                         | Core.Rel.inl                                   | same                                                                                                |
| Rel.Prog.inr                                                         | Core.Rel.inr                                   | same                                                                                                |
| Rel.Prog.junc_mono                                                   | Core.Allegory.Basic.Coproduct.Laws.junc_mono   | same                                                                                                |
| Rel.Prog.pair_mono                                                   | Core.Allegory.Product.OrderTop.First.pair_mono | same                                                                                                |
| Rel.Prog.prod_mono                                                   | Lang.Laws.Prog.prod_mono                       | same                                                                                                |
| Rel.Prog.domMono                                                     | Core.Allegory.Basic.Allegory.dom_mono          | same                                                                                                |
| Rel.Prog.«∋»                                                         | Lang.Hom.∋                                     | same                                                                                                |
| Rel.Prog.cons                                                        | Lang.Hom.cons                                  | same                                                                                                |
| Rel.Prog.E                                                           | Lang.Hom.E                                     | same                                                                                                |
| Rel.Prog.succ                                                        | Lang.Hom.succ                                  | same                                                                                                |
| Rel.Prog.plus                                                        | Lang.Hom.plus                                  | same                                                                                                |
| Rel.Prog.minus                                                       | Lang.Hom.minus                                 | same                                                                                                |
| Rel.Prog.range                                                       | Lang.Hom.range                                 | same                                                                                                |
| Rel.Prog.leq                                                         | Lang.Hom.leq                                   | same                                                                                                |
| Rel.Prog.«<»                                                         | Lang.Hom.<                                     | same                                                                                                |
| Rel.Prog.at                                                          | Lang.Hom.at                                    | same                                                                                                |
| Rel.Prog.fib                                                         | Lang.Hom.fib                                   | same                                                                                                |
| Rel.Prog.fam                                                         | Lang.Hom.fam                                   | same                                                                                                |
| Rel.Prog.famTest                                                     | Lang.Hom.fam                                   | a test is a family of coreflexives                                                                  |
| Rel.Prog.famRel                                                      | -                                              | a Lean notation                                                                                     |
| Rel.Prog.famProp                                                     | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term∋_1»           | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«_aux_Rel_Lang_Hom___unexpand_Rel_Prog_∋_1»                 | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term∋»                                                     | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⟨_,_⟩_1»       | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⟨_,_⟩»                                                 | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term[_,_]_1»       | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term[_,_]»                                                 | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term_×__1_1»       | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term_×__1»                                                 | -                                              | a Lean notation                                                                                     |
| Rel.Prog.zip                                                         | Lang.Hom.zip                                   | same                                                                                                |
| Rel.Prog.toList                                                      | Lang.Hom.toList                                | same                                                                                                |
| Rel.Prog.toNonEmpty                                                  | Lang.Hom.toNonEmpty                            | same                                                                                                |
| Rel.Prog.bagify                                                      | Lang.Hom.bagify                                | same                                                                                                |
| Rel.Prog.bcons                                                       | Lang.Hom.bcons                                 | same                                                                                                |
| Rel.Prog.bnil                                                        | Lang.Hom.bnil                                  | same                                                                                                |
| Rel.Prog.lit                                                         | Lang.Hom.lit                                   | same                                                                                                |
| Rel.Prog.instSingletonProd_rel                                       | -                                              | an instance for the Lean notation of a table; ours are lit and lits                                 |
| Rel.Prog.instInsertProd_rel                                          | -                                              | an instance for the Lean notation of a table; ours are lit and lits                                 |
| Rel.Prog.«termSchema[_:_]»                                           | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_termSchema[_:_]_1» | -                                              | the macro of a Lean notation                                                                        |
| Rel.Obj.F                                                            | -                                              | an abbreviation for A ⊕ (A ⊗ X), which ours writes out                                              |
| Rel.Prog.uni                                                         | -                                              | a bound by the universes of terms                                                                   |
| Rel.Prog.uni_one                                                     | -                                              | a bound by the universes of terms                                                                   |
| Rel.Prog.Row.τ                                                       | Programs.Prelude.Words.τ                       | same                                                                                                |
| Rel.Prog.Row.nil                                                     | Programs.Prelude.Words.nil                     | same                                                                                                |
| Rel.Prog.Row.length                                                  | Lang.Hom.Row.length                            | same                                                                                                |
| Rel.Prog.Row.succ                                                    | Lang.Hom.succ                                  | same                                                                                                |
| Rel.Prog.Row.at                                                      | Lang.Hom.at                                    | same                                                                                                |
| Rel.Prog.Row.splitAt                                                 | Lang.Hom.Row.splitAt                           | same                                                                                                |
| Rel.Prog.Row.rsplitAt                                                | Lang.Hom.Row.rsplitAt                          | same                                                                                                |
| Rel.Prog.Row.cat                                                     | Programs.Prelude.Words.cat                     | same                                                                                                |
| Rel.Prog.Row.uncat                                                   | Programs.Prelude.Words.cat                     | its converse                                                                                        |
| Rel.Prog.Row.snoc                                                    | Lang.Hom.Row.snoc                              | same                                                                                                |
| Rel.Prog.Row.unsnoc                                                  | Lang.Laws.Prog.unsnoc                          | same                                                                                                |
| Rel.Prog.Row.uncons                                                  | Programs.Prelude.uncons                        | same                                                                                                |
| Rel.Prog.Row.concat                                                  | Programs.Prelude.Words.concat                  | same                                                                                                |
| Rel.Prog.Row.star                                                    | Programs.Prelude.Words.star                    | same                                                                                                |
| Rel.Prog.Row.est                                                     | Lang.Hom.Row.est                               | same                                                                                                |
| Rel.Prog.Row.tails                                                   | Programs.Prelude.Words.tails                   | same                                                                                                |
| Rel.Prog.Row.prefix                                                  | Programs.Prelude.Words.prefix                  | same                                                                                                |
| Rel.Prog.Row.setify                                                  | Programs.Prelude.Words.setify                  | same                                                                                                |
| Rel.Prog.Row.loop                                                    | Programs.Prelude.Words.loop                    | same                                                                                                |
| Rel.Prog.Row.foldI                                                   | Programs.Prelude.Words.foldI                   | same                                                                                                |
| Rel.Prog.Row.«≤»                                                     | Lang.Hom.leq                                   | same                                                                                                |
| Rel.Prog.Row.pull                                                    | Programs.Prelude.Words.pull                    | same                                                                                                |
| Rel.Prog.Row.filter                                                  | Programs.Prelude.Words.filter                  | same                                                                                                |
| Rel.Prog.Row.takewhile                                               | Programs.Prelude.Words.takewhile               | same                                                                                                |
| Rel.Prog.Row.thinL                                                   | Programs.Prelude.Words.thinL                   | same                                                                                                |
| Rel.Prog.Row.merge                                                   | Programs.Prelude.Words.merge                   | same                                                                                                |
| Rel.Prog.Row.positions                                               | Programs.Prelude.Words.positions               | same                                                                                                |
| Rel.Prog.Row.asc                                                     | Lang.Hom.Row.asc                               | same                                                                                                |
| Rel.Prog.Row.iasc                                                    | -                                              | no proof of ours uses it                                                                            |
| Rel.Prog.Row.distinct                                                | Lang.Den.distinctAt                            | same                                                                                                |
| Rel.Prog.Row.lastBy                                                  | Lang.Hom.Row.lastBy                            | same                                                                                                |
| Rel.Prog.Row.sumBy                                                   | Lang.Hom.Row.sumBy                             | same                                                                                                |
| Rel.Prog.Row.groups                                                  | Lang.Den.groupDen                              | the group of a row; rel lists the whole group                                                       |
| Rel.Prog.Row.sum                                                     | Programs.Prelude.Words.sum                     | a sum of floats has another order: other last digits                                                |
| Rel.Prog.Row.sums                                                    | Lang.Hom.Row.sums                              | same                                                                                                |
| Rel.Prog.Row.inits                                                   | Programs.Prelude.Words.inits                   | same                                                                                                |
| Rel.Prog.Row.suffix                                                  | Programs.Prelude.Words.suffix                  | same                                                                                                |
| Rel.Prog.Row.flat                                                    | Programs.Prelude.Words.flat                    | same                                                                                                |
| Rel.Prog.Row.«$»                                                     | Lang.Hom.Row.$                                 | same                                                                                                |
| Rel.Prog.Row.ymd                                                     | Lang.Hom.Row.ymd                               | at L char and date as in rel: a code, and a day count                                               |
| Rel.Prog.Row.front                                                   | Programs.Prelude.Words.front                   | same                                                                                                |
| Rel.Prog.Row.mix                                                     | Lang.Hom.Row.mix                               | same                                                                                                |
| Rel.Prog.symDiv                                                      | Lang.Hom.symDiv                                | same                                                                                                |
| Rel.Prog.foldL                                                       | Lang.Hom.foldL                                 | same                                                                                                |
| Rel.Prog.foldR                                                       | Lang.Hom.foldR                                 | same                                                                                                |
| Rel.Prog.foldP                                                       | Lang.Hom.foldP                                 | same                                                                                                |
| Rel.Prog.foldRP                                                      | Lang.Hom.foldRP                                | same                                                                                                |
| Rel.Prog.hyloL                                                       | Lang.Hom.hyloL                                 | same                                                                                                |
| Rel.Prog.foldN                                                       | Lang.Hom.foldN                                 | same                                                                                                |
| Rel.Prog.foldNP                                                      | Lang.Hom.foldNP                                | same                                                                                                |
| Rel.Prog.fold                                                        | Lang.Hom.fold                                  | same                                                                                                |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_⦈_1»         | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_⦈»                                                   | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_,_⦈_1»       | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_,_⦈»                                                 | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_,_⦈_1_1»     | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_,_⦈_1»                                               | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_,_⦈ʳ_1»      | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_,_⦈ʳ»                                                | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_,_⦈ʳₚ_1»     | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_,_⦈ʳₚ»                                               | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_,_⦈_2_1»     | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_,_⦈_2»                                               | -                                              | a Lean notation                                                                                     |
| Rel.Prog.«_aux_Rel_Lang_Hom___macroRules_Rel_Prog_term⦇_,_⦈ₚ_1»      | -                                              | the macro of a Lean notation                                                                        |
| Rel.Prog.«term⦇_,_⦈ₚ»                                                | -                                              | a Lean notation                                                                                     |
| Rel.Prog.Row.α                                                       | Lang.Hom.Row.α                                 | same                                                                                                |
| Rel.Prog.Row.«α°»                                                    | Lang.Hom.Row.α                                 | its converse                                                                                        |
| Rel.Prog.Row.abs                                                     | Lang.Hom.Row.abs                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.acos                                                    | Lang.Hom.Row.acos                              | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.asin                                                    | Lang.Hom.Row.asin                              | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.atan                                                    | Lang.Hom.Row.atan                              | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.cos                                                     | Lang.Hom.Row.cos                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.div                                                     | Lang.Hom.Row.div                               | same                                                                                                |
| Rel.Prog.Row.divide                                                  | Lang.Hom.Row.divide                            | same                                                                                                |
| Rel.Prog.Row.exp                                                     | Lang.Hom.Row.exp                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.floor                                                   | Lang.Hom.Row.floor                             | same                                                                                                |
| Rel.Prog.Row.le                                                      | Programs.Prelude.le                            | same                                                                                                |
| Rel.Prog.Row.log                                                     | Lang.Hom.Row.log                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.lt                                                      | Lang.Hom.Row.lt                                | same                                                                                                |
| Rel.Prog.Row.max                                                     | Lang.Hom.Row.max                               | same                                                                                                |
| Rel.Prog.Row.min                                                     | Lang.Hom.Row.min                               | at long, f64 and one ⊕ long; rel has its other number types also                                    |
| Rel.Prog.Row.mod                                                     | Lang.Hom.Row.mod                               | same                                                                                                |
| Rel.Prog.Row.neg                                                     | Lang.Hom.Row.neg                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.round                                                   | Lang.Hom.Row.round                             | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.sin                                                     | Lang.Hom.Row.sin                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.sqrt                                                    | Lang.Hom.Row.sqrt                              | same                                                                                                |
| Rel.Prog.Row.tan                                                     | Lang.Hom.Row.tan                               | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.Row.times                                                   | Lang.Hom.Row.times                             | same                                                                                                |
| Rel.Prog.Row.xexp                                                    | Lang.Hom.Row.xexp                              | at f64 ⟶ f64; at f32 floatDen₁, floatDen₂                                                           |
| Rel.Prog.prodGuard                                                   | -                                              | the row that the compiler has for a primitive, and its code; our words are the relations themselves |
| Rel.Prog.rpair_graph_fst                                             | Core.Allegory.Product.OrderTop.First.pair_fst  | for every entire S; rel says it for a graph                                                         |
| Rel.Prog.rpair_graph_snd                                             | Core.Allegory.Product.OrderTop.Second.pair_snd | for every entire R; rel says it for a graph                                                         |
| Rel.Prog.rpair_graph_fst_comp                                        | Core.Allegory.Product.OrderTop.First.pair_fst  | for every entire S; rel says it for a graph                                                         |
| Rel.Prog.rpair_graph_snd_comp                                        | Core.Allegory.Product.OrderTop.Second.pair_snd | for every entire R; rel says it for a graph                                                         |
| Rel.Prog.lamDen_bot                                                  | -                                              | no proof of ours uses it                                                                            |
| Rel.Prog.Λ_elems                                                     | Lang.Laws.Elems.Λ_elems                        | same                                                                                                |

| guard                                                                | ours | how                              |
|----------------------------------------------------------------------|------|----------------------------------|
| #guard_msgs in #check fun (A : Obj) (n : Nat) => (A.L⁺, Obj.vec n A) | -    | checks how Lean prints an object |

## Rel.Lang.KnapsackDen

| rel                    | ours                                    | statement                                                                                                                         |
|------------------------|-----------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| knapsack.f₁            | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.f₂            | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapBody      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapAlg       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapMono      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapThin      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Inv           | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.ysum_sub      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.inv_sublist   | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.valueIff      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.weightIff     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.leqIff        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.valueInv      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.weightInv     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.withinIff     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.withinInv     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.foldSub       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.D             | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapInvClosed | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.TIff          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapStepLeG   | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapStepLe    | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapFoldLe    | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.SIff          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.SSub          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.STIff         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapFoldInv   | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.inv_nil       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapNilT      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapSnocT     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.subseqSub     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.subInv        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.allItems      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.allInv        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.ysum_perm     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.inv_perm      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.xInvP         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.xInv          | Programs.Aop.A8_4_Knapsack.xInv         | as a property of the list that X gives                                                                                            |
| knapsack.knapDom       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapThinning  | Programs.Aop.A8_4_Knapsack.knapThinning | at each valid list; the hypotheses of rel on within, Q and R are proved, not asked                                                |
| knapsack.Rz            | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Qz            | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Wz            | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.WzIff         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Wz_le         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Rz_refl       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Rz_trans      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Rz_conn       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Qz_refl       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Qz_trans      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Qz_snoc       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.Rz_snoc       | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.inv_ysum      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.leqTot        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.RInv          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.QInv          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.WInv          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapThinZ     | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.bodyZ         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.forall₂Fun    | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.bodyZMem      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.bodyZSub      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapBodyZ0    | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.stepZ         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapHh        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.SzSub         | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapDomZ      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapThinningZ | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapPSub      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.U             | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.UIff          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.estUle        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.estU          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapPU        | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapLamU      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapFoldInvZ  | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.xLam          | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |
| knapsack.knapLamX      | -                                       | a step of the proof of knapRefines, on the packings that keep the bounds of an i64; ours carries the invariant Valid through A8_4 |

## Rel.Lang.MssScan

| rel                 | ours                                     | statement                                                                     |
|---------------------|------------------------------------------|-------------------------------------------------------------------------------|
| foldrDen_simple     | Lang.Laws.Prog.foldRSimple               | as an inclusion on the relation, over all values                              |
| foldrDen_entire     | Lang.Laws.Prog.foldREntire               | as an inclusion on the relation, over all values                              |
| scan_step_iff       | Lang.Laws.AopA7_7_TakeWhile.scanFold_iff | one statement for the whole fold, on the set P in place of the ascending list |
| scan_fold_iff       | Lang.Laws.AopA7_7_TakeWhile.scanFold_iff | one statement for the whole fold, on the set P in place of the ascending list |
| foldrDen_entire_on  | Lang.Laws.Prog.foldREntire               | over all values: rel has it on values that satisfy P and Q                    |
| toScan_den          | Lang.Laws.AopA7_7_TakeWhile.scanLemma    | the law itself, on relations: ours has no term that it rewrites               |
| lamEst_simple       | Lang.Laws.AopA7_7_TakeWhile.lamEstSimple | as an inclusion on the relation, over all values                              |
| lamEst_entire       | Programs.Aop.A7_1.lamEstEntire           | as an inclusion on the relation, over all values                              |
| lamSuffix_total     | -                                        | no proof of ours uses it                                                      |
| lamDen_comp_lam_mem | Lang.Laws.Prog.absorption                | E written as Λ (∋ ≫ F)                                                        |
| Tm.toScan_den       | Lang.Laws.AopA7_7_TakeWhile.scanLemma    | the law itself, on relations: ours has no term that it rewrites               |

## Rel.Lang.ParagraphDen

| rel                     | ours                                  | statement                                                                                               |
|-------------------------|---------------------------------------|---------------------------------------------------------------------------------------------------------|
| Paragraph.widthZ        | Lang.ParagraphDen.widthZ              | same                                                                                                    |
| Paragraph.headEl        | Lang.ParagraphDen.headEl              | same                                                                                                    |
| Paragraph.sqr           | Lang.ParagraphDen.sqr                 | same                                                                                                    |
| Paragraph.wasteL        | Lang.ParagraphDen.wasteL              | same                                                                                                    |
| Paragraph.wasteZ        | Lang.ParagraphDen.wasteZ              | same                                                                                                    |
| Paragraph.startEl       | Programs.Aop.A8_5_Paragraph.startEl   | same                                                                                                    |
| Paragraph.newEl         | Programs.Aop.A8_5_Paragraph.newEl     | same                                                                                                    |
| Paragraph.glueEl        | Programs.Aop.A8_5_Paragraph.glueEl    | same                                                                                                    |
| Paragraph.headGraph     | Lang.ParagraphDen.headEl              | the graph is inside its proof                                                                           |
| Paragraph.f₁            | Programs.Aop.A8_5_Paragraph.f₁        | same                                                                                                    |
| Paragraph.f₂            | Programs.Aop.A8_5_Paragraph.f₂        | same                                                                                                    |
| Paragraph.startNew      | Programs.Aop.A8_5_Paragraph.startNew  | same                                                                                                    |
| Paragraph.startGlue     | Programs.Aop.A8_5_Paragraph.startGlue | same                                                                                                    |
| Paragraph.specGraph     | Programs.Aop.A8_5_Paragraph.specGraph | with the two joins in place of the graphs of f₁ and f₂                                                  |
| Paragraph.okZ           | Lang.ParagraphDen.okZ                 | same                                                                                                    |
| Paragraph.RZ            | Lang.ParagraphDen.RZ                  | same                                                                                                    |
| Paragraph.QZ            | Lang.ParagraphDen.QZ                  | same                                                                                                    |
| Paragraph.sqr_nonneg    | Lang.ParagraphDen.sqr_nonneg          | same                                                                                                    |
| Paragraph.wasteL_nonneg | Lang.ParagraphDen.wasteL_nonneg       | same                                                                                                    |
| Paragraph.width_cons    | Lang.ParagraphDen.width_cons          | same                                                                                                    |
| Paragraph.waste_new     | -                                     | no proof of ours uses it                                                                                |
| Paragraph.monoNew       | Lang.ParagraphDen.monoNew             | same                                                                                                    |
| Paragraph.monoGlue      | Lang.ParagraphDen.monoGlue            | same                                                                                                    |
| Paragraph.paraThin      | -                                     | a step of the proof of paraDom or of paraLaws; ours reads the step off the thinning law of ListThinning |
| Paragraph.parts         | -                                     | a step of the proof of paraDom or of paraLaws; ours reads the step off the thinning law of ListThinning |
| Paragraph.paraDom       | Programs.Aop.A8_5_Paragraph.paraDom   | asks Decided (dom ok), which holds of every relation in rel                                             |
| Paragraph.paraE         | -                                     | a step of the proof of paraDom or of paraLaws; ours reads the step off the thinning law of ListThinning |
| Paragraph.paraBody      | -                                     | a step of the proof of paraDom or of paraLaws; ours reads the step off the thinning law of ListThinning |
| Paragraph.paraThinningZ | Lang.ParagraphDen.paraThinningZ       | same                                                                                                    |

## Rel.Lang.PartyDen

| rel                         | ours                                | statement                                                                                             |
|-----------------------------|-------------------------------------|-------------------------------------------------------------------------------------------------------|
| companyParty.inE            | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.EU_eq          | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.ranNilIff      | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.concatIff      | Lang.PreludeLaws.concat_iff         | same                                                                                                  |
| companyParty.subseqIff      | Lang.Laws.RemoveDup.Lists.subseqIff | same                                                                                                  |
| companyParty.LIff           | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.stepEq         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.S_eq           | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.hyloEq         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.foldEq         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.kidsSimple     | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.foldCut        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.uncutParty     | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.partyCut       | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.indepIff       | Lang.Laws.PartySetSem.indepIff      | same                                                                                                  |
| companyParty.setifyIff      | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.partySetForest | Programs.PartyCalc.Met.partySet     | asks for Decided B                                                                                    |
| companyParty.inN            | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.inN_ne_nul     | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.leqIff         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.sumIff         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.costEq         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.plusIff        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.maxEq          | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.sndSumIff      | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.incIff         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.maxSumIff      | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.tallyEq        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.kidsIn         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.foldIn         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.rSimple        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.partyCostP     | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.partyList      | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.lamEst         | Lang.Laws.Prog.lamEst               | as a residual on the relation; rel has the loop of its compiler on the right                          |
| companyParty.uncutC         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.hyloCut        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.cCut           | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.uncutMax       | Programs.Aop.A7_3_Party.cMax        | asks for Decided B and Decided r                                                                      |
| companyParty.gStepEq        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.uncutG         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.gfoldCut       | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.uncutGreedy    | Programs.Aop.A7_3_Party.gfoldBest   | asks for Decided B and Decided r                                                                      |
| companyParty.inW            | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.winIff         | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.cIff           | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.winCB          | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.stepIff        | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.guestsIff      | -                                   | a step of the proofs of A7_3, on the tree without its bounds; ours proves the laws on the bounded one |
| companyParty.guestsLaw      | Programs.Aop.A7_3_Party.guestsBest  | asks for Decided B and Decided r                                                                      |

## Rel.Lang.PrefixFold

| rel             | ours | statement                            |
|-----------------|------|--------------------------------------|
| Tm.prefixEq_den | -    | a rewrite of the compiler for prefix |

## Rel.Lang.PreludeLeanDen

| rel                           | ours                                     | statement                                                                                   |
|-------------------------------|------------------------------------------|---------------------------------------------------------------------------------------------|
| Rel.Prelude.permBag           | Lang.PreludeLaws.Lists.permBag           | same                                                                                        |
| Rel.Prelude.lengthWord_iff    | Lang.PreludeLaws.Counts.lengthWord_iff   | same                                                                                        |
| Rel.Prelude.lengthSimple      | Lang.PreludeLaws.Counts.lengthSimple     | same                                                                                        |
| Rel.Prelude.lengthRange       | Lang.PreludeLaws.Counts.lengthRange      | same                                                                                        |
| Rel.Prelude.mapLength         | Lang.PreludeLaws.Counts.mapLength        | same                                                                                        |
| Rel.Prelude.mapDomLength      | Lang.PreludeLaws.Counts.mapDomLength     | without rel's hypotheses on f                                                               |
| Rel.Prelude.split_eq          | Programs.Prelude.Words.split             | by definition                                                                               |
| Rel.Prelude.rsplit_eq         | Programs.Prelude.Words.rsplit            | by definition                                                                               |
| Rel.Prelude.nilMem            | Lang.PreludeLaws.Lists.nilMem            | same                                                                                        |
| Rel.Prelude.idLePerm          | Lang.PreludeLaws.idLePerm                | same                                                                                        |
| Rel.Prelude.nilEntire         | Lang.PreludeLaws.nilEntire               | same                                                                                        |
| Rel.Prelude.nilSimple         | Lang.PreludeLaws.nilSimple               | same                                                                                        |
| Rel.Prelude.nilRdivMem        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.pairNilCorEntire  | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.tauEntire         | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.baseSimple        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.baseCorFst        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.baseCorSnd        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.catNilL           | Lang.PreludeLaws.catNilL                 | same                                                                                        |
| Rel.Prelude.catNilR           | Lang.PreludeLaws.catNilR                 | same                                                                                        |
| Rel.Prelude.consCat           | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.catConsPerm       | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.permMem           | Lang.PreludeLaws.permMem                 | same                                                                                        |
| Rel.Prelude.consPerm          | Lang.PreludeLaws.consPerm                | same                                                                                        |
| Rel.Prelude.permRecip         | Lang.PreludeLaws.permRecip               | same                                                                                        |
| Rel.Prelude.permTrans         | Lang.PreludeLaws.permTrans               | same                                                                                        |
| Rel.Prelude.corProdComm       | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.consRdiv          | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.snocCatEntire     | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.snocCatSimple     | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.consSnocCat       | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.snocCatCons       | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.consCheckFst      | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.consCheckSnd      | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.sndPairEta        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.consJoinRecip     | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.consJoinRecipPerm | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.corPerm           | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.permTripleRecip   | Lang.PreludeLaws.Lists.permTripleRecip   | same                                                                                        |
| Rel.Prelude.permCorFst        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.permCorSnd        | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.filter_row        | -                                        | the word is the row that the compiler has for it; ours is Programs.Prelude.Meant            |
| Rel.Prelude.catMaybes_long    | -                                        | long has no null here, so nothing is dropped and sum is the fold itself                     |
| Rel.Prelude.sumAt_long        | -                                        | long has no null here, so nothing is dropped and sum is the fold itself                     |
| Rel.Prelude.tau_den           | Lang.Laws.Prog.tauRow                    | same                                                                                        |
| Rel.Prelude.tauDen            | -                                        | a rewriting procedure of Lean: the law that it applies is Lang.Laws.Prog.tauRow             |
| Rel.Prelude.consTail          | Lang.PreludeLaws.Lists.consTail          | same                                                                                        |
| Rel.Prelude.tailsSimple       | Lang.PreludeLaws.Lists.tailsSimple       | same                                                                                        |
| Rel.Prelude.tailsHead         | Lang.PreludeLaws.Lists.tailsHead         | same                                                                                        |
| Rel.Prelude.tailsUnfold       | Lang.PreludeLaws.tailsUnfold             | same                                                                                        |
| Rel.Prelude.filterSpec        | Lang.Laws.ListThinning.filter-members    | the members of the filtered list, for any p; rel states it against its record of sorting    |
| Rel.Prelude.sum_long_iff      | -                                        | long has no null here, so nothing is dropped and sum is the fold itself                     |
| Rel.Prelude.toInt_sum_nonneg  | Lang.PreludeLaws.Counts.toInt_sum_nonneg | of the word sum on a relation whose values are natural numbers                              |
| Rel.Prelude.foldSum_iff       | Lang.Laws.Ysum.foldL_plus                | one direction, for any start: the value is the sum in ℤ; the bound is part of the type long |
| Rel.Prelude.foldIRow          | -                                        | the word is the row that the compiler has for it; ours is Programs.Prelude.Meant            |
| Rel.Prelude.loopRow           | -                                        | the word is the row that the compiler has for it; ours is Programs.Prelude.Meant            |
| Rel.Prelude.mergeRow          | -                                        | the word is the row that the compiler has for it; ours is Programs.Prelude.Meant            |
| Rel.Prelude.mergeCongr        | Lang.Laws.ListThinning.merge-members     | says the members; needs no order                                                            |
| Rel.Prelude.mergeSpecOn       | Lang.Laws.ListThinning.merge-members     | says the members; needs no order                                                            |
| Rel.Prelude.mergeSpec         | Lang.Laws.ListThinning.merge-members     | says the members; needs no order                                                            |
| Rel.Prelude.thinLSpecOn       | Lang.Laws.ListThinning.thin-members      | at a predicate V that holds on the list                                                     |
| Rel.Prelude.thinLSpec         | Lang.Laws.ListThinning.thin-members      | at a predicate V that holds on the list                                                     |
| Rel.Prelude.thinningFold      | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.lamBagifyRecipDom | Lang.Laws.Orderings.lamBagifyRecipDom    | same                                                                                        |
| Rel.Prelude.lamSnagRecipDom   | -                                        | no proof of ours uses it                                                                    |
| Rel.Prelude.nilIff            | Lang.PreludeLaws.nilIff                  | same                                                                                        |
| Rel.Prelude.snocIff           | Lang.PreludeLaws.snoc_graph              | same                                                                                        |
| Rel.Prelude.cplRow            | Lang.Laws.Count.cpl_graph                | same                                                                                        |
| Rel.Prelude.cplSimple         | Lang.PreludeLaws.Counts.cplSimple        | same                                                                                        |
| Rel.Prelude.cpFRow            | Lang.Laws.ListThinning.cpF-cands         | says the members; rel says the list                                                         |
| Rel.Prelude.cplLen            | Lang.PreludeLaws.Counts.cplLen           | same                                                                                        |
| Rel.Prelude.cplLength         | Lang.PreludeLaws.Counts.cplLength        | same                                                                                        |
| Rel.Prelude.cplNat            | Lang.PreludeLaws.Counts.cplNat           | same                                                                                        |
| Rel.Prelude.mapFstLength      | Lang.PreludeLaws.Counts.mapFstLength     | same                                                                                        |
| Rel.Prelude.mapDomFstLength   | Lang.PreludeLaws.Counts.mapDomFstLength  | without rel's hypotheses on f                                                               |
| Rel.Prelude.domMapCplDom      | Lang.PreludeLaws.Counts.domMapCplDom     | same                                                                                        |
| Rel.Prelude.cplMapBranch      | Lang.PreludeLaws.Counts.cplMapBranch     | same                                                                                        |
| Rel.Prelude.minusIff          | Lang.Den.stepOn                          | at minus: the integer difference by definition                                              |
| Rel.Prelude.lamMinusEst       | Lang.PreludeLaws.Folds.lamMinusEst       | asks Decided f and Decided R, which hold of every relation in rel                           |
| Rel.Prelude.foldAllIff        | Lang.PreludeLaws.Folds.foldAllIff        | same                                                                                        |
| Rel.Prelude.interMem          | Lang.PreludeLaws.Folds.interMem          | asks Decided F, which holds of every relation in rel                                        |
| Rel.Prelude.pairIdFoldAll     | Lang.PreludeLaws.Folds.pairIdFoldAll     | same                                                                                        |
| Rel.Prelude.forall₂Graph      | -                                        | a private step of the count laws; ours is in Lang.PreludeLaws.Counts                        |
| Rel.Prelude.sumIte            | -                                        | a private step of the count laws; ours is in Lang.PreludeLaws.Counts                        |
| Rel.Prelude.domIff            | Lang.PreludeLaws.domIff                  | same                                                                                        |
| Rel.Prelude.complDomIff       | -                                        | a private step of the count laws; ours is in Lang.PreludeLaws.Counts                        |
| Rel.Prelude.litIff            | -                                        | a private step of the count laws; ours is in Lang.PreludeLaws.Counts                        |
| Rel.Prelude.oneZeroIff        | -                                        | a private step of the count laws; ours is in Lang.PreludeLaws.Counts                        |
| Rel.Prelude.countCompl        | Lang.PreludeLaws.Counts.countCompl       | asks Decided (dom T), which holds of every relation in rel                                  |
| Rel.Prelude.countRange        | Lang.PreludeLaws.Counts.countRange       | same                                                                                        |
| Rel.Prelude.foldAllCount      | Lang.PreludeLaws.Folds.foldAllCount      | same                                                                                        |
| Rel.Prelude.countCplDom       | Lang.PreludeLaws.Counts.countCplDom      | asks Decided (dom T), which holds of every relation in rel                                  |
| Rel.Prelude.lamMinusEstDom    | Lang.PreludeLaws.Folds.lamMinusEstDom    | asks Decided R, which holds of every relation in rel                                        |
| Rel.Prelude.maxIff            | Lang.Laws.MaxRange.maxIff                | ours has no null: long is a bounded number                                                  |
| Rel.Prelude.leqRangeIff       | Lang.Laws.MaxRange.leqRangeIff           | same                                                                                        |
| Rel.Prelude.rangeGe           | Lang.Laws.MaxRange.rangeGe               | same                                                                                        |
| Rel.Prelude.leqTrans          | Lang.Laws.MaxRange.leqTrans              | same                                                                                        |
| Rel.Prelude.maxComm           | Lang.Laws.MaxRange.maxComm               | same                                                                                        |
| Rel.Prelude.maxAbsorb         | -                                        | no proof of ours uses it: maxIff reads both sides as the larger number                      |
| Rel.Prelude.maxIdem           | Lang.Laws.MaxRange.maxIdem               | without a bound on lo: our max has no null                                                  |
| Rel.Prelude.maxMono           | Lang.Laws.MaxRange.maxMono               | without a bound on lo: our max has no null                                                  |
| Rel.Prelude.maxMonoGe         | Lang.Laws.MaxRange.maxMonoGe             | without a bound on lo: our max has no null                                                  |

## Rel.Lang.TestCmpMeet

| rel                  | ours                    | statement                                                                         |
|----------------------|-------------------------|-----------------------------------------------------------------------------------|
| TestCmpMeet.t        | Lang.TestCmpMeet.t      | same                                                                              |
| TestCmpMeet.tGe      | Lang.TestCmpMeet.tGe    | same                                                                              |
| TestCmpMeet.tLt      | Lang.TestCmpMeet.tLt    | same                                                                              |
| TestCmpMeet.tGt      | Lang.TestCmpMeet.tGt    | same                                                                              |
| TestCmpMeet.tLe      | Lang.TestCmpMeet.tLe    | same                                                                              |
| TestCmpMeet.tEq      | Lang.TestCmpMeet.tEq    | same                                                                              |
| TestCmpMeet.geT      | Lang.TestCmpMeet.geT    | same                                                                              |
| TestCmpMeet.tNe      | Lang.TestCmpMeet.tNe    | same                                                                              |
| TestCmpMeet.D        | Lang.TestFrameScale.D   | same                                                                              |
| TestCmpMeet.ten      | Lang.TestFrameScale.ten | same                                                                              |
| TestCmpMeet.d2       | Bench.CmpMeet.d2        | 10³ rows in rel's test, 10⁵ in its bench and in ours                              |
| TestCmpMeet.d3       | Lang.TestFrameScale.d3  | same                                                                              |
| TestCmpMeet.P        | Bench.CmpMeet.P         | 10³ rows in rel's test, 10⁵ in its bench and in ours                              |
| TestCmpMeet.R0       | Lang.TestCmpMeet.R0     | same                                                                              |
| TestCmpMeet.c0       | Lang.TestCmpMeet.c0     | same                                                                              |
| TestCmpMeet.cge      | Lang.TestCmpMeet.cge    | same                                                                              |
| TestCmpMeet.clt      | Lang.TestCmpMeet.clt    | same                                                                              |
| TestCmpMeet.eq0      | Lang.TestCmpMeet.eq0    | same                                                                              |
| TestCmpMeet.prog     | -                       | made by rel_compile from the words of the module; ours is compiled by its package |
| TestCmpMeet.Bad.M    | -                       | pins an error of rel's evaluator: a relation on two whole objects past its bound  |
| TestCmpMeet.Bad.M.U  | -                       | pins an error of rel's evaluator: a relation on two whole objects past its bound  |
| TestCmpMeet.Bad.bad  | -                       | pins an error of rel's evaluator: a relation on two whole objects past its bound  |
| TestCmpMeet.Bad.prog | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                              | ours                    | how                                                                         |
|------------------------------------------------------------------------------------|-------------------------|-----------------------------------------------------------------------------|
| #guard (prog.tGe.map Tab.toList).toOption == some [(1, 0), (1, 1), (4, 4)]         | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.tLt.map Tab.toList).toOption == some [(1, 2), (3, 5)]                 | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.tGt.map Tab.toList).toOption == some [(1, 0)]                         | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.tLe.map Tab.toList).toOption == some [(1, 1), (1, 2), (3, 5), (4, 4)] | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.tEq.map Tab.toList).toOption == some [(1, 1), (4, 4)]                 | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.geT.map Tab.toList).toOption == some [(1, 0), (1, 1), (4, 4)]         | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.tNe.map Tab.toList).toOption == some [(1, 0), (1, 2), (3, 5)]         | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.c0.map Tab.toList).toOption == some [((), 1000)]                      | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.cge.map Tab.toList).toOption == some [((), 500)]                      | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.clt.map Tab.toList).toOption == some [((), 1000)]                     | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard (prog.eq0.map Tab.toList).toOption == some [(0, 0)]                         | frames_demo/src/main.rt | asserted; c0, cge, clt at 10⁵ rows, rel's test has 10³                      |
| #guard_msgs (error) in #rel_compile prog                                           | -                       | an error of rel's evaluator: a relation on two whole objects past its bound |

## Rel.Lang.TestDetab

| rel                | ours | statement                                                                    |
|--------------------|------|------------------------------------------------------------------------------|
| TestDetab.n        | -    | the test's own reference functions; ours are direct and search of detab_demo |
| TestDetab.col      | -    | the test's own reference functions; ours are direct and search of detab_demo |
| TestDetab.detabL   | -    | the test's own reference functions; ours are direct and search of detab_demo |
| TestDetab.strings  | -    | the test's own reference functions; ours are direct and search of detab_demo |
| TestDetab.shortest | -    | the test's own reference functions; ours are direct and search of detab_demo |

| guard                                                                                                                      | ours                   | how      |
|----------------------------------------------------------------------------------------------------------------------------|------------------------|----------|
| #guard match prog.xDetab with \| .ok t => t.toList.map (·.2) == [detabL [Ch.a, Ch.b, Ch.TB, Ch.c, Ch.BL, Ch.d]] \| .error… | detab_demo/src/main.rt | asserted |
| #guard (shortest [Ch.a, Ch.a, Ch.a, Ch.BL, Ch.a]).length == 2                                                              | detab_demo/src/main.rt | asserted |
| #guard [(prog.xEntab, detabL [Ch.a, Ch.b, Ch.TB, Ch.c, Ch.BL, Ch.d]), (prog.pEntab, [Ch.a, Ch.BL, Ch.BL, Ch.BL]), (prog…   | detab_demo/src/main.rt | asserted |

## Rel.Lang.TestFrameBench

| rel                       | ours                           | statement                                                                                         |
|---------------------------|--------------------------------|---------------------------------------------------------------------------------------------------|
| TestFrameBench.LI         | Lang.TestFrameBench.LI         | same                                                                                              |
| TestFrameBench.orderkey   | Lang.TestFrameBench.orderkey   | same                                                                                              |
| TestFrameBench.quantity   | Lang.TestFrameBench.quantity   | same                                                                                              |
| TestFrameBench.price      | Lang.TestFrameBench.price      | same                                                                                              |
| TestFrameBench.discount   | Lang.TestFrameBench.discount   | same                                                                                              |
| TestFrameBench.shipdate   | Lang.TestFrameBench.shipdate   | same                                                                                              |
| TestFrameBench.returnflag | Lang.TestFrameBench.returnflag | same                                                                                              |
| TestFrameBench.linestatus | Lang.TestFrameBench.linestatus | same                                                                                              |
| TestFrameBench.Ord        | Lang.TestFrameBench.Ord        | same                                                                                              |
| TestFrameBench.oOrderkey  | Lang.TestFrameBench.oOrderkey  | same                                                                                              |
| TestFrameBench.oCustkey   | Lang.TestFrameBench.oCustkey   | same                                                                                              |
| TestFrameBench.orderdate  | Lang.TestFrameBench.orderdate  | same                                                                                              |
| TestFrameBench.priority   | Lang.TestFrameBench.priority   | same                                                                                              |
| TestFrameBench.Cust       | Lang.TestFrameBench.Cust       | same                                                                                              |
| TestFrameBench.F5         | Lang.TestFrameBench.F5         | same                                                                                              |
| TestFrameBench.tenth      | Lang.TestFrameBench.tenth      | same                                                                                              |
| TestFrameBench.d0         | Lang.TestFrameBench.d0         | same                                                                                              |
| TestFrameBench.lineitem   | Lang.TestFrameBench.lineitem   | same                                                                                              |
| TestFrameBench.orders     | Lang.TestFrameBench.orders     | same                                                                                              |
| TestFrameBench.customer   | Lang.TestFrameBench.customer   | same                                                                                              |
| TestFrameBench.rev        | Lang.TestFrameBench.rev        | same                                                                                              |
| TestFrameBench.b1f        | Lang.TestFrameBench.b1f        | same                                                                                              |
| TestFrameBench.b1         | Lang.TestFrameBench.b1         | same                                                                                              |
| TestFrameBench.co         | Lang.TestFrameBench.co         | same                                                                                              |
| TestFrameBench.b3j        | Lang.TestFrameBench.b3j        | same                                                                                              |
| TestFrameBench.b3         | Lang.TestFrameBench.b3         | same                                                                                              |
| TestFrameBench.b4         | Lang.TestFrameBench.b4         | same                                                                                              |
| TestFrameBench.b6f        | Lang.TestFrameBench.b6f        | same                                                                                              |
| TestFrameBench.b6         | Lang.TestFrameBench.b6         | same                                                                                              |
| TestFrameBench.b13        | Lang.TestFrameBench.b13        | same                                                                                              |
| TestFrameBench.li2        | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.od2        | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.cu2        | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.e1         | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.e3         | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.e4         | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.e6         | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.e13        | -                              | frames of 10² rows; frames_demo runs the same queries on 10³, 10⁴ and 10⁵ rows (Bench.FrameBench) |
| TestFrameBench.xBig       | Lang.TestFrameBench.xBig       | same                                                                                              |
| TestFrameBench.yBig       | Lang.TestFrameBench.yBig       | same                                                                                              |
| TestFrameBench.cBig       | Lang.TestFrameBench.cBig       | same                                                                                              |

## Rel.Lang.TestFrameBench.Compile

| rel                 | ours | statement                                                                         |
|---------------------|------|-----------------------------------------------------------------------------------|
| TestFrameBench.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how                                                     |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|---------------------------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Lang.TestFrameBench                                                            | -                       | checks the messages of rel's compiler                   |
| #guard (prog.e1.map Tab.toList).toOption == some [(0, ((0, 0), (420, (910, (86680, 20))))), (1, ((0, 1), (520, (1110, (… | frames_demo/src/main.rt | the same queries at 10³ to 10⁵ rows, rel's test has 10² |
| #guard (prog.e3.map Tab.toList).toOption == some []                                                                      | frames_demo/src/main.rt | the same queries at 10³ to 10⁵ rows, rel's test has 10² |
| #guard (prog.e4.map Tab.toList).toOption == some []                                                                      | frames_demo/src/main.rt | the same queries at 10³ to 10⁵ rows, rel's test has 10² |
| #guard (prog.e6.map Tab.toList).toOption == some []                                                                      | frames_demo/src/main.rt | the same queries at 10³ to 10⁵ rows, rel's test has 10² |
| #guard (prog.e13.map Tab.toList).toOption == some [(0, (3, 3)), (1, (1, 1)), (2, (0, 1))]                                | frames_demo/src/main.rt | the same queries at 10³ to 10⁵ rows, rel's test has 10² |
| #guard (prog.cBig.map Tab.toList).toOption == some [((), 1500)]                                                          | frames_demo/src/main.rt | asserted                                                |

## Rel.Lang.TestFrameBound

| rel                 | ours                    | statement                                                                         |
|---------------------|-------------------------|-----------------------------------------------------------------------------------|
| TestFrameBound.D    | Lang.TestFrameScale.D   | same                                                                              |
| TestFrameBound.ten  | Lang.TestFrameScale.ten | same                                                                              |
| TestFrameBound.d2   | Bench.FrameBound.d2     | 10³ rows in rel's test, 10⁴ in its bench and in ours                              |
| TestFrameBound.E    | Bench.FrameBound.E      | 10³ rows in rel's test, 10⁴ in its bench and in ours                              |
| TestFrameBound.x    | Bench.FrameBound.x      | 10³ rows in rel's test, 10⁴ in its bench and in ours                              |
| TestFrameBound.m10  | Lang.TestFrameBound.m10 | same                                                                              |
| TestFrameBound.cnt  | Lang.TestFrameBound.cnt | same                                                                              |
| TestFrameBound.sm   | Lang.TestFrameBound.sm  | same                                                                              |
| TestFrameBound.ag   | Lang.TestFrameBound.ag  | same                                                                              |
| TestFrameBound.prog | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how                                              |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|--------------------------------------------------|
| #guard (prog.cnt.map Tab.toList).toOption == some [((), 500)]                                                            | frames_demo/src/main.rt | the same queries at 10⁴ rows, rel's test has 10³ |
| #guard (prog.sm.map Tab.toList).toOption == some [((), 2250)]                                                            | frames_demo/src/main.rt | the same queries at 10⁴ rows, rel's test has 10³ |
| #guard (prog.ag.map Tab.toList).toOption == some [(0, 50), (1, 50), (2, 50), (3, 50), (4, 50), (5, 50), (6, 50), (7, 50… | frames_demo/src/main.rt | the same queries at 10⁴ rows, rel's test has 10³ |

## Rel.Lang.TestFrameQuery

| rel                  | ours                      | statement                                   |
|----------------------|---------------------------|---------------------------------------------|
| TestFrameQuery.q1    | Lang.TestFrameQuery.q1    | same                                        |
| TestFrameQuery.cells | Lang.TestFrameQuery.cells | same                                        |
| TestFrameQuery.q2    | Lang.TestFrameQuery.q2    | same                                        |
| TestFrameQuery.q2E   | Lang.TestFrameQuery.q2E   | same                                        |
| TestFrameQuery.dim   | Lang.TestFrameQuery.dim   | same                                        |
| TestFrameQuery.flag0 | Lang.TestFrameQuery.flag0 | same                                        |
| TestFrameQuery.q3    | Lang.TestFrameQuery.q3    | same                                        |
| TestFrameQuery.ticks | Lang.TestFrameQuery.ticks | same                                        |
| TestFrameQuery.q4    | Lang.TestFrameQuery.q4    | same                                        |
| TestFrameQuery.q4E   | Lang.TestFrameQuery.q4E   | same                                        |
| TestFrameQuery.q4t   | Lang.TestFrameQuery.q4t   | same                                        |
| TestFrameQuery.q4tE  | Lang.TestFrameQuery.q4tE  | same                                        |
| TestFrameQuery.dim50 | Lang.TestFrameQuery.dim50 | same                                        |
| TestFrameQuery.lj5   | Lang.TestFrameQuery.lj5   | same                                        |
| TestFrameQuery.q5    | Lang.TestFrameQuery.q5    | same                                        |
| TestFrameQuery.a1    | Lang.TestFrameQuery.q1    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a2    | Lang.TestFrameQuery.q2    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a2E   | Lang.TestFrameQuery.q2E   | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a3    | Lang.TestFrameQuery.q3    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a4    | Lang.TestFrameQuery.q4    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a4E   | Lang.TestFrameQuery.q4E   | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a4t   | Lang.TestFrameQuery.q4t   | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a4tE  | Lang.TestFrameQuery.q4tE  | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.a5    | Lang.TestFrameQuery.q5    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b1    | Lang.TestFrameQuery.q1    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b2    | Lang.TestFrameQuery.q2    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b2E   | Lang.TestFrameQuery.q2E   | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b3    | Lang.TestFrameQuery.q3    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b4    | Lang.TestFrameQuery.q4    | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b4E   | Lang.TestFrameQuery.q4E   | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b4t   | Lang.TestFrameQuery.q4t   | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b4tE  | Lang.TestFrameQuery.q4tE  | applied to a frame: 10³ rows in a, 10⁴ in b |
| TestFrameQuery.b5    | Lang.TestFrameQuery.q5    | applied to a frame: 10³ rows in a, 10⁴ in b |

## Rel.Lang.TestFrameQuery.Compile

| rel                 | ours | statement                                                                         |
|---------------------|------|-----------------------------------------------------------------------------------|
| TestFrameQuery.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how                                                    |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|--------------------------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Lang.TestFrameQuery                                                            | -                       | checks the messages of rel's compiler                  |
| #guard (prog.a1.map Tab.toList).toOption == some [(0, (49, 4990)), (1, (48, 4980)), (2, (47, 4970))]                     | frames_demo/src/main.rt | the same query at 10⁴ rows or more, rel's test has 10³ |
| #guard (do pure ((← prog.a2.map Tab.toList).isPerm (← prog.a2E.map Tab.toList))).toOption == some true                   | frames_demo/src/main.rt | the same query at 10⁴ rows or more, rel's test has 10³ |
| #guard (prog.a3.map Tab.toList).toOption == some [(0, (0, 61620)), (1, (1, 61750)), (2, (2, 56880)), (3, (3, 57000))]    | frames_demo/src/main.rt | the same query at 10⁴ rows or more, rel's test has 10³ |
| #guard (do pure ((← prog.a4.map Tab.toList).isPerm (← prog.a4E.map Tab.toList))).toOption == some true                   | frames_demo/src/main.rt | the same query at 10⁴ rows or more, rel's test has 10³ |
| #guard (do pure ((← prog.a4t.map Tab.toList).isPerm (← prog.a4tE.map Tab.toList))).toOption == some true                 | frames_demo/src/main.rt | the same query at 10⁴ rows or more, rel's test has 10³ |
| #guard (prog.a5.map Tab.toList).toOption == some [((), (500, 12750))]                                                    | frames_demo/src/main.rt | the same query at 10⁴ rows or more, rel's test has 10³ |
| #guard (prog.b1.map Tab.toList).toOption == some [(0, (49, 499900)), (1, (48, 499800)), (2, (47, 499700))]               | frames_demo/src/main.rt | asserted                                               |
| #guard (do pure ((← prog.b2.map Tab.toList).isPerm (← prog.b2E.map Tab.toList))).toOption == some true                   | frames_demo/src/main.rt | asserted                                               |
| #guard (prog.b3.map Tab.toList).toOption == some [(0, (0, 6466200)), (1, (1, 6467500)), (2, (2, 5968800)), (3, (3, 5970… | frames_demo/src/main.rt | asserted                                               |
| #guard (do pure ((← prog.b4.map Tab.toList).isPerm (← prog.b4E.map Tab.toList))).toOption == some true                   | frames_demo/src/main.rt | the same query at 10⁵ rows, rel's test has 10⁴         |
| #guard (do pure ((← prog.b4t.map Tab.toList).isPerm (← prog.b4tE.map Tab.toList))).toOption == some true                 | frames_demo/src/main.rt | the same query at 10⁵ rows, rel's test has 10⁴         |
| #guard (prog.b5.map Tab.toList).toOption == some [((), (5000, 127500))]                                                  | frames_demo/src/main.rt | asserted                                               |

## Rel.Lang.TestFrameScale

| rel                     | ours                         | statement                                                                               |
|-------------------------|------------------------------|-----------------------------------------------------------------------------------------|
| TestFrameScale.sec      | Lang.TestFrameScale.sec      | same                                                                                    |
| TestFrameScale.D        | Lang.TestFrameScale.D        | same                                                                                    |
| TestFrameScale.digit    | Lang.TestFrameScale.digit    | same                                                                                    |
| TestFrameScale.d2       | Lang.TestFrameScale.d2       | same                                                                                    |
| TestFrameScale.d3       | Lang.TestFrameScale.d3       | same                                                                                    |
| TestFrameScale.d4       | Lang.TestFrameScale.d4       | same                                                                                    |
| TestFrameScale.d5       | Lang.TestFrameScale.d5       | same                                                                                    |
| TestFrameScale.k50      | Lang.TestFrameScale.k50      | same                                                                                    |
| TestFrameScale.y        | Lang.TestFrameScale.y        | same                                                                                    |
| TestFrameScale.frame    | Lang.TestFrameScale.frame    | same                                                                                    |
| TestFrameScale.xf       | Lang.TestFrameScale.xf       | same                                                                                    |
| TestFrameScale.j        | Lang.TestFrameScale.j        | same                                                                                    |
| TestFrameScale.jSum     | Lang.TestFrameScale.jSum     | same                                                                                    |
| TestFrameScale.aggSum   | Lang.TestFrameScale.aggSum   | same                                                                                    |
| TestFrameScale.colSum   | Lang.TestFrameScale.colSum   | same                                                                                    |
| TestFrameScale.filled   | Lang.TestFrameScale.filled   | same                                                                                    |
| TestFrameScale.ajSum    | Lang.TestFrameScale.ajSum    | same                                                                                    |
| TestFrameScale.tri      | Lang.TestFrameScale.tri      | same                                                                                    |
| TestFrameScale.triangle | Lang.TestFrameScale.triangle | same                                                                                    |
| TestFrameScale.fillsE   | Lang.TestFrameScale.fillsE   | same                                                                                    |
| TestFrameScale.sortE    | Lang.TestFrameScale.sortE    | same                                                                                    |
| TestFrameScale.aggE     | Lang.TestFrameScale.aggE     | same                                                                                    |
| TestFrameScale.x3       | Bench.FrameScale.x4          | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.cXf3     | Bench.FrameScale.cXf4        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.cJ3      | Bench.FrameScale.cJ4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.sJ3      | Bench.FrameScale.sJ4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.ag3      | Bench.FrameScale.ag4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.ag3E     | Bench.FrameScale.ag4E        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.t3       | Bench.FrameScale.t4          | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.dr3      | Bench.FrameScale.dr4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.r3       | Bench.FrameScale.r4          | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.ca3      | Bench.FrameScale.cs4         | the running sum as cumSum; rel's test writes it with cumAgg (Programs.FrameCalc.cumAgg) |
| TestFrameScale.ca3E     | Bench.FrameScale.cs4E        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.fi3      | Bench.FrameScale.fi4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.fi3E     | Bench.FrameScale.fi4E        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.aj3      | Bench.FrameScale.aj4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.tk3      | Bench.FrameScale.tk4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.sb3      | Bench.FrameScale.sb4         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.sb3E     | Bench.FrameScale.sb4E        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.M        | Bench.FrameScale.M5          | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.M.U      | Bench.FrameScale.M5-U        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.under    | Lang.TestFrameScale.under    | same                                                                                    |
| TestFrameScale.zM       | Bench.FrameScale.zM5         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.xM       | Bench.FrameScale.xM5         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.yM       | Bench.FrameScale.yM5         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.xL       | Bench.FrameScale.xL5         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.yL       | Bench.FrameScale.yL5         | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.cXfM     | Bench.FrameScale.cXfM5       | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.cJM      | Bench.FrameScale.cJM5        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.sJM      | Bench.FrameScale.sJM5        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.agM      | Bench.FrameScale.agM5        | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |
| TestFrameScale.agME     | Bench.FrameScale.agM5E       | 10³ rows in rel's test, 10⁴ and 10⁵ in its bench and in ours                            |

## Rel.Lang.TestFrameScale.Compile

| rel                 | ours | statement                                                                         |
|---------------------|------|-----------------------------------------------------------------------------------|
| TestFrameScale.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                    | ours                    | how                                                      |
|----------------------------------------------------------------------------------------------------------|-------------------------|----------------------------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Lang.TestFrameScale                                            | -                       | checks the messages of rel's compiler                    |
| #guard (prog.cXf3.map Tab.toList).toOption == some [((), 500)]                                           | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.cJ3.map Tab.toList).toOption == some [((), 500)]                                            | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.sJ3.map Tab.toList).toOption == some [((), 12750)]                                          | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (do pure ((← prog.ag3.map Tab.toList).isPerm (← prog.ag3E.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.t3.map Tab.toList).toOption == some [((), 124750)]                                          | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.dr3.map Tab.toList).toOption == some [((), 374750)]                                         | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.r3.map Tab.toList).toOption == some [((), 1495504)]                                         | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (do pure ((← prog.ca3.map Tab.toList).isPerm (← prog.ca3E.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (do pure ((← prog.fi3.map Tab.toList).isPerm (← prog.fi3E.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.aj3.map Tab.toList).toOption == some [((), 405450)]                                         | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.tk3.map Tab.toList).toOption == some [(0, (99, 999)), (1, (98, 998)), (2, (97, 997))]       | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (do pure ((← prog.sb3.map Tab.toList).isPerm (← prog.sb3E.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.cXfM.map Tab.toList).toOption == some [((), 500)]                                           | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.cJM.map Tab.toList).toOption == some [((), 500)]                                            | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (prog.sJM.map Tab.toList).toOption == some [((), 12750)]                                          | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |
| #guard (do pure ((← prog.agM.map Tab.toList).isPerm (← prog.agME.map Tab.toList))).toOption == some true | frames_demo/src/main.rt | the same queries at 10⁴ and 10⁵ rows, rel's test has 10³ |

## Rel.Lang.TestKnapsack

| rel                   | ours | statement                                                                    |
|-----------------------|------|------------------------------------------------------------------------------|
| TestKnapsack.items    | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.cap      | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.value    | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.weight   | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.sublists | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.best     | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.packs    | -    | the test's own reference functions; ours are total and best of knapsack_demo |
| TestKnapsack.agrees   | -    | the test's own reference functions; ours are total and best of knapsack_demo |

| guard                                                                    | ours                      | how      |
|--------------------------------------------------------------------------|---------------------------|----------|
| #guard items.map (best ·.2) == [11, 11, 1, 10]                           | knapsack_demo/src/main.rt | asserted |
| #guard agrees prog.s                                                     | knapsack_demo/src/main.rt | asserted |
| #guard agrees prog.p                                                     | knapsack_demo/src/main.rt | asserted |
| #guard (((packs prog.s).getD []).filter (·.1 == 3)).length == 2          | knapsack_demo/src/main.rt | asserted |
| #guard ((packs prog.knap).getD []).map (·.1) == [0, 1, 2, 3]             | knapsack_demo/src/main.rt | asserted |
| #guard ((packs prog.knap).getD []).all ((packs prog.s).getD []).contains | knapsack_demo/src/main.rt | asserted |

## Rel.Lang.TestMss

| rel            | ours | statement                                                      |
|----------------|------|----------------------------------------------------------------|
| TestMss.mssL   | -    | the test's own reference functions; ours is direct of mss_demo |
| TestMss.arrays | -    | the test's own reference functions; ours is direct of mss_demo |
| TestMss.keyed  | -    | the test's own reference functions; ours is direct of mss_demo |
| TestMss.seteq  | -    | the test's own reference functions; ours is direct of mss_demo |

| guard                                                                                                                    | ours                 | how                                                                                         |
|--------------------------------------------------------------------------------------------------------------------------|----------------------|---------------------------------------------------------------------------------------------|
| #guard arrays.length == 40                                                                                               | mss_demo/src/main.rt | asserted; the 40 lists are read through smallMss and smallScan, each with its direct answer |
| #guard (prog.small.map fun t => seteq t.toList (keyed arrays)) == .ok true                                               | mss_demo/src/main.rt | asserted; the 40 lists are read through smallMss and smallScan, each with its direct answer |
| #guard [prog.smallMss, prog.smallScan].all fun r => (r.map fun t => seteq t.toList (keyed (arrays.map mssL))) == .ok tr… | mss_demo/src/main.rt | asserted; the 40 lists are read through smallMss and smallScan, each with its direct answer |
| #guard mssL [3,-4,2,-1,2] == 3 && mssL [-2,-1,-3] == 0                                                                   | -                    | checks the test's own reference function                                                    |
| #guard (arrays.filter fun xs => mssL xs < (xs.foldl (· + ·) 0)).isEmpty && (arrays.any fun xs => mssL xs > (xs.foldl (·… | -                    | checks the test's own reference function                                                    |
| #guard (prog.xMss.map Tab.toList) == .ok ([[3,1,4,1,5], [2,0,7], [], [3,-4,2,-1,2], [-2,-1,-3]].zipIdx.map fun (xs, i) … | mss_demo/src/main.rt | asserted; the 40 lists are read through smallMss and smallScan, each with its direct answer |

## Rel.Lang.TestWumpus

| rel                             | ours                      | statement                                                                         |
|---------------------------------|---------------------------|-----------------------------------------------------------------------------------|
| Rel.TestWumpus.breeze.noB'      | Lang.TestWumpus.noB'      | same                                                                              |
| Rel.TestWumpus.breeze.noPit'    | Lang.TestWumpus.noPit'    | same                                                                              |
| Rel.TestWumpus.breeze.cand'     | Lang.TestWumpus.cand'     | same                                                                              |
| Rel.TestWumpus.breeze.pit'      | Lang.TestWumpus.pit'      | same                                                                              |
| Rel.TestWumpus.breeze.given     | -                         | made by rel_compile from the words of the module; ours is compiled by its package |
| Rel.TestWumpus.stench.noS'      | Lang.TestWumpus.noS'      | same                                                                              |
| Rel.TestWumpus.stench.noW'      | Lang.TestWumpus.noW'      | same                                                                              |
| Rel.TestWumpus.stench.given     | -                         | made by rel_compile from the words of the module; ours is compiled by its package |
| Rel.TestWumpus.wmay.wmay'       | Lang.TestWumpus.wmay'     | same                                                                              |
| Rel.TestWumpus.wmay.wcand'      | Lang.TestWumpus.wcand'    | same                                                                              |
| Rel.TestWumpus.wmay.given       | -                         | made by rel_compile from the words of the module; ours is compiled by its package |
| Rel.TestWumpus.wumpus.wumpus'   | Lang.TestWumpus.wumpus'   | same                                                                              |
| Rel.TestWumpus.wumpus.noWumpus' | Lang.TestWumpus.noWumpus' | same                                                                              |
| Rel.TestWumpus.wumpus.given     | -                         | made by rel_compile from the words of the module; ours is compiled by its package |
| Rel.TestWumpus.safe.safe'       | Lang.TestWumpus.safe'     | same                                                                              |
| Rel.TestWumpus.safe.given       | -                         | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how      |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (given.noB'.map fun R => R.toList).toOption.any fun l => l.length == 11 && ([(0, 0, 0), (1, 0, 0), (2, 0, 0), (3… | wumpus_demo/src/main.rt | asserted |
| #guard (given.noPit'.map fun R => R.toList).toOption.any fun l => l.length == 28 && ([(0, 0, 0), (0, 1, 1), (0, 4, 4), … | wumpus_demo/src/main.rt | asserted |
| #guard (given.cand'.map fun R => R.toList).toOption.any fun l => l.length == 9 && ([(1, 4, 5), (1, 4, 8), (2, 4, 5), (2… | wumpus_demo/src/main.rt | asserted |
| #guard (given.pit'.map fun R => R.toList).toOption.any fun l => l.length == 3 && ([(3, 8, 8), (4, 8, 8), (5, 8, 8)] : L… | wumpus_demo/src/main.rt | asserted |
| #guard (given.noS'.map fun R => R.toList).toOption.any fun l => l.length == 13 && ([(0, 0, 0), (1, 0, 0), (1, 4, 4), (2… | wumpus_demo/src/main.rt | asserted |
| #guard (given.noW'.map fun R => R.toList).toOption.any fun l => l.length == 32 && ([(0, 0, 0), (0, 1, 1), (0, 4, 4), (1… | wumpus_demo/src/main.rt | asserted |
| #guard (given.wmay'.map fun R => R.toList.map fun (i, _, b) => (i, b)).toOption.any fun l => l.length == 56 && ([(0, 0)… | wumpus_demo/src/main.rt | asserted |
| #guard (given.wcand'.map fun R => R.toList.map fun (i, _, b) => (i, b)).toOption.any fun l => l.length == 38 && ([(0, 2… | wumpus_demo/src/main.rt | asserted |
| #guard (given.wumpus'.map fun R => R.toList).toOption.any fun l => l.length == 3 && ([(3, 2, 2), (4, 2, 2), (5, 2, 2)] … | wumpus_demo/src/main.rt | asserted |
| #guard (given.noWumpus'.map fun R => R.toList).toOption.any fun l => l.length == 58 && ([(0, 0, 0), (0, 1, 1), (0, 4, 4… | wumpus_demo/src/main.rt | asserted |
| #guard (given.safe'.map fun R => R.toList).toOption.any fun l => l.length == 25 && ([(0, 0, 0), (0, 1, 1), (0, 4, 4), (… | wumpus_demo/src/main.rt | asserted |
| #guard (prog.V.map fun R => R.toList).toOption.any fun l => l.length == 17 && ([(0, 0, 0), (1, 0, 0), (1, 4, 4), (2, 0,… | wumpus_demo/src/main.rt | asserted |
| #guard (prog.B.map fun R => R.toList).toOption.any fun l => l.length == 6 && ([(1, 4, 4), (2, 4, 4), (3, 4, 4), (4, 4, … | wumpus_demo/src/main.rt | asserted |
| #guard (prog.S.map fun R => R.toList).toOption.any fun l => l.length == 4 && ([(3, 1, 1), (4, 1, 1), (5, 1, 1), (5, 6, … | wumpus_demo/src/main.rt | asserted |
| #guard (prog.G.map fun R => R.toList).toOption.any fun l => l.length == 1 && ([(5, 6, 6)] : List (Int64 × Int64 × Int64… | wumpus_demo/src/main.rt | asserted |

## Rel.Lang.TexDen

| rel              | ours                           | statement                                                                                                        |
|------------------|--------------------------------|------------------------------------------------------------------------------------------------------------------|
| tex.H            | Lang.TexDen.Runs.H             | same                                                                                                             |
| tex.U            | Lang.TexDen.U                  | same                                                                                                             |
| tex.R            | Lang.TexDen.Decimals.R         | same                                                                                                             |
| tex.texH         | Lang.TexDen.texH               | same                                                                                                             |
| tex.texP1        | Lang.TexDen.texP1              | same                                                                                                             |
| tex.texα         | Lang.TexDen.texα               | same                                                                                                             |
| tex.RIff         | Lang.TexDen.Decimals.RIff      | same                                                                                                             |
| tex.texR         | Lang.TexDen.texR               | same                                                                                                             |
| tex.stepSimple   | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.texs         | Lang.TexDen.texs               | same                                                                                                             |
| tex.ltIff        | Lang.TexDen.Decimals.ltIff     | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.lensIff      | Lang.TexDen.States.lensIff     | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.digitIff     | Lang.TexDen.States.digitIff    | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.zeroIff      | Lang.TexDen.Decimals.zeroIff   | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.oneIff       | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.twoIff       | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.tenIff       | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.wIff         | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.thirteenIff  | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.subIff       | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.addIff       | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.mulIff       | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.stopIff      | Lang.TexDen.States.stopIff     | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.unstepK      | Lang.TexDen.States.unstepIff   | read off an equivalence with the step on integers, where rel has one direction on an i64 with its bounds         |
| tex.unstepTo     | Lang.TexDen.States.unstepIff   | read off an equivalence with the step on integers, where rel has one direction on an i64 with its bounds         |
| tex.TInl         | Lang.TexDen.Runs.TInl          | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.TInr         | Lang.TexDen.Runs.TInr          | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.Hlen         | Lang.TexDen.Shortest.HSound    | the bound on the length is one part                                                                              |
| tex.texr         | Lang.TexDen.texr               | same                                                                                                             |
| tex.texp         | Lang.TexDen.texp               | same                                                                                                             |
| tex.subTo        | -                              | reads a word at integers that i64 holds; ours reads the words by fits                                            |
| tex.widIff       | Lang.TexDen.States.widIff      | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.widBound     | Lang.TexDen.States.widIff      | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.widStep      | Lang.TexDen.States.widIff      | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.PTo          | Lang.TexDen.States.PIff        | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.PMk          | Lang.TexDen.States.PIff        | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.intervalTo   | Lang.TexDen.States.intervalIff | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.texU         | Lang.TexDen.texU               | same                                                                                                             |
| tex.texi         | Lang.TexDen.texi               | same                                                                                                             |
| tex.texHe        | Lang.TexDen.texHe              | same                                                                                                             |
| tex.ordIff       | -                              | a comparison of two numbers: ours is the test itself                                                             |
| tex.ltRIff       | Lang.TexDen.Decimals.ltIff     | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.shiftIff     | Lang.TexDen.Decimals.shiftIff  | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.valNil       | Lang.Laws.Prog.foldR_nil       | an instance: val is this fold                                                                                    |
| tex.valCons      | Lang.Laws.Prog.foldR_cons      | an instance: val is this fold                                                                                    |
| tex.valB         | Lang.TexDen.Decimals.valB      | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.valE         | Lang.TexDen.Decimals.valE      | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.inrIff       | Lang.TexDen.Decimals.inrIff    | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.HIff         | Lang.TexDen.Runs.H-runs        | the runs of T as an inductive type                                                                               |
| tex.widPow       | Lang.TexDen.States.widIff      | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.PBound       | Lang.TexDen.States.PIff        | read off an equivalence with the legal states on integers, where rel has one direction on an i64 with its bounds |
| tex.PStep        | Lang.TexDen.Shortest.PStep     | same                                                                                                             |
| tex.texP         | Lang.TexDen.texP               | same                                                                                                             |
| tex.DecIff       | Lang.TexDen.Decimals.DecIff    | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.HSound       | Lang.TexDen.Shortest.HSound    | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.HStop        | Lang.TexDen.Shortest.HStop     | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.HShort       | Lang.TexDen.Shortest.HShort    | on integers or the fractions of El Real; rel states it on an i64 with its bounds as hypotheses                   |
| tex.estIff       | Lang.Laws.Prog.member_iff      | the definition of est, read on the members, with 𝟙 joined to R, where rel has x = c                              |
| tex.valConsTo    | Lang.Laws.Prog.foldR_cons      | an instance of the step of the fold; rel also bounds the numerator, which is an integer in ours                  |
| tex.texFive      | -                              | no proof of ours uses it                                                                                         |
| tex.texT         | Lang.TexDen.texT               | same                                                                                                             |
| tex.texShortest  | Lang.TexDen.texShortest        | same                                                                                                             |
| tex.texLawsState | Lang.TexDen.texLawsState       | same                                                                                                             |

## Rel.Lang.TourDen

| rel                         | ours                                    | statement                                                                                               |
|-----------------------------|-----------------------------------------|---------------------------------------------------------------------------------------------------------|
| Bitonic.I                   | -                                       | a step of the proof of tourDom or of tourLaws; ours reads the step off the thinning law of ListThinning |
| Bitonic.wrapEl              | -                                       | true by computation, so a proof unfolds the operator                                                    |
| Bitonic.consEl              | Programs.Aop.A8_6_Tour.jconsEl          | same                                                                                                    |
| Bitonic.headEl              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.nextEl              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.replaceHeadEl       | Programs.Aop.A8_6_Tour.replaceHeadEl    | same                                                                                                    |
| Bitonic.head_cons           | -                                       | true by computation, so a proof unfolds the operator                                                    |
| Bitonic.next_cons           | -                                       | true by computation, so a proof unfolds the operator                                                    |
| Bitonic.head_replaceHead    | -                                       | no proof of ours uses it                                                                                |
| Bitonic.next_replaceHead    | -                                       | no proof of ours uses it                                                                                |
| Bitonic.startEl             | -                                       | ours stands in Programs.Aop.A8_6_Tour.startGraph                                                        |
| Bitonic.droplEl             | -                                       | no proof of ours uses it                                                                                |
| Bitonic.droprEl             | -                                       | no proof of ours uses it                                                                                |
| Bitonic.f₁                  | Programs.Aop.A8_6_Tour.f₁               | same                                                                                                    |
| Bitonic.f₂                  | Programs.Aop.A8_6_Tour.f₂               | same                                                                                                    |
| Bitonic.alphaGraph          | Lang.Laws.ListThinning.juncGraph        | at the graphs of wrap and cons                                                                          |
| Bitonic.replaceHeadGraph    | Programs.Aop.A8_6_Tour.replaceHeadGraph | same                                                                                                    |
| Bitonic.startGraph          | Programs.Aop.A8_6_Tour.startGraph       | same                                                                                                    |
| Bitonic.droplGraph          | -                                       | no proof of ours uses it                                                                                |
| Bitonic.droprGraph          | -                                       | no proof of ours uses it                                                                                |
| Bitonic.startDropl          | Programs.Aop.A8_6_Tour.startDropl       | same                                                                                                    |
| Bitonic.startDropr          | Programs.Aop.A8_6_Tour.startDropr       | same                                                                                                    |
| Bitonic.specGraph           | Programs.Aop.A8_6_Tour.specGraph        | with the two joins in place of the graphs of f₁ and f₂                                                  |
| Bitonic.outL                | -                                       | no proof of ours uses it                                                                                |
| Bitonic.inL                 | -                                       | no proof of ours uses it                                                                                |
| Bitonic.outcost             | -                                       | no proof of ours uses it                                                                                |
| Bitonic.incost              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.cost                | -                                       | no proof of ours uses it                                                                                |
| Bitonic.outcost_replaceHead | -                                       | no proof of ours uses it                                                                                |
| Bitonic.incost_replaceHead  | -                                       | no proof of ours uses it                                                                                |
| Bitonic.outcost_cons        | -                                       | true by computation, so a proof unfolds the operator                                                    |
| Bitonic.incost_cons         | -                                       | true by computation, so a proof unfolds the operator                                                    |
| Bitonic.cost_dropl          | -                                       | no proof of ours uses it                                                                                |
| Bitonic.cost_dropr          | -                                       | no proof of ours uses it                                                                                |
| Bitonic.R                   | -                                       | no proof of ours uses it                                                                                |
| Bitonic.Q                   | -                                       | no proof of ours uses it                                                                                |
| Bitonic.droplQ              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.droprQ              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.monoL               | -                                       | no proof of ours uses it                                                                                |
| Bitonic.monoR               | -                                       | no proof of ours uses it                                                                                |
| Bitonic.qRefl               | -                                       | no proof of ours uses it                                                                                |
| Bitonic.qTrans              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.qR                  | -                                       | no proof of ours uses it                                                                                |
| Bitonic.rTrans              | -                                       | no proof of ours uses it                                                                                |
| Bitonic.tourThin            | -                                       | a step of the proof of tourDom or of tourLaws; ours reads the step off the thinning law of ListThinning |
| Bitonic.toursL              | -                                       | a step of the proof of tourDom or of tourLaws; ours reads the step off the thinning law of ListThinning |
| Bitonic.tourDom             | Programs.Aop.A8_6_Tour.tourLaws         | one part of it                                                                                          |
| Bitonic.tourE               | -                                       | a step of the proof of tourDom or of tourLaws; ours reads the step off the thinning law of ListThinning |
| Bitonic.tourBody            | -                                       | a step of the proof of tourDom or of tourLaws; ours reads the step off the thinning law of ListThinning |

## Rel.Programs.AllBy

| rel           | ours                   | statement                                                                         |
|---------------|------------------------|-----------------------------------------------------------------------------------|
| allBy.K       | Programs.AllBy.K       | same                                                                              |
| allBy.K.U     | Programs.AllBy.K-U     | same                                                                              |
| allBy.K.A     | -                      | a value of a type of names; ours are the numbers 0, 1, 2                          |
| allBy.K.B     | -                      | a value of a type of names; ours are the numbers 0, 1, 2                          |
| allBy.K.C     | -                      | a value of a type of names; ours are the numbers 0, 1, 2                          |
| allBy.N       | Programs.AllBy.N       | same                                                                              |
| allBy.N.U     | -                      | no proof of ours uses it                                                          |
| allBy.f       | Programs.AllBy.f       | same                                                                              |
| allBy.P       | Programs.AllBy.P       | same                                                                              |
| allBy.out     | Programs.AllBy.out     | same                                                                              |
| allBy.outDiv  | Programs.AllBy.outDiv  | same                                                                              |
| allBy.pCorefl | Programs.AllBy.pCorefl | same                                                                              |
| allBy.divLaw  | Programs.AllBy.divLaw  | same                                                                              |
| allBy.prog    | -                      | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                     | ours                    | how      |
|---------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard match prog.out with \| .ok t => let e : List (K.El × K.El) := [(K.A, K.A), (K.B, K.B)] t.toList.all e.contains &&… | sudoku_demo/src/main.rt | asserted |
| #guard match prog.outDiv with \| .ok t => let e : List (K.El × K.El) := [(K.A, K.A), (K.B, K.B)] t.toList.all e.contains… | sudoku_demo/src/main.rt | asserted |

## Rel.Programs.AnyPull

| rel             | ours                     | statement                                                                         |
|-----------------|--------------------------|-----------------------------------------------------------------------------------|
| anyPull.K       | Programs.AnyPull.K       | same                                                                              |
| anyPull.K.U     | -                        | no proof of ours uses it                                                          |
| anyPull.K.A     | -                        | a value of a type of names; ours are the numbers 0, 1, 2                          |
| anyPull.K.B     | -                        | a value of a type of names; ours are the numbers 0, 1, 2                          |
| anyPull.K.C     | -                        | a value of a type of names; ours are the numbers 0, 1, 2                          |
| anyPull.N       | Programs.AnyPull.N       | same                                                                              |
| anyPull.N.U     | -                        | no proof of ours uses it                                                          |
| anyPull.c       | Programs.AnyPull.c       | same                                                                              |
| anyPull.Q       | Programs.AnyPull.Q       | same                                                                              |
| anyPull.out     | Programs.AnyPull.out     | same                                                                              |
| anyPull.outRan  | Programs.AnyPull.outRan  | same                                                                              |
| anyPull.qCorefl | Programs.AnyPull.qCorefl | same                                                                              |
| anyPull.ranLaw  | Programs.AnyPull.ranLaw  | same                                                                              |
| anyPull.prog    | -                        | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                     | ours                    | how      |
|---------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard match prog.out with \| .ok t => let e : List (K.El × K.El) := [(K.A, K.A), (K.C, K.C)] t.toList.all e.contains &&… | sudoku_demo/src/main.rt | asserted |
| #guard match prog.outRan with \| .ok t => let e : List (K.El × K.El) := [(K.A, K.A), (K.C, K.C)] t.toList.all e.contains… | sudoku_demo/src/main.rt | asserted |

## Rel.Programs.Aop.A10_2_Detab

| rel                    | ours                                        | statement                                                                              |
|------------------------|---------------------------------------------|----------------------------------------------------------------------------------------|
| Aop.expandV            | Programs.Aop.A10_2_Detab.expandV            | same                                                                                   |
| Aop.colLeTbcCol        | Programs.Aop.A10_2_Detab.colLeTbcCol        | same                                                                                   |
| Aop.tbcColSnd          | Programs.Aop.A10_2_Detab.tbcColSnd          | same                                                                                   |
| Aop.tbcCol             | Programs.Aop.A10_2_Detab.tbcCol             | same                                                                                   |
| Aop.tbcSnoc            | Programs.Aop.A10_2_Detab.tbcSnoc            | same                                                                                   |
| Aop.detabV             | Programs.Aop.A10_2_Detab.detabV             | same                                                                                   |
| Aop.sumMapProd         | Programs.Aop.A10_2_Detab.sumMapProd         | same                                                                                   |
| Aop.entabMono          | Programs.Aop.A10_2_Detab.entabMono          | same                                                                                   |
| Aop.entabThinCondition | Programs.Aop.A10_2_Detab.entabThinCondition | same                                                                                   |
| Aop.entabLaws          | Programs.Aop.A10_2_Detab.entabLaws          | asks Decided C and Decided (Λ (detab °) ≫ est R), which holds of every relation in rel |

## Rel.Programs.Aop.A10_3_Tardy

| rel                       | ours                                     | statement                                                                            |
|---------------------------|------------------------------------------|--------------------------------------------------------------------------------------|
| Aop.Tardy.bagifyCata      | Programs.Aop.A10_3_Tardy.bagifyCata      | same                                                                                 |
| Aop.Tardy.insertAny       | Programs.Aop.A10_3_Tardy.insertAny       | same                                                                                 |
| Aop.Tardy.bagifyRecipCata | Programs.Aop.A10_3_Tardy.bagifyRecipCata | same                                                                                 |
| Aop.Tardy.tardyFix        | Programs.Aop.A10_3_Tardy.tardyFix        | same                                                                                 |
| Aop.Tardy.kStep           | Programs.Aop.A10_3_Tardy.kStep           | same                                                                                 |
| Aop.Tardy.kMono           | Programs.Aop.A10_3_Tardy.kMono           | same                                                                                 |
| Aop.Tardy.costAlgK        | Programs.Aop.A10_3_Tardy.costAlgK        | same                                                                                 |
| Aop.Tardy.R               | Programs.Aop.A10_3_Tardy.R               | same                                                                                 |
| Aop.Tardy.tardyMono       | Programs.Aop.A10_3_Tardy.tardyMono       | same                                                                                 |
| Aop.Tardy.g               | Programs.Aop.A10_3_Tardy.g               | same                                                                                 |
| Aop.Tardy.m               | Programs.Aop.A10_3_Tardy.m               | same                                                                                 |
| Aop.Tardy.costAlgBmax     | Programs.Aop.A10_3_Tardy.costAlgBmax     | same                                                                                 |
| Aop.Tardy.bagifyRecipLe   | Programs.Aop.A10_3_Tardy.bagifyRecipLe   | same                                                                                 |
| Aop.Tardy.tardyTail       | Programs.Aop.A10_3_Tardy.tardyTail       | same                                                                                 |
| Aop.Tardy.bagifyRecipAlg  | Programs.Aop.A10_3_Tardy.bagifyRecipAlg  | same                                                                                 |
| Aop.Tardy.tardyModular    | Programs.Aop.A10_3_Tardy.tardyModular    | same                                                                                 |
| Aop.Tardy.qChoice         | Programs.Aop.A10_3_Tardy.qChoice         | same                                                                                 |
| Aop.Tardy.tardyGreedy     | Programs.Aop.A10_3_Tardy.tardyGreedy     | same                                                                                 |
| Aop.Tardy.rRefl           | Programs.Aop.A10_3_Tardy.rRefl           | same                                                                                 |
| Aop.Tardy.rTrans          | Programs.Aop.A10_3_Tardy.rTrans          | same                                                                                 |
| Aop.Tardy.nilSnocSimple   | Programs.Aop.A10_3_Tardy.nilSnocSimple   | same                                                                                 |
| Aop.Tardy.tardyLaws       | Programs.Aop.A10_3_Tardy.tardyLaws       | asks Decided (Λ (bagify °) ≫ est of the order), which holds of every relation in rel |
| Aop.Tardy.tardyLawsLong   | Programs.Aop.A10_3_Tardy.tardyLawsLong   | asks Decided (Λ (bagify °) ≫ est of the order), which holds of every relation in rel |

## Rel.Programs.Aop.A10_4_Tex

| rel                    | ours                                      | statement                                                                      |
|------------------------|-------------------------------------------|--------------------------------------------------------------------------------|
| Aop.texFusionCondition | Programs.Aop.A10_4_Tex.texFusionCondition | same                                                                           |
| Aop.texGreedy          | Programs.Aop.A10_4_Tex.texGreedy          | same                                                                           |
| Aop.texLaws            | Programs.Aop.A10_4_Tex.texLaws            | asks Decided C and Decided (Λ H ≫ est R), which holds of every relation in rel |

## Rel.Programs.Aop.A1_7_Pointfree

| rel                 | ours                                        | statement |
|---------------------|---------------------------------------------|-----------|
| Aop.conditionalComp | Programs.Aop.A1_7_Pointfree.conditionalComp | same      |
| Aop.pairConditional | Programs.Aop.A1_7_Pointfree.pairConditional | same      |

## Rel.Programs.Aop.A2_6

| rel             | ours                          | statement                                                    |
|-----------------|-------------------------------|--------------------------------------------------------------|
| Aop.zer         | Programs.Aop.A2_6.zer         | not compiled: ℕ is `fix (1 + X)`, which has no machine value |
| Aop.suc         | Programs.Aop.A2_6.suc         | not compiled: ℕ is `fix (1 + X)`, which has no machine value |
| Aop.addN        | Programs.Aop.A2_6.addN        | not compiled: ℕ is `fix (1 + X)`, which has no machine value |
| Aop.not         | Programs.Aop.A2_6.not         | same                                                         |
| Aop.tt          | Programs.Aop.A2_6.tt          | same                                                         |
| Aop.even        | Programs.Aop.A2_6.even        | not compiled: ℕ is `fix (1 + X)`, which has no machine value |
| Aop.geq         | Programs.Aop.A2_6.geq         | not compiled: ℕ is `fix (1 + X)`, which has no machine value |
| Aop.addZer      | -                             | no proof of ours uses it                                     |
| Aop.addSuc      | -                             | no proof of ours uses it                                     |
| Aop.evenZer     | -                             | no proof of ours uses it                                     |
| Aop.evenSuc     | -                             | no proof of ours uses it                                     |
| Aop.geqZer      | -                             | no proof of ours uses it                                     |
| Aop.geqSuc      | -                             | no proof of ours uses it                                     |
| Aop.natFoldSpec | Programs.Aop.A2_6.natFoldSpec | same                                                         |

## Rel.Programs.Aop.A4_1

| rel             | ours                          | statement |
|-----------------|-------------------------------|-----------|
| Aop.compInterLe | Programs.Aop.A4_1.compInterLe | same      |

## Rel.Programs.Aop.A4_2

| rel                        | ours                                   | statement                |
|----------------------------|----------------------------------------|--------------------------|
| Aop.recipLeOfCompId        | Programs.Aop.A4_2.recipLeOfCompId      | same                     |
| Aop.recipOfCompId          | Programs.Aop.A4_2.recipOfCompId        | same                     |
| Aop.idLeDomOfCompId        | Programs.Aop.A4_2.idLeDomOfCompId      | same                     |
| Aop.entireOfCompId         | Programs.Aop.A4_2.entireOfCompId       | same                     |
| Aop.simpleDistInterRecipGe | -                                      | no proof of ours uses it |
| Aop.simpleDistInterRecip   | Programs.Aop.A4_2.simpleDistInterRecip | same                     |

## Rel.Programs.Aop.A4_4

| rel                 | ours                           | statement                |
|---------------------|--------------------------------|--------------------------|
| Aop.mapCompDivLe    | Programs.Aop.A4_4.mapCompDivLe | same                     |
| Aop.mapCompDivGe    | Programs.Aop.A4_4.mapCompDivGe | same                     |
| Aop.mapCompDiv      | -                              | no proof of ours uses it |
| Aop.divCompRecipMap | -                              | no proof of ours uses it |

## Rel.Programs.Aop.A5_1

| rel                | ours                             | statement                |
|--------------------|----------------------------------|--------------------------|
| Aop.mapIsMapEntire | Core.RelatorCat.Basic.map_entire | at the list relator      |
| Aop.mapIsMapSimple | Programs.Aop.A5_1.mapIsMapSimple | same                     |
| Aop.mapDom         | -                                | no proof of ours uses it |

## Rel.Programs.Aop.A5_2

| rel             | ours                                                  | statement                    |
|-----------------|-------------------------------------------------------|------------------------------|
| Aop.pairOutlLe  | Programs.Aop.A5_2.pairOutlLe                          | same                         |
| Aop.pairOutrLe  | Programs.Aop.A5_2.pairOutrLe                          | same                         |
| Aop.pairProdMap | Programs.Aop.A5_2.pairProdMap                         | same                         |
| Aop.mapCompPair | Core.Allegory.Product.OrderTop.First.simple_comp_pair | at the products of relations |

## Rel.Programs.Aop.A5_3

| rel                  | ours                            | statement                |
|----------------------|---------------------------------|--------------------------|
| Aop.juncRecipJunc    | Programs.Aop.A5_3.juncRecipJunc | same                     |
| Aop.juncEqLamJuncEps | -                               | no proof of ours uses it |
| Aop.u1JuncLamEps     | -                               | no proof of ours uses it |
| Aop.u2JuncLamEps     | -                               | no proof of ours uses it |

## Rel.Programs.Aop.A5_5

| rel            | ours                         | statement |
|----------------|------------------------------|-----------|
| Aop.foldCancel | Programs.Aop.A5_5.foldCancel | same      |

## Rel.Programs.Aop.A5_5_Leaf

| rel             | ours | statement                |
|-----------------|------|--------------------------|
| Aop.pairFoldHom | -    | no proof of ours uses it |

## Rel.Programs.Aop.A5_5_TypeFunctor

| rel              | ours                                       | statement |
|------------------|--------------------------------------------|-----------|
| Aop.alphaNatSnoc | Programs.Aop.A5_5_TypeFunctor.alphaNatSnoc | same      |

## Rel.Programs.Aop.A5_6_ListCombinators

| rel                 | ours                                              | statement                |
|---------------------|---------------------------------------------------|--------------------------|
| Aop.prodNiProjSlide | Programs.Aop.A5_6_ListCombinators.prodNiProjSlide | same                     |
| Aop.botSimple       | -                                                 | no proof of ours uses it |
| Aop.nilSimple       | Lang.PreludeLaws.nilSimple                        | same                     |
| Aop.nilEntire       | Lang.PreludeLaws.nilEntire                        | same                     |
| Aop.subseqAlgLam    | Programs.Aop.A5_6_ListCombinators.subseqAlgLam    | same                     |
| Aop.cupDef          | Programs.Aop.A5_6_ListCombinators.cupDef          | same                     |
| Aop.lamProdNiProj   | Programs.Aop.A5_6_ListCombinators.lamProdNiProj   | same                     |

## Rel.Programs.Aop.A5_6_Perm

| rel                       | ours                                    | statement                |
|---------------------------|-----------------------------------------|--------------------------|
| Aop.Perm.assocl           | Programs.Aop.A5_6_Perm.assocl           | same                     |
| Aop.Perm.assocr           | Programs.Aop.A5_6_Perm.assocr           | same                     |
| Aop.Perm.swap             | Programs.Aop.A5_6_Perm.swap             | same                     |
| Aop.Perm.exch             | Programs.Aop.A5_6_Perm.exch             | same                     |
| Aop.Perm.insertAny        | Programs.Aop.A5_6_Perm.insertAny        | same                     |
| Aop.Perm.assoclSwapAssocr | Programs.Aop.A5_6_Perm.assoclSwapAssocr | same                     |
| Aop.Perm.bconsExch        | -                                       | no proof of ours uses it |
| Aop.Perm.consBcons        | Programs.Aop.A5_6_Perm.consBcons        | same                     |
| Aop.Perm.bagifyCons       | Programs.Aop.A5_6_Perm.bagifyCons       | same                     |
| Aop.Perm.permCons         | Programs.Aop.A5_6_Perm.permCons         | same                     |
| Aop.Perm.swapNat          | -                                       | no proof of ours uses it |
| Aop.Perm.exchCons         | -                                       | no proof of ours uses it |
| Aop.Perm.bconsBagifyRecip | Programs.Aop.A5_6_Perm.bconsBagifyRecip | same                     |
| Aop.Perm.permCata         | -                                       | no proof of ours uses it |

## Rel.Programs.Aop.A5_7

| rel             | ours                          | statement |
|-----------------|-------------------------------|-----------|
| Aop.compSlides  | Programs.Aop.A5_7.compSlides  | same      |
| Aop.unionSlides | Programs.Aop.A5_7.unionSlides | same      |

## Rel.Programs.Aop.A5_7_ListBeads

| rel                  | ours                                         | statement |
|----------------------|----------------------------------------------|-----------|
| Aop.prefixLaxNatural | Programs.Aop.A5_7_ListBeads.prefixLaxNatural | same      |

## Rel.Programs.Aop.A6_1_RelSet

| rel            | ours | statement                |
|----------------|------|--------------------------|
| Aop.rprodIdSnd | -    | no proof of ours uses it |

## Rel.Programs.Aop.A6_5

| rel              | ours                           | statement |
|------------------|--------------------------------|-----------|
| Aop.divDivCompLe | Programs.Aop.A6_5.divDivCompLe | same      |

## Rel.Programs.Aop.A6_6b_SortConcrete

| rel               | ours                                          | statement |
|-------------------|-----------------------------------------------|-----------|
| Aop.selectProviso | Programs.Aop.A6_6b_SortConcrete.selectProviso | same      |
| Aop.sortRec       | Programs.Aop.A6_6b_SortConcrete.sortRec       | same      |

## Rel.Programs.Aop.A6_6c_ISort

| rel               | ours                                   | statement |
|-------------------|----------------------------------------|-----------|
| Aop.addAny        | Programs.Aop.A6_6c_ISort.addAny        | same      |
| Aop.insertionSort | Programs.Aop.A6_6c_ISort.insertionSort | same      |

## Rel.Programs.Aop.A6_7

| rel                    | ours                                 | statement                                                       |
|------------------------|--------------------------------------|-----------------------------------------------------------------|
| Aop.preorderPrefixed   | -                                    | no proof of ours uses it                                        |
| Aop.compStarBodyLe     | -                                    | no proof of ours uses it                                        |
| Aop.starLeOfPreorder   | -                                    | no proof of ours uses it                                        |
| Aop.starSimulationStep | Programs.Aop.A6_7.starSimulationStep | same                                                            |
| Aop.starSimulation     | Programs.Aop.A6_7.starSimulation     | asks Decided (star C ≫ B), which holds of every relation in rel |

## Rel.Programs.Aop.A7_1

| rel                     | ours                                  | statement                                                  |
|-------------------------|---------------------------------------|------------------------------------------------------------|
| Aop.lamCompLb           | Programs.Aop.A7_1.lamCompLb           | same                                                       |
| Aop.singletonMapCompLb  | Programs.Aop.A7_1.singletonMapCompLb  | same                                                       |
| Aop.memLeftDivEq        | -                                     | no proof of ours uses it                                   |
| Aop.estLdiv             | -                                     | no proof of ours uses it                                   |
| Aop.estLb               | Programs.Aop.A7_1.estLb               | same                                                       |
| Aop.lamCompEst          | Lang.Laws.Prog.lamEst                 | same                                                       |
| Aop.estMap              | Programs.Aop.A7_1.estMap              | asks Decided (dom S), which holds of every relation in rel |
| Aop.lamEstEntire        | Programs.Aop.A7_1.lamEstEntire        | same                                                       |
| Aop.estUnion            | Programs.Aop.A7_1.estUnion            | same                                                       |
| Aop.singletonMapCompEst | Programs.Aop.A7_1.singletonMapCompEst | same                                                       |
| Aop.bigUnionCompLb      | Programs.Aop.A7_1.bigUnionCompLb      | same                                                       |

## Rel.Programs.Aop.A7_2

| rel                          | ours                                       | statement |
|------------------------------|--------------------------------------------|-----------|
| Aop.fmapEstCompLeFmapEpsComp | Programs.Aop.A7_2.fmapEstCompLeFmapEpsComp | same      |

## Rel.Programs.Aop.A7_3_Party

| rel                  | ours                                     | statement                                                          |
|----------------------|------------------------------------------|--------------------------------------------------------------------|
| Aop.chooseRMonotonic | Programs.Aop.A7_3_Party.chooseRMonotonic | same                                                               |
| Aop.branchMonotonic  | Programs.Aop.A7_3_Party.branchMonotonic  | same                                                               |
| Aop.excludeMonotonic | Programs.Aop.A7_3_Party.excludeMonotonic | same                                                               |
| Aop.partyMono        | Programs.Aop.A7_3_Party.partyMono        | for any relation h in place of cons                                |
| Aop.partySet         | Programs.PartyCalc.Met.partySet          | asks Decided B, which holds of every relation in rel               |
| Aop.cMax             | Programs.Aop.A7_3_Party.cMax             | asks Decided B and Decided r, which holds of every relation in rel |
| Aop.gfoldBest        | Programs.Aop.A7_3_Party.gfoldBest        | asks Decided B and Decided r, which holds of every relation in rel |
| Aop.guestsBest       | Programs.Aop.A7_3_Party.guestsBest       | asks Decided B and Decided r, which holds of every relation in rel |

## Rel.Programs.Aop.A7_5_Van

| rel           | ours                            | statement |
|---------------|---------------------------------|-----------|
| Aop.new       | Programs.Aop.A7_5_Van.new       | same      |
| Aop.newEqCons | Programs.Aop.A7_5_Van.newEqCons | same      |
| Aop.consMonoR | Programs.Aop.A7_5_Van.consMonoR | same      |
| Aop.van714    | Programs.Aop.A7_5_Van.van714    | same      |
| Aop.H         | Programs.Aop.A7_5_Van.H         | same      |
| Aop.van718    | Programs.Aop.A7_5_Van.van718    | same      |
| Aop.old       | Programs.Aop.A7_5_Van.old       | same      |
| Aop.oldHead   | Programs.Aop.A7_5_Van.oldHead   | same      |
| Aop.oldLen    | Programs.Aop.A7_5_Van.oldLen    | same      |
| Aop.oldR      | Programs.Aop.A7_5_Van.oldR      | same      |

## Rel.Programs.Aop.A7_7_Filter

| rel            | ours                                | statement                                                         |
|----------------|-------------------------------------|-------------------------------------------------------------------|
| Aop.filterMono | Programs.Aop.A7_7_Filter.filterMono | same                                                              |
| Aop.filterStep | Programs.Aop.A7_7_Filter.filterStep | asks Decided (dom (π₂ ≫ p)), which holds of every relation in rel |

## Rel.Programs.Aop.A7_7_MSS

| rel                | ours                                 | statement                                                  |
|--------------------|--------------------------------------|------------------------------------------------------------|
| Aop.mssMono        | Programs.Aop.A7_7_MSS.mssMono        | same                                                       |
| Aop.mssStep        | Programs.Aop.A7_7_MSS.mssStep        | asks Decided (dom e), which holds of every relation in rel |
| Aop.prefAlgCompSum | Programs.Aop.A7_7_MSS.prefAlgCompSum | same                                                       |

## Rel.Programs.Aop.A7_7_TakeWhile

| rel                   | ours                                          | statement                                                         |
|-----------------------|-----------------------------------------------|-------------------------------------------------------------------|
| Aop.takewhileMonoCons | Programs.Aop.A7_7_TakeWhile.takewhileMonoCons | same                                                              |
| Aop.takewhileMono     | Programs.Aop.A7_7_TakeWhile.takewhileMono     | same                                                              |
| Aop.takewhileStep     | Programs.Aop.A7_7_TakeWhile.takewhileStep     | asks Decided (dom (π₁ ≫ p)), which holds of every relation in rel |

## Rel.Programs.Aop.A8_1

| rel      | ours | statement                |
|----------|------|--------------------------|
| Aop.thin | -    | no proof of ours uses it |

## Rel.Programs.Aop.A8_2_Exec

| rel               | ours                                 | statement |
|-------------------|--------------------------------------|-----------|
| Aop.lplusEpsFold  | Programs.Aop.A8_2_Exec.lplusEpsFold  | same      |
| Aop.lplusEpsDom   | Programs.Aop.A8_2_Exec.lplusEpsDom   | same      |
| Aop.thinningPaths | Programs.Aop.A8_2_Exec.thinningPaths | same      |

## Rel.Programs.Aop.A8_3

| rel                 | ours                              | statement |
|---------------------|-----------------------------------|-----------|
| Aop.sortCompMinLLe  | Programs.Aop.A8_3.sortCompMinLLe  | same      |
| Aop.sortCompThinLLe | Programs.Aop.A8_3.sortCompThinLLe | same      |

## Rel.Programs.Aop.A8_4_Knapsack

| rel              | ours                                    | statement |
|------------------|-----------------------------------------|-----------|
| Aop.knapMonoDrop | Programs.Aop.A8_4_Knapsack.knapMonoDrop | same      |
| Aop.knapSpec     | Programs.Aop.A8_4_Knapsack.knapSpec     | same      |
| Aop.knapLaws     | Programs.Aop.A8_4_Knapsack.knapLaws     | same      |
| Aop.knapRefines  | Programs.Aop.A8_4_Knapsack.knapRefines  | same      |

## Rel.Programs.Aop.A8_5_Paragraph

| rel          | ours                                 | statement                                                   |
|--------------|--------------------------------------|-------------------------------------------------------------|
| Aop.paraLaws | Programs.Aop.A8_5_Paragraph.paraLaws | asks Decided (dom ok), which holds of every relation in rel |

## Rel.Programs.Aop.A8_6_Tour

| rel          | ours                            | statement |
|--------------|---------------------------------|-----------|
| Aop.tourLaws | Programs.Aop.A8_6_Tour.tourLaws | same      |

## Rel.Programs.Aop.A9_3_Bracket

| rel           | ours                                | statement |
|---------------|-------------------------------------|-----------|
| Aop.g         | Programs.Aop.A9_3_Bracket.g         | same      |
| Aop.gFnInl    | Programs.Aop.A9_3_Bracket.gFnInl    | same      |
| Aop.mctGMono  | Programs.Aop.A9_3_Bracket.mctGMono  | same      |
| Aop.rowRec    | Programs.Aop.A9_3_Bracket.rowRec    | same      |
| Aop.flatten   | Programs.Aop.A9_3_Bracket.flatten   | same      |
| Aop.costSize  | Programs.Aop.A9_3_Bracket.costSize  | same      |
| Aop.flattenSz | Programs.Aop.A9_3_Bracket.flattenSz | same      |
| Aop.costFlat  | Programs.Aop.A9_3_Bracket.costFlat  | same      |
| Aop.mctCost   | Programs.Aop.A9_3_Bracket.mctCost   | same      |

## Rel.Programs.Aop.A9_4_Code

| rel               | ours | statement                |
|-------------------|------|--------------------------|
| Aop.codeThinStep2 | -    | no proof of ours uses it |
| Aop.codeThinStep4 | -    | no proof of ours uses it |

## Rel.Programs.Aop.S2_10

| rel                      | ours                                    | statement                |
|--------------------------|-----------------------------------------|--------------------------|
| Aop.entireComp           | Programs.Aop.S2_10.entireComp           | same                     |
| Aop.entireOfCompEntire   | -                                       | no proof of ours uses it |
| Aop.simpleComp           | Programs.Aop.S2_10.simpleComp           | same                     |
| Aop.eqOfLeEntireSimpleGe | Programs.Aop.S2_10.eqOfLeEntireSimpleGe | same                     |
| Aop.eqOfLeEntireSimple   | Programs.Aop.S2_10.eqOfLeEntireSimple   | same                     |

## Rel.Programs.Aop.S2_20

| rel                | ours                              | statement                |
|--------------------|-----------------------------------|--------------------------|
| Aop.recipUnion     | -                                 | no proof of ours uses it |
| Aop.recipUnionEqId | Programs.Aop.S2_20.recipUnionEqId | same                     |

## Rel.Programs.Aop.S2_30

| rel                 | ours                            | statement                |
|---------------------|---------------------------------|--------------------------|
| Aop.oneLeDivSelf    | Programs.Aop.S2_30.oneLeDivSelf | same                     |
| Aop.divComp         | Programs.Aop.S2_30.divComp      | same                     |
| Aop.divSelfComp     | -                               | no proof of ours uses it |
| Aop.divSelfCompSelf | -                               | no proof of ours uses it |

## Rel.Programs.Bitonic

| rel                 | ours                         | statement |
|---------------------|------------------------------|-----------|
| Bitonic.Journey     | Programs.Bitonic.Journey     | same      |
| Bitonic.Tour        | Programs.Bitonic.Tour        | same      |
| Bitonic.wrap        | Programs.Bitonic.wrap        | same      |
| Bitonic.jcons       | Programs.Bitonic.jcons       | same      |
| Bitonic.α           | Programs.Bitonic.α           | same      |
| Bitonic.replaceHead | Programs.Bitonic.replaceHead | same      |
| Bitonic.start       | Programs.Bitonic.start       | same      |
| Bitonic.dropl       | Programs.Bitonic.dropl       | same      |
| Bitonic.dropr       | Programs.Bitonic.dropr       | same      |
| Bitonic.spec        | Programs.Bitonic.spec        | same      |
| Bitonic.step        | Programs.Bitonic.step        | same      |
| Bitonic.tour        | Programs.Bitonic.tour        | same      |

## Rel.Programs.Blocks

| rel          | ours                 | statement                                                                                                    |
|--------------|----------------------|--------------------------------------------------------------------------------------------------------------|
| blocks.X     | Programs.Blocks.X    | same                                                                                                         |
| blocks.X.U   | Programs.Blocks.X-U  | same                                                                                                         |
| blocks.N     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.N.U   | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.St    | Programs.Blocks.St   | same                                                                                                         |
| blocks.S₀    | Programs.Blocks.S₀   | same                                                                                                         |
| blocks.G     | Programs.Blocks.G    | same                                                                                                         |
| blocks.R     | Programs.Blocks.R    | same                                                                                                         |
| blocks.M     | Programs.Blocks.M    | same                                                                                                         |
| blocks.S'    | Programs.Blocks.S'   | same                                                                                                         |
| blocks.h     | Programs.Blocks.h    | same                                                                                                         |
| blocks.mem   | Programs.Blocks.mem  | same                                                                                                         |
| blocks.c     | Programs.Blocks.c    | same                                                                                                         |
| blocks.lead  | Programs.Blocks.lead | same                                                                                                         |
| blocks.t     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.s₀    | Programs.Blocks.s₀   | the state itself, where rel has the test for it                                                              |
| blocks.r     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.steps | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.Q     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.H     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.C     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.W     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.δ     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.K     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.prec  | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.σ     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.nx    | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.Z     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.ζ     | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |
| blocks.plan  | -                    | rel's way to a plan; the specification says a shortest list of moves, and the program searches breadth-first |

## Rel.Programs.Blocks.Compile

| rel         | ours | statement                                                                         |
|-------------|------|-----------------------------------------------------------------------------------|
| blocks.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                      | ours                    | how      |
|--------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (prog.plan.map Tab.toList).toOption == some [(0, (2, 2)), (1, (1, 2)), (2, (0, 1))] | blocks_demo/src/main.rt | asserted |
| #guard (prog.Q.map Tab.toList).toOption.map List.length == some 13                         | blocks_demo/src/main.rt | asserted |

## Rel.Programs.CSP

| rel     | ours             | statement |
|---------|------------------|-----------|
| csp.AC3 | Programs.CSP.AC3 | same      |

## Rel.Programs.CSP.Compile

| rel      | ours | statement                                                                         |
|----------|------|-----------------------------------------------------------------------------------|
| csp.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

## Rel.Programs.Chess

| rel        | ours                | statement                                                                         |
|------------|---------------------|-----------------------------------------------------------------------------------|
| chess.Sq   | Programs.Chess.Sq   | same                                                                              |
| chess.Sq.U | Programs.Chess.Sq-U | same                                                                              |
| chess.Pc   | Programs.Chess.Pc   | same                                                                              |
| chess.Pc.U | -                   | no program or proof of ours reads this order; it is that of long                  |
| chess.Bd   | Programs.Chess.Bd   | same                                                                              |
| chess.on   | Programs.Chess.on   | same                                                                              |
| chess.h    | Programs.Chess.h    | same                                                                              |
| chess.rt   | Programs.Chess.rt   | same                                                                              |
| chess.lf   | Programs.Chess.lf   | same                                                                              |
| chess.up   | Programs.Chess.up   | same                                                                              |
| chess.dn   | Programs.Chess.dn   | same                                                                              |
| chess.ur   | Programs.Chess.ur   | same                                                                              |
| chess.ul   | Programs.Chess.ul   | same                                                                              |
| chess.dr   | Programs.Chess.dr   | same                                                                              |
| chess.dl   | Programs.Chess.dl   | same                                                                              |
| chess.K    | Programs.Chess.K    | same                                                                              |
| chess.N    | Programs.Chess.N    | same                                                                              |
| chess.X₀   | Programs.Chess.X₀   | same                                                                              |
| chess.X₁   | Programs.Chess.X₁   | same                                                                              |
| chess.S₀   | Programs.Chess.S₀   | same                                                                              |
| chess.S₁   | Programs.Chess.S₁   | same                                                                              |
| chess.e    | Programs.Chess.e    | same                                                                              |
| chess.k    | Programs.Chess.k    | same                                                                              |
| chess.f    | Programs.Chess.f    | same                                                                              |
| chess.r    | Programs.Chess.r    | same                                                                              |
| chess.ρ    | Programs.Chess.ρ    | same                                                                              |
| chess.p    | Programs.Chess.p    | same                                                                              |
| chess.q    | Programs.Chess.q    | same                                                                              |
| chess.sw   | Programs.Chess.sw   | same                                                                              |
| chess.dw   | Programs.Chess.dw   | same                                                                              |
| chess.W    | Programs.Chess.W    | same                                                                              |
| chess.B    | Programs.Chess.B    | same                                                                              |
| chess.Pin  | Programs.Chess.Pin  | same                                                                              |
| chess.M    | Programs.Chess.M    | same                                                                              |
| chess.a    | Programs.Chess.a    | same                                                                              |
| chess.i    | Programs.Chess.i    | same                                                                              |
| chess.mem  | Programs.Chess.mem  | same                                                                              |
| chess.b    | Programs.Chess.b    | same                                                                              |
| chess.kb   | Programs.Chess.kb   | same                                                                              |
| chess.fb   | Programs.Chess.fb   | same                                                                              |
| chess.Bb   | Programs.Chess.Bb   | same                                                                              |
| chess.Wb   | Programs.Chess.Wb   | same                                                                              |
| chess.Pinb | Programs.Chess.Pinb | same                                                                              |
| chess.Ω    | Programs.Chess.Ω    | same                                                                              |
| chess.c    | Programs.Chess.c    | same                                                                              |
| chess.A    | Programs.Chess.A    | same                                                                              |
| chess.mv   | Programs.Chess.mv   | same                                                                              |
| chess.j    | Programs.Chess.j    | same                                                                              |
| chess.k₁   | Programs.Chess.k₁   | same                                                                              |
| chess.f₁   | Programs.Chess.f₁   | same                                                                              |
| chess.B₁   | Programs.Chess.B₁   | same                                                                              |
| chess.W₁   | Programs.Chess.W₁   | same                                                                              |
| chess.Pin₁ | Programs.Chess.Pin₁ | same                                                                              |
| chess.mate | Programs.Chess.mate | same                                                                              |
| chess.m    | Programs.Chess.m    | same                                                                              |
| chess.prog | -                   | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                         | ours                   | how                                   |
|---------------------------------------------------------------|------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog                              | -                      | checks the messages of rel's compiler |
| #guard (prog.m.map Tab.toList).toOption == some [((0, 6), 3)] | chess_demo/src/main.rt | asserted                              |

## Rel.Programs.Circuit

| rel            | ours                    | statement                                                                         |
|----------------|-------------------------|-----------------------------------------------------------------------------------|
| circuit.B      | Programs.Circuit.B      | same                                                                              |
| circuit.B.U    | -                       | no proof of ours uses it                                                          |
| circuit.bits   | Programs.Circuit.bits   | same                                                                              |
| circuit.xor    | Programs.Circuit.xor    | same                                                                              |
| circuit.«∧»    | Programs.Circuit.∧      | same                                                                              |
| circuit.«∨»    | Programs.Circuit.∨      | same                                                                              |
| circuit.ins    | Programs.Circuit.ins    | same                                                                              |
| circuit.I      | Programs.Circuit.I      | same                                                                              |
| circuit.q      | Programs.Circuit.q      | same                                                                              |
| circuit.x₂     | Programs.Circuit.x₂     | same                                                                              |
| circuit.add    | Programs.Circuit.add    | same                                                                              |
| circuit.p      | Programs.Circuit.p      | same                                                                              |
| circuit.answer | Programs.Circuit.answer | same                                                                              |
| circuit.prog   | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                     | how      |
|--------------------------------------------------------------------------------------------------------------------------|--------------------------|----------|
| #guard (prog.answer.map Tab.toList).toOption.any fun l => l.length == 3 && [(([0, 1, 1] : List Int64), (0 : Int64)), ([… | circuit_demo/src/main.rt | asserted |
| #guard (prog.add.map Tab.toList).toOption.any fun l => l.length == 8 && [(([0, 0, 0] : List Int64), ((0 : Int64), (0 : … | circuit_demo/src/main.rt | asserted |

## Rel.Programs.Cylinder

| rel               | ours                       | statement |
|-------------------|----------------------------|-----------|
| Cylinder.moves    | Programs.Cylinder.moves    | same      |
| Cylinder.cp       | Programs.Cylinder.cp       | same      |
| Cylinder.trans    | Programs.Cylinder.trans    | same      |
| Cylinder.gen      | Programs.Cylinder.gen      | same      |
| Cylinder.genFold  | Programs.Cylinder.genFold  | same      |
| Cylinder.paths    | Programs.Cylinder.paths    | same      |
| Cylinder.Q        | Programs.Cylinder.Q        | same      |
| Cylinder.qFold    | Programs.Cylinder.qFold    | same      |
| Cylinder.movesLax | Programs.Cylinder.movesLax | same      |
| Cylinder.transW   | Programs.Cylinder.transW   | same      |
| Cylinder.transS   | Programs.Cylinder.transS   | same      |
| Cylinder.transNat | Programs.Cylinder.transNat | same      |
| Cylinder.tauEst   | Programs.Cylinder.tauEst   | same      |
| Cylinder.fusion   | Programs.Cylinder.fusion   | same      |
| Cylinder.qfoldLe  | Programs.Cylinder.qfoldLe  | same      |
| Cylinder.cylLaws  | Programs.Cylinder.cylLaws  | same      |

## Rel.Programs.CylinderList

| rel                     | ours                             | statement |
|-------------------------|----------------------------------|-----------|
| CylinderList.generate   | Programs.CylinderList.generate   | same      |
| CylinderList.paths      | Programs.CylinderList.paths      | same      |
| CylinderList.Q          | Programs.CylinderList.Q          | same      |
| CylinderList.qJunc      | Programs.CylinderList.qJunc      | same      |
| CylinderList.fusionCond | Programs.CylinderList.fusionCond | same      |
| CylinderList.fusion     | Programs.CylinderList.fusion     | same      |

## Rel.Programs.Detab

| rel          | ours                  | statement |
|--------------|-----------------------|-----------|
| Detab.Ch     | Programs.Detab.Ch     | same      |
| Detab.Ch.U   | Programs.Detab.Ch-U   | same      |
| Detab.Ch.a   | Programs.Detab.Ch-a   | same      |
| Detab.Ch.b   | Programs.Detab.Ch-b   | same      |
| Detab.Ch.c   | Programs.Detab.Ch-c   | same      |
| Detab.Ch.d   | Programs.Detab.Ch-d   | same      |
| Detab.Ch.BL  | Programs.Detab.Ch-BL  | same      |
| Detab.Ch.TB  | Programs.Detab.Ch-TB  | same      |
| Detab.Ch.NL  | Programs.Detab.Ch-NL  | same      |
| Detab.Col    | Programs.Detab.Col    | same      |
| Detab.Col.U  | Programs.Detab.Col-U  | same      |
| Detab.K      | Programs.Detab.K      | same      |
| Detab.K.U    | Programs.Detab.K-U    | same      |
| Detab.e      | Programs.Detab.e      | same      |
| Detab.m      | Programs.Detab.m      | same      |
| Detab.bl     | Programs.Detab.bl     | same      |
| Detab.tb     | Programs.Detab.tb     | same      |
| Detab.nl     | Programs.Detab.nl     | same      |
| Detab.z      | Programs.Detab.z      | same      |
| Detab.S      | Programs.Detab.S      | same      |
| Detab.B      | Programs.Detab.B      | same      |
| Detab.blanks | Programs.Detab.blanks | same      |
| Detab.w      | Programs.Detab.w      | same      |
| Detab.step   | Programs.Detab.step   | same      |
| Detab.detab  | Programs.Detab.detab  | same      |
| Detab.cs     | Programs.Detab.cs     | same      |
| Detab.C      | Programs.Detab.C      | same      |
| Detab.H      | Programs.Detab.H      | same      |
| Detab.R      | Programs.Detab.R      | same      |
| Detab.D      | Programs.Detab.D      | same      |
| Detab.h      | Programs.Detab.h      | same      |
| Detab.k      | Programs.Detab.k      | same      |
| Detab.tc     | Programs.Detab.tc     | same      |
| Detab.count  | Programs.Detab.count  | same      |
| Detab.col    | Programs.Detab.col    | same      |
| Detab.tbc    | Programs.Detab.tbc    | same      |
| Detab.g      | Programs.Detab.g      | same      |
| Detab.op     | Programs.Detab.op     | same      |
| Detab.triple | Programs.Detab.triple | same      |
| Detab.assocl | Programs.Detab.assocl | same      |
| Detab.entab  | Programs.Detab.entab  | same      |
| Detab.x      | Programs.Detab.x      | same      |
| Detab.p      | Programs.Detab.p      | same      |
| Detab.q      | Programs.Detab.q      | same      |
| Detab.y      | Programs.Detab.y      | same      |
| Detab.xDetab | Programs.Detab.xDetab | same      |
| Detab.xEntab | Programs.Detab.xEntab | same      |
| Detab.pEntab | Programs.Detab.pEntab | same      |
| Detab.qEntab | Programs.Detab.qEntab | same      |
| Detab.yEntab | Programs.Detab.yEntab | same      |
| Detab.dRound | Programs.Detab.dRound | same      |
| Detab.kTop   | Programs.Detab.kTop   | same      |

## Rel.Programs.Detab.Compile

| rel        | ours | statement                                                                         |
|------------|------|-----------------------------------------------------------------------------------|
| Detab.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                     | ours                   | how                                   |
|---------------------------------------------------------------------------------------------------------------------------|------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Programs.Detab                                                                  | -                      | checks the messages of rel's compiler |
| #guard match prog.xDetab with \| .ok t => let e : List (Unit × List Ch.El) := [((), [Ch.a, Ch.b, Ch.BL, Ch.BL, Ch.c, Ch.… | detab_demo/src/main.rt | asserted                              |
| #guard match prog.xEntab with \| .ok t => let e : List (Unit × List Ch.El) := [((), [Ch.a, Ch.b, Ch.TB, Ch.c, Ch.BL, Ch.… | detab_demo/src/main.rt | asserted                              |
| #guard match prog.pEntab with \| .ok t => let e : List (Unit × List Ch.El) := [((), [Ch.a, Ch.TB])]; t.toList.all e.cont… | detab_demo/src/main.rt | asserted                              |
| #guard match prog.qEntab with \| .ok t => let e : List (Unit × List Ch.El) := [((), [Ch.a, Ch.a, Ch.a, Ch.TB, Ch.a])]; t… | detab_demo/src/main.rt | asserted                              |
| #guard match prog.yEntab with \| .ok t => let e : List (Unit × List Ch.El) := [((), [Ch.TB, Ch.BL])]; t.toList.all e.con… | detab_demo/src/main.rt | asserted                              |
| #guard match prog.dRound with \| .ok t => !t.toList.isEmpty && t.toList.all fun (s, s') => s == s' \| .error _ => false   | detab_demo/src/main.rt | asserted                              |
| #guard (prog.kTop.map Tab.toList).toOption == some [((), 24)]                                                             | detab_demo/src/main.rt | asserted                              |

## Rel.Programs.Domino

| rel                | ours                        | statement                                                                         |
|--------------------|-----------------------------|-----------------------------------------------------------------------------------|
| Domino.Num         | Programs.Domino.Num         | same                                                                              |
| Domino.Num.U       | -                           | no proof of ours uses it                                                          |
| Domino.Cnt         | Programs.Domino.Cnt         | same                                                                              |
| Domino.Dom         | Programs.Domino.Dom         | same                                                                              |
| Domino.zero        | Programs.Domino.zero        | same                                                                              |
| Domino.one         | Programs.Domino.one         | same                                                                              |
| Domino.swap        | Programs.Domino.swap        | same                                                                              |
| Domino.face        | Programs.Domino.face        | same                                                                              |
| Domino.stay        | Programs.Domino.stay        | same                                                                              |
| Domino.turn        | Programs.Domino.turn        | same                                                                              |
| Domino.rot         | Programs.Domino.rot         | same                                                                              |
| Domino.up          | Programs.Domino.up          | same                                                                              |
| Domino.tops        | Programs.Domino.tops        | same                                                                              |
| Domino.least       | Programs.Domino.least       | same                                                                              |
| Domino.spec        | Programs.Domino.spec        | same                                                                              |
| Domino.has         | Programs.Domino.has         | same                                                                              |
| Domino.common      | Programs.Domino.common      | same                                                                              |
| Domino.hit1        | Programs.Domino.hit1        | same                                                                              |
| Domino.count       | Programs.Domino.count       | same                                                                              |
| Domino.countSwap   | Programs.Domino.countSwap   | same                                                                              |
| Domino.first       | Programs.Domino.first       | same                                                                              |
| Domino.turnsAt     | Programs.Domino.turnsAt     | same                                                                              |
| Domino.domino      | Programs.Domino.domino      | same                                                                              |
| Domino.upEq        | -                           | no proof of ours uses it                                                          |
| Domino.x           | Programs.Domino.x           | same                                                                              |
| Domino.xSpec       | Programs.Domino.xSpec       | same                                                                              |
| Domino.xDomino     | Programs.Domino.xDomino     | same                                                                              |
| Domino.small0      | Programs.Domino.small0      | same                                                                              |
| Domino.small1      | Programs.Domino.small1      | same                                                                              |
| Domino.small2      | Programs.Domino.small2      | same                                                                              |
| Domino.small3      | Programs.Domino.small3      | same                                                                              |
| Domino.small       | Programs.Domino.small       | same                                                                              |
| Domino.smallSpec   | Programs.Domino.smallSpec   | same                                                                              |
| Domino.smallDomino | Programs.Domino.smallDomino | same                                                                              |
| Domino.safe        | Programs.Domino.safe        | same                                                                              |
| Domino.y           | Programs.Domino.y           | same                                                                              |
| Domino.z           | Programs.Domino.z           | same                                                                              |
| Domino.zDomino     | Programs.Domino.zDomino     | same                                                                              |
| Domino.zSpec       | Programs.Domino.zSpec       | same                                                                              |
| Domino.yDomino     | Programs.Domino.yDomino     | same                                                                              |
| Domino.ySpec       | Programs.Domino.ySpec       | same                                                                              |
| Domino.ySafe       | Programs.Domino.ySafe       | same                                                                              |
| Domino.prog        | -                           | made by rel_compile from the words of the module; ours is compiled by its package |
| Domino.faceTest    | Programs.Domino.faceTest    | same                                                                              |
| Domino.topsEq      | Programs.Domino.topsEq      | same                                                                              |
| Domino.topsSwapEq  | Programs.Domino.topsSwapEq  | same                                                                              |
| Domino.countsRange | Programs.Domino.countsRange | same                                                                              |
| Domino.leastEq     | Programs.Domino.leastEq     | same                                                                              |
| Domino.firstLe     | Programs.Domino.firstLe     | same                                                                              |
| Domino.firstDom    | Programs.Domino.firstDom    | same                                                                              |
| Domino.firstSimple | Programs.Domino.firstSimple | same                                                                              |
| Domino.countFstDom | Programs.Domino.countFstDom | same                                                                              |
| Domino.turnsDom    | Programs.Domino.turnsDom    | same                                                                              |
| Domino.leastFirst  | Programs.Domino.leastFirst  | same                                                                              |
| Domino.specDomino  | Programs.Domino.specDomino  | same                                                                              |

| guard                                                                                                                    | ours                    | how      |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard prog.xSpec.map Tab.toList == .ok [(0, .inr 2), (1, .inl ()), (2, .inr 0), (3, .inl ())]                           | domino_demo/src/main.rt | asserted |
| #guard prog.xDomino.map Tab.toList == .ok [(0, .inr 2), (1, .inl ()), (2, .inr 0), (3, .inl ())]                         | domino_demo/src/main.rt | asserted |
| #guard prog.yDomino.map Tab.toList == .ok [(0, .inr 0), (1, .inr 0)]                                                     | domino_demo/src/main.rt | asserted |
| #guard prog.ySpec.map Tab.toList == .ok [(0, .inr 0), (1, .inr 0)]                                                       | domino_demo/src/main.rt | asserted |
| #guard prog.zDomino.map Tab.toList == .ok [(0, .inr 5)]                                                                  | domino_demo/src/main.rt | asserted |
| #guard prog.zSpec.map Tab.toList == .ok [(0, .inr 5)]                                                                    | domino_demo/src/main.rt | asserted |
| #guard (prog.ySafe.map fun t => t.toList.map Prod.fst) == .ok [0, 1]                                                     | domino_demo/src/main.rt | asserted |
| #guard (do let a ← prog.smallSpec; let b ← prog.smallDomino; pure (a.toList == b.toList && a.toList.length == 80)) == .… | domino_demo/src/main.rt | asserted |

## Rel.Programs.FrameCalc

| rel                      | ours                              | statement                                                                                                                                   |
|--------------------------|-----------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------|
| FrameCalc.agg            | Programs.FrameCalc.agg            | same                                                                                                                                        |
| FrameCalc.summarize      | Programs.FrameCalc.summarize      | same                                                                                                                                        |
| FrameCalc.count          | Programs.FrameCalc.count          | same                                                                                                                                        |
| FrameCalc.countSum       | Programs.FrameCalc.countSum       | same                                                                                                                                        |
| FrameCalc.over           | Programs.FrameCalc.over           | same                                                                                                                                        |
| FrameCalc.cut            | Programs.FrameCalc.cut            | same                                                                                                                                        |
| FrameCalc.rows           | Programs.FrameCalc.rows           | same                                                                                                                                        |
| FrameCalc.Take           | Programs.FrameCalc.Take           | same                                                                                                                                        |
| FrameCalc.Drop           | Programs.FrameCalc.Drop           | same                                                                                                                                        |
| FrameCalc.RTake          | Programs.FrameCalc.RTake          | same                                                                                                                                        |
| FrameCalc.RDrop          | Programs.FrameCalc.RDrop          | same                                                                                                                                        |
| FrameCalc.range          | Programs.FrameCalc.range          | same                                                                                                                                        |
| FrameCalc.filterBy       | Programs.FrameCalc.filterBy       | same                                                                                                                                        |
| FrameCalc.atMost         | Programs.FrameCalc.atMost         | same                                                                                                                                        |
| FrameCalc.above          | Programs.FrameCalc.above          | same                                                                                                                                        |
| FrameCalc.atLeast        | Programs.FrameCalc.atLeast        | same                                                                                                                                        |
| FrameCalc.win            | -                                 | no program needs it: the last w rows are rtake w of the rows up to one                                                                      |
| FrameCalc.rolling        | Programs.FrameCalc.rolling        | ours joins the last w rows that are there; rel's those less than w positions back                                                           |
| FrameCalc.cumAgg         | Programs.FrameCalc.cumAgg         | same                                                                                                                                        |
| FrameCalc.sumsBy         | Programs.FrameCalc.sumsBy         | same                                                                                                                                        |
| FrameCalc.cumSum         | Programs.FrameCalc.cumSum         | same                                                                                                                                        |
| FrameCalc.counts         | Programs.FrameCalc.counts         | same                                                                                                                                        |
| FrameCalc.tot            | Programs.FrameCalc.tot            | same                                                                                                                                        |
| FrameCalc.filterJust     | Programs.FrameCalc.filterJust     | same                                                                                                                                        |
| FrameCalc.filterNothing  | Programs.FrameCalc.filterNothing  | same                                                                                                                                        |
| FrameCalc.shift          | Programs.FrameCalc.shift          | same                                                                                                                                        |
| FrameCalc.diff           | Programs.FrameCalc.diff           | same                                                                                                                                        |
| FrameCalc.next           | Programs.FrameCalc.next           | same                                                                                                                                        |
| FrameCalc.firstOrNothing | Programs.FrameCalc.firstOrNothing | same                                                                                                                                        |
| FrameCalc.lastOrNothing  | Programs.FrameCalc.lastOrNothing  | same                                                                                                                                        |
| FrameCalc.nulls          | Programs.FrameCalc.nulls          | same                                                                                                                                        |
| FrameCalc.fills          | Programs.FrameCalc.fills          | same                                                                                                                                        |
| FrameCalc.hstack         | Programs.FrameCalc.hstack         | same                                                                                                                                        |
| FrameCalc.applyWhere     | Programs.FrameCalc.applyWhere     | same                                                                                                                                        |
| FrameCalc.lift           | Programs.FrameCalc.lift           | same                                                                                                                                        |
| FrameCalc.lift2          | Programs.FrameCalc.lift2          | same                                                                                                                                        |
| FrameCalc.apply          | Programs.FrameCalc.apply          | same                                                                                                                                        |
| FrameCalc.bind           | Programs.FrameCalc.bind           | same                                                                                                                                        |
| FrameCalc.nullLift       | Programs.FrameCalc.nullLift       | same                                                                                                                                        |
| FrameCalc.nullLift2      | Programs.FrameCalc.nullLift2      | same                                                                                                                                        |
| FrameCalc.match          | Programs.FrameCalc.match          | same                                                                                                                                        |
| FrameCalc.contains       | Programs.FrameCalc.contains       | same                                                                                                                                        |
| FrameCalc.splitOn        | Programs.FrameCalc.splitOn        | the least list of pieces that gives the text back; rel's fold is Programs.FrameCalc.Split.splitFold, equal where the separator is not empty |
| FrameCalc.matchAll       | Programs.FrameCalc.matchAll       | same                                                                                                                                        |

## Rel.Programs.FrameCalc.Compile

| rel            | ours | statement                                                                         |
|----------------|------|-----------------------------------------------------------------------------------|
| FrameCalc.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                        | ours | how                                   |
|--------------------------------------------------------------|------|---------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Programs.FrameCalc | -    | checks the messages of rel's compiler |

## Rel.Programs.FrameCalcTest

| rel                | ours | statement                                                                            |
|--------------------|------|--------------------------------------------------------------------------------------|
| FrameCalcTest.x    | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.c    | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.t2   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.tm1  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.d1   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.rd1  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.rg   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.fb   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.rl   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.cs   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.sh   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.df   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.nx   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.fo   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.lo   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.nu   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.fi   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.hs   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.nl2  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.cK   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.ct   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.C    | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.tx   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.so   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.tx2  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.so2  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.dfa  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.nums | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.acc  | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.q0   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.mt   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.ma   | -    | a frame or a query of a test; ours has the name in framecalc/programs/specs/Lib.antt |
| FrameCalcTest.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package    |

| guard                                                                                                                    | ours                       | how      |
|--------------------------------------------------------------------------------------------------------------------------|----------------------------|----------|
| #guard (prog.nu.map Tab.toList).toOption == some [((), 1)]                                                               | framecalc_demo/src/main.rt | asserted |
| #guard (prog.fi.map Tab.toList).toOption == some [(0, .inr 3), (1, .inr 5), (2, .inr 1), (3, .inr 1)]                    | framecalc_demo/src/main.rt | asserted |
| #guard (prog.x.map Tab.toList).toOption == some [(0, 5), (1, 3), (2, 5), (3, 1)]                                         | framecalc_demo/src/main.rt | asserted |
| #guard (prog.c.map Tab.toList).toOption == some [((), 4)]                                                                | framecalc_demo/src/main.rt | asserted |
| #guard (prog.t2.map Tab.toList).toOption == some [(0, 5), (1, 3)]                                                        | framecalc_demo/src/main.rt | asserted |
| #guard (prog.tm1.map Tab.toList).toOption == some [(0, 1)]                                                               | framecalc_demo/src/main.rt | asserted |
| #guard (prog.d1.map Tab.toList).toOption == some [(0, 3), (1, 5), (2, 1)]                                                | framecalc_demo/src/main.rt | asserted |
| #guard (prog.rd1.map Tab.toList).toOption == some [(0, 5), (1, 3), (2, 5)]                                               | framecalc_demo/src/main.rt | asserted |
| #guard (prog.rg.map Tab.toList).toOption == some [(0, 3), (1, 5)]                                                        | framecalc_demo/src/main.rt | asserted |
| #guard (prog.fb.map Tab.toList).toOption == some [(0, 5), (1, 5)]                                                        | framecalc_demo/src/main.rt | asserted |
| #guard (prog.rl.map Tab.toList).toOption == some [(0, 5), (1, 8), (2, 8), (3, 6)]                                        | framecalc_demo/src/main.rt | asserted |
| #guard (prog.cs.map Tab.toList).toOption == some [(0, 5), (1, 8), (2, 13), (3, 14)]                                      | framecalc_demo/src/main.rt | asserted |
| #guard (prog.sh.map Tab.toList).toOption == some [(0, .inl ()), (1, .inr 5), (2, .inr 3), (3, .inr 5)]                   | framecalc_demo/src/main.rt | asserted |
| #guard (prog.df.map Tab.toList).toOption == some [(0, .inl ()), (1, .inr (-2)), (2, .inr 2), (3, .inr (-4))]             | framecalc_demo/src/main.rt | asserted |
| #guard (prog.nx.map Tab.toList).toOption == some [(0, .inr 3), (1, .inr 5), (2, .inr 1), (3, .inl ())]                   | framecalc_demo/src/main.rt | asserted |
| #guard (prog.fo.map Tab.toList).toOption == some [((), .inr 5)]                                                          | framecalc_demo/src/main.rt | asserted |
| #guard (prog.lo.map Tab.toList).toOption == some [((), .inr 1)]                                                          | framecalc_demo/src/main.rt | asserted |
| #guard (prog.hs.map Tab.toList).toOption == some [(0, 5, 5), (1, 3, 8), (2, 5, 13), (3, 1, 14)]                          | framecalc_demo/src/main.rt | asserted |
| #guard (prog.nl2.map Tab.toList).toOption == some [(0, .inl ()), (1, .inr 10), (2, .inr 4), (3, .inl ())]                | framecalc_demo/src/main.rt | asserted |
| #guard (prog.ct.map Tab.toList).toOption == some [(0, 0), (2, 2)]                                                        | framecalc_demo/src/main.rt | asserted |
| #guard (prog.so.map Tab.toList).toOption == some [(0, [['a'], ['b']]), (1, [['a'], [], ['b']]), (2, [[]]), (3, [['a', '… | framecalc_demo/src/main.rt | asserted |
| #guard (prog.so2.map Tab.toList).toOption == some [(0, [[], ['b', 'a']]), (1, [[], ['b']]), (2, [['x'], ['y']])]         | framecalc_demo/src/main.rt | asserted |
| #guard (prog.mt.map Tab.toList).toOption == some [(0, 0), (3, 3)]                                                        | framecalc_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.ma.map Tab.toList).isPerm [(0, [2]), (0, [0]), (0, [4]), (0, [2, 0]), (0, [0, 2]), (0, [2, 4])… | framecalc_demo/src/main.rt | asserted |

## Rel.Programs.FrameGroupCalc

| rel                          | ours                                  | statement |
|------------------------------|---------------------------------------|-----------|
| FrameGroupCalc.firstOcc      | Programs.FrameGroupCalc.firstOcc      | same      |
| FrameGroupCalc.groupOn       | Programs.FrameGroupCalc.groupOn       | same      |
| FrameGroupCalc.group         | Programs.FrameGroupCalc.group         | same      |
| FrameGroupCalc.distinct      | Programs.FrameGroupCalc.distinct      | same      |
| FrameGroupCalc.groups        | Programs.FrameGroupCalc.groups        | same      |
| FrameGroupCalc.aggregateOn   | Programs.FrameGroupCalc.aggregateOn   | same      |
| FrameGroupCalc.aggregateCol  | Programs.FrameGroupCalc.aggregateCol  | same      |
| FrameGroupCalc.aggregate     | Programs.FrameGroupCalc.aggregate     | same      |
| FrameGroupCalc.collect       | Programs.FrameGroupCalc.collect       | same      |
| FrameGroupCalc.valueCounts   | Programs.FrameGroupCalc.valueCounts   | same      |
| FrameGroupCalc.countDistinct | Programs.FrameGroupCalc.countDistinct | same      |
| FrameGroupCalc.lastOcc       | Programs.FrameGroupCalc.lastOcc       | same      |
| FrameGroupCalc.idesc         | Programs.FrameGroupCalc.idesc         | same      |
| FrameGroupCalc.sortBy        | Programs.FrameGroupCalc.sortBy        | same      |
| FrameGroupCalc.topBy         | Programs.FrameGroupCalc.topBy         | same      |
| FrameGroupCalc.sortByDesc    | Programs.FrameGroupCalc.sortByDesc    | same      |
| FrameGroupCalc.topK          | Programs.FrameGroupCalc.topK          | same      |
| FrameGroupCalc.mode          | Programs.FrameGroupCalc.mode          | same      |

## Rel.Programs.FrameGroupCalc.Compile

| rel                 | ours | statement                                                                         |
|---------------------|------|-----------------------------------------------------------------------------------|
| FrameGroupCalc.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                             | ours | how                                   |
|-------------------------------------------------------------------|------|---------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Programs.FrameGroupCalc | -    | checks the messages of rel's compiler |

## Rel.Programs.FrameGroupCalcTest

| rel                     | ours | statement                                                                             |
|-------------------------|------|---------------------------------------------------------------------------------------|
| FrameGroupCalcTest.K    | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.K.U  | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.K.A  | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.K.B  | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.K.C  | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.x    | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.fo   | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.gr   | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.di   | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.ag   | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.vc   | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.cd   | -    | a frame or a query of a test; ours has the name in framegroup/programs/specs/Lib.antt |
| FrameGroupCalcTest.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package     |

| guard                                                                                                                    | ours                        | how      |
|--------------------------------------------------------------------------------------------------------------------------|-----------------------------|----------|
| #guard (prog.fo.map Tab.toList).toOption == some [(0, 0), (1, 1), (2, 3)]                                                | framegroup_demo/src/main.rt | asserted |
| #guard (prog.gr.map Tab.toList).toOption == some [(0, 0), (0, 2), (0, 6), (1, 1), (1, 4), (1, 7), (2, 3), (2, 5)]        | framegroup_demo/src/main.rt | asserted |
| #guard (prog.di.map Tab.toList).toOption == some [(0, K.B, 5), (1, K.A, 3), (2, K.C, 1), (3, K.A, 7), (4, K.C, 2), (5, … | framegroup_demo/src/main.rt | asserted |
| #guard (prog.ag.map Tab.toList).toOption == some [(0, K.B, 11), (1, K.A, 13), (2, K.C, 3)]                               | framegroup_demo/src/main.rt | asserted |
| #guard (prog.vc.map Tab.toList).toOption == some [(0, K.B, 3), (1, K.A, 3), (2, K.C, 2)]                                 | framegroup_demo/src/main.rt | asserted |
| #guard (prog.cd.map Tab.toList).toOption == some [((), 6)]                                                               | framegroup_demo/src/main.rt | asserted |

## Rel.Programs.FrameJoinCalc

| rel                               | ours                                       | statement |
|-----------------------------------|--------------------------------------------|-----------|
| FrameJoinCalc.J                   | Programs.FrameJoinCalc.J                   | same      |
| FrameJoinCalc.semiJoin            | Programs.FrameJoinCalc.semiJoin            | same      |
| FrameJoinCalc.antiJoin            | Programs.FrameJoinCalc.antiJoin            | same      |
| FrameJoinCalc.joinOn              | Programs.FrameJoinCalc.joinOn              | same      |
| FrameJoinCalc.innerJoin           | Programs.FrameJoinCalc.innerJoin           | same      |
| FrameJoinCalc.crossJoin           | Programs.FrameJoinCalc.crossJoin           | same      |
| FrameJoinCalc.leftJoin            | Programs.FrameJoinCalc.leftJoin            | same      |
| FrameJoinCalc.rightJoin           | Programs.FrameJoinCalc.rightJoin           | same      |
| FrameJoinCalc.append              | Programs.FrameJoinCalc.append              | same      |
| FrameJoinCalc.fullOuterJoin       | Programs.FrameJoinCalc.fullOuterJoin       | same      |
| FrameJoinCalc.aj                  | Programs.FrameJoinCalc.aj                  | same      |
| FrameJoinCalc.unionRows           | Programs.FrameJoinCalc.unionRows           | same      |
| FrameJoinCalc.intersect           | Programs.FrameJoinCalc.intersect           | same      |
| FrameJoinCalc.difference          | Programs.FrameJoinCalc.difference          | same      |
| FrameJoinCalc.symmetricDifference | Programs.FrameJoinCalc.symmetricDifference | same      |
| FrameJoinCalc.pivotLong           | Programs.FrameJoinCalc.pivotLong           | same      |
| FrameJoinCalc.melt                | Programs.FrameJoinCalc.melt                | same      |
| FrameJoinCalc.pivotOn             | Programs.FrameJoinCalc.pivotOn             | same      |
| FrameJoinCalc.pivotCol            | Programs.FrameJoinCalc.pivotCol            | same      |
| FrameJoinCalc.pivotWide           | Programs.FrameJoinCalc.pivotWide           | same      |
| FrameJoinCalc.dummy               | Programs.FrameJoinCalc.dummy               | same      |

## Rel.Programs.FrameJoinCalc.Compile

| rel                | ours | statement                                                                         |
|--------------------|------|-----------------------------------------------------------------------------------|
| FrameJoinCalc.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                            | ours | how                                   |
|------------------------------------------------------------------|------|---------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Programs.FrameJoinCalc | -    | checks the messages of rel's compiler |

## Rel.Programs.FrameJoinCalcTest

| rel                      | ours | statement                                                                            |
|--------------------------|------|--------------------------------------------------------------------------------------|
| FrameJoinCalcTest.K      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.K.U    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.K.A    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.K.B    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.K.C    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.S      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.S.U    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.S.a    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.S.b    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.x      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.y      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.y2     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.w      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.t      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.sa     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.sb     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.j      | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.sj     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.anj    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.ap     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.ur     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.ix     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.df     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.sd     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.me     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.pl     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.ij     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.ijProd | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.y3     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.ij2    | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.cj     | -    | a frame or a query of a test; ours has the name in framejoin/programs/specs/Lib.antt |
| FrameJoinCalcTest.prog   | -    | made by rel_compile from the words of the module; ours is compiled by its package    |

| guard                                                                                                                    | ours                       | how      |
|--------------------------------------------------------------------------------------------------------------------------|----------------------------|----------|
| #guard (prog.j.map Tab.toList).toOption == some [(1, 0), (1, 2), (3, 1), (4, 0), (4, 2), (5, 1), (7, 0), (7, 2)]         | framejoin_demo/src/main.rt | asserted |
| #guard (prog.sj.map Tab.toList).toOption == some [(0, K.A, 3), (1, K.C, 1), (2, K.A, 7), (3, K.C, 2), (4, K.A, 3)]       | framejoin_demo/src/main.rt | asserted |
| #guard (prog.anj.map Tab.toList).toOption == some [(0, K.B, 5), (1, K.B, 5), (2, K.B, 1)]                                | framejoin_demo/src/main.rt | asserted |
| #guard (prog.ap.map Tab.toList).toOption == some [(0, K.B, 5), (1, K.A, 3), (2, K.B, 5), (3, K.C, 1), (4, K.A, 7), (5, … | framejoin_demo/src/main.rt | asserted |
| #guard (prog.ur.map Tab.toList).toOption == some [(0, K.B, 5), (1, K.A, 3), (2, K.C, 1), (3, K.A, 7), (4, K.C, 2), (5, … | framejoin_demo/src/main.rt | asserted |
| #guard (prog.ix.map Tab.toList).toOption == some [(0, K.A, 3), (1, K.C, 2)]                                              | framejoin_demo/src/main.rt | asserted |
| #guard (prog.df.map Tab.toList).toOption == some [(0, K.B, 5), (1, K.C, 1), (2, K.A, 7), (3, K.B, 1)]                    | framejoin_demo/src/main.rt | asserted |
| #guard (prog.sd.map Tab.toList).toOption == some [(0, K.B, 5), (1, K.C, 1), (2, K.A, 7), (3, K.B, 1), (4, K.B, 4)]       | framejoin_demo/src/main.rt | asserted |
| #guard (prog.me.map Tab.toList).toOption == some [(0, S.a, 1), (1, S.a, 3), (2, S.a, 5), (3, S.b, 2), (4, S.b, 4), (5, … | framejoin_demo/src/main.rt | asserted |
| #guard (prog.pl.map Tab.toList).toOption == some [(0, K.A, S.a, 1), (1, K.B, S.a, 3), (2, K.C, S.a, 5), (3, K.A, S.b, 2… | framejoin_demo/src/main.rt | asserted |
| #guard (prog.ij.map Tab.toList).toOption == some [(0, (K.A, 3), (K.A, 9)), (1, (K.A, 3), (K.A, 6)), (2, (K.C, 1), (K.C,… | framejoin_demo/src/main.rt | asserted |
| #guard (do pure ((← prog.ij.map Tab.toList).isPerm (← prog.ijProd.map Tab.toList))).toOption == some true                | framejoin_demo/src/main.rt | asserted |
| #guard (prog.ij2.map Tab.toList).toOption == some [(0, (K.B, 5), (K.B, 5, 12)), (1, (K.A, 3), (K.A, 3, 11)), (2, (K.B, … | framejoin_demo/src/main.rt | asserted |
| #guard (prog.cj.map Tab.toList).toOption == some [(0, 0, 0), (1, 0, 1), (2, 0, 2), (3, 1, 0), (4, 1, 1), (5, 1, 2), (6,… | framejoin_demo/src/main.rt | asserted |

## Rel.Programs.FrameRandCalc

| rel                            | ours                                    | statement |
|--------------------------------|-----------------------------------------|-----------|
| FrameRandCalc.mkRandom         | Programs.FrameRandCalc.mkRandom         | same      |
| FrameRandCalc.rand             | Programs.FrameRandCalc.rand             | same      |
| FrameRandCalc.shuffle          | Programs.FrameRandCalc.shuffle          | same      |
| FrameRandCalc.sample           | Programs.FrameRandCalc.sample           | same      |
| FrameRandCalc.stratifiedSample | Programs.FrameRandCalc.stratifiedSample | same      |
| FrameRandCalc.randomSplit      | Programs.FrameRandCalc.randomSplit      | same      |
| FrameRandCalc.randomRest       | Programs.FrameRandCalc.randomRest       | same      |
| FrameRandCalc.kFolds           | Programs.FrameRandCalc.kFolds           | same      |

## Rel.Programs.FrameRandCalc.Compile

| rel                | ours | statement                                                                         |
|--------------------|------|-----------------------------------------------------------------------------------|
| FrameRandCalc.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

## Rel.Programs.FrameStatCalc

| rel                             | ours                                     | statement |
|---------------------------------|------------------------------------------|-----------|
| FrameStatCalc.F                 | Programs.FrameStatCalc.F                 | same      |
| FrameStatCalc.avg               | Programs.FrameStatCalc.avg               | same      |
| FrameStatCalc.nonNullPair       | Programs.FrameStatCalc.nonNullPair       | same      |
| FrameStatCalc.cov               | Programs.FrameStatCalc.cov               | same      |
| FrameStatCalc.scov              | Programs.FrameStatCalc.scov              | same      |
| FrameStatCalc.var               | Programs.FrameStatCalc.var               | same      |
| FrameStatCalc.svar              | Programs.FrameStatCalc.svar              | same      |
| FrameStatCalc.dev               | Programs.FrameStatCalc.dev               | same      |
| FrameStatCalc.sdev              | Programs.FrameStatCalc.sdev              | same      |
| FrameStatCalc.corr              | Programs.FrameStatCalc.corr              | same      |
| FrameStatCalc.skewness          | Programs.FrameStatCalc.skewness          | same      |
| FrameStatCalc.quantilePos       | Programs.FrameStatCalc.quantilePos       | same      |
| FrameStatCalc.quantile          | Programs.FrameStatCalc.quantile          | same      |
| FrameStatCalc.genericPercentile | Programs.FrameStatCalc.genericPercentile | same      |
| FrameStatCalc.zScore            | Programs.FrameStatCalc.zScore            | same      |
| FrameStatCalc.valueProportions  | Programs.FrameStatCalc.valueProportions  | same      |
| FrameStatCalc.describe          | Programs.FrameStatCalc.describe          | same      |
| FrameStatCalc.daysBetween       | Programs.FrameStatCalc.daysBetween       | same      |

## Rel.Programs.FrameStatCalc.Compile

| rel                | ours | statement                                                                         |
|--------------------|------|-----------------------------------------------------------------------------------|
| FrameStatCalc.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

## Rel.Programs.JobShop

| rel           | ours                   | statement                                                                         |
|---------------|------------------------|-----------------------------------------------------------------------------------|
| jobshop.Job   | Programs.JobShop.Job   | same                                                                              |
| jobshop.Job.U | Programs.JobShop.Job-U | same                                                                              |
| jobshop.N     | Programs.JobShop.N     | same                                                                              |
| jobshop.N.U   | Programs.JobShop.N-U   | same                                                                              |
| jobshop.dur   | Programs.JobShop.dur   | same                                                                              |
| jobshop.pre₀  | Programs.JobShop.pre₀  | same                                                                              |
| jobshop.pre   | Programs.JobShop.pre   | same                                                                              |
| jobshop.tool  | Programs.JobShop.tool  | same                                                                              |
| jobshop.fin   | Programs.JobShop.fin   | same                                                                              |
| jobshop.bef   | Programs.JobShop.bef   | same                                                                              |
| jobshop.bad   | Programs.JobShop.bad   | same                                                                              |
| jobshop.cand  | Programs.JobShop.cand  | same                                                                              |
| jobshop.step  | Programs.JobShop.step  | same                                                                              |
| jobshop.jobs  | Programs.JobShop.jobs  | same                                                                              |
| jobshop.sched | Programs.JobShop.sched | same                                                                              |
| jobshop.s     | Programs.JobShop.s     | same                                                                              |
| jobshop.prog  | -                      | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                     | how      |
|--------------------------------------------------------------------------------------------------------------------------|--------------------------|----------|
| #guard (prog.s.map Tab.toList).toOption == some [(0, 0), (1, 10), (2, 10), (3, 10), (4, 20), (5, 20), (6, 11), (7, 11),… | jobshop_demo/src/main.rt | asserted |

## Rel.Programs.Knapsack

| rel               | ours                       | statement |
|-------------------|----------------------------|-----------|
| knapsack.Num      | Programs.Knapsack.Num      | same      |
| knapsack.Num.U    | Programs.Knapsack.Num-U    | same      |
| knapsack.Item     | Programs.Knapsack.Item     | same      |
| knapsack.K        | Programs.Knapsack.K        | same      |
| knapsack.K.U      | Programs.Knapsack.K-U      | same      |
| knapsack.K.a      | Programs.Knapsack.K-a      | same      |
| knapsack.K.b      | Programs.Knapsack.K-b      | same      |
| knapsack.K.c      | Programs.Knapsack.K-c      | same      |
| knapsack.K.d      | Programs.Knapsack.K-d      | same      |
| knapsack.X        | Programs.Knapsack.X        | same      |
| knapsack.w        | Programs.Knapsack.w        | same      |
| knapsack.value    | Programs.Knapsack.value    | same      |
| knapsack.weight   | Programs.Knapsack.weight   | same      |
| knapsack.within   | Programs.Knapsack.within   | same      |
| knapsack.R        | Programs.Knapsack.R        | same      |
| knapsack.Q        | Programs.Knapsack.Q        | same      |
| knapsack.s        | Programs.Knapsack.s        | same      |
| knapsack.S        | Programs.Knapsack.S        | same      |
| knapsack.p        | Programs.Knapsack.p        | same      |
| knapsack.h₁       | Programs.Knapsack.h₁       | same      |
| knapsack.h₂       | Programs.Knapsack.h₂       | same      |
| knapsack.step     | Programs.Knapsack.step     | same      |
| knapsack.kept     | Programs.Knapsack.kept     | same      |
| knapsack.knap     | Programs.Knapsack.knap     | same      |
| knapsack.specFold | Programs.Knapsack.specFold | same      |
| knapsack.specSeq  | Programs.Knapsack.specSeq  | same      |

## Rel.Programs.Knapsack.Compile

| rel           | ours | statement                                                                         |
|---------------|------|-----------------------------------------------------------------------------------|
| knapsack.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                      | how      |
|--------------------------------------------------------------------------------------------------------------------------|---------------------------|----------|
| #guard prog.specFold.map Tab.toList == prog.specSeq.map Tab.toList                                                       | knapsack_demo/src/main.rt | asserted |
| #guard prog.p.map Tab.toList == prog.s.map Tab.toList                                                                    | knapsack_demo/src/main.rt | asserted |
| #guard (do let a ← prog.knap; let b ← prog.s; pure (a.toList.all b.toList.contains)) == .ok true                         | knapsack_demo/src/main.rt | asserted |
| #guard prog.s.map Tab.toList == .ok [(K.a, [(5, 4), (6, 5)]), (K.b, [(2, 2), (9, 8)]), (K.c, [(1, 9)]), (K.d, [(5, 4), … | knapsack_demo/src/main.rt | asserted |
| #guard (do let a ← prog.kept; pure (a.toList == [(K.a, [[(5, 4), (6, 5)], [(3, 3), (6, 5)], [(3, 3), (5, 4)], [(6, 5)],… | knapsack_demo/src/main.rt | asserted |
| #guard prog.knap.map Tab.toList == .ok [(K.a, [(5, 4), (6, 5)]), (K.b, [(2, 2), (9, 8)]), (K.c, [(1, 9)]), (K.d, [(5, 4… | knapsack_demo/src/main.rt | asserted |

## Rel.Programs.ListFixCalc

| rel                 | ours                         | statement                |
|---------------------|------------------------------|--------------------------|
| ListFix.up          | Programs.ListFixCalc.up      | same                     |
| ListFix.upLax       | Programs.ListFixCalc.upLax   | same                     |
| ListFix.init        | Programs.ListFixCalc.init    | same                     |
| ListFix.down        | Programs.ListFixCalc.down    | same                     |
| ListFix.downLax     | Programs.ListFixCalc.downLax | same                     |
| ListFix.upN         | Programs.ListFixCalc.upN     | same                     |
| ListFix.downN       | Programs.ListFixCalc.downN   | same                     |
| ListFix.moves       | Programs.ListFixCalc.moves   | same                     |
| ListFix.lplusToList | -                            | no proof of ours uses it |
| ListFix.alSolve     | -                            | no proof of ours uses it |

## Rel.Programs.MonoStack

| rel                  | ours                          | statement                                                                                |
|----------------------|-------------------------------|------------------------------------------------------------------------------------------|
| MonoStack.I          | Programs.MonoStack.I          | same                                                                                     |
| MonoStack.K          | Programs.MonoStack.K          | same                                                                                     |
| MonoStack.firstAbove | Programs.MonoStack.firstAbove | same                                                                                     |
| MonoStack.push       | Lang.Laws.NextGreater.push    | same                                                                                     |
| MonoStack.nxt        | Programs.MonoStack.nxt        | same                                                                                     |
| MonoStack.cand       | Programs.MonoStack.cand       | same                                                                                     |
| MonoStack.firstIn    | Programs.MonoStack.firstIn    | same                                                                                     |
| MonoStack.nextIn     | Programs.MonoStack.nextIn     | same                                                                                     |
| MonoStack.recs       | Programs.MonoStack.recs       | same                                                                                     |
| MonoStack.nxtSpec    | Programs.MonoStack.nxtSpec    | for any A with Flat A; asks Decided R and Decided s, which hold of every relation in rel |
| MonoStack.prog       | -                             | made by rel_compile from the words of the module; ours is compiled by its package        |

## Rel.Programs.Mss

| rel            | ours                    | statement |
|----------------|-------------------------|-----------|
| Mss.zero       | Programs.Mss.zero       | same      |
| Mss.segment    | Programs.Mss.segment    | same      |
| Mss.mss        | Programs.Mss.mss        | same      |
| Mss.oplus      | Programs.Mss.oplus      | same      |
| Mss.g          | Programs.Mss.g          | same      |
| Mss.w          | Programs.Mss.w          | same      |
| Mss.shape      | Programs.Mss.shape      | same      |
| Mss.mssShape   | Programs.Mss.mssShape   | same      |
| Mss.fused      | Programs.Mss.fused      | same      |
| Mss.greedy     | Programs.Mss.greedy     | same      |
| Mss.scan       | Programs.Mss.scan       | same      |
| Mss.greedyScan | Programs.Mss.greedyScan | same      |
| Mss.x          | Programs.Mss.x          | same      |
| Mss.xMss       | Programs.Mss.xMss       | same      |
| Mss.xScan      | Programs.Mss.xScan      | same      |
| Mss.xShape     | Programs.Mss.xShape     | same      |
| Mss.xFused     | Programs.Mss.xFused     | same      |
| Mss.xGreedy    | Programs.Mss.xGreedy    | same      |
| Mss.small      | Programs.Mss.small      | same      |
| Mss.smallMss   | Programs.Mss.smallMss   | same      |
| Mss.smallScan  | Programs.Mss.smallScan  | same      |
| Mss.y          | Programs.Mss.y          | same      |
| Mss.yMss       | Programs.Mss.yMss       | same      |
| Mss.yShape     | Programs.Mss.yShape     | same      |
| Mss.yScan      | Programs.Mss.yScan      | same      |
| Mss.yFused     | Programs.Mss.yFused     | same      |
| Mss.yGreedy    | Programs.Mss.yGreedy    | same      |
| Mss.z          | Programs.Mss.z          | same      |
| Mss.zMss       | Programs.Mss.zMss       | same      |
| Mss.zScan      | Programs.Mss.zScan      | same      |
| Mss.zFused     | Programs.Mss.zFused     | same      |
| Mss.zGreedy    | Programs.Mss.zGreedy    | same      |
| Mss.safe       | Programs.Mss.safe       | same      |

## Rel.Programs.Mss.Compile

| rel      | ours | statement                                                                         |
|----------|------|-----------------------------------------------------------------------------------|
| Mss.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                      | ours                 | how                                                                                                                 |
|------------------------------------------------------------------------------------------------------------|----------------------|---------------------------------------------------------------------------------------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Programs.Mss                                                     | mss_demo/src/main.rt | the run fails where the sum leaves the 64 bits; the text of the error is of rel's evaluator                         |
| #guard (prog.xMss.map Tab.toList).toOption == some [(0, 14), (1, 9), (2, 0), (3, 3), (4, 0)]               | mss_demo/src/main.rt | asserted                                                                                                            |
| #guard (prog.xScan.map Tab.toList).toOption == some [(0, 14), (1, 9), (2, 0), (3, 3), (4, 0)]              | mss_demo/src/main.rt | asserted                                                                                                            |
| #guard (prog.xShape.map Tab.toList).toOption == some [(0, 14), (1, 9), (2, 0), (3, 3), (4, 0)]             | mss_demo/src/main.rt | asserted                                                                                                            |
| #guard (prog.xFused.map Tab.toList).toOption == some [(0, 14), (1, 9), (2, 0), (3, 3), (4, 0)]             | -                    | not run: a step of the derivation, with 2^n sums; shapeFused of mss/proofs/Derivation.antt proves it equal to shape |
| #guard (prog.xGreedy.map Tab.toList).toOption == some [(0, 14), (1, 9), (2, 0), (3, 3), (4, 0)]            | mss_demo/src/main.rt | asserted                                                                                                            |
| #guard (prog.zMss.map Tab.toList).toOption == some [(0, 7378697629483820640), (1, 6917529027641081850)]    | mss_demo/src/main.rt | asserted                                                                                                            |
| #guard (prog.zScan.map Tab.toList).toOption == some [(0, 7378697629483820640), (1, 6917529027641081850)]   | mss_demo/src/main.rt | asserted                                                                                                            |
| #guard (prog.zFused.map Tab.toList).toOption == some [(0, 7378697629483820640), (1, 6917529027641081850)]  | -                    | not run: a step of the derivation, with 2^n sums; shapeFused of mss/proofs/Derivation.antt proves it equal to shape |
| #guard (prog.zGreedy.map Tab.toList).toOption == some [(0, 7378697629483820640), (1, 6917529027641081850)] | mss_demo/src/main.rt | asserted                                                                                                            |

## Rel.Programs.OddEvenJump

| rel                      | ours                         | statement                                                                         |
|--------------------------|------------------------------|-----------------------------------------------------------------------------------|
| OddEvenJump.I            | Programs.OddEvenJump.I       | same                                                                              |
| OddEvenJump.I.U          | -                            | no program or proof of ours reads this order; it is that of long                  |
| OddEvenJump.A            | Programs.OddEvenJump.A       | same                                                                              |
| OddEvenJump.Cnt          | Programs.OddEvenJump.Cnt     | same                                                                              |
| OddEvenJump.zero         | Programs.OddEvenJump.zero    | same                                                                              |
| OddEvenJump.neg          | Programs.OddEvenJump.neg     | same                                                                              |
| OddEvenJump.cand         | Programs.OddEvenJump.cand    | same                                                                              |
| OddEvenJump.keyLt        | Programs.OddEvenJump.keyLt   | same                                                                              |
| OddEvenJump.candLex      | Programs.OddEvenJump.candLex | same                                                                              |
| OddEvenJump.keyLtRan     | -                            | the jump is said by keyLt, so no proof of ours needs it                           |
| OddEvenJump.ascTransport | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.jump         | Programs.OddEvenJump.jump    | the least candidate by keyLt, which is what candLex and lamEstLex say of rel's    |
| OddEvenJump.final        | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.idx          | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.pass         | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.step         | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.good         | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.spec         | Programs.OddEvenJump.spec    | the same number, said with star; rel has a fold over the indices                  |
| OddEvenJump.oej          | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.jumpNxt      | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.specOej      | -                            | our specification says it with star, and the program goes back along the jumps    |
| OddEvenJump.a0           | Programs.OddEvenJump.a0      | same                                                                              |
| OddEvenJump.spec0        | Programs.OddEvenJump.spec0   | same                                                                              |
| OddEvenJump.prog0        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a1           | Programs.OddEvenJump.a1      | same                                                                              |
| OddEvenJump.spec1        | Programs.OddEvenJump.spec1   | same                                                                              |
| OddEvenJump.prog1        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a2           | Programs.OddEvenJump.a2      | same                                                                              |
| OddEvenJump.spec2        | Programs.OddEvenJump.spec2   | same                                                                              |
| OddEvenJump.prog2        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a3           | Programs.OddEvenJump.a3      | same                                                                              |
| OddEvenJump.spec3        | Programs.OddEvenJump.spec3   | same                                                                              |
| OddEvenJump.prog3        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a4           | Programs.OddEvenJump.a4      | same                                                                              |
| OddEvenJump.spec4        | Programs.OddEvenJump.spec4   | same                                                                              |
| OddEvenJump.prog4        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a5           | Programs.OddEvenJump.a5      | same                                                                              |
| OddEvenJump.spec5        | Programs.OddEvenJump.spec5   | same                                                                              |
| OddEvenJump.prog5        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a6           | Programs.OddEvenJump.a6      | same                                                                              |
| OddEvenJump.spec6        | Programs.OddEvenJump.spec6   | same                                                                              |
| OddEvenJump.prog6        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a7           | Programs.OddEvenJump.a7      | same                                                                              |
| OddEvenJump.spec7        | Programs.OddEvenJump.spec7   | same                                                                              |
| OddEvenJump.prog7        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a8           | Programs.OddEvenJump.a8      | same                                                                              |
| OddEvenJump.spec8        | Programs.OddEvenJump.spec8   | same                                                                              |
| OddEvenJump.prog8        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a9           | Programs.OddEvenJump.a9      | same                                                                              |
| OddEvenJump.spec9        | Programs.OddEvenJump.spec9   | same                                                                              |
| OddEvenJump.prog9        | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a10          | Programs.OddEvenJump.a10     | same                                                                              |
| OddEvenJump.spec10       | Programs.OddEvenJump.spec10  | same                                                                              |
| OddEvenJump.prog10       | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.a11          | Programs.OddEvenJump.a11     | same                                                                              |
| OddEvenJump.spec11       | Programs.OddEvenJump.spec11  | same                                                                              |
| OddEvenJump.prog11       | -                            | the typed program of the same name meets the specification                        |
| OddEvenJump.prog         | -                            | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                          | ours                    | how      |
|----------------------------------------------------------------|-------------------------|----------|
| #guard (prog.spec0.map Tab.toList).toOption == some [((), 2)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog0.map Tab.toList).toOption == some [((), 2)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec1.map Tab.toList).toOption == some [((), 3)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog1.map Tab.toList).toOption == some [((), 3)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec2.map Tab.toList).toOption == some [((), 3)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog2.map Tab.toList).toOption == some [((), 3)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec3.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog3.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec4.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog4.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec5.map Tab.toList).toOption == some [((), 1)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog5.map Tab.toList).toOption == some [((), 1)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec6.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog6.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec7.map Tab.toList).toOption == some [((), 3)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog7.map Tab.toList).toOption == some [((), 3)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec8.map Tab.toList).toOption == some [((), 6)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog8.map Tab.toList).toOption == some [((), 6)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec9.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog9.map Tab.toList).toOption == some [((), 4)]  | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec10.map Tab.toList).toOption == some [((), 2)] | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog10.map Tab.toList).toOption == some [((), 2)] | greedy_demo/src/main.rt | asserted |
| #guard (prog.spec11.map Tab.toList).toOption == some [((), 6)] | greedy_demo/src/main.rt | asserted |
| #guard (prog.prog11.map Tab.toList).toOption == some [((), 6)] | greedy_demo/src/main.rt | asserted |

## Rel.Programs.Paragraph

| rel                 | ours                               | statement                                                                                                |
|---------------------|------------------------------------|----------------------------------------------------------------------------------------------------------|
| Paragraph.Line      | Programs.Paragraph.Line            | same                                                                                                     |
| Paragraph.Para      | Programs.Paragraph.Para            | same                                                                                                     |
| Paragraph.start     | Programs.Aop.A8_5_Paragraph.start  | same                                                                                                     |
| Paragraph.new       | Programs.Aop.A8_5_Paragraph.new    | same                                                                                                     |
| Paragraph.glue      | Programs.Aop.A8_5_Paragraph.glue   | same                                                                                                     |
| Paragraph.head      | Programs.Aop.A8_5_Paragraph.head   | same                                                                                                     |
| Paragraph.spec      | Programs.Aop.A8_5_Paragraph.placed | the step of the fold; our specification is fill, that every line fits                                    |
| Paragraph.step      | Programs.Aop.A8_5_Paragraph.step   | same                                                                                                     |
| Paragraph.paragraph | -                                  | a step of rel's slower program; ours carries the widths and the wastes                                   |
| Paragraph.Num       | Programs.Paragraph.Num             | same                                                                                                     |
| Paragraph.Num.U     | Programs.Paragraph.Num-U           | same                                                                                                     |
| Paragraph.Word      | Programs.Paragraph.Word            | same                                                                                                     |
| Paragraph.X         | Programs.Paragraph.X               | same                                                                                                     |
| Paragraph.len       | Programs.Paragraph.len             | same                                                                                                     |
| Paragraph.zero      | Programs.Paragraph.zero            | same                                                                                                     |
| Paragraph.one       | Programs.Paragraph.one             | same                                                                                                     |
| Paragraph.w         | Programs.Paragraph.w               | same                                                                                                     |
| Paragraph.width     | Programs.Paragraph.width           | same                                                                                                     |
| Paragraph.white     | Programs.Paragraph.white           | same                                                                                                     |
| Paragraph.waste     | Programs.Paragraph.waste           | same                                                                                                     |
| Paragraph.ok        | Programs.Paragraph.Carried.ok      | same                                                                                                     |
| Paragraph.R         | Programs.Paragraph.R               | same                                                                                                     |
| Paragraph.Q         | -                                  | a step of rel's slower program; ours carries the widths and the wastes                                   |
| Paragraph.s         | Programs.Paragraph.s               | the words of the paragraph are X's and every line fits; Carried.reached-is says that the fold gives them |
| Paragraph.para      | Programs.Paragraph.Carried.para    | the one with the widths and the wastes carried, proved to meet s                                         |
| Paragraph.lens      | Programs.Paragraph.lens            | same                                                                                                     |
| Paragraph.widthX    | Programs.Paragraph.widthX          | same                                                                                                     |
| Paragraph.paras     | -                                  | a step of rel's slower program; ours carries the widths and the wastes                                   |
| Paragraph.wastes    | Programs.Paragraph.wastes          | of the paragraphs whose lines all fit                                                                    |
| Paragraph.fits      | Programs.Paragraph.fits            | a test of one line; rel's lists the paragraphs whose first line fits                                     |
| Paragraph.steps     | -                                  | a step of rel's slower program; ours carries the widths and the wastes                                   |
| Paragraph.white1    | Programs.Paragraph.white1          | same                                                                                                     |

## Rel.Programs.Paragraph.Compile

| rel            | ours | statement                                                                         |
|----------------|------|-----------------------------------------------------------------------------------|
| Paragraph.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how      |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (prog.lens.map Tab.toList).toOption == some [((), [1, 2, 1, 3])]                                                  | greedy_demo/src/main.rt | asserted |
| #guard (prog.widthX.map Tab.toList).toOption == some [((), 10)]                                                          | greedy_demo/src/main.rt | asserted |
| #guard (prog.wastes.map (·.toList.map (·.2.2))).toOption == some [41, 25, 17, 16, 17, 1, 1, 0]                           | greedy_demo/src/main.rt | asserted |
| #guard (prog.fits.map (·.toList.map fun r => r.2.1.map (·.1))).toOption == some [[[0], [1], [2], [3]], [[0], [1], [2, 3… | greedy_demo/src/main.rt | asserted |
| #guard (prog.white1.map Tab.toList).toOption == some [((), 16)]                                                          | greedy_demo/src/main.rt | asserted |
| #guard (prog.para.map (·.toList.map fun r => r.2.1.map (·.1))).toOption == some [[[0, 1], [2, 3]]]                       | greedy_demo/src/main.rt | asserted |
| #guard (do let a ← prog.s; let b ← prog.para; pure (a.toList == b.toList)) == .ok true                                   | greedy_demo/src/main.rt | asserted |
| #guard (prog.steps.map (·.toList.map fun r => r.2.map fun p => p.1.map (·.1))).toOption == some [[[[0], [1], [2], [3]],… | greedy_demo/src/main.rt | asserted |

## Rel.Programs.PartyCalc

| rel                       | ours                            | statement                                           |
|---------------------------|---------------------------------|-----------------------------------------------------|
| companyParty.E            | Programs.PartyCalc.E            | same                                                |
| companyParty.E.U          | Programs.PartyCalc.E-U          | same                                                |
| companyParty.N            | Programs.PartyCalc.N            | same                                                |
| companyParty.N.U          | Programs.PartyCalc.N-U          | same                                                |
| companyParty.boss         | Programs.PartyCalc.boss         | same                                                |
| companyParty.rating       | Programs.PartyCalc.rating       | same                                                |
| companyParty.under        | Programs.PartyCalc.under        | same                                                |
| companyParty.kids         | Programs.PartyCalc.kids         | same                                                |
| companyParty.cost         | Programs.PartyCalc.cost         | same                                                |
| companyParty.R            | Programs.PartyCalc.R            | same                                                |
| companyParty.choose       | Programs.PartyCalc.choose       | same                                                |
| companyParty.incl         | Programs.PartyCalc.incl         | same                                                |
| companyParty.exclude      | Programs.PartyCalc.exclude      | same                                                |
| companyParty.S            | Programs.PartyCalc.S            | same                                                |
| companyParty.fold         | Programs.PartyCalc.fold         | same                                                |
| companyParty.party        | Programs.PartyCalc.folded       | the fold; our party is the specification            |
| companyParty.best         | Programs.PartyCalc.folded-best  | the best of the fold; our best is the specification |
| companyParty.exclude₁     | Programs.PartyCalc.exclude₁     | same                                                |
| companyParty.gfold        | Programs.PartyCalc.gfold        | same                                                |
| companyParty.tally        | Programs.PartyCalc.tally        | same                                                |
| companyParty.c            | Programs.PartyCalc.c            | same                                                |
| companyParty.win          | Programs.PartyCalc.win          | same                                                |
| companyParty.guests       | Programs.PartyCalc.guests       | same                                                |
| companyParty.partySetL    | Programs.PartyCalc.partySetL    | same                                                |
| companyParty.partySetR    | Programs.PartyCalc.partySetR    | said by the name party                              |
| companyParty.bossSimple   | Programs.PartyCalc.bossSimple   | same                                                |
| companyParty.partyDom     | Programs.PartyCalc.partyDom     | same                                                |
| companyParty.gfoldBest    | Programs.PartyCalc.gfoldBest    | same                                                |
| companyParty.guestsBest   | Programs.PartyCalc.guestsBest   | same                                                |
| companyParty.cMaxL        | Programs.PartyCalc.cMaxL        | same                                                |
| companyParty.cMaxR        | Programs.PartyCalc.cMaxR        | same                                                |
| companyParty.ratingSimple | Programs.PartyCalc.ratingSimple | same                                                |
| companyParty.bossIn       | Programs.PartyCalc.bossIn       | same                                                |
| companyParty.partyLam     | Programs.PartyCalc.partyLam     | same                                                |
| companyParty.partyCost    | Programs.PartyCalc.partyCost    | same                                                |
| companyParty.guestsSet    | Programs.PartyCalc.guestsSet    | same                                                |
| companyParty.root         | Programs.PartyCalc.root         | same                                                |
| companyParty.rootBest     | Programs.PartyCalc.rootBest     | same                                                |
| companyParty.rootCost     | Programs.PartyCalc.rootCost     | same                                                |

## Rel.Programs.PartyCalc.Compile

| rel               | ours | statement                                                                         |
|-------------------|------|-----------------------------------------------------------------------------------|
| companyParty.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how      |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard (prog.partySetL.map Tab.toList).toOption.isSome && prog.partySetL.map Tab.toList == prog.partySetR.map Tab.toList | greedy_demo/src/main.rt | asserted |
| #guard (prog.bossSimple.map Tab.toList).toOption == some []                                                              | greedy_demo/src/main.rt | asserted |
| #guard (prog.partyDom.map Tab.toList).toOption == some []                                                                | greedy_demo/src/main.rt | asserted |
| #guard (prog.gfoldBest.map Tab.toList).toOption == some []                                                               | greedy_demo/src/main.rt | asserted |
| #guard (prog.guestsBest.map Tab.toList).toOption == some []                                                              | greedy_demo/src/main.rt | asserted |
| #guard (prog.cMaxL.map Tab.toList).toOption.isSome && prog.cMaxL.map Tab.toList == prog.cMaxR.map Tab.toList             | greedy_demo/src/main.rt | asserted |
| #guard (prog.ratingSimple.map Tab.toList).toOption == some []                                                            | greedy_demo/src/main.rt | asserted |
| #guard (prog.bossIn.map Tab.toList).toOption == some []                                                                  | greedy_demo/src/main.rt | asserted |
| #guard (prog.partyLam.map Tab.toList).toOption == some []                                                                | greedy_demo/src/main.rt | asserted |
| #guard (prog.partyCost.map Tab.toList).toOption == some []                                                               | greedy_demo/src/main.rt | asserted |
| #guard (prog.guestsSet.map Tab.toList).toOption == some []                                                               | greedy_demo/src/main.rt | asserted |
| #guard (prog.rootBest.map Tab.toList).toOption == some [(0, [0, 3, 4, 5])]                                               | greedy_demo/src/main.rt | asserted |
| #guard (prog.rootCost.map Tab.toList).toOption == some [(0, 17)]                                                         | greedy_demo/src/main.rt | asserted |

## Rel.Programs.Prefix

| rel                   | ours                       | statement                                                                         |
|-----------------------|----------------------------|-----------------------------------------------------------------------------------|
| prefixCata.N          | Programs.Prefix.N          | same                                                                              |
| prefixCata.x          | Programs.Prefix.x          | same                                                                              |
| prefixCata.e          | Programs.Prefix.e          | same                                                                              |
| prefixCata.prefixC    | Programs.Prefix.prefixC    | same                                                                              |
| prefixCata.prefixFold | Programs.Prefix.prefixFold | same                                                                              |
| prefixCata.xC         | Programs.Prefix.xC         | same                                                                              |
| prefixCata.prog       | -                          | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                     | ours                    | how      |
|-------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard prog.xC.map Tab.toList == .ok [((), []), ((), [3]), ((), [3, 1]), ((), [3, 1, 2])] | prefix_demo/src/main.rt | asserted |

## Rel.Programs.Prelude.Lean

| rel                        | ours                              | statement                                                  |
|----------------------------|-----------------------------------|------------------------------------------------------------|
| Rel.Prelude.pull           | Programs.Prelude.Words.pull       | same                                                       |
| Rel.Prelude.any            | Programs.Prelude.Words.any        | same                                                       |
| Rel.Prelude.all            | Programs.Prelude.Words.all        | same                                                       |
| Rel.Prelude.nil            | Programs.Prelude.Words.nil        | same                                                       |
| Rel.Prelude.τ              | Programs.Prelude.Words.τ          | same                                                       |
| Rel.Prelude.front          | Programs.Prelude.Words.front      | same                                                       |
| Rel.Prelude.foldI          | Programs.Prelude.Words.foldI      | same                                                       |
| Rel.Prelude.loop           | Programs.Prelude.Words.loop       | same                                                       |
| Rel.Prelude.length         | Programs.Prelude.Words.length     | same                                                       |
| Rel.Prelude.ne             | Programs.Prelude.Words.ne         | same                                                       |
| Rel.Prelude.add            | Programs.Prelude.Words.add        | same                                                       |
| Rel.Prelude.cor            | Programs.Prelude.Words.cor        | same                                                       |
| Rel.Prelude.flat           | Programs.Prelude.Words.flat       | same                                                       |
| Rel.Prelude.In             | Programs.Prelude.Words.In         | same                                                       |
| Rel.Prelude.star           | Programs.Prelude.Words.star       | same                                                       |
| Rel.Prelude.est            | Programs.Prelude.Words.est        | same                                                       |
| Rel.Prelude.iasc           | Programs.Prelude.Words.iasc       | same                                                       |
| Rel.Prelude.asc            | Programs.Prelude.Words.asc        | same                                                       |
| Rel.Prelude.iasc_count     | Lang.Laws.Iasc.iasc_count         | asks Decided (dom c), which holds of every relation in rel |
| Rel.Prelude.iasc_perm      | Lang.Laws.Iasc.iasc_perm          | same                                                       |
| Rel.Prelude.iasc_iasc_perm | -                                 | no proof of ours uses it                                   |
| Rel.Prelude.asc_corefl     | Lang.Laws.Iasc.asc_corefl         | same                                                       |
| Rel.Prelude.iasc_isPerm    | Lang.Laws.Iasc.iasc_isPerm        | same                                                       |
| Rel.Prelude.iasc_iasc      | -                                 | no proof of ours uses it                                   |
| Rel.Prelude.iasc_simple    | Programs.Prelude.Iasc.iasc_simple | without rel's bound on dom c                               |
| Rel.Prelude.iasc_inj       | Programs.Prelude.Iasc.iasc_inj    | without rel's bound on dom c                               |
| Rel.Prelude.iasc_count_ran | Lang.Laws.Iasc.iasc_count_ran     | same                                                       |
| Rel.Prelude.iasc_key       | -                                 | no proof of ours uses it                                   |
| Rel.Prelude.unenum         | Programs.Prelude.Words.unenum     | same                                                       |
| Rel.Prelude.rank           | Programs.Prelude.Words.rank       | same                                                       |
| Rel.Prelude.cat            | Programs.Prelude.Words.cat        | same                                                       |
| Rel.Prelude.snoc           | Programs.Prelude.Words.snoc       | same                                                       |
| Rel.Prelude.cpl            | Programs.Prelude.Words.cpl        | same                                                       |
| Rel.Prelude.cpF            | Programs.Prelude.Words.cpF        | same                                                       |
| Rel.Prelude.fold1          | Programs.Prelude.Words.fold1      | same                                                       |
| Rel.Prelude.nonEmpty       | Programs.Prelude.Words.nonEmpty   | same                                                       |
| Rel.Prelude.prefix         | Programs.Prelude.Words.prefix     | same                                                       |
| Rel.Prelude.suffix         | Programs.Prelude.Words.suffix     | same                                                       |
| Rel.Prelude.last           | Programs.Prelude.Words.last       | same                                                       |
| Rel.Prelude.tail           | Programs.Prelude.Words.tail       | same                                                       |
| Rel.Prelude.sized          | Programs.Prelude.Words.sized      | same                                                       |
| Rel.Prelude.split          | Programs.Prelude.Words.split      | same                                                       |
| Rel.Prelude.rsplit         | Programs.Prelude.Words.rsplit     | same                                                       |
| Rel.Prelude.take           | Programs.Prelude.Words.take       | same                                                       |
| Rel.Prelude.drop           | Programs.Prelude.Words.drop       | same                                                       |
| Rel.Prelude.rtake          | Programs.Prelude.Words.rtake      | same                                                       |
| Rel.Prelude.rdrop          | Programs.Prelude.Words.rdrop      | same                                                       |
| Rel.Prelude.inits          | Programs.Prelude.Words.inits      | same                                                       |
| Rel.Prelude.setify         | Programs.Prelude.Words.setify     | same                                                       |
| Rel.Prelude.snag           | Programs.Prelude.Words.snag       | same                                                       |
| Rel.Prelude.estSet         | Lang.Laws.Est.estSet              | same                                                       |
| Rel.Prelude.estList        | Programs.Prelude.Words.estList    | same                                                       |
| Rel.Prelude.cup            | Programs.Prelude.Words.cup        | same                                                       |
| Rel.Prelude.union          | Programs.Prelude.Words.union      | same                                                       |
| Rel.Prelude.P              | Lang.Hom.mapP                     | same                                                       |
| Rel.Prelude.lplus          | Programs.Prelude.Words.lplus      | same                                                       |
| Rel.Prelude.N              | Programs.Prelude.Words.N          | same                                                       |
| Rel.Prelude.zipN           | Programs.Prelude.Words.zipN       | same                                                       |
| Rel.Prelude.zipF           | Programs.Prelude.Words.zipF       | same                                                       |
| Rel.Prelude.setInsert      | Programs.Prelude.Words.setInsert  | same                                                       |
| Rel.Prelude.trans          | Programs.Prelude.Words.trans      | same                                                       |
| Rel.Prelude.cp             | Programs.Prelude.Words.cp         | same                                                       |
| Rel.Prelude.setifyN        | Programs.Prelude.Words.setifyN    | same                                                       |
| Rel.Prelude.concat         | Programs.Prelude.Words.concat     | same                                                       |
| Rel.Prelude.subseq         | Programs.Prelude.Words.subseq     | same                                                       |
| Rel.Prelude.tails          | Programs.Prelude.Words.tails      | same                                                       |
| Rel.Prelude.filter         | Programs.Prelude.Words.filter     | same                                                       |
| Rel.Prelude.nonNull        | Programs.Prelude.Words.nonNull    | same                                                       |
| Rel.Prelude.catMaybes      | Programs.Prelude.Words.catMaybes  | same                                                       |
| Rel.Prelude.sum            | Programs.Prelude.Words.sum        | a sum of floats has another order: other last digits       |
| Rel.Prelude.takewhile      | Programs.Prelude.Words.takewhile  | same                                                       |
| Rel.Prelude.thinL          | Programs.Prelude.Words.thinL      | same                                                       |
| Rel.Prelude.positions      | Programs.Prelude.Words.positions  | same                                                       |
| Rel.Prelude.merge          | Programs.Prelude.Words.merge      | same                                                       |
| Rel.Prelude.perm           | Programs.Prelude.Words.perm       | same                                                       |
| Rel.Prelude.ok             | Programs.Prelude.Words.ok         | same                                                       |
| Rel.Prelude.pairwise       | Programs.Prelude.Words.pairwise   | same                                                       |
| Rel.Prelude.sort           | Programs.Prelude.Words.sort       | same                                                       |
| Rel.Prelude.simple         | Programs.Prelude.Words.simple     | same                                                       |

## Rel.Programs.Prelude.Lean.Compile

| rel                 | ours | statement                                                                         |
|---------------------|------|-----------------------------------------------------------------------------------|
| Rel.Prelude.prelude | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                  | ours | how                                                                           |
|----------------------------------------------------------------------------------------|------|-------------------------------------------------------------------------------|
| #guard_msgs (whitespace := lax) in #rel_compile prelude from Rel.Programs.Prelude.Lean | -    | the words of the prelude that rel's compiler refuses alone, with its messages |

## Rel.Programs.Quicksort

| rel                      | ours                         | statement                                                                         |
|--------------------------|------------------------------|-----------------------------------------------------------------------------------|
| quicksort.N              | Programs.Quicksort.N         | same                                                                              |
| quicksort.x              | Programs.Quicksort.x         | same                                                                              |
| quicksort.y              | Programs.Quicksort.y         | same                                                                              |
| quicksort.z              | Programs.Quicksort.z         | same                                                                              |
| quicksort.e              | Programs.Quicksort.e         | same                                                                              |
| quicksort.join           | Programs.Quicksort.join      | same                                                                              |
| quicksort.check'         | Programs.Quicksort.check'    | same                                                                              |
| quicksort.split          | Programs.Quicksort.split     | same                                                                              |
| quicksort.checkPerm      | Programs.Quicksort.checkPerm | same                                                                              |
| quicksort.baseJoin       | Programs.Quicksort.baseJoin  | same                                                                              |
| quicksort.baseJoinEntire | -                            | no proof of ours uses it                                                          |
| quicksort.splitBase      | Programs.Quicksort.splitBase | same                                                                              |
| quicksort.splitFold      | Programs.Quicksort.splitFold | same                                                                              |
| quicksort.splitCata      | Programs.Quicksort.splitCata | same                                                                              |
| quicksort.step           | Programs.Quicksort.step      | same                                                                              |
| quicksort.splitStep      | Programs.Quicksort.splitStep | same                                                                              |
| quicksort.flatten        | Programs.Quicksort.flatten   | same                                                                              |
| quicksort.qsortRec       | Programs.Quicksort.qsortRec  | same                                                                              |
| quicksort.c              | Programs.Quicksort.c         | same                                                                              |
| quicksort.sort'          | Programs.Quicksort.sort'     | same                                                                              |
| quicksort.C              | Programs.Quicksort.C         | same                                                                              |
| quicksort.D              | Programs.Quicksort.D         | same                                                                              |
| quicksort.xs             | Programs.Quicksort.xs        | same                                                                              |
| quicksort.ys             | Programs.Quicksort.ys        | same                                                                              |
| quicksort.zs             | Programs.Quicksort.zs        | same                                                                              |
| quicksort.es             | Programs.Quicksort.es        | same                                                                              |
| quicksort.graphSort      | Programs.Quicksort.graphSort | same                                                                              |
| quicksort.graphSpec      | Programs.Quicksort.graphSpec | same                                                                              |
| quicksort.prog           | -                            | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                 | ours                       | how                                   |
|-----------------------------------------------------------------------|----------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog                                      | -                          | checks the messages of rel's compiler |
| #guard prog.xs.map Tab.toList == .ok [((), [1, 2, 3])]                | quicksort_demo/src/main.rt | asserted                              |
| #guard prog.ys.map Tab.toList == .ok [((), [1, 2, 2])]                | quicksort_demo/src/main.rt | asserted                              |
| #guard prog.zs.map Tab.toList == .ok [((), [1, 2, 3, 4])]             | quicksort_demo/src/main.rt | asserted                              |
| #guard prog.es.map Tab.toList == .ok [((), [])]                       | quicksort_demo/src/main.rt | asserted                              |
| #guard prog.graphSort.map Tab.toList == prog.graphSpec.map Tab.toList | quicksort_demo/src/main.rt | asserted                              |

## Rel.Programs.RemoveDupLetters

| rel                         | ours                                 | statement                                                                         |
|-----------------------------|--------------------------------------|-----------------------------------------------------------------------------------|
| RemoveDupLetters.A          | Programs.RemoveDupLetters.A          | same                                                                              |
| RemoveDupLetters.cand       | Programs.RemoveDupLetters.cand       | same                                                                              |
| RemoveDupLetters.spec       | Programs.RemoveDupLetters.spec       | same                                                                              |
| RemoveDupLetters.before     | Programs.RemoveDupLetters.before     | same                                                                              |
| RemoveDupLetters.later      | Programs.RemoveDupLetters.later      | same                                                                              |
| RemoveDupLetters.guard      | -                                    | no proof of ours uses it                                                          |
| RemoveDupLetters.Gstep      | Programs.RemoveDupLetters.Gstep      | same                                                                              |
| RemoveDupLetters.above      | Programs.RemoveDupLetters.above      | same                                                                              |
| RemoveDupLetters.pop        | Programs.RemoveDupLetters.pop        | same                                                                              |
| RemoveDupLetters.step       | Programs.RemoveDupLetters.step       | same                                                                              |
| RemoveDupLetters.keep       | Programs.RemoveDupLetters.keep       | same                                                                              |
| RemoveDupLetters.inv        | Programs.RemoveDupLetters.inv        | same                                                                              |
| RemoveDupLetters.cut        | -                                    | no proof of ours uses it                                                          |
| RemoveDupLetters.tops       | -                                    | no proof of ours uses it                                                          |
| RemoveDupLetters.stepDerive | Programs.RemoveDupLetters.stepDerive | same                                                                              |
| RemoveDupLetters.rdl        | Programs.RemoveDupLetters.rdl        | same                                                                              |
| RemoveDupLetters.derive     | Programs.RemoveDupLetters.derive     | same                                                                              |
| RemoveDupLetters.s0         | Programs.RemoveDupLetters.s0         | same                                                                              |
| RemoveDupLetters.prog0      | Programs.RemoveDupLetters.prog0      | same                                                                              |
| RemoveDupLetters.s1         | Programs.RemoveDupLetters.s1         | same                                                                              |
| RemoveDupLetters.prog1      | Programs.RemoveDupLetters.prog1      | same                                                                              |
| RemoveDupLetters.s2         | Programs.RemoveDupLetters.s2         | same                                                                              |
| RemoveDupLetters.prog2      | Programs.RemoveDupLetters.prog2      | same                                                                              |
| RemoveDupLetters.prog       | -                                    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                    | ours                       | how      |
|--------------------------------------------------------------------------|----------------------------|----------|
| #guard (prog.prog0.map Tab.toList).toOption == some [((), [0, 2, 3, 1])] | removedup_demo/src/main.rt | asserted |
| #guard (prog.prog1.map Tab.toList).toOption == some [((), [0, 1, 2])]    | removedup_demo/src/main.rt | asserted |
| #guard (prog.prog2.map Tab.toList).toOption == some [((), [0, 1, 2])]    | removedup_demo/src/main.rt | asserted |

## Rel.Programs.Selsort

| rel               | ours                       | statement                                                                         |
|-------------------|----------------------------|-----------------------------------------------------------------------------------|
| selsort.N         | Programs.Selsort.N         | same                                                                              |
| selsort.x         | Programs.Selsort.x         | same                                                                              |
| selsort.y         | Programs.Selsort.y         | same                                                                              |
| selsort.z         | Programs.Selsort.z         | same                                                                              |
| selsort.e         | Programs.Selsort.e         | same                                                                              |
| selsort.select    | Programs.Selsort.select    | same                                                                              |
| selsort.C         | Programs.Selsort.C         | same                                                                              |
| selsort.X         | Programs.Selsort.X         | same                                                                              |
| selsort.xSpec     | Programs.Selsort.xSpec     | same                                                                              |
| selsort.ySpec     | Programs.Selsort.ySpec     | same                                                                              |
| selsort.zSpec     | Programs.Selsort.zSpec     | same                                                                              |
| selsort.eSpec     | Programs.Selsort.eSpec     | same                                                                              |
| selsort.xX        | Programs.Selsort.xX        | same                                                                              |
| selsort.yX        | Programs.Selsort.yX        | same                                                                              |
| selsort.zX        | Programs.Selsort.zX        | same                                                                              |
| selsort.eX        | Programs.Selsort.eX        | same                                                                              |
| selsort.graphX    | Programs.Selsort.graphX    | same                                                                              |
| selsort.graphSpec | Programs.Selsort.graphSpec | same                                                                              |
| selsort.prog      | -                          | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                              | ours                     | how      |
|--------------------------------------------------------------------|--------------------------|----------|
| #guard prog.xSpec.map Tab.toList == .ok [((), [1, 2, 3])]          | selsort_demo/src/main.rt | asserted |
| #guard prog.ySpec.map Tab.toList == .ok [((), [1, 2, 2])]          | selsort_demo/src/main.rt | asserted |
| #guard prog.zSpec.map Tab.toList == .ok [((), [1, 2, 3, 4, 5])]    | selsort_demo/src/main.rt | asserted |
| #guard prog.eSpec.map Tab.toList == .ok [((), [])]                 | selsort_demo/src/main.rt | asserted |
| #guard prog.xX.map Tab.toList == .ok [((), [1, 2, 3])]             | selsort_demo/src/main.rt | asserted |
| #guard prog.yX.map Tab.toList == .ok [((), [1, 2, 2])]             | selsort_demo/src/main.rt | asserted |
| #guard prog.zX.map Tab.toList == .ok [((), [1, 2, 3, 4, 5])]       | selsort_demo/src/main.rt | asserted |
| #guard prog.eX.map Tab.toList == .ok [((), [])]                    | selsort_demo/src/main.rt | asserted |
| #guard prog.graphX.map Tab.toList == prog.graphSpec.map Tab.toList | selsort_demo/src/main.rt | asserted |

## Rel.Programs.SudokuAC

| rel             | ours                     | statement |
|-----------------|--------------------------|-----------|
| sudokuac.Cell   | Programs.SudokuAC.Cell   | same      |
| sudokuac.Cell.U | Programs.SudokuAC.Cell-U | same      |
| sudokuac.Unit   | Programs.SudokuAC.Unit   | same      |
| sudokuac.D      | Programs.SudokuAC.D      | same      |
| sudokuac.D.U    | Programs.SudokuAC.D-U    | same      |
| sudokuac.unit   | Programs.SudokuAC.unit   | same      |
| sudokuac.g      | Programs.SudokuAC.g      | same      |
| sudokuac.peer   | Programs.SudokuAC.peer   | same      |
| sudokuac.s₀     | Programs.SudokuAC.s₀     | same      |
| sudokuac.s      | Programs.SudokuAC.s      | same      |
| sudokuac.sol    | Programs.SudokuAC.sol    | same      |
| sudokuac.sFix   | Programs.SudokuAC.sFix   | same      |

## Rel.Programs.SudokuAC.Compile

| rel           | ours | statement                                                                         |
|---------------|------|-----------------------------------------------------------------------------------|
| sudokuac.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                      | ours                    | how      |
|----------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard match prog.g, prog.s with \| .ok a, .ok b => a.toList.all b.toList.contains \| _, _ => false                        | sudoku_demo/src/main.rt | asserted |
| #guard match prog.s, prog.sol with \| .ok a, .ok b => a.toList.all b.toList.contains && b.toList.all a.toList.contains \|… | sudoku_demo/src/main.rt | asserted |

## Rel.Programs.SudokuPC

| rel              | ours                      | statement                                                                         |
|------------------|---------------------------|-----------------------------------------------------------------------------------|
| sudokupc.Cell    | Programs.SudokuPC.Cell    | same                                                                              |
| sudokupc.Cell.U  | Programs.SudokuPC.Cell-U  | same                                                                              |
| sudokupc.Unit    | Programs.SudokuPC.Unit    | same                                                                              |
| sudokupc.Unit.U  | Programs.SudokuPC.Unit-U  | same                                                                              |
| sudokupc.D       | Programs.SudokuPC.D       | same                                                                              |
| sudokupc.D.U     | Programs.SudokuPC.D-U     | same                                                                              |
| sudokupc.unit    | Programs.SudokuPC.unit    | same                                                                              |
| sudokupc.g       | Programs.SudokuPC.g       | same                                                                              |
| sudokupc.peer    | Programs.SudokuPC.peer    | same                                                                              |
| sudokupc.s₀      | Programs.SudokuPC.s₀      | same                                                                              |
| sudokupc.s       | Programs.SudokuPC.s       | same                                                                              |
| sudokupc.rows    | Programs.SudokuPC.rows    | same                                                                              |
| sudokupc.cols    | Programs.SudokuPC.cols    | same                                                                              |
| sudokupc.boxes   | Programs.SudokuPC.boxes   | same                                                                              |
| sudokupc.row     | Programs.SudokuPC.row     | same                                                                              |
| sudokupc.col     | Programs.SudokuPC.col     | same                                                                              |
| sudokupc.box     | Programs.SudokuPC.box     | same                                                                              |
| sudokupc.nonpeer | Programs.SudokuPC.nonpeer | same                                                                              |
| sudokupc.K₀      | Programs.SudokuPC.K₀      | same                                                                              |
| sudokupc.sup     | Programs.SudokuPC.sup     | same                                                                              |
| sudokupc.pc      | Programs.SudokuPC.pc      | same                                                                              |
| sudokupc.K       | Programs.SudokuPC.K       | same                                                                              |
| sudokupc.s'      | Programs.SudokuPC.s'      | same                                                                              |
| sudokupc.prog    | -                         | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how                                   |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog                                                                                         | -                       | checks the messages of rel's compiler |
| #guard (prog.nonpeer.map fun t => t.toList.length).toOption == some 128                                                  | sudoku_demo/src/main.rt | asserted                              |
| #guard match prog.s', prog.s with \| .ok a, .ok b => a.toList.all b.toList.contains \| _, _ => false                     | sudoku_demo/src/main.rt | asserted                              |
| #guard (prog.s.map Tab.toList).toOption.any fun l => l.length == 38 && ([(0,4),(1,2),(1,3),(2,1),(2,2),(2,3),(3,1),(3,2… | sudoku_demo/src/main.rt | asserted                              |
| #guard (prog.s'.map Tab.toList).toOption.any fun l => l.length == 30 && ([(0,4),(1,2),(1,3),(2,1),(2,2),(2,3),(3,1),(3,… | sudoku_demo/src/main.rt | asserted                              |

## Rel.Programs.Tardy

| rel             | ours                     | statement                                                                         |
|-----------------|--------------------------|-----------------------------------------------------------------------------------|
| tardy.Num       | Programs.Tardy.Num       | same                                                                              |
| tardy.Num.U     | Programs.Tardy.Num-U     | same                                                                              |
| tardy.Job       | Programs.Tardy.Job       | same                                                                              |
| tardy.K         | Programs.Tardy.K         | same                                                                              |
| tardy.K.U       | Programs.Tardy.K-U       | same                                                                              |
| tardy.K.a       | Programs.Tardy.K-a       | same                                                                              |
| tardy.K.b       | Programs.Tardy.K-b       | same                                                                              |
| tardy.X         | Programs.Tardy.X         | same                                                                              |
| tardy.ct        | Programs.Tardy.ct        | same                                                                              |
| tardy.dt        | Programs.Tardy.dt        | same                                                                              |
| tardy.wt        | Programs.Tardy.wt        | same                                                                              |
| tardy.ctsum     | Programs.Tardy.ctsum     | same                                                                              |
| tardy.penalty   | Programs.Tardy.penalty   | same                                                                              |
| tardy.bmax      | Programs.Tardy.bmax      | same                                                                              |
| tardy.costStep  | Programs.Tardy.costStep  | same                                                                              |
| tardy.cost      | Programs.Tardy.cost      | same                                                                              |
| tardy.cands     | Programs.Tardy.cands     | same                                                                              |
| tardy.pick      | Programs.Tardy.pick      | same                                                                              |
| tardy.pens      | Programs.Tardy.pens      | same                                                                              |
| tardy.chosen    | Programs.Tardy.chosen    | same                                                                              |
| tardy.schedCost | Programs.Tardy.schedCost | same                                                                              |
| tardy.prog      | -                        | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                | ours                    | how      |
|------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard prog.pens.map Tab.toList == .ok [(K.a, (0, 3)), (K.a, (1, 2)), (K.a, (2, 0)), (K.b, (0, -1))] | greedy_demo/src/main.rt | asserted |
| #guard prog.chosen.map Tab.toList == .ok [(K.a, ([0, 1], 2)), (K.b, ([], 0))]                        | greedy_demo/src/main.rt | asserted |
| #guard prog.schedCost.map Tab.toList == .ok [(K.a, 1), (K.b, 0)]                                     | greedy_demo/src/main.rt | asserted |

## Rel.Programs.Tex

| rel            | ours                    | statement                                                                         |
|----------------|-------------------------|-----------------------------------------------------------------------------------|
| tex.Num        | Programs.Tex.Num        | same                                                                              |
| tex.Real       | Programs.Tex.Real       | same                                                                              |
| tex.Interval   | Programs.Tex.Interval   | same                                                                              |
| tex.K          | Programs.Tex.K          | same                                                                              |
| tex.K.U        | -                       | no proof of ours uses it                                                          |
| tex.zeroN      | Programs.Tex.zeroN      | same                                                                              |
| tex.oneN       | Programs.Tex.oneN       | same                                                                              |
| tex.two        | Programs.Tex.two        | same                                                                              |
| tex.ten        | Programs.Tex.ten        | same                                                                              |
| tex.w          | Programs.Tex.w          | same                                                                              |
| tex.lt         | Programs.Tex.lt         | same                                                                              |
| tex.zero       | Programs.Tex.zero       | same                                                                              |
| tex.shift      | Programs.Tex.shift      | same                                                                              |
| tex.val        | Programs.Tex.val        | same                                                                              |
| tex.Ix         | Programs.Tex.Ix         | same                                                                              |
| tex.thirteen   | Programs.Tex.thirteen   | same                                                                              |
| tex.start      | Programs.Tex.start      | same                                                                              |
| tex.interval   | Programs.Tex.interval   | same                                                                              |
| tex.iv         | Programs.Tex.iv         | same                                                                              |
| tex.inT        | Programs.Tex.inT        | same                                                                              |
| tex.inrange    | Programs.Tex.inrange    | same                                                                              |
| tex.round      | Programs.Tex.round      | same                                                                              |
| tex.lens       | Programs.Tex.lens       | same                                                                              |
| tex.digit      | Programs.Tex.digit      | same                                                                              |
| tex.Dec        | Programs.Tex.Dec        | same                                                                              |
| tex.intern     | Programs.Tex.intern     | same                                                                              |
| tex.stopT      | Programs.Tex.stopT      | same                                                                              |
| tex.back       | Programs.Tex.back       | same                                                                              |
| tex.unstep     | Programs.Tex.unstep     | same                                                                              |
| tex.T          | Programs.Tex.T          | same                                                                              |
| tex.Q          | Programs.Tex.Q          | same                                                                              |
| tex.wid        | Programs.Tex.wid        | same                                                                              |
| tex.P          | Programs.Tex.P          | same                                                                              |
| tex.Len        | Programs.Tex.Len        | same                                                                              |
| tex.Len.U      | Programs.Tex.Len-U      | same                                                                              |
| tex.St         | Programs.Tex.St         | same                                                                              |
| tex.dig        | Programs.Tex.dig        | same                                                                              |
| tex.sub        | Programs.Tex.sub        | same                                                                              |
| tex.next       | Programs.Tex.next       | same                                                                              |
| tex.stop       | Programs.Tex.stop       | same                                                                              |
| tex.step       | Programs.Tex.step       | same                                                                              |
| tex.fuel       | Programs.Tex.fuel       | same                                                                              |
| tex.extern     | Programs.Tex.extern     | same                                                                              |
| tex.X          | Programs.Tex.X          | same                                                                              |
| tex.cands      | Programs.Tex.cands      | same                                                                              |
| tex.spec       | Programs.Tex.spec       | same                                                                              |
| tex.run        | Programs.Tex.run        | same                                                                              |
| tex.ex         | Programs.Tex.ex         | same                                                                              |
| tex.exVal      | Programs.Tex.exVal      | same                                                                              |
| tex.exInterval | Programs.Tex.exInterval | same                                                                              |
| tex.exT        | Programs.Tex.exT        | same                                                                              |
| tex.final      | Programs.Tex.final      | same                                                                              |
| tex.prog       | -                       | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how      |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|----------|
| #guard prog.exVal.map Tab.toList == .ok [(0, (125, 1000)), (1, (1, 10)), (2, (5, 10)), (3, (0, 1))]                      | greedy_demo/src/main.rt | asserted |
| #guard prog.exInterval.map Tab.toList == .ok [(0, ((16383, 16385), 13)), (1, ((13107, 13109), 13)), (2, ((65535, 65537)… | greedy_demo/src/main.rt | asserted |
| #guard (do let a ← prog.exT; pure ((a.toList : List (Int64 × (Unit ⊕ (Int64 × ((Int64 × Int64) × Int64))))) == [(0, Sum… | greedy_demo/src/main.rt | asserted |
| #guard prog.run.map Tab.toList == prog.spec.map Tab.toList                                                               | greedy_demo/src/main.rt | asserted |
| #guard prog.run.map Tab.toList == .ok [(0, [1, 2, 5]), (1, [1]), (2, [5]), (3, [])]                                      | greedy_demo/src/main.rt | asserted |
| #guard prog.final.map Tab.toList == .ok [(0, (-1000, 1000)), (1, (-2, 18)), (2, (-10, 10)), (3, (-1, 1))]                | greedy_demo/src/main.rt | asserted |

## Rel.Programs.Wumpus

| rel               | ours                       | statement |
|-------------------|----------------------------|-----------|
| wumpus.C          | Programs.Wumpus.C          | same      |
| wumpus.C.U        | Programs.Wumpus.C-U        | same      |
| wumpus.N          | Programs.Wumpus.N          | same      |
| wumpus.N.U        | Programs.Wumpus.N-U        | same      |
| wumpus.a          | Programs.Wumpus.a          | same      |
| wumpus.adj        | Programs.Wumpus.adj        | same      |
| wumpus.uniq       | Programs.Wumpus.uniq       | same      |
| wumpus.noB        | Programs.Wumpus.noB        | same      |
| wumpus.noPit      | Programs.Wumpus.noPit      | same      |
| wumpus.cand       | Programs.Wumpus.cand       | same      |
| wumpus.pit        | Programs.Wumpus.pit        | same      |
| wumpus.noS        | Programs.Wumpus.noS        | same      |
| wumpus.noW        | Programs.Wumpus.noW        | same      |
| wumpus.wmay       | Programs.Wumpus.wmay       | same      |
| wumpus.wcand      | Programs.Wumpus.wcand      | same      |
| wumpus.wumpusCell | Programs.Wumpus.wumpusCell | same      |
| wumpus.noWumpus   | Programs.Wumpus.noWumpus   | same      |
| wumpus.safe       | Programs.Wumpus.safe       | same      |
| wumpus.frontier   | Programs.Wumpus.frontier   | same      |
| wumpus.next       | Programs.Wumpus.next       | same      |
| wumpus.pits       | Programs.Wumpus.pits       | same      |
| wumpus.w          | Programs.Wumpus.w          | same      |
| wumpus.g          | Programs.Wumpus.g          | same      |
| wumpus.route      | Programs.Wumpus.route      | same      |
| wumpus.K          | Programs.Wumpus.K          | same      |
| wumpus.V          | Programs.Wumpus.V          | same      |
| wumpus.B          | Programs.Wumpus.B          | same      |
| wumpus.S          | Programs.Wumpus.S          | same      |
| wumpus.G          | Programs.Wumpus.G          | same      |
| wumpus.nx         | Programs.Wumpus.nx         | same      |

## Rel.Programs.Wumpus.Compile

| rel         | ours | statement                                                                         |
|-------------|------|-----------------------------------------------------------------------------------|
| wumpus.prog | -    | made by rel_compile from the words of the module; ours is compiled by its package |

| guard                                                                                                                    | ours                    | how                                   |
|--------------------------------------------------------------------------------------------------------------------------|-------------------------|---------------------------------------|
| #guard_msgs in #rel_compile prog from Rel.Programs.Wumpus                                                                | -                       | checks the messages of rel's compiler |
| #guard (prog.nx.map Tab.toList).toOption.any fun l => l.length == 8 && [((0 : Int64), ((1 : Int64), (1 : Int64))), (0, … | wumpus_demo/src/main.rt | asserted                              |

## Left out as a whole

| module                       | count | why                                                                                                                                 |
|------------------------------|------:|-------------------------------------------------------------------------------------------------------------------------------------|
| Bench.Blocks                 | 31    | rel's program with a larger bound; ours needs none, and blocks_demo runs it at both                                                 |
| Bench.Edit                   | 4     | the program is `short`, tied to the one specification in Programs.Edit, and edit_demo checks it                                     |
| Bench.TestEdit               | 1     | the program is `short`, tied to the one specification in Programs.Edit, and edit_demo checks it                                     |
| Rel.Lang.AllPrograms         | 0     | elaborator: attributes, linter and commands                                                                                         |
| Rel.Lang.AtomOrderTest       | 0     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.CataOfDen           | 6     | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.ConvSpec            | 35    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.DfnLaw              | 38    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.FamBody             | 20    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.FilterSound         | 19    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.GenKBits            | 89    | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenKEst             | 2     | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenKFix             | 3     | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenKFold            | 42    | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenKHylo            | 3     | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenKSpec            | 55    | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenSound            | 158   | compiler: the kernel code of a term means the term                                                                                  |
| Rel.Lang.GenSoundTest        | 6     | compiler: tests of it                                                                                                               |
| Rel.Lang.HomAttr             | 2     | elaborator: attributes, linter and commands                                                                                         |
| Rel.Lang.JoinSound           | 12    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.Laws                | 1256  | doc/laws-of-tm.md                                                                                                                   |
| Rel.Lang.LitDen              | 35    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.LoopMerge           | 7     | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.ObjNotation         | 11    | notation: L, P, L⁺, N, Bag are objects of Run.Core                                                                                  |
| Rel.Lang.Plan                | 104   | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.PreludeBind         | 36    | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeBridge       | 5     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeConcat       | 3     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeDfn          | 8     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeEnds         | 2     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeHead         | 3     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeLoop         | 1     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeMerge        | 4     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeOplus        | 2     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeOrd          | 2     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludePositions    | 10    | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeRows         | 22    | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeSetify       | 3     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeSuffix       | 2     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeTails        | 8     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeTakeDrop     | 14    | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.PreludeThinL        | 6     | compiler: the text of a prelude word means the row that runs for it; ours is Programs.Prelude.Meant                                 |
| Rel.Lang.RelAttr             | 30    | elaborator: attributes, linter and commands                                                                                         |
| Rel.Lang.RelCompile          | 141   | elaborator: attributes, linter and commands                                                                                         |
| Rel.Lang.RelDisk             | 2     | runtime: table directories on disk                                                                                                  |
| Rel.Lang.RowDen              | 38    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.TabSound            | 46    | compiler: a rewrite or a row that it builds means its source                                                                        |
| Rel.Lang.Table               | 1     | runtime: table directories on disk                                                                                                  |
| Rel.Lang.TableIO             | 35    | runtime: table directories on disk                                                                                                  |
| Rel.Lang.Test                | 850   | tests of the compiler: its rows and kernels; the guards of min and symDiv are asserted in words_demo                                |
| Rel.Lang.TestArcs            | 17    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestAsc             | 36    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestAtomLit         | 6     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestCast            | 31    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestCompileObj      | 14    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestCompileObjErr   | 30    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestCompileRangeErr | 1     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestDateLit         | 7     | every day read by ymd is asserted in words_demo; the literals and the printing of a day are rel's front end                         |
| Rel.Lang.TestDemand          | 30    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestEdit            | 3     | the program is `short`, tied to the one specification in Programs.Edit, and edit_demo checks it                                     |
| Rel.Lang.TestFixCata         | 8     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestFixFold         | 6     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestFloatArith      | 130   | tests of the compiler; the guards of min, round, xexp and the words of one float are asserted in words_demo at f64                  |
| Rel.Lang.TestFloatObj        | 19    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestFrame           | 16    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameApp        | 54    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameAppMain    | 26    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameCols       | 59    | tests of the compiler on frame words; the guards of xexp and round are asserted in words_demo, the words are in Programs.Frame*Calc |
| Rel.Lang.TestFrameGroup      | 24    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameLift       | 23    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameNull       | 49    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFramePos        | 24    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameRand       | 21    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameSchema     | 46    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStat       | 0     | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatBig    | 10    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatDay    | 5     | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatF32    | 4     | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatFlt    | 8     | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatFltMom | 14    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatMom    | 43    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatQuant  | 32    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameStatSum    | 18    | tests of the compiler on frame words; the words themselves are in Programs.Frame*Calc                                               |
| Rel.Lang.TestFrameText       | 7     | the guards of ymd are asserted in words_demo                                                                                        |
| Rel.Lang.TestFrameTyped      | 59    | tests of the compiler on frame words; the guard of min is asserted in words_demo, the words are in Programs.Frame*Calc              |
| Rel.Lang.TestFusedM          | 24    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestGenericLit      | 9     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestGenericN        | 56    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestGenericNum      | 66    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestGroups          | 10    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestHeld            | 5     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestHom             | 0     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestHylo            | 29    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestIOMain          | 20    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestLPlus           | 7     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestLiftDiv         | 26    | the divisions of one pair of relations are asserted in words_demo; the lifted ones test the compiler                                |
| Rel.Lang.TestNullMaxMin      | 25    | the guards are asserted in words_demo                                                                                               |
| Rel.Lang.TestNullband        | 10    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestPivotDisk       | 26    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestPositions       | 15    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestPreludeBare     | 0     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestPreludeBind     | 1     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelAttr         | 35    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelCompile      | 30    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelDisk         | 13    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelDiskMain     | 2     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelIO           | 27    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelInfix        | 10    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestRelModule       | 3     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSchema          | 17    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSchemaDisk      | 8     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSchemaDiskText  | 5     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSchemaText      | 7     | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSum             | 21    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSums            | 18    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestSymDiv          | 7     | the guards are asserted in words_demo                                                                                               |
| Rel.Lang.TestTable           | 14    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestTopProd         | 23    | tests of the compiler and its front end                                                                                             |
| Rel.Lang.TestUnbounded       | 18    | tests of the compiler and its front end                                                                                             |
| Rel.Programs.Edit            | 32    | the program is `short`, tied to the one specification in Programs.Edit, and edit_demo checks it                                     |

## Counts

| what                                                        | count |
|-------------------------------------------------------------|------:|
| same                                                        | 1488  |
| the statement differs                                       | 273   |
| no counterpart                                              | 778   |
| left out as a whole                                         | 4712  |
| constructors, which Lean makes                              | 18    |
| other declarations that Lean makes, with no place in a file | 43653 |
| all that the index has                                      | 50922 |
| guards that we check                                        | 310   |
| guards without a counterpart                                | 21    |
