library(animint2)

# Target function: f(x) = x^2 - 4 (true root at x = 2)
f <- function(x) x^2 - 4

a <- 0.0
b <- 3.2
n_iter <- 12

iter_list <- list()
pts_list <- list()

for (i in 1:n_iter) {
  mid <- (a + b) / 2
  fa <- f(a)
  fb <- f(b)
  fmid <- f(mid)

  iter_list[[i]] <- data.frame(
    iter = i,
    a = a,
    b = b,
    mid = mid,
    f_mid = fmid,
    abs_err = abs(fmid),
    width = b - a
  )

  pts_list[[i]] <- data.frame(
    iter = i,
    x = c(a, b, mid),
    y = c(fa, fb, fmid),
    type = factor(c("a", "b", "mid"), levels = c("a", "b", "mid"))
  )

  # Bisection update (<= 0 handles exact root hit at fmid == 0 without crossing past it)
  if (fa * fmid <= 0) {
    b <- mid
  } else {
    a <- mid
  }
}

df_iters <- do.call(rbind, iter_list)
pts_df <- do.call(rbind, pts_list)

# Smooth curve for f(x)
curve_x <- seq(-0.5, 3.4, length.out = 200)
curve_df <- data.frame(x = curve_x, y = f(curve_x))

# Plot 1: Root-finding curve with shaded [a, b] bracket & live readout
p_func <- ggplot() +
  geom_rect(
    data = df_iters,
    aes(xmin = a, xmax = b, ymin = -Inf, ymax = Inf),
    fill = "#047857",
    alpha = 0.12,
    showSelected = "iter"
  ) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#52525B") +
  geom_line(data = curve_df, aes(x = x, y = y), color = "#18181B", size = 0.8) +
  geom_vline(
    data = df_iters,
    aes(xintercept = a),
    color = "#71717A",
    linetype = "dotted",
    showSelected = "iter"
  ) +
  geom_vline(
    data = df_iters,
    aes(xintercept = b),
    color = "#18181B",
    linetype = "dotted",
    showSelected = "iter"
  ) +
  geom_vline(
    data = df_iters,
    aes(xintercept = mid),
    color = "#047857",
    linetype = "solid",
    alpha = 0.6,
    showSelected = "iter"
  ) +
  geom_point(
    data = pts_df,
    aes(x = x, y = y, color = type),
    size = 3.5,
    showSelected = "iter"
  ) +
  geom_text(
    data = df_iters,
    aes(
      x = 0.7, y = 6.2,
      label = sprintf("iter %d  |  mid = %.4f  |  f(mid) = %.4f", iter, mid, f_mid)
    ),
    color = "#18181B",
    size = 5,
    hjust = 0,
    showSelected = "iter"
  ) +
  scale_color_manual(values = c("a" = "#71717A", "b" = "#18181B", "mid" = "#047857")) +
  labs(title = "Bisection method: f(x) = x^2 - 4", x = "x", y = "f(x)") +
  theme_bw()

# Plot 2: Absolute residual |f(mid)| vs iteration
p_err <- ggplot() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#A1A1AA") +
  geom_tallrect(
    data = df_iters,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_line(data = df_iters, aes(x = iter, y = abs_err), color = "#18181B") +
  geom_point(
    data = df_iters,
    aes(x = iter, y = abs_err),
    color = "#047857",
    size = 3,
    clickSelects = "iter"
  ) +
  scale_x_continuous(breaks = 1:n_iter) +
  labs(title = "|f(mid)| by iteration", x = "Iteration", y = "|f(mid)|") +
  theme_bw()

# Plot 3: Bracket width (b - a) vs iteration
p_width <- ggplot() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#A1A1AA") +
  geom_tallrect(
    data = df_iters,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_ribbon(
    data = df_iters,
    aes(x = iter, ymin = 0, ymax = width),
    fill = "#047857",
    alpha = 0.15
  ) +
  geom_line(data = df_iters, aes(x = iter, y = width), color = "#047857", size = 0.8) +
  geom_point(
    data = df_iters,
    aes(x = iter, y = width),
    color = "#18181B",
    size = 3,
    clickSelects = "iter"
  ) +
  scale_x_continuous(breaks = 1:n_iter) +
  labs(title = "Bracket width (b - a) by iteration", x = "Iteration", y = "Width (b - a)") +
  theme_bw()

viz <- animint(
  func = p_func,
  error = p_err,
  width = p_width,
  title = "Bisection Method",
  time = list(variable = "iter", ms = 900),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/bisection_method.R"
)

animint2dir(viz, out.dir = "bisection-viz", open.browser = TRUE)
# animint2pages(viz, "bisection-method-viz")
