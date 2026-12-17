# reads: artifacts/wsls_by_agent.rds · writes: output/07_wsls_effect_by_parameters.{pdf,png}

#### PLOT WSLS EFFECT AGAINST TRUE PARAMETERS ####

wsls_by_agent <- read_rds(file.path(artifacts_dir, "wsls_by_agent.rds"))

df_plot <- wsls_by_agent |>
  filter(condition != null_condition, !is.na(wsls_effect)) |>
  mutate(p_win = factor(p_win, levels = p_win_levels))
# df_plot: 3000 x 12 (3 levels x 1000 agents; none dropped in the 17 Dec run)

# ASSUMED[researcher chose "effect vs alpha, beta"; the winning model has four parameters]:
# one panel per parameter, alpha_rl and beta_rl first, then alpha_per and beta_per.
# beta_rl is shown on a log axis because it is exp(N(1, 0.5)).
panel_for <- function(param, x_label, log_x = FALSE) {
  p <- ggplot(df_plot, aes(x = .data[[param]], y = wsls_effect, colour = p_win)) +
    geom_hline(yintercept = 0, linetype = "dashed", colour = "grey60", linewidth = 0.5) +
    geom_point(alpha = 0.15, size = 0.8) +
    geom_smooth(method = "loess", formula = y ~ x, se = FALSE, linewidth = 0.9) +
    scale_colour_manual(values = scarcity_colours, name = "p(win)") +
    theme_minimal(base_size = 13) +
    theme(panel.grid.minor = element_blank(), aspect.ratio = 1) +
    labs(x = x_label, y = "WSLS effect")
  if (log_x) p <- p + scale_x_log10()
  p
}

p_alpha_rl  <- panel_for("alpha_rl",  "True alpha_rl")
p_beta_rl   <- panel_for("beta_rl",   "True beta_rl (log scale)", log_x = TRUE)
p_alpha_per <- panel_for("alpha_per", "True alpha_per")
p_beta_per  <- panel_for("beta_per",  "True beta_per")

p_final <- (p_alpha_rl | p_beta_rl) / (p_alpha_per | p_beta_per) +
  plot_layout(guides = "collect") +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "07_wsls_effect_by_parameters"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
