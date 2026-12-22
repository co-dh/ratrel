#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge

// palette: one colour per layer, as in rel's architecture note
#let c-syn = rgb("#2f5d9e")   // syntax
#let c-sem = rgb("#7a3e9d")   // semantics
#let c-run = rgb("#2e7d4f")   // run-time
#let c-rs  = rgb("#b5541c")   // Rattle
#let ink   = rgb("#222831")

#set document(title: "ratrel 架构")
#set page(width: 25.2cm, height: 29.7cm, margin: (x: 1.8cm, y: 1.6cm), fill: rgb("#fcfbf8"),
  header: context if counter(page).get().first() > 1 [
    #set text(8pt, fill: gray.darken(20%)); ratrel 架构 #h(1fr) 2026-12-21 ],
  footer: context align(center, text(8pt, fill: gray)[#counter(page).display()]))
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC", "Noto Sans CJK SC"), size: 10pt, fill: ink, lang: "zh", region: "cn")
#set par(justify: false, leading: 0.75em)
#show raw: set text(font: ("JuliaMono", "Noto Sans CJK SC"), size: 8.6pt)
#show raw.where(block: false): it => box(fill: luma(240), inset: (x: 2.5pt), outset: (y: 2.5pt), radius: 2pt, it)
#show raw.where(block: true): it => block(width: 100%, fill: rgb("#f3f1ea"), inset: 9pt, radius: 4pt,
  stroke: (left: 2.5pt + c-run), it)
#set heading(numbering: "1.1")
#show heading: set text(font: ("Noto Sans CJK SC"), weight: "bold")
#show heading.where(level: 1): it => block(above: 1.4em, below: 0.8em)[
  #text(15pt, fill: c-syn, it) #v(-0.5em) #line(length: 100%, stroke: 0.8pt + c-syn.lighten(50%))]
#show heading.where(level: 2): set text(12pt, fill: c-sem)
#set list(marker: text(fill: c-syn)[▸])

// the tables are drawn by rel's own style file: compile with --root at the folder that holds both repositories
#import "../../rel/doc/tbl.typ": tbl, soft
#let card(color, title, body) = block(width: 100%, fill: soft(color), stroke: (left: 3pt + color),
  inset: 9pt, radius: (right: 4pt))[#text(weight: "bold", fill: color, font: "Noto Sans CJK SC", title) \ #body]
#let tag(c, s) = box(fill: c, inset: (x: 4pt), outset: (y: 2.5pt), radius: 2pt,
  text(7.5pt, fill: white, font: "Noto Sans CJK SC", weight: "bold", s))
#let done = tag(c-run, "已证明")
#let todo = tag(c-rs, "计划")

#align(center)[
  #text(24pt, weight: "bold", font: "Noto Sans CJK SC", fill: c-syn)[ratrel 架构] \
  #v(2pt) #text(11pt, fill: gray.darken(30%))[用 Rattle 与 AnTT 重写的 Rel：从 allegory 语法，到语义，到有证明的 kernel] \
  #v(2pt) #text(9pt, fill: gray)[沿用 rel 的 `rel-architecture.zh.typ`。#done 的部分在 `bazel build` 中通过检查；#todo 的部分是设计，还没有代码]
]
#v(6pt)

#let bx(c, body) = (fill: soft(c), stroke: 1pt + c, corner-radius: 4pt, inset: 8pt)
#figure(
  diagram(spacing: (17mm, 14mm), node-stroke: 1pt, edge-stroke: 0.9pt, label-size: 8.5pt,
    node((0, 0), [*`A ⟶ B`* \ #text(8pt)[AnTT 里写的程序]], ..bx(c-syn, none)),
    edge("-|>", [`erase`]),
    node((1, 0), [*`Tm`* \ #text(8pt)[去掉类型的语法树]], ..bx(c-syn, none)),
    edge("-|>", [`run`]),
    node((3, 0), [*值的列表* \ #text(8pt)[一个输入的全部像]], ..bx(c-run, none)),
    edge((1, 0), (2, 1), "-|>", [`den`], label-side: right),
    edge((3, 0), (2, 1), "-|>", [`In`], label-side: left),
    node((2, 1), [*`Rel Val Val`* \ #text(8pt)[语义：谓词]], ..bx(c-sem, none)),
    node((4, 0), [*Rattle `eval`* \ #text(8pt)[可执行代码]], ..bx(c-rs, none)),
    edge((3, 0), (4, 0), "<|-|>", stroke: c-rs, [contract], label-side: left),
  ),
  caption: [三角形交换：`run t x` 给出的列表，成员恰好是 `den t` 与 `x` 相关的值，定理 `exact`。Rattle 代码由 contract 绑定到 `run`。#done],
)

#tbl(c-syn, (auto, auto, 1fr), ([名字], [全称], [是什么]),
  [`A ⟶ B`], [typed program], [带类型的程序。类型不对的程序写不出来],
  [`Tm`], [term], [同一个程序去掉类型，是 Rattle 里实际运行的数据],
  [`Val`], [value], [所有对象共用的值：`one` `int` `pair` `nil` `cons`],
  [`den t`], [denotation], [程序的含义：`Val × Val` 上的谓词，即 rel 的 `Tm.den`],
  [`run t x`], [evaluator（规范）], [AnTT 里的列表函数；整数和放不进 `i64` 时是 `none`],
)

= 与 rel 的对照

#tbl(c-sem, (auto, 1fr, 1fr), ([部分], [rel（Lean + Rust）], [ratrel（AnTT + Rattle）]),
  [程序的写法], [Lean 定义，由 `#rel_compile` 读成 `Tm`], [`A ⟶ B` 的项，本身就是语法树，不需要读取器],
  [语义与定律], [`Rel/Core`，用 Mathlib，公理 `propext` `Quot.sound` `Classical.choice`], [`Relations` `Laws` `Folding`，自己写，不加公理],
  [kernel], [Rust，经 `@[extern]` 调用；是否等于 Lean body 只有测试], [Rattle，由 contract 证明等于规范],
  [运行代码不得碰规范], [run-only linter 检查], [语言本身区分 `ghost` 与可执行代码],
  [执行方式], [整张表一起算，按列存], [两种：`eval` 解释 `Tm`；编译成 `i64` 与 slice 上的循环，§5。#todo：按列],
  [运算符的优先级], [受 Mathlib 限制], [`≫` `⊔` 同一优先级，从左到右],
  [溢出], [没有像，运行报错], [相同：`den plus` 没有像，`run` 返回 `Err(Overflow)`],
)

#card(c-rs, [换成 Rattle 得到了什么])[
  rel 的证明到 Lean 定义为止，Rust 是否照做只能测试。ratrel 的 contract 是对 Rattle 代码的证明，
  Rattle 的后端定理再把它带到可执行文件（只对没有外部代码的程序）。\
  *仍要信任的*：contract 与规范写得对；Rattle 前端把源码译成 MIR（中间表示）的正确性；AnTT 的 kernel；操作系统与硬件。
  完整列表在 Rattle 的 `docs/THREAT_MODEL.md`。\
  *不保证的*：栈或堆用尽时程序仍会中止。
]

= 对象 `Obj` 与值 `Val`

`Obj` 仍是归纳类型。`El`、`code`、`has`（以后还有列布局）都对 `Obj` 递归，而 AnTT 的函数不能对 `Type` 分情况：`ℤ` 与 `ℤ × ℤ` 等势，由 univalence 是相等的类型，所以没有函数能给前者 1 列、给后者 2 列。编译本身按程序 `A ⇀ B` 分派，不按 `Obj`。

#tbl(c-syn, (auto, auto, 1fr, auto), ([rel 的构造子], [ratrel], [含义], [状态]),
  [`one`], [`one`], [终对象，一个值], [#done],
  [`atom t`], [`long` → `atom t`], [原子。现在只有 `i64`；推广后有 `u1` `char` `date` 等], [`long` #done],
  [`prod a b`], [`A ⊗ B`], [积], [#done],
  [`arr b`], [`L A`], [数组，次序与重数是值的一部分], [#done],
  [`set b`], [`P A`], [有限集合，存为严格升序的列表], [#done],
  [`sum a b`], [`A ⊕ B`], [和。null 是 `one ⊕ A`], [#todo],
  [`fix F`], [`fix F`], [多项式函子的初始代数：树，§8], [#todo],
  [`nonEmpty` `vec` `bag`], [暂不加], [列与数组相同，只多一个条件；有程序用到时再加], [—],
)

== 每个 `Obj` 有原生类型；`Val` 只用来说明含义

`El : Obj → Type` 就是 rel 的 `.El`，是编译后代码用的类型。`code A : El A → Val` 给出它代表的值：

```
El (L long) = List ℤ            -- Rattle 里是 &[i64]
El (long ⊗ long) = ℤ × ℤ        -- Rattle 里是 (i64, i64)
code (L long) [3, 5]  =  cons (int 3) (cons (int 5) nil)
```

关系的语义 `den` 仍说 `Val`，由函数 `has : Obj → Val → Bool` 判断一个值属于哪个对象：

```
has (long ⊗ L long) (pair (int 3) (cons (int 5) nil))  =  true
has (P long)        (cons (int 5) (cons (int 3) nil))  =  false      -- 5 3 不是升序，不是集合
```

- *好处*：值的次序 `order`、相等、去重只写一遍，对每个对象都成立；加 `fix F` 只扩展 `has`，不必为每个 `F` 造类型（这一点还没有试过）。
- *集合的表示唯一*：严格升序的列表由成员决定（`ascending-unique`），所以两个集合相等就是两个 `Val` 相等。#done
- *运行时*：编译后的代码不建 `Val`，它只出现在证明里。只有解释器 `eval` 还用指针树 `Value`。

== Rattle 一侧的类型

```
pub struct Program<A: Object, B: Object> { term: Tm, ..., ghost typed: { Typed A.obj B.obj term } }
pub struct Element<A: Object>            { value: Value, ..., ghost has: { has A.obj value ≡ true } }

pub fn run(&self, x: &Element<A>) -> Result<Vec<Element<B>>, Overflow>
    ensures ok  { ... specs.Images (specs.den self.now) x.now out }     // 像：不多也不少
    ensures err { ... specs.Fails (specs.run self.now x.now) }           // 只在规范也溢出时失败
```

- 输入类型不对的 `run` 不能编译。`ghost` 字段只在证明里存在，运行时不占空间。
- `Tm` 自己没有类型：Rattle 的 `enum` 藏不住 `≫` 中间的对象。类型由不变量 `Typed A B t` 保管：存在 `p : A ⟶ B` 使 `t ≡ erase p`。

= 语法：带类型的项 `A ⟶ B`

#tbl(c-syn, (auto, 1fr, 1fr), ([组], [已有 #done], [从 rel 搬来 #todo]),
  [allegory], [`𝟙` `≫` `⊔`], [`°`（converse） `⊓` `⊥` `⊤`],
  [division、补], [—], [`\` `/` `−`],
  [积、和], [`π₁` `π₂` `⟨R │ S⟩`（rel 的 `⟨R, S⟩`）], [`inl` `inr` `[R, S]`],
  [power], [`Λ` `∋` `elems` `est`], [—],
  [递归], [`⦇S │ E⦈ʳ`：右折叠，步骤读 `(x, acc)`，即 rel 的 `⦇e, S⦈ʳ`], [左折叠 `⦇e, S⦈`、`μ` `ν` `hylo` `α`],
  [数据、原子], [`lit v` `plus` `geq`], [其余算术与比较；输入表],
  [绑定], [—], [`var` `arg` `call`],
)

- *三层照旧*：能用其余运算写出的是定义（可带快速实现，由定理绑定），写不出的才是构造子或 native 运算。
- *名字与 rel 相同*，方便照着 Lean 版移植：`one`、`El`、`Tm` 的 `id` `outl` `comp` `pair` `foldr`、定律 `absorption` `estUnion`。写成 `a-b` 的名字是 ratrel 自己的，rel 没有对应。
- *两处记号不得不不同*：AnTT 的名字里不能有逗号，所以 `⟨R, S⟩` 写成 `⟨R │ S⟩`；`×` 是保留字，所以对象的积写成 `⊗`。
- *`est` 的参数不同*：rel 的 `est R` 收 `B ⟶ B` 上的次序 `R`；这里收值对上的测试，`est geq` 相当于 rel 的 `est (· ≥ ·)`。
- *程序只写一次*，写在 AnTT 里：

```
largest = est geq                                              -- 集合里最大的数
oplus   = Λ (zero ⊔ plus) ≫ largest                            -- max(0, a + b)
w       = ⟨ π₁ │ π₂ ≫ π₁ ⟩ ≫ oplus
earlier = π₂ ≫ π₂
grow    = ⟨ w │ Λ (w ⊔ earlier) ≫ largest ⟩
linear  = ⦇ zero ≫ ⟨ 𝟙 │ 𝟙 ⟩ │ grow ⦈ʳ ≫ π₂                     -- 最大段和，L long ⟶ long
```

== 生成 Rattle 代码

`tools/programs.sh` 用 `antt nf` 算出 `erase linear` 的范式，写成 Rattle 函数，同时写出它的 contract 与证明：

```
pub fn linear() -> Program<object!(List Long), object!(Long)>
    ensures { result ≡ erase specs.linear }
```

生成器*不在信任范围内*：它写错了项或类型，`bazel build` 会拒绝（两种错误都试过）。

= 语义与定律

- `Rel A B = A → B → HProp`：取值为命题的谓词。两个关系互相包含就相等（HProp-ext，在 AnTT 里是定理），所以推导用真正的 `≡` 连接，可以在任意位置改写。
- `den` 直接用 `Relations.antt` 里的运算符；定律说的也是它们，只有一份定义。

#tbl(c-sem, (auto, 1fr, 1fr), ([定律 #done], [陈述], [前提]),
  [`assoc`], [`R ≫ S ≫ T ≡ R ≫ (S ≫ T)`], [无],
  [`absorption`], [`Λ S ≫ E Y ≡ Λ (S ≫ Y)`], [`S` 的像有限],
  [`estUnion`], [`Λ (S ≫ X) ≫ est Q ≡ Λ S ≫ E (Λ X ≫ est Q) ≫ est Q`], [像有限；`Q` 传递、反对称，能比较 `X` 的值],
  [`prefix-fusion`], [`prefix ≫ ⦇lit z │ E⦈ʳ ≡ ⦇lit z │ lit z ⊔ E⦈ʳ`], [无],
  [`greedy`], [`Λ ⦇S │ E⦈ʳ ≫ est Q` 与 `⦇Λ S ≫ est Q │ Λ E ≫ est Q⦈ʳ` 在这个列表上相同], [每一步里，更好的输入给出不差的输出],
  [`scanLemma`], [所有后缀的折叠值，由一次折叠连同一个集合得到], [`Z` `O` 是全函数],
  [`keep-best`], [只要集合的最优值时，折叠可以只留最优值], [同 `estUnion`；`Z` `O` 单值],
)

== 例：从问题推导出线性的程序 `linear` #done

```
mss      = Λ (segment ≫ sum) ≫ largest                                      -- 问题：最大段和
shape    = Λ suffix ≫ E (Λ (prefix ≫ sum) ≫ largest) ≫ largest              -- mssShape：assoc, estUnion
fused    = Λ suffix ≫ E (Λ ⦇zero │ zero ⊔ plus⦈ʳ ≫ largest) ≫ largest       -- shapeFused：prefix-fusion
greedy   = Λ suffix ≫ E ⦇zero │ oplus⦈ʳ ≫ largest                           -- fusedGreedy：greedy，需要 safe
scan     = ⦇zero ≫ ⟨𝟙 │ Λ 𝟙⟩ │ ⟨w │ Λ (w ⊔ (π₂ ≫ π₂ ≫ ∋))⟩⦈ʳ ≫ π₂ ≫ largest  -- greedyScan：absorption, scanLemma
linear   = ⦇zero ≫ ⟨𝟙 │ 𝟙⟩ │ grow⦈ʳ ≫ π₂                                     -- scanLinear：keep-best；rel 没有这一步

derivation : safe ≫ mss ≡ safe ≫ den (erase linear)
```

`safe`：每一段的和都放得进 `i64`。为什么贪心要它，取 $k = ⌊2^63 slash 20⌋$，输入 `[5k, 15k, 15k]`：
`greedy` 留下 `15k` 后，`15k + 15k` 溢出，最后得 `15k`；`fused` 还留着候选 `0`，得到 `5k + 15k = 20k`（手算）。

#tbl(c-run, (auto, 1fr, 1fr), ([个数], [`scan`（带集合）], [`linear`（只带最大值）]),
  [100], [1.0 ms], [0.09 ms],
  [1000], [108 ms], [0.8 ms],
  [3000], [1019 ms], [2.4–3.1 ms],
  [30000], [未测], [25 ms],
)

两列都是同一个 Rattle 解释器，`--unproved` 编译，实测。

= 执行：编译、解释与按列

== 编译 #done

可编译的程序写成 `A ⇀ B`：每个输入至多一个输出。`term` 还原成原来的 `A ⟶ B`，`go` 是代码计算的函数。

```
step = pair w (max w (comp outr outr))        -- term step = ⟨ w │ Λ (w ⊔ earlier) ≫ largest ⟩
code = comp (foldr ... step) outr             -- term code ≡ linear，由 refl

fn step(x: i64, u: (i64, i64)) -> Result<(i64, i64), Overflow> {
    let sum = plus(x, u.0)?;  let w = larger(0, sum);  Ok((w, larger(w, u.1)))
}

compiled : run (erase (term c)) (code A x) ≡ images B (go c x)      -- 对每个 c 与 x，只证一次
```

- 右边 `images B (some y) = some [code B y]`，`images B none = none`：结果就是唯一的像，溢出时两边一起失败。
- 所以对 `linear` 证明过的性质直接适用于编译后的代码，`segment_sum` 的 contract 没有改。
- `Λ (r ⊔ s) ≫ est geq` 编译成 `max`，不建集合。有多个像的程序还不能编译，仍用 `eval`。
- *`linear` 的 `A ⇀ B` 项、Rattle 代码与循环的证明现在是手写的*；由生成器写出是下一步。#todo

#tbl(c-run, (auto, 1fr, 1fr), ([个数], [解释], [编译]),
  [100], [85 µs], [0.078 µs],
  [1000], [815 µs], [0.76 µs],
  [30000], [25382 µs], [22.5 µs],
)

实测，单核，`--unproved` 编译；编译版是 1000 次的平均。

== 解释与按列

#tbl(c-run, (auto, 1fr, 1fr), ([], [解释 #done], [按列 #todo]),
  [单位], [一个输入值 → 它的像的列表], [一张表 → 一张表],
  [数据], [`Value`：每个节点一次分配], [列：连续的 `i64`],
  [代码], [`eval` 遍历 `Tm`，对每个值解释一次], [`eval` 遍历 `Tm` 一次，每个节点调用 kernel 处理整列],
  [无限关系（`≤` `succ`）], [给定输入就能算], [rel 的 `lazy` 与 `Known`：由上下文给出边界],
)

表的规范仍用同一个 `den`。设 `rows T` 是表 `T` 的 (键, 值) 对，按列执行的 contract 是：

```
(k, y) ∈ rows (gen t T)   ⟺   ∃ x. (k, x) ∈ rows T  ×  den t x y
-- 例：T = {(0, 3), (1, 5)}，t = 𝟙 ⊔ lit 0      gen t T = {(0, 0), (0, 3), (1, 0), (1, 5)}
```

所以换执行方式时，§4 的定律与推导都不用改。`eval` 留作对照：两者由同一个 `den` 绑定。

= 列与 kernel #todo

== 列的布局

#tbl(c-run, (auto, 1fr, 1fr), ([对象], [列], [例]),
  [`atom t`], [一列 code], [`3 5 8`],
  [`A ⊗ B`], [两组列并排], [`(3, 1) (5, 0)` 存成 `3 5` 与 `1 0`],
  [`A ⊕ B`], [tag 列加两边各自的列；`one ⊕ atom` 只用一列，null 在带内], [],
  [`L A` `P A`], [`lo` `hi` 两列，指向共享的 payload], [`[3, 5] [8]` 存成 `lo = 0 2`，`hi = 2 3`，payload `3 5 8`],
  [`fix F`], [同数组，payload 是先序排列的节点行，§8], [],
)

- *列是唯一的存储*，含义由一个函数给出：`cell c i : Val`，第 `i` 格读成的值。每个 kernel 的 contract 只说 `cell`。
- *用 `lo` `hi`，不用 `starts`*：格可以重叠并共享 payload，长 `n` 的数组的全部前缀是 `n` 个区间，不是 `n²/2` 个元素的副本。
- *不变量是类型的一部分*：`lo ≤ hi ≤` payload 长度写成 `ghost` 字段，读写都不需要再检查边界。

== 编码：foR（分块 frame of reference）

一块存 $b = min$、宽度 $w = "bitwidth"(max − min)$ 与 $2^"lg"$ 个 $w$ 位的偏移。例：`100 105 103` 存成 `b = 100`，`w = 3`，偏移 `0 5 3`。
格式沿用 rel 的 `Coc.planBlock`。

#tbl(c-rs, (auto, 1fr, 1fr), ([步], [内容], [要证明的]),
  [1], [`encode` `decode` `get(i)`], [`decode (encode xs) ≡ xs`；`get(i)` 是第 `i` 个元素。难点：偏移可以跨两个 64 位字，写一个不能改动别的],
  [2], [kernel 只经 `get(i)` 读列], [与编码无关，只说第 `i` 个元素是什么],
  [3], [逐个换成直接在块上计算], [与第 2 步的 kernel 结果相同],
)

== kernel

#tbl(c-rs, (auto, auto, 1fr), ([kernel], [层], [contract 说什么]),
  [`scan`], [原语], [分段前缀折叠：第 `i` 个输出是本段到 `i` 为止的折叠；整数溢出时返回错误与行号],
  [`scatter`], [原语], [`out[ix[i]] = e[i]`；同一位置用 `add` `max` `or` `last` 合并],
  [`gather`], [优化], [`out[i] = e[ix[i]]`],
  [`asc`], [优化], [输出升序，且是输入的一个排列；稳定],
  [`seen`], [优化], [对有序的行给出组数、每行组号、每组首行],
)

- rel 的融合 kernel（`bitrows` `join1`）等有测量后再加，规则照旧：配一条“等于上层运算的复合”的定理。
- rel 里“每个优化等于原语的复合”是 Lean 定理，Rust 是否照做靠测试；这里两件事由同一个 contract 说完。

== allegory 运算 → kernel

#tbl(c-sem, (auto, 1fr), ([运算], [由哪些 kernel 复合（同 rel）]),
  [`R°`], [交换键与值两组列，无 kernel],
  [`R ⊔ S`], [拼接 → `asc` → `seen`，取每组首行],
  [`R ⊓ S` `R − S`], [带来源标记拼接 → `asc` → `seen` → 每组对标记做 `scan`],
  [`R ≫ S`], [中间列无重复：`scatter` `gather`；有重复：两侧 `asc` `seen`，组内展开],
  [`Λ R`], [`asc` → `seen`，由组号与首行得 `lo` `hi`],
  [`∋` `elems`], [由 `lo` `hi` 展开 → `gather`],
  [`⦇S │ E⦈ʳ`], [从末尾起每轮取各格的一个元素，跑一次步骤；轮数是最长格的长度],
  [`plus` 等算术、`≤`], [一次 `scan`，带溢出测试],
)

= 目录与分层

#tbl(c-syn, (auto, auto, 1fr), ([目录], [状态], [内容]),
  [`rel/specs/`], [#done], [`Values`（`Val`、次序）、`Relations`（运算符）、`Untyped`（`Tm` `den` `run`）、`Typed`（`Obj` `⟶` `erase`）、`Native`（`El` `⇀` `go`）],
  [`rel/lemmas/`], [#done], [`Meaning`（`exact`）、`Native`（`compiled`）、`Typed`（像留在 `B` 里）、`Laws` `Folding` `Largest`（§4）],
  [`rel/src/`], [#done], [Rattle：`Tm`、`eval`、`Program`、`Element`、`native`（编译后代码调用的运算）],
  [`mss/programs/`], [#done], [程序，只写在 AnTT 里；Rattle 源码与证明由生成器写出],
  [`mss/`], [#done], [最大段和是什么、推导、入口 `segment_sum`],
  [`column/`], [#todo], [列、foR、kernel；只依赖 `rel/specs/Values`],
)

*检查*：`bazel build //rel //mss/programs:mss_programs //mss` 通过，就是全部 contract 与定理成立。每做完一块，再故意写错几处，确认 build 会拒绝。

= `fix F`：多项式函子的初始代数 #todo

沿用 rel：`PF ::= 1 | A | X | PF+PF | PF×PF`，数据类型是 `α : F(fix F) ⟶ fix F`，`⦇h⦈` 把每个构造子换成 `h` 的一支。

#tbl(c-syn, (auto, auto, auto, 1fr), ([数据类型], [F], [α], [例]),
  [自然数], [`1 + X`], [`[zero, succ]`], [`(+m) = ⦇m, succ⦈`],
  [cons list], [`1 + A×X`], [`[nil, cons]`], [现有的 `⦇S │ E⦈ʳ`；`L A` 不另设 `fix`],
  [tip tree], [`A + X×X`], [`[tip, bin]`], [`⦇𝟙, plus⦈` 求叶的和],
  [node tree], [`1 + X×A×X`], [`[null, node]`], [],
)

- *规范*：一棵树就是一个 `Val`，`has (fix F) v` 对 `v` 递归。
- *列*：先序排列的节点行，每行是深度 `d` 与形状。例 `bin(bin(tip 3, tip 4), tip 5)`：

```
i  tag  A  d        ⦇𝟙, plus⦈ 自最深层向上：
0  bin  ·  0        层 2  节点 2 3    3  4
1  bin  ·  1        层 1  节点 1 4    3 + 4 = 7；5
2  tip  3  2        层 0  节点 0      7 + 5 = 12
3  tip  4  2
4  tip  5  1
```

- *要证明的*：先序行读回的 `Val` 就是那棵树。rel 把“合法的先序行”当作含义；这里它是 `ghost` 不变量，读入文件时检查一次。

= 次序

#tbl(c-syn, (auto, 1fr, 1fr), ([步], [做什么], [完成的标志]),
  [0], [生成器写出 `A ⇀ B` 项、Rattle 代码与循环的证明], [`linear` 的手写版被生成版替换，`build` 通过],
  [1], [扩展 `Obj`：`⊕`、`fix F`、`atom t`，连同 `Val` `has` `eval`], [一个对树折叠的程序，contract 成立],
  [2], [`column`：foR 的 `encode` `decode` `get`], [`decode (encode xs) ≡ xs`],
  [3], [`scan` `gather` `scatter` `asc` `seen`，经 `get(i)` 读列], [每个 kernel 的 contract],
  [4], [按列执行的 `gen`], [§5 的 contract；`mss` 与 `eval` 结果相同，并测速],
  [5], [其余运算符：`°` `⊓` `−` `\` `/` `μ`], [各自的 `exact` 与 rel 的定律],
  [6], [kernel 直接在块上计算；文件读写], [与第 3 步结果相同，再与 rel 比速度],
)

0 之后先做 1：`Obj` 决定每种值有哪些列，先做列的话，加 `⊕` 与 `fix F` 时布局要重改。
