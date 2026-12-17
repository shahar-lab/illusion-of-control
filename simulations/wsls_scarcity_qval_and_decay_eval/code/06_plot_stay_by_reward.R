# reads: artifacts/wsls_by_agent.rds · writes: output/06_stay_by_reward.{pdf,png}

#### PLOT P(STAY) AFTER WIN AND AFTER LOSS ####

wsls_by_agent <- read_rds(file.path(artifacts_dir, "wsls_by_agent.rds"))

df_plot <- wsls_by_agent |>
  filter(condition != null_condition) |>
  select(p_win, subject, p_stay_win, p_stay_lose) |>
  pivot_longer(c(p_stay_win, p_stay_lose), names_to = "previous", values_to = "p_stay") |>
  filter(!is.na(p_stay)) |>
  mutate(previous = factor(previous, levels = c("p_stay_lose", "p_stay_win"),
                           labels = c("after loss", "after win")),
         p_win    = factor(p_win, levels = p_win_levels))
# df_plot: ? x 4 (up to 3 levels x 1000 agents x 2 sides)

df_mean <- df_plot |>
  group_by(p_win, previous) |>
  summarise(n     = n(),
            mean  = mean(p_stay),
            se    = sd(p_stay) / sqrt(n),
            lower = mean - qt(0.975, n - 1) * se,
            upper = mean + qt(0.975, n - 1) * se,
            .groups = "drop")
# df_mean: 6 x 7 (3 levels x 2 sides)

# ASSUMED[layout not specified]: x = previous outcome, one colour per scarcity level,
# agents as faint jittered dots, condition means +- 95% CI on top
dodge <- position_dodge(width = 0.5)

p <- ggplot(df_plot, aes(x = previous, y = p_stay, colour = p_win)) +
  geom_point(position = position_jitterdodge(jitter.width = 0.12, dodge.width = 0.5),
             alpha = 0.08, size = 0.8) +
  geom_errorbar(data = df_mean, aes(x = previous, ymin = lower, ymax = upper, colour = p_win),
                inherit.aes = FALSE, position = dodge, width = 0.15, linewidth = 1) +
  geom_point(data = df_mean, aes(x = previous, y = mean, colour = p_win),
             inherit.aes = FALSE, position = dodge, size = 3.5) +
  geom_line(data = df_mean, aes(x = previous, y = mean, colour = p_win, group = p_win),
            inherit.aes = FALSE, position = dodge, linewidth = 0.8) +
  scale_colour_manual(values = scarcity_colours, name = "p(win)") +
  scale_y_continuous(limits = c(0, 1)) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank()) +
  labs(x = "Previous trial", y = "P(stay)")

plot_name <- "06_stay_by_reward"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p, width = 10, height = 8, dpi = 300, bg = "white")
