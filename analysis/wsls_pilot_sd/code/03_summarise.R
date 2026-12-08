# reads: artifacts/fit_*.rds · writes: output/03_population_estimates.csv, output/03_diagnostics.csv

#### POPULATION ESTIMATES ####

population_pars <- c("b_Intercept", "b_reward_prev", "sd_participant__Intercept",
                     "sd_participant__reward_prev", "cor_participant__Intercept__reward_prev")

fits <- list(
  all             = readRDS(file.path(artifacts_dir, "fit_all.rds")),
  understood      = readRDS(file.path(artifacts_dir, "fit_understood.rds")),
  felt_instructed = readRDS(file.path(artifacts_dir, "fit_felt_instructed.rds"))
)

estimates <- lapply(names(fits), \(fit_name) {
  fits[[fit_name]] |>
    as_draws_df(variable = population_pars) |>
    summarise_draws(median, ~quantile(.x, c(0.05, 0.95)), rhat, ess_bulk) |>
    mutate(subset = fit_name, n_participants = n_distinct(fits[[fit_name]]$data$participant), .before = 1)
}) |>
  bind_rows()

#### DIAGNOSTICS ####

diagnostics <- lapply(names(fits), \(subset) {
  np <- nuts_params(fits[[subset]])
  tibble(
    subset       = subset,
    divergences  = sum(np$Value[np$Parameter == "divergent__"]),
    max_rhat     = max(estimates$rhat[estimates$subset == subset]),
    min_ess_bulk = min(estimates$ess_bulk[estimates$subset == subset])
  )
}) |>
  bind_rows()

write_csv(estimates, file.path(output_dir, "03_population_estimates.csv"))
write_csv(diagnostics, file.path(output_dir, "03_diagnostics.csv"))

print(diagnostics)
print(estimates |> select(subset, n_participants, variable, median, `5%`, `95%`), n = Inf)
