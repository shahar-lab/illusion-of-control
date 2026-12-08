# reads: artifacts/df_hdi.rds · writes: output/05_hdi_by_n.pdf, output/05_hdi_by_n.png

df_hdi <- readRDS(file.path(artifacts_dir, "df_hdi.rds"))

df_width_mean <- df_hdi |>
  summarise(width_mean = mean(hdi_width), .by = n_participants)

# ASSUMED[two panels; x axis on a log scale, so 50 to 1000 are evenly readable]
x_axis <- scale_x_log10(breaks = sample_sizes)

#### PANEL A: THE 95% HDIs THEMSELVES ####
# One vertical line per data set, side by side within each sample size.
# Dashed line: the true slope location.

p_hdi <- ggplot(df_hdi, aes(x = n_participants, group = dataset)) +
  geom_hline(yintercept = mu_b1, linetype = "dashed", colour = "gray40") +
  geom_linerange(aes(ymin = hdi_low, ymax = hdi_high),
                 colour = "#0072B2", alpha = 0.6,
                 position = position_dodge(width = 0.15)) +
  geom_point(aes(y = slope_mean),
             colour = "#0072B2", size = 0.8,
             position = position_dodge(width = 0.15)) +
  x_axis +
  labs(x = "Number of participants",
       y = "Slope location: 95% HDI") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank())

#### PANEL B: THE WIDTH OF THE 95% HDI ####
# Grey points: one per data set. Orange: the mean over data sets.
# Dashed line: the target width.

p_width <- ggplot(df_hdi, aes(x = n_participants, y = hdi_width)) +
  geom_hline(yintercept = target_width, linetype = "dashed", colour = "gray40") +
  geom_point(colour = "gray50", alpha = 0.6,
             position = position_jitter(width = 0.02, height = 0, seed = 1)) +
  geom_line(data = df_width_mean, aes(y = width_mean), colour = "#E69F00", linewidth = 1) +
  geom_point(data = df_width_mean, aes(y = width_mean), colour = "#E69F00", size = 3) +
  x_axis +
  labs(x = "Number of participants",
       y = "Width of the 95% HDI of the slope location") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank())

#### COMBINE AND SAVE ####

p_final <- (p_hdi / p_width) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "05_hdi_by_n"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final,
       width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final,
       width = 10, height = 8, dpi = 300, bg = "white")
