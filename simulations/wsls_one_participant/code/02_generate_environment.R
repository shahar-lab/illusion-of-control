# reads: settings from main.R · writes: artifacts/environment.rds

#### THE TRIAL GRID ####

# One row per trial: blocks 1..n_blocks, and trials 1..trials_per_block inside each block.
environment <- tibble(
  block = rep(1:n_blocks,         each  = trials_per_block),
  trial = rep(1:trials_per_block, times = n_blocks)
)


#### REWARDS ####

# A luck task: each trial is a win (1) with probability p_win, whatever the participant does.
# That is why the rewards can be drawn before any choice exists.
environment <- environment |>
  mutate(reward = rbinom(n(), size = 1, prob = p_win))

# The reward on the previous trial, counted within a block only.
# Trial 1 of each block has no previous trial, so its reward_prev is NA.
environment <- environment |>
  mutate(reward_prev = lag(reward), .by = block)


#### CHECK ####

cat(sprintf("%d trials, %d wins (%.0f%%; p_win = %.2f)\n",
            nrow(environment), sum(environment$reward), 100 * mean(environment$reward), p_win))
print(head(environment, 6))


#### SAVE ####

saveRDS(environment, file.path(artifacts_dir, "environment.rds"))
