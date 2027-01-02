# 弄懂中心化编码（-0.5 / +0.5）的思考记录
# Learning Notes: Deviation (Centre) Coding (-0.5 / +0.5)

准备 2×2 设计的线性混合效应模型（LMM）时，卡在了中心化编码（deviation coding）上。记录从没看懂到想通的几个关键节点。

*While preparing a linear mixed model (LMM) for a 2×2 design, I got stuck on deviation coding. These notes record the key steps from confusion to understanding.*

## 1. 一开始卡在哪 / Where I got stuck

术语和公式一堆：偏差编码、和编码、主效应、参考水平。没看懂为什么要把类别编成 `-0.5` 和 `+0.5`，而不是软件默认的 `0` 和 `1`。

*A pile of terms and formulas: deviation coding, sum coding, main effects, reference levels. I could not see why categories should be coded as `-0.5` and `+0.5` instead of the software default `0` and `1`.*

## 2. 后来怎么想通的 / How it clicked

抛开术语，核心只有一句话：

*Setting the terminology aside, the core idea is one sentence:*

**电脑看不懂文字，跑模型前要把类别换成数字；而当模型里同时有交互项时，软件每次汇报某个变量的效果，都会把另一个变量按在 `0` 的位置来算。**

***Computers cannot read text, so categories must be turned into numbers before fitting a model. And when the model contains an interaction, every effect the software reports is computed with the other variable held at `0`.***

所以 `0` 放在哪，决定了软件给你看哪一段数据：

*So where `0` sits decides which slice of the data the software shows you:*

- 用 **`0` / `1`**：`0` 刚好是低水平那一组。软件报另一个变量的差异时，只算了低水平那一半数据（简单效应），不是总体平均。
- 用 **`-0.5` / `+0.5`**：`0` 刚好卡在正中间，代表两个水平的平均。软件报出来的才是总体平均差异（主效应）。

- *With **`0` / `1`**: `0` is exactly the low-level group. The reported difference uses only that half of the data (a simple effect), not the overall average.*
- *With **`-0.5` / `+0.5`**: `0` sits exactly in the middle, representing the average of the two levels. What the software reports is the overall average difference (the main effect).*

心算例子（低水平时 A2 比 A1 少 `1`，高水平时 A2 比 A1 多 `1`）：

*A mental-arithmetic example (at the low level A2 is `1` below A1; at the high level A2 is `1` above A1):*

- 拉通平均，A2 和 A1 其实差 `0`。
- `0/1` 编码：软件只在低水平（`0`）看了一眼，报 `-1`。
- `-0.5/+0.5` 编码：软件在正中间（`0`）看，报 `0`；交互项同时提醒两边方向不同，接着再拆开看简单效应。

- *Averaged overall, A2 and A1 actually differ by `0`.*
- *`0/1` coding: the software looks only at the low level (`0`) and reports `-1`.*
- *`-0.5/+0.5` coding: the software looks at the middle (`0`) and reports `0`; the interaction term flags that the two sides go in opposite directions, and simple effects can then be examined separately.*

## 3. 为什么是 -0.5 / +0.5，不是 -1 / +1
## Why -0.5 / +0.5 and not -1 / +1

`-0.5` 到 `+0.5` 的距离正好是 `1`，系数直接等于完整的均值差，不用再乘以 2。`-1` 到 `+1` 距离是 `2`，系数会被砍半，读表容易看错。

*The distance from `-0.5` to `+0.5` is exactly `1`, so the coefficient equals the full mean difference with no need to multiply by 2. From `-1` to `+1` the distance is `2`, so the coefficient is halved and easy to misread.*

## 4. 追问：为什么程序会自动报 0 的位置
## Follow-up: why does the software report the effect at 0?

不是软件的癖好，而是**任何数乘以 `0` 都会消失**。把带交互项的式子合并同类项：

*It is not a quirk of the software; it is because **anything multiplied by `0` disappears**. Collecting terms in the model with an interaction:*

```
y = b0 + b1*A + b2*B + b3*(A*B)
  = b0 + b2*B + (b1 + b3*B)*A
```

有交互时，A 的差距 `(b1 + b3*B)` 会跟着 B 变。但回归表一行只能印一个固定数字 `b1`，只有把 `B = 0` 代进去，`b3*0` 归零消失，才只剩 `b1`。

*With an interaction, the A difference `(b1 + b3*B)` changes with B. But one row of a regression table can only print one fixed number, `b1`. Only by substituting `B = 0` does `b3*0` vanish, leaving just `b1`.*

## 5. 代码上怎么落地 / Putting it into code

不用去 Excel / CSV 原表里改数字，原表照常留可读文字。编码写在 R 脚本里：读入数据之后、`lmer()` 之前。

*There is no need to edit numbers into the Excel / CSV source file; keep readable text there. Put the coding in the R script, after reading the data and before `lmer()`.*

**写法一：`factor()` + `contrasts()`（更推荐；拼错字会变 `NA`，更容易发现）**

***Option 1: `factor()` + `contrasts()` (preferred; typos become `NA` and are easy to spot)***

```r
df$factor_a <- factor(df$factor_a, levels = c("A1", "A2"))
df$factor_b <- factor(df$factor_b, levels = c("Low", "High"))

table(df$factor_a, useNA = "ifany")
table(df$factor_b, useNA = "ifany")

contrasts(df$factor_a) <- c(-0.5, 0.5)
contrasts(df$factor_b) <- c(-0.5, 0.5)
```

**写法二：直接生成数值列**

***Option 2: create numeric columns directly***

```r
df$a_c <- ifelse(df$factor_a == "A2", 0.5, -0.5)
df$b_c <- ifelse(df$factor_b == "High", 0.5, -0.5)
```

写法二简单，但拼错字会被 `ifelse` 静默归到 `-0.5` 那边，不报错。正式分析用写法一，跑之前先 `table()` 检查有没有 `NA`。

*Option 2 is simpler, but a typo is silently assigned to the `-0.5` side by `ifelse` with no error. Use Option 1 for real analyses, and check for `NA` with `table()` before fitting.*
