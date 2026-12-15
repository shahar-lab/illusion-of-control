# reads: artifacts/df_sim.rds · writes: artifacts/model_template.rds

#### COMPILE THE MODEL ONCE ####
# A short fit on the smallest data set. Its only purpose is to compile the Stan model, so that
# 03 can refit it to every data set with update() and no further compiling.
# ASSUMED[no within-chain threading: the count data are small, so 4 chains on 4 cores suffice]

df_sim <- readRDS(file.path(artifacts_dir, "df_sim.rds"))

df_first <- df_sim |>
  filter(scenario == 1, n_participants == min(n_sizes), dataset == 1)

model_template <- brm(
  formula = model_formula,
  data    = df_first,
  family  = model_family,
  prior   = model_priors,
  chains  = 1,
  warmup  = 100,
  iter    = 200,
  backend = "cmdstanr",
  refresh = 0
)

# Check by eye: normal(0, 1.5) on all 7 b (Intercept, d20, d80, reward_prev and its two
# changes), normal(1, 1) on the 4 sd (lower bound 0), no cor.
print(prior_summary(model_template))

saveRDS(model_template, file.path(artifacts_dir, "model_template.rds"))
