# reads: artifacts/scarcity_effect.rds · writes: output/09_deviation_dots.{pdf,png}

#### PLOT EVERY AGENT'S DEVIATION FROM BASELINE ####

scarcity_effect <- read_rds(file.path(artifacts_dir, "scarcity_effect.rds"))

df_plot <- scarcity_effect |>
  filter(!is.na(deviation))
# df_plot: 9000 x 12 (no NA deviations in the 17 Dec run)

df_mean <- df_plot |>
  group_by(comparison, measure) |>
  summarise(n     = n(),
            mean  = mean(deviation),
            lower = mean - qt(0.975, n - 1) * sd(deviation) / sqrt(n),
            upper = mean + qt(0.975, n - 1) * sd(deviation) / sqrt(n),
            .groups = "drop")
# df_mean: 9 x 6 (3 comparisons x 3 measures)

# ASSUMED[dot histogram with three groups]: one row of dots per comparison inside each
# measure's panel, rather than a count axis; the mean +- 95% CI sits just under each row.
# ASSUMED[x range]: the observed range widened 10%, not the theoretical [-1, 1],
# which would squeeze the dots into the middle third of the panel.
r          <- range(df_plot$deviation)
full_range <- c(r[1] - 0.10 * diff(r), r[2] + 0.10 * diff(r))

p <- ggplot(df_plot, aes(x = deviation, y = comparison, fill = comparison, colour = comparison)) +
  geom_dots(layout = "bin", binwidth = NA, alpha = 0.6, overflow = "compress", scale = 0.7,
            position = position_nudge(y = 0.05)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40", linewidth = 0.6) +
  geom_errorbarh(data = df_mean, aes(xmin = lower, xmax = upper, y = comparison, colour = comparison),
                 inherit.aes = FALSE, height = 0.08, linewidth = 0.9,
                 position = position_nudge(y = -0.08)) +
  geom_point(data = df_mean, aes(x = mean, y = comparison, colour = comparison),
             inherit.aes = FALSE, size = 2.5, position = position_nudge(y = -0.08)) +
  facet_wrap(~ measure, nrow = 1) +
  scale_fill_manual(values = comparison_colours, guide = "none") +
  scale_colour_manual(values = comparison_colours, guide = "none") +
  scale_x_continuous(breaks = seq(-0.5, 0.5, by = 0.25)) +
  coord_cartesian(xlim = full_range) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), panel.spacing = unit(2, "lines")) +
  labs(x = "Deviation from the agent's own value at p(win) = 0.5", y = NULL)

plot_name <- "09_deviation_dots"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 12, height = 6, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 12, height = 6, dpi = 300, bg = "white")
