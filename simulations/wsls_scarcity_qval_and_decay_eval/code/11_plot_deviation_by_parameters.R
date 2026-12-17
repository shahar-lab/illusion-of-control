# reads: artifacts/scarcity_effect.rds · writes: output/11_deviation_by_parameters.{pdf,png}

#### PLOT DEVIATION AGAINST TRUE PARAMETERS ####

scarcity_effect <- read_rds(file.path(artifacts_dir, "scarcity_effect.rds"))

param_labels <- c(alpha_rl = "alpha_rl", beta_rl = "log(beta_rl)",
                  alpha_per = "alpha_per", beta_per = "beta_per")

# beta_rl = exp(N(1, 0.5)) is shown on its latent (log) scale, since panels share one x transform
df_plot <- scarcity_effect |>
  filter(!is.na(deviation)) |>
  mutate(beta_rl = log(beta_rl)) |>
  pivot_longer(all_of(names(param_labels)), names_to = "param", values_to = "true_value") |>
  mutate(param = factor(param_labels[param], levels = param_labels))
# df_plot: ? x 10 (up to 9000 rows x 4 parameters = 36000)

# ASSUMED[layout]: rows = measures, columns = parameters; the null repeat in grey as reference
p <- ggplot(df_plot, aes(x = true_value, y = deviation, colour = comparison)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.5) +
  geom_point(alpha = 0.06, size = 0.5) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, linewidth = 0.9) +
  facet_grid(measure ~ param, scales = "free_x") +
  scale_colour_manual(values = comparison_colours, name = NULL) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom") +
  labs(x = "True parameter value", y = "Deviation from the agent's own value at 0.5")

plot_name <- "11_deviation_by_parameters"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 12, height = 9, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 12, height = 9, dpi = 300, bg = "white")
