library(animint2)

# Bisection method for f(x) = x^2 - 4 on [0, 3]
f <- function(x) x^2 - 4
a <- 0
b <- 3
n <- 12

rows <- list()
for (i in 1:n) {
  mid <- (a + b) / 2
  rows[[i]] <- data.frame(
    iter = i,
    a = a,
    b = b,
    mid = mid,
    fa = f(a),
    fb = f(b),
    fmid = f(mid),
    err = abs(f(mid))
  )
  if (f(a) * f(mid) < 0) {
    b <- mid
  } else {
    a <- mid
  }
}
df <- do.call(rbind, rows)

x_grid <- seq(-0.5, 3.2, length.out = 200)
curve_df <- data.frame(x = x_grid, y = f(x_grid))

pts <- rbind(
  data.frame(iter = df$iter, x = df$a, y = df$fa, type = "a"),
  data.frame(iter = df$iter, x = df$b, y = df$fb, type = "b"),
  data.frame(iter = df$iter, x = df$mid, y = df$fmid, type = "mid")
)

p1 <- ggplot() +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_line(data = curve_df, aes(x = x, y = y)) +
  geom_segment(
    data = df,
    aes(x = a, xend = b, y = 0, yend = 0),
    color = "#047857",
    size = 2,
    showSelected = "iter"
  ) +
  geom_point(
    data = pts,
    aes(x = x, y = y, color = type),
    size = 3,
    showSelected = "iter"
  ) +
  scale_color_manual(values = c(a = "#52525B", b = "#18181B", mid = "#047857")) +
  labs(title = "Bisection method: f(x) = x^2 - 4", x = "x", y = "f(x)") +
  theme_bw()

p2 <- ggplot() +
  geom_tallrect(
    data = df,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_line(data = df, aes(x = iter, y = err)) +
  geom_point(data = df, aes(x = iter, y = err), color = "#047857", size = 3, clickSelects = "iter") +
  scale_x_continuous(breaks = 1:n) +
  labs(title = "|f(mid)| by iteration", x = "Iteration", y = "|f(mid)|") +
  theme_bw()

viz <- animint(
  curve = p1,
  error = p2,
  title = "Bisection Method",
  time = list(variable = "iter", ms = 1000),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/bisection_method.R"
)

animint2dir(viz, out.dir = "medium-viz", open.browser = TRUE)