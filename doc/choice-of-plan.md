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

| parts asked by  | lines left | O, price | F, price | O, time | F, time |
|-----------------|------------|----------|----------|---------|---------|
| type (Q8)       | 43,693     | 6.8 ms   | 5.1 ms   | 8.6 ms  | 7.7 ms  |
| container       | 150,000    | 8.0 ms   | 7.9 ms   | 10.5 ms | 10.3 ms |
| maker           | 1,200,000  | 9.2 ms   | 25.1 ms  | 14.1 ms | 18.9 ms |

- Price finds the crossing, but not how much F loses beyond it: 2.7 times by price, 1.34 by the clock. Why the look-ups of many lines cost less than
  priced is open.

**The table of the rules.** "None" for a rule means that the price and the passes of the 22 don't show it, not that the rule does nothing. The price doesn't count:

- the pairs of a comparison member by member: without `best` Q15 compares 10,000 × 10,000 values, at the same price;
- the look-ups of the later columns of a sort, which `ties-rule` asks only of the rows that tie.
