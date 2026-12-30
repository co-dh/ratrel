# ratrel

Every rule is `imperative — because <reason>`.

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
