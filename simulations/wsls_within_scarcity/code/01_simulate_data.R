# reads: nothing · writes: artifacts/df_sim.rds

#### SIMULATE ALL DATA SETS ####
# One data set for every scenario (SD of the change), N and repetition. Each participant has an
# intercept b0, a reward effect b1 at p = .5, and changes c20 and c80 to that effect on the
# p = .2 and p = .8 days. On each day they play n_trials trials, with rewards drawn at that
# day's p_win. Staying on trial t depends on the reward of trial t - 1 of the same day, so the
# first trial of every day has no stay observation.
# The trials are then counted: one row per participant, condition and previous outcome.

datasets <- list()

for (scenario in seq_along(sd_change_scenarios)) {
  sd_change <- sd_change_scenarios[scenario]

  for (n_participants in n_sizes) {
    for (dataset_id in 1:n_datasets) {

      # participant-level parameters
      participants <- tibble(
        participant = 1:n_participants,
        b0          = rnorm(n_participants, mean = mu_b0, sd = sd_b0),
        b1          = rnorm(n_participants, mean = mu_b1, sd = sd_b1),
        c20         = rnorm(n_participants, mean = mu_c,  sd = sd_change),
        c80         = rnorm(n_participants, mean = mu_c,  sd = sd_change)
      )

      # trial-level data: every participant plays every condition
      # size: n_participants * 3 conditions * n_trials rows, before dropping each day's first trial
      df_trials <- expand_grid(participant = participants$participant,
                               condition   = names(conditions),
                               trial       = 1:n_trials) |>
        left_join(participants, by = "participant") |>
        mutate(p_win = conditions[condition],
               d20   = as.integer(condition == "p20"),
               d80   = as.integer(condition == "p80"),
               slope = b1 + c20 * d20 + c80 * d80,
               reward = rbinom(n(), size = 1, prob = p_win)) |>
        mutate(reward_prev = lag(reward), .by = c(participant, condition)) |>
        filter(trial > 1) |>
        mutate(stay = rbinom(n(), size = 1, prob = plogis(b0 + slope * reward_prev)))

      # counts per participant, condition and previous outcome
      # size: n_participants * 3 conditions * 2 previous outcomes rows
      df_counts <- df_trials |>
        summarise(stays = sum(stay), n = n(),
                  .by = c(participant, condition, d20, d80, reward_prev)) |>
        mutate(scenario = scenario, sd_change = sd_change,
               n_participants = n_participants, dataset = dataset_id)

      datasets[[length(datasets) + 1]] <- df_counts
    }
  }
}

# size: 2 scenarios * sum(n_sizes) = 3250 participants * 6 rows = 39,000 rows
df_sim <- bind_rows(datasets) |>
  select(scenario, sd_change, n_participants, dataset, participant, condition,
         d20, d80, reward_prev, stays, n)

# Sanity check: 3 * (n_trials - 1) observations per participant, and the share of
# observations after a win close to each condition's p_win
print(summarise(df_sim, obs_per_person = sum(n) / n_distinct(participant),
                .by = c(scenario, n_participants, dataset)), n = Inf)
print(summarise(df_sim, prop_after_win = sum(n[reward_prev == 1]) / sum(n), .by = condition))

saveRDS(df_sim, file.path(artifacts_dir, "df_sim.rds"))
