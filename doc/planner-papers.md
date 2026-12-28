# 查询优化和 fusion：论文总结

2026-12-28 读的。读法：从 PDF 抽出文字，按问题查读相关段落，没有逐页通读。数字都是论文自己的，机器和数据各不相同，不能互相比较。

## 结论

| 问题                       | 论文的答案                                                                      | 我们怎么做                         |
|----------------------------|---------------------------------------------------------------------------------|------------------------------------|
| 要不要搜索 join 的次序     | 先用 key 集合把表互相筛小，次序就几乎不影响时间（查询的 join 图没有环时有证明） | 不做大搜索，先筛再 join            |
| 行数靠什么得到             | 靠公式估，join 越多错得越离谱；在真实的行上取样要准得多                         | 每一步用真实的行数，条件用取样     |
| 条件的次序什么时候定       | 运行时定，隔一段再量一次                                                        | 同一个程序里换次序，不用多生成计划 |
| 几步合成一个循环，合到哪里 | 合到必须先做完的地方为止；SIMD 筛选之后、查大 hash 表之前，留一个小缓冲         | 以“一遍扫描”为单位分计划、算代价   |
| 同一份数据用两次           | fold 可以合成一遍（banana-split）；只靠“生产者接消费者”的 fusion 做不到         | 两种 fusion 都要有                 |

## 一、优化器

### Leis 等 2015，How Good Are Query Optimizers, Really?

- 真实数据 IMDB，113 个查询。PostgreSQL 估的行数错 10 倍以上的比例：1 个 join 时 16%，2 个时 32%，3 个时 52%。多数是估小了。
- 单张表上的条件：HyPer 在每张表随机取 1000 行试，连 `like` 也估得准。只有符合的行极少（十万分之一）时不准，因为样本里一行也没有。
- 换成真实行数以后，再改代价公式：精调的公式快 41%，只数行数的简单公式也快 34%。作者的结论：行数比代价公式重要得多。
- 不要选“估对了只快一点、估错了慢很多”的做法，例如不用 hash 的两重循环 join。
- 和我们的方向相反的一条：在只有估计行数时，完整搜索 join 次序仍比启发式的好。它没有和“先互相筛小”比较。

### Yang 等 2024，Predicate Transfer

- 来源是 Yannakakis 1981：join 之前，表和表先用 key 互相筛，来回各一趟，剩下的行都会出现在结果里。
- 这篇用 Bloom filter 代替准确的 key 集合。Bloom filter 小而快，但会放过少数不该留的行。
- 方向：从小表到大表。Q5 是 region → nation → customer、supplier → orders → lineitem。
- TPC-H 上平均比只筛一步的 Bloom join 快 3.3 倍，比原来的 Yannakakis 快 4.8 倍。
- 限制：原型总是把两趟做完，没有用的筛选也做。作者说应当在计划时或运行时去掉这些。

### Zhao 等 2025，Robust Predicate Transfer（做在 DuckDB 里）

- 每个查询随机试 200 种 join 次序，看最慢是最快的几倍。TPC-H 平均从 2.7 倍降到 1.3 倍，JOB 从 30.4 倍降到 1.2 倍。
- 比 DuckDB 自己选的计划平均快约 1.5 倍。
- 筛选本身占 TPC-H 时间的 28%。对方的表没有筛过时，这一步什么也筛不掉，就跳过；回头那一趟也常常可以跳过。
- 限制：保证只对没有环的 join 图成立。Q5 有环（客户和供应商同国），没有保证。
- 摘要说最差的比例是 1.6 倍，引言说 2.8 倍，论文自己不一致。

### DuckDB 现在怎么做（Ebergen 2022 的论文，DuckDB 的课程讲义）

- join 次序用动态规划搜索（DPhyp）。行数的估计假设每个 join 都是外键对主键，加上每列不同值的个数。作者承认不处理分布不均和相关的列。
- 运行时做 join 时，把小的一边的最小、最大 key 交给大的一边的扫描；key 不超过 50 个时，交出整个集合。

### Menon 等 2021，Permutable Compiled Queries

- 查询只编译一次，条件的次序在运行时换，换的只是函数指针。
- 次序按 `(1 − 剩下的比例) ÷ 每行的代价` 从大到小排。**不是剩得最少的先做，便宜的条件可以排在前面。**
- 约 10% 的块上重新量一次最好；每块都量，多花 15% 的时间。固定次序最多慢 4.4 倍。

## 二、数据库里的 fusion

### Neumann 2011，HyPer

- 一步如果把行从寄存器里拿出来放进内存，它就断开循环（pipeline breaker）。两个断点之间的所有步骤合成一个循环。
- 例如 `R2` 筛选后分组是一个循环，建 hash 表是另一个，最后扫 `R3`、连查两个 hash 表、输出，又是一个循环。
- 前 5 题常比当时的其他系统快 2–4 倍。

### Kersten 等 2018，编译成一个循环，还是一块一块做

- 同一个系统里两种都实现。Q1（计算多，数据都在 cache 里）：合成一个循环快，另一种慢 74%。
- Q3、Q9（时间花在查 hash 表）：一块一块做快 4% 和 32%。简单的循环让 CPU 能同时等许多次内存读取。
- 每块约 1000 行合适。
- SIMD 筛选单独测快 8.4 倍，在整个 Q6 里只快 1.4 倍：第二个条件起，要读的行已经不连续。

### Menon 等 2017，Relaxed Operator Fusion

- 合成的循环里留两种小缓冲，存留下的行号：SIMD 筛选之后；以及查一个比 cache 大的 hash 表之前，好提前取数据（prefetch）。
- 相对全部合在一起：Q3 快 1.61 倍，Q13 1.5 倍，Q14 近 2 倍，Q19 近 2.5 倍。
- hash 表小到能放进 cache 时，prefetch 反而变慢（Q1）。这要看真实的大小，估错就选错。

### Moerkotte、Neumann 2011，Groupjoin

- join 后面接着按 join 的 key 分组：两个 hash 表合成一个。
- 条件：左边的 key 唯一；分组的列由这个 key 决定；求和的列只来自右边。
- 我们的说法就是：`Λ (k ≫ s)` 里 `k` 是 key，每个 key 一个格子，直接加进去。
- Q13 和 Q21 都快 3 倍以上。22 题合计从 1932 ms 到 1295 ms。

## 三、代数里的 fusion

| 定律          | 内容                                               | 条件和限制                                                   | 来源                                |
|---------------|----------------------------------------------------|--------------------------------------------------------------|-------------------------------------|
| fold fusion   | `h · ⦇f⦈ = ⦇g⦈`：先 fold 再做 `h`，合成一个 fold   | `h · f = g · F h`                                            | Algebra of Programming，2.12        |
| banana-split  | `⟨⦇h⦈, ⦇k⦈⟩` 是一个 fold：和与个数一遍算完         | 没有条件                                                     | Algebra of Programming，3.1         |
| foldr/build   | 生产列表的函数直接接上消费它的函数，中间的列表消失 | 两边都写成规定的形式。八皇后快 3 倍，作者说这大概是上限      | Gill、Launchbury、Peyton Jones 1993 |
| stream fusion | 列表换成“走一步”的函数，没有递归，编译器就能合并   | 一次产出两个列表的（`unzip`、`partition`）合不了，会重复计算 | Coutts 的博士论文                   |

对我们的意思：

- 筛选、查 key、求和连成一串，靠 fold fusion。
- 同样的行上有几个和，靠 banana-split。
- 一遍的结果要用两次（Q11 的德国供货），“生产者接消费者”合不了：要么存下来，要么把两个用处配成一对。

## 四、我原来说错或漏掉的

- 我说“剩得最少的条件先做”。在同一遍扫描里这不对，还要除以每行的代价。
- 我说不用搜索 join 次序。这只对没有环的 join 图有证明，而且筛选本身要花时间。
- 原设计用公式估行数，两个比例相乘。论文说明这正是错得最多的地方。
- 原设计按步骤算代价，没有 fusion，看不出三遍和一遍的差别。

## 来源

- Leis 2015: <https://ir.cwi.nl/pub/24379/24379D.pdf>
- Predicate Transfer: <https://arxiv.org/pdf/2307.15255>
- Robust Predicate Transfer: <https://arxiv.org/pdf/2502.15181>
- DuckDB: <https://homepages.cwi.nl/~boncz/msc/2022-TomEbergen.pdf>，<https://blobs.duckdb.org/slides/DiDi-08.pdf>
- Permutable Compiled Queries: <https://www.vldb.org/pvldb/vol14/p101-menon.pdf>
- HyPer: <https://www.vldb.org/pvldb/vol4/p539-neumann.pdf>
- Kersten 2018: <https://ir.cwi.nl/pub/28470/28470.pdf>
- Relaxed Operator Fusion: <https://www.vldb.org/pvldb/vol11/p1-menon.pdf>
- Groupjoin: <https://www.vldb.org/pvldb/vol4/p843-moerkotte.pdf>
- foldr/build: <https://www.cs.tufts.edu/~nr/cs257/archive/simon-peyton-jones/deforestation-short-cut.pdf>
- Stream Fusion: <https://ora.ox.ac.uk/objects/uuid:b4971f57-2b94-4fdf-a5c0-98d6935a44da>
- Bird、de Moor, Algebra of Programming, 1997