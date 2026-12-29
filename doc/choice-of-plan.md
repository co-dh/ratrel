# One of two plans, chosen when the program runs

Proposal, nothing is built. Costs are in cycles of one thread at scale 1. They are derived by `relcol/specs/Cost.antt`; only the row counts are measured.

**Example, Q8.** 43,693 of 6,001,215 lines are of the wanted parts. Two plans reach the date and the customer of their orders:

- F, filter first: the lines left ask their orders. Keys that rise, `turned` for two columns: 2 × 3.2 M = 6.5 M.
- O, one pass over each table: all orders are tested first and make sets that the lines ask. This is today's plan: 8.4 M by date, 11.4 M by customer.
  The told report: `W14 chain: asked 1500000, left 457263` and `W6 chain: asked 1500000, left 299103`.
- By these prices F costs less here, and O would if the parts kept more than about 440,000 lines (7 %). The times below don't bear that out.
- The pair first thought of, with or without the stage `one-pass`, is no choice: without it Q8 costs 71.7 M against 58.3 M, as the filters are asked twice.
  It is no cheaper for any of the 20 queries that could be compared (Q2 and Q22 lack a count). That stage stays a rule.

**Can a plain union hold the two terms?** Yes, but it can't say that one is enough.

- `F ⊔ O` means what `F` means, as `X ⊔ X = X`. But the kernel of a union runs both sides, and its contract doesn't know that they are equal.
- The planner does: each plan is a `Done q`, a term with the proof that it means `q`. So two `Done q` are kept, and both proofs reach the crate.
- The union is still of use for the cut: cutting `F ⊔ O` gives each piece that both have one number, so it is compiled once.
- `When` and `Otherwise` stay as they are: they choose the way of one sum, inside a plan.

**The smallest mechanism**, four changes:

1. The planner gives one `Done q` or two. Two only where a rule isn't always cheaper: it then keeps the term before the rule and the one after.
2. `compile.sh` cuts the union of both and leaves its top piece out. Shared results are held already and made at the first ask, so the plan not run costs only code.
3. The last line of the program compares two prices and runs one plan. Its contract: the answer is that of F or that of O. The proof of the query uses both `Done`.
4. `Price.antt` gives a sum of formulas over named counts, not a number. `PlanTest` fills in counts of the test data; the program calls the same functions of `cost.rt`.

**Counts when it runs**, from the statistics in the column files:

- A table's rows are known. A condition on one column gets its share from least, greatest, bounds, distinct and most.
- Through a key the share of the other table's rows is taken over; two conditions multiply. Both are estimates, so the price is `about`.
- A text pattern has no statistic: a sample of blocks tells its share.
- With an estimate the program leaves the first plan only if the other costs less than half. A wrong estimate costs time, never the answer.
- The told report prints both prices, the counts and the plan taken.

**Measured on 2026-12-28: F took as long as O, so nothing was built.** F is what the planner gives if `Settled.settle` leaves a condition behind
the key of the orders where it stands, instead of sliding it to them (`slid`). So no new law is needed: that step would keep both terms.
Drafts with asm, equal rows, least of 24 runs, asked in turn twice, O then F:

- one thread, scale 1: 8.75 and 8.54 ms against 8.85 and 8.61. Eight threads, scale 1: 5.28 and 5.52 against 4.93 and 5.32.
- eight threads, scale 10: 28.37 and 22.87 against 18.45 and 18.89.
- Price said 58.3 M cycles against 35.9 M, and 42 M with the look-ups of the 43,693 lines left, which it counted as none. So its figures for the two
  plans are off by different factors. Both lie within 2 of the time, and the rule "less than half" would have kept O.

**Measured again the same day, after `flow::worked` got its stop for a block without a row left: F is faster.** O and F, least of 16 runs, asked in turn twice:

- one thread, scale 1: 8.64 and 8.99 ms against 7.78 and 7.72. Eight threads, scale 1: 4.91 and 4.62 against 4.24 and 5.01.
- eight threads, scale 10: 25.31 and 27.95 against 16.63 and 18.09.
- So the kernel, not the plan, made the two equal. Whether to choose when the program runs waits for the prices that Price is getting and the table of the rules.

**Where the two are equal: at about 150,000 lines of the wanted parts (2.5 %).** Copies of Q8 that ask one container or one maker instead of one type,
one thread, scale 1, least of 20 runs, equal rows from both plans. Prices are derived, times measured; the line counts of the copies are derived too:

| parts asked by | lines left | O, price | F, price | O, time | F, time |
|----------------|------------|----------|----------|---------|---------|
| type (Q8)      | 43,693     | 6.8 ms   | 5.1 ms   | 8.6 ms  | 7.7 ms  |
| container      | 150,000    | 8.0 ms   | 7.9 ms   | 10.5 ms | 10.3 ms |
| maker          | 1,200,000  | 9.2 ms   | 25.1 ms  | 14.1 ms | 18.9 ms |

- Price finds the crossing, but not how much F loses beyond it: 2.7 times by price, 1.34 by the clock. Why the look-ups of many lines cost less than
  priced is open.

**The table of the rules.** Each rule was left out alone, by antt, with no build: the price of the plan with the rule, without it, and the factor. Below 1 the
rule makes the plan dearer. Prices are derived, in million cycles of one thread at scale 1.

- "Data" has the counts of TPC-H. At "few" each set of conditions leaves a thousandth of its table's rows, at "all" nine tenths; the numbers that the
  key of a sum may take stay as they are. Where a count for the plan without the rule was missing in the data, the column says so.
- Shown are the queries with the largest factors, up or down. Planner of a794e740, prices with the rows that a look-up finds.

| rule and law                                                                  | query | data               | few                | all                  |
|-------------------------------------------------------------------------------|-------|--------------------|--------------------|----------------------|
| `settled`: `only (c ≫ t ≫ p) = only (c ≫ only (t ≫ p) °)`, `t` a stored table | Q4    | 24.3 → 52.1, 0.5   | 5.7 → 51.8, 0.1    | 279.0 → 57.3, 4.9    |
| `settled`: `only (c ≫ t ≫ p) = only (c ≫ only (t ≫ p) °)`, `t` a stored table | Q5    | no count           | 19.1 → 49.1, 0.4   | 1568.8 → 676.3, 2.3  |
| `settled`: `only (c ≫ t ≫ p) = only (c ≫ only (t ≫ p) °)`, `t` a stored table | Q7    | 519.2 → 58.6, 8.9  | 24.9 → 58.6, 0.4   | 1483.8 → 924.1, 1.6  |
| `settled`: `only (c ≫ t ≫ p) = only (c ≫ only (t ≫ p) °)`, `t` a stored table | Q3    | 630.8 → 42.6, 14.8 | 19.1 → 41.2, 0.5   | 926.6 → 155.9, 5.9   |
| `settled`: `only (c ≫ t ≫ p) = only (c ≫ only (t ≫ p) °)`, `t` a stored table | Q19   | no count           | 20.5 → 30.5, 0.7   | 1084.2 → 30.5, 35.5  |
| `known-under`: `dom (f ≫ q) ≫ f = f ≫ dom q`, and its kin                     | Q17   | 1224.3 → 35.4, 35  | 1224.3 → 35.4, 35  | 1316.0 → 1114.8, 1.2 |
| `known-under`: `dom (f ≫ q) ≫ f = f ≫ dom q`, and its kin                     | Q20   | no count           | 18.0 → 44.4, 0.4   | 1113.6 → 1137.0, 1.0 |
| `fold`: `⟨ Z ≫ f │ Z ≫ g ⟩ = Z ≫ ⟨ f │ g ⟩`, and a filter goes into the step  | Q1    | 1194.4 → 46.3, 26  | 11.4 → 19.1, 0.6   | 1091.3 → 44.3, 25    |
| `by-key`: `(x ≫ b °) ° = b ≫ x °`                                             | Q18   | 219.5 → 15.8, 14   | 225.9 → 22.7, 10.0 | not judged           |
| `by-key`: `(x ≫ b °) ° = b ≫ x °`                                             | Q15   | 75.3 → 15.2, 5.0   | 18.5 → 12.0, 1.5   | 1270.6 → 58.4, 22    |
| `by-key`: `(x ≫ b °) ° = b ≫ x °`                                             | Q22   | no count           | 11.4 → 1.0, 11     | 39.7 → 33.1, 1.2     |
| `head`: a relation turned round has its rows listed first                     | Q13   | 336.5 → 55.8, 6.0  | 39.3 → 39.3, 1.0   | 309.7 → 54.7, 5.7    |
| `own-table`: `only (r ≫ s) ≫ r ≫ fold s = r ≫ (only s ≫ fold s)`              | Q20   | 79.2 → 34.7, 2.3   | 88.8 → 44.4, 2.0   | 1181.4 → 1137.0, 1.0 |
| `has-row`: that a group has a row is asked of its fold                        | Q20   | 79.5 → 34.7, 2.3   | 89.6 → 44.4, 2.0   | 1182.2 → 1137.0, 1.0 |
| `together`: two conditions behind one key are one                             | Q19   | 47.8 → 30.5, 1.6   | 47.8 → 30.5, 1.6   | 47.8 → 30.5, 1.6     |
| `one-pass`: the groups and their folds are one table                          | Q12   | 63.8 → 46.2, 1.4   | 63.2 → 45.7, 1.4   | 117.7 → 100.1, 1.2   |
| `row`: the columns that a sort's key carries are read there                   | Q16   | 63.6 → 48.5, 1.3   | 8.3 → 7.1, 1.2     | 293.5 → 233.8, 1.3   |
| `bounds`: what an "or" asks of a key is asked in front of it too              | Q19   | 25.8 → 30.5, 0.8   | 25.8 → 30.5, 0.8   | 25.8 → 30.5, 0.8     |

**`settled` is the only rule that both ends turn round, and by more than 2.** Few orders left: today's Q4 still goes over all 6 million lines for the set of the
late ones, 51.8 against 5.7, where the lines of these orders are looked up. All left: without the rule Q3 looks up an order for each line, 927 against 156.
These are the plans O and F of Q8 above, so a choice at run time would have been built on this rule. The clock says no, see Q4 below.

- Q4 is dearer with the rule at the counts of the data too: 52.1 against 24.3. The second price has the 228,918 lines of the quarter's 57,218 orders, read in two
  columns; 229,691 were counted.
- The rest of the rules need no choice: `known-under` in Q20 is dearer by 2.5 where one condition on the day already leaves a thousandth of the lines, and
  `bounds` in Q19 by 1.2 everywhere.

**Measured on 2026-12-29: Q4 with its lines looked up is no faster, so nothing was built.** Unproved drafts with asm, scale 10, in memory, equal rows, least of 24 runs,
asked in turn three times, on a machine with a load of 14. The set of the late lines (today's plan), then the lines looked up:

- eight threads: 24.19, 23.75 and 23.18 ms against 37.04, 39.39 and 37.42. One thread: 74.65, 75.42 and 77.72 against 76.41, 80.54 and 75.10.
- The told reports: today's plan makes a set of the late lines' orders and asks it, "W34 grid: left 526040 of 15000000, 47254 us". The other finds
  "asked 573671, left 2294856" lines. Two of its steps have no kernel that tells: "W32 run", the lines that came late, 39.1 ms on one thread and 16.9 on eight,
  and "W34 table", the orders once each, 15.3 ms on one and on eight, so that step runs on one thread. Told times are for reading only.
- One thread shows that the plan would only draw level with these two steps on all threads. Price says 2.1 in its favour: "W34 table", the distinct orders of the
  lines found, is not counted.

**Not judged, because the two plans differ in something that the price doesn't count or counts wrongly:**

- `others` in Q21 (price without the rule: 74 against 176): the plan without it compares the lines of an order in pairs, and pairs aren't counted.
- `nothing` in Q6, Q14 and Q22: the plan without it has no sum that the price knows, so its sum is missing in the price.
- `own-table`, `take` and `known-under` in Q18 where nearly all orders are left: the sort is priced as 273 in the plan with the rule and not at all in the other.
- `fold` in Q17 and Q22, `known-under` in Q21: Price counts each `Grouped` as a sort. The kernel takes cells where the keys lie close (`by_cells` in
  `relcol/src/grouped.rt`): Q22 has 25 keys, and its sum costs 7.7 as a sort and below 1 by cells. This is a fault of Price, not of the rules.
- `settled` in Q2, Q9 and Q16, `key` in Q13, `known-under` in Q2, Q11 and Q15, and all of Q2: a count is missing that the ends can't give, as how often a pass is made
  again.

**No factor:** `many`, `ties`, `best`, `in-place`, `either` and `own` change no price and no pass of the 22 (found with the planner of 0f411f5b), `carried`, `one-order` and
`at-once` change passes only. That says nothing about their use. The price doesn't count:

- the pairs of a comparison member by member: without `best` Q15 compares 10,000 × 10,000 values, at the same price;
- the look-ups of the later columns of a sort, which `ties-rule` asks only of the rows that tie.

**What would show the second of these.** `Passes` has a record for a pass and one for a fold, and none for a sort: `Regroup` is priced for what a fold adds up, the columns that an
order looks up for are named nowhere. The missing record is `Sorting`: the table of its things, the conditions before it, and for each column of the key the tables that it is read
from, the conditions that stand before that column alone, and whether the numbers that ask rise.

- Its price is a sort of the things left, and for each column one look-up for each thing that its own conditions leave. For the conditions of `ties-rule` a new count is needed, `tied`: how many
  things share a value of the first column with the first places. Q3 at scale 10: 10 with the rule, 114,003 without.
- The look-ups alone would not have shown the loss: 1.7 ms by the told report, of 72. The rest is a table of all 15,000,000 orders, which the kernel makes where the keys
  that ask don't rise. So the record says whether they do. If not, the price is the lesser of `tabled` of all
  rows and `turned` with a block for each number, as in `climbing` (relcol/src/maker.rt).

**The price of each piece of Q3 beside its time, 2026-12-29, before the two units below were measured again.** Scale 1, in memory, one thread, unproved draft with asm; thousands of cycles at 5.2 GHz. The plan is priced at 35,352, the least of
the runs took 26,400 and the profiled ones 27,300, so the whole is 1.3 times too dear. The list with rows and prices is `priced3` in `tpch/brackets/specs/PlanTest.antt`.

The kernels run in two passes that fuse their pieces, so no single piece has a time of its own there. "Took" is then measured by kernel in a profile (`perf`, 400 runs) and added
to the pieces by hand; ~ marks a value that is split between pieces by the number of rows, which is derived.

| Pieces                           | What                                   | Rows                 | Price  | Took        | Price / took |
|:---------------------------------|:---------------------------------------|:---------------------|-------:|------------:|-------------:|
| W13, W41                         | dates compared                         | 1,500,000; 6,001,215 | 3,663  | 1,411       | **2.6**      |
| W39                              | lines ask the set of orders            | 6,001,215            | 13,782 | ~5,500      | **2.5**      |
| W31                              | orders ask the set of customers        | 1,500,000            | 3,230  | ~1,900      | 1.7          |
| W25                              | customers ask the set of words         | 150,000              | 300    | ~190        | 1.6          |
| W9, W17, W19, W30, W37, W54, W59 | columns drawn                          | whole blocks         | 8,317  | ~6,800      | 1.2          |
| W60                              | price times one less discount          | 30,519               | 1,404  | 1,000-1,570 | 0.9-1.4      |
| W124                             | sums by order                          | 30,519               | 4,401  | 2,300-3,400 | 1.3-1.9      |
| W392                             | sums held against the last of the best | 11,620               | 152    | 135         | 1.1          |
| W126                             | sums worked out                        | 11,620               | 5      | 5           | 1.0          |
| W256                             | first 10 picked                        | 11,620               | 43     | 166         | **0.26**     |
| W124                             | the 10 look up their sums              | 10                   | 17     | 73          | **0.24**     |
| W526                             | the 10 look up date and priority       | 10                   | 34     | 62          | 0.55         |
| W534                             | 10 sorted                              | 10                   | 2      | 73          | **0.03**     |
| W12, W1080, W1082                | 10 landed or worked                    | 10                   | 1      | 47          | **0.01**     |
| W24                              | words compared                         | 1,277                | 1      | 42          | **0.02**     |

By pass: that over the orders is priced at 6,710 and took about 4,470 (1.5), the rest 28,640 and about 22,800 (1.3).

Why a price is off by more than 2 times:

- **Dates compared.** The unit `compare` is 500 cycles a block for every width. It was measured on widths up to 8 bits and on 17. Dates have 12 bits and a kernel of their own,
  which takes 192 cycles a block at scale 1 and 213 at scale 10.
- **Lines ask the set of orders.** The formula has 2 cycles for each row. 53 % of the line blocks span fewer than 1,024 orders and are tested still packed, for about 210 cycles a block, a tenth of that.
  The others take about 1.25 a row, as their keys rise.
- **The small pieces at the end.** Their times are told ones, 1 to 32 us for each piece, and hold the call, its first misses and the printing of the line. How much of it is the printing
  isn't measured. In the profile of the plain build the kernel that picks the first 10 takes 31 against the price of 43. No formula has a fixed cost for a call.
  All of them together are about 2 % of the query, so they decide nothing in Q3; they would in a query that is made of small pieces.

**What came of the first two.** Both prices ask now how many bits the column is packed in, by the units `compare`, `bit`, `window` and `test` that `bench/blocks` measured on all columns of three
tables. The bits stand in the file, and a test names them for a column (`bits`); a column that nothing is known of counts as 64.

- 47 % of the line blocks have keys of 11 bits and were unpacked only because their first key didn't begin a word of the set. `among` (`relcol/src/left.rt`) moves these bits to their place now,
  so every block of 11 bits or fewer is tested packed.
- Scale 1, one thread, thousands of cycles. The least of 400 runs is measured, "took" of the line for the lines is derived: the time before less what the whole fell by.

| What                  | Price before | Price now | Took   | Price / took              |
|:----------------------|-------------:|----------:|-------:|--------------------------:|
| dates compared        | 3,663        | 1,392     | 1,411  | 1.0                       |
| lines ask the set     | 13,782       | 3,187     | ~1,700 | 1.9                       |
| customers ask the set | 300          | 35        | ~190   | **0.19**, cause not known |
| the whole plan        | 35,352       | 22,221    | 22,630 | 1.0                       |

- The customers' set is one of words, and a customer's word is a number of 3 bits: the test itself is 147 blocks.
- `Price.antt` doesn't know which column it prices and takes 32 bits for each, so the recorded prices fell by its formula and not by the plans. It goes once all queries are priced by their pieces.
