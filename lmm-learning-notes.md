# LMM 学习笔记 / Linear Mixed-Effects Models

重复测量：每个被试给很多个试次。同一人的试次彼此相关，把它们当独立数据会低估标准误。这就是这里用 LMM 的全部理由。

*Repeated measures: each participant gives many trials. Trials from the same person are correlated, so treating them as independent underestimates standard errors. That is the whole reason for using an LMM here.*

## 模型估计什么 / What the model estimates

三样东西：平均模式（固定效应）、个体差异（随机截距和随机斜率）、试次层面的误差（残差）。

*Three things: the average pattern (fixed effects), individual differences (random intercepts and slopes), and trial-level error (residuals).*

```text
participant
├── trial 1
├── trial 2
└── ...
```

## 固定效应 / Fixed effects

共享的平均模式。连续预测变量：系数是斜率，比如多练一小时多四分。类别预测变量：系数是组间差异，比如高标签减低标签。不是"每单位变化"。

*Shared average pattern. Continuous predictor: coefficient is a slope, e.g. one more hour of practice = four more points. Categorical predictor: coefficient is a group difference, e.g. high-label minus low-label. Not a per-unit change.*

## 随机截距 / 随机斜率 / Random intercept / slope

截距：人的起点不同。平均 60，有人 68，有人 55。

*Intercept: people start at different points. Average 60, one person 68, another 55.*

```r
(1 | participant_id)
```

斜率：预测变量对每个人的推动程度不同。平均每小时涨 4 分，有人涨 3 分，有人涨 1 分。

*Slope: people differ in how much a predictor moves them. Average gain 4 points per hour, one person gains 3, another 1.*

```r
(1 + practice_time | participant_id)
```

这样还会估计截距—斜率相关：起点高的人进步更快还是更慢？`||` 去掉这个相关。

*This also estimates intercept–slope correlation: do high starters improve faster or slower? `||` drops the correlation.*

```r
(1 + practice_time || participant_id)
```

## 交互项 / Interaction

一个变量的效应会不会随另一个变量的水平而变？两个类别变量：因素 A 的组间差异在因素 B 的每个水平上是否不同？

*Does the effect of one variable change across levels of another? Two categorical variables: is the group difference for factor A different at each level of factor B?*

我的主模型：

*My main model:*

```r
G ~ source * reliability + (1 + reliability | participant)
```

source 是被试间（human vs AI），reliability 是被试内（high vs low label）。交互项 = H3。随机斜率 = 每个人对标签的敏感度。记得把气球颜色和顺序作为协变量加上，处理蓝先绿后的混淆。

*Source between-subjects (human vs AI), reliability within-subjects (high vs low label). Interaction = H3. Random slope = each person's label sensitivity. Remember to add balloon colour and order as covariates for the blue-before-green confound.*

## 读输出 / Reading output

```r
library(lmerTest)  # plain lmer gives no p-values
model <- lmer(score ~ practice_time + (1 + practice_time | participant_id), data = df)
summary(model)
```

固定效应：estimate、SE、t、p。p 值用 Satterthwaite 自由度，报告时要写明。

*Fixed effects: estimate, SE, t, p. p-values use Satterthwaite df; say so when reporting.*

随机效应：方差和 SD。SD 是数据原始单位，更好读。截距 SD = 起点的离散程度。斜率 SD = 变化率的离散程度。

*Random effects: variance and SD. SD is in data units, easier to read. Intercept SD = spread of starting points. Slope SD = spread of change rates.*

estimate 是原始单位。Cohen's d 是标准化量；用 LMM 时必须写明 d 里用的哪个 SD（残差 / 随机截距 / 总体），答案差很多。

*Estimate is raw units. Cohen's d is standardized; with an LMM I must state which SD went into it (residual / random intercept / total), the answers differ a lot.*

## 收敛 / 奇异拟合 / Convergence / singular fit

收敛只意味着找到了稳定的参数值，不意味着模型是对的。

*Converged only means stable parameter values were found. It does not mean the model is correct.*

收敛警告：没找到稳定最优解。奇异拟合：跑完了，但某个随机方差接近零；随机结构对这批数据可能太复杂。

*Convergence warning: no stable optimum. Singular fit: finished, but a random variance is near zero; random structure probably too complex for the data.*

## 不收敛怎么办 / If it does not converge

1. 查数据：缺失值、异常值、编码、每人试次数。
2. 预测变量缩放或中心化。常常是尺度问题，不是结构问题。
3. 增加迭代次数，用 bobyqa 优化器。
4. 去掉截距—斜率相关（`||`）。
5. 只保留随机截距。

*1. Check data: missing values, outliers, coding, trials per participant. 2. Rescale or centre predictors. Often a scaling problem, not a structure problem. 3. More iterations, bobyqa optimizer. 4. Drop intercept–slope correlation (`||`). 5. Random intercept only.*

这些简化规则写进预注册，在看结果之前写。

*Write these simplification rules in the preregistration, before seeing results.*

## 报告模板 / Reporting template

英文模板原文（报告时直接套用，填入自己的数值）：

> A linear mixed-effects model was fitted with source, reliability, and their interaction as fixed effects, and random intercepts and reliability slopes by participant. The interaction was significant, b = ..., SE = ..., p = ..., indicating that the reliability-label effect differed between human and AI advice.

奇异拟合或简化过模型，要报告。不要藏警告。

*If singular or simplified, report it. Do not hide warnings.*

## 先到这里 / Enough for now

不推导。我需要会：论证为什么用 LMM、写模型、解释固定效应和交互项、读输出、处理不收敛、用英文报告。REML vs ML 的数学、贝叶斯后验、复杂协方差结构：以后再说，也许永远不用。

*No derivations. I need to: justify LMM, write the model, interpret fixed effects and interactions, read output, handle non-convergence, report in English. REML vs ML maths, Bayesian posteriors, complex covariance structures: later, if ever.*

一句话：组平均回归，但每个人有自己的起点和变化率。

*One line: group-average regression where each person gets their own starting point and rate of change.*
