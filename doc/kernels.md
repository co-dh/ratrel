# The kernels of rel's crate and what stands for each

The crate is `crate/src` of rel at `b39a6a7`. The list is from rustdoc's JSON of the library with the features `ffi` and
`abi`: every function that is visible outside its module, the methods of its traits, and every exported C entry. Private
helpers, trait implementations and tests are not listed. A function that a macro defines twice is listed twice.

- ported: the same name in the file of that name in the crate that the table names. `proved` is a contract that is
  proved; `partial` one proved without termination.
- replaced: another function or a construct of the language does the work.
- not needed: the border to Lean or to qrs, the `no_std` runtime, or the tests' twins.
- missing: nothing here does it.

`relk_agg/src/table.rt` (a text column and a library's dictionary on disk) follows `Rel/Run/Table.lean`, not the crate,
so it has no row.

The crates here:

| crate      | what it holds                                                     | stands on       |
|------------|-------------------------------------------------------------------|-----------------|
| noroom     | `NoRoom` and the vectors that ask for their room first            | std             |
| relk       | the column format, its blocks, encoder, gather and thread pool    | noroom          |
| relk_sort  | sorts, group numbers, the hash join                               | relk            |
| relk_agg   | scan, reduce, scatter, a column's file, text and dictionary files | relk            |
| relk_csv   | the CSV writer and the first steps of the reader                  | relk            |
| relk_group | the groups of a key column in any order                           | relk, relk_sort |

rel's `group.rs` exports no function, so it has no row. No program uses `relk_csv`; only `relk_bench` and `comp_prof`
use `relk_group`.

## Row numbers

- A column of row numbers is computed from the loop index and stored nowhere, in rel and here.
- rel's `Src::Pos` is `0 … n-1` only.
- Ours is `Src::Pos { from, down }`: row `i` is `from + i`, or `from - i` where it goes `down`.
- Row `i` is a 64-bit word. A block whose ends leave the words has no bounds, so no reader skips it by its range.
- relcol stores the same column as `Stored::Pos { from, down, n }`.

## Room

- A vector whose size the data decides asks for its room first.
- Where it is refused the kernel returns `NoRoom { k, what, n }`: the kernel, what the vector holds, the elements asked
  for.
- Its text is `{k}: no room for the {n} elements of {what}`.
- `relk::pod` hands on what `noroom` has.
- relcol answers it with `Failed::Memory`.

## Counts

| file           | crate     | ported | replaced | not needed | missing | all |
|----------------|-----------|--------|----------|------------|---------|-----|
| asc.rs         | relk_sort | 25     | 0        | 0          | 0       | 25  |
| bitblk.rs      | relk      | 3      | 0        | 0          | 0       | 3   |
| bits.rs        | relk      | 2      | 0        | 0          | 0       | 2   |
| blocks.rs      | relk      | 11     | 4        | 1          | 0       | 16  |
| c.rs           |           | 0      | 26       | 0          | 0       | 26  |
| coc.rs         | relk      | 16     | 2        | 0          | 0       | 18  |
| codec.rs       | relk      | 6      | 0        | 0          | 0       | 6   |
| csv.rs         | relk_csv  | 6      | 2        | 0          | 9       | 17  |
| enc.rs         | relk      | 26     | 6        | 0          | 0       | 32  |
| ew.rs          | relk      | 2      | 0        | 0          | 0       | 2   |
| ffi.rs         |           | 9      | 0        | 22         | 0       | 31  |
| ffi/asc.rs     |           | 0      | 0        | 2          | 0       | 2   |
| ffi/coc.rs     |           | 0      | 0        | 9          | 0       | 9   |
| ffi/csv.rs     |           | 0      | 0        | 2          | 0       | 2   |
| ffi/env.rs     |           | 0      | 0        | 1          | 0       | 1   |
| ffi/gather.rs  |           | 0      | 0        | 1          | 0       | 1   |
| ffi/join.rs    |           | 0      | 0        | 1          | 0       | 1   |
| ffi/own.rs     |           | 0      | 0        | 5          | 0       | 5   |
| ffi/reduce.rs  |           | 0      | 0        | 1          | 0       | 1   |
| ffi/scan.rs    |           | 0      | 0        | 1          | 0       | 1   |
| ffi/scatter.rs |           | 0      | 0        | 5          | 0       | 5   |
| ffi/seen.rs    |           | 0      | 0        | 1          | 0       | 1   |
| gather.rs      | relk      | 8      | 0        | 0          | 0       | 8   |
| ids.rs         | relk      | 5      | 0        | 0          | 0       | 5   |
| join.rs        | relk_sort | 9      | 0        | 0          | 0       | 9   |
| key.rs         | relk      | 7      | 0        | 0          | 0       | 7   |
| kwin.rs        | relk      | 7      | 0        | 0          | 0       | 7   |
| lean.rs        |           | 0      | 0        | 244        | 0       | 244 |
| os.rs          |           | 0      | 47       | 0          | 0       | 47  |
| own.rs         | relk_agg  | 15     | 4        | 0          | 0       | 19  |
| pod.rs         | relk      | 8      | 6        | 0          | 0       | 14  |
| pool.rs        | relk      | 4      | 16       | 0          | 0       | 20  |
| reduce.rs      | relk_agg  | 5      | 0        | 0          | 0       | 5   |
| res.rs         | relk      | 3      | 0        | 0          | 0       | 3   |
| rt.rs          |           | 0      | 0        | 3          | 0       | 3   |
| scan.rs        | relk_agg  | 51     | 0        | 1          | 0       | 52  |
| scatter.rs     | relk_agg  | 4      | 2        | 0          | 0       | 6   |
| seen.rs        | relk_sort | 2      | 1        | 0          | 0       | 3   |
| simd.rs        | relk      | 5      | 8        | 0          | 12      | 25  |
| sort.rs        | relk_sort | 25     | 0        | 0          | 0       | 25  |
| structural.rs  | relk      | 6      | 0        | 0          | 0       | 6   |
| unpack.rs      | relk      | 2      | 0        | 0          | 0       | 2   |
| why.rs         |           | 0      | 2        | 0          | 0       | 2   |
| total          |           | 272    | 126      | 300        | 21      | 719 |

## Kernels without a caller in relcol

By the `use` lines of relcol and of the modules of relk that those reach, so by module: a module in use may hold a
function that nobody calls.

| crate kernel                  | operator that would call it        | what relcol runs there today                  |
|-------------------------------|------------------------------------|-----------------------------------------------|
| asc.rs order                  | sort or canon by several columns   | words.rt, grade.rt                            |
| seen.rs blocks                | groups of several sorted columns   | words.rt, sets.rt                             |
| scan.rs kscan                 | sum per list, running sums         | folds.rt, prefix.rt: own loops                |
| scatter.rs blocks             | fold by group numbers in any order | tally.rt for a sum, else a grade, then groups |
| gather.rs enc, of_pos         | a column read at computed places   | col.rt: its own take, pool.rt:dense           |
| structural.rs enc, flat, runs | a column read at computed places   | col.rt: its own take                          |
| join.rs join1                 | match on keys, one side distinct   | matching.rt, look.rt                          |
| reduce.rs bit_rows            | composition, division of bits      | no such operator                              |
| ew.rs floor64, round_even     | floor, round of a float column     | reals.rt, core's own two                      |

No module of relcol reaches `relk_csv`, `relk_group`, `ew.rt`, `reduce.rt` or `seen.rt`.

An ascending key column is not in the list: `look::groups` and `look::climbing` group it in one pass without a sort or a
hash, where rel calls `seen` (`Tab.runsOf`). They give each group's start, not a group number for every row, which is
all their readers ask. In `gr`, `ag`, `bysym` and `last` both run over the same column.

### scatter.rs blocks: a sum by a key that doesn't ascend

No query of the 29 runs it, and rel's `sumBy` sorts off runs (`byText`), so the rows `agz` and `agp` of `bench/engines`
were added: `ag` at 1e7 rows by size (2770 keys below 5429) and by price (27305 keys below 9663601). Millions of cycles
/ thousands of cache misses of one run, plain columns:

| what                                  | agz, 1     | agz, 8     | agp, 1     | agp, 8     |
|---------------------------------------|------------|------------|------------|------------|
| relcol, the whole query               | 2786/23754 | 3510/30438 | 3769/30408 | 4355/37505 |
| relk scatter, the sums                | 268/1361   | 514/2365   | 381/1688   | 510/2112   |
| relk scatter, the sums and first rows | 606/3990   | 1104/4718  | 727/3478   | 1003/3756  |

- The scatter's rows were timed outside the engine, in an unproved `-O3` build.
- What would still follow them is dropping the empty cells and ordering the groups by their first rows.
- relcol's coc counts are 2483/15447, 2670/21562, 3362/26852 and 3432/38197.
- relcol's rows were timed before it had `tally.rt`.
- `tally.rt` now adds up the rows of each key in one pass, with a cell for each key, by `scatter.rt:scatter` on words.
- It runs where the key does not ascend and its least and greatest differ by less than the number of rows.
- `scatter.rt:blocks`, the kernel over encoded columns, still has no caller.

### join.rs join1: a join on a key of two columns

rel calls `kjoin1` where `compHit` doesn't answer first, as on a key of two columns. No query of the 29 has one, so it
was timed outside the engine, in an unproved `-O3` build: `tick/sym` (1e7 rows) to `ref/sym` (4845 rows) with each
column taken twice as the key. Millions of cycles / thousands of cache misses of one run:

| what                | 1 thread | 8 threads |
|---------------------|----------|-----------|
| relcol's `matching` | 300/5454 | 329/6127  |
| relk `join::join1`  | 510/4756 | 544/5442  |

`join1` has its concatenated input columns ready in that time and still takes more cycles, so it isn't connected. It
misses the cache somewhat less.

## Items

| file           | crate item                          | status     | ours, proof or reason                    |
|----------------|-------------------------------------|------------|------------------------------------------|
| asc.rs         | ord_key                             | ported     | asc.rt:ord_key, proved                   |
| asc.rs         | order                               | ported     | asc.rt:order, proved                     |
| asc.rs         | pos_rows                            | ported     | asc.rt:pos_rows, proved                  |
| asc.rs         | Key::new                            | ported     | asc.rt:new, proved                       |
| asc.rs         | Key::code                           | ported     | asc.rt:code, proved                      |
| asc.rs         | Key::linear                         | ported     | asc.rt:linear, proved                    |
| asc.rs         | Key::span                           | ported     | asc.rt:span, proved                      |
| asc.rs         | Key::konst                          | ported     | asc.rt:konst, proved                     |
| asc.rs         | Key::codes                          | ported     | asc.rt:codes, proved                     |
| asc.rs         | Ix::of                              | ported     | asc.rt:of, proved                        |
| asc.rs         | Ix::get                             | ported     | asc.rt:get, proved                       |
| asc.rs         | Ix::nul                             | ported     | asc.rt:nul, proved                       |
| asc.rs         | Ix::dense                           | ported     | asc.rt:dense, proved                     |
| asc.rs         | permuted                            | ported     | asc.rt:permuted, proved                  |
| asc.rs         | RecordKeys::word                    | ported     | asc.rt:word, proved                      |
| asc.rs         | CountKeys::bucket                   | ported     | asc.rt:bucket, proved                    |
| asc.rs         | answers                             | ported     | asc.rt:answers, proved                   |
| asc.rs         | Cells::span                         | ported     | asc.rt:span, proved                      |
| asc.rs         | Cells::codes                        | ported     | asc.rt:codes, proved                     |
| asc.rs         | atoms                               | ported     | asc.rt:atoms, proved                     |
| asc.rs         | work                                | ported     | asc.rt:work, proved                      |
| asc.rs         | rank                                | ported     | asc.rt:rank, proved                      |
| asc.rs         | grade_cols                          | ported     | asc.rt:grade_cols, proved                |
| asc.rs         | sorted                              | ported     | asc.rt:sorted, proved                    |
| asc.rs         | grade                               | ported     | asc.rt:grade, proved                     |
| bitblk.rs      | word                                | ported     | bitblk.rt:word, proved                   |
| bitblk.rs      | live                                | ported     | bitblk.rt:live, proved                   |
| bitblk.rs      | mask_cmp                            | ported     | bitblk.rt:mask_cmp, proved               |
| bits.rs        | width_for                           | ported     | bits.rt:width_for, proved                |
| bits.rs        | lane_width                          | ported     | bits.rt:lane_width, proved               |
| blocks.rs      | Grid::lg                            | replaced   | the field Grid.lg                        |
| blocks.rs      | Grid::blk                           | ported     | blocks.rt:blk, proved                    |
| blocks.rs      | Grid::nblk                          | ported     | blocks.rt:nblk, proved                   |
| blocks.rs      | Grid::span                          | ported     | blocks.rt:span, proved                   |
| blocks.rs      | Grid::walk                          | replaced   | a loop over 0..nblk() with span          |
| blocks.rs      | Grid::tiles                         | replaced   | blocks.rt:Grid::tile                     |
| blocks.rs      | Blocks::new                         | ported     | blocks.rt:new, proved                    |
| blocks.rs      | Blocks::dense                       | ported     | blocks.rt:dense, proved                  |
| blocks.rs      | Blocks::pos                         | ported     | blocks.rt:pos, proved                    |
| blocks.rs      | Blocks::of                          | not needed | reads Lean's Enc object                  |
| blocks.rs      | Blocks::load                        | ported     | blocks.rt:load, proved                   |
| blocks.rs      | Blocks::load_w                      | replaced   | element type chosen by by_width!         |
| blocks.rs      | Blocks::view                        | ported     | blocks.rt:view, proved                   |
| blocks.rs      | Blocks::bounds                      | ported     | blocks.rt:bounds, proved                 |
| blocks.rs      | Blocks::word_span                   | ported     | blocks.rt:word_span, proved              |
| blocks.rs      | Blocks::range                       | ported     | blocks.rt:range, proved                  |
| c.rs           | pow                                 | replaced   | core's f64 methods                       |
| c.rs           | sqrt                                | replaced   | core's f64 methods                       |
| c.rs           | exp                                 | replaced   | core's f64 methods                       |
| c.rs           | log                                 | replaced   | core's f64 methods                       |
| c.rs           | sin                                 | replaced   | core's f64 methods                       |
| c.rs           | cos                                 | replaced   | core's f64 methods                       |
| c.rs           | tan                                 | replaced   | core's f64 methods                       |
| c.rs           | asin                                | replaced   | core's f64 methods                       |
| c.rs           | acos                                | replaced   | core's f64 methods                       |
| c.rs           | atan                                | replaced   | core's f64 methods                       |
| c.rs           | pow                                 | replaced   | core's f64 methods                       |
| c.rs           | sqrt                                | replaced   | core's f64 methods                       |
| c.rs           | exp                                 | replaced   | core's f64 methods                       |
| c.rs           | log                                 | replaced   | core's f64 methods                       |
| c.rs           | sin                                 | replaced   | core's f64 methods                       |
| c.rs           | cos                                 | replaced   | core's f64 methods                       |
| c.rs           | tan                                 | replaced   | core's f64 methods                       |
| c.rs           | asin                                | replaced   | core's f64 methods                       |
| c.rs           | acos                                | replaced   | core's f64 methods                       |
| c.rs           | atan                                | replaced   | core's f64 methods                       |
| c.rs           | pool                                | replaced   | pool.rt joins threads for each pass      |
| c.rs           | slice                               | replaced   | pool.rt joins threads for each pass      |
| c.rs           | run_map                             | replaced   | pool.rt joins threads for each pass      |
| c.rs           | Shared::put                         | replaced   | pool.rt joins threads for each pass      |
| c.rs           | shared                              | replaced   | pool.rt joins threads for each pass      |
| c.rs           | map_at                              | replaced   | pool.rt joins threads for each pass      |
| coc.rs         | Meta::parts                         | replaced   | typed slices, no buffer to split         |
| coc.rs         | Meta::sum_info                      | replaced   | typed slices, no buffer to split         |
| coc.rs         | Meta::new                           | ported     | coc.rt:new, proved                       |
| coc.rs         | Meta::res_end                       | ported     | coc.rt:res_end, proved                   |
| coc.rs         | Meta::blk                           | ported     | coc.rt:blk, proved                       |
| coc.rs         | Meta::w                             | ported     | coc.rt:w, proved                         |
| coc.rs         | Meta::nul                           | ported     | coc.rt:nul, proved                       |
| coc.rs         | Meta::grid                          | ported     | coc.rt:grid, proved                      |
| coc.rs         | Coc::attach                         | ported     | coc.rt:attach, proved                    |
| coc.rs         | Coc::std                            | ported     | coc.rt:std, proved                       |
| coc.rs         | Coc::blocks                         | ported     | coc.rt:blocks, proved                    |
| coc.rs         | Coc::decode_blk                     | ported     | coc.rt:decode_blk, proved                |
| coc.rs         | Coc::unpack_blk                     | ported     | coc.rt:unpack_blk, proved                |
| coc.rs         | load_sub                            | ported     | coc.rt:load_sub, proved                  |
| coc.rs         | load_lanes                          | ported     | coc.rt:load_lanes, proved                |
| coc.rs         | lanes                               | ported     | coc.rt:lanes, proved                     |
| coc.rs         | no_min                              | ported     | coc.rt:no_min, proved                    |
| coc.rs         | view                                | ported     | coc.rt:view, proved                      |
| codec.rs       | decode                              | ported     | codec.rt:decode, proved                  |
| codec.rs       | blk_cmp                             | ported     | codec.rt:blk_cmp, proved                 |
| codec.rs       | mask_fill                           | ported     | codec.rt:mask_fill, proved               |
| codec.rs       | expand                              | ported     | codec.rt:expand, proved                  |
| codec.rs       | res_mask_cmp                        | ported     | codec.rt:res_mask_cmp, proved            |
| codec.rs       | mask_blk                            | ported     | codec.rt:mask_blk, proved                |
| csv.rs         | nparts                              | ported     | csv.rt:nparts, proved                    |
| csv.rs         | encs                                | ported     | csv.rt:encs, proved                      |
| csv.rs         | map                                 | missing    | no code opens the file to read           |
| csv.rs         | shown                               | ported     | csv.rt:shown, proved                     |
| csv.rs         | Lexed::nul                          | replaced   | the field Lexed.nul                      |
| csv.rs         | lex                                 | ported     | csv.rt:lex, proved                       |
| csv.rs         | counts                              | missing    | the reader ends at lex                   |
| csv.rs         | parts                               | missing    | the writer's caller gives it as Load     |
| csv.rs         | dialect                             | missing    | stated in specs/Csv.antt only            |
| csv.rs         | schema                              | missing    | stated in specs/Csv.antt only            |
| csv.rs         | header                              | missing    | stated in specs/Csv.antt only            |
| csv.rs         | fill                                | missing    | fill_split: part 0 only, no caller       |
| csv.rs         | refusal                             | missing    | the reader ends at lex                   |
| csv.rs         | arity                               | ported     | csv.rt:arity, proved                     |
| csv.rs         | Cache::get                          | replaced   | csv.rt:word                              |
| csv.rs         | write                               | ported     | csv.rt:write, partial                    |
| csv.rs         | atoms                               | missing    | the writer's caller gives it as Load     |
| enc.rs         | Order::key                          | ported     | enc.rt:key, proved                       |
| enc.rs         | Order::holds                        | ported     | enc.rt:holds, proved                     |
| enc.rs         | Order::word                         | replaced   | the error value carries the number       |
| enc.rs         | pack_block                          | ported     | enc.rt:pack_block, proved                |
| enc.rs         | encode_meta_blk                     | ported     | enc.rt:encode_meta_blk, proved           |
| enc.rs         | incongruent                         | ported     | enc.rt:incongruent, proved               |
| enc.rs         | decode                              | ported     | enc.rt:decode, proved                    |
| enc.rs         | elts                                | replaced   | the element type is a type parameter     |
| enc.rs         | for_meta                            | replaced   | enc.rt:encode_meta_blk                   |
| enc.rs         | for_pack                            | ported     | enc.rt:for_pack, proved                  |
| enc.rs         | coc_sumnul                          | ported     | own.rt:coc_sumnul, proved                |
| enc.rs         | is_nul                              | ported     | enc.rt:is_nul, proved                    |
| enc.rs         | nul_meta                            | ported     | enc.rt:nul_meta, proved                  |
| enc.rs         | nul_pack                            | ported     | enc.rt:nul_pack, proved                  |
| enc.rs         | narrow                              | replaced   | the element type is a type parameter     |
| enc.rs         | move_meta                           | ported     | enc.rt:move_meta, proved                 |
| enc.rs         | move_pack                           | ported     | enc.rt:move_pack, proved                 |
| enc.rs         | Producer::block                     | ported     | enc.rt:block, proved                     |
| enc.rs         | Producer::take                      | ported     | enc.rt:take, proved                      |
| enc.rs         | Producer::shift                     | ported     | enc.rt:shift, proved                     |
| enc.rs         | Producer::scale                     | ported     | enc.rt:scale, proved                     |
| enc.rs         | Producer::konst                     | ported     | enc.rt:konst, proved                     |
| enc.rs         | Producer::bits                      | ported     | enc.rt:bits, proved                      |
| enc.rs         | Producer::ends                      | replaced   | sink.rt joins one column per thread      |
| enc.rs         | Producer::bound                     | ported     | enc.rt:bound, proved                     |
| enc.rs         | filled                              | replaced   | the element type is a type parameter     |
| enc.rs         | movable                             | ported     | enc.rt:movable, proved                   |
| enc.rs         | shiftable                           | ported     | enc.rt:shiftable, proved                 |
| enc.rs         | konst_meta                          | ported     | enc.rt:konst_meta, proved                |
| enc.rs         | bits_blk                            | ported     | enc.rt:bits_blk, proved                  |
| enc.rs         | ScaledBlock::write                  | ported     | enc.rt:write, proved                     |
| enc.rs         | move_blk                            | ported     | enc.rt:move_blk, proved                  |
| ew.rs          | floor64                             | ported     | ew.rt:floor64, proved                    |
| ew.rs          | round_even                          | ported     | ew.rt:round_even, proved                 |
| ffi.rs         | CCoc::lg                            | not needed | buffers under qrs's C entries            |
| ffi.rs         | sl                                  | not needed | buffers under qrs's C entries            |
| ffi.rs         | sl_mut                              | not needed | buffers under qrs's C entries            |
| ffi.rs         | CEnc::meta_blk                      | not needed | buffers under qrs's C entries            |
| ffi.rs         | CEnc::step                          | not needed | buffers under qrs's C entries            |
| ffi.rs         | CEnc::pack_at                       | not needed | buffers under qrs's C entries            |
| ffi.rs         | CEnc::stage                         | not needed | buffers under qrs's C entries            |
| ffi.rs         | CEnc::place                         | not needed | buffers under qrs's C entries            |
| ffi.rs         | Staged::room                        | not needed | buffers under qrs's C entries            |
| ffi.rs         | Arena::take                         | not needed | buffers under qrs's C entries            |
| ffi.rs         | Arena::room                         | not needed | buffers under qrs's C entries            |
| ffi.rs         | meta_view                           | not needed | the C border for qrs                     |
| ffi.rs         | qrs_coc_enc_open                    | not needed | the C border for qrs                     |
| ffi.rs         | qrs_coc_enc_plan                    | not needed | the C border for qrs                     |
| ffi.rs         | qrs_coc_enc_layout                  | not needed | the C border for qrs                     |
| ffi.rs         | enc_free                            | not needed | the C border for qrs                     |
| ffi.rs         | Sink::new                           | ported     | sink.rt:new, proved                      |
| ffi.rs         | Sink::each                          | not needed | buffers under qrs's C entries            |
| ffi.rs         | Sink::write_nul                     | ported     | sink.rt:write_nul, proved                |
| ffi.rs         | Sink::direct                        | ported     | sink.rt:direct, proved                   |
| ffi.rs         | Sink::staging                       | not needed | buffers under qrs's C entries            |
| ffi.rs         | Sink::staged                        | not needed | buffers under qrs's C entries            |
| ffi.rs         | Sink::lay                           | ported     | sink.rt:lay, proved                      |
| ffi.rs         | Sink::answer                        | ported     | sink.rt:answer, proved                   |
| ffi.rs         | Sink::answer_nul                    | ported     | sink.rt:answer_nul, proved               |
| ffi.rs         | Sink::bools                         | not needed | buffers under qrs's C entries            |
| ffi.rs         | Sink::finish                        | not needed | buffers under qrs's C entries            |
| ffi.rs         | Sink::step                          | ported     | sink.rt:step, proved                     |
| ffi.rs         | Sink::enc                           | not needed | buffers under qrs's C entries            |
| ffi.rs         | Sink::no_min                        | ported     | sink.rt:no_min, proved                   |
| ffi.rs         | Sink::order                         | ported     | sink.rt:order, proved                    |
| ffi/asc.rs     | key                                 | not needed | export to Lean, argument checks          |
| ffi/asc.rs     | qlean_k_asc                         | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | die                                 | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | view                                | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | qlean_coc_encode                    | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | qlean_coc_decode                    | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | qlean_k_nomin                       | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | elt_width                           | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | dec                                 | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | pos                                 | not needed | export to Lean, argument checks          |
| ffi/coc.rs     | encode                              | not needed | export to Lean, argument checks          |
| ffi/csv.rs     | qlean_csv_read                      | not needed | export to Lean, argument checks          |
| ffi/csv.rs     | qlean_csv_write                     | not needed | export to Lean, argument checks          |
| ffi/env.rs     | qlean_stop                          | not needed | export to Lean, argument checks          |
| ffi/gather.rs  | qlean_k_gather                      | not needed | export to Lean, argument checks          |
| ffi/join.rs    | qlean_k_join1                       | not needed | export to Lean, argument checks          |
| ffi/own.rs     | answer                              | not needed | export to Lean, argument checks          |
| ffi/own.rs     | qlean_own_write                     | not needed | export to Lean, argument checks          |
| ffi/own.rs     | qlean_own_map                       | not needed | export to Lean, argument checks          |
| ffi/own.rs     | qlean_own_write_one                 | not needed | export to Lean, argument checks          |
| ffi/own.rs     | qlean_own_head                      | not needed | export to Lean, argument checks          |
| ffi/reduce.rs  | qlean_k_bitrows                     | not needed | export to Lean, argument checks          |
| ffi/scan.rs    | qlean_k_scan                        | not needed | export to Lean, argument checks          |
| ffi/scatter.rs | blocks_view                         | not needed | export to Lean, argument checks          |
| ffi/scatter.rs | for_view                            | not needed | export to Lean, argument checks          |
| ffi/scatter.rs | no_nul                              | not needed | export to Lean, argument checks          |
| ffi/scatter.rs | except                              | not needed | export to Lean, argument checks          |
| ffi/scatter.rs | qlean_k_scatter                     | not needed | export to Lean, argument checks          |
| ffi/seen.rs    | qlean_k_seen                        | not needed | export to Lean, argument checks          |
| gather.rs      | enc                                 | ported     | gather.rt:enc, proved                    |
| gather.rs      | of_pos                              | ported     | gather.rt:of_pos, proved                 |
| gather.rs      | Frame::new                          | ported     | gather.rt:new, proved                    |
| gather.rs      | Frame::read                         | ported     | gather.rt:read, proved                   |
| gather.rs      | Frame::wide                         | ported     | gather.rt:wide, proved                   |
| gather.rs      | Take::fill                          | ported     | gather.rt:fill, proved                   |
| gather.rs      | Take::local_e                       | ported     | gather.rt:local_e, proved                |
| gather.rs      | Take::local                         | ported     | gather.rt:local, proved                  |
| ids.rs         | lane                                | ported     | ids.rt:lane, proved                      |
| ids.rs         | le                                  | ported     | ids.rt:le, proved                        |
| ids.rs         | unpack                              | ported     | ids.rt:unpack, proved                    |
| ids.rs         | whole_bytes                         | ported     | ids.rt:whole_bytes, proved               |
| ids.rs         | word                                | ported     | ids.rt:word, proved                      |
| join.rs        | Keys::key                           | ported     | join.rt:key, proved                      |
| join.rs        | Keys::exact                         | ported     | join.rt:exact, proved                    |
| join.rs        | Keys::eq                            | ported     | join.rt:eq, proved                       |
| join.rs        | Keys::cmp                           | ported     | join.rt:cmp, proved                      |
| join.rs        | Table::new                          | ported     | join.rt:new, proved                      |
| join.rs        | Table::home                         | ported     | join.rt:home, proved                     |
| join.rs        | Table::insert                       | ported     | join.rt:insert, proved                   |
| join.rs        | Table::find                         | ported     | join.rt:find, proved                     |
| join.rs        | join1                               | ported     | join.rt:join1, proved                    |
| key.rs         | Keys::at                            | ported     | key.rt:at, proved                        |
| key.rs         | Keys::len                           | ported     | key.rt:len, proved                       |
| key.rs         | Pass::run                           | ported     | key.rt:run, proved                       |
| key.rs         | rank32                              | ported     | key.rt:rank32, proved                    |
| key.rs         | rank64                              | ported     | key.rt:rank64, proved                    |
| key.rs         | bytes                               | ported     | key.rt:bytes, proved                     |
| key.rs         | each                                | ported     | key.rt:each, proved                      |
| kwin.rs        | dense_bits                          | ported     | kwin.rt:dense_bits, proved               |
| kwin.rs        | key_flip                            | ported     | kwin.rt:key_flip, proved                 |
| kwin.rs        | mask                                | ported     | kwin.rt:mask, proved                     |
| kwin.rs        | keys_blk                            | ported     | kwin.rt:keys_blk, proved                 |
| kwin.rs        | ends                                | ported     | kwin.rt:ends, proved                     |
| kwin.rs        | key_ends                            | ported     | kwin.rt:key_ends, proved                 |
| kwin.rs        | range                               | ported     | kwin.rt:range, proved                    |
| lean.rs        | lean_alloc_object                   | not needed | the Lean object border                   |
| lean.rs        | mi_malloc_small                     | not needed | the Lean object border                   |
| lean.rs        | lean_inc_heartbeat                  | not needed | the Lean object border                   |
| lean.rs        | lean_internal_panic_out_of_memory   | not needed | the Lean object border                   |
| lean.rs        | lean_dec_ref_cold                   | not needed | the Lean object border                   |
| lean.rs        | lean_mk_string                      | not needed | the Lean object border                   |
| lean.rs        | lean_mk_io_user_error               | not needed | the Lean object border                   |
| lean.rs        | lean_decode_io_error                | not needed | the Lean object border                   |
| lean.rs        | lean_register_external_class        | not needed | the Lean object border                   |
| lean.rs        | lean_apply_1                        | not needed | the Lean object border                   |
| lean.rs        | lean_apply_2                        | not needed | the Lean object border                   |
| lean.rs        | lean_apply_3                        | not needed | the Lean object border                   |
| lean.rs        | lean_apply_4                        | not needed | the Lean object border                   |
| lean.rs        | lean_apply_5                        | not needed | the Lean object border                   |
| lean.rs        | lean_apply_n                        | not needed | the Lean object border                   |
| lean.rs        | lean_mark_mt                        | not needed | the Lean object border                   |
| lean.rs        | lean_mark_persistent                | not needed | the Lean object border                   |
| lean.rs        | lean_copy_byte_array                | not needed | the Lean object border                   |
| lean.rs        | lean_big_usize_to_nat               | not needed | the Lean object border                   |
| lean.rs        | is_scalar                           | not needed | the Lean object border                   |
| lean.rs        | box_                                | not needed | the Lean object border                   |
| lean.rs        | unbox                               | not needed | the Lean object border                   |
| lean.rs        | align                               | not needed | the Lean object border                   |
| lean.rs        | ptr_tag                             | not needed | the Lean object border                   |
| lean.rs        | ptr_other                           | not needed | the Lean object border                   |
| lean.rs        | obj_tag                             | not needed | the Lean object border                   |
| lean.rs        | is_mt                               | not needed | the Lean object border                   |
| lean.rs        | is_st                               | not needed | the Lean object border                   |
| lean.rs        | is_persistent                       | not needed | the Lean object border                   |
| lean.rs        | is_exclusive                        | not needed | the Lean object border                   |
| lean.rs        | is_shared                           | not needed | the Lean object border                   |
| lean.rs        | is_ctor                             | not needed | the Lean object border                   |
| lean.rs        | inc_ref_n                           | not needed | the Lean object border                   |
| lean.rs        | inc_ref                             | not needed | the Lean object border                   |
| lean.rs        | dec_ref                             | not needed | the Lean object border                   |
| lean.rs        | inc                                 | not needed | the Lean object border                   |
| lean.rs        | inc_n                               | not needed | the Lean object border                   |
| lean.rs        | dec                                 | not needed | the Lean object border                   |
| lean.rs        | set_st_header                       | not needed | the Lean object border                   |
| lean.rs        | set_non_heap_header                 | not needed | the Lean object border                   |
| lean.rs        | alloc_small_object                  | not needed | the Lean object border                   |
| lean.rs        | alloc_ctor_memory                   | not needed | the Lean object border                   |
| lean.rs        | alloc_ctor                          | not needed | the Lean object border                   |
| lean.rs        | ctor_num_objs                       | not needed | the Lean object border                   |
| lean.rs        | ctor_obj_cptr                       | not needed | the Lean object border                   |
| lean.rs        | ctor_scalar_cptr                    | not needed | the Lean object border                   |
| lean.rs        | ctor_get                            | not needed | the Lean object border                   |
| lean.rs        | ctor_set                            | not needed | the Lean object border                   |
| lean.rs        | ctor_set_tag                        | not needed | the Lean object border                   |
| lean.rs        | ctor_release                        | not needed | the Lean object border                   |
| lean.rs        | ctor_get_usize                      | not needed | the Lean object border                   |
| lean.rs        | ctor_set_usize                      | not needed | the Lean object border                   |
| lean.rs        | ctor_get_scalar                     | not needed | the Lean object border                   |
| lean.rs        | ctor_set_scalar                     | not needed | the Lean object border                   |
| lean.rs        | alloc_array                         | not needed | the Lean object border                   |
| lean.rs        | array_size                          | not needed | the Lean object border                   |
| lean.rs        | array_capacity                      | not needed | the Lean object border                   |
| lean.rs        | array_cptr                          | not needed | the Lean object border                   |
| lean.rs        | array_set_size                      | not needed | the Lean object border                   |
| lean.rs        | array_get_core                      | not needed | the Lean object border                   |
| lean.rs        | array_set_core                      | not needed | the Lean object border                   |
| lean.rs        | alloc_sarray                        | not needed | the Lean object border                   |
| lean.rs        | sarray_elem_size                    | not needed | the Lean object border                   |
| lean.rs        | sarray_size                         | not needed | the Lean object border                   |
| lean.rs        | sarray_capacity                     | not needed | the Lean object border                   |
| lean.rs        | sarray_set_size                     | not needed | the Lean object border                   |
| lean.rs        | sarray_cptr                         | not needed | the Lean object border                   |
| lean.rs        | box_uint32                          | not needed | the Lean object border                   |
| lean.rs        | unbox_uint32                        | not needed | the Lean object border                   |
| lean.rs        | box_uint64                          | not needed | the Lean object border                   |
| lean.rs        | box_usize                           | not needed | the Lean object border                   |
| lean.rs        | box_float                           | not needed | the Lean object border                   |
| lean.rs        | box_float32                         | not needed | the Lean object border                   |
| lean.rs        | unbox_uint64                        | not needed | the Lean object border                   |
| lean.rs        | unbox_usize                         | not needed | the Lean object border                   |
| lean.rs        | unbox_float                         | not needed | the Lean object border                   |
| lean.rs        | unbox_float32                       | not needed | the Lean object border                   |
| lean.rs        | set_non_heap_header_for_big         | not needed | the Lean object border                   |
| lean.rs        | usize_to_nat                        | not needed | the Lean object border                   |
| lean.rs        | io_result_mk_ok                     | not needed | the Lean object border                   |
| lean.rs        | io_result_mk_error                  | not needed | the Lean object border                   |
| lean.rs        | io_result_is_ok                     | not needed | the Lean object border                   |
| lean.rs        | io_result_is_error                  | not needed | the Lean object border                   |
| lean.rs        | io_result_get_value                 | not needed | the Lean object border                   |
| lean.rs        | io_result_get_error                 | not needed | the Lean object border                   |
| lean.rs        | string_size                         | not needed | the Lean object border                   |
| lean.rs        | string_len                          | not needed | the Lean object border                   |
| lean.rs        | string_capacity                     | not needed | the Lean object border                   |
| lean.rs        | string_cstr                         | not needed | the Lean object border                   |
| lean.rs        | alloc_external                      | not needed | the Lean object border                   |
| lean.rs        | get_external_class                  | not needed | the Lean object border                   |
| lean.rs        | get_external_data                   | not needed | the Lean object border                   |
| lean.rs        | O::from_raw                         | not needed | the Lean object border                   |
| lean.rs        | O::borrow                           | not needed | the Lean object border                   |
| lean.rs        | O::into_raw                         | not needed | the Lean object border                   |
| lean.rs        | boxed                               | not needed | the Lean object border                   |
| lean.rs        | B::p                                | not needed | the Lean object border                   |
| lean.rs        | B::to_owned                         | not needed | the Lean object border                   |
| lean.rs        | B::is_scalar                        | not needed | the Lean object border                   |
| lean.rs        | B::unbox                            | not needed | the Lean object border                   |
| lean.rs        | B::usize_field                      | not needed | the Lean object border                   |
| lean.rs        | B::u8_field                         | not needed | the Lean object border                   |
| lean.rs        | B::unbox_u64                        | not needed | the Lean object border                   |
| lean.rs        | B::tag                              | not needed | the Lean object border                   |
| lean.rs        | B::field                            | not needed | the Lean object border                   |
| lean.rs        | B::array                            | not needed | the Lean object border                   |
| lean.rs        | B::words                            | not needed | the Lean object border                   |
| lean.rs        | B::bytes                            | not needed | the Lean object border                   |
| lean.rs        | SArr::new                           | not needed | the Lean object border                   |
| lean.rs        | SArr::with_capacity                 | not needed | the Lean object border                   |
| lean.rs        | SArr::set_size                      | not needed | the Lean object border                   |
| lean.rs        | SArr::bytes_mut                     | not needed | the Lean object border                   |
| lean.rs        | SArr::capacity_mut                  | not needed | the Lean object border                   |
| lean.rs        | ctor                                | not needed | the Lean object border                   |
| lean.rs        | arr_words                           | not needed | the Lean object border                   |
| lean.rs        | arr                                 | not needed | the Lean object border                   |
| lean.rs        | box_u64                             | not needed | the Lean object border                   |
| lean.rs        | box_f64                             | not needed | the Lean object border                   |
| lean.rs        | box_usize_o                         | not needed | the Lean object border                   |
| lean.rs        | nat                                 | not needed | the Lean object border                   |
| lean.rs        | string_c                            | not needed | the Lean object border                   |
| lean.rs        | string                              | not needed | the Lean object border                   |
| lean.rs        | Io::ok                              | not needed | the Lean object border                   |
| lean.rs        | Io::err                             | not needed | the Lean object border                   |
| lean.rs        | Io::errno                           | not needed | the Lean object border                   |
| lean.rs        | Io::user                            | not needed | the Lean object border                   |
| lean.rs        | apply                               | not needed | the Lean object border                   |
| lean.rs        | O::mark_mt                          | not needed | the Lean object border                   |
| lean.rs        | O::persist                          | not needed | the Lean object border                   |
| lean.rs        | O::exclusive                        | not needed | the Lean object border                   |
| lean.rs        | O::shared_bytes_mut                 | not needed | the Lean object border                   |
| lean.rs        | O::set_size                         | not needed | the Lean object border                   |
| lean.rs        | O::into_exclusive                   | not needed | the Lean object border                   |
| lean.rs        | B::is_mt                            | not needed | the Lean object border                   |
| lean.rs        | B::str_bytes                        | not needed | the Lean object border                   |
| lean.rs        | B::cstr                             | not needed | the Lean object border                   |
| lean.rs        | B::external                         | not needed | the Lean object border                   |
| lean.rs        | Ext::foreach                        | not needed | the Lean object border                   |
| lean.rs        | ext_finalize                        | not needed | the Lean object border                   |
| lean.rs        | ext_foreach                         | not needed | the Lean object border                   |
| lean.rs        | Class::new                          | not needed | the Lean object border                   |
| lean.rs        | Class::get                          | not needed | the Lean object border                   |
| lean.rs        | Class::alloc                        | not needed | the Lean object border                   |
| lean.rs        | Once::new                           | not needed | the Lean object border                   |
| lean.rs        | Once::with                          | not needed | the Lean object border                   |
| lean.rs        | Once::get                           | not needed | the Lean object border                   |
| lean.rs        | Once::set                           | not needed | the Lean object border                   |
| lean.rs        | Slot::new                           | not needed | the Lean object border                   |
| lean.rs        | Slot::set                           | not needed | the Lean object border                   |
| lean.rs        | Slot::get                           | not needed | the Lean object border                   |
| lean.rs        | sarrays_in                          | not needed | the Lean object border                   |
| lean.rs        | abi_len                             | not needed | the Lean object border                   |
| lean.rs        | abi_row                             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_scalar                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_box                         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_unbox                       | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_align                       | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ptr_tag                     | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ptr_other                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_obj_tag                     | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_mt                       | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_st                       | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_persistent               | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_exclusive                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_shared                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_is_ctor                     | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_inc_ref_n                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_inc_ref                     | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_dec_ref                     | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_inc                         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_inc_n                       | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_dec                         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_set_st_header               | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_set_non_heap_header         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_alloc_small_object          | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_alloc_ctor_memory           | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_alloc_ctor                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_num_objs               | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_obj_cptr               | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_scalar_cptr            | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get                    | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set                    | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_tag                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_release                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get_usize              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_usize              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_alloc_array                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_array_size                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_array_capacity              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_array_cptr                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_array_set_size              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_array_get_core              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_array_set_core              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_alloc_sarray                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_sarray_elem_size            | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_sarray_size                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_sarray_capacity             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_sarray_set_size             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_sarray_cptr                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_box_uint32                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_unbox_uint32                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_box_uint64                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_box_usize                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_box_float                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_box_float32                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_unbox_uint64                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_unbox_usize                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_unbox_float                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_unbox_float32               | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_set_non_heap_header_for_big | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_usize_to_nat                | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_result_mk_ok             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_result_mk_error          | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_result_is_ok             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_result_is_error          | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_result_get_value         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_result_get_error         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_string_size                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_string_len                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_string_capacity             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_string_cstr                 | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_alloc_external              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_get_external_class          | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_get_external_data           | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_string                      | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_str_bytes                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_ok                       | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_errno                    | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_io_user                     | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_nat                         | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_exclusive                   | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_into_exclusive              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_shared_bytes_mut            | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_sarrays_in                  | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get_uint8              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get_uint16             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get_uint32             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get_uint64             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_get_float              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_uint8              | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_uint16             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_uint32             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_uint64             | not needed | the Lean object border                   |
| lean.rs        | qrs_abi_ctor_set_float              | not needed | the Lean object border                   |
| os.rs          | __errno_location                    | replaced   | std and core::os                         |
| os.rs          | __xpg_strerror_r                    | replaced   | std and core::os                         |
| os.rs          | errno                               | replaced   | std and core::os                         |
| os.rs          | open                                | replaced   | std and core::os                         |
| os.rs          | close                               | replaced   | std and core::os                         |
| os.rs          | write                               | replaced   | std and core::os                         |
| os.rs          | copy_file_range                     | replaced   | std and core::os                         |
| os.rs          | fstat                               | replaced   | std and core::os                         |
| os.rs          | stat                                | replaced   | std and core::os                         |
| os.rs          | fchmod                              | replaced   | std and core::os                         |
| os.rs          | mmap                                | replaced   | std and core::os                         |
| os.rs          | munmap                              | replaced   | std and core::os                         |
| os.rs          | rename                              | replaced   | std and core::os                         |
| os.rs          | unlink                              | replaced   | std and core::os                         |
| os.rs          | mkdir                               | replaced   | std and core::os                         |
| os.rs          | realpath                            | replaced   | std and core::os                         |
| os.rs          | getpid                              | replaced   | std and core::os                         |
| os.rs          | getenv                              | replaced   | std and core::os                         |
| os.rs          | sysconf                             | replaced   | std and core::os                         |
| os.rs          | exit                                | replaced   | std and core::os                         |
| os.rs          | ok                                  | replaced   | std and core::os                         |
| os.rs          | write_all                           | replaced   | std and core::os                         |
| os.rs          | File::open                          | replaced   | std and core::os                         |
| os.rs          | File::into_raw                      | replaced   | std and core::os                         |
| os.rs          | File::close                         | replaced   | std and core::os                         |
| os.rs          | File::stat                          | replaced   | std and core::os                         |
| os.rs          | File::fchmod                        | replaced   | std and core::os                         |
| os.rs          | File::write_all                     | replaced   | std and core::os                         |
| os.rs          | copy_all                            | replaced   | std and core::os                         |
| os.rs          | Spin::new                           | replaced   | std and core::os                         |
| os.rs          | Spin::with                          | replaced   | std and core::os                         |
| os.rs          | stat                                | replaced   | std and core::os                         |
| os.rs          | rename                              | replaced   | std and core::os                         |
| os.rs          | unlink                              | replaced   | std and core::os                         |
| os.rs          | mkdir                               | replaced   | std and core::os                         |
| os.rs          | realpath                            | replaced   | std and core::os                         |
| os.rs          | getpid                              | replaced   | std and core::os                         |
| os.rs          | Buf::new                            | replaced   | std and core::os                         |
| os.rs          | Buf::bytes                          | replaced   | std and core::os                         |
| os.rs          | eprint                              | replaced   | std and core::os                         |
| os.rs          | exit                                | replaced   | std and core::os                         |
| os.rs          | getenv                              | replaced   | std and core::os                         |
| os.rs          | sysconf                             | replaced   | std and core::os                         |
| os.rs          | Map::file                           | replaced   | std and core::os                         |
| os.rs          | Map::as_slice                       | replaced   | std and core::os                         |
| os.rs          | Map::leak                           | replaced   | std and core::os                         |
| os.rs          | Map::unmap                          | replaced   | std and core::os                         |
| own.rs         | nparts                              | ported     | own.rt:nparts, proved                    |
| own.rs         | refuse_head                         | replaced   | own.rt:Fail                              |
| own.rs         | write_head                          | ported     | own.rt:write_head, proved                |
| own.rs         | text                                | replaced   | own.rt:Fail                              |
| own.rs         | write_segs                          | ported     | own.rt:write_segs, no contract           |
| own.rs         | mkdirs                              | ported     | own.rt:mkdirs, no contract (std::fs)     |
| own.rs         | replace                             | ported     | own.rt:replace, no contract (std::fs)    |
| own.rs         | replace_by                          | replaced   | own.rt:replace, takes the segments       |
| own.rs         | write                               | ported     | own.rt:write, no contract (std::fs)      |
| own.rs         | le                                  | replaced   | Elt::load                                |
| own.rs         | head                                | ported     | own.rt:head, proved                      |
| own.rs         | check                               | ported     | own.rt:check, proved                     |
| own.rs         | check_coc                           | ported     | own.rt:check_coc, proved                 |
| own.rs         | qtype_code                          | ported     | own.rt:qtype_code, proved                |
| own.rs         | qtype_of_code                       | ported     | own.rt:qtype_of_code, proved             |
| own.rs         | fit                                 | ported     | own.rt:fit, proved                       |
| own.rs         | map_at                              | ported     | own.rt:map_at, partial                   |
| own.rs         | head_at                             | ported     | own.rt:head_at, partial                  |
| own.rs         | map_with                            | ported     | own.rt:map_with, proved                  |
| pod.rs         | Elt::wrap                           | ported     | pod.rt:wrap, proved                      |
| pod.rs         | Elt::bits                           | ported     | pod.rt:bits, proved                      |
| pod.rs         | Elt::i                              | ported     | pod.rt:i, proved                         |
| pod.rs         | cast                                | replaced   | Elt::load and Elt::store                 |
| pod.rs         | cast_mut                            | replaced   | Elt::load and Elt::store                 |
| pod.rs         | bytes                               | replaced   | Elt::load and Elt::store                 |
| pod.rs         | uninit                              | ported     | pod.rt:uninit, proved                    |
| pod.rs         | vec_of                              | ported     | noroom lib.rt:vec_of, proved             |
| pod.rs         | zeros                               | ported     | pod.rt:zeros, proved                     |
| pod.rs         | collect_of                          | replaced   | a loop that pushes                       |
| pod.rs         | try_uninit                          | replaced   | noroom lib.rt:vec_of; none uninitialised |
| pod.rs         | bytes_mut                           | replaced   | Elt::load and Elt::store                 |
| pod.rs         | Scr::new                            | ported     | pod.rt:new, proved                       |
| pod.rs         | Scr::uninit                         | ported     | pod.rt:uninit, proved                    |
| pool.rs        | pthread_create                      | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | pthread_detach                      | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | syscall                             | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | cut                                 | ported     | pool.rt:cut, proved                      |
| pool.rs        | ticks                               | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | wait                                | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | cpu_count                           | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | env_threads                         | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | worker                              | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | Pool::new                           | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | Pool::with_at                       | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | Pool::width                         | ported     | pool.rt:width, partial                   |
| pool.rs        | Pool::worth                         | ported     | pool.rt:worth, proved                    |
| pool.rs        | Pool::add                           | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | Pool::slice                         | ported     | pool.rt:slice, proved                    |
| pool.rs        | Pool::start                         | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | Pool::enter                         | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | nop                                 | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | run_c                               | replaced   | pool.rt joins threads for each pass      |
| pool.rs        | Pool::run_c                         | replaced   | pool.rt joins threads for each pass      |
| reduce.rs      | col_bits                            | ported     | reduce.rt:col_bits, proved               |
| reduce.rs      | Seq::new                            | ported     | reduce.rt:new, proved                    |
| reduce.rs      | Seq::get                            | ported     | reduce.rt:get, proved                    |
| reduce.rs      | Seq::rest                           | ported     | reduce.rt:rest, proved                   |
| reduce.rs      | bit_rows                            | ported     | reduce.rt:bit_rows, proved               |
| res.rs         | res_get                             | ported     | res.rt:res_get, proved                   |
| res.rs         | res_get_in                          | ported     | res.rt:res_get_in, proved                |
| res.rs         | res_pack_scalar                     | ported     | res.rt:res_pack_scalar, proved           |
| rt.rs          | panic                               | not needed | no_std panic and unwinding               |
| rt.rs          | rust_eh_personality                 | not needed | no_std panic and unwinding               |
| rt.rs          | _Unwind_Resume                      | not needed | no_std panic and unwinding               |
| scan.rs        | qtype_width                         | ported     | scan.rt:qtype_width, proved              |
| scan.rs        | op_eval                             | ported     | scan.rt:op_eval, proved                  |
| scan.rs        | reads_divisor                       | ported     | scan.rt:reads_divisor, proved            |
| scan.rs        | op_word                             | ported     | scan.rt:op_word, proved                  |
| scan.rs        | mix_word                            | ported     | scan.rt:mix_word, proved                 |
| scan.rs        | fto_word                            | ported     | scan.rt:fto_word, proved                 |
| scan.rs        | op_code                             | not needed | reads Lean's Op object                   |
| scan.rs        | cast_word                           | ported     | scan.rt:cast_word, proved                |
| scan.rs        | raw_all                             | ported     | scan.rt:raw_all, proved                  |
| scan.rs        | Col::of                             | ported     | scan.rt:of, proved                       |
| scan.rs        | Col::load                           | ported     | scan.rt:load, proved                     |
| scan.rs        | Col::nuls                           | ported     | scan.rt:nuls, proved                     |
| scan.rs        | Col::has_nul                        | ported     | scan.rt:has_nul, proved                  |
| scan.rs        | Col::first_nul                      | ported     | scan.rt:first_nul, proved                |
| scan.rs        | Col::coc                            | ported     | scan.rt:coc, proved                      |
| scan.rs        | Col::konst                          | ported     | scan.rt:konst, proved                    |
| scan.rs        | Col::pos_blk                        | ported     | scan.rt:pos_blk, proved                  |
| scan.rs        | Col::ends                           | ported     | scan.rt:ends, proved                     |
| scan.rs        | Col::run                            | ported     | scan.rt:run, proved                      |
| scan.rs        | Col::words                          | ported     | scan.rt:words, proved                    |
| scan.rs        | Span::of                            | ported     | scan.rt:of, proved                       |
| scan.rs        | Span::then                          | ported     | scan.rt:then, proved                     |
| scan.rs        | ChainDivisor::prepare               | ported     | scan.rt:prepare, proved                  |
| scan.rs        | ChainDivisor::apply                 | ported     | scan.rt:apply, proved                    |
| scan.rs        | ChainDivisor::map                   | ported     | scan.rt:map, proved                      |
| scan.rs        | Scan::col                           | ported     | scan.rt:col, proved                      |
| scan.rs        | Scan::seg_bits                      | ported     | scan.rt:seg_bits, proved                 |
| scan.rs        | Scan::classify_seg                  | ported     | scan.rt:classify_seg, proved             |
| scan.rs        | Scan::nul_bits                      | ported     | scan.rt:nul_bits, proved                 |
| scan.rs        | Scan::block                         | ported     | scan.rt:block, proved                    |
| scan.rs        | Scan::fold                          | ported     | scan.rt:fold, proved                     |
| scan.rs        | Scan::summary                       | ported     | scan.rt:summary, proved                  |
| scan.rs        | Scan::reduce                        | ported     | scan.rt:reduce, proved                   |
| scan.rs        | Scan::fold_ends                     | ported     | scan.rt:fold_ends, proved                |
| scan.rs        | Scan::next                          | ported     | scan.rt:next, proved                     |
| scan.rs        | Scan::moved                         | ported     | scan.rt:moved, proved                    |
| scan.rs        | Scan::monoid                        | ported     | scan.rt:monoid, proved                   |
| scan.rs        | Scan::carries                       | ported     | scan.rt:carries, proved                  |
| scan.rs        | Scan::zero                          | ported     | scan.rt:zero, proved                     |
| scan.rs        | Scan::cmp_blk                       | ported     | scan.rt:cmp_blk, proved                  |
| scan.rs        | Scan::pre_span                      | ported     | scan.rt:pre_span, proved                 |
| scan.rs        | Scan::col_konst                     | ported     | scan.rt:col_konst, proved                |
| scan.rs        | Scan::pre_run                       | ported     | scan.rt:pre_run, proved                  |
| scan.rs        | Scan::konst_in                      | ported     | scan.rt:konst_in, proved                 |
| scan.rs        | Scan::konst_blk                     | ported     | scan.rt:konst_blk, proved                |
| scan.rs        | Scan::map_span                      | ported     | scan.rt:map_span, proved                 |
| scan.rs        | Scan::block_span                    | ported     | scan.rt:block_span, proved               |
| scan.rs        | Scan::aff_of                        | ported     | scan.rt:aff_of, proved                   |
| scan.rs        | Scan::one                           | ported     | scan.rt:one, proved                      |
| scan.rs        | Scan::varies                        | ported     | scan.rt:varies, proved                   |
| scan.rs        | Scan::shift_of                      | ported     | scan.rt:shift_of, proved                 |
| scan.rs        | kscan                               | ported     | scan.rt:kscan, proved                    |
| scatter.rs     | blocks                              | ported     | scatter.rt:blocks, proved                |
| scatter.rs     | Side::split                         | replaced   | a vector of words and one of sides       |
| scatter.rs     | Side::parts                         | replaced   | a vector of words and one of sides       |
| scatter.rs     | Side::row                           | ported     | scatter.rt:row, proved                   |
| scatter.rs     | Side::off                           | ported     | scatter.rt:off, proved                   |
| scatter.rs     | Side::val                           | ported     | scatter.rt:val, proved                   |
| seen.rs        | unsorted                            | replaced   | seen.rt:SeenErr                          |
| seen.rs        | blocks                              | ported     | seen.rt:blocks, proved                   |
| seen.rs        | Groups::bit                         | ported     | seen.rt:bit, proved                      |
| simd.rs        | prefetch                            | missing    | a hint, speed only; core has none        |
| simd.rs        | prefix_add                          | ported     | simd.rt:prefix_add, proved               |
| simd.rs        | res_unpack                          | ported     | simd.rt:res_unpack, proved               |
| simd.rs        | res_unpack_add                      | ported     | simd.rt:res_unpack_add, proved           |
| simd.rs        | res_vcmp                            | ported     | simd.rt:res_vcmp, proved                 |
| simd.rs        | unpack16_u8                         | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | unpack16                            | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | unpack32                            | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | unpack64                            | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | add16_u8                            | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | add16_i16                           | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | add16_i32                           | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | add16_i64                           | replaced   | simd512.rt:unpack_add, widths 1..57      |
| simd.rs        | add32_i32                           | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | add32_i64                           | replaced   | simd512.rt:unpack_add, widths 1..57      |
| simd.rs        | add64_i64                           | replaced   | simd512.rt:unpack_add, widths 1..57      |
| simd.rs        | vcmp16                              | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | vcmp32                              | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | vcmp64                              | missing    | AVX-512 form; portable one is ported     |
| simd.rs        | pack16_u8                           | replaced   | simd512.rt:pack_less, widths 1..57       |
| simd.rs        | pack16                              | replaced   | simd512.rt:pack_less, widths 1..57       |
| simd.rs        | pack32                              | replaced   | simd512.rt:pack_less, widths 1..57       |
| simd.rs        | pack64                              | replaced   | simd512.rt:pack_less, widths 1..57       |
| simd.rs        | res_pack                            | replaced   | simd.rt:res_pack_less at base 0          |
| simd.rs        | res_pack_less                       | ported     | simd.rt:res_pack_less, proved            |
| sort.rs        | Mm::new                             | ported     | sort.rt:new, proved                      |
| sort.rs        | Mm::four                            | ported     | sort.rt:four, proved                     |
| sort.rs        | Mm::one                             | ported     | sort.rt:one, proved                      |
| sort.rs        | Mm::done                            | ported     | sort.rt:done, proved                     |
| sort.rs        | keys_range                          | ported     | sort.rt:keys_range, proved               |
| sort.rs        | Ksrc::grid                          | ported     | sort.rt:grid, proved                     |
| sort.rs        | Ksrc::blk                           | ported     | sort.rt:blk, proved                      |
| sort.rs        | Ksrc::range                         | ported     | sort.rt:range, proved                    |
| sort.rs        | ksrc_part                           | ported     | sort.rt:ksrc_part, proved                |
| sort.rs        | grade_runs                          | ported     | sort.rt:grade_runs, proved               |
| sort.rs        | sk_countable                        | ported     | sort.rt:sk_countable, proved             |
| sort.rs        | count                               | ported     | sort.rt:count, proved                    |
| sort.rs        | count_by                            | ported     | sort.rt:count_by, proved                 |
| sort.rs        | grade_count                         | ported     | sort.rt:grade_count, proved              |
| sort.rs        | grade_perm                          | ported     | sort.rt:grade_perm, proved               |
| sort.rs        | sk_digit                            | ported     | sort.rt:sk_digit, proved                 |
| sort.rs        | grade_radix                         | ported     | sort.rt:grade_radix, proved              |
| sort.rs        | radix                               | ported     | sort.rt:radix, proved                    |
| sort.rs        | grade_src                           | ported     | sort.rt:grade_src, proved                |
| sort.rs        | grade_keys                          | ported     | sort.rt:grade_keys, proved               |
| sort.rs        | asc_blk                             | ported     | sort.rt:asc_blk, proved                  |
| sort.rs        | ascending_enc                       | ported     | sort.rt:ascending_enc, proved            |
| sort.rs        | order_runs                          | ported     | sort.rt:order_runs, proved               |
| sort.rs        | order_enc                           | ported     | sort.rt:order_enc, proved                |
| sort.rs        | order_keyed                         | ported     | sort.rt:order_keyed, proved              |
| structural.rs  | word                                | ported     | structural.rt:word, proved               |
| structural.rs  | all_below                           | ported     | structural.rt:all_below, proved          |
| structural.rs  | flat                                | ported     | structural.rt:flat, proved               |
| structural.rs  | runs                                | ported     | structural.rt:runs, proved               |
| structural.rs  | enc_w                               | ported     | structural.rt:enc_w, proved              |
| structural.rs  | enc                                 | ported     | structural.rt:enc, proved                |
| unpack.rs      | lanes_of                            | ported     | unpack.rt:lanes_of, proved               |
| unpack.rs      | res_unpack_scalar                   | ported     | unpack.rt:res_unpack_scalar, proved      |
| why.rs         | Why::new                            | replaced   | refusals are enum values                 |
| why.rs         | Why::say                            | replaced   | refusals are enum values                 |

## Nested lists: ends and items

A list column is stored as the ends of its rows' lists and a column of the items. The items keep the form of their source, coc or
plain. The ends are a plain `Vec<usize>` (`relcol/src/runs.rt`) or a formula, never coc. `bench/nested`, a proved build, measured
the four forms, of which it has only cc now: p = plain, c = coc, ends first. Time in ms, median of 21 runs on a Ryzen 9 9900X; scan sums each list.

| data                    | form | MB    | scan, 1 thread | scan, 8 | scan, 24 | 100000 random rows, 1 thread |
|-------------------------|------|-------|----------------|---------|----------|------------------------------|
| bytes of each word      | pp   | 768.5 | 116.1          | 15.9    | 13.2     | 9.3                          |
|                         | cp   | 671.0 | 118.1          | 16.1    | 11.8     | 9.8                          |
|                         | pc   | 206.1 | 121.5          | 16.6    | 9.0      | 12.8                         |
|                         | cc   | 108.6 | 123.2          | 16.9    | 9.9      | 12.9                         |
| word lengths of a line  | pp   | 138.1 | 18.1           | 2.6     | 2.3      | 8.5                          |
|                         | cp   | 126.2 | 18.2           | 2.5     | 2.1      | 6.4                          |
|                         | pc   | 27.2  | 19.2           | 2.7     | 1.9      | 11.2                         |
|                         | cc   | 15.3  | 19.6           | 2.8     | 1.9      | 7.3                          |
| ids of a parent's items | pp   | 524.2 | 87.8           | 11.7    | 8.5      | 4.5                          |
|                         | cp   | 382.3 | 89.0           | 11.9    | 7.5      | 7.0                          |
|                         | pc   | 268.2 | 90.7           | 12.4    | 7.4      | 6.8                          |
|                         | cc   | 126.3 | 95.0           | 12.8    | 7.8      | 8.7                          |

coc ends halve the bytes of a coc list. They cost 1-5 % of a scan on 1 thread, where the loop over short lists and not the memory
is the limit.
