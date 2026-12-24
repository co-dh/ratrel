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
    #set text(8pt, fill: gray.darken(20%)); ratrel 架构 #h(1fr) 2026-12-23 ],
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
  #v(2pt) #text(11pt, fill: gray.darken(30%))[用 Rattle 与 AnTT 重写的 Rel：从 allegory 语法，到语义，到有证明的编译与 kernel] \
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
    node((4, 0), [*Rattle 类型* \ #text(8pt)[编译出的代码]], ..bx(c-rs, none)),
    edge((0, 0), (4, 0), "-|>", stroke: c-rs, bend: 24deg, [`tools/compile.sh`], label-side: left),
    edge((3, 0), (4, 0), "<|-|>", stroke: c-rs, [contract], label-side: left),
  ),
  caption: [三角形交换：`run t x` 给出的列表，成员恰好是 `den t` 与 `x` 相关的值，定理 `exact`。`tools/compile.sh` 把程序切成块，每块是一个 Rattle 类型，由 contract 绑定到 `run`。#done],
)

#tbl(c-syn, (auto, auto, 1fr), ([名字], [全称], [是什么]),
  [`A ⟶ B`], [typed program], [带类型的程序。类型不对的程序写不出来],
  [`Tm`], [term], [同一个程序去掉类型。只在规范与证明里出现，运行时没有它],
  [`Val`], [value], [所有对象共用的值：`one` `int` `pair` `nil` `cons`],
  [`den t`], [denotation], [程序的含义：`Val × Val` 上的谓词，即 rel 的 `Tm.den`],
  [`run t x`], [images（规范）], [AnTT 里的列表函数：`x` 的全部像；整数和放不进 `i64` 时是 `none`],
  [`table t`], [pairs（规范）], [AnTT 里的列表函数：有限关系的全部 (键, 值) 对；列不出来时是 `none`],
)

= 与 rel 的对照

#tbl(c-sem, (auto, 1fr, 1fr), ([部分], [rel（Lean + Rust）], [ratrel（AnTT + Rattle）]),
  [程序的写法], [Lean 定义，由 `#rel_compile` 读成 `Tm`], [`A ⟶ B` 的项，本身就是语法树，不需要读取器],
  [语义与定律], [`Rel/Core`，用 Mathlib，公理 `propext` `Quot.sound` `Classical.choice`], [`Relations` `Laws` `Folding`，自己写，不加公理],
  [kernel], [Rust，经 `@[extern]` 调用；是否等于 Lean body 只有测试], [Rattle，由 contract 证明等于规范],
  [运行代码不得碰规范], [run-only linter 检查], [语言本身区分 `ghost` 与可执行代码],
  [执行方式], [一个求值器遍历 `Tm`，整张表一起算，按列存], [没有求值器：每个程序编译成 Rattle 类型。两种机器：`code` 在值上，`codecol` 在列上，§5],
  [运算符的优先级], [受 Mathlib 限制], [`≫` `⊔` 同一优先级，从左到右],
  [溢出], [没有像，运行报错], [相同：`den plus` 没有像，编译出的代码返回溢出错误],
)

#card(c-rs, [换成 Rattle 得到了什么])[
  rel 的证明到 Lean 定义为止，Rust 是否照做只能测试。ratrel 的 contract 是对 Rattle 代码的证明，
  Rattle 的后端定理再把它带到可执行文件（只对没有外部代码的程序）。\
  *仍要信任的*：contract 与规范写得对；Rattle 前端把源码译成 MIR（中间表示）的正确性；AnTT 的 kernel；操作系统与硬件。
  完整列表在 Rattle 的 `docs/THREAT_MODEL.md`。\
  *不保证的*：栈或堆用尽时程序仍会中止。
]

= 对象 `Obj` 与值 `Val`

`Obj` 仍是归纳类型。`El`、`code`、`has`（以后还有列布局）都对 `Obj` 递归，而 AnTT 的函数不能对 `Type` 分情况：`ℤ` 与 `ℤ × ℤ` 等势，由 univalence 是相等的类型，所以没有函数能给前者 1 列、给后者 2 列。编译按程序的构造子分派，不按 `Obj`。

#tbl(c-syn, (auto, auto, 1fr, auto), ([rel 的构造子], [ratrel], [含义], [状态]),
  [`one`], [`one`], [终对象，一个值], [#done],
  [`atom t`], [`atom t`], [原子：`i64`（写作 `long`）、`u1`、`char`、`f64`、`sym`、`date` 等], [#done],
  [`prod a b`], [`A ⊗ B`], [积], [#done],
  [`arr b`], [`L A`], [数组，次序与重数是值的一部分], [#done],
  [`set b`], [`P A`], [有限集合，存为严格升序的列表], [#done],
  [`sum a b`], [`A ⊕ B`], [和。null 是 `one ⊕ A`], [#done],
  [`fix F`], [`fix F`], [多项式函子的初始代数：树，§8], [规范 #done],
  [`nonEmpty` `vec` `bag`], [`L⁺` `vec n` `Bag`], [数组多一个条件：不空、长 `n`、次序不计], [规范 #done],
)

== 每个 `Obj` 有原生类型；`Val` 只用来说明含义

`El : Obj → Type` 就是 rel 的 `.El`，与编译后代码用的类型对应。`code A : El A → Val` 给出它代表的值：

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
- *运行时*：编译后的代码不建 `Val`，它只出现在证明里。`rel` 的指针树 `Value` 只用来交接一张表（`rel::Table`）。

== Rattle 一侧的类型

```
pub trait Data { ghost view: { Self → Val }; ... }         // i64、(A, B)、List<A>、Set<A>、Sum<A, B> …

pub trait Code<A: Data> {                                  // 从 A 出发的一个编译好的程序
    type To: Data;
    ghost word: { Self → Tm };                             // 这个类型是哪个程序
    fn run(&self, x: &A) -> Result<Few<Self::To>, Failed>
        ensures ok  { ... Gives (run (word self.now) (view x.now)) (map view ys) }   // 像：不多也不少
        ensures err { (e : _) → result ≡ Err (Undefined e) → Fails (run (word self.now) (view x.now)) }
}
```

- 输入类型不对的 `run` 不能编译。`ghost` 字段只在证明里存在，运行时不占空间。
- 失败有两种：`Undefined` 是程序自己没有答案（溢出），这时规范也没有；`Room` 是内存不够，与程序无关。
- `codecol` 的 trait 是 `Rows`：同一个 `word`，但 `run` 收一整列，§5。

= 语法：带类型的项 `A ⟶ B`

#tbl(c-syn, (auto, 1fr, 1fr), ([组], [构造子 #done], [由它们定义，或没有]),
  [allegory], [`𝟙` `≫` `⊔` `⊓` `°`（converse） `dom`], [定义：`⊤` `ran`],
  [division、补], [`-`；`div V R S` 是 `R° \ S ⊓ V`，`V` 列出候选], [没有不设界的 `\` 与 `/`：程序列不出全部候选],
  [积、和], [`π₁` `π₂` `⟨R │ S⟩`（rel 的 `⟨R, S⟩`），`inl` `inr`], [定义：`junc`（rel 的 `[R, S]`）],
  [power], [`Λ` `∋` `elems` `est`], [—],
  [递归], [`⦇S │ E⦈ʳ`：右折叠，步骤读 `(x, acc)`，即 rel 的 `⦇e, S⦈ʳ`；左折叠 `⦇S │ E⦈`；`loop` `loopʳ` `nu`], [定义：`least`，即轮数有界的 `μ`。没有：`hylo` `α`],
  [数据、原子], [`lit v` `tab v` `plus` `minus` `geqAt` `ltAt` `range`；其余算术与转换是 `op w`], [定义：`geq` `lt` 等，各取一种原子],
  [列表、次序], [`cons` `at` `splitAt` `last` `asc`], [定义：`snoc` `reverse` `iasc` 等],
  [绑定], [`app`：把作为值的关系用在一个输入上], [输入表是 AnTT 函数的参数],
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

== 把程序编译成 Rattle #done

`tools/compile.sh` 用 AnTT 把 `erase linear` 切成块（`code/specs/Pieces.antt`），每块只有几个构造子，写成一个有名字的 Rattle 类型，同时写出它的 contract 与证明。`linear` 切成 6 块（这里省去了对象）：

```
W0 = Comp (Lam (Join (Lit 0) Plus)) (Est Geq)              -- oplus
W1 = Comp (Both Outl (Comp Outr Outl)) W0                  -- w
W4 = Lam (Join W1 (Comp Outr Outr))                        -- Λ (w ⊔ earlier)
W5 = Both W1 (Comp W4 (Est Geq))                           -- grow
W6 = Foldr (Comp (Lit 0) (Both Id Id)) W5                  -- ⦇ zero ≫ ⟨ 𝟙 │ 𝟙 ⟩ │ grow ⦈ʳ
W7 = Comp W6 Outr                                          -- linear

pub struct W6;
impl Code<List<i64>> for W6 {
    type To = (i64, i64);
    ghost word = { λ _. specs.linear-w6 };                 // 这一块是哪个 Tm
    fn run(&self, x: &List<i64>) -> Result<Few<(i64, i64)>, Failed> { runs!(...).run(x) }
}
```

- *每个包一个 crate*：`rel_code` 把 `X/programs` 里点名的程序写进 `X/code`（在值上）或 `codecol/X`（在列上）。
- *为什么切块*：没有名字的类型嵌套越深，检查它的时间按指数增长。
- *脚本不在信任范围内*：最后的类型 `linear` 的 contract 写着 `erase programs.linear`，脚本写错了项或类型，`bazel build` 会拒绝。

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

#tbl(c-run, (auto, 1fr, 1fr), ([个数], [mss（问题本身）], [scan（带集合）]),
  [20], [15 µs], [2 µs],
  [40], [100 µs], [7 µs],
)

两列都由 `tools/compile.sh` 编译，`//mss_demo` 实测（`--unproved` 编译，3 次中最快的一次，机器上同时有别的任务）。`linear` 的时间在 §5。

= 执行：两种机器 #done

没有解释 `Tm` 的代码。同一个脚本为两种机器切块，块的类型不同，规范相同：

#tbl(c-run, (auto, 1fr, 1fr), ([], [code：在值上], [codecol：在列上]),
  [单位], [一个输入值 → 它的像], [一列输入 → 每行的像；一张表 → 一张表],
  [数据], [`i64`、二元组、`List` `Set` `Sum`], [`relcol` 的 `Col`：连续的 `i64`，明文或压缩],
  [代码], [每个构造子一个类型，单态化后就是循环], [每个构造子一个类型；有专用 kernel 的几个构造子合成一个，如 `Sums` `Count` `Reverse`],
  [输入表], [没有：程序是闭的], [程序的参数，写作 `P/frame`，运行时给出列],
  [有限关系的对], [闭的关系：每个进程算一次，留在 `static` 里], [由输入表算出的关系：每次运行算一次，留在这次运行的 `Run` 里],
)

两种机器的 contract 说的都是规范 `run` 与 `table`。按列时，第 `i` 行的像是 `ys` 里从 `ends[i]` 到 `ends[i + 1]` 的一段：

```
run t (at xs i)  ≡  some (range (at ys) ends[i] (ends[i + 1] − ends[i]))          -- 对每个 i < size xs
-- 例：t = 𝟙 ⊔ lit 0，xs = 3 5      ends = 0 2 4，ys = 3 0 5 0
```

`run` 又由定理 `exact` 绑定到 `den`，所以换机器时，§4 的定律与推导都不用改。

== 单值的程序写成 `A ⇀ B` #done

每个输入至多一个输出的程序还可以写成 `A ⇀ B`，编译成机器整数上的循环，不经过像的列表。`term` 还原成原来的 `A ⟶ B`，`go` 是代码计算的函数。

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
- `Λ (r ⊔ s) ≫ est geq` 写成 `max`，不建集合。
- `A ⇀ B` 的项手写在 `X/programs/specs/Native.antt`，`tools/programs.sh` 由它写出 Rattle 类型，类型的零件在 `compiled/`。
- 弹栈（`popped`）与树（`null` `fork`）只有 `⇀` 有，`A ⟶ B` 里没有对应的项。

#tbl(c-run, (auto, 1fr, 1fr), ([个数], [linear，由 code], [linear，写成 A ⇀ B]),
  [100], [5 µs], [0.070 µs],
  [1000], [41 µs], [0.77 µs],
  [30000], [1199 µs], [22.3 µs],
)

`//mss_demo` 实测，单核，`--unproved` 编译，机器上同时有别的任务；第二列只跑一次，第三列是 1000 次的平均。

= 列与 kernel

这一节是动手前的设计。现在 `relk` 有压缩的列与它的 kernel，`relk_sort` `relk_agg` 有排序、分组、扫描与折叠，`relcol` 有整列上的运算，contract 都已证明 #done。与设计不同的地方以 `doc/kernels.md` 为准，例如列表的列只存 `ends`，不存 `lo` `hi`。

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
  [`rel/specs/`], [#done], [`Values`（`Val`、次序）、`Relations`（运算符）、`Untyped`（`Tm` `den` `run` `table`）、`Typed`（`Obj` `⟶` `erase`）、`Native`（`El` `⇀` `go`）],
  [`rel/specs/Lemmas/`], [#done], [`Meaning`（`exact`）、`Native`（`compiled`）、`Typed`（像留在 `B` 里）、`Laws` `Folding` `Largest`（§4）],
  [`rel/src/`], [#done], [Rattle：`Value` `Element` `Table`，以及程序调用的词（算术、转换）],
  [`code/` `codecol/`], [#done], [两种机器：每个构造子的类型与 contract],
  [`compiled/`], [#done], [`⇀` 的词],
  [`relk*/` `relcol/`], [#done], [列、压缩、kernel；整列上的运算],
  [`tools/`], [#done], [`compile.sh` 把程序切块，写成 `code` 或 `codecol` 的类型；`programs.sh` 写 `⇀` 的类型],
  [`X/programs/`], [#done], [程序，只写在 AnTT 里，连同它们就是 rel 的关系的证明],
  [`X/code/` `codecol/X/`], [#done], [只有 `BUILD.bazel`：点名要编译的程序，其余由 `compile.sh` 写出],
  [`mss/`], [#done], [最大段和是什么、推导、入口 `segment_sum`],
)

*检查*：`bazel build //rel //code //mss/programs:mss_programs //mss/code:mss_code //mss` 通过，就是全部 contract 与定理成立。每做完一块，再故意写错几处，确认 build 会拒绝。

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

#tbl(c-syn, (auto, 1fr, 1fr, auto), ([步], [做什么], [完成的标志], [状态]),
  [0], [脚本把程序切块，写出 Rattle 类型与证明], [`linear` 由脚本写出，`build` 通过], [#done],
  [1], [扩展 `Obj`：`⊕`、`atom t`，连同 `Val` `has`], [用到它们的程序，contract 成立], [#done],
  [2], [foR 的 `encode` `decode` `get`], [`decode (encode xs) ≡ xs`], [#done],
  [3], [`scan` `gather` `scatter` 与排序、分组，经 `get(i)` 读列], [每个 kernel 的 contract], [#done],
  [4], [按列执行的机器 `codecol`], [§5 的 contract], [#done],
  [5], [其余运算符：`°` `⊓` `-` `div` `nu`], [各自的 `exact` 与 rel 的定律], [#done],
  [6], [kernel 直接在块上计算；文件读写], [与经 `get(i)` 的结果相同；与 rel 比速度，见 `doc/performance.md`], [#done],
  [7], [`fix F` 的机器类型与折叠，§8], [一个对树折叠的 `A ⟶ B` 程序，contract 成立], [#todo],
)
