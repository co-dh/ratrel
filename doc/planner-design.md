# The planner chooses by cost

Status: a proposal, no code yet. Counts are from DuckDB on TPC-H at scale 1. Cycles are derived from the measured prices in
`relcol/src/cost.rt`, not measured on these plans.

## The problem

Today the planner applies its rules in one fixed order and ends with one plan. It never compares two plans, and it knows no
table size. Q20 shows what goes wrong. It asks for the offers of parts named `forest…`, with the pieces shipped of each in 1994.

| Plan               | Steps, with the rows that are left                                                                  | Cycles |
|--------------------|-----------------------------------------------------------------------------------------------------|--------|
| 1, today           | lines 6,001,215 → of 1994 909,455 → 543,210 groups → keep the 5,843 groups of forest parts          | ~100 M |
| 2, the names first | parts 200,000 → 2,127 → offers 8,508 → lines of 1994 909,455 → of these offers 9,741 → 5,843 groups | ~40 M  |

Both plans are equal by proved laws. A rule "names first" was tried: Q20 went from 21 to 33 ms, because the names were then read
three times. So a rule can't decide this. A price can: rows, times cycles a row, times how often the step runs.

## The design

1. **Numbers of the tables.** The rows of each table. For each column: least, greatest, distinct values, sorted or not, equal
   values together or not. For texts also a sample of 1024 values. The writer of a column file writes them once.
2. **Rows left by each condition.** `column = value`: rows / distinct values. A range: its share of least to greatest. `like`:
   its share of the sample. Two conditions together: the product of the shares.
3. **What is known of each result**, carried from step to step: rows, distinct keys, sorted by what, unique by what.
4. **Equal plans.** Only four choices make alternatives, each by laws that are proved already:
   - the order of the conditions: `dom p ≫ dom q = dom q ≫ dom p`
   - a condition on another table asked at each row, or made a set of keys first: `dom (f ≫ p)`
   - a group made before or after a condition on its key: `dom c ≫ Λ r = Λ r` on the keys that are left
   - a value used twice kept, or made again
5. **The search.** The cheapest plan for each set of conditions, built up from smaller sets. With 6 conditions that is 64 sets.
   Queries have few conditions, so no cut-off is needed.
6. **The price** of a step is rows × cycles from `cost.rt`, a shared step counted once. The cheapest plan is compiled.

Rules that always pay, such as two sums over the same rows in one pass, stay as they are and run before the search.
A wrong number makes a plan slow, never wrong: each step is an equation with its proof.

## Which slow queries this covers

| Query   | The choice that is missing                                                                              |
|---------|---------------------------------------------------------------------------------------------------------|
| Q20     | names first: 9,741 lines are added up and not 909,455                                                   |
| Q7      | supplier before date: 478,523 lines are left and not 1,828,450                                          |
| Q17     | the average made once for each of 204 parts, not again for each of 6,088 lines                          |
| Q11     | the 31,680 German offers made once and used twice                                                       |
| Q10     | the order looked up once, for its date and its customer; which side comes first makes little difference |
| Q21, Q5 | likely the same choices; not worked out yet                                                             |

## Steps

1. The numbers of the tables, and the estimate of rows. Check: estimate against DuckDB's count, for each condition of the 22
   queries, before any plan is changed.
2. The search on Q20 alone. Check: it finds plan 2, and the time falls.
3. The other queries. Rules that only guess an order are deleted, such as the four classes in `Plan/Normal.antt`.
4. The 18 variants of Q3 and Q19, and 10 new ones, with the planner unchanged.

## Open

When is the plan chosen?

- **At compile time**, from the numbers of the tables as they are then. One plan in the program. If the data changes much, compile again.
- **At run time**: the program holds the few plans whose prices are close, and picks one by the tables it opens. The program grows by
  the text of each plan, 4,000 to 8,000 lines for one query today.

In both cases a kernel still chooses its own way at run time, as today.
