# One of two plans, chosen when the program runs

Proposal, nothing is built. Costs are in cycles of one thread at scale 1. They are derived by `relcol/specs/Cost.antt`; only the row counts are measured.

**Example, Q8.** 43,693 of 6,001,215 lines are of the wanted parts. Two plans reach the date and the customer of their orders:

- F, filter first: the lines left ask their orders. Keys that rise, `turned` for two columns: 2 × 3.2 M = 6.5 M.
- O, one pass over each table: all orders are tested first and make sets that the lines ask. This is today's plan: 8.4 M by date, 11.4 M by customer.
  The told report: `W14 chain: asked 1500000, left 457263` and `W6 chain: asked 1500000, left 299103`.
- F costs less here. If the parts kept more than about 440,000 lines (7 %), O would. So the data decides, and no rule may.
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

**To find out before building:** Q8's plan today is O, and I know of no rule that makes F: its law comes first. Then both are timed once, as F's cost is only derived.
A query with two plans has more code and proof: at most two for a query, until one needs more. Prices are for one thread; which passes share threads isn't priced yet.
