# GSoC 2027 Test Solutions — animint2

This repository consolidates all of my GSoC 2027 test solutions for the **`animint2`** project. Each solution is written in R and deployed as an interactive visualization in its own GitHub Pages repository.

## Solutions

### 1. Easy Test Solution
- **Gym Workout e1RM Progression:** [Animation](https://aditisah05.github.io/animint2-easy-viz/)
- **Source Code:** [easy-test.R](https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/easy-test.R)
- **`ggplot2` vs. `animint2` conflict demonstration:** When `animint2` is loaded alongside `ggplot2` in the same R session, `ggplot2` masks `animint2`'s functions, causing warnings and an error when compiling the interactive visualization:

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

### 2. Medium Test Solutions
- **Bisection Method**
  - **Demo:** [Animation](https://aditisah05.github.io/bisection-method-viz/)
  - **Source Code:** [bisection_method.R](https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/bisection_method.R)
- **Simple Random Sampling**
  - **Demo:** [Animation](https://aditisah05.github.io/simple-random-sampling-viz/)
  - **Source Code:** [simple_random_sampling.R](https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/simple_random_sampling.R)
- **K-Means Clustering**
  - **Demo:** [Animation](https://aditisah05.github.io/kmeans-clustering-viz/)
  - **Source Code:** [kmeans_clustering.R](https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/kmeans_clustering.R)
- **Brownian Motion**
  - **Demo:** [Animation](https://aditisah05.github.io/brownian-motion-viz/)
  - **Source Code:** [brownian_motion.R](https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/brownian_motion.R)

### 3. Medium-Hard Test Solution
- **Gallery:** [animint2 Gallery](https://aditisah05.github.io/animint2-gallery/)
- **Source Code:** [animint2-gallery](https://github.com/AditiSah05/animint2-gallery)

### 4. Hard Test Solution
- **Video Demonstration:** Pending
- **Pull Request:** Pending
