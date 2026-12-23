library(animint2)

set.seed(123)
n_particles <- 5
n_steps <- 25

# Simulate 2D random walk for each particle starting at (0, 0)
walk_list <- list()
for (p in 1:n_particles) {
  dx <- c(0, rnorm(n_steps - 1, mean = 0, sd = 1))
  dy <- c(0, rnorm(n_steps - 1, mean = 0, sd = 1))
  walk_list[[p]] <- data.frame(
    particle = factor(p),
    step = 1:n_steps,
    x = cumsum(dx),
    y = cumsum(dy)
  )
}
walks <- do.call(rbind, walk_list)
walks$dist2 <- walks$x^2 + walks$y^2

# Build cumulative trail data so each step shows the path from step 1 to s
trail_list <- list()
for (s in 1:n_steps) {
  sub <- walks[walks$step <= s, ]
  sub$display_step <- s
  trail_list[[s]] <- sub
}
trails <- do.call(rbind, trail_list)

# Current position at each step
points_df <- walks
points_df$display_step <- points_df$step

# Mean squared displacement at each step
msd_df <- aggregate(dist2 ~ step, data = walks, FUN = mean)
names(msd_df)[2] <- "msd"
msd_df$display_step <- msd_df$step

p_walk <- ggplot() +
  geom_path(
    data = trails,
    aes(x = x, y = y, color = particle, group = particle),
    alpha = 0.6,
    showSelected = "display_step"
  ) +
  geom_point(
    data = points_df,
    aes(x = x, y = y, color = particle),
    size = 3,
    showSelected = "display_step"
  ) +
  scale_color_manual(values = c(
    "1" = "#047857",
    "2" = "#18181B",
    "3" = "#52525B",
    "4" = "#71717A",
    "5" = "#A1A1AA"
  )) +
  labs(title = "2D Brownian motion", x = "x", y = "y") +
  coord_cartesian(xlim = c(-5.2, 5.2)) +
  theme_bw()

p_msd <- ggplot() +
  geom_tallrect(
    data = msd_df,
    aes(xmin = step - 0.4, xmax = step + 0.4),
    alpha = 0.2,
    clickSelects = "display_step"
  ) +
  geom_line(data = msd_df, aes(x = step, y = msd), color = "#18181B") +
  geom_point(
    data = msd_df,
    aes(x = step, y = msd),
    color = "#047857",
    size = 3,
    clickSelects = "display_step"
  ) +
  scale_x_continuous(breaks = seq(1, n_steps, by = 2)) +
  labs(title = "Mean squared displacement by step", x = "Step", y = "MSD") +
  theme_bw()

viz <- animint(
  walk = p_walk,
  msd = p_msd,
  title = "Brownian Motion",
  time = list(variable = "display_step", ms = 500),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/brownian_motion.R"
)

animint2dir(viz, out.dir = "brownian-viz", open.browser = TRUE)
# animint2pages(viz, "brownian-motion-viz")
