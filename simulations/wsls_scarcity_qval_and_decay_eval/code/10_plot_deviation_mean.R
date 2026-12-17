# reads: artifacts/scarcity_effect.rds · writes: output/10_deviation_mean.{pdf,png}

#### PLOT MEAN DEVIATION FROM BASELINE ####

scarcity_effect <- read_rds(file.path(artifacts_dir, "scarcity_effect.rds"))

# ASSUMED[the 0.5 point]: plotted from the null repeat (0.5 again - 0.5) rather than as an
# exact zero, so its interval shows how far the mean moves by chance alone.
condition_x <- c("0.2" = 0.2, "0.5_repeat" = 0.5, "0.8" = 0.8)

df_mean <- scarcity_effect |>
  filter(!is.na(deviation)) |>
  group_by(condition, measure) |>
  summarise(n     = n(),
            mean  = mean(deviation),
            lower = mean - qt(0.975, n - 1) * sd(deviation) / sqrt(n),
            upper = mean + qt(0.975, n - 1) * sd(deviation) / sqrt(n),
            .groups = "drop") |>
  mutate(p_win = condition_x[condition])
# df_mean: 9 x 7 (3 conditions x 3 measures)

dodge <- position_dodge(width = 0.06)

p <- ggplot(df_mean, aes(x = p_win, y = mean, colour = measure, group = measure)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_line(position = dodge, linewidth = 0.8) +
  geom_errorbar(aes(ymin = lower, ymax = upper), position = dodge, width = 0.04, linewidth = 0.9) +
  geom_point(position = dodge, size = 3.5) +
  scale_colour_manual(values = measure_colours, name = NULL) +
  scale_x_continuous(breaks = c(0.2, 0.5, 0.8),
                     labels = c("0.2", "0.5\n(repeat)", "0.8")) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank()) +
  labs(x = "Reward probability p(win)",
       y = "Mean deviation from the agent's own value at 0.5")

plot_name <- "10_deviation_mean"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 8, dpi = 300, bg = "white")
