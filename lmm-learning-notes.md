# 线性混合模型学习笔记 / Notes on Linear Mixed-Effects Models

学习笔记。重复测量数据里，同一个被试完成很多个试次。普通回归把每个试次当成独立观察，会低估标准误。LMM 是处理这类数据的标准做法。

Learning notes. In repeated-measures data, each participant completes many trials. Ordinary regression treats every trial as independent, which underestimates standard errors. LMMs are the standard tool for this kind of data.

## 基本想法 / The basic idea

LMM 同时估计三件事：群体平均规律（固定效应）、个体差异（随机截距和随机斜率）、试次层面的误差（残差）。

An LMM estimates three things at once: the average pattern across people (fixed effects), individual differences (random intercepts and slopes), and trial-level error (residuals).

嵌套关系长这样 / The nesting looks like this:

```text
participant 被试
├── trial 1 试次 1
├── trial 2 试次 2
└── ...
```

## 固定效应 / Fixed effects

固定效应是所有人共享的平均规律。连续变量的系数是斜率：练习时间每多 1 小时，成绩平均多 4 分。分类变量的系数是组间差异：高标签条件比低标签条件平均高多少分。它不是"每增加一个单位"。

Fixed effects describe the average pattern shared by everyone. For a continuous predictor, the coefficient is a slope: one more hour of practice, four more points on average. For a categorical predictor, the coefficient is a group difference: how much higher the high-label condition is than the low-label condition. It is not a per-unit change.

## 随机截距和随机斜率 / Random intercepts and slopes

随机截距：每个人的起点不同。平均起点 60 分，有人 68，有人 55。

Random intercept: people start at different points. The average start is 60; one person starts at 68, another at 55.

```r
(1 | participant_id)
```

随机斜率：每个人受预测变量影响的程度不同。平均每练习 1 小时提高 4 分，有人提高 3 分，有人只提高 1 分。

Random slope: people differ in how strongly a predictor affects them. Practice helps by 4 points per hour on average, but by 3 for one person and only 1 for another.

```r
(1 + practice_time | participant_id)
```

这个写法还估计截距和斜率的相关：起点高的人，进步是更快还是更慢。不想估计相关时用两个竖线。

This form also estimates the correlation between intercept and slope: do people who start higher improve faster or slower? Use two bars to skip that correlation.

```r
(1 + practice_time || participant_id)
```

## 交互项 / Interactions

交互项回答：一个变量的效应，会不会因为另一个变量而改变。两个分类变量的交互，就是"一个因素的组间差异在另一个因素的不同水平下是否不同"。

An interaction asks whether the effect of one variable changes across levels of another. With two categorical variables, it asks whether the group difference for one factor differs across levels of the other.

在我的研究里，主模型是 / In my study, the main model is:

```r
G ~ source * reliability + (1 + reliability | participant)
```

source 是组间变量（人类建议 vs AI 建议），reliability 是组内变量（高标签 vs 低标签）。交互项检验可靠性标签的效应是否因来源而不同。随机斜率允许每个人对标签的敏感度不同。

Source is between-subjects (human vs AI advice); reliability is within-subjects (high vs low label). The interaction tests whether the label effect differs by source. The random slope lets each person differ in label sensitivity.

## 读输出 / Reading the output

```r
library(lmerTest)  # lmer 本身不给 p 值 / plain lmer does not report p-values
model <- lmer(score ~ practice_time + (1 + practice_time | participant_id), data = df)
summary(model)
```

Fixed effects 部分看 Estimate、Std. Error、t value 和 p value。p 值来自 Satterthwaite 自由度近似，写论文时要说明。

In the fixed effects table, read the estimate, standard error, t value, and p value. The p values use the Satterthwaite approximation for degrees of freedom; report that in a paper.

Random effects 部分看方差和标准差。标准差是方差的平方根，单位和原始数据一致，更好解释：随机截距标准差表示起点分散到什么程度，随机斜率标准差表示变化速度分散到什么程度。

In the random effects table, read variances and standard deviations. The SD is the square root of the variance and shares the units of the data, so it is easier to interpret: the random-intercept SD shows how spread out starting points are; the random-slope SD shows how spread out rates of change are.

Estimate 是原始单位的效应，Cohen's d 是标准化效应。LMM 里算 d 时必须说明用的是哪个标准差，残差、随机截距还是总方差，结果差别很大。

The estimate is in raw units; Cohen's d is standardized. With an LMM, say which SD went into d — residual, random intercept, or total — because the answer changes a lot.

## 收敛和奇异拟合 / Convergence and singular fits

收敛只说明优化器找到了一组稳定参数，不说明模型是对的。

Convergence only means the optimizer found stable parameter values. It does not mean the model is right.

Convergence warning：没找到稳定最优解。Singular fit：算完了，但某个随机方差接近 0，随机结构可能比数据能支持的更复杂。

A convergence warning means no stable optimum was found. A singular fit means the model finished, but some random variance is near zero; the random structure may be more complex than the data can support.

## 不收敛时怎么办 / When it does not converge

我按这个顺序处理 / My order of fixes:

1. 查数据：缺失、异常值、编码、每个被试的试次数。Check the data: missing values, outliers, coding, trials per participant.
2. 缩放或中心化变量。很多不收敛是量纲问题。Rescale or centre predictors. Many convergence problems are scaling problems.
3. 增加迭代次数，换 bobyqa 优化器。Raise the iteration limit and switch to the bobyqa optimizer.
4. 去掉截距和斜率的相关，用 `||`。Drop the intercept–slope correlation with `||`.
5. 只保留随机截距。Keep only the random intercept.

简化规则最好在预注册里提前写好，不要看到结果再挑模型。

Write the simplification rules into the preregistration. Do not pick the model after seeing the results.

## 报告模板 / Reporting

> A linear mixed-effects model was fitted with source, reliability, and their interaction as fixed effects, and random intercepts and reliability slopes by participant. The interaction was significant, b = ..., SE = ..., p = ..., indicating that the reliability-label effect differed between human and AI advice.

出现 singular fit 或简化过随机结构时，如实写出来，不要藏警告。

If the fit was singular or the random structure was simplified, say so. Do not hide the warning.

## 我需要掌握到什么程度 / What I need to be able to do

不用推导数学。需要能说明为什么用 LMM，能写模型，能解释固定效应和交互项，能读输出，能处理不收敛，能用英文报告。REML 和 ML 的数学区别、贝叶斯后验、复杂协方差结构，暂时放一放。

No derivations needed. I need to justify the LMM, write the model, interpret fixed effects and interactions, read the output, handle non-convergence, and report in English. The maths of REML vs ML, Bayesian posteriors, and complex covariance structures can wait.

## 一句话 / In one line

LMM 就是在群体平均回归上，允许每个人有自己的起点和变化速度。

An LMM is a group-average regression that lets each person have their own starting point and rate of change.
