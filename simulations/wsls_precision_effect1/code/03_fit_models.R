# reads: artifacts/df_sim.rds, artifacts/model_template.rds · writes: artifacts/fits/N<n>_dataset<d>.csv

df_sim         <- readRDS(file.path(artifacts_dir, "df_sim.rds"))
model_template <- readRDS(file.path(artifacts_dir, "model_template.rds"))

# CmdStan writes each fit's draws to disk. Keep them in one folder and empty it after every
# fit, so that a long run does not fill the disk.
csv_dir <- file.path(tempdir(), "cmdstan_csv")
dir.create(csv_dir, showWarnings = FALSE)

#### FIT EVERY DATA SET ####
# The fits run one after another; each fit uses all the cores (see main.R).
# A fit whose results file already exists is skipped, so an interrupted run continues
# where it stopped.

for (sample_size in sample_sizes) {
  for (dataset_id in 1:n_datasets) {

    result_file <- file.path(fits_dir, sprintf("N%04d_dataset%02d.csv", sample_size, dataset_id))
    if (file.exists(result_file)) next

    df <- df_sim |>
      filter(n_participants == sample_size, dataset == dataset_id)

    started_at <- Sys.time()

    # Fit at adapt_delta. If the fit has divergences, fit again at adapt_delta_rerun.
    for (delta in c(adapt_delta, adapt_delta_rerun)) {
      fit <- update(
        model_template,
        newdata    = df,
        recompile  = FALSE,
        chains     = chains,
        cores      = chains,
        threads    = threading(threads_per_chain),
        warmup     = warmup,
        iter       = warmup + iter_sampling,
        control    = list(adapt_delta = delta),
        seed       = sample_size * 100 + dataset_id,   # ASSUMED[one sampler seed per fit]
        output_dir = csv_dir,
        refresh    = 0
      )
      n_divergent <- nuts_params(fit) |>
        filter(Parameter == "divergent__") |>
        pull(Value) |>
        sum()
      if (n_divergent == 0) break
    }

    # 95% HDI of the slope location, and convergence of the population-level parameters
    draws       <- as_draws_df(fit, variable = c("^b_", "^sd_"), regex = TRUE)
    slope_hdi   <- hdi(draws$b_reward_prev, credMass = hdi_mass)
    diagnostics <- summarise_draws(draws, "rhat", "ess_bulk")

    result <- tibble(
      n_participants = sample_size,
      dataset        = dataset_id,
      slope_mean     = mean(draws$b_reward_prev),
      hdi_low        = unname(slope_hdi["lower"]),
      hdi_high       = unname(slope_hdi["upper"]),
      hdi_width      = hdi_high - hdi_low,
      covered        = hdi_low <= mu_b1 & mu_b1 <= hdi_high,
      adapt_delta    = delta,
      divergences    = n_divergent,
      max_rhat       = max(diagnostics$rhat),
      min_ess_bulk   = min(diagnostics$ess_bulk),
      minutes        = as.numeric(difftime(Sys.time(), started_at, units = "mins"))
    )
    write_csv(result, result_file)

    cat(sprintf("[%s] N = %4d, data set %2d: HDI width %.3f, %d divergences, %.1f min\n",
                format(Sys.time(), "%H:%M"), sample_size, dataset_id,
                result$hdi_width, n_divergent, result$minutes))

    rm(fit)
    unlink(list.files(csv_dir, full.names = TRUE))
  }
}
