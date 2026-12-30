# ratrel

Every rule is `imperative — because <reason>`.

## Names

- **Call a word what q or Python calls it, with the same meaning (`til`, `count`, `first`), and never give such a name to
  anything else** — because the readers write q and Python, and a `count` that turns an integer into a natural number says
  something false to them.
- **Compose a variant from the small words, as q does: `5 + 2 * til 6`, never a new word or more parameters such as
  `upto lo n`** — because a few words that combine are learned once, where a function for each case, as in R, has to be looked
  up each time.
- **An input that a word has no answer for is an error that names it, never a default: `til -2` fails, as in q** — because a
  `-2` that quietly counts as 0 gives a plausible wrong answer.

## Operators

- **Give every infix operator the same precedence, read from left to right (`infixl 50`, the level of `≫`), and write `( )` for
  any other grouping: `π₁ ▷ (π₂ ≫ at 0)`** — because parentheses are seen in the text, where a table of precedences has to be
  remembered.

## Columns

- **COC, the compressed column (`relk/src/coc.rt`), is the first-class column: design, prove, optimise and benchmark for it
  first** — because the stored tables are COC files, and a gain that shows only on uncompressed columns is a gain on data
  that nobody has.
- **An uncompressed column needs a reason to stay: a measurement on real data, written beside it, that shows COC slower
  there** — because each column format adds a case to every reader and to every proof about one. Scratch arrays inside a
  kernel, such as the cells of a tally, are not columns.
- **Trust a column file's per-block metadata (base, max, sum, width, scale); never decompress blocks on opening to check
  it** — because a check that reads every block undoes `mmap`, whose point is that opening reads only what the query needs.
  The contract states the assumption: the file is an image that our writer made. A block's offset and width are never
  checked: our writer proves them, and a program's `main` states the trust (`requires trust { relk_agg.written }`); opening
  reads a fixed number of bytes, whatever the number of rows.
