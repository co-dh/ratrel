# Lessons from the old programs

What was met on the TPC-H and frame programs in the old words, and on the kernels made for them: mostly why they are fast.
Read it before you make a new query as fast as its old program. Names and times are those of the old programs; a law or a
kernel may still serve the new planner. New lessons go to [lessons.md](lessons.md).

## Fast code

- Order a query's text by what each test leaves: count the rows after each step first (DuckDB on the same tables), start with
  the table whose test keeps the smallest share, and let its keys filter the next table. Count, group and look up names
  last, over the keys that are left. tpch_q21 counted the suppliers of all 1.5 million orders where 72,110 matter: found
  first, they took it from 288 to 56 ms (one thread, scale 1) with no change to a kernel. Its profile named `fresh::bits`
  at 24%, which was only the kernel that did the needless work.
- A sum by key reads the numbers where they lie: put the filter's bits into the bits of each key once
  (`tally::keyed`), and every sum passes over the rows that the filter took out. One gathered column in the chain
  stops it for all: the masks alone gained nothing on TPC-H Q1 until the packed key kept its picks (`keys::packed_at`),
  then 58.5 → 45.4 ms.
- A product on rows that a filter picks need not be stored: `Nums::DueAt` keeps the slots and the picks, and each block
  is worked where it is read (TPC-H Q1: 928 → 839 M instructions, about 50 → 42 ms). A new form of a column misses each
  match on `Nums::At`, which then takes a slower path without an error: look at each one, and give it `Nums::slots`.
- A key looked up in the rows that a filter leaves is the count of the kept rows before it: a bit test and one popcount
  beside a count for each word (`Starts::Before`), where the numbers of the kept rows and a start for each took 13 ms of
  tpch_q3's 67 (10^7 lines, one thread).
- A filter of the rows that another filter leaves is numbered in the table's rows by one `pdep` for each 64 rows
  (`relcol/src/deposit.rt`), where a loop over the set bits took 9% of tpch_q1: 82 to 73 ms (10^7 rows, one thread).
- A column that is a line, row `i` = `from + i` or `from - i`, is stored as its start and direction. `sd` at 10^7 rows
  went from 255 to 132 ms and `tk` from 53 to 17 ms, because no pass writes or fetches the row numbers.
- A column made on read must answer the same questions about its blocks (one constant, bounds) as a stored one. A reader
  that asks only stored columns falls back to every row in silence: `join` went from 2.4 to 22.9 ms. The gain was in `sd` and the loss in `join`. It came back with the
  columns still to be computed: `matching` on two of them, each one number, took 32 ms instead of 0.1 ms at 10^7 rows. Ask
  `Nums::ends` and `Nums::constant`, which match every form, and not `Nums::Stored`.
- Where the place gives the row's number, return a shift of the places and not the rows: `sd` went from 135 to 110 ms.
- Distinct pairs of a rising key and any column need no sort: a pair can only occur again in the run of its key, so compare
  each row with the 16 before it and check on the way that the key never falls. `tpch_q21` went from 15.7 to 6.7 billion
  instructions, `tpch_q18` from 2.1 to 0.9. The callers wanted the ends of the converse (which orders), and a table made
  for them sorts by the other column: give such a question its own method (`Listed::rights`) through every wrapper.
- A fold with several results (`⟨f │ g⟩`) or a key of several numbers that has no cells of its own falls back to a list for
  each group. `Folds` adds each result into its own cells, and `matching::apart` makes one number of the key: `tpch_q1`
  went from 433 to 160 ms, `fr.summed` from 117 to 14.
- The rows that a filter leaves come back as `Nums::At`, and each column read through them looks their numbers up in
  themselves. `matching` compares the stores and the picks, not the numbers: `tpch_q1` went from 160 to 99 ms.
- With few keys, compare each key once and let all the sums share its bits: `masked::sum_picked` adds a block up under them.
  TPC-H Q1 (4 keys, scale 1, one thread) went from 75.9 to 60.7 ms. At 8 threads it stayed at 22 ms, because one thread
  makes the bits. In `bench/masked` the sums by bits win at 8 keys and lose at 12, so `tally::keyed` stops at 8.
  One sum has nobody to share the bits with: it lost 8% at 8 keys, and 20% at 4 keys on 8 threads. `tally::keyed` takes them
  only where keys times threads are at most six times the sums (`Folds::sums`).
- A rule that a table is made by one pass must fire for images too: the total in TPC-H 11's bar and the average in 22's stand
  inside a filter, which asks for images, so the fold ran as it is written and stored each column. A pass for one key costs
  no more than those columns: ask it first, and look the row up in its table. 11: 12.4 → 7.4 ms (scale 10, 8 threads).
- A statistic by group is three tallies, or six for two columns, and a formula (`relcol/src/spreads.rt`), but "`stat` = sums, then a formula" is no equation of
  terms: `run plus` gives nothing once a sum passes an `i64`, where `stat` still answers. State it on the cells, in a `Folds`
  whose None takes the old path. Variance by size over 10^7 rows: 115 → 28 ms on one thread, 72 → 8.5 on eight.
- Add products up in cells of 128 bits that wrap: an `i64` holds the squares of the prices of 13 million rows only, and past that the
  kernel gave up and left the rows to the slow path. A bound on n * range, read off the metadata, says that the true sum
  fits, so a cell needs no test, no room and no mark, and one pass multiplies and adds with no column of products between.
  Variance by size over 3 * 10^7 rows: 386 → 91 ms on one thread, 234 → 26 on eight; over 10^7 rows as before.
- A lookup gives a key that no row has the table's length as its place, and `inside` drops those rows as bits. Refusing such a
  key sent the whole column to the serial path with 8-byte ends: `lj5`, whose right side misses keys, 801 → 483 ms over
  10^7 rows on one thread, in an unproved build.
- Every pass that reads a column adds `Nums::cost` to its own price. Query 6 keeps 114,000 rows of 6 million, fewer than
  the 262,144 from which a cheap pass splits, so one thread decoded all their blocks: 5.9 → 3.7 ms (scale 1, 8 threads).
- A test that carries a state from row to row still splits where a part can answer under the assumption that the rows before
  it passed, and the join discharges it: `fresh` marks first rows if the keys ascend up to the part, looks one block back,
  and TPC-H's query 18 went from 28.3 to 17.4 ms on eight threads (scale 1).
- Let a fold by group say which groups have an answer: one row has no sample variance, and 562 of the 2770 sizes are one row. A fold
  that gave up at the first of them never ran on real data.
- To count the distinct images of each key, write key and image as one word and sort once: a key's count is the length of
  its run. The program as written lists the images of each key as a set of its own. The kernel stands on the pair of the
  keys and the counts, since one pass gives both columns. TPC-H 16 at scale 10: 54.8 → 28.7 ms; `distinctCounts` on 10^7
  ticks: 144 → 4.0 ms by size, and 283 → 70 ms where nearly no pair of price and time repeats.
- Two columns in stored order need no sort to be joined: `walk.rt` starts each search where the last one ended, and only the side
  that is searched must ascend. The other may be out of order inside a block, as a foreign key packed with a number is. TPC-H 7:
  26.5 → 23.9 ms, 10: 26.1 → 23.0, 3: 18.0 → 15.6.
- A table of a join costs a start for each number between its ends, a walk only the keys. Query 12 made 6 million starts for 31
  thousand keys; now `look` walks first where fewer than one start in eight would be a key: 25.4 → 19.9 ms. The bound matters: a
  walk before every table made `variance` 3 → 36 ms, because 10 million rows of one key are one block's answer to a table.
- Ask a block's metadata for its least number when a test is about order: the greatest is only what the width can hold, so it falls
  from block to block in an ascending column. With both ends in the test, the walk above never ran in queries 7 and 10, and the
  proofs and the answers said nothing. Count the instructions of every query that a new path is meant for.
- Where a query counts the rows of a left join, count the matches of each left row (`matches`) and add them by the
  left key; the join is never listed. B13 at 10^7 rows, one thread: 122-161 ms with the join, 10-14 ms without.
  `matched-join` proves it. Keep `countJoin`'s own text beside it: as the sum of `matches` it lists every pair (10^5
  rows: 137 ms, not 1.5), and `matches` by `countJoin`'s text took 47 ms, not 10. Keys too far apart for cells still
  list all pairs.
- Give one column one form wherever it is made. The rows that a filter keeps are numbered afresh, so they are the
  numbers from 0 on; `set` found that and gave a line, while the table kept them as picked rows of a longer line. The
  join then missed that it looked a table up by its own keys and built a table of keys on one thread: with fewer
  instructions, q5 went 67 → 113 ms. With `set`, `placed` and `pulled` giving the same line, lj5 needs 8.4 → 6.3
  billion instructions and q5 8.1 → 5.7.
- Bits are the wrong store for a few rows of a long column. A filter left 511 of 6 million rows, and each later filter
  walked 93,775 words for each column, so query 19 went 104 → 184 million instructions once its join kept bits. Where
  fewer rows than blocks are left, `settled` reads them at once: 102 million. Count the instructions of all queries, not
  only those that a change is meant for.

## Packed columns

- Before a table is made of a join's few keys, ask base and width which blocks of the long side can hold one: the 57 orders that
  TPC-H's query 18 keeps then cost no pass over `lineitem`, 11 of its 70 ms (unproved trial, one thread, scale 1). Keep the rows
  found as bits, so that a key which repeats in the long side is found too, and stop at an eighth of the blocks: one thread reads.
- Take the few rows out of whichever side of a join is long, and answer with a selection of that side. The ends of the runs of 60
  million rows were written twice, once to say that 57 keys are found and once to nest that in the runs of the rows. Then read the
  lists of the rows that were found by their own ends (`Runs::handy`): `gather` decoded the ends of all rows for 228 of them.
  The three together took TPC-H's query 18 from 203 to 129 ms and query 8 from 120 to 63 (scale 10, 8 threads).
- When many rows of a block are wanted one by one, unpack it: reading the starts of runs from `r` broke even at 25 runs
  a block, and sums of runs gained nothing where over 32 runs end in a block. There, add the block's rows up once and take a
  run's sum as a difference of two: for runs of four rows, TPC-H's query 18 went from 58 to 46 ms (one thread, scale 1).
- Do the same in lanes where the numbers are small: a mask of the rows whose key changes, running sums in 16-bit lanes, and
  the sums squeezed out by the mask. A block without a run over the bar then ends after one maximum. Query 18 went from
  87 to 25 ms on one thread and from 20 to 13 on 8 (scale 10). Prove it as an instance of the pass by rows, so that the
  proofs of the seams between blocks and between threads stay.
- Take a variance or a correlation from sums of the residuals: with rows `u + s r` and `v + t q` counted from each side's
  least number, `Σxy = n u v + u t Σq + v s Σr + s t Σrq`. Casting each row to a float and adding took 36 ms for 10^7
  prices, the residuals 2.4, and the result rounds once. Refuse by the metadata before reading a block.
- Of a block thinned to at most a tenth of its rows read each row alone, one load at its bit offset. Listed once a block
  for five columns, that took Q9's loop from 212 to 199 ms on one thread and from 27.8 to 26.3 on eight (SF10). The
  C++ it was compared with before had the needless whole unpack too, and so could not show it.
- Ask for the lines of a later block (4096 bytes on) in front of such single reads, because they touch too few lines for
  the processor to foresee the next ones: Q9's loop went from 24.5 to 21.5 ms on 8 threads, 184 to 162 on one.

## Column files

- Keep a table open between the queries that ask it (`table::Opened`), and time its first run apart: a query that maps its columns
  itself pays for their pages and their unmap each time. Without Q18, which stayed at about 0.8 s, TPC-H went from 2116 to
  1743 ms at scale 10 and from 232 to 198 at scale 1 (sums of the best runs, 8 threads); the first run is as slow as before.
- Never store a computed column for one reader: storing makes it once and then encodes it, 100 to 600 ns a block of 1024 rows
  more than a sum that makes it (1 to 8 additions, `bench/calc`, one thread). With two readers it is about even.
- Inline a function that gives a view of many parts (`Enc::coc`, 110 instructions a call), because a reader of three parts then
  loads three: TPC-H's queries 6 and 12 (scale 10) ran 10 and 7% fewer instructions, with no change of a caller.
- Compute on the slots of a picked column and leave out the answers of the gaps, instead of copying the picked rows: with
  each symbol padded to a block, `stored()` cost most of a variance by symbol, which went from 55 to 10 ms. Runs that take
  the gaps as lists of their own keep the kernel and its proof as they were.
- Give a formula over sums one pass that keeps all its sums, instead of a column for each product: a correlation of two float
  columns ranked, packed and decoded its products about ten times, and went from 116 to 11 ms (10^7 rows, one thread, loaded
  machine), where decoding the two columns takes about 6.5. In the same lanes as `Total` the answer keeps its last bit.
- Before a kernel writes the places it finds, ask whether they are a set that already has a form. The lines a test left for
  the orders of a query are each found once and in order, so the places are that picking itself. Query 5 wrote 1.8 million
  of them and read them back, 8.5 ms on one thread, to say the same.
- Test a pair by one of its parts before the two are packed into one key: a row whose first number is not sought needs
  no key. Query 20 sought 8,508 pairs of a part and a supplier in 9.1 million rows, and packed all of these to find out.

## Measuring

- Count how often a program calls the kernel (`gdb`, `rbreak`) and work out its gain before the proof: 3 sums in
  `variance` and 9 in `correlation` gave 14 and 69 ms from the prototype, and the proved build took 13 and 59.
- Change a column's form together with its readers, and measure only then: bits for the two sides of a join alone took
  `fr.lj5` from 338 to 392 ms (10^7 rows, 1 thread), and with the readers and the join on those bits it takes 64 ms.
- Name the data beside a time, not only the program and the rows: `tpch_q3` on 10^7 made lines takes 21 ms on the ticks
  of `bench/engines` and 44 on mixed ones, because the lines of the kept orders lie in 199 of 9766 blocks there and in
  6595 here.

## Kernels: what to ask before a pass, and its price

- A lookup that gets cheaper can make its rows wait in the grid, and a later test on them may then have no block step: q19 went
  from 30 ms to 2 s. Time filters over both tables after a join, and a result that two programs read, not only the join itself.
- A pass on all threads followed by a join on one is as slow as the join. Query 16 put 1.2 M rows of 4 lists behind one another on the
  calling thread, 8 of its 37 ms; the parts stay apart now and the packing threads read across them.
- **A rewrite that runs before the kernels are recognised asks the recogniser whether it takes the result** — `narrow` wrote both arms of
  every union anew, for the choice by a comparison, and query 13's count of matches, a union too, lost its kernel: 29.7 -> 279 ms, with
  all proofs passing and the five queries timed level. Now it keeps the term unless `choosing` takes the new one.
- Exact sums of 64-bit products don't need 128-bit additions in the loop. Adding the low and the high 32 bits of each product apart
  keeps both sums below 2^42 for 1024 rows, so a plain loop runs in vector lanes: variance of 10 M rows on 1 thread 2.5 to 0.73 ms.
- **A rewrite compares terms on the program with numbers for its tables** — `narrow` asked whether two comparisons are the same term
  while they held the program's tables, which are variables in the theorem. The answer never computed there and query 13's theorem was
  refused, although `compile.sh` printed the right pieces and `//codecol` was proved. Take the marked program `m` beside the program, as
  `lean` and `rowwise` do.
- **A left join on a key that is there once is a function: read it row by row** — listing the pairs, sorting them and looking each up again
  took 11.4 ms for 10 M rows, one lookup a row with the default beside it 5.0. Copy a column once: a filter that stored a waiting
  function's column for each of its three readers cost query q5 of the frames 28 % on one thread.
- **Ask which columns a filter copies before giving it threads** — a composition gathered every column of the table for its second
  test, a text that nothing reads too. Two tests need one pass and no copy: TPC-H's query 19 fell from 37 to 26 ms on 1 thread. Only
  tests are put together so: a lookup builds its table for the pass and once more for the plain way, 19 % more work in query 13.
- **A table that is asked for after a pass takes the rows that the pass kept** — the grid of a shared piece and the table of the same piece
  lay in two cells, and the table was made by a second anti join: the sum per key of 10 M unsorted rows without a partner took 1785 M
  cycles on one thread instead of 993. All readers of the pairs go through one function that looks at the grid first.
  Pick those columns, but don't write them out: a reader of one column paid for all, and query 5 went from 3.1 to 4.9 G instructions.
  Only the 22 queries showed it, for each shape that the change was made for had become faster.
- **A test that several readers share leaves its bits for the next one** — a shared filter was passed on as its tests, so each reader that
  needed all rows made them again: three passes over the 60 M rows of query 19, 717 M instructions instead of 491. The cell lies in the
  test, not in the piece that is shared, because each reader picks other columns by it. And decide what needs no bits before they are made:
  a sum over a join made the bits of 10 M rows only to find that it had no column to pick, 62 M instructions instead of 53.
  A cell is keyed by a type of its own (`TestKey`), since no proof recurs through `KeyedOnce`; a variant that only wraps a test has
  the value of that test, so no size falls, and the cell is a field of the variants instead.
- **A table of all keys pays only where many are asked for** — for a left join whose key has several rows on the right, a table of the right side's
  rows by key turned 641 ms into 105. In TPC-H's query 5 the same table, of 60 M rows for 456 k orders, turned 55 ms into 80. So `cost.rt` holds
  the two counts of the run against each other and leaves few keys to the sieve.
- **A grid that one kernel only can go through is made for that kernel only** — the grid of all pairs of two tables was given to whoever asked for
  rows. TPC-H queries 8 and 17 ask for the join of 200 K parts with 6 M lines as a table, so 1.2 * 10^12 pairs went to the row-wise way, which
  has no `None`: 15 ms became hours. Now `By::crosses` says that the one who asks adds the pairs up, and nothing that writes rows takes them.
- **Sort the runs, not the rows, where equal rows stand together** — a table by symbol whose symbol numbers don't ascend had all of its 10 M
  rows sorted, though it is 50 runs. The blocks' levels list the runs, the runs are sorted, and the rows' order follows from them: 59 -> 31 ms,
  and the first row of each key 3.4 -> 0.15 ms, where only the runs are read. The listing stops when the runs are many for the rows, or when a
  key has shown up twice by the time the runs have doubled, so a strewn key costs one block.

## Kernels: scans, runs, hashes and joins by ranges

- **Add up a block of one run whole, under the mask** — the block's metadata says that its key doesn't change, so no row's key is read and the
  masked lanes go to one cell. 10 M ticks by symbol: fr.signed went from 32.4 to 8.3 ms on one thread, fr.farPart from 24.5 to 4.7.
- **Give a pass over a cut table its slots and a mask, never a copy of its rows** — the kernels then read the packed blocks and their
  metadata as they do for a file that isn't cut. 10 M ticks cut into 468 symbols: fr.signed went from 52.3 to 8.3 ms on one thread, and
  with 4 rows in each block of 1024 the slots still won, 2.2 against 13.4.
- **Find the runs of picked rows from the mask's set bits, and keep a way out for strewn ones** — the statistics then read whole runs in the
  slots and never an empty slot, so its number can't refuse an exact sum. The variance of 10 M cut prices went from 11.3 to 1 ms. A run cost
  40 cycles and a copied row 5, so runs of a few rows are cheaper copied.
- **Look for first rows in the slots, and check that each found slot is a row** — an empty slot repeats the row before it, so the first slot of
  a key is a row, and the check costs one test a key where the copy costs every row: fr.top10 on a cut table went from 6.1 to 1.4 ms. With
  more than an eighth of the slots empty, the copy is made.
- **Rows that a set tells already are given as places, not written** — the store of a left join on a cut table wrote 10 M rows of each column
  before it asked whether they could be read where they lie, and one of these columns only numbered the rows, 0 to n. Both forms cost
  nothing to give: fr.lj5 went from 54 to 6.6 ms. A column that nobody reads as a list is written by its reader, or never.
