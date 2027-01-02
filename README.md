# R Statistics Practice

Practice scripts for inferential statistics in R, built while learning
statistical analysis for psychology research.

## Contents

- `inferential_statistic.R` — independent-samples t-test workflow on a small
  example dataset (control vs. treatment, n = 5 per group):
  - descriptive statistics by group (n, mean, SD)
  - Levene's test for homogeneity of variance (via `car`, if installed)
  - Welch's independent-samples t-test (`t.test(..., var.equal = FALSE)`)
  - effect size: Cohen's d (via `rstatix`, with a manual fallback)
  - boxplot with jittered raw data points (`ggplot2`)

The dataset in the script is illustrative example data, not real research data.

- `deviation-coding-notes.md` — personal learning notes on deviation
  (centre) coding (-0.5 / +0.5) for 2x2 designs with interactions in
  linear mixed models: why the position of 0 decides whether a
  coefficient is a main effect or a simple effect, and how to set the
  contrasts in R.

## Requirements

R with `dplyr` and `ggplot2`. Optional: `readr` (CSV export), `car`
(Levene's test), `rstatix` (Cohen's d).

## Note on development

These scripts were written with AI assistance (vibecoding) and reviewed and
run by the author.
