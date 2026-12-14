# reads: output/05_hdi_by_n.csv · writes: output/06_hdi_by_n.pdf, output/06_hdi_by_n.png

df_hdi_by_n <- read_csv(file.path(output_dir, "05_hdi_by_n.csv"), show_col_types = FALSE)

#### ONE LINE PER EFFECT ####
# Points: the mean width over the data sets. Error bars: their SD.
# Black: the pooled effect, from the shared-slope model (solid; the target) and as the average
# of the three group effects (dashed). Colours: each group's own effect.
# Dashed grey line: the target width for the pooled effect.

effect_labels <- c(pooled  = "Pooled: shared slope",
                   average = "Pooled: average of groups",
                   p20     = "p = .2 group",
                   p50     = "p = .5 group",
                   p80     = "p = .8 group")
effect_colours <- c("#000000", "#000000", "#E69F00", "#56B4E9", "#009E73")   # Okabe-Ito
effect_lines   <- c("solid", "dashed", "solid", "solid", "solid")
names(effect_colours) <- names(effect_lines) <- effect_labels

df_plot <- df_hdi_by_n |>
  mutate(effect = factor(effect_labels[effect], levels = effect_labels))

dodge <- position_dodge(width = 8)   # ASSUMED[small horizontal offset so error bars do not overlap]

p <- ggplot(df_plot, aes(x = total_n, y = width_mean, colour = effect, linetype = effect)) +
  geom_hline(yintercept = target_width, linetype = "dashed", colour = "gray40") +
  geom_errorbar(aes(ymin = width_mean - width_sd, ymax = width_mean + width_sd),
                width = 0, linetype = "solid", position = dodge) +
  geom_line(position = dodge) +
  geom_point(size = 2, position = dodge) +
  scale_colour_manual(values = effect_colours) +
  scale_linetype_manual(values = effect_lines) +
  scale_x_continuous(breaks = total_sizes) +
  labs(x = "Total number of participants (three groups together)",
       y = "Width of the 95% HDI of the reward effect",
       colour = NULL, linetype = NULL) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")

plot_name <- "06_hdi_by_n"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p,
       width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p,
       width = 10, height = 8, dpi = 300, bg = "white")
