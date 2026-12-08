# reads: artifacts/df_sim.rds · writes: artifacts/model_template.rds

#### COMPILE THE MODEL ONCE ####
# A short fit on the first, smallest data set. Its only purpose is to compile the Stan model,
# so that 03 can refit it to every data set with update() and no further compiling.
# The template is compiled with threading, because 03 splits each chain over several cores.

df_sim <- readRDS(file.path(artifacts_dir, "df_sim.rds"))

df_first <- df_sim |>
  filter(n_participants == min(sample_sizes), dataset == 1)

model_template <- brm(
  formula = model_formula,
  data    = df_first,
  family  = model_family,
  prior   = model_priors,
  chains  = 1,
  warmup  = 100,
  iter    = 200,
  threads = threading(threads_per_chain),
  backend = "cmdstanr",
  refresh = 0
)

# Check by eye: normal(0, 1.5) on both b, normal(1, 1) on both sd (lower bound 0), no cor
print(prior_summary(model_template))

saveRDS(model_template, file.path(artifacts_dir, "model_template.rds"))
