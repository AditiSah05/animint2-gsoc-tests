library(animint2)

set.seed(123)

# Generate 3 clusters of 2D points
pts <- rbind(
  data.frame(x = rnorm(25, 0, 0.8), y = rnorm(25, 0, 0.8)),
  data.frame(x = rnorm(25, 4, 0.9), y = rnorm(25, 4, 0.9)),
  data.frame(x = rnorm(25, 0, 0.8), y = rnorm(25, 4.5, 0.8))
)

k <- 3
n_iter <- 8

# Random initial centroids
init_idx <- sample(seq_len(nrow(pts)), k)
centroids <- pts[init_idx, ]
centroids$cluster <- factor(1:k)

pts_list <- list()
cent_list <- list()
seg_list <- list()
wcss_list <- list()
shift_list <- list()

for (i in 1:n_iter) {
  # Assign each point to nearest centroid
  dists <- sapply(1:k, function(j) {
    (pts$x - centroids$x[j])^2 + (pts$y - centroids$y[j])^2
  })
  assigned <- max.col(-dists)

  df_pts <- pts
  df_pts$cluster <- factor(assigned)
  df_pts$iter <- i
  pts_list[[i]] <- df_pts

  df_cent <- centroids
  df_cent$iter <- i
  cent_list[[i]] <- df_cent

  # Segments connecting each point to its assigned centroid
  df_seg <- data.frame(
    x = pts$x,
    y = pts$y,
    xend = centroids$x[assigned],
    yend = centroids$y[assigned],
    cluster = factor(assigned),
    iter = i
  )
  seg_list[[i]] <- df_seg

  # Total WCSS
  wcss_val <- sum(apply(dists, 1, min))
  wcss_list[[i]] <- data.frame(iter = i, wcss = wcss_val)

  # Update centroids & measure total centroid shift
  old_centroids <- centroids
  for (j in 1:k) {
    members <- df_pts[df_pts$cluster == j, ]
    if (nrow(members) > 0) {
      centroids$x[j] <- mean(members$x)
      centroids$y[j] <- mean(members$y)
    }
  }
  total_shift <- sum(sqrt(
    (centroids$x - old_centroids$x)^2 + (centroids$y - old_centroids$y)^2
  ))
  shift_list[[i]] <- data.frame(iter = i, shift = total_shift)
}

pts_df <- do.call(rbind, pts_list)
cent_df <- do.call(rbind, cent_list)
seg_df <- do.call(rbind, seg_list)
wcss_df <- do.call(rbind, wcss_list)
shift_df <- do.call(rbind, shift_list)

# Combine summary metrics for live label
summary_df <- merge(wcss_df, shift_df, by = "iter")

# Plot 1: Cluster scatter with assignment lines & live readout
p_cluster <- ggplot() +
  geom_segment(
    data = seg_df,
    aes(x = x, y = y, xend = xend, yend = yend, color = cluster),
    alpha = 0.25,
    showSelected = "iter"
  ) +
  geom_point(
    data = pts_df,
    aes(x = x, y = y, color = cluster),
    size = 3,
    alpha = 0.75,
    showSelected = "iter"
  ) +
  geom_point(
    data = cent_df,
    aes(x = x, y = y, color = cluster),
    size = 6.5,
    showSelected = "iter"
  ) +
  geom_text(
    data = summary_df,
    aes(
      x = -1.6, y = 6.7,
      label = sprintf("iter %d  |  WCSS = %.1f  |  shift = %.3f", iter, wcss, shift)
    ),
    hjust = 0,
    color = "#18181B",
    size = 5,
    showSelected = "iter"
  ) +
  scale_color_manual(values = c("1" = "#047857", "2" = "#18181B", "3" = "#71717A")) +
  labs(title = "K-means clustering (large dot = centroid)", x = "x", y = "y") +
  theme_bw()

# Plot 2: Total WCSS by iteration
p_wcss <- ggplot() +
  geom_tallrect(
    data = wcss_df,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_ribbon(
    data = wcss_df,
    aes(x = iter, ymin = min(wcss) * 0.9, ymax = wcss),
    fill = "#047857",
    alpha = 0.15
  ) +
  geom_line(data = wcss_df, aes(x = iter, y = wcss), color = "#18181B", size = 0.8) +
  geom_point(
    data = wcss_df,
    aes(x = iter, y = wcss),
    color = "#047857",
    size = 3,
    clickSelects = "iter"
  ) +
  scale_x_continuous(breaks = 1:n_iter) +
  labs(title = "Total WCSS by iteration", x = "Iteration", y = "Total WCSS") +
  theme_bw()

# Plot 3: Total centroid shift by iteration
p_shift <- ggplot() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#A1A1AA") +
  geom_tallrect(
    data = shift_df,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_ribbon(
    data = shift_df,
    aes(x = iter, ymin = 0, ymax = shift),
    fill = "#047857",
    alpha = 0.15
  ) +
  geom_line(data = shift_df, aes(x = iter, y = shift), color = "#047857", size = 0.8) +
  geom_point(
    data = shift_df,
    aes(x = iter, y = shift),
    color = "#18181B",
    size = 3,
    clickSelects = "iter"
  ) +
  scale_x_continuous(breaks = 1:n_iter) +
  labs(title = "Total centroid shift by iteration", x = "Iteration", y = "Shift distance") +
  theme_bw()

viz <- animint(
  cluster = p_cluster,
  wcss = p_wcss,
  shift = p_shift,
  title = "K-Means Clustering",
  time = list(variable = "iter", ms = 1000),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/kmeans_clustering.R"
)

animint2dir(viz, out.dir = "kmeans-viz", open.browser = TRUE)
# animint2pages(viz, "kmeans-clustering-viz")
