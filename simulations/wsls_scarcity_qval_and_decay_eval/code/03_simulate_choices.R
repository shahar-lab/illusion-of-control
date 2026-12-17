# reads: artifacts/true_parameters.rds, artifacts/environment.rds · writes: artifacts/simulated_data.rds

#### SIMULATE CHOICES ####

true_parameters <- read_rds(file.path(artifacts_dir, "true_parameters.rds"))
environment     <- read_rds(file.path(artifacts_dir, "environment.rds"))

param_names <- population_params$param

# Every agent plays every scarcity level with the same parameters.
# sim.block() prints one line per agent; capture.output() keeps the log readable.
simulated_list <- list()
for (level in names(environment)) {
  cfg <- environment[[level]]
  cat("Simulating condition", level, "\n")
  for (i in seq_len(Nsubjects)) {
    params <- unlist(true_parameters[i, param_names])
    invisible(capture.output(
      df_agent <- sim.block(subject = true_parameters$subject[i], parameters = params, cfg = cfg)
    ))
    df_agent$condition <- level
    df_agent$p_win     <- cfg$p_win
    simulated_list[[paste(level, i)]] <- df_agent
  }
}

# Keep only the scalar columns: the list columns (Q, E, prob per arm) are not needed here
df <- bind_rows(simulated_list) |>
  select(condition, p_win, subject, trial, ch_card, reward, Q_ch, E_ch, prob_ch)
# df: 600000 x 9 (4 conditions x 1000 agents x 150 trials)

stopifnot(nrow(df) == length(environment) * Nsubjects * Ntrials)

write_rds(df, file.path(artifacts_dir, "simulated_data.rds"))

cat("Simulated", nrow(df), "trials. Observed reward rate per condition:\n")
print(df |> group_by(condition) |> summarise(reward_rate = mean(reward)))
