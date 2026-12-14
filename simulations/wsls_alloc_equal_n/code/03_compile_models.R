# reads: artifacts/df_sim.rds · writes: artifacts/template_shared.rds, artifacts/template_groups.rds

#### COMPILE EACH MODEL ONCE ####
# A short fit of each model on the first data set. Its only purpose is to compile the Stan
# model, so that 04 can refit it to every data set with update() and no further compiling.
# ASSUMED[no within-chain threading: the count data are small, so 4 chains on 4 cores suffice]

df_sim <- readRDS(file.path(artifacts_dir, "df_sim.rds"))

df_first <- df_sim |>
  filter(total_n == min(total_sizes), dataset == 1)

template_shared <- brm(
  formula = formula_shared,
  data    = df_first,
  family  = model_family,
  prior   = model_priors,
  chains  = 1,
  warmup  = 100,
  iter    = 200,
  backend = "cmdstanr",
  refresh = 0
)

template_groups <- brm(
  formula = formula_groups,
  data    = df_first,
  family  = model_family,
  prior   = model_priors,
  chains  = 1,
  warmup  = 100,
  iter    = 200,
  backend = "cmdstanr",
  refresh = 0
)

# Check by eye: normal(0, 1.5) on every b, normal(1, 1) on both sd (lower bound 0), no cor.
# shared has 3 group intercepts and 1 reward effect; groups has 3 of each.
print(prior_summary(template_shared))
print(prior_summary(template_groups))

saveRDS(template_shared, file.path(artifacts_dir, "template_shared.rds"))
saveRDS(template_groups, file.path(artifacts_dir, "template_groups.rds"))
