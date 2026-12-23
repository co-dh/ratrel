# Speed of the column engines

Written by `bench/engines/table.sh run 10000000` on a Ryzen 9 9900X with nothing else running, 2026-12-23.

The column engines on 10000000 ticks: min / median of 7 runs, in ms. Load before the runs 1.05 3.15 4.39, after them 1.89 1.54 2.30.

- old: the engine of commit b8ef257. plain and coc: commit a58fc2d, from plain columns and from rel's compressed files. Lean: rel at b39a6a7.
- Our engines are proved programs built for avx512. The program that calls the old engine has no verdict; that engine is built with its proofs.
- A heading's number is the count of threads: CPU 2 for 1, 0-7 for 8, 0-23 for 24. The old engine takes no thread count.
- check, in the last table, is the pass over a query's compressed columns that finds a wrong bound in a file. It is in no time here: a coc run on files needs both.
- The reported times of rel are one number each; whether they include the files' reading and writing isn't recorded.
- Every file is in the page cache. Lean maps its tables, so it reads their pages in the query; ours are in memory by then.
- The answers of each row have the same hash on every engine that has a cell.

What this machine's memory gives, for a vector of 2 GiB; the second counts the bytes both ways:

| threads | read, GB/s | read and write, GB/s |
|---------|------------|----------------------|
| 1       | 56.6       | 48.2                 |
| 8       | 61.8       | 59.6                 |
| 24      | 65.9       | 60.8                 |

## Query only

| query     | operator               | rows     | old, 1        | plain, 1      | coc, 1        | plain, 8      | coc, 8        | plain, 24     | coc, 24       | Lean, 1         | Lean, 8         | Lean, 17 Dec (reported by rel's own session, 1 thread, not measured here) |
|-----------|------------------------|----------|---------------|---------------|---------------|---------------|---------------|---------------|---------------|-----------------|-----------------|---------------------------------------------------------------------------|
| proj      | projection             | 10000000 | 161 / 162     | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.01 / 0.01   | 0.00 / 0.00     | 0.00 / 0.01     | 0                                                                         |
| where     | filter                 | 707503   | 439 / 442     | 10.06 / 10.09 | 6.02 / 6.06   | 6.58 / 6.73   | 4.39 / 4.48   | 6.98 / 7.24   | 5.06 / 5.13   | 1445 / 1447     | 470 / 505       | 23.5                                                                      |
| notional  | arithmetic             | 10000000 | 137 / 138     | 14.94 / 15.01 | 6.16 / 6.20   | 5.95 / 6.11   | 2.90 / 3.07   | 5.68 / 5.84   | 3.22 / 3.44   | 5.09 / 5.21     | 2.75 / 2.82     | 14.5                                                                      |
| last      | last-per-key           | 468      | 2032 / 2036   | 3.04 / 3.09   | 1.14 / 1.18   | 3.02 / 3.06   | 1.15 / 1.18   | 2.84 / 2.90   | 1.15 / 1.18   | 1.70 / 1.72     | 1.18 / 1.25     | 2                                                                         |
| bysym     | sum-per-key            | 468      | 2238 / 2244   | 23.40 / 23.74 | 5.99 / 6.01   | 12.43 / 12.58 | 1.96 / 2.04   | 12.30 / 12.72 | 2.30 / 2.38   | 13.46 / 13.55   | 5.98 / 6.25     | 22                                                                        |
| distinct  | distinct               | 468      | 618 / 620     | 2.62 / 3.00   | 0.64 / 0.65   | 2.19 / 2.28   | 0.66 / 0.70   | 2.26 / 2.36   | 0.67 / 0.72   | 708 / 712       | 581 / 585       | 2                                                                         |
| join      | lookup-join            | 10000000 | 1070 / 1073   | 75.42 / 75.53 | 1.73 / 1.75   | 29.05 / 30.45 | 1.91 / 1.92   | 27.89 / 28.13 | 2.43 / 2.49   | 3383 / 3405     | 1253 / 1344     | 11                                                                        |
| take5     | first-5-per-key        | 468      | 2087 / 2092   | 4.01 / 4.03   | 2.12 / 2.17   | 4.02 / 4.07   | 2.18 / 2.19   | 3.90 / 3.96   | 2.14 / 2.16   | 1741 / 1745     | 1364 / 1378     | not reported                                                              |
| rtake5    | last-5-per-key         | 468      | 2125 / 2129   | 5.00 / 5.04   | 3.04 / 3.10   | 5.04 / 5.12   | 3.12 / 3.13   | 4.92 / 5.04   | 3.11 / 3.15   | 1736 / 1742     | 1360 / 1367     | not reported                                                              |
| iasc      | sort-grade             | 10000000 | 583 / 584     | 61.61 / 61.94 | 47.71 / 48.65 | 40.87 / 41.47 | 33.96 / 34.69 | 41.80 / 42.53 | 35.16 / 35.86 | 46.19 / 46.37   | 24.09 / 24.43   | not reported                                                              |
| ascsym    | distinct-sorted        | 468      | 199 / 199     | 1.62 / 2.02   | 0.08 / 0.08   | 1.64 / 2.10   | 0.08 / 0.08   | 1.60 / 1.72   | 0.09 / 0.10   | 0.53 / 0.54     | 0.34 / 0.39     | not reported                                                              |
| rank      | rank                   | 10000000 | 403 / 404     | 47.38 / 47.59 | 22.02 / 22.28 | 21.67 / 22.58 | 11.56 / 11.80 | 20.61 / 21.42 | 11.06 / 11.31 | 130 / 131       | 55.76 / 56.48   | not reported                                                              |
| semi      | semijoin               | 10000000 | 622 / 624     | 36.66 / 37.04 | 0.81 / 0.82   | 13.43 / 13.98 | 0.88 / 0.89   | 13.44 / 13.89 | 1.02 / 1.07   | 302 / 303       | 101 / 102       | not reported                                                              |
| cproj     | projection-total       | 1        | 1418 / 1419   | 3.89 / 3.97   | 2.12 / 2.13   | 1.88 / 1.95   | 0.61 / 0.63   | 1.82 / 2.09   | 0.80 / 0.85   | not timed alone | not timed alone | not reported                                                              |
| cwhere    | filter-total           | 1        | 2097 / 2107   | 22.48 / 22.56 | 15.54 / 15.60 | 22.49 / 22.65 | 15.30 / 15.42 | 23.01 / 23.21 | 16.16 / 16.27 | not timed alone | not timed alone | not reported                                                              |
| cnotional | arithmetic-total       | 1        | 1312 / 1315   | 36.22 / 37.29 | 6.64 / 6.70   | 16.03 / 16.69 | 1.20 / 1.24   | 16.46 / 17.02 | 1.31 / 1.42   | not timed alone | not timed alone | not reported                                                              |
| cjoin     | join-total             | 1        | 5947 / 5956   | 121 / 122     | 3.73 / 3.77   | 47.83 / 50.90 | 2.45 / 2.48   | 48.10 / 49.44 | 3.29 / 3.37   | not timed alone | not timed alone | not reported                                                              |
| fo        | firstOcc               | 468      | 394 / 396     | 2.56 / 2.60   | 0.61 / 0.64   | 2.21 / 2.29   | 0.70 / 0.71   | 2.36 / 2.54   | 0.87 / 0.89   | no Lean bench   | no Lean bench   | not reported                                                              |
| gr        | group                  | 10000000 | 581 / 583     | 3.14 / 3.33   | 1.51 / 1.52   | 3.02 / 3.24   | 1.58 / 1.62   | 3.25 / 3.47   | 1.74 / 1.79   | no Lean bench   | no Lean bench   | not reported                                                              |
| di        | distinct-rows          | 61635    | 638 / 639     | 127 / 128     | 84.85 / 85.11 | 66.94 / 67.61 | 34.70 / 35.89 | 77.29 / 77.85 | 44.38 / 45.83 | no Lean bench   | no Lean bench   | not reported                                                              |
| ag        | aggregate-sum          | 468      | 1634 / 1636   | 4.88 / 5.06   | 1.31 / 1.33   | 4.32 / 4.42   | 1.41 / 1.43   | 4.55 / 4.66   | 1.88 / 1.91   | no Lean bench   | no Lean bench   | not reported                                                              |
| agz       | aggregate-sum-unsorted | 2770     | 2196 / 2203   | 113 / 114     | 100 / 102     | 76.63 / 79.48 | 61.52 / 62.92 | 77.44 / 79.80 | 60.34 / 63.04 | no Lean bench   | no Lean bench   | not reported                                                              |
| agp       | aggregate-sum-unsorted | 27305    | 2217 / 2221   | 171 / 173     | 160 / 162     | 137 / 139     | 123 / 126     | 138 / 141     | 123 / 125     | no Lean bench   | no Lean bench   | not reported                                                              |
| vc        | valueCounts            | 468      | 1500 / 1505   | 2.94 / 2.97   | 0.95 / 0.99   | 2.38 / 2.49   | 1.06 / 1.07   | 2.83 / 2.93   | 1.24 / 1.26   | no Lean bench   | no Lean bench   | not reported                                                              |
| cd        | countDistinct          | 1        | 1268 / 1271   | 128 / 129     | 86.35 / 86.60 | 65.68 / 67.36 | 35.34 / 35.73 | 78.21 / 78.88 | 45.15 / 46.01 | no Lean bench   | no Lean bench   | not reported                                                              |
| lo        | lastOcc                | 468      | 1200 / 1202   | 3.38 / 3.44   | 1.47 / 1.48   | 3.01 / 3.20   | 1.53 / 1.57   | 3.14 / 3.35   | 1.75 / 1.81   | no Lean bench   | no Lean bench   | not reported                                                              |
| co        | collect                | 468      | 1632 / 1634   | 3.10 / 3.43   | 1.25 / 1.26   | 3.13 / 3.35   | 1.31 / 1.33   | 3.43 / 3.58   | 1.60 / 1.63   | no Lean bench   | no Lean bench   | not reported                                                              |
| sb        | sortBy                 | 10000000 | 883 / 886     | 72.39 / 72.61 | 65.00 / 65.48 | 42.68 / 44.36 | 37.10 / 38.16 | 43.61 / 44.76 | 38.20 / 39.05 | no Lean bench   | no Lean bench   | not reported                                                              |
| sd        | sortByDesc             | 10000000 | 3017 / 3021   | 126 / 127     | 127 / 128     | 60.51 / 61.56 | 54.44 / 54.69 | 61.60 / 62.98 | 53.45 / 55.12 | no Lean bench   | no Lean bench   | not reported                                                              |
| tk        | topK                   | 3        | 18085 / 18102 | 27.29 / 27.63 | 16.68 / 16.74 | 20.98 / 21.49 | 10.12 / 10.18 | 21.02 / 21.39 | 10.45 / 10.57 | no Lean bench   | no Lean bench   | not reported                                                              |
| mo        | mode                   | 1        | 46993 / 47873 | 4.39 / 4.47   | 2.31 / 2.33   | 4.02 / 4.19   | 2.41 / 2.46   | 4.23 / 4.40   | 2.65 / 2.74   | no Lean bench   | no Lean bench   | not reported                                                              |

## From the tables' files to the answer's file

| query     | operator               | rows     | old, 1        | plain, 1      | coc, 1        | plain, 8      | coc, 8        | plain, 24     | coc, 24       | Lean, 1         | Lean, 8         |
|-----------|------------------------|----------|---------------|---------------|---------------|---------------|---------------|---------------|---------------|-----------------|-----------------|
| proj      | projection             | 10000000 | 219 / 270     | 62.26 / 81.05 | 3.36 / 3.49   | 74.82 / 81.10 | 3.28 / 3.65   | 75.64 / 83.81 | 3.54 / 3.85   | 0.23 / 0.23     | 0.23 / 0.54     |
| where     | filter                 | 707503   | 476 / 480     | 40.74 / 41.60 | 15.19 / 15.26 | 38.38 / 38.66 | 14.19 / 14.30 | 38.05 / 39.18 | 14.69 / 14.99 | 1446 / 1448     | 471 / 506       |
| notional  | arithmetic             | 10000000 | 194 / 208     | 52.33 / 72.22 | 11.43 / 11.59 | 59.38 / 65.35 | 8.15 / 8.76   | 46.32 / 60.20 | 8.46 / 9.24   | 7.59 / 7.78     | 4.98 / 5.13     |
| last      | last-per-key           | 468      | 2062 / 2066   | 16.04 / 16.15 | 3.14 / 3.16   | 16.47 / 16.93 | 3.26 / 3.48   | 16.40 / 17.10 | 3.53 / 3.60   | 1.89 / 1.91     | 1.38 / 1.45     |
| bysym     | sum-per-key            | 468      | 2268 / 2274   | 43.75 / 43.94 | 9.57 / 9.75   | 32.83 / 33.13 | 5.62 / 5.88   | 33.01 / 33.52 | 6.47 / 6.81   | 13.81 / 13.94   | 6.36 / 6.61     |
| distinct  | distinct               | 468      | 648 / 650     | 8.61 / 9.06   | 0.73 / 0.74   | 8.38 / 9.08   | 0.77 / 0.82   | 8.81 / 9.73   | 0.80 / 0.86   | 708 / 712       | 582 / 585       |
| join      | lookup-join            | 10000000 | 1160 / 1171   | 156 / 161     | 4.93 / 5.20   | 105 / 119     | 5.33 / 5.42   | 109 / 113     | 5.91 / 6.33   | 3385 / 3407     | 1255 / 1345     |
| take5     | first-5-per-key        | 468      | 2117 / 2123   | 17.09 / 17.23 | 4.26 / 4.36   | 17.68 / 17.77 | 4.45 / 4.66   | 17.23 / 17.98 | 4.67 / 4.75   | 1742 / 1746     | 1365 / 1379     |
| rtake5    | last-5-per-key         | 468      | 2156 / 2159   | 18.11 / 18.23 | 5.21 / 5.39   | 18.58 / 18.74 | 5.46 / 5.47   | 18.40 / 19.21 | 5.74 / 5.94   | 1736 / 1742     | 1360 / 1367     |
| iasc      | sort-grade             | 10000000 | 638 / 647     | 115 / 127     | 51.49 / 52.41 | 101 / 115     | 38.15 / 38.87 | 93.94 / 107   | 39.20 / 40.05 | 48.15 / 48.26   | 25.98 / 26.36   |
| ascsym    | distinct-sorted        | 468      | 229 / 230     | 7.56 / 7.92   | 0.12 / 0.13   | 7.71 / 8.04   | 0.14 / 0.16   | 7.50 / 8.03   | 0.17 / 0.21   | 0.73 / 0.78     | 0.56 / 0.61     |
| rank      | rank                   | 10000000 | 467 / 469     | 81.96 / 94.91 | 24.88 / 25.13 | 69.43 / 73.86 | 14.76 / 14.99 | 59.34 / 73.03 | 14.20 / 14.55 | 131 / 132       | 56.95 / 57.67   |
| semi      | semijoin               | 10000000 | 750 / 777     | 185 / 213     | 13.71 / 13.90 | 136 / 183     | 13.72 / 14.26 | 136 / 181     | 13.69 / 14.49 | 307 / 308       | 106 / 107       |
| cproj     | projection-total       | 1        | 1447 / 1449   | 9.94 / 10.07  | 3.57 / 3.65   | 8.28 / 8.73   | 2.31 / 2.37   | 8.58 / 9.73   | 2.75 / 2.87   | not timed alone | not timed alone |
| cwhere    | filter-total           | 1        | 2127 / 2137   | 42.80 / 43.11 | 24.31 / 24.41 | 42.76 / 43.15 | 24.48 / 24.65 | 43.51 / 43.69 | 25.01 / 25.67 | not timed alone | not timed alone |
| cnotional | arithmetic-total       | 1        | 1343 / 1345   | 50.41 / 50.55 | 9.26 / 9.43   | 29.63 / 30.30 | 4.05 / 4.13   | 30.42 / 30.99 | 4.56 / 4.96   | not timed alone | not timed alone |
| cjoin     | join-total             | 1        | 5977 / 5987   | 127 / 129     | 3.80 / 3.85   | 55.06 / 57.41 | 2.55 / 2.59   | 54.69 / 55.96 | 3.42 / 3.51   | not timed alone | not timed alone |
| fo        | firstOcc               | 468      | 411 / 413     | 8.53 / 8.60   | 0.72 / 0.75   | 8.76 / 9.17   | 0.80 / 0.82   | 9.64 / 9.85   | 0.99 / 1.01   | no Lean bench   | no Lean bench   |
| gr        | group                  | 10000000 | 625 / 643     | 52.15 / 64.46 | 4.78 / 4.96   | 48.86 / 62.65 | 4.91 / 5.08   | 49.38 / 67.24 | 5.05 / 5.13   | no Lean bench   | no Lean bench   |
| di        | distinct-rows          | 61635    | 655 / 656     | 140 / 141     | 87.35 / 87.63 | 80.32 / 81.19 | 37.16 / 38.60 | 90.51 / 91.22 | 46.97 / 48.38 | no Lean bench   | no Lean bench   |
| ag        | aggregate-sum          | 468      | 1651 / 1653   | 18.02 / 18.15 | 3.30 / 3.33   | 18.04 / 18.81 | 3.58 / 3.59   | 18.29 / 19.05 | 4.21 / 4.59   | no Lean bench   | no Lean bench   |
| agz       | aggregate-sum-unsorted | 2770     | 2213 / 2221   | 126 / 127     | 104 / 106     | 90.66 / 93.22 | 65.09 / 66.68 | 92.22 / 94.66 | 64.48 / 67.15 | no Lean bench   | no Lean bench   |
| agp       | aggregate-sum-unsorted | 27305    | 2234 / 2238   | 185 / 187     | 164 / 166     | 150 / 153     | 127 / 130     | 151 / 156     | 127 / 129     | no Lean bench   | no Lean bench   |
| vc        | valueCounts            | 468      | 1517 / 1521   | 8.96 / 9.05   | 1.05 / 1.09   | 8.91 / 9.32   | 1.19 / 1.20   | 9.78 / 9.84   | 1.39 / 1.43   | no Lean bench   | no Lean bench   |
| cd        | countDistinct          | 1        | 1285 / 1288   | 141 / 142     | 88.77 / 89.02 | 78.84 / 80.66 | 37.98 / 38.44 | 91.19 / 92.05 | 47.67 / 48.55 | no Lean bench   | no Lean bench   |
| lo        | lastOcc                | 468      | 1217 / 1219   | 9.53 / 9.60   | 1.56 / 1.57   | 9.36 / 10.05  | 1.63 / 1.68   | 10.04 / 10.81 | 1.88 / 1.99   | no Lean bench   | no Lean bench   |
| co        | collect                | 468      | 1678 / 1682   | 40.29 / 54.64 | 4.28 / 4.31   | 41.07 / 56.34 | 4.58 / 4.77   | 54.94 / 57.07 | 5.00 / 5.25   | no Lean bench   | no Lean bench   |
| sb        | sortBy                 | 10000000 | 951 / 976     | 167 / 174     | 68.17 / 68.43 | 122 / 144     | 40.35 / 41.38 | 137 / 146     | 41.49 / 42.45 | no Lean bench   | no Lean bench   |
| sd        | sortByDesc             | 10000000 | 3104 / 3112   | 220 / 237     | 130 / 131     | 166 / 179     | 57.99 / 58.22 | 159 / 177     | 57.07 / 59.00 | no Lean bench   | no Lean bench   |
| tk        | topK                   | 3        | 18110 / 18119 | 40.03 / 40.50 | 18.48 / 18.64 | 33.71 / 34.22 | 12.25 / 12.33 | 34.10 / 34.21 | 12.66 / 12.83 | no Lean bench   | no Lean bench   |
| mo        | mode                   | 1        | 47010 / 47890 | 10.46 / 10.53 | 2.49 / 2.53   | 10.34 / 10.71 | 2.61 / 2.68   | 11.02 / 11.46 | 2.88 / 3.00   | no Lean bench   | no Lean bench   |

## What a run reads and holds

Each cell has the figures for 1, 8 and 24 threads. held: the bytes of the columns that the query is given. peak: the most memory that a run took beside them; a peak of 8 bytes a row for a column that is held in fewer shows that it was decoded whole. cycles: those of all threads in user mode, in millions. misses: cache-misses, in thousands. check: stored of relk, the median in ms.

| query     | columns | held, MB | peak, MB              | cycles            | misses              | check              |
|-----------|---------|----------|-----------------------|-------------------|---------------------|--------------------|
| proj      | plain   | 160.0    | 0.7 / 0.7 / 0.7       | 0 / 0 / 0         | 1 / 2 / 2           | -                  |
| proj      | coc     | 18.4     | 0.6 / 0.6 / 0.6       | 0 / 0 / 0         | 1 / 1 / 1           | 4.52 / 1.34 / 1.01 |
| where     | plain   | 320.0    | 33.1 / 33.2 / 33.2    | 40 / 44 / 46      | 531 / 723 / 829     | -                  |
| where     | coc     | 62.6     | 14.4 / 18.3 / 16.4    | 31 / 34 / 39      | 188 / 386 / 546     | 9.29 / 1.80 / 1.87 |
| notional  | plain   | 160.0    | 80.9 / 81.0 / 81.2    | 37 / 99 / 317     | 1245 / 1434 / 2138  | -                  |
| notional  | coc     | 25.6     | 32.6 / 65.4 / 67.4    | 34 / 50 / 80      | 67 / 320 / 606      | 4.72 / 1.36 / 1.02 |
| last      | plain   | 160.0    | 3.1 / 2.3 / 2.3       | 16 / 61 / 101     | 77 / 176 / 247      | -                  |
| last      | coc     | 18.4     | 0.7 / 0.6 / 0.6       | 4 / 5 / 4         | 68 / 72 / 69        | 4.55 / 0.79 / 0.86 |
| bysym     | plain   | 240.0    | 81.9 / 81.5 / 81.0    | 75 / 233 / 574    | 1487 / 1810 / 2799  | -                  |
| bysym     | coc     | 26.0     | 0.7 / 0.3 / 0.7       | 31 / 31 / 54      | 92 / 124 / 161      | 6.95 / 1.19 / 1.27 |
| distinct  | plain   | 80.0     | 3.3 / 3.4 / 3.5       | 14 / 44 / 78      | 67 / 157 / 237      | -                  |
| distinct  | coc     | 0.4      | 3.3 / 3.3 / 3.3       | 3 / 3 / 3         | 56 / 53 / 55        | 2.16 / 0.36 / 0.39 |
| join      | plain   | 160.1    | 242.7 / 241.8 / 241.5 | 204 / 375 / 792   | 5463 / 6929 / 6158  | -                  |
| join      | coc     | 18.4     | 5.2 / 5.3 / 5.3       | 10 / 10 / 10      | 25 / 51 / 73        | 4.53 / 1.36 / 1.10 |
| take5     | plain   | 160.0    | 4.8 / 7.0 / 5.0       | 20 / 69 / 99      | 123 / 225 / 282     | -                  |
| take5     | coc     | 18.4     | 0.7 / 0.8 / 0.6       | 9 / 9 / 9         | 120 / 123 / 123     | 4.55 / 0.80 / 0.83 |
| rtake5    | plain   | 160.0    | 6.2 / 8.4 / 6.5       | 25 / 70 / 105     | 155 / 256 / 336     | -                  |
| rtake5    | coc     | 18.4     | 0.8 / 0.5 / 0.6       | 13 / 13 / 13      | 150 / 149 / 147     | 4.57 / 0.79 / 0.85 |
| iasc      | plain   | 80.0     | 185.4 / 212.7 / 210.7 | 266 / 538 / 1170  | 2254 / 5138 / 6266  | -                  |
| iasc      | coc     | 18.0     | 161.6 / 162.9 / 166.8 | 245 / 512 / 1087  | 1069 / 3798 / 5310  | 2.35 / 0.75 / 0.56 |
| ascsym    | plain   | 80.0     | 0.9 / 0.9 / 0.9       | 11 / 11 / 10      | 12 / 13 / 10        | -                  |
| ascsym    | coc     | 0.4      | 0.8 / 0.8 / 0.8       | 0 / 0 / 1         | 2 / 2 / 2           | 2.18 / 0.37 / 0.39 |
| rank      | plain   | 80.0     | 166.1 / 163.3 / 163.1 | 141 / 228 / 459   | 2800 / 3431 / 3173  | -                  |
| rank      | coc     | 18.0     | 92.5 / 105.1 / 101.0  | 109 / 121 / 182   | 169 / 509 / 701     | 2.37 / 0.71 / 0.58 |
| semi      | plain   | 320.0    | 160.8 / 160.2 / 159.1 | 94 / 180 / 397    | 2666 / 3349 / 3047  | -                  |
| semi      | coc     | 62.6     | 1.9 / 2.0 / 2.0       | 5 / 5 / 5         | 12 / 21 / 29        | 9.27 / 2.07 / 2.04 |
| cproj     | plain   | 80.0     | 1.9 / 2.1 / 2.2       | 23 / 56 / 98      | 13 / 89 / 208       | -                  |
| cproj     | coc     | 18.0     | 1.8 / 2.1 / 2.2       | 12 / 12 / 14      | 11 / 55 / 96        | 2.38 / 0.41 / 0.42 |
| cwhere    | plain   | 240.0    | 5.1 / 5.5 / 7.5       | 127 / 129 / 129   | 318 / 445 / 506     | -                  |
| cwhere    | coc     | 62.2     | 6.1 / 6.3 / 6.3       | 87 / 89 / 93      | 261 / 356 / 457     | 7.13 / 1.59 / 1.46 |
| cnotional | plain   | 160.0    | 81.8 / 81.6 / 80.8    | 98 / 262 / 723    | 2735 / 3048 / 4642  | -                  |
| cnotional | coc     | 25.6     | 3.9 / 2.2 / 2.3       | 37 / 37 / 61      | 32 / 86 / 155       | 4.73 / 0.80 / 0.84 |
| cjoin     | plain   | 80.1     | 243.5 / 242.8 / 241.4 | 339 / 605 / 1219  | 8525 / 10769 / 9749 | -                  |
| cjoin     | coc     | 0.4      | 5.5 / 7.8 / 5.8       | 21 / 22 / 25      | 41 / 108 / 188      | 2.18 / 0.35 / 0.38 |
| fo        | plain   | 80.0     | 3.1 / 3.3 / 3.3       | 13 / 45 / 82      | 65 / 161 / 257      | -                  |
| fo        | coc     | 0.4      | 3.2 / 3.2 / 3.2       | 3 / 3 / 3         | 53 / 59 / 66        | 2.17 / 0.36 / 0.38 |
| gr        | plain   | 80.0     | 3.0 / 3.0 / 3.0       | 17 / 40 / 68      | 75 / 210 / 338      | -                  |
| gr        | coc     | 0.4      | 4.1 / 3.9 / 3.0       | 6 / 6 / 7         | 64 / 76 / 83        | 2.17 / 0.68 / 0.56 |
| di        | plain   | 160.0    | 328.4 / 337.9 / 360.5 | 518 / 701 / 1513  | 5309 / 6172 / 7460  | -                  |
| di        | coc     | 18.4     | 193.0 / 215.8 / 215.2 | 405 / 481 / 925   | 2070 / 2879 / 3770  | 4.55 / 0.81 / 0.84 |
| ag        | plain   | 160.0    | 2.9 / 2.4 / 2.2       | 26 / 105 / 173    | 82 / 234 / 410      | -                  |
| ag        | coc     | 18.4     | 0.7 / 0.5 / 0.7       | 5 / 5 / 6         | 76 / 92 / 121       | 4.57 / 0.78 / 0.86 |
| agz       | plain   | 160.0    | 161.3 / 165.9 / 175.7 | 530 / 666 / 1171  | 2437 / 3512 / 4103  | -                  |
| agz       | coc     | 25.6     | 136.8 / 137.0 / 138.2 | 473 / 527 / 758   | 2219 / 3003 / 3133  | 4.75 / 0.89 / 0.91 |
| agp       | plain   | 160.0    | 324.0 / 325.4 / 331.9 | 746 / 941 / 1491  | 5111 / 9241 / 9977  | -                  |
| agp       | coc     | 25.6     | 243.3 / 246.4 / 252.9 | 690 / 874 / 1318  | 4651 / 8674 / 9361  | 4.72 / 1.36 / 0.96 |
| vc        | plain   | 80.0     | 3.1 / 2.7 / 2.4       | 15 / 41 / 76      | 73 / 161 / 264      | -                  |
| vc        | coc     | 0.4      | 3.3 / 3.9 / 3.8       | 5 / 5 / 5         | 63 / 72 / 78        | 2.17 / 0.37 / 0.37 |
| cd        | plain   | 160.0    | 326.2 / 337.6 / 360.5 | 515 / 701 / 1484  | 5339 / 6274 / 7542  | -                  |
| cd        | coc     | 18.4     | 192.9 / 215.4 / 216.5 | 410 / 484 / 899   | 2062 / 2952 / 3774  | 4.54 / 0.80 / 0.86 |
| lo        | plain   | 80.0     | 3.1 / 2.2 / 2.4       | 18 / 44 / 77      | 79 / 172 / 258      | -                  |
| lo        | coc     | 0.4      | 4.1 / 3.9 / 3.0       | 7 / 7 / 7         | 76 / 82 / 89        | 2.18 / 0.36 / 0.39 |
| co        | plain   | 160.0    | 3.0 / 2.4 / 2.5       | 17 / 50 / 82      | 75 / 212 / 344      | -                  |
| co        | coc     | 18.4     | 0.6 / 0.3 / 0.4       | 5 / 5 / 5         | 69 / 86 / 109       | 4.52 / 1.28 / 0.99 |
| sb        | plain   | 160.0    | 186.7 / 215.5 / 211.3 | 337 / 646 / 1416  | 2858 / 6144 / 7849  | -                  |
| sb        | coc     | 18.4     | 161.4 / 162.2 / 166.6 | 341 / 610 / 1269  | 1273 / 3874 / 5639  | 4.52 / 1.28 / 0.99 |
| sd        | plain   | 160.0    | 186.7 / 216.5 / 214.6 | 618 / 1029 / 2143 | 3848 / 7835 / 10998 | -                  |
| sd        | coc     | 18.4     | 162.4 / 163.4 / 167.1 | 681 / 1010 / 1896 | 1729 / 5250 / 7623  | 4.52 / 1.37 / 1.03 |
| tk        | plain   | 160.0    | 5.4 / 5.9 / 8.5       | 155 / 154 / 160   | 71 / 237 / 318      | -                  |
| tk        | coc     | 18.4     | 6.2 / 6.6 / 7.0       | 94 / 93 / 99      | 56 / 199 / 335      | 4.54 / 0.76 / 0.83 |
| mo        | plain   | 80.0     | 3.1 / 2.9 / 2.9       | 23 / 48 / 77      | 121 / 221 / 309     | -                  |
| mo        | coc     | 0.4      | 4.3 / 3.9 / 3.1       | 12 / 12 / 12      | 114 / 120 / 128     | 2.17 / 0.36 / 0.38 |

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
