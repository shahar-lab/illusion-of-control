#### POPULATION POSTERIORS VS. TRUE GENERATING VALUES ####

population_posteriors <- read_rds(file.path(artifacts_dir, "population_posteriors.rds"))
population_params <- read_csv(file.path(artifacts_dir, "population_params.csv"), show_col_types = FALSE)

link_functions <- list(
  alpha = plogis,
  beta = exp
)

population_posteriors_long <- population_posteriors |>
  select(mu_alpha, mu_beta) |>
  pivot_longer(
    cols = everything(),
    names_to = "param_raw",
    values_to = "posterior_draw"
  ) |>
  mutate(
    param = gsub("mu_", "", param_raw)
  )

true_values <- tibble(
  param = c("alpha", "beta"),
  link = c("inv_logit", "exp"),
  true_value = c(
    plogis(population_params$mu[population_params$param == "alpha"]),
    exp(population_params$mu[population_params$param == "beta"])
  )
)

p_alpha <- ggplot(
  population_posteriors_long |> filter(param == "alpha"),
  aes(x = posterior_draw)
) +
  ggdist::stat_slab(aes(fill = after_stat(x > true_values$true_value[1])), alpha = 0.7) +
  ggdist::stat_pointinterval(color = "#1b9e77", size = 1) +
  geom_vline(
    data = filter(true_values, param == "alpha"),
    aes(xintercept = true_value),
    linetype = "dashed", color = "red", linewidth = 1
  ) +
  scale_fill_manual(values = c("TRUE" = "#1b9e77", "FALSE" = "#d95f02"), guide = "none") +
  labs(x = "α (population posterior)", y = "Density") +
  theme_minimal() +
  theme(panel.grid.minor = element_blank())

p_beta <- ggplot(
  population_posteriors_long |> filter(param == "beta"),
  aes(x = posterior_draw)
) +
  ggdist::stat_slab(aes(fill = after_stat(x > true_values$true_value[2])), alpha = 0.7) +
  ggdist::stat_pointinterval(color = "#d95f02", size = 1) +
  geom_vline(
    data = filter(true_values, param == "beta"),
    aes(xintercept = true_value),
    linetype = "dashed", color = "red", linewidth = 1
  ) +
  scale_fill_manual(values = c("TRUE" = "#d95f02", "FALSE" = "#1b9e77"), guide = "none") +
  labs(x = "β (population posterior)", y = "Density") +
  theme_minimal() +
  theme(panel.grid.minor = element_blank())

p_combined <- (p_alpha | p_beta) +
  plot_annotation(
    title = "Population Posteriors vs. True Generating Values",
    subtitle = "Red dashed line = true value; points/intervals = posterior median & 66/90% CI",
    tag_levels = "A"
  )

ggsave(file.path(output_dir, "population_posteriors.png"), p_combined, width = 10, height = 5)
ggsave(file.path(output_dir, "population_posteriors.pdf"), p_combined, width = 10, height = 5)

cat("Saved: population_posteriors.png, population_posteriors.pdf\n")
