# reads: artifacts/simulated_data.rds, artifacts/true_parameters.rds
# writes: artifacts/wsls_by_agent.rds, output/04_wsls_by_scarcity.csv

#### STAY TRIALS ####

df              <- read_rds(file.path(artifacts_dir, "simulated_data.rds"))
true_parameters <- read_rds(file.path(artifacts_dir, "true_parameters.rds"))

# stay = same card as the previous trial; trial 1 has no previous trial and is dropped
df_stay <- df |>
  arrange(condition, subject, trial) |>
  group_by(condition, subject) |>
  mutate(reward_oneback = lag(reward),
         stay_ch        = as.integer(ch_card == lag(ch_card))) |>
  ungroup() |>
  filter(trial > 1)
# df_stay: 596000 x 11 (4 conditions x 1000 agents x 149 trials)

#### WSLS PER AGENT ####

# An agent with no wins (or no losses) in a condition gets NA for that side
wsls_by_agent <- df_stay |>
  group_by(condition, p_win, subject) |>
  summarise(n_win       = sum(reward_oneback == 1),
            n_lose      = sum(reward_oneback == 0),
            p_stay_win  = if (n_win  > 0) mean(stay_ch[reward_oneback == 1]) else NA_real_,
            p_stay_lose = if (n_lose > 0) mean(stay_ch[reward_oneback == 0]) else NA_real_,
            .groups = "drop") |>
  mutate(wsls_effect = p_stay_win - p_stay_lose) |>
  left_join(true_parameters, by = "subject")
# wsls_by_agent: 4000 x 12 (4 conditions x 1000 agents)

#### SUMMARY PER LEVEL ####

mean_ci <- function(x) {
  x  <- x[!is.na(x)]
  se <- sd(x) / sqrt(length(x))
  tq <- qt(0.975, df = length(x) - 1)
  c(mean = mean(x), lower = mean(x) - tq * se, upper = mean(x) + tq * se)
}

wsls_summary <- wsls_by_agent |>
  pivot_longer(c(p_stay_win, p_stay_lose, wsls_effect), names_to = "measure") |>
  group_by(condition, p_win, measure) |>
  summarise(n_agents = sum(!is.na(value)),
            n_na     = sum(is.na(value)),
            mean     = mean_ci(value)["mean"],
            ci_lower = mean_ci(value)["lower"],
            ci_upper = mean_ci(value)["upper"],
            sd       = sd(value, na.rm = TRUE),
            .groups  = "drop")
# wsls_summary: 12 x 9 (4 conditions x 3 measures)

write_rds(wsls_by_agent, file.path(artifacts_dir, "wsls_by_agent.rds"))
write_csv(wsls_summary,  file.path(output_dir, "04_wsls_by_scarcity.csv"))

print(wsls_summary, width = Inf)
