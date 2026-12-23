# Speed of the column engines

Written by `bench/engines/table.sh run 10000000` on a Ryzen 9 9900X with nothing else running, 2026-12-23.

The column engines on 10000000 ticks: min / median of 7 runs, in ms. Load before the runs 1.17 2.45 2.24, after them 1.77 1.61 1.67.

- old: the engine of commit b8ef257. plain and coc: commit 12cee28, from plain columns and from rel's compressed files. Lean: rel at b39a6a7.
- Our engines are proved programs built for avx512. The program that calls the old engine has no verdict; that engine is built with its proofs.
- A heading's number is the count of threads: CPU 2 for 1, 0-7 for 8, 0-23 for 24. The old engine takes no thread count.
- check, in the last table, is the pass over a query's compressed columns that finds a wrong bound in a file. It is in no time here: a coc run on files needs both.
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

| query     | operator               | rows     | old, 1        | plain, 1      | coc, 1        | plain, 8      | coc, 8        | plain, 24     | coc, 24       | Lean, 1         | Lean, 8         | Lean, 17 Dec (reported by rel's own session, 1 thread, not measured here) |
|-----------|------------------------|----------|---------------|---------------|---------------|---------------|---------------|---------------|---------------|-----------------|-----------------|---------------------------------------------------------------------------|
| proj      | projection             | 10000000 | 161 / 161     | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.00 / 0.00     | 0.00 / 0.00     | 0                                                                         |
| where     | filter                 | 707503   | 441 / 444     | 10.13 / 10.22 | 6.09 / 6.19   | 6.66 / 7.16   | 4.45 / 4.49   | 7.01 / 7.03   | 5.05 / 5.26   | 1450 / 1450     | 517 / 578       | 23.5                                                                      |
| notional  | arithmetic             | 10000000 | 138 / 138     | 15.39 / 15.44 | 6.21 / 6.30   | 6.08 / 6.25   | 2.84 / 2.86   | 5.95 / 6.02   | 3.25 / 3.38   | 5.10 / 5.18     | 2.13 / 2.80     | 14.5                                                                      |
| last      | last-per-key           | 468      | 2049 / 2052   | 3.03 / 3.09   | 1.13 / 1.18   | 2.92 / 2.96   | 1.11 / 1.13   | 2.92 / 2.94   | 1.10 / 1.16   | 1.70 / 1.72     | 1.09 / 1.23     | 2                                                                         |
| bysym     | sum-per-key            | 468      | 2250 / 2256   | 24.10 / 24.24 | 5.84 / 5.96   | 12.15 / 12.75 | 1.96 / 2.02   | 12.54 / 12.95 | 2.30 / 2.44   | 13.46 / 13.56   | 5.93 / 6.31     | 22                                                                        |
| distinct  | distinct               | 468      | 615 / 617     | 2.66 / 2.68   | 0.66 / 0.70   | 2.21 / 2.26   | 0.68 / 0.71   | 2.22 / 2.38   | 0.68 / 0.72   | 708 / 714       | 581 / 587       | 2                                                                         |
| join      | lookup-join            | 10000000 | 1077 / 1078   | 60.23 / 60.60 | 1.44 / 1.46   | 23.45 / 24.81 | 1.62 / 1.66   | 22.72 / 23.60 | 2.14 / 2.17   | 3372 / 3399     | 1227 / 1315     | 11                                                                        |
| take5     | first-5-per-key        | 468      | 2074 / 2077   | 4.02 / 4.08   | 2.18 / 2.20   | 3.97 / 4.05   | 2.16 / 2.20   | 3.98 / 4.07   | 2.15 / 2.25   | 1729 / 1742     | 1375 / 1381     | not reported                                                              |
| rtake5    | last-5-per-key         | 468      | 2127 / 2130   | 4.96 / 5.08   | 3.11 / 3.13   | 4.89 / 5.00   | 3.08 / 3.13   | 4.91 / 5.00   | 3.12 / 3.18   | 1738 / 1743     | 1370 / 1375     | not reported                                                              |
| iasc      | sort-grade             | 10000000 | 585 / 587     | 62.19 / 62.32 | 47.66 / 47.94 | 41.22 / 42.05 | 34.68 / 35.58 | 42.07 / 43.38 | 35.62 / 37.05 | 46.30 / 46.50   | 24.49 / 24.94   | not reported                                                              |
| ascsym    | distinct-sorted        | 468      | 199 / 200     | 1.77 / 2.16   | 0.10 / 0.10   | 1.75 / 2.14   | 0.11 / 0.11   | 1.68 / 1.74   | 0.11 / 0.12   | 0.53 / 0.54     | 0.30 / 0.35     | not reported                                                              |
| rank      | rank                   | 10000000 | 406 / 407     | 28.32 / 28.46 | 16.87 / 17.04 | 15.19 / 15.43 | 10.15 / 10.61 | 14.64 / 14.76 | 9.81 / 9.94   | 130 / 132       | 55.60 / 56.52   | not reported                                                              |
| semi      | semijoin               | 10000000 | 626 / 629     | 19.02 / 19.15 | 0.53 / 0.54   | 6.88 / 7.13   | 0.59 / 0.60   | 6.84 / 6.93   | 0.77 / 0.78   | 299 / 304       | 103 / 107       | not reported                                                              |
| cproj     | projection-total       | 1        | 1424 / 1425   | 3.91 / 3.99   | 2.25 / 2.26   | 1.85 / 1.93   | 0.63 / 0.66   | 1.85 / 1.97   | 0.82 / 0.86   | not timed alone | not timed alone | not reported                                                              |
| cwhere    | filter-total           | 1        | 2115 / 2117   | 22.59 / 22.77 | 15.57 / 15.64 | 22.52 / 23.02 | 15.27 / 15.35 | 23.30 / 23.59 | 16.15 / 16.31 | not timed alone | not timed alone | not reported                                                              |
| cnotional | arithmetic-total       | 1        | 1317 / 1320   | 37.88 / 38.27 | 6.81 / 6.85   | 15.97 / 17.99 | 1.26 / 1.48   | 16.27 / 16.99 | 1.36 / 1.43   | not timed alone | not timed alone | not reported                                                              |
| cjoin     | join-total             | 1        | 5981 / 5990   | 106 / 106     | 3.57 / 3.63   | 42.04 / 44.35 | 2.18 / 2.22   | 41.05 / 43.19 | 3.05 / 3.23   | not timed alone | not timed alone | not reported                                                              |
| fo        | firstOcc               | 468      | 396 / 398     | 2.63 / 2.81   | 0.64 / 0.64   | 2.23 / 2.35   | 0.73 / 0.78   | 2.45 / 2.59   | 0.84 / 0.87   | no Lean bench   | no Lean bench   | not reported                                                              |
| gr        | group                  | 10000000 | 584 / 587     | 3.29 / 3.54   | 1.50 / 1.54   | 3.12 / 3.22   | 1.61 / 1.62   | 3.35 / 3.57   | 1.74 / 1.82   | no Lean bench   | no Lean bench   | not reported                                                              |
| di        | distinct-rows          | 61635    | 641 / 642     | 100 / 101     | 55.84 / 56.02 | 60.55 / 60.77 | 27.02 / 27.36 | 71.46 / 72.63 | 37.88 / 38.70 | no Lean bench   | no Lean bench   | not reported                                                              |
| ag        | aggregate-sum          | 468      | 1642 / 1646   | 4.95 / 4.99   | 1.29 / 1.34   | 4.17 / 4.47   | 1.41 / 1.42   | 4.52 / 4.65   | 1.76 / 1.88   | no Lean bench   | no Lean bench   | not reported                                                              |
| agz       | aggregate-sum-unsorted | 2770     | 2202 / 2208   | 115 / 116     | 103 / 104     | 78.91 / 82.53 | 63.13 / 65.15 | 79.04 / 82.16 | 62.20 / 64.71 | no Lean bench   | no Lean bench   | not reported                                                              |
| agp       | aggregate-sum-unsorted | 27305    | 2223 / 2227   | 175 / 176     | 164 / 165     | 141 / 144     | 126 / 128     | 143 / 145     | 127 / 128     | no Lean bench   | no Lean bench   | not reported                                                              |
| vc        | valueCounts            | 468      | 1500 / 1503   | 3.40 / 3.42   | 1.22 / 1.25   | 2.77 / 2.95   | 1.39 / 1.45   | 3.16 / 3.28   | 1.49 / 1.59   | no Lean bench   | no Lean bench   | not reported                                                              |
| cd        | countDistinct          | 1        | 1268 / 1271   | 99.78 / 100   | 55.80 / 56.12 | 60.05 / 60.70 | 27.43 / 28.23 | 70.50 / 71.34 | 38.15 / 38.78 | no Lean bench   | no Lean bench   | not reported                                                              |
| lo        | lastOcc                | 468      | 1200 / 1203   | 3.48 / 3.57   | 1.50 / 1.52   | 3.05 / 3.20   | 1.58 / 1.59   | 3.33 / 3.38   | 1.80 / 1.91   | no Lean bench   | no Lean bench   | not reported                                                              |
| co        | collect                | 468      | 1634 / 1636   | 3.08 / 3.15   | 1.23 / 1.26   | 3.16 / 3.31   | 1.31 / 1.35   | 3.45 / 3.63   | 1.65 / 1.66   | no Lean bench   | no Lean bench   | not reported                                                              |
| sb        | sortBy                 | 10000000 | 891 / 893     | 73.02 / 73.27 | 64.94 / 65.61 | 43.62 / 44.05 | 38.52 / 39.88 | 43.14 / 44.42 | 38.30 / 39.23 | no Lean bench   | no Lean bench   | not reported                                                              |
| sd        | sortByDesc             | 10000000 | 3035 / 3043   | 108 / 110     | 100 / 103     | 63.43 / 65.28 | 55.97 / 57.48 | 64.40 / 65.39 | 55.47 / 56.82 | no Lean bench   | no Lean bench   | not reported                                                              |
| tk        | topK                   | 3        | 18266 / 18272 | 26.24 / 26.61 | 16.70 / 16.72 | 20.79 / 21.06 | 10.10 / 10.14 | 20.88 / 21.04 | 10.49 / 10.55 | no Lean bench   | no Lean bench   | not reported                                                              |
| mo        | mode                   | 1        | 48462 / 48589 | 4.15 / 4.19   | 2.04 / 2.07   | 3.84 / 4.10   | 2.13 / 2.19   | 4.03 / 4.12   | 2.33 / 2.40   | no Lean bench   | no Lean bench   | not reported                                                              |

## From the tables' files to the answer's file

| query     | operator               | rows     | old, 1        | plain, 1      | coc, 1        | plain, 8      | coc, 8        | plain, 24     | coc, 24       | Lean, 1         | Lean, 8         |
|-----------|------------------------|----------|---------------|---------------|---------------|---------------|---------------|---------------|---------------|-----------------|-----------------|
| proj      | projection             | 10000000 | 252 / 255     | 62.78 / 75.47 | 3.12 / 3.30   | 67.74 / 83.24 | 3.43 / 3.71   | 72.55 / 84.27 | 3.62 / 3.85   | 0.23 / 0.30     | 0.22 / 0.28     |
| where     | filter                 | 707503   | 477 / 479     | 40.80 / 41.98 | 15.33 / 15.50 | 38.60 / 39.82 | 14.30 / 14.37 | 38.26 / 39.16 | 14.60 / 15.08 | 1450 / 1451     | 518 / 579       |
| notional  | arithmetic             | 10000000 | 199 / 206     | 53.73 / 54.16 | 11.28 / 11.57 | 44.76 / 46.06 | 7.97 / 8.21   | 45.04 / 45.88 | 8.42 / 9.33   | 7.61 / 7.72     | 4.47 / 5.03     |
| last      | last-per-key           | 468      | 2079 / 2082   | 16.07 / 16.21 | 3.13 / 3.27   | 16.30 / 16.70 | 3.30 / 3.70   | 16.72 / 17.18 | 3.50 / 3.91   | 1.88 / 1.90     | 1.31 / 1.43     |
| bysym     | sum-per-key            | 468      | 2279 / 2286   | 44.33 / 44.56 | 9.45 / 9.64   | 32.78 / 33.69 | 5.67 / 5.79   | 33.30 / 33.81 | 6.38 / 6.74   | 13.81 / 13.93   | 6.30 / 6.71     |
| distinct  | distinct               | 468      | 646 / 648     | 8.66 / 8.67   | 0.76 / 0.83   | 8.56 / 8.94   | 0.81 / 0.86   | 9.46 / 9.57   | 0.79 / 0.86   | 708 / 714       | 582 / 588       |
| join      | lookup-join            | 10000000 | 1168 / 1182   | 139 / 162     | 4.66 / 4.83   | 98.14 / 101   | 5.04 / 5.16   | 96.75 / 107   | 5.89 / 6.09   | 3374 / 3401     | 1229 / 1317     |
| take5     | first-5-per-key        | 468      | 2104 / 2108   | 17.09 / 17.14 | 4.32 / 4.57   | 17.39 / 17.77 | 4.43 / 4.88   | 17.49 / 18.05 | 4.75 / 5.31   | 1729 / 1743     | 1376 / 1382     |
| rtake5    | last-5-per-key         | 468      | 2157 / 2160   | 17.89 / 18.01 | 5.30 / 5.47   | 17.84 / 18.70 | 5.41 / 5.52   | 18.52 / 19.08 | 5.66 / 5.86   | 1738 / 1744     | 1370 / 1376     |
| iasc      | sort-grade             | 10000000 | 638 / 647     | 109 / 128     | 51.44 / 51.74 | 86.12 / 110   | 38.77 / 40.23 | 105 / 113     | 39.55 / 40.57 | 48.24 / 48.42   | 26.46 / 26.88   |
| ascsym    | distinct-sorted        | 468      | 229 / 230     | 8.46 / 8.66   | 0.15 / 0.17   | 8.18 / 8.80   | 0.18 / 0.19   | 8.14 / 8.27   | 0.20 / 0.23   | 0.73 / 0.82     | 0.55 / 0.58     |
| rank      | rank                   | 10000000 | 463 / 465     | 60.01 / 60.17 | 19.82 / 20.13 | 47.63 / 47.96 | 13.20 / 13.78 | 47.19 / 47.63 | 12.93 / 13.52 | 132 / 133       | 56.79 / 57.73   |
| semi      | semijoin               | 10000000 | 770 / 783     | 154 / 181     | 13.55 / 13.73 | 161 / 169     | 13.64 / 14.21 | 153 / 180     | 13.62 / 14.48 | 304 / 309       | 108 / 112       |
| cproj     | projection-total       | 1        | 1454 / 1456   | 9.99 / 10.13  | 3.74 / 3.95   | 8.59 / 8.97   | 2.35 / 2.42   | 9.01 / 9.41   | 2.83 / 2.88   | not timed alone | not timed alone |
| cwhere    | filter-total           | 1        | 2146 / 2147   | 43.18 / 43.33 | 24.44 / 24.55 | 43.29 / 43.91 | 24.53 / 24.80 | 43.94 / 44.52 | 25.28 / 25.73 | not timed alone | not timed alone |
| cnotional | arithmetic-total       | 1        | 1347 / 1351   | 51.50 / 51.82 | 9.39 / 9.59   | 30.04 / 31.80 | 4.25 / 4.50   | 30.18 / 30.81 | 4.74 / 4.98   | not timed alone | not timed alone |
| cjoin     | join-total             | 1        | 6011 / 6022   | 112 / 113     | 3.65 / 3.73   | 48.50 / 50.93 | 2.28 / 2.34   | 47.74 / 49.76 | 3.18 / 3.37   | not timed alone | not timed alone |
| fo        | firstOcc               | 468      | 413 / 415     | 8.75 / 8.90   | 0.72 / 0.74   | 8.38 / 9.09   | 0.84 / 0.92   | 9.12 / 9.87   | 0.97 / 0.99   | no Lean bench   | no Lean bench   |
| gr        | group                  | 10000000 | 633 / 637     | 48.24 / 61.90 | 4.80 / 4.95   | 48.03 / 49.48 | 5.07 / 5.12   | 49.04 / 50.65 | 5.17 / 5.26   | no Lean bench   | no Lean bench   |
| di        | distinct-rows          | 61635    | 658 / 659     | 113 / 114     | 58.31 / 58.79 | 73.70 / 74.07 | 29.84 / 30.28 | 84.93 / 86.34 | 40.38 / 41.25 | no Lean bench   | no Lean bench   |
| ag        | aggregate-sum          | 468      | 1658 / 1663   | 17.86 / 17.97 | 3.33 / 3.41   | 17.98 / 18.80 | 3.64 / 3.65   | 18.55 / 18.84 | 4.41 / 4.85   | no Lean bench   | no Lean bench   |
| agz       | aggregate-sum-unsorted | 2770     | 2219 / 2225   | 128 / 129     | 107 / 107     | 92.45 / 96.17 | 66.84 / 69.07 | 92.65 / 96.96 | 66.55 / 68.80 | no Lean bench   | no Lean bench   |
| agp       | aggregate-sum-unsorted | 27305    | 2241 / 2244   | 189 / 189     | 168 / 169     | 155 / 157     | 130 / 132     | 157 / 159     | 131 / 132     | no Lean bench   | no Lean bench   |
| vc        | valueCounts            | 468      | 1517 / 1520   | 9.95 / 10.05  | 1.35 / 1.39   | 9.78 / 10.44  | 1.55 / 1.66   | 10.56 / 11.31 | 1.67 / 1.81   | no Lean bench   | no Lean bench   |
| cd        | countDistinct          | 1        | 1285 / 1288   | 113 / 113     | 58.34 / 58.71 | 72.99 / 73.96 | 30.05 / 30.93 | 83.74 / 84.60 | 40.91 / 40.97 | no Lean bench   | no Lean bench   |
| lo        | lastOcc                | 468      | 1217 / 1220   | 9.53 / 9.66   | 1.58 / 1.62   | 9.71 / 10.16  | 1.68 / 1.70   | 10.49 / 10.62 | 1.92 / 2.08   | no Lean bench   | no Lean bench   |
| co        | collect                | 468      | 1675 / 1681   | 40.75 / 43.64 | 4.22 / 4.30   | 41.15 / 41.94 | 4.50 / 4.63   | 41.92 / 43.48 | 5.18 / 5.29   | no Lean bench   | no Lean bench   |
| sb        | sortBy                 | 10000000 | 970 / 982     | 169 / 176     | 68.18 / 68.78 | 126 / 145     | 41.72 / 43.12 | 132 / 146     | 41.43 / 42.41 | no Lean bench   | no Lean bench   |
| sd        | sortByDesc             | 10000000 | 3127 / 3137   | 211 / 222     | 103 / 106     | 174 / 183     | 59.28 / 60.77 | 159 / 176     | 58.44 / 60.30 | no Lean bench   | no Lean bench   |
| tk        | topK                   | 3        | 18283 / 18295 | 39.12 / 39.42 | 18.61 / 18.82 | 33.55 / 34.02 | 12.23 / 12.37 | 34.03 / 34.83 | 12.95 / 13.08 | no Lean bench   | no Lean bench   |
| mo        | mode                   | 1        | 48479 / 48606 | 10.23 / 10.34 | 2.22 / 2.26   | 10.18 / 10.89 | 2.34 / 2.40   | 10.75 / 11.58 | 2.58 / 2.62   | no Lean bench   | no Lean bench   |

## What a run reads and holds

Each cell has the figures for 1, 8 and 24 threads. held: the bytes of the columns that the query is given. peak: the most memory that a run took beside them; a peak of 8 bytes a row for a column that is held in fewer shows that it was decoded whole. cycles: those of all threads in user mode, in millions. misses: cache-misses, in thousands. check: stored of relk, the median in ms.

| query     | columns | held, MB | peak, MB              | cycles           | misses              | check              |
|-----------|---------|----------|-----------------------|------------------|---------------------|--------------------|
| proj      | plain   | 160.0    | 0.8 / 0.8 / 0.8       | 0 / 0 / 0        | 1 / 1 / 1           | -                  |
| proj      | coc     | 18.4     | 0.7 / 0.7 / 0.7       | 0 / 0 / 0        | 1 / 1 / 1           | 4.57 / 1.41 / 1.01 |
| where     | plain   | 320.0    | 33.1 / 35.4 / 33.3    | 40 / 45 / 45     | 537 / 749 / 853     | -                  |
| where     | coc     | 62.6     | 14.5 / 18.5 / 16.1    | 31 / 34 / 38     | 190 / 379 / 539     | 9.43 / 1.78 / 1.93 |
| notional  | plain   | 160.0    | 81.0 / 81.2 / 81.2    | 38 / 98 / 294    | 1302 / 1522 / 2156  | -                  |
| notional  | coc     | 25.6     | 32.8 / 65.3 / 64.5    | 35 / 51 / 86     | 57 / 291 / 599      | 4.79 / 1.51 / 1.03 |
| last      | plain   | 160.0    | 3.1 / 2.9 / 2.2       | 16 / 57 / 103    | 77 / 167 / 248      | -                  |
| last      | coc     | 18.4     | 0.9 / 0.7 / 0.8       | 4 / 4 / 4        | 71 / 69 / 70        | 4.59 / 1.03 / 0.84 |
| bysym     | plain   | 240.0    | 82.1 / 81.5 / 80.6    | 76 / 239 / 566   | 1487 / 1863 / 2836  | -                  |
| bysym     | coc     | 26.0     | 0.9 / 0.5 / 0.7       | 31 / 31 / 58     | 91 / 123 / 178      | 7.03 / 1.23 / 1.34 |
| distinct  | plain   | 80.0     | 3.3 / 3.5 / 3.5       | 13 / 42 / 79     | 67 / 160 / 248      | -                  |
| distinct  | coc     | 0.4      | 3.4 / 3.3 / 3.4       | 3 / 3 / 3        | 54 / 54 / 54        | 2.18 / 0.36 / 0.38 |
| join      | plain   | 160.1    | 243.1 / 242.1 / 241.5 | 161 / 263 / 572  | 4174 / 4962 / 4670  | -                  |
| join      | coc     | 18.4     | 5.3 / 5.4 / 5.4       | 8 / 8 / 9        | 25 / 52 / 71        | 4.56 / 1.41 / 0.97 |
| take5     | plain   | 160.0    | 4.9 / 5.0 / 5.0       | 20 / 65 / 104    | 125 / 228 / 291     | -                  |
| take5     | coc     | 18.4     | 0.9 / 0.8 / 0.7       | 9 / 9 / 9        | 118 / 124 / 119     | 4.61 / 0.81 / 0.84 |
| rtake5    | plain   | 160.0    | 6.3 / 6.4 / 6.4       | 25 / 73 / 104    | 156 / 249 / 327     | -                  |
| rtake5    | coc     | 18.4     | 0.8 / 0.6 / 0.8       | 13 / 13 / 13     | 151 / 152 / 154     | 4.63 / 0.80 / 0.86 |
| iasc      | plain   | 80.0     | 186.7 / 216.3 / 211.1 | 266 / 539 / 1155 | 2150 / 5020 / 6396  | -                  |
| iasc      | coc     | 18.0     | 161.6 / 162.6 / 167.1 | 242 / 510 / 1120 | 1150 / 3761 / 5322  | 2.40 / 0.77 / 0.60 |
| ascsym    | plain   | 80.0     | 1.0 / 1.0 / 1.0       | 9 / 9 / 8        | 11 / 11 / 10        | -                  |
| ascsym    | coc     | 0.4      | 0.9 / 0.9 / 0.9       | 0 / 0 / 1        | 2 / 2 / 2           | 2.81 / 0.44 / 0.47 |
| rank      | plain   | 80.0     | 161.2 / 161.0 / 159.1 | 94 / 134 / 229   | 1356 / 1644 / 1547  | -                  |
| rank      | coc     | 18.0     | 92.5 / 103.2 / 100.8  | 82 / 90 / 129    | 181 / 329 / 441     | 2.39 / 0.78 / 0.58 |
| semi      | plain   | 320.0    | 81.2 / 81.0 / 80.9    | 49 / 86 / 195    | 1197 / 1526 / 1449  | -                  |
| semi      | coc     | 62.6     | 1.9 / 2.0 / 2.0       | 3 / 3 / 3        | 10 / 20 / 26        | 9.38 / 2.52 / 2.06 |
| cproj     | plain   | 80.0     | 1.9 / 2.2 / 2.4       | 23 / 56 / 95     | 14 / 94 / 233       | -                  |
| cproj     | coc     | 18.0     | 1.9 / 4.2 / 2.2       | 13 / 12 / 14     | 11 / 54 / 97        | 2.40 / 0.44 / 0.50 |
| cwhere    | plain   | 240.0    | 5.2 / 5.6 / 5.5       | 127 / 130 / 130  | 322 / 464 / 534     | -                  |
| cwhere    | coc     | 62.2     | 6.1 / 6.4 / 6.3       | 88 / 89 / 91     | 273 / 357 / 451     | 7.44 / 1.41 / 1.53 |
| cnotional | plain   | 160.0    | 82.0 / 82.0 / 80.8    | 100 / 260 / 702  | 2735 / 3262 / 4712  | -                  |
| cnotional | coc     | 25.6     | 4.0 / 2.3 / 2.3       | 38 / 38 / 63     | 30 / 101 / 154      | 4.87 / 1.10 / 0.92 |
| cjoin     | plain   | 80.1     | 243.7 / 243.3 / 242.0 | 298 / 517 / 1019 | 7071 / 8896 / 8310  | -                  |
| cjoin     | coc     | 0.4      | 5.4 / 5.7 / 5.8       | 20 / 21 / 23     | 38 / 98 / 188       | 2.17 / 0.36 / 0.36 |
| fo        | plain   | 80.0     | 3.2 / 3.3 / 3.4       | 14 / 41 / 80     | 66 / 152 / 264      | -                  |
| fo        | coc     | 0.4      | 3.3 / 3.3 / 3.3       | 3 / 3 / 3        | 54 / 61 / 68        | 2.18 / 0.38 / 0.37 |
| gr        | plain   | 80.0     | 3.2 / 3.1 / 3.1       | 18 / 37 / 75     | 76 / 204 / 332      | -                  |
| gr        | coc     | 0.4      | 4.2 / 4.1 / 4.1       | 7 / 7 / 7        | 65 / 76 / 85        | 2.17 / 0.70 / 0.55 |
| di        | plain   | 160.0    | 326.4 / 338.2 / 361.4 | 411 / 580 / 1239 | 3811 / 4688 / 6094  | -                  |
| di        | coc     | 18.4     | 113.3 / 135.8 / 146.2 | 299 / 349 / 648  | 743 / 1244 / 2230   | 4.60 / 0.85 / 0.87 |
| ag        | plain   | 160.0    | 3.1 / 2.7 / 2.6       | 26 / 99 / 176    | 80 / 215 / 410      | -                  |
| ag        | coc     | 18.4     | 0.7 / 0.6 / 0.5       | 5 / 5 / 6        | 74 / 99 / 120       | 4.60 / 0.80 / 0.88 |
| agz       | plain   | 160.0    | 161.4 / 165.9 / 175.9 | 540 / 667 / 1188 | 2424 / 3612 / 4076  | -                  |
| agz       | coc     | 25.6     | 136.8 / 137.3 / 139.1 | 483 / 531 / 779  | 2287 / 3032 / 3155  | 4.91 / 0.89 / 0.89 |
| agp       | plain   | 160.0    | 324.0 / 325.8 / 333.0 | 755 / 952 / 1482 | 4939 / 9311 / 10358 | -                  |
| agp       | coc     | 25.6     | 243.5 / 246.1 / 252.8 | 702 / 886 / 1301 | 4544 / 8739 / 9445  | 4.90 / 1.51 / 1.04 |
| vc        | plain   | 80.0     | 3.1 / 2.7 / 2.4       | 14 / 34 / 56     | 74 / 176 / 256      | -                  |
| vc        | coc     | 0.4      | 4.2 / 4.0 / 3.7       | 4 / 5 / 5        | 66 / 74 / 88        | 2.81 / 0.78 / 0.45 |
| cd        | plain   | 160.0    | 326.4 / 338.3 / 361.6 | 406 / 582 / 1242 | 3801 / 4727 / 6122  | -                  |
| cd        | coc     | 18.4     | 113.3 / 135.1 / 146.1 | 300 / 355 / 640  | 749 / 1292 / 2284   | 4.58 / 0.88 / 0.88 |
| lo        | plain   | 80.0     | 3.0 / 2.4 / 2.2       | 19 / 49 / 81     | 78 / 185 / 276      | -                  |
| lo        | coc     | 0.4      | 4.1 / 4.0 / 4.9       | 7 / 7 / 8        | 76 / 83 / 92        | 2.19 / 0.35 / 0.39 |
| co        | plain   | 160.0    | 3.2 / 3.0 / 2.3       | 16 / 46 / 84     | 74 / 212 / 363      | -                  |
| co        | coc     | 18.4     | 0.8 / 0.5 / 0.8       | 5 / 5 / 5        | 73 / 89 / 104       | 4.61 / 1.32 / 0.94 |
| sb        | plain   | 160.0    | 186.7 / 217.1 / 211.8 | 340 / 643 / 1419 | 2765 / 6059 / 7862  | -                  |
| sb        | coc     | 18.4     | 161.6 / 162.4 / 166.3 | 341 / 599 / 1243 | 1261 / 3940 / 5782  | 4.57 / 1.47 / 1.01 |
| sd        | plain   | 160.0    | 186.9 / 216.2 / 213.7 | 525 / 885 / 1818 | 3050 / 6568 / 9005  | -                  |
| sd        | coc     | 18.4     | 162.7 / 163.9 / 168.2 | 545 / 859 / 1648 | 1357 / 4913 / 6623  | 4.56 / 1.42 / 1.00 |
| tk        | plain   | 160.0    | 5.5 / 6.0 / 6.6       | 149 / 153 / 159  | 77 / 210 / 368      | -                  |
| tk        | coc     | 18.4     | 6.3 / 8.7 / 7.2       | 94 / 93 / 99     | 57 / 197 / 332      | 4.60 / 0.80 / 0.80 |
| mo        | plain   | 80.0     | 3.1 / 3.0 / 5.1       | 21 / 48 / 79     | 131 / 228 / 322     | -                  |
| mo        | coc     | 0.4      | 5.3 / 3.1 / 3.9       | 10 / 10 / 11     | 121 / 124 / 131     | 2.19 / 0.59 / 0.37 |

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
