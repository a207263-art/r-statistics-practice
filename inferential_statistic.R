library(dplyr)
library(ggplot2)

# 1. 生成数据（同时导出 ind_ttest.csv） / Generate data (also export ind_ttest.csv)
df <- tibble(
  id = 1:10,
  group = c(rep("control", 5), rep("treatment", 5)),
  score = c(21.5, 23.0, 20.8, 22.4, 24.1, 26.2, 28.0, 25.9, 27.5, 29.1)
)

if (requireNamespace("readr", quietly = TRUE)) {
  readr::write_csv(df, "ind_ttest.csv")
}

# 2. 描述统计（改用原生管道 |>） / Descriptive statistics (native pipe |>)
desc_tbl <- df |>
  group_by(group) |>
  summarise(
    n = n(),
    mean = mean(score),
    sd = sd(score),
    .groups = "drop"
  )
print(desc_tbl)

# 3. 方差齐性检验（若装了 car 就跑） / Homogeneity of variance test (run if car is installed)
if (requireNamespace("car", quietly = TRUE)) {
  print(car::leveneTest(score ~ group, data = mutate(df, group = factor(group))))
}

# 4. 独立样本 Welch t 检验 / Independent-samples Welch t-test
res_welch <- t.test(score ~ group, data = df, var.equal = FALSE)
print(res_welch)

# 5. 效应量 Cohen's d / Effect size: Cohen's d
if (requireNamespace("rstatix", quietly = TRUE)) {
  print(rstatix::cohens_d(df, score ~ group, var.equal = FALSE))
} else {
  g1 <- df$score[df$group == "control"]
  g2 <- df$score[df$group == "treatment"]
  s_pool <- sqrt(((length(g1) - 1) * var(g1) + (length(g2) - 1) * var(g2)) / (length(g1) + length(g2) - 2))
  cat("Cohen's d =", round((mean(g2) - mean(g1)) / s_pool, 3), "\n")
}

# 6. 可视化 / Visualization
p <- ggplot(df, aes(x = group, y = score, fill = group)) +
  geom_boxplot(alpha = 0.7, outlier.shape = NA) +
  geom_jitter(width = 0.12, alpha = 0.8) +
  labs(title = "Independent t-test", x = "Group", y = "Score") +
  theme_minimal() +
  theme(legend.position = "none")

print(p)