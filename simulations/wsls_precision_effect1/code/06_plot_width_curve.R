# reads: artifacts/df_hdi.rds · writes: output/06_hdi_width_curve.pdf, output/06_hdi_width_curve.png

df_hdi <- readRDS(file.path(artifacts_dir, "df_hdi.rds"))

df_width_mean <- df_hdi |>
  summarise(width_mean = mean(hdi_width), .by = n_participants)

#### 1/sqrt(N) CURVE ####
# The HDI width shrinks roughly as 1/sqrt(N). Fit width = k / sqrt(N) to the
# mean widths, and solve for the N at which the curve reaches target_width.

fit_curve <- lm(width_mean ~ 0 + I(1 / sqrt(n_participants)), data = df_width_mean)
k_curve   <- unname(coef(fit_curve))
n_target  <- (k_curve / target_width)^2

cat(sprintf("1/sqrt(N) curve: k = %.3f; width reaches %.2f at N = %.1f\n",
            k_curve, target_width, n_target))

df_curve <- tibble(n_participants = exp(seq(log(40), log(1200), length.out = 200))) |>
  mutate(width = k_curve / sqrt(n_participants))

#### FIGURE ####
# Grey points: one per data set. Orange points: the mean over data sets.
# Orange line: the fitted 1/sqrt(N) curve. Dashed line: the target width.
# Dotted line: the N at which the curve reaches the target.

p_curve <- ggplot(df_hdi, aes(x = n_participants, y = hdi_width)) +
  geom_hline(yintercept = target_width, linetype = "dashed", colour = "gray40") +
  geom_line(data = df_curve, aes(y = width),
            colour = "#E69F00", linewidth = 0.8, alpha = 0.6) +
  geom_point(colour = "gray50", alpha = 0.6, size = 1.6,
             position = position_jitter(width = 0.04, height = 0, seed = 1)) +
  geom_point(data = df_width_mean, aes(y = width_mean), colour = "#E69F00", size = 3) +
  annotate("segment", x = n_target, xend = n_target, y = 0, yend = target_width,
           linetype = "dotted", colour = "gray30") +
  annotate("text", x = n_target * 1.07, y = target_width + 0.07,
           label = sprintf("N ≈ %.0f", n_target), hjust = 0, size = 4.5) +
  scale_x_log10(breaks = sample_sizes) +
  scale_y_continuous(limits = c(0, NA), breaks = seq(0, 0.6, 0.1)) +
  labs(x = "Number of participants (log scale)",
       y = "Width of the 95% HDI of the reward effect") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank())

plot_name <- "06_hdi_width_curve"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_curve,
       width = 10, height = 8, bg = "white", device = cairo_pdf)
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_curve,
       width = 10, height = 8, dpi = 300, bg = "white")
