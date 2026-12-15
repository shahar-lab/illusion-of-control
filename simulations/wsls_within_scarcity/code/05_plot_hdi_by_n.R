# reads: output/04_hdi_by_n.csv · writes: output/05_hdi_by_n.pdf, output/05_hdi_by_n.png

df_hdi_by_n <- read_csv(file.path(output_dir, "04_hdi_by_n.csv"), show_col_types = FALSE)

#### ONE LINE PER EFFECT, ONE PANEL PER SCENARIO ####
# Points: the width of each effect's 95% HDI (one data set per N, so no error bars).
# Solid lines: the reward effect in each condition and its average. Dashed lines: the
# differences between conditions. Dashed grey line: the target width for the p = .5 effect.

effect_labels <- c(p50          = "Reward effect, p = .5 (target)",
                   p20          = "Reward effect, p = .2",
                   p80          = "Reward effect, p = .8",
                   average      = "Reward effect, average of the 3",
                   change_20_50 = "Change, .2 - .5",
                   change_80_50 = "Change, .8 - .5",
                   change_80_20 = "Change, .8 - .2")
effect_colours <- c("#000000", "#E69F00", "#009E73", "#999999",   # Okabe-Ito, grey for the average
                    "#E69F00", "#009E73", "#CC79A7")
effect_lines   <- c("solid", "solid", "solid", "solid", "dashed", "dashed", "dashed")
names(effect_colours) <- names(effect_lines) <- effect_labels

df_plot <- df_hdi_by_n |>
  mutate(effect   = factor(effect_labels[effect], levels = effect_labels),
         scenario = factor(sprintf("SD of the scarcity change = %.2f", sd_change)))

p <- ggplot(df_plot, aes(x = n_participants, y = width_mean,
                         colour = effect, linetype = effect)) +
  geom_hline(yintercept = target_width, linetype = "dashed", colour = "gray40") +
  geom_line() +
  geom_point(size = 1.8) +
  facet_wrap(~ scenario) +
  scale_colour_manual(values = effect_colours) +
  scale_linetype_manual(values = effect_lines) +
  scale_x_continuous(breaks = seq(100, 400, by = 50)) +
  labs(x = "Number of participants (each plays all three conditions)",
       y = "Width of the 95% HDI",
       colour = NULL, linetype = NULL) +
  guides(colour = guide_legend(ncol = 2)) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom",
        legend.key.width = unit(1.5, "cm"))

plot_name <- "05_hdi_by_n"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p,
       width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p,
       width = 10, height = 8, dpi = 300, bg = "white")
