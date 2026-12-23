library(animint2)

# Sample 6-week strength progression data (Estimated 1RM in kg)
df <- data.frame(
  week = rep(1:6, times = 3),
  exercise = factor(
    rep(c("Barbell Squat", "Bench Press", "Deadlift"), each = 6),
    levels = c("Barbell Squat", "Bench Press", "Deadlift")
  ),
  e1rm = c(
    # Barbell Squat
    89, 95, 96, 102, 99, 108,
    # Bench Press
    63, 66, 68, 70, 69, 76,
    # Deadlift
    105, 111, 117, 120, 127, 130
  )
)

# Compute % gain from Week 1 for each exercise
base_vals <- tapply(df$e1rm, df$exercise, function(x) x[1])
df$baseline <- as.numeric(base_vals[df$exercise])
df$pct_gain <- ((df$e1rm - df$baseline) / df$baseline) * 100

# Week selector data for geom_tallrect
weeks_df <- data.frame(week = 1:6)

# Consistent Forest Emerald + Zinc palette
ex_palette <- c(
  "Barbell Squat" = "#18181B",
  "Bench Press"   = "#047857",
  "Deadlift"      = "#52525B"
)

# Plot 1: Estimated 1RM by Exercise for the selected week
p_bar <- ggplot() +
  geom_bar(
    data = df,
    aes(x = exercise, y = e1rm, fill = exercise),
    stat = "identity",
    position = "identity",
    color = "#18181B",
    width = 0.65,
    showSelected = "week"
  ) +
  geom_text(
    data = df,
    aes(x = exercise, y = e1rm + 5, label = sprintf("%.0f kg", e1rm)),
    size = 3.8,
    color = "#18181B",
    showSelected = "week"
  ) +
  scale_fill_manual(values = ex_palette) +
  scale_y_continuous(limits = c(0, 145)) +
  labs(title = "Estimated 1RM (Selected Week)", x = "Exercise", y = "Estimated 1RM (kg)") +
  theme_bw()

# Plot 2: 6-Week e1RM Progression with clickable tallrect selector
p_line <- ggplot() +
  geom_tallrect(
    data = weeks_df,
    aes(xmin = week - 0.35, xmax = week + 0.35),
    alpha = 0.2,
    clickSelects = "week"
  ) +
  geom_line(
    data = df,
    aes(x = week, y = e1rm, color = exercise, group = exercise),
    size = 0.9
  ) +
  geom_point(
    data = df,
    aes(x = week, y = e1rm, color = exercise),
    size = 3,
    clickSelects = "week"
  ) +
  scale_color_manual(values = ex_palette) +
  scale_x_continuous(breaks = 1:6) +
  labs(title = "6-Week e1RM Progression", x = "Training Week", y = "Estimated 1RM (kg)") +
  theme_bw()

# Plot 3: % Gain from Week 1
p_gain <- ggplot() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#A1A1AA") +
  geom_tallrect(
    data = weeks_df,
    aes(xmin = week - 0.35, xmax = week + 0.35),
    alpha = 0.2,
    clickSelects = "week"
  ) +
  geom_line(
    data = df,
    aes(x = week, y = pct_gain, color = exercise, group = exercise),
    size = 0.9
  ) +
  geom_point(
    data = df,
    aes(x = week, y = pct_gain, color = exercise),
    size = 3,
    clickSelects = "week"
  ) +
  scale_color_manual(values = ex_palette) +
  scale_x_continuous(breaks = 1:6) +
  labs(title = "Strength Gain vs. Week 1 (%)", x = "Training Week", y = "Gain (%)") +
  theme_bw()

viz <- animint(
  bar = p_bar,
  progression = p_line,
  gain = p_gain,
  title = "Gym Workout e1RM Progression",
  time = list(variable = "week", ms = 1000),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/easy-test.R"
)

animint2dir(viz, out.dir = "gym-viz", open.browser = TRUE)
# animint2pages(viz, "gym-e1rm-viz")
