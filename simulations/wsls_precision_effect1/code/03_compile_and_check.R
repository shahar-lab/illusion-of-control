# reads: nothing · writes: artifacts/template_binomial.rds, artifacts/template_single.rds, output/binomial_vs_bernoulli.csv

#### CHECK BINOMIAL = BERNOULLI (JOINT MODEL) ####

template_file <- file.path(artifacts_dir, "template_binomial.rds")
check_file    <- file.path(output_dir, "binomial_vs_bernoulli.csv")

if (!file.exists(template_file) || !file.exists(check_file)) {
  check_data <- simulate_dataset(50, 0.90, 0.80, seed = 999)

  fit_binomial <- brm(
    formula_count, data = check_data$count, family = binomial(), prior = model_priors,
    backend = "cmdstanr", chains = chains, cores = chains,
    warmup = warmup, iter = warmup + iter_sampling, seed = 1000,
    save_pars = save_pars(group = FALSE), refresh = 0
  )
  saveRDS(fit_binomial, template_file)

  fit_bernoulli <- brm(
    formula_trial, data = check_data$trial, family = bernoulli(), prior = model_priors,
    backend = "cmdstanr", chains = chains, cores = chains,
    warmup = warmup, iter = warmup + iter_sampling, seed = 1000,
    save_pars = save_pars(group = FALSE), refresh = 0
  )

  summarise_pop <- function(fit, label) {
    as_draws_df(fit, variable = c("^b_", "^sd_", "^cor_"), regex = TRUE) |>
      summarise_draws(mean, sd, ~quantile(.x, c(0.05, 0.95)), rhat, ess_bulk) |>
      mutate(model = label)
  }

  bind_rows(summarise_pop(fit_binomial, "binomial"), summarise_pop(fit_bernoulli, "bernoulli")) |>
    pivot_wider(id_cols = variable, names_from = model, values_from = c(mean, sd, `5%`, `95%`)) |>
    mutate(
      diff_mean_in_sd = (mean_binomial - mean_bernoulli) / sd_bernoulli,
      sd_ratio        = sd_binomial / sd_bernoulli
    ) |>
    write_csv(check_file)
}

#### COMPILE SINGLE-CONDITION TEMPLATE ####

template_single_file <- file.path(artifacts_dir, "template_single.rds")

if (!file.exists(template_single_file)) {
  template_data <- simulate_dataset(50, mu_b1, 1, seed = 998, conds = "p50")
  fit_single <- brm(
    formula_single, data = template_data$count, family = binomial(), prior = model_priors,
    backend = "cmdstanr", chains = chains, cores = chains,
    warmup = warmup, iter = warmup + iter_sampling, seed = 1001,
    save_pars = save_pars(group = FALSE), refresh = 0
  )
  saveRDS(fit_single, template_single_file)
}
