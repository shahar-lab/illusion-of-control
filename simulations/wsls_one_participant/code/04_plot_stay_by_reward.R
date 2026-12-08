# reads: artifacts/simulated_data.rds · writes: output/04_stay_by_reward.pdf, output/04_stay_by_reward.png

df <- readRDS(file.path(artifacts_dir, "simulated_data.rds"))


#### OBSERVED vs TRUE P(stay) ####

# observed = the proportion of stays this participant actually produced
# true     = the probability they were generated with (p_stay is the same on every trial
#            with the same reward_prev, so first() picks it up)
stay_summary <- df |>
  summarise(
    n_trials = n(),
    n_stays  = sum(stay),
    observed = mean(stay),
    true     = first(p_stay),
    .by      = reward_prev
  ) |>
  arrange(reward_prev) |>
  mutate(previous_outcome = factor(if_else(reward_prev == 1, "win", "loss"), levels = c("loss", "win")))

print(stay_summary)


#### FIGURE ####

# ASSUMED[shapes]: filled circle = observed, open diamond = true; grey only, nothing is grouped.
p <- ggplot(stay_summary, aes(x = previous_outcome)) +
  geom_point(aes(y = true,     shape = "true"),     size = 5, colour = "gray30", stroke = 1.2) +
  geom_point(aes(y = observed, shape = "observed"), size = 4, colour = "gray30", fill = "gray50") +
  geom_text(aes(y = observed, label = paste0("n = ", n_trials)), nudge_x = 0.12, hjust = 0, size = 4) +
  scale_shape_manual(values = c(observed = 21, true = 5), name = NULL) +
  scale_y_continuous(limits = c(0, 1)) +
  labs(x = "Previous outcome", y = "P(stay)") +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank())


#### SAVE ####

plot_name <- "04_stay_by_reward"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p,
       width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p,
       width = 10, height = 8, dpi = 300, bg = "white")
