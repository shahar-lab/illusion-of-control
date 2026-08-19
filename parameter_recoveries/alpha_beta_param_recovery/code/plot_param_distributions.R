#### PLOT PARAMETER DISTRIBUTIONS (SANITY CHECK) ####

cfg <- read_rds(file.path(artifacts_dir, "cfg.rds"))
individual_params <- read_csv(file.path(artifacts_dir, "individual_params.csv"), show_col_types = FALSE)

individual_params_long <- individual_params |>
  pivot_longer(
    cols = -subject,
    names_to = "param",
    values_to = "value"
  ) |>
  mutate(param = factor(param, levels = c("alpha", "beta")))

p <- ggplot(individual_params_long, aes(x = value, fill = param)) +
  geom_dotplot(binwidth = 0.02, alpha = 0.7) +
  facet_wrap(~param, scales = "free_x", nrow = 1) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Simulated Parameter Distributions (N=35)",
    x = "Parameter Value",
    y = "Density"
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank()
  )

ggsave(file.path(output_dir, "param_distributions.png"), p, width = 10, height = 5)
ggsave(file.path(output_dir, "param_distributions.pdf"), p, width = 10, height = 5)

cat("Saved: param_distributions.png, param_distributions.pdf\n")
