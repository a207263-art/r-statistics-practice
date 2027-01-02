# R 统计练习 / R Statistics Practice

学习心理学研究统计分析时写的 R 推断统计练习脚本和笔记。

*Practice scripts and notes for inferential statistics in R, built while learning statistical analysis for psychology research.*

## 内容 / Contents

- `inferential_statistic.R` — 小型示例数据上的独立样本 t 检验流程（control vs. treatment，每组 n = 5）：
  - 按组描述统计（n、mean、SD）
  - 方差齐性 Levene 检验（装了 `car` 才跑）
  - Welch 独立样本 t 检验（`t.test(..., var.equal = FALSE)`）
  - 效应量 Cohen's d（`rstatix`，带手动计算兜底）
  - 箱线图 + 原始数据点抖动图（`ggplot2`）

  脚本里的数据是示例数据，不是真实研究数据。

  *`inferential_statistic.R` — independent-samples t-test workflow on a small example dataset (control vs. treatment, n = 5 per group): descriptive statistics by group (n, mean, SD); Levene's test for homogeneity of variance (via `car`, if installed); Welch's independent-samples t-test (`t.test(..., var.equal = FALSE)`); effect size Cohen's d (via `rstatix`, with a manual fallback); boxplot with jittered raw data points (`ggplot2`). The dataset in the script is illustrative example data, not real research data.*

- `deviation-coding-notes.md` — 中心化编码（-0.5 / +0.5）学习笔记：2×2 设计带交互项的线性混合模型里，为什么 0 的位置决定系数是主效应还是简单效应，以及 R 里怎么设 contrasts。

  *`deviation-coding-notes.md` — personal learning notes on deviation (centre) coding (-0.5 / +0.5) for 2x2 designs with interactions in linear mixed models: why the position of 0 decides whether a coefficient is a main effect or a simple effect, and how to set the contrasts in R.*

- `lmm-learning-notes.md` — 线性混合效应模型（LMM）学习笔记：固定效应、随机截距/斜率、交互项、读输出、不收敛/奇异拟合的处理、报告模板。

  *`lmm-learning-notes.md` — learning notes on linear mixed-effects models: fixed effects, random intercepts and slopes, interactions, reading output, handling non-convergence and singular fits, and a reporting template.*

## 环境要求 / Requirements

R，装 `dplyr` 和 `ggplot2`。可选：`readr`（导出 CSV）、`car`（Levene 检验）、`rstatix`（Cohen's d）。

*R with `dplyr` and `ggplot2`. Optional: `readr` (CSV export), `car` (Levene's test), `rstatix` (Cohen's d).*

## 开发说明 / Note on development

这些脚本和笔记在 AI 辅助下写成（vibecoding），由作者检查并运行。

*These scripts and notes were written with AI assistance (vibecoding) and reviewed and run by the author.*
