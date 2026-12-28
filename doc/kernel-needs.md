# What a kernel needs

A row is added where a kernel was mended because it gave up. It says what must hold before the kernel is chosen, so that a choice can ask
for it before any work.

| kernel                               | needs                                                                                                                             | gives                                                                             | when it gave up                                                                                                            |
|--------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------|
| `Order` (relcol/src/order.rt)        | the key's columns fit 63 bits together; one column rises or falls strictly; the rows don't ascend by the key already (codecol)    | the first or last ranks, up to n / 32 of them, from the blocks that may have them | Q10's top 20: the key held the customer's number twice, over 64 bits, so 37,967 rows were sorted whole, two times in a run |
| `look::in_turn` (relcol/src/look.rt) | keys stored, rising strictly from block to block; the column asked is stored or picked, and rises; `cost::in_turn`: under a table | the row of each key asked, from the blocks that may have one, on all threads      | Q10, Q5: the column asked was a picked one, which the first form refused, so a table of 1.5 M orders was filled            |
