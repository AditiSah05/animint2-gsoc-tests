library(animint2)

set.seed(123)

# 1. Create a 10x10 population grid with values
grid_size <- 10
pop <- expand.grid(x = 1:grid_size, y = 1:grid_size)
pop$id <- seq_len(nrow(pop))
pop$value <- rnorm(nrow(pop), mean = 50, sd = 12)
pop_mean <- mean(pop$value)

n_samples <- 20
sample_size <- 15

pop_list <- list()
summary_list <- list()
cum_means <- numeric(n_samples)

for (s in 1:n_samples) {
  picked <- sample(pop$id, sample_size, replace = FALSE)
  df_s <- pop
  df_s$selected <- ifelse(df_s$id %in% picked, "Selected", "Not selected")
  df_s$sample <- s
  pop_list[[s]] <- df_s

  s_mean <- mean(pop$value[picked])
  cum_means[s] <- mean(c(
    if (s == 1) numeric(0) else sapply(summary_list, function(z) z$sample_mean),
    s_mean
  ))

  summary_list[[s]] <- data.frame(
    sample = s,
    sample_mean = s_mean,
    cum_mean = cum_means[s],
    pop_mean = pop_mean
  )
}

pop_df <- do.call(rbind, pop_list)
sum_df <- do.call(rbind, summary_list)

# Plot 1: 10x10 population grid with highlighted random sample & live readout
p_pop <- ggplot() +
  geom_tile(
    data = pop_df,
    aes(x = x, y = y, fill = selected),
    color = "#FFFFFF",
    size = 0.6,
    showSelected = "sample"
  ) +
  geom_text(
    data = sum_df,
    aes(
      x = 0.6, y = 10.9,
      label = sprintf(
        "Sample %d  |  mean = %.2f  |  pop mean = %.2f",
        sample, sample_mean, pop_mean
      )
    ),
    hjust = 0,
    color = "#18181B",
    size = 4.5,
    showSelected = "sample"
  ) +
  scale_fill_manual(values = c("Selected" = "#047857", "Not selected" = "#E4E4E7")) +
  scale_x_continuous(breaks = 1:10) +
  scale_y_continuous(breaks = 1:10, limits = c(0.4, 11.4)) +
  labs(title = "Simple random sampling (n = 15 from N = 100)", x = "Column", y = "Row") +
  theme_bw()

# Plot 2: Sample mean by draw vs true population mean
p_means <- ggplot() +
  geom_hline(yintercept = pop_mean, linetype = "dashed", color = "#52525B") +
  geom_tallrect(
    data = sum_df,
    aes(xmin = sample - 0.4, xmax = sample + 0.4),
    alpha = 0.2,
    clickSelects = "sample"
  ) +
  geom_ribbon(
    data = sum_df,
    aes(x = sample, ymin = pmin(sample_mean, pop_mean), ymax = pmax(sample_mean, pop_mean)),
    fill = "#047857",
    alpha = 0.15
  ) +
  geom_line(data = sum_df, aes(x = sample, y = sample_mean), color = "#18181B", size = 0.8) +
  geom_point(
    data = sum_df,
    aes(x = sample, y = sample_mean),
    color = "#047857",
    size = 3,
    clickSelects = "sample"
  ) +
  scale_x_continuous(breaks = seq(1, n_samples, by = 2)) +
  labs(title = "Sample mean by draw", x = "Sample #", y = "Sample mean") +
  theme_bw()

# Plot 3: Cumulative running mean converging to population mean
p_cum <- ggplot() +
  geom_hline(yintercept = pop_mean, linetype = "dashed", color = "#52525B") +
  geom_tallrect(
    data = sum_df,
    aes(xmin = sample - 0.4, xmax = sample + 0.4),
    alpha = 0.2,
    clickSelects = "sample"
  ) +
  geom_ribbon(
    data = sum_df,
    aes(x = sample, ymin = pmin(cum_mean, pop_mean), ymax = pmax(cum_mean, pop_mean)),
    fill = "#047857",
    alpha = 0.15
  ) +
  geom_line(data = sum_df, aes(x = sample, y = cum_mean), color = "#047857", size = 0.8) +
  geom_point(
    data = sum_df,
    aes(x = sample, y = cum_mean),
    color = "#18181B",
    size = 3,
    clickSelects = "sample"
  ) +
  scale_x_continuous(breaks = seq(1, n_samples, by = 2)) +
  labs(title = "Cumulative mean converging to pop mean", x = "Sample #", y = "Cumulative mean") +
  theme_bw()

viz <- animint(
  population = p_pop,
  means = p_means,
  cumulative = p_cum,
  title = "Simple Random Sampling",
  time = list(variable = "sample", ms = 700),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/simple_random_sampling.R"
)

animint2dir(viz, out.dir = "srs-viz", open.browser = TRUE)
# animint2pages(viz, "simple-random-sampling-viz")
