# reads: artifacts/counts.rds · writes: artifacts/fit_all.rds, artifacts/fit_understood.rds, artifacts/fit_felt_instructed.rds

#### SUBSETS ####

counts <- readRDS(file.path(artifacts_dir, "counts.rds"))

all_ids <- unique(counts$participant)
subsets <- list(
  all             = all_ids,
  understood      = setdiff(all_ids, misunderstood),
  felt_instructed = setdiff(all_ids, c(misunderstood, felt_different))
)

#### FIT ####

fit_all <- brm(
  model_formula, data = counts, family = binomial(), prior = model_priors,
  chains = chains, cores = chains, warmup = iter_warmup, iter = iter_warmup + iter_sampling,
  control = list(adapt_delta = adapt_delta), seed = seed_stan, backend = "cmdstanr", refresh = 0
)
saveRDS(fit_all, file.path(artifacts_dir, "fit_all.rds"))

for (subset in c("understood", "felt_instructed")) {
  fit <- update(fit_all, newdata = counts |> filter(participant %in% subsets[[subset]]),
                recompile = FALSE, seed = seed_stan, refresh = 0)
  saveRDS(fit, file.path(artifacts_dir, paste0("fit_", subset, ".rds")))
}
