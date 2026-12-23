library(animint2)

set.seed(123)

n_particles <- 5
n_steps <- 25
step_sd <- 0.8

# Simulate 2D Brownian motion paths
pos_list <- list()
trail_list <- list()

for (p in 1:n_particles) {
  dx <- c(0, rnorm(n_steps - 1, mean = 0, sd = step_sd))
  dy <- c(0, rnorm(n_steps - 1, mean = 0, sd = step_sd))
  x <- cumsum(dx)
  y <- cumsum(dy)
  dist <- sqrt(x^2 + y^2)

  pos_list[[p]] <- data.frame(
    particle = factor(p),
    step = 1:n_steps,
    x = x,
    y = y,
    dist = dist,
    sq_dist = dist^2
  )

  # Build cumulative trail segments for every step
  for (s in 1:n_steps) {
    trail_list[[length(trail_list) + 1]] <- data.frame(
      particle = factor(p),
      step = s,
      step_idx = 1:s,
      x = x[1:s],
      y = y[1:s]
    )
  }
}

pos_df <- do.call(rbind, pos_list)
trail_df <- do.call(rbind, trail_list)

# Summary MSD by step (empirical vs theoretical 2 * (step - 1) * sd^2)
msd_df <- aggregate(sq_dist ~ step, data = pos_df, FUN = mean)
names(msd_df)[2] <- "msd"
msd_df$msd_theo <- 2 * (msd_df$step - 1) * (step_sd^2)

# Consistent Forest Emerald + Zinc palette for 5 particles
palette_5 <- c(
  "1" = "#047857",
  "2" = "#18181B",
  "3" = "#52525B",
  "4" = "#71717A",
  "5" = "#A1A1AA"
)

# Plot 1: 2D Brownian motion paths with origin crosshair & live readout
p_paths <- ggplot() +
  geom_hline(yintercept = 0, linetype = "dotted", color = "#D4D4D8") +
  geom_vline(xintercept = 0, linetype = "dotted", color = "#D4D4D8") +
  geom_path(
    data = trail_df,
    aes(x = x, y = y, group = particle, color = particle),
    alpha = 0.65,
    size = 0.7,
    showSelected = "step"
  ) +
  geom_point(
    data = pos_df,
    aes(x = x, y = y, color = particle),
    size = 3.2,
    showSelected = "step"
  ) +
  geom_text(
    data = msd_df,
    aes(
      x = -5.0, y = 5.0,
      label = sprintf("Step %d  |  MSD = %.2f", step, msd)
    ),
    hjust = 0,
    color = "#18181B",
    size = 4.2,
    showSelected = "step"
  ) +
  scale_color_manual(values = palette_5) +
  coord_cartesian(xlim = c(-5.3, 5.3), ylim = c(-5.3, 5.3)) +
  labs(title = "2D Brownian motion", x = "x", y = "y") +
  theme_bw()

# Plot 2: Mean squared displacement by step (empirical vs theoretical)
p_msd <- ggplot() +
  geom_tallrect(
    data = msd_df,
    aes(xmin = step - 0.45, xmax = step + 0.45),
    alpha = 0.2,
    clickSelects = "step"
  ) +
  geom_ribbon(
    data = msd_df,
    aes(x = step, ymin = 0, ymax = msd),
    fill = "#047857",
    alpha = 0.15
  ) +
  geom_line(
    data = msd_df,
    aes(x = step, y = msd_theo),
    color = "#71717A",
    linetype = "dashed",
    size = 0.7
  ) +
  geom_line(data = msd_df, aes(x = step, y = msd), color = "#18181B", size = 0.8) +
  geom_point(
    data = msd_df,
    aes(x = step, y = msd),
    color = "#047857",
    size = 2.8,
    clickSelects = "step"
  ) +
  scale_x_continuous(breaks = seq(1, n_steps, by = 2)) +
  labs(title = "Mean squared displacement by step", x = "Step", y = "MSD") +
  theme_bw()

# Plot 3: Distance from origin per particle at current step
p_dist <- ggplot() +
  geom_bar(
    data = pos_df,
    aes(x = particle, y = dist, fill = particle),
    stat = "identity",
    position = "identity",
    width = 0.65,
    showSelected = "step"
  ) +
  scale_fill_manual(values = palette_5) +
  scale_y_continuous(limits = c(0, max(pos_df$dist) * 1.15)) +
  labs(title = "Distance from origin by particle", x = "Particle", y = "Distance (r)") +
  theme_bw()

viz <- animint(
  paths = p_paths,
  msd = p_msd,
  distance = p_dist,
  title = "2D Brownian Motion",
  time = list(variable = "step", ms = 500),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/brownian_motion.R"
)

animint2dir(viz, out.dir = "brownian-viz", open.browser = TRUE)
# animint2pages(viz, "brownian-motion-viz")
