library(animint2)

set.seed(42)
pop_nrow <- 8
pop_ncol <- 8
pop_n <- pop_nrow * pop_ncol
sample_size <- 10
n_iter <- 15

# Population grid with random values
pop <- expand.grid(x = 1:pop_ncol, y = 1:pop_nrow)
pop$id <- seq_len(pop_n)
pop$val <- rnorm(pop_n, mean = 50, sd = 10)
true_mean <- mean(pop$val)

# Draw simple random samples for each iteration
grid_list <- list()
summary_list <- list()

for (i in 1:n_iter) {
  picked <- sample(pop$id, size = sample_size, replace = FALSE)
  df_i <- pop
  df_i$iter <- i
  df_i$status <- ifelse(df_i$id %in% picked, "sampled", "not sampled")
  grid_list[[i]] <- df_i

  summary_list[[i]] <- data.frame(
    iter = i,
    sample_mean = mean(df_i$val[df_i$status == "sampled"])
  )
}

grid_df <- do.call(rbind, grid_list)
sum_df <- do.call(rbind, summary_list)

p_grid <- ggplot() +
  geom_point(
    data = grid_df,
    aes(x = x, y = y, color = status, size = status),
    showSelected = "iter"
  ) +
  scale_color_manual(values = c("sampled" = "#047857", "not sampled" = "#D4D4D8")) +
  scale_size_manual(values = c("sampled" = 6, "not sampled" = 4)) +
  labs(title = "Simple random sample (n = 10)", x = "Column", y = "Row") +
  theme_bw()

p_mean <- ggplot() +
  geom_hline(yintercept = true_mean, linetype = "dashed", color = "#52525B") +
  geom_tallrect(
    data = sum_df,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_line(data = sum_df, aes(x = iter, y = sample_mean), color = "#18181B") +
  geom_point(
    data = sum_df,
    aes(x = iter, y = sample_mean),
    color = "#047857",
    size = 3,
    clickSelects = "iter"
  ) +
  scale_x_continuous(breaks = 1:n_iter) +
  labs(title = "Sample mean by iteration", x = "Iteration", y = "Sample mean") +
  theme_bw()

viz <- animint(
  grid = p_grid,
  mean = p_mean,
  title = "Simple Random Sampling",
  time = list(variable = "iter", ms = 1000),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/simple_random_sampling.R"
)

animint2dir(viz, out.dir = "srs-viz", open.browser = TRUE)
# animint2pages(viz, "simple-random-sampling-viz")