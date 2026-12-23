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

# Start with random initial centroids
init_idx <- sample(seq_len(nrow(pts)), k)
centroids <- pts[init_idx, ]
centroids$cluster <- factor(1:k)

pts_list <- list()
cent_list <- list()
wcss_list <- list()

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

  # Total within-cluster sum of squares
  min_dists <- apply(dists, 1, min)
  wcss_list[[i]] <- data.frame(iter = i, wcss = sum(min_dists))

  # Update centroids to cluster means
  for (j in 1:k) {
    members <- df_pts[df_pts$cluster == j, ]
    if (nrow(members) > 0) {
      centroids$x[j] <- mean(members$x)
      centroids$y[j] <- mean(members$y)
    }
  }
}

pts_df <- do.call(rbind, pts_list)
cent_df <- do.call(rbind, cent_list)
wcss_df <- do.call(rbind, wcss_list)

p_cluster <- ggplot() +
  geom_point(
    data = pts_df,
    aes(x = x, y = y, color = cluster),
    size = 3,
    alpha = 0.7,
    showSelected = "iter"
  ) +
  geom_point(
    data = cent_df,
    aes(x = x, y = y, color = cluster),
    size = 6,
    shape = 4,
    showSelected = "iter"
  ) +
  scale_color_manual(values = c("1" = "#047857", "2" = "#18181B", "3" = "#71717A")) +
  labs(title = "K-means clustering (large dot = centroid)", x = "x", y = "y") +
  theme_bw()

p_wcss <- ggplot() +
  geom_tallrect(
    data = wcss_df,
    aes(xmin = iter - 0.4, xmax = iter + 0.4),
    alpha = 0.2,
    clickSelects = "iter"
  ) +
  geom_line(data = wcss_df, aes(x = iter, y = wcss), color = "#18181B") +
  geom_point(
    data = wcss_df,
    aes(x = iter, y = wcss),
    color = "#047857",
    size = 3,
    clickSelects = "iter"
  ) +
  scale_x_continuous(breaks = 1:n_iter) +
  labs(title = "WCSS by iteration", x = "Iteration", y = "Total WCSS") +
  theme_bw()

viz <- animint(
  cluster = p_cluster,
  wcss = p_wcss,
  title = "K-Means Clustering",
  time = list(variable = "iter", ms = 1000),
  source = "https://github.com/AditiSah05/animint2-gsoc-tests/blob/main/medium/kmeans_clustering.R"
)

animint2dir(viz, out.dir = "kmeans-viz", open.browser = TRUE)
# animint2pages(viz, "kmeans-clustering-viz")
