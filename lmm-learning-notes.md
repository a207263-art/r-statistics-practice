# LMM 学习笔记 / Linear Mixed-Effects Models

Repeated measures: each participant gives many trials. Trials from the same person are correlated, so treating them as independent underestimates standard errors. That is the whole reason for using an LMM here.

## What the model estimates

Three things: the average pattern (fixed effects), individual differences (random intercepts and slopes), and trial-level error (residuals).

```text
participant
├── trial 1
├── trial 2
└── ...
```

## Fixed effects

Shared average pattern. Continuous predictor: coefficient is a slope, e.g. one more hour of practice = four more points. Categorical predictor: coefficient is a group difference, e.g. high-label minus low-label. Not a per-unit change.

## Random intercept / slope

Intercept: people start at different points. Average 60, one person 68, another 55.

```r
(1 | participant_id)
```

Slope: people differ in how much a predictor moves them. Average gain 4 points per hour, one person gains 3, another 1.

```r
(1 + practice_time | participant_id)
```

This also estimates intercept–slope correlation: do high starters improve faster or slower? `||` drops the correlation.

```r
(1 + practice_time || participant_id)
```

## Interaction

Does the effect of one variable change across levels of another? Two categorical variables: is the group difference for factor A different at each level of factor B?

My main model:

```r
G ~ source * reliability + (1 + reliability | participant)
```

Source between-subjects (human vs AI), reliability within-subjects (high vs low label). Interaction = H3. Random slope = each person's label sensitivity. Remember to add balloon colour and order as covariates for the blue-before-green confound.

## Reading output

```r
library(lmerTest)  # plain lmer gives no p-values
model <- lmer(score ~ practice_time + (1 + practice_time | participant_id), data = df)
summary(model)
```

Fixed effects: estimate, SE, t, p. p-values use Satterthwaite df; say so when reporting.

Random effects: variance and SD. SD is in data units, easier to read. Intercept SD = spread of starting points. Slope SD = spread of change rates.

Estimate is raw units. Cohen's d is standardized; with an LMM I must state which SD went into it (residual / random intercept / total), the answers differ a lot.

## Convergence / singular fit

Converged only means stable parameter values were found. It does not mean the model is correct.

Convergence warning: no stable optimum. Singular fit: finished, but a random variance is near zero; random structure probably too complex for the data.

## If it does not converge

1. Check data: missing values, outliers, coding, trials per participant.
2. Rescale or centre predictors. Often a scaling problem, not a structure problem.
3. More iterations, bobyqa optimizer.
4. Drop intercept–slope correlation (`||`).
5. Random intercept only.

Write these simplification rules in the preregistration, before seeing results.

## Reporting template

> A linear mixed-effects model was fitted with source, reliability, and their interaction as fixed effects, and random intercepts and reliability slopes by participant. The interaction was significant, b = ..., SE = ..., p = ..., indicating that the reliability-label effect differed between human and AI advice.

If singular or simplified, report it. Do not hide warnings.

## Enough for now

No derivations. I need to: justify LMM, write the model, interpret fixed effects and interactions, read output, handle non-convergence, report in English. REML vs ML maths, Bayesian posteriors, complex covariance structures: later, if ever.

One line: group-average regression where each person gets their own starting point and rate of change.
