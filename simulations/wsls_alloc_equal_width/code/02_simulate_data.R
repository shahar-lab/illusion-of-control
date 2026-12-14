# reads: artifacts/df_groups.rds · writes: artifacts/df_sim.rds

df_groups <- readRDS(file.path(artifacts_dir, "df_groups.rds"))

#### SIMULATE ALL DATA SETS ####
# One data set for every total N and repetition. Each participant is in one group, has an
# intercept b0 and a slope b1 drawn independently, and plays n_trials trials. On every trial a
# reward is drawn with the group's p_win. Staying on trial t depends on the reward of trial
# t - 1, so trial 1 has no stay observation.
# The trials are then counted: one row per participant and previous outcome, with the number
# of stays and the number of observations. The models are fitted to these counts.

set.seed(simulation_seed)

datasets <- list()

for (total_n in total_sizes) {
  sizes <- filter(df_groups, total_n == !!total_n)

  for (dataset_id in 1:n_datasets) {

    # participant-level parameters, numbered 1..total_n across the three groups
    participants <- tibble(
      condition = rep(sizes$condition, times = sizes$n_group),
      p_win     = rep(sizes$p_win,     times = sizes$n_group)
    ) |>
      mutate(
        participant = row_number(),
        b0          = rnorm(n(), mean = mu_b0, sd = sd_b0),
        b1          = rnorm(n(), mean = mu_b1, sd = sd_b1)
      )

    # trial-level data
    df_trials <- expand_grid(participant = participants$participant, trial = 1:n_trials) |>
      left_join(participants, by = "participant") |>
      mutate(reward = rbinom(n(), size = 1, prob = p_win)) |>
      mutate(reward_prev = lag(reward), .by = participant) |>
      filter(trial > 1) |>
      mutate(stay = rbinom(n(), size = 1, prob = plogis(b0 + b1 * reward_prev)))

    # counts per participant and previous outcome
    df_counts <- df_trials |>
      summarise(stays = sum(stay), n = n(), .by = c(participant, condition, reward_prev)) |>
      mutate(total_n = total_n, dataset = dataset_id)

    datasets[[length(datasets) + 1]] <- df_counts
  }
}

df_sim <- bind_rows(datasets) |>
  mutate(condition = factor(condition, levels = names(conditions))) |>
  select(total_n, dataset, participant, condition, reward_prev, stays, n)

# Sanity check: n_trials - 1 observations per participant, and the share of observations
# after a win close to each group's p_win
print(summarise(df_sim, obs_per_person = sum(n) / n_distinct(participant), .by = total_n))
print(summarise(df_sim, prop_after_win = sum(n[reward_prev == 1]) / sum(n), .by = condition))

saveRDS(df_sim, file.path(artifacts_dir, "df_sim.rds"))
