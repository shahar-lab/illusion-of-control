#### FIT STAN MODEL TO SIMULATED DATA ####

df <- read_rds(file.path(artifacts_dir, "df.rds"))

Nsubjects <- max(df$subject)
Narms     <- max(df$ch_card)
Ndata     <- nrow(df)

cfg <- read_rds(file.path(artifacts_dir, "cfg.rds"))

stan_data <- list(
  Ndata                = Ndata,
  Nsubjects            = Nsubjects,
  Narms                = Narms,
  Nraffle              = cfg$Nraffle,
  Ndims                = cfg$Ndims,
  subject_trial        = df$subject,
  ch_card              = df$ch_card,
  ch_key               = df$ch_key,
  reward               = df$reward,
  card_left            = df$card_left,
  card_right           = df$card_right,
  first_trial_in_block = df$first_trial_in_block,
  selected_offer       = df$selected_offer
)

model <- cmdstan_model(file.path(project_root, "models", "alpha_beta", "alpha_beta.stan"))

fit <- model$sample(
  data = stan_data,
  chains = 4,
  parallel_chains = 4,
  iter_warmup = 2000,
  iter_sampling = 3000,
  refresh = 200
)

fit$save_object(file.path(artifacts_dir, "fit.rds"))

recovered_medians <- tibble(
  subject = 1:Nsubjects,
  alpha   = fit$summary(paste0("alpha_sbj[", 1:Nsubjects, "]"))$median,
  beta    = fit$summary(paste0("beta_sbj[",  1:Nsubjects, "]"))$median
)
write_csv(recovered_medians, file.path(artifacts_dir, "recovered_medians.csv"))

population_posteriors <- fit$draws(
  variables = c("mu_alpha", "mu_beta"),
  format = "df"
)
write_rds(population_posteriors, file.path(artifacts_dir, "population_posteriors.rds"))

cat("Fit complete. Saved: fit.rds, recovered_medians.csv, population_posteriors.rds\n")
