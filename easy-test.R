library(animint2)

workouts <- data.frame(
  week = rep(1:6, times = 3),
  exercise = rep(c("Bench Press", "Barbell Squat", "Deadlift"), each = 6),
  weight_kg = c(
    50, 52.5, 52.5, 55, 57.5, 60,
    70, 75, 77.5, 80, 82.5, 85,
    90, 95, 100, 102.5, 105, 110
  ),
  reps = c(
    8, 8, 9, 8, 6, 8,
    8, 8, 7, 8, 6, 8,
    5, 5, 5, 5, 6, 5
  )
)

workouts$e1rm <- round(workouts$weight_kg * (1 + workouts$reps / 30), 1)

p_overview <- ggplot() +
  geom_bar(
    data = workouts,
    aes(x = exercise, y = e1rm, fill = exercise),
    stat = "identity",
    position = "identity",
    showSelected = "week"
  ) +
  scale_fill_manual(
    values = c(
      "Bench Press" = "#047857",
      "Barbell Squat" = "#18181B",
      "Deadlift" = "#52525B"
    )
  ) +
  labs(
    title = "Estimated 1RM by Exercise (Selected Week)",
    x = "Exercise",
    y = "Estimated 1RM (kg)"
  ) +
  theme_bw()

p_trend <- ggplot() +
  geom_line(
    data = workouts,
    aes(x = week, y = e1rm, color = exercise, group = exercise)
  ) +
  geom_point(
    data = workouts,
    aes(x = week, y = e1rm, color = exercise, tooltip = paste0(exercise, " | Week ", week, ": ", e1rm, " kg")),
    size = 4,
    clickSelects = "week"
  ) +
  scale_color_manual(
    values = c(
      "Bench Press" = "#047857",
      "Barbell Squat" = "#18181B",
      "Deadlift" = "#52525B"
    )
  ) +
  scale_x_continuous(breaks = 1:6) +
  labs(
    title = "6-Week Progression (Click a Point to Filter Week)",
    x = "Training Week",
    y = "Estimated 1RM (kg)"
  ) +
  theme_bw()

viz <- animint(
  overview = p_overview,
  trend = p_trend,
  title = "Gym Workout e1RM Progression",
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/easy-test.R"
)

animint2dir(viz, out.dir = "my-viz", open.browser = TRUE)