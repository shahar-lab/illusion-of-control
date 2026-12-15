# reads: artifacts/df_sim.rds, artifacts/model_template.rds · writes: artifacts/fits/S<s>_N<n>_dataset<d>.csv

df_sim         <- readRDS(file.path(artifacts_dir, "df_sim.rds"))
model_template <- readRDS(file.path(artifacts_dir, "model_template.rds"))

# CmdStan writes each fit's draws to disk. Keep them in one folder and empty it after every fit.
csv_dir <- file.path(tempdir(), "cmdstan_csv")
dir.create(csv_dir, showWarnings = FALSE)

# The effects read from every fit, and their true values in the generating population
true_values <- c(p50 = mu_b1, p20 = mu_b1 + mu_c, p80 = mu_b1 + mu_c,
                 change_20_50 = mu_c, change_80_50 = mu_c, change_80_20 = 0,
                 average = mu_b1 + 2 * mu_c / 3)

#### FIT EVERY DATA SET ####
# A fit whose results file already exists is skipped, so an interrupted run continues.

for (scenario in seq_along(sd_change_scenarios)) {
  for (n_participants in n_sizes) {
    for (dataset_id in 1:n_datasets) {
      result_file <- file.path(fits_dir, sprintf("S%d_N%04d_dataset%02d.csv",
                                                 scenario, n_participants, dataset_id))
      if (file.exists(result_file)) next
      started_at <- Sys.time()

      df <- filter(df_sim, scenario == !!scenario, n_participants == !!n_participants,
                   dataset == dataset_id)

      # Fit at adapt_delta. If the fit has divergences, fit again at adapt_delta_rerun.
      for (delta in c(adapt_delta, adapt_delta_rerun)) {
        fit <- update(model_template, newdata = df, recompile = FALSE,
                      chains = chains, cores = chains, warmup = warmup,
                      iter = warmup + iter_sampling, control = list(adapt_delta = delta),
                      output_dir = csv_dir, refresh = 0)
        n_divergent <- sum(filter(nuts_params(fit), Parameter == "divergent__")$Value)
        if (n_divergent == 0) break
      }

      # The effects, as draws. Each condition's reward effect is the p = .5 effect plus its change.
      draws   <- as_draws_df(fit, variable = c("^b_", "^sd_"), regex = TRUE)
      effects <- list(p50          = draws$b_reward_prev,
                      change_20_50 = draws$`b_d20:reward_prev`,
                      change_80_50 = draws$`b_d80:reward_prev`)
      stopifnot(!sapply(effects, is.null))   # brms names the interactions as expected
      effects$p20          <- effects$p50 + effects$change_20_50
      effects$p80          <- effects$p50 + effects$change_80_50
      effects$change_80_20 <- effects$change_80_50 - effects$change_20_50
      effects$average      <- (effects$p20 + effects$p50 + effects$p80) / 3
      diagnostics <- summarise_draws(draws, "rhat", "ess_bulk")

      # One row per effect: its 95% HDI, whether it holds the true value, and the fit's diagnostics
      rows <- list()
      for (effect_name in names(effects)) {
        effect_hdi <- hdi(effects[[effect_name]], credMass = hdi_mass)
        rows[[effect_name]] <- tibble(
          scenario = scenario, sd_change = sd_change_scenarios[scenario],
          n_participants = n_participants, dataset = dataset_id, effect = effect_name,
          true_value = true_values[[effect_name]],
          estimate   = mean(effects[[effect_name]]),
          hdi_low    = unname(effect_hdi["lower"]),
          hdi_high   = unname(effect_hdi["upper"]),
          hdi_width  = hdi_high - hdi_low,
          covered    = hdi_low <= true_value & true_value <= hdi_high)
      }
      result <- bind_rows(rows) |>
        mutate(adapt_delta = delta, divergences = n_divergent,
               max_rhat = max(diagnostics$rhat), min_ess_bulk = min(diagnostics$ess_bulk),
               minutes = as.numeric(difftime(Sys.time(), started_at, units = "mins")))
      write_csv(result, result_file)

      cat(sprintf("[%s] SD change %.2f, N = %d: p50 width %.3f, %d divergences, %.1f min\n",
                  format(Sys.time(), "%H:%M"), sd_change_scenarios[scenario], n_participants,
                  result$hdi_width[result$effect == "p50"], n_divergent, result$minutes[1]))

      rm(fit)
      unlink(list.files(csv_dir, full.names = TRUE))
    }
  }
}
