# reads: artifacts/df_sim.rds, artifacts/template_*.rds · writes: artifacts/fits/N<n>_dataset<d>_<model>.csv

df_sim    <- readRDS(file.path(artifacts_dir, "df_sim.rds"))
templates <- list(
  shared = readRDS(file.path(artifacts_dir, "template_shared.rds")),
  groups = readRDS(file.path(artifacts_dir, "template_groups.rds"))
)

# CmdStan writes each fit's draws to disk. Keep them in one folder and empty it after every fit.
csv_dir <- file.path(tempdir(), "cmdstan_csv")
dir.create(csv_dir, showWarnings = FALSE)

#### FIT BOTH MODELS TO EVERY DATA SET ####
# A fit whose results file already exists is skipped, so an interrupted run continues.

for (total_n in total_sizes) {
  for (dataset_id in 1:n_datasets) {
    df <- filter(df_sim, total_n == !!total_n, dataset == dataset_id)

    for (model_name in names(templates)) {
      result_file <- file.path(fits_dir, sprintf("N%04d_dataset%02d_%s.csv", total_n, dataset_id, model_name))
      if (file.exists(result_file)) next
      started_at <- Sys.time()

      # Fit at adapt_delta. If the fit has divergences, fit again at adapt_delta_rerun.
      for (delta in c(adapt_delta, adapt_delta_rerun)) {
        fit <- update(templates[[model_name]], newdata = df, recompile = FALSE,
                      chains = chains, cores = chains, warmup = warmup,
                      iter = warmup + iter_sampling, control = list(adapt_delta = delta),
                      seed = total_n * 100 + dataset_id,   # ASSUMED[one sampler seed per data set]
                      output_dir = csv_dir, refresh = 0)
        n_divergent <- sum(filter(nuts_params(fit), Parameter == "divergent__")$Value)
        if (n_divergent == 0) break
      }

      # The reward effects this model estimates, as draws
      draws <- as_draws_df(fit, variable = c("^b_", "^sd_"), regex = TRUE)
      if (model_name == "shared") {
        effects <- list(pooled = draws$b_reward_prev)
      } else {
        effects <- list(p20 = draws$`b_conditionp20:reward_prev`,
                        p50 = draws$`b_conditionp50:reward_prev`,
                        p80 = draws$`b_conditionp80:reward_prev`)
        effects$average <- (effects$p20 + effects$p50 + effects$p80) / 3
      }
      diagnostics <- summarise_draws(draws, "rhat", "ess_bulk")

      # One row per effect: its 95% HDI, whether it holds the true value, and the fit's diagnostics
      rows <- list()
      for (effect_name in names(effects)) {
        effect_hdi <- hdi(effects[[effect_name]], credMass = hdi_mass)
        rows[[effect_name]] <- tibble(
          total_n = total_n, dataset = dataset_id, model = model_name, effect = effect_name,
          estimate  = mean(effects[[effect_name]]),
          hdi_low   = unname(effect_hdi["lower"]),
          hdi_high  = unname(effect_hdi["upper"]),
          hdi_width = hdi_high - hdi_low,
          covered   = hdi_low <= mu_b1 & mu_b1 <= hdi_high)
      }
      result <- bind_rows(rows) |>
        mutate(adapt_delta = delta, divergences = n_divergent,
               max_rhat = max(diagnostics$rhat), min_ess_bulk = min(diagnostics$ess_bulk),
               minutes = as.numeric(difftime(Sys.time(), started_at, units = "mins")))
      write_csv(result, result_file)

      cat(sprintf("[%s] N = %d, data set %2d, %-6s: widths %s, %d divergences, %.1f min\n",
                  format(Sys.time(), "%H:%M"), total_n, dataset_id, model_name,
                  paste(sprintf("%s %.3f", result$effect, result$hdi_width), collapse = ", "),
                  n_divergent, result$minutes[1]))

      rm(fit)
      unlink(list.files(csv_dir, full.names = TRUE))
    }
  }
}
