# reads: artifacts/true_parameters.rds, artifacts/environment.rds · writes: artifacts/simulated_data.rds, output/03_simulated_data.csv

true_parameters <- readRDS(file.path(artifacts_dir, "true_parameters.rds"))
environment     <- readRDS(file.path(artifacts_dir, "environment.rds"))


#### KEEP THE TRIALS THAT HAVE A PREVIOUS REWARD ####

# A stay means repeating the previous trial's choice, so trial 1 of each block has no stay.
# This leaves (trials_per_block - 1) * n_blocks trials.
df <- environment |>
  filter(trial > 1)


#### THE MODEL: P(stay) ON EACH TRIAL ####

# The same rule on every trial; only reward_prev changes from trial to trial.
df <- df |>
  mutate(
    log_odds_stay = true_parameters$b0 + true_parameters$b1 * reward_prev,
    p_stay        = plogis(log_odds_stay)
  )


#### DRAW THE CHOICE ####

# A coin flip with probability p_stay: stay = 1 repeats the previous choice, stay = 0 switches.
# ASSUMED[variable names]: reward_prev and stay, as in one_point_example.R.
df <- df |>
  mutate(stay = rbinom(n(), size = 1, prob = p_stay))


#### CHECK ####

cat(sprintf("%d stay trials: %d stays, %d switches\n", nrow(df), sum(df$stay), sum(1 - df$stay)))
print(head(df, 10))


#### SAVE ####

saveRDS(df, file.path(artifacts_dir, "simulated_data.rds"))
write_csv(df, file.path(output_dir, "03_simulated_data.csv"))
