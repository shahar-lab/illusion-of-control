# reads: nothing · writes: artifacts/df_sim.rds

#### SIMULATE ALL DATA SETS ####
# One data set for every sample size and repetition.
# Each participant gets an intercept b0 and a slope b1, drawn independently.
# On every trial a reward is drawn with probability p_win. The probability of staying on
# trial t depends on the reward of trial t - 1, so trial 1 has no stay observation and each
# participant contributes n_trials - 1 rows.
# ASSUMED[150 trials as one continuous sequence, with no blocks]

set.seed(simulation_seed)

datasets <- list()

for (sample_size in sample_sizes) {
  for (dataset_id in 1:n_datasets) {

    # participant-level parameters
    participants <- tibble(
      participant = 1:sample_size,
      b0          = rnorm(sample_size, mean = mu_b0, sd = sd_b0),
      b1          = rnorm(sample_size, mean = mu_b1, sd = sd_b1)
    )

    # trial-level data
    df <- expand_grid(participant = 1:sample_size, trial = 1:n_trials) |>
      left_join(participants, by = "participant") |>
      mutate(reward = rbinom(n(), size = 1, prob = p_win)) |>
      mutate(reward_prev = lag(reward), .by = participant) |>
      filter(trial > 1) |>
      mutate(stay = rbinom(n(), size = 1, prob = plogis(b0 + b1 * reward_prev)))

    # label the data set and keep it
    df <- df |>
      mutate(n_participants = sample_size, dataset = dataset_id)

    datasets[[length(datasets) + 1]] <- df
  }
}

df_sim <- bind_rows(datasets) |>
  select(n_participants, dataset, participant, trial, reward_prev, stay, b0, b1)

# Sanity check: one data set per sample size and repetition, n_trials - 1 rows per participant
print(count(df_sim, n_participants, name = "rows"))

saveRDS(df_sim, file.path(artifacts_dir, "df_sim.rds"))
