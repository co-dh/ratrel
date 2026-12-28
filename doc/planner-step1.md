# Planner, step 1: passes per table, and the laws of today's rules

The two lists that step 1 of the planner's design (`doc/planner-design.md`) asks for. No rule, spec or program is changed.

## 1. Passes per table

A pass is one loop over a stored table's rows or blocks. A look-up by row number is no pass and stands in the last column.

- **All counts in this table are read by eye.** "Now" comes from the report of a told draft, one run of each query at scale 1,
  8 threads: a term says what could run, the report says what ran. That draft is from before 3425002d, which changed the
  text of Q18 only; Q18's row is from that commit.
- The report's microseconds showed which steps are loops. They are no times of the product and are not used as such.
- "Old program" counts the stages of `tpch/programs/specs/Q<n>.antt` that read the table. Loops inside one old kernel, such as
  bits first and sums after, are not visible there, so that column can be too low by one.
- "Least" is derived by the cutting rule: a pass ends only where a set, a hash table, a group's totals or a sort must be complete.
  A loop over rows that a pass has kept is no pass over the table.
- Nations, regions and the texts of symbols (25, 5 and 1,277 rows) are left out.

| query | table                        | passes now | why more than one                                                                                            | old program | least  | look-ups by row number, listed apart                                                 |
|-------|------------------------------|------------|--------------------------------------------------------------------------------------------------------------|-------------|--------|--------------------------------------------------------------------------------------|
| Q1    | lines                        | 2          | the date is written as bits for all rows, then the six sums read them                                        | 1           | 1      | none                                                                                 |
| Q2    | offers                       | 2          | the kept parts' offers; then all 800,000 are asked for a European supplier (left 158,960)                    | 1           | 1      | cost, supplier, balance of 642 rows                                                  |
| Q2    | parts, suppliers             | 1 each     |                                                                                                              | 1 each      | 1 each | nation and texts of the 100 rows                                                     |
| Q3    | lines                        | 2          | the date is tested on all lines (left 3,241,776) before the order; then the sums                             | 1           | 1      | the 10 orders                                                                        |
| Q3    | orders, customers            | 1 each     |                                                                                                              | 1 each      | 1 each |                                                                                      |
| Q4    | lines                        | 2          | "late" as bits, then the walk beside the orders                                                              | 1           | 1      | none                                                                                 |
| Q4    | orders                       | 2          | kept orders, then the count by urgency                                                                       | 1           | 1      | none                                                                                 |
| Q5    | lines                        | 1          |                                                                                                              | 1           | 1      | 182,183 rows at least 5 times; then 7,243 rows twice                                 |
| Q5    | orders, customers, suppliers | 1 each     |                                                                                                              | 1 each      | 1 each |                                                                                      |
| Q6    | lines                        | 1          |                                                                                                              | 1           | 1      | none                                                                                 |
| Q7    | lines                        | 2          | the conditions leave 5,924 rows, then a hash over the whole table                                            | 1           | 1      | order, supplier of 11,723 rows                                                       |
| Q7    | orders, customers, suppliers | 1 each     |                                                                                                              | 1 each      | 1 each |                                                                                      |
| Q8    | lines                        | 1          | 1.6 ms stand before the pass without a line that explains them, after a kernel gave up                       | 1           | 1      | 2,603 rows 5 times                                                                   |
| Q8    | orders, parts, customers     | 1 each     |                                                                                                              | 1 each      | 1 each | suppliers by key                                                                     |
| Q9    | lines                        | 4          | offers' places; a try with cells; a try by runs (both give up); the hash                                     | 1           | 1      | order, supplier, offer of 319,404 rows                                               |
| Q9    | parts, offers                | 1 each     |                                                                                                              | 1 each      | 1 each | orders and suppliers by key                                                          |
| Q10   | lines, orders                | 1 each     |                                                                                                              | 1 each      | 1 each | customer of 114,705 rows                                                             |
| Q10   | customers                    | 0          |                                                                                                              | 1           | 0      | 20 rows, 3 times, for their texts                                                    |
| Q11   | offers                       | 3          | German offers; the sum by part; the sum of all                                                               | 1           | 1      | 31,680 rows                                                                          |
| Q11   | parts                        | 1          | asks which parts have a German offer                                                                         | 0           | 0      | none                                                                                 |
| Q11   | suppliers                    | 1          |                                                                                                              | 1           | 1      |                                                                                      |
| Q12   | lines                        | 1          |                                                                                                              | 1           | 1      | 30,988 rows: their order 4 times, "urgent" 4 times                                   |
| Q12   | orders                       | 1          | the set of urgent orders                                                                                     | 1           | 1      |                                                                                      |
| Q13   | orders                       | 2          | the comment's words, then the lists by customer                                                              | 1           | 1      | none                                                                                 |
| Q13   | customers                    | 1          |                                                                                                              | 1           | 1      | none                                                                                 |
| Q14   | lines                        | 2          | the PROMO sum and the whole sum have a pass each                                                             | 1           | 1      | type of the lines of the month                                                       |
| Q14   | parts                        | 1          |                                                                                                              | 1           | 1      |                                                                                      |
| Q15   | lines                        | 2          | which suppliers have a line, then the sums                                                                   | 1           | 1      | none                                                                                 |
| Q15   | suppliers                    | 1          |                                                                                                              | 0           | 0      | the best supplier                                                                    |
| Q16   | offers                       | 2          | the kept offers are made twice, for the sort key and for the answer                                          | 1           | 1      | brand, type, size of 118,274 rows; the count of the 18,314 groups is also made twice |
| Q16   | parts, suppliers             | 2 each     | the same: both sets are made twice                                                                           | 1 each      | 1 each |                                                                                      |
| Q17   | lines                        | 2          | the lines of 204 parts; then all lines of these parts as lists, one list for each of 6,088 lines             | 1           | 1      | 187,038 quantities instead of 6,088                                                  |
| Q17   | parts                        | 1          |                                                                                                              | 1           | 1      |                                                                                      |
| Q18   | lines                        | 1          | at 567aa0c7; the told draft is older and shows the sums without their test                                   | 1           | 1      | 57 orders and customers by key                                                       |
| Q18   | orders                       | 0          | the plan lists the orders by key; the run looks the 57 up                                                    | 0           | 0      | the 57 orders                                                                        |
| Q19   | lines                        | 3          | one for each arm of the "or"                                                                                 | 1           | 1      | 121 rows                                                                             |
| Q19   | parts                        | 3          | one set for each arm                                                                                         | 1           | 1      |                                                                                      |
| Q20   | lines                        | 1          | with OneFold; the draft of the other rows took 2: offers with a line of 1994, then the lines of 5,843 offers | 1           | 1      | quantity of 9,741 rows                                                               |
| Q20   | offers                       | 2          | asked for lines, then for the part                                                                           | 1           | 1      | stock, supplier of 5,843 rows                                                        |
| Q20   | parts, suppliers             | 1 each     |                                                                                                              | 1 each      | 1 each | 186 names and addresses                                                              |
| Q21   | lines                        | 4          | late lines of Saudi suppliers; all lines of their orders; supplier of all lines; all 3,793,296 late lines    | 2           | 1      | 75,871 and 73,089 rows, at least 9 times                                             |
| Q21   | orders, suppliers            | 1 each     |                                                                                                              | 1 each      | 1 each |                                                                                      |
| Q22   | customers                    | 3          | country for the mean; balance above the mean; country again for 67,933 rows                                  | 2           | 1      | balance of 38,120 and 6,384 rows                                                     |
| Q22   | orders                       | 1          |                                                                                                              | 1           | 1      | none                                                                                 |

Over `lines` alone: 32 passes now, 18 in the old programs, 17 at least. The plans ask for 24.

**What a plan asks for** is counted by `tpch/specs/PlanTest.antt`, and its numbers stand only there. This table counts what a run did, so
the two differ, and neither is wrong:

- The run has more where a kernel writes bits first, gives up or makes a set twice: `lines` of Q1, Q3, Q4, Q7, Q9 and Q19, `orders` of Q4
  and Q13, `offers` of Q16 and Q20, `suppliers` of Q16, `customers` of Q22. No rule of the planner changes these.
- The plan has more where the run keeps a list or looks its rows up: `orders` of Q8 (by date, by customer), `suppliers` of Q15 (with a line,
  with the largest total), `parts` of Q16 (size, brand and type apart) and of Q19 (all arms together, then each), `orders` of Q18, and
  `lines` of Q21 (5, and 4 loops in the report).

What the counts don't show:

- Q5, Q8 and Q12 already have the least passes. Their extra work is the same look-up made again for each reader: Q12 asks the order
  of its 30,988 lines four times.
- Q2 asks the 1,277 symbol texts for "BRASS" twice.
- Q21 can do with one pass, since an order's lines stand together. The old program takes two, because the first reads few columns and
  leaves 1 order in 11. Which is cheaper is not measured.

## 2. The 44 files of tpch/specs/Plan

Classes: 1 one pass for several results; 2 a condition moved along a key or to a group; 3 order of conditions; 4 sort and first n;
5 reading a term's facts; 6 traversal and plumbing; 7 other. `dom p` is the test "p has a value".

"Later" means: replaced, but not in step 2. `plan` tries all rules on all 22 queries and step 2 plans only Q20, so step 2 can delete a
file only if its rule fires for Q20 alone. Which rules fire for which query was not checked, so no file is marked "step 2".

| file     | lines | law                                                                                                                  | class | what happens                                                                  |
|----------|-------|----------------------------------------------------------------------------------------------------------------------|-------|-------------------------------------------------------------------------------|
| Asked    | 271   | `dom (a ≫ b° ≫ k) = dom (a ≫ (dom k ≫ b)°)`; `dom (f ≫ a) ≫ dom (f ≫ b) = dom (f ≫ (a ≫ b))`, f single, a, b ≤ 𝟙     | 2     | later: the general key law covers it                                          |
| Best     | 94    | `∋ - (∋ ≫ less°) = Λ∋ ≫ elems ≫ est geq`, the order has an atom                                                      | 7     | stays: one member instead of each pair of members; it is no fusion of results |
| Bounds   | 108   | `(less ⊔ 𝟙) ≫ v° = dom (⟨𝟙│v⟩ ≫ geq) ≫ ⊤`, v constant, the order has an atom                                         | 7     | stays: gives a kernel its form                                                |
| Branches | 97    | `V ≫ (C ⊔ D) = (C' ⊔ D') ≫ V` if V ≫ C = C' ≫ V and V ≫ D = D' ≫ V; the same for `𝟙 - C`                             | 2     | later: follows from the key law and distribution                              |
| Carried  | 186   | `(𝟙 - dom w) ≫ f = f ≫ (𝟙 - dom u)`, f single, f ≫ u reads what w reads                                              | 2     | later: the key law for a "not"                                                |
| Compared | 64    | `⟨R│v⟩ ≫ (π₂ ⊓ π₁ ≫ S) = R ≫ S ≫ v° ≫ v`, v constant                                                                 | 7     | stays: a comparison becomes a test of one column                              |
| Covers   | 180   | `dom a ≤ dom b`, found by parts                                                                                      | 5     | stays: premise of the key sets                                                |
| Cuts     | 28    | `splitAt° ≫ splitAt ≤ 𝟙`                                                                                             | 5     | stays: one case for Facts; could move there                                   |
| Facts    | 368   | `t° ≫ t ≤ 𝟙` and `t ≫ t° ≤ 𝟙`, found by parts                                                                        | 5     | stays: premise of every law here                                              |
| FirstN   | 258   | the first n by ⟨a│b⟩ read b only on rows that tie in a with the first n by a                                         | 4     | stays: law                                                                    |
| Groups   | 390   | `dom (b ≫ R) ≫ Λ(b ≫ R) = b ≫ (dom R ≫ ΛR)`, b single; `(x ≫ b°)° = b ≫ x°`; one part (beside-map) is class 1        | 2     | later: `comp_Λ`                                                               |
| Heads    | 120   | `t° = (dom F ≫ t)°` if t starts with F                                                                               | 7     | later: what a turned relation must list; a key set                            |
| Keeps    | 89    | R ⊔ S is single if both are and they start apart                                                                     | 5     | stays: premise                                                                |
| Laws     | 175   | `dom w ≫ R = dom w ≫ S` gives `dom w ≫ sumOf c R = dom w ≫ sumOf c S`; the same for sorts                            | 4     | stays: laws that others cite                                                  |
| Least    | 348   | `Λt ≫ elems ≫ mapL c ≫ least = dom t ≫ c'`, c a part of the group's key                                              | 5     | stays: what the key tells isn't folded                                        |
| Lettered | 98    | the order of letters is the place in a stored sorted list                                                            | 4     | stays: sort key                                                               |
| Marks    | 25    | the marks of a bare table and of a table are equal                                                                   | 6     | stays: needed while terms are compared by marks                               |
| Narrowed | 222   | `dom c ≫ r ≫ Λ(r°) ≫ g = dom c ≫ x ≫ Λ((dom c ≫ x)°) ≫ g`, x and b single, r = x ≫ b°, c reads x                     | 2     | later: same as Passed 7; `comp_Λ` with f = dom c                              |
| Normal   | 966   | `C ≫ D = D ≫ C` for C, D ≤ 𝟙; the order is by a static `cost`; it also pushes conditions (class 2)                   | 3     | later: the run decides the order (step 3)                                     |
| Nothing  | 231   | `Λr ≫ elems ≫ f = (dom r ≫ Λr ≫ elems ≫ f) ⊔ ((𝟙 - dom r) ≫ nil ≫ f)`, f single                                      | 1     | later: a cell's start value                                                   |
| Numbered | 111   | a group's rows, listed by places: the list of k is [b, e] through a rising S                                         | 4     | stays: kernel form                                                            |
| Numbers  | 118   | `asc c` is `asc (g° ≫ c)` read through g, g single and rising along c                                                | 4     | stays: sort by a stored key                                                   |
| Objects  | 76    | equality of objects as a value                                                                                       | 6     | stays: plumbing                                                               |
| OneFold  | 686   | `⟨Z ≫ f│Z ≫ g⟩ = Z ≫ ⟨f│g⟩`; a filter into a sum's step; `d ≫ t` as `t` with d before its groups                     | 1     | stays: banana split; replaces Folds and Inside                                |
| Orders   | 142   | an order is that of a key code: rising, falling, letters, first then second                                          | 4     | stays: sort key                                                               |
| Others   | 250   | "another row of my group with a smaller c" = "the group's least or greatest c is not mine", w, c single, c decidable | 7     | stays: makes a self-join a fold; Q21                                          |
| Own      | 110   | `asc (ran ⟨κ│𝟙⟩) ≫ π₂ = asc (ran κ) ≫ p`, κ ≫ p is the thing                                                         | 4     | stays: sort key                                                               |
| Passed   | 840   | `dom c ≫ t = dom c ≫ u` through pairs, meets and steps; `dom (t ≫ p) ≫ t = t ≫ dom p`, t single; 7: Narrowed's law   | 2     | later: the largest case of the key law                                        |
| Places   | 265   | `sorted w R = asc (ran ⟨dom w ≫ k│𝟙⟩) ≫ π₂`, k tells things apart                                                    | 4     | stays: sort key                                                               |
| Planned  | 203   | the sort of groups by a column of their key goes over the key                                                        | 4     | stays: sort key; its Link part is a key set                                   |
| Ranked   | 95    | a sorted table and what is read of it, by the stored number                                                          | 4     | stays: sort key                                                               |
| Reads    | 256   | `G ≫ ⟨X│Y⟩ = ⟨G ≫ X│G ≫ Y⟩`, G single; `g° ≫ t` as a column of the key                                               | 2     | later: premise "single" as in the key law                                     |
| Rising   | 348   | `asc (ran ⟨k│𝟙⟩) ≫ π₂ = asc E` if k rises with the thing                                                             | 4     | stays: the sorted attribute                                                   |
| Rules    | 93    | one traversal for all rules                                                                                          | 6     | later: goes when the last rule goes                                           |
| Sort     | 135   | a sort that counts what stands before = `asc` of a key                                                               | 4     | stays: sort key                                                               |
| Steps    | 468   | `plan`: which rule, in which order                                                                                   | 6     | later: the new planner takes its place                                        |
| Tallies  | 150   | `X = T ≫ elems ≫ ∋`, T = `dom R ≫ ΛX`, X single: groups and their fold in one table                                  | 1     | later: groupjoin                                                              |
| Through  | 48    | `dom (F ≫ q) ≫ F = F ≫ dom q`, F single; `dom (a ≫ b° ≫ q) = dom (a ≫ (dom q ≫ b)°)`                                 | 2     | later: the key law itself                                                     |
| Ties     | 133   | the rule that applies FirstN                                                                                         | 4     | stays: one file with FirstN                                                   |
| Together | 190   | `dom (c ≫ (p ≫ g)°) ≫ dom (c ≫ (q ≫ g)°) = dom (c ≫ ((p ≫ q) ≫ g)°)`, c ≫ g° single, p, q ≤ 𝟙                        | 2     | later: same as Asked's second law; not class 1                                |
| Valued   | 31    | `dom s ≤ dom c` for a column s                                                                                       | 5     | stays: one case of Covers                                                     |
| Within   | 77    | `dom s ≤ dom c` for each sort column s                                                                               | 5     | stays: one case of Covers                                                     |
| Words    | 268   | a text test is one word of the kernel; `dom (c ≫ t ≫ p) = dom (c ≫ (dom (t ≫ p))°)`, t stored                        | 7     | stays: kernel form; the second law is class 2                                 |

| class | size                 |
|-------|----------------------|
| 1     | 4 files, 1164 lines  |
| 2     | 9 files, 2500 lines  |
| 3     | 1 files, 966 lines   |
| 4     | 13 files, 2191 lines |
| 5     | 7 files, 1121 lines  |
| 6     | 4 files, 662 lines   |
| 7     | 6 files, 904 lines   |

Against the guess from the headers:

- Together is class 2, not 1: it asks two conditions behind one key at once.
- Groups is mostly class 2, not 1: it takes the groups by a stored key.
- Best is class 7, not 1: one result, by one member instead of pairs of members.
- Nothing is class 1 as well. Carried, Branches and Reads are class 2 in part or whole.

### The same law in different shapes

| files                                                                                 | one general law                                                          |
|---------------------------------------------------------------------------------------|--------------------------------------------------------------------------|
| Asked (second law), Together                                                          | `dom (f ≫ a) ≫ dom (f ≫ b) = dom (f ≫ (dom a ≫ b))`, f single            |
| Asked (first law), Through, Passed (8), Carried, Normal (pushing), Words (second law) | `f ≫ dom q = dom (f ≫ q) ≫ f`, f single; `dom (R ≫ dom S) = dom (R ≫ S)` |
| Narrowed, Passed (7), Groups (by stored key)                                          | `f ≫ ΛR = dom f ≫ Λ(f ≫ R)`, f single                                    |
| OneFold, Tallies, Nothing                                                             | one fold a key with several results, a filter in its step, a start value |
| Covers, Within, Valued; parts of Passed, Heads, Narrowed, Normal                      | `dom a ≤ dom b`, found in one place                                      |
| Heads, Keeps: both define `Stays`; OneFold, Reads, Least, Branches: a test and a pair | `d ≫ ⟨r│s⟩ = ⟨d ≫ r│s⟩`, d ≤ 𝟙                                           |
| FirstN, Ties                                                                          | the law and the rule that applies it                                     |
| Facts, Cuts                                                                           | `t° ≫ t ≤ 𝟙`                                                             |

## 3. The general laws, and Q20

1. Class 2 needs one law, "a test crosses a single relation": `simple_comp_dom` with `dom_comp_dom`
   (`rel/specs/Core/Allegory/Basic/Allegory.antt`). For groups it is `comp_Λ` (`rel_laws/specs/Core/Allegory/Power.antt`). All three are proved.
2. Class 1 needs banana split with a filter in the step. Banana split is proved: `foldRPair` (`rel_laws/specs/Lang/Laws/Prog.antt`) and
   `fold_split` (`rel_laws/specs/Core/Initial.antt`). The filter, `Λ(T ≫ dom P) ≫ elems ≫ fold = ΛT ≫ elems ≫ fold with P in its step`,
   is proved only for sums, in Plan/OneFold. A search by names found no general one.
3. Q20 today starts from the "many" side: all 800,000 offers are asked for a line of 1994 before the part's name is tested.
4. For three passes Q20 needs the part set carried to the offers, and the offers' set carried to the lines (law 1, exists).
5. It needs one cell for each kept offer that the pass over the lines adds to, in place of the second look for the same lines (law 2).
6. It needs a kernel that isn't there: `among` gives up on a key of two columns, and an offer's key is (part, supplier). The old program
   tests the part first and makes the pair only for rows that pass.

## 4. Step 2: one rule for class 2

The rule (`Plan/Under`) reads `t` from `x` to `y` with what is known of both ends, and sends that on along the ways, from "one" to "many".

- Asked, Through: covered; a test before a way with one value is asked of what the way leads to, and the other way round.
- Passed: covered where a condition that has passed limits a group. Not covered: dropping a test that another one implies.
- Narrowed: covered for a group's rows. Not covered: taking the group by the row's own key instead of the thing's.
- Carried: covered for tests that hold. Not covered: `𝟙 - dom`, as only what has passed is known, not what has failed.
- Branches: each arm of an "or" gets what is known outside. Not covered: the bound of all arms, which is their "or".
- Together: not covered; two tests behind one key stay two tests.
- Reads: covered where it moves a test. Not covered: its choice of the column that is read.
- Groups: covered for the rows of a group by a stored key. Not covered: the map beside a group and own tables (class 1).
- Normal: covered for `pushed`, `pull` and `enter`. Not covered: the static order of tests, and the normal form itself (class 3).

These are from reading the files; only Q20 has been run. A file goes when the 22 queries pass without it.

**What the rule stands on, and the line count.** `Plan/Implied` (419 lines: what one condition says of another) holds what stays of
Passed's sections 1 to 3 and, moved out of Groups, `Asks`, `Ends`, `Keyed` and `by-stored-key`. It imports neither Groups nor Narrowed.

- Plan/ has 10,430 lines with old and new side by side; it had 9,508 before the rule. The step counts only when it is below 9,508.
- Passed (841) and Narrowed (223) are what the rule replaces as a whole: without them 9,366. Each other file has parts that move no test.
- Still imported by the rule: Asked (`front`, 3 names) and Through (`asked-there`, a law). Those move to a file that stays, or the file stays.
- Through (48) and Branches (97) are laws that Normal uses too. They stay as laws, not as rules, unless Normal goes.
- Groups' map beside a group and its tables of their own (class 1) aren't pushing: that part stays under its own name.
- Plans on marks (not proved) with the rule after `own-groups` in place of Passed and Narrowed, `before-group` off, and `(only p)°`,
  `only (only p)` read as `only p`: 1, 2, 6, 7, 9, 14, 16, 19 are as today. The others differ in at least one place: 3, 4, 5, 8, 10, 11, 12, 13, 15, 17, 18, 20, 21, 22.
- The rule has to run after `own-groups`: that stage makes conditions that the rule then drops or sends on. Run before it, Q2 and Q19 differ too.
- Q12's group is read as one table only when the rule runs once more at the very end.
- Open, the fold's step: in Q11 and Q15 a group is read inside the step of a fold over a list, where nothing is known of the list's things yet.
  The clause for it checks by itself, but with it Q20's proof stops at the step limit, also at 600,000,000 steps. The cause isn't known, so
  the clause is left out. Until it stands, Passed can't be deleted.

## 5. Step 3: one rule for folds over the same rows (`Plan/OneFold.antt`, which replaces `Folds` and `Inside`)

What each file states, and which law of `Banana.antt` it is a case of:
- Folds: `⟨Z ≫ f│Z ≫ g⟩ = Z ≫ ⟨f│g⟩`, the joining step of `one-fold` (`beside`). `f` may be any relation of the list, not only a fold. Goes in.
- Inside, sums: a filter becomes a part of the step, `fold-filter` with a total as the cell (`sum-inside`). Goes in.
- Inside, before, and `has-row-rule`: one law, `d ≫ t` is `t` with `d` before the groups that it folds. It gives `one-fold` its one `T`, but is no
  case of it. Each had its own walk; now one (`led`) and one record of what is asked (`Asked`). Goes in.
- Nothing: `rows-or-none` is `fold-or-start`. The value kept in a set, empty where the key has no row, is not a case. It stays.
- Tallies: `(C ≫ ΛX) ≫ elems ≫ ∋ = X` is a law of sets, no case of `Results`. It stays.

- The rule walks a term from one key by its constructors, `⟨r│s⟩` and `r ≫ s`, and collects each fold `Λ((c ≫ k)°) ≫ elems ≫ f`.
- Same rows: the types meet (`Objects.meet`), the marks of `k` are equal (`Objects.is`), and conditions that `Implied` finds in every `c`
  stay before the groups. What is left of each `c` goes into that fold's step (`fold-filter`); `one-fold` joins the folds.
- `dom T` beside a fold over `T` is the condition before the same groups: `dom T ≫ dom (⟨a│F⟩ ≫ q) = dom (⟨a│dom T ≫ F⟩ ≫ q)`.
  Written and proved as `has-row-rule`; with it Q20's plan reads the lines of 1994 once and has no stored-key step left to ask for.
- `shares` asks `fold-rule`: one condition before the groups, then one list, then one tuple of folds. The rounds of rules ask only the last of
  these, `one-fold`, as a filter must not go into a step before `totals` has split Q14's two sums.
- `has-row-rule (erase m) t` is asked last in `own-groups`. In `shares` it takes `dom T` from Q11's filter before the sort key and the
  output, which fold over `T` too, have the condition: both then got an "or no rows" branch, and the plan 1.7 times the text.
- Inside's own induction over lists is gone: `sum-inside` in RunningTotal is `fold-filter` with a total as the cell, where a step that skips a
  row is one that adds 0. Nothing's `rows-or-none` is `fold-or-start` for the fold that makes its list again. Both rules are unchanged.
- Q14 needs no new rule for one pass: with `shares` run before `totals` in `Steps`, today's rules give one list and a pair of sums (seen on marks).
- Q14 as one pass is 6.5 ms and as two 2.4: `(P ≫ g) ⊔ ((𝟙 - P) ≫ 0)` has no chain, so the rows are written down and `P` is asked twice.
  `shares` goes before `totals` only with a kernel that asks `P` once, as a mask over the rows that the common conditions leave.
