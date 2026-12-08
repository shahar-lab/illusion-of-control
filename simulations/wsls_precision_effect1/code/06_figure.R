# reads: output/precision_fits.csv · writes: output/fig4_sample_size.png, output/fig4_sample_size.pdf

#### FIGURE 4 ####

plot_data <- read_csv(file.path(output_dir, "precision_fits.csv"), show_col_types = FALSE) |>
  add_count(scenario, n_per_cond, rep, name = "n_conds") |>
  filter(n_conds == max(n_conds)) |>
  summarise(width_avg = mean(width), .by = c(sd_b1, n_per_cond, rep)) |>
  summarise(width_mean = mean(width_avg), width_sd = sd(width_avg), .by = c(sd_b1, n_per_cond)) |>
  mutate(scenario_label = factor(sprintf("SD = %.2f", sd_b1), levels = sprintf("SD = %.2f", sort(unique(sd_b1)))))

scenario_colours <- setNames(c("#56B4E9", "#E69F00", "#D55E00"), levels(plot_data$scenario_label))

p <- ggplot(plot_data, aes(n_per_cond, width_mean, colour = scenario_label, group = scenario_label)) +
  geom_hline(yintercept = c(0.30, 0.40), linetype = "dotted", colour = "gray60", linewidth = 0.4) +
  geom_hline(yintercept = 0.20, linetype = "dashed", colour = "gray20", linewidth = 0.5) +
  geom_errorbar(aes(ymin = width_mean - width_sd, ymax = width_mean + width_sd), width = 0, linewidth = 0.5) +
  geom_line(linewidth = 0.6) +
  geom_point(size = 1.6) +
  scale_colour_manual(values = scenario_colours, name = "Between-participant SD\nof the reward effect") +
  scale_x_continuous(breaks = seq(0, 1000, 100)) +
  scale_y_continuous(breaks = seq(0, 2, 0.1)) +
  labs(x = "Participants per condition", y = "Width of 90% HDI of reward effect (log-odds)") +
  theme_minimal(base_size = 10) +
  theme(
    panel.grid.minor = element_blank(),
    plot.background  = element_rect(fill = "white", colour = NA),
    legend.position  = "inside",
    legend.position.inside = c(0.98, 0.98),
    legend.justification = c(1, 1),
    legend.background = element_rect(fill = "white", colour = "gray85"),
    axis.text   = element_text(size = 8, colour = "gray20"),
    legend.text = element_text(size = 8),
    legend.title = element_text(size = 8.5)
  )

ggsave(file.path(output_dir, "fig4_sample_size.pdf"), p, width = 16, height = 10, units = "cm", bg = "white")
ggsave(file.path(output_dir, "fig4_sample_size.png"), p, width = 16, height = 10, units = "cm", dpi = 300, bg = "white")
