# reads: nothing · writes: artifacts/true_population.rds, artifacts/true_parameters.rds

#### DRAW TRUE PARAMETERS ####

link_fun <- list(inv_logit = plogis, exp = exp, identity = identity)

# One draw per agent per parameter, on the latent scale, then through the link
param_draws <- lapply(seq_len(nrow(population_params)), function(k) {
  latent <- rnorm(Nsubjects, population_params$mu[k], population_params$sigma[k])
  link_fun[[population_params$link[k]]](latent)
})
names(param_draws) <- population_params$param

true_parameters <- bind_cols(
  tibble(subject = 1:Nsubjects),
  as_tibble(param_draws)
)
# true_parameters: 200 x 5 (one row per agent: subject + 4 parameters)

stopifnot(nrow(true_parameters) == Nsubjects)

write_rds(population_params, file.path(artifacts_dir, "true_population.rds"))
write_rds(true_parameters,   file.path(artifacts_dir, "true_parameters.rds"))

cat("Drew", Nsubjects, "agents. Parameter medians:\n")
print(summarise(true_parameters, across(-subject, median)))
