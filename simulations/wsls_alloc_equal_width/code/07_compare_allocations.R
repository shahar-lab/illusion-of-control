# reads: output/05_hdi_by_n.csv, wsls_alloc_equal_n/output/05_hdi_by_n.csv
# writes: output/07_compare_allocations.pdf, output/07_compare_allocations.png

#### BOTH ALLOCATIONS IN ONE TABLE ####
# The equal-N study must have finished: its 05 table is read from its own output folder.

equal_n_file <- file.path(equal_n_output_dir, "05_hdi_by_n.csv")
if (!file.exists(equal_n_file)) stop("Run simulations/wsls_alloc_equal_n/main.R first: ", equal_n_file)

df_both <- bind_rows(
  read_csv(equal_n_file, show_col_types = FALSE),
  read_csv(file.path(output_dir, "05_hdi_by_n.csv"), show_col_types = FALSE)
)

#### ONE PANEL PER ALLOCATION, SAME Y AXIS ####
# Same lines and colours as 06. The panels share the y axis, so the two allocations can be
# compared at a glance.

effect_labels <- c(pooled  = "Pooled: shared slope",
                   average = "Pooled: average of groups",
                   p20     = "p = .2 group",
                   p50     = "p = .5 group",
                   p80     = "p = .8 group")
effect_colours <- c("#000000", "#000000", "#E69F00", "#56B4E9", "#009E73")   # Okabe-Ito
effect_lines   <- c("solid", "dashed", "solid", "solid", "solid")
names(effect_colours) <- names(effect_lines) <- effect_labels

allocation_labels <- c(equal_n     = "Equal N in every group",
                       equal_width = "Group sizes set for equal per-group HDI width")

df_plot <- df_both |>
  mutate(effect     = factor(effect_labels[effect], levels = effect_labels),
         allocation = factor(allocation_labels[allocation], levels = allocation_labels))

dodge <- position_dodge(width = 8)

p <- ggplot(df_plot, aes(x = total_n, y = width_mean, colour = effect, linetype = effect)) +
  geom_hline(yintercept = target_width, linetype = "dashed", colour = "gray40") +
  geom_errorbar(aes(ymin = width_mean - width_sd, ymax = width_mean + width_sd),
                width = 0, linetype = "solid", position = dodge) +
  geom_line(position = dodge) +
  geom_point(size = 2, position = dodge) +
  facet_wrap(~ allocation) +
  scale_colour_manual(values = effect_colours) +
  scale_linetype_manual(values = effect_lines) +
  scale_x_continuous(breaks = total_sizes) +
  labs(x = "Total number of participants (three groups together)",
       y = "Width of the 95% HDI of the reward effect",
       colour = NULL, linetype = NULL) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), legend.position = "bottom")

plot_name <- "07_compare_allocations"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p,
       width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p,
       width = 10, height = 8, dpi = 300, bg = "white")
