# animint2 GSoC 2027 – Easy Test

Interactive data visualization built with `animint2` tracking 6-week strength training progression (estimated 1RM via the Epley formula) across Bench Press, Barbell Squat, and Deadlift.

## Links
- **Live Visualization:** https://AditiSah05.github.io/animint2-easy-viz/
- **Source Code:** [easy-test.R](./easy-test.R)

## Interactivity
- Clicking any point on the 6-week trend chart (`clickSelects = "week"`) filters the bar chart (`showSelected = "week"`) to show the estimated 1RM for that specific week.
- Styled with a custom Forest Emerald (`#047857`) and Zinc (`#18181B`) palette.

## `ggplot2` and `animint2` Conflict Error

When `animint2` is loaded first and `ggplot2` is loaded second in the same R session, `ggplot2` masks `animint2`'s `ggplot()` and `geom_*()` functions, causing warnings and an error when compiling the interactive visualization:

```text
Registered S3 methods overwritten by 'ggplot2':
  ...
Attaching package: ‘ggplot2’

The following objects are masked from ‘package:animint2’:
  ggplot, geom_bar, geom_line, geom_point, aes, ...

Warning messages:
1: In geom_bar(data = workouts, aes(x = exercise, y = e1rm, fill = exercise),  :
  Ignoring unknown parameters: `showSelected`
2: In geom_point(data = workouts, aes(x = week, y = e1rm, color = exercise,  :
  Ignoring unknown parameters: `clickSelects`
3: In geom_point(data = workouts, aes(x = week, y = e1rm, color = exercise,  :
  Ignoring unknown aesthetics: tooltip
Error in animint2dir(viz, out.dir = tempfile(), open.browser = FALSE) : 
  list items must be ggplots or option lists, problem: overview
```

---

# animint2 GSoC 2027 – Medium Test

Interactive root-finding visualization of the Bisection Method built with `animint2`.

## Links
- **Live Visualization:** https://AditiSah05.github.io/bisection-method-viz/
- **Source Code:** [medium/medium-test.R](./medium/medium-test.R)

### Additional Medium Visualizations (`medium/`)
- [medium/bisection_method.R](./medium/bisection_method.R) — [Live Visualization](https://AditiSah05.github.io/bisection-method-viz/)
- [medium/simple_random_sampling.R](./medium/simple_random_sampling.R) — [Live Visualization](https://AditiSah05.github.io/simple-random-sampling-viz/)
- [medium/kmeans_clustering.R](./medium/kmeans_clustering.R) — [Live Visualization](https://AditiSah05.github.io/kmeans-clustering-viz/)
- [medium/brownian_motion.R](./medium/brownian_motion.R) — [Live Visualization](https://AditiSah05.github.io/brownian-motion-viz/)
