# reads: artifacts/scarcity_effect.rds · writes: output/10_deviation_mean.{pdf,png}

#### PLOT MEAN DEVIATION FROM BASELINE ####

scarcity_effect <- read_rds(file.path(artifacts_dir, "scarcity_effect.rds"))

# 0.5 is the baseline: every agent's deviation there is 0 by definition, so it is drawn as an
# exact 0 with no interval (researcher's choice, 17 Dec 2026; the null repeat is not shown here)
condition_x <- c("0.2" = 0.2, "0.8" = 0.8)

# WSLS effect only (the researcher dropped the two stay sides from this figure on 17 Dec 2026;
# they are still in output/08_scarcity_effect.csv and figure 09)
df_mean <- scarcity_effect |>
  filter(!is.na(deviation), condition %in% names(condition_x),
         measure == measure_labels[["wsls_effect"]]) |>
  group_by(condition) |>
  summarise(n     = n(),
            mean  = mean(deviation),
            lower = mean - qt(0.975, n - 1) * sd(deviation) / sqrt(n),
            upper = mean + qt(0.975, n - 1) * sd(deviation) / sqrt(n),
            .groups = "drop") |>
  mutate(p_win = condition_x[condition])
# df_mean: 2 x 6 (0.2 and 0.8)

df_line <- bind_rows(df_mean, tibble(condition = baseline_condition, mean = 0, p_win = 0.5)) |>
  arrange(p_win)
# df_line: 3 x 6 (0.2, the 0.5 baseline at 0, 0.8)

p <- ggplot(df_line, aes(x = p_win, y = mean)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.6) +
  geom_line(colour = measure_colours[["WSLS effect"]], linewidth = 0.8) +
  geom_errorbar(data = df_mean, aes(ymin = lower, ymax = upper),
                colour = measure_colours[["WSLS effect"]], width = 0.04, linewidth = 0.9) +
  geom_point(colour = measure_colours[["WSLS effect"]], size = 3.5) +
  scale_x_continuous(breaks = c(0.2, 0.5, 0.8),
                     labels = c("0.2", "0.5\n(baseline)", "0.8")) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank()) +
  labs(x = "Reward probability p(win)",
       y = "Mean deviation in WSLS effect from the agent's own value at 0.5")

plot_name <- "10_deviation_mean"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 8, dpi = 300, bg = "white")
