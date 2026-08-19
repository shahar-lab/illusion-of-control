#### PARAMETER RECOVERY SCATTER PLOTS ####

individual_params <- read_csv(file.path(artifacts_dir, "individual_params.csv"), show_col_types = FALSE)
recovered_medians <- read_csv(file.path(artifacts_dir, "recovered_medians.csv"), show_col_types = FALSE)

recovery_df <- individual_params |>
  rename(alpha_true = alpha, beta_true = beta) |>
  left_join(recovered_medians, by = "subject")

p_alpha <- ggplot(recovery_df, aes(x = alpha_true, y = alpha)) +
  geom_point(size = 2.5, alpha = 0.6, color = "#1b9e77") +
  geom_smooth(method = "lm", se = FALSE, color = "#1b9e77", linewidth = 0.8) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.7) +
  coord_equal() +
  annotate("text", x = Inf, y = -Inf, hjust = 1.1, vjust = -0.5,
           label = paste0("r = ", round(cor(recovery_df$alpha_true, recovery_df$alpha), 2)),
           size = 4, fontface = "italic") +
  labs(x = "True α", y = "Recovered α (median)") +
  theme_minimal() +
  theme(panel.grid.minor = element_blank())

p_beta <- ggplot(recovery_df, aes(x = beta_true, y = beta)) +
  geom_point(size = 2.5, alpha = 0.6, color = "#d95f02") +
  geom_smooth(method = "lm", se = FALSE, color = "#d95f02", linewidth = 0.8) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.7) +
  coord_equal() +
  annotate("text", x = Inf, y = -Inf, hjust = 1.1, vjust = -0.5,
           label = paste0("r = ", round(cor(recovery_df$beta_true, recovery_df$beta), 2)),
           size = 4, fontface = "italic") +
  labs(x = "True β", y = "Recovered β (median)") +
  theme_minimal() +
  theme(panel.grid.minor = element_blank())

p_combined <- (p_alpha | p_beta) +
  plot_annotation(title = "Parameter Recovery (N=35)", tag_levels = "A")

ggsave(file.path(output_dir, "param_recovery.png"), p_combined, width = 10, height = 5)
ggsave(file.path(output_dir, "param_recovery.pdf"), p_combined, width = 10, height = 5)

cat("Saved: param_recovery.png, param_recovery.pdf\n")
