#### SIMULATE BEHAVIORAL DATA ####

Nsubjects <- 100     # Full run: match project sample size (N=35 from git history)
Narms     <- 4      # Four-arm bandit, consistent with alpha_beta.stan
Ntrials   <- 200
Nblocks   <- 1      # Single block for simplicity
Nraffle   <- 2      # Raffle design: 2 cards offered per trial
Ndims     <- 2      # Two-dimensional value space (required by alpha_beta.stan)

set.seed(42)
expvalues <- matrix(nrow = Narms, ncol = Ntrials)
for (arm in 1:Narms) {
  walk <- cumsum(c(0.5, rnorm(Ntrials - 1, mean = 0, sd = 0.05)))
  expvalues[arm, ] <- plogis(walk)
}
cfg <- list(
  Nsubjects = Nsubjects,
  Narms     = Narms,
  Ntrials   = Ntrials,
  Nblocks   = Nblocks,
  Nraffle   = Nraffle,
  Ndims     = Ndims,
  expvalues = expvalues
)

population_params_list <- list(
  alpha = list(mu = 0,     sigma = 0.75, link = "inv_logit"),
  beta  = list(mu = -0.25, sigma = 0.65, link = "exp")
)
population_params <- bind_rows(population_params_list, .id = "param")

individual_params <- tibble(
  subject = 1:cfg$Nsubjects,
  alpha   = plogis(rnorm(cfg$Nsubjects, population_params_list$alpha$mu,  population_params_list$alpha$sigma)),
  beta    = exp(rnorm(cfg$Nsubjects,    population_params_list$beta$mu,   population_params_list$beta$sigma))
)

df <- vector("list", cfg$Nsubjects)
for (i in 1:cfg$Nsubjects) {
  params <- c(
    alpha = individual_params$alpha[i],
    beta  = individual_params$beta[i]
  )
  df[[i]] <- sim.block(subject = i, parameters = params, cfg = cfg)
}
df <- bind_rows(df)

write_rds(cfg,               file.path(artifacts_dir, "cfg.rds"))
write_rds(df,                file.path(artifacts_dir, "df.rds"))
write_csv(population_params, file.path(artifacts_dir, "population_params.csv"))
write_csv(individual_params, file.path(artifacts_dir, "individual_params.csv"))

cat("Simulated", cfg$Nsubjects, "agents —", nrow(df), "total trials\n")
cat("Saved: cfg.rds, df.rds, population_params.csv, individual_params.csv\n")
