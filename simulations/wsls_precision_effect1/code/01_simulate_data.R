# reads: nothing · writes: nothing (defines simulate_dataset())

#### SIMULATE ONE DATA SET ####

simulate_dataset <- function(n_per_cond, mu_b1, sd_b1, seed, conds = names(conditions)) {
  set.seed(seed)
  n_sbj    <- n_per_cond * length(conds)
  n_trials <- n_blocks * trials_per_block

  participants <- tibble(
    participant = seq_len(n_sbj),
    condition   = rep(conds, each = n_per_cond),
    p_win       = rep(unname(conditions[conds]), each = n_per_cond),
    b0          = rnorm(n_sbj, mu_b0, sd_b0),
    b1          = rnorm(n_sbj, mu_b1, sd_b1)
  )

  trials <- participants |>
    slice(rep(seq_len(n_sbj), each = n_trials)) |>
    mutate(
      block  = rep(rep(seq_len(n_blocks), each = trials_per_block), n_sbj),
      trial  = rep(rep(seq_len(trials_per_block), n_blocks), n_sbj),
      reward = rbinom(n(), 1, p_win)
    ) |>
    group_by(participant, block) |>
    mutate(reward_prev = lag(reward)) |>
    ungroup() |>
    filter(trial > 1) |>
    mutate(stay = rbinom(n(), 1, plogis(b0 + b1 * reward_prev)))

  trial_data <- trials |>
    transmute(participant, condition = factor(condition, levels = conds), reward_prev, stay)

  count_data <- trial_data |>
    summarise(stays = sum(stay), n = n(), .by = c(participant, condition, reward_prev))

  list(trial = trial_data, count = count_data)
}
