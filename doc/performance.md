# Speed of the column engines

Written by `bench/engines/table.sh run 10000000` on a Ryzen 9 9900X with nothing else running, 2026-12-23.

The column engines on 10000000 ticks: min / median of 7 runs, in ms. Load before the runs 1.17 2.45 2.24, after them 1.77 1.61 1.67.

- old: the engine of commit b8ef257, whose columns are vectors; `table.sh` runs it no more. coc: commit 12cee28, from rel's compressed files. Lean: rel at b39a6a7.
- coc is measured before programs were compiled: commit 12cee28 ran them by the evaluator.
- Our engines are proved programs built for avx512. The program that calls the old engine has no verdict; that engine is built with its proofs.
- A heading's number is the count of threads: CPU 2 for 1, 0-7 for 8, 0-23 for 24. The old engine takes no thread count.
- check, in the last table, is the pass over a query's compressed columns that found a wrong bound in a file. It is in no time here: a run on files of commit 12cee28 needed both. The engine has no such pass any more, and `table.sh` now gives the time of making the columns there.
- The reported times of rel are one number each; whether they include the files' reading and writing isn't recorded.
- Every file is in the page cache. Lean maps its tables, so it reads their pages in the query; ours are in memory by then.
- The answers of each row have the same hash on every engine that has a cell.

What this machine's memory gives, for a vector of 2 GiB; the second counts the bytes both ways:

| threads | read, GB/s | read and write, GB/s |
|---------|------------|----------------------|
| 1       | 56.7       | 47.3                 |
| 8       | 62.5       | 60.4                 |
| 24      | 65.8       | 60.8                 |

## Query only

| query     | operator               | rows     | old, 1        | coc, 1        | coc, 8        | coc, 24       | Lean, 1         | Lean, 8         | Lean, 17 Dec (reported by rel's own session, 1 thread, not measured here) |
|-----------|------------------------|----------|---------------|---------------|---------------|---------------|-----------------|-----------------|---------------------------------------------------------------------------|
| proj      | projection             | 10000000 | 161 / 161     | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.00 / 0.00     | 0.00 / 0.00     | 0                                                                         |
| where     | filter                 | 707503   | 441 / 444     | 6.09 / 6.19   | 4.45 / 4.49   | 5.05 / 5.26   | 1450 / 1450     | 517 / 578       | 23.5                                                                      |
| notional  | arithmetic             | 10000000 | 138 / 138     | 6.21 / 6.30   | 2.84 / 2.86   | 3.25 / 3.38   | 5.10 / 5.18     | 2.13 / 2.80     | 14.5                                                                      |
| last      | last-per-key           | 468      | 2049 / 2052   | 1.13 / 1.18   | 1.11 / 1.13   | 1.10 / 1.16   | 1.70 / 1.72     | 1.09 / 1.23     | 2                                                                         |
| bysym     | sum-per-key            | 468      | 2250 / 2256   | 5.84 / 5.96   | 1.96 / 2.02   | 2.30 / 2.44   | 13.46 / 13.56   | 5.93 / 6.31     | 22                                                                        |
| distinct  | distinct               | 468      | 615 / 617     | 0.66 / 0.70   | 0.68 / 0.71   | 0.68 / 0.72   | 708 / 714       | 581 / 587       | 2                                                                         |
| join      | lookup-join            | 10000000 | 1077 / 1078   | 1.44 / 1.46   | 1.62 / 1.66   | 2.14 / 2.17   | 3372 / 3399     | 1227 / 1315     | 11                                                                        |
| take5     | first-5-per-key        | 468      | 2074 / 2077   | 2.18 / 2.20   | 2.16 / 2.20   | 2.15 / 2.25   | 1729 / 1742     | 1375 / 1381     | not reported                                                              |
| rtake5    | last-5-per-key         | 468      | 2127 / 2130   | 3.11 / 3.13   | 3.08 / 3.13   | 3.12 / 3.18   | 1738 / 1743     | 1370 / 1375     | not reported                                                              |
| iasc      | sort-grade             | 10000000 | 585 / 587     | 47.66 / 47.94 | 34.68 / 35.58 | 35.62 / 37.05 | 46.30 / 46.50   | 24.49 / 24.94   | not reported                                                              |
| ascsym    | distinct-sorted        | 468      | 199 / 200     | 0.10 / 0.10   | 0.11 / 0.11   | 0.11 / 0.12   | 0.53 / 0.54     | 0.30 / 0.35     | not reported                                                              |
| rank      | rank                   | 10000000 | 406 / 407     | 16.87 / 17.04 | 10.15 / 10.61 | 9.81 / 9.94   | 130 / 132       | 55.60 / 56.52   | not reported                                                              |
| semi      | semijoin               | 10000000 | 626 / 629     | 0.53 / 0.54   | 0.59 / 0.60   | 0.77 / 0.78   | 299 / 304       | 103 / 107       | not reported                                                              |
| cproj     | projection-total       | 1        | 1424 / 1425   | 2.25 / 2.26   | 0.63 / 0.66   | 0.82 / 0.86   | not timed alone | not timed alone | not reported                                                              |
| cwhere    | filter-total           | 1        | 2115 / 2117   | 15.57 / 15.64 | 15.27 / 15.35 | 16.15 / 16.31 | not timed alone | not timed alone | not reported                                                              |
| cnotional | arithmetic-total       | 1        | 1317 / 1320   | 6.81 / 6.85   | 1.26 / 1.48   | 1.36 / 1.43   | not timed alone | not timed alone | not reported                                                              |
| cjoin     | join-total             | 1        | 5981 / 5990   | 3.57 / 3.63   | 2.18 / 2.22   | 3.05 / 3.23   | not timed alone | not timed alone | not reported                                                              |
| fo        | firstOcc               | 468      | 396 / 398     | 0.64 / 0.64   | 0.73 / 0.78   | 0.84 / 0.87   | no Lean bench   | no Lean bench   | not reported                                                              |
| gr        | group                  | 10000000 | 584 / 587     | 1.50 / 1.54   | 1.61 / 1.62   | 1.74 / 1.82   | no Lean bench   | no Lean bench   | not reported                                                              |
| di        | distinct-rows          | 61635    | 641 / 642     | 55.84 / 56.02 | 27.02 / 27.36 | 37.88 / 38.70 | no Lean bench   | no Lean bench   | not reported                                                              |
| ag        | aggregate-sum          | 468      | 1642 / 1646   | 1.29 / 1.34   | 1.41 / 1.42   | 1.76 / 1.88   | no Lean bench   | no Lean bench   | not reported                                                              |
| agz       | aggregate-sum-unsorted | 2770     | 2202 / 2208   | 103 / 104     | 63.13 / 65.15 | 62.20 / 64.71 | no Lean bench   | no Lean bench   | not reported                                                              |
| agp       | aggregate-sum-unsorted | 27305    | 2223 / 2227   | 164 / 165     | 126 / 128     | 127 / 128     | no Lean bench   | no Lean bench   | not reported                                                              |
| vc        | valueCounts            | 468      | 1500 / 1503   | 1.22 / 1.25   | 1.39 / 1.45   | 1.49 / 1.59   | no Lean bench   | no Lean bench   | not reported                                                              |
| cd        | countDistinct          | 1        | 1268 / 1271   | 55.80 / 56.12 | 27.43 / 28.23 | 38.15 / 38.78 | no Lean bench   | no Lean bench   | not reported                                                              |
| lo        | lastOcc                | 468      | 1200 / 1203   | 1.50 / 1.52   | 1.58 / 1.59   | 1.80 / 1.91   | no Lean bench   | no Lean bench   | not reported                                                              |
| co        | collect                | 468      | 1634 / 1636   | 1.23 / 1.26   | 1.31 / 1.35   | 1.65 / 1.66   | no Lean bench   | no Lean bench   | not reported                                                              |
| sb        | sortBy                 | 10000000 | 891 / 893     | 64.94 / 65.61 | 38.52 / 39.88 | 38.30 / 39.23 | no Lean bench   | no Lean bench   | not reported                                                              |
| sd        | sortByDesc             | 10000000 | 3035 / 3043   | 100 / 103     | 55.97 / 57.48 | 55.47 / 56.82 | no Lean bench   | no Lean bench   | not reported                                                              |
| tk        | topK                   | 3        | 18266 / 18272 | 16.70 / 16.72 | 10.10 / 10.14 | 10.49 / 10.55 | no Lean bench   | no Lean bench   | not reported                                                              |
| mo        | mode                   | 1        | 48462 / 48589 | 2.04 / 2.07   | 2.13 / 2.19   | 2.33 / 2.40   | no Lean bench   | no Lean bench   | not reported                                                              |

## From the tables' files to the answer's file

| query     | operator               | rows     | old, 1        | coc, 1        | coc, 8        | coc, 24       | Lean, 1         | Lean, 8         |
|-----------|------------------------|----------|---------------|---------------|---------------|---------------|-----------------|-----------------|
| proj      | projection             | 10000000 | 252 / 255     | 3.12 / 3.30   | 3.43 / 3.71   | 3.62 / 3.85   | 0.23 / 0.30     | 0.22 / 0.28     |
| where     | filter                 | 707503   | 477 / 479     | 15.33 / 15.50 | 14.30 / 14.37 | 14.60 / 15.08 | 1450 / 1451     | 518 / 579       |
| notional  | arithmetic             | 10000000 | 199 / 206     | 11.28 / 11.57 | 7.97 / 8.21   | 8.42 / 9.33   | 7.61 / 7.72     | 4.47 / 5.03     |
| last      | last-per-key           | 468      | 2079 / 2082   | 3.13 / 3.27   | 3.30 / 3.70   | 3.50 / 3.91   | 1.88 / 1.90     | 1.31 / 1.43     |
| bysym     | sum-per-key            | 468      | 2279 / 2286   | 9.45 / 9.64   | 5.67 / 5.79   | 6.38 / 6.74   | 13.81 / 13.93   | 6.30 / 6.71     |
| distinct  | distinct               | 468      | 646 / 648     | 0.76 / 0.83   | 0.81 / 0.86   | 0.79 / 0.86   | 708 / 714       | 582 / 588       |
| join      | lookup-join            | 10000000 | 1168 / 1182   | 4.66 / 4.83   | 5.04 / 5.16   | 5.89 / 6.09   | 3374 / 3401     | 1229 / 1317     |
| take5     | first-5-per-key        | 468      | 2104 / 2108   | 4.32 / 4.57   | 4.43 / 4.88   | 4.75 / 5.31   | 1729 / 1743     | 1376 / 1382     |
| rtake5    | last-5-per-key         | 468      | 2157 / 2160   | 5.30 / 5.47   | 5.41 / 5.52   | 5.66 / 5.86   | 1738 / 1744     | 1370 / 1376     |
| iasc      | sort-grade             | 10000000 | 638 / 647     | 51.44 / 51.74 | 38.77 / 40.23 | 39.55 / 40.57 | 48.24 / 48.42   | 26.46 / 26.88   |
| ascsym    | distinct-sorted        | 468      | 229 / 230     | 0.15 / 0.17   | 0.18 / 0.19   | 0.20 / 0.23   | 0.73 / 0.82     | 0.55 / 0.58     |
| rank      | rank                   | 10000000 | 463 / 465     | 19.82 / 20.13 | 13.20 / 13.78 | 12.93 / 13.52 | 132 / 133       | 56.79 / 57.73   |
| semi      | semijoin               | 10000000 | 770 / 783     | 13.55 / 13.73 | 13.64 / 14.21 | 13.62 / 14.48 | 304 / 309       | 108 / 112       |
| cproj     | projection-total       | 1        | 1454 / 1456   | 3.74 / 3.95   | 2.35 / 2.42   | 2.83 / 2.88   | not timed alone | not timed alone |
| cwhere    | filter-total           | 1        | 2146 / 2147   | 24.44 / 24.55 | 24.53 / 24.80 | 25.28 / 25.73 | not timed alone | not timed alone |
| cnotional | arithmetic-total       | 1        | 1347 / 1351   | 9.39 / 9.59   | 4.25 / 4.50   | 4.74 / 4.98   | not timed alone | not timed alone |
| cjoin     | join-total             | 1        | 6011 / 6022   | 3.65 / 3.73   | 2.28 / 2.34   | 3.18 / 3.37   | not timed alone | not timed alone |
| fo        | firstOcc               | 468      | 413 / 415     | 0.72 / 0.74   | 0.84 / 0.92   | 0.97 / 0.99   | no Lean bench   | no Lean bench   |
| gr        | group                  | 10000000 | 633 / 637     | 4.80 / 4.95   | 5.07 / 5.12   | 5.17 / 5.26   | no Lean bench   | no Lean bench   |
| di        | distinct-rows          | 61635    | 658 / 659     | 58.31 / 58.79 | 29.84 / 30.28 | 40.38 / 41.25 | no Lean bench   | no Lean bench   |
| ag        | aggregate-sum          | 468      | 1658 / 1663   | 3.33 / 3.41   | 3.64 / 3.65   | 4.41 / 4.85   | no Lean bench   | no Lean bench   |
| agz       | aggregate-sum-unsorted | 2770     | 2219 / 2225   | 107 / 107     | 66.84 / 69.07 | 66.55 / 68.80 | no Lean bench   | no Lean bench   |
| agp       | aggregate-sum-unsorted | 27305    | 2241 / 2244   | 168 / 169     | 130 / 132     | 131 / 132     | no Lean bench   | no Lean bench   |
| vc        | valueCounts            | 468      | 1517 / 1520   | 1.35 / 1.39   | 1.55 / 1.66   | 1.67 / 1.81   | no Lean bench   | no Lean bench   |
| cd        | countDistinct          | 1        | 1285 / 1288   | 58.34 / 58.71 | 30.05 / 30.93 | 40.91 / 40.97 | no Lean bench   | no Lean bench   |
| lo        | lastOcc                | 468      | 1217 / 1220   | 1.58 / 1.62   | 1.68 / 1.70   | 1.92 / 2.08   | no Lean bench   | no Lean bench   |
| co        | collect                | 468      | 1675 / 1681   | 4.22 / 4.30   | 4.50 / 4.63   | 5.18 / 5.29   | no Lean bench   | no Lean bench   |
| sb        | sortBy                 | 10000000 | 970 / 982     | 68.18 / 68.78 | 41.72 / 43.12 | 41.43 / 42.41 | no Lean bench   | no Lean bench   |
| sd        | sortByDesc             | 10000000 | 3127 / 3137   | 103 / 106     | 59.28 / 60.77 | 58.44 / 60.30 | no Lean bench   | no Lean bench   |
| tk        | topK                   | 3        | 18283 / 18295 | 18.61 / 18.82 | 12.23 / 12.37 | 12.95 / 13.08 | no Lean bench   | no Lean bench   |
| mo        | mode                   | 1        | 48479 / 48606 | 2.22 / 2.26   | 2.34 / 2.40   | 2.58 / 2.62   | no Lean bench   | no Lean bench   |

## What a run reads and holds

Each cell has the figures for 1, 8 and 24 threads. held: the bytes of the columns that the query is given. peak: the most memory that a run took beside them; a peak of 8 bytes a row for a column that is held in fewer shows that it was decoded whole. cycles: those of all threads in user mode, in millions. misses: cache-misses, in thousands. check: stored of relk, the median in ms.

| query     | held, MB | peak, MB              | cycles           | misses             | check              |
|-----------|----------|-----------------------|------------------|--------------------|--------------------|
| proj      | 18.4     | 0.7 / 0.7 / 0.7       | 0 / 0 / 0        | 1 / 1 / 1          | 4.57 / 1.41 / 1.01 |
| where     | 62.6     | 14.5 / 18.5 / 16.1    | 31 / 34 / 38     | 190 / 379 / 539    | 9.43 / 1.78 / 1.93 |
| notional  | 25.6     | 32.8 / 65.3 / 64.5    | 35 / 51 / 86     | 57 / 291 / 599     | 4.79 / 1.51 / 1.03 |
| last      | 18.4     | 0.9 / 0.7 / 0.8       | 4 / 4 / 4        | 71 / 69 / 70       | 4.59 / 1.03 / 0.84 |
| bysym     | 26.0     | 0.9 / 0.5 / 0.7       | 31 / 31 / 58     | 91 / 123 / 178     | 7.03 / 1.23 / 1.34 |
| distinct  | 0.4      | 3.4 / 3.3 / 3.4       | 3 / 3 / 3        | 54 / 54 / 54       | 2.18 / 0.36 / 0.38 |
| join      | 18.4     | 5.3 / 5.4 / 5.4       | 8 / 8 / 9        | 25 / 52 / 71       | 4.56 / 1.41 / 0.97 |
| take5     | 18.4     | 0.9 / 0.8 / 0.7       | 9 / 9 / 9        | 118 / 124 / 119    | 4.61 / 0.81 / 0.84 |
| rtake5    | 18.4     | 0.8 / 0.6 / 0.8       | 13 / 13 / 13     | 151 / 152 / 154    | 4.63 / 0.80 / 0.86 |
| iasc      | 18.0     | 161.6 / 162.6 / 167.1 | 242 / 510 / 1120 | 1150 / 3761 / 5322 | 2.40 / 0.77 / 0.60 |
| ascsym    | 0.4      | 0.9 / 0.9 / 0.9       | 0 / 0 / 1        | 2 / 2 / 2          | 2.81 / 0.44 / 0.47 |
| rank      | 18.0     | 92.5 / 103.2 / 100.8  | 82 / 90 / 129    | 181 / 329 / 441    | 2.39 / 0.78 / 0.58 |
| semi      | 62.6     | 1.9 / 2.0 / 2.0       | 3 / 3 / 3        | 10 / 20 / 26       | 9.38 / 2.52 / 2.06 |
| cproj     | 18.0     | 1.9 / 4.2 / 2.2       | 13 / 12 / 14     | 11 / 54 / 97       | 2.40 / 0.44 / 0.50 |
| cwhere    | 62.2     | 6.1 / 6.4 / 6.3       | 88 / 89 / 91     | 273 / 357 / 451    | 7.44 / 1.41 / 1.53 |
| cnotional | 25.6     | 4.0 / 2.3 / 2.3       | 38 / 38 / 63     | 30 / 101 / 154     | 4.87 / 1.10 / 0.92 |
| cjoin     | 0.4      | 5.4 / 5.7 / 5.8       | 20 / 21 / 23     | 38 / 98 / 188      | 2.17 / 0.36 / 0.36 |
| fo        | 0.4      | 3.3 / 3.3 / 3.3       | 3 / 3 / 3        | 54 / 61 / 68       | 2.18 / 0.38 / 0.37 |
| gr        | 0.4      | 4.2 / 4.1 / 4.1       | 7 / 7 / 7        | 65 / 76 / 85       | 2.17 / 0.70 / 0.55 |
| di        | 18.4     | 113.3 / 135.8 / 146.2 | 299 / 349 / 648  | 743 / 1244 / 2230  | 4.60 / 0.85 / 0.87 |
| ag        | 18.4     | 0.7 / 0.6 / 0.5       | 5 / 5 / 6        | 74 / 99 / 120      | 4.60 / 0.80 / 0.88 |
| agz       | 25.6     | 136.8 / 137.3 / 139.1 | 483 / 531 / 779  | 2287 / 3032 / 3155 | 4.91 / 0.89 / 0.89 |
| agp       | 25.6     | 243.5 / 246.1 / 252.8 | 702 / 886 / 1301 | 4544 / 8739 / 9445 | 4.90 / 1.51 / 1.04 |
| vc        | 0.4      | 4.2 / 4.0 / 3.7       | 4 / 5 / 5        | 66 / 74 / 88       | 2.81 / 0.78 / 0.45 |
| cd        | 18.4     | 113.3 / 135.1 / 146.1 | 300 / 355 / 640  | 749 / 1292 / 2284  | 4.58 / 0.88 / 0.88 |
| lo        | 0.4      | 4.1 / 4.0 / 4.9       | 7 / 7 / 8        | 76 / 83 / 92       | 2.19 / 0.35 / 0.39 |
| co        | 18.4     | 0.8 / 0.5 / 0.8       | 5 / 5 / 5        | 73 / 89 / 104      | 4.61 / 1.32 / 0.94 |
| sb        | 18.4     | 161.6 / 162.4 / 166.3 | 341 / 599 / 1243 | 1261 / 3940 / 5782 | 4.57 / 1.47 / 1.01 |
| sd        | 18.4     | 162.7 / 163.9 / 168.2 | 545 / 859 / 1648 | 1357 / 4913 / 6623 | 4.56 / 1.42 / 1.00 |
| tk        | 18.4     | 6.3 / 8.7 / 7.2       | 94 / 93 / 99     | 57 / 197 / 332     | 4.60 / 0.80 / 0.80 |
| mo        | 0.4      | 5.3 / 3.1 / 3.9       | 10 / 10 / 11     | 121 / 124 / 131    | 2.19 / 0.59 / 0.37 |

What Lean said of its plans:

- distinct: rel: warning: the 468 groups of a composition (expand) expanded to 10000000 rows
- join: rel: warning: the 20000000 groups of a composition (expand) expanded to 10000000 rows
- rtake5: rel: warning: the 10000468 groups of a composition (expand) expanded to 10000000 rows
- rtake5: rel: warning: the 468 groups of a composition (expand) expanded to 10000000 rows
- take5: rel: warning: the 10000468 groups of a composition (expand) expanded to 10000000 rows
- take5: rel: warning: the 468 groups of a composition (expand) expanded to 10000000 rows
- where: rel: warning: a product of 1 × 9757330 values (Vals.cross) expanded to 9757330 rows
- where: rel: warning: a product of 4255639 × 1 values (Vals.cross) expanded to 4255639 rows

Lean writes the small answers (last, bysym, distinct, take5, rtake5) as CSV, and ours are column files. Its driver runs cproj, cwhere, cnotional and cjoin together, unmarked, and its benches time none of the frame queries on stored tables.
