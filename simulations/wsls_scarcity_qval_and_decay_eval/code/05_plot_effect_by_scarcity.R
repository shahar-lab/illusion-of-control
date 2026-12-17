# reads: artifacts/wsls_by_agent.rds · writes: output/05_wsls_effect_by_scarcity.{pdf,png}

#### PLOT WSLS EFFECT BY SCARCITY ####

wsls_by_agent <- read_rds(file.path(artifacts_dir, "wsls_by_agent.rds"))

df_plot <- wsls_by_agent |>
  filter(condition != null_condition, !is.na(wsls_effect)) |>
  mutate(p_win = factor(p_win, levels = p_win_levels))
# df_plot: ? x 12 (up to 3 levels x 1000 agents; agents with no wins or no losses dropped)

# Condition mean with the 95% CI of the mean (t-based)
df_mean <- df_plot |>
  group_by(p_win) |>
  summarise(n     = n(),
            mean  = mean(wsls_effect),
            se    = sd(wsls_effect) / sqrt(n),
            lower = mean - qt(0.975, n - 1) * se,
            upper = mean + qt(0.975, n - 1) * se,
            .groups = "drop")
# df_mean: 3 x 6 (one row per level)

p <- ggplot(df_plot, aes(x = p_win, y = wsls_effect)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_line(aes(group = subject), colour = "grey70", alpha = 0.08, linewidth = 0.3) +
  geom_point(colour = "grey50", alpha = 0.15, size = 1) +
  geom_errorbar(data = df_mean, aes(x = p_win, ymin = lower, ymax = upper, colour = p_win),
                inherit.aes = FALSE, width = 0.12, linewidth = 1) +
  geom_point(data = df_mean, aes(x = p_win, y = mean, colour = p_win),
             inherit.aes = FALSE, size = 4) +
  geom_line(data = df_mean, aes(x = p_win, y = mean, group = 1),
            inherit.aes = FALSE, colour = "black", linewidth = 0.8) +
  scale_colour_manual(values = scarcity_colours, guide = "none") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank()) +
  labs(x = "Reward probability p(win)",
       y = "WSLS effect: P(stay | win) - P(stay | lose)")

plot_name <- "05_wsls_effect_by_scarcity"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 8, dpi = 300, bg = "white")
