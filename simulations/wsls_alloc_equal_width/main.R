#### SETUP ####

rm(list = ls())

library(brms)
library(cmdstanr)
library(posterior)
library(HDInterval)
library(dplyr)
library(tidyr)
library(readr)
library(ggplot2)

job_name <- "wsls_alloc_equal_width"

project_root  <- here::here()
job_dir       <- file.path(project_root, "simulations", job_name)
code_dir      <- file.path(job_dir, "code")
artifacts_dir <- file.path(job_dir, "artifacts")
output_dir    <- file.path(job_dir, "output")
fits_dir      <- file.path(artifacts_dir, "fits")   # one small results file per fit
stan_dir      <- file.path(artifacts_dir, "stan")   # the compiled Stan models

# The equal-N study, read by 07 for the comparison figure. Run that folder first.
equal_n_output_dir <- file.path(project_root, "simulations", "wsls_alloc_equal_n", "output")

dir.create(fits_dir,   recursive = TRUE, showWarnings = FALSE)
dir.create(stan_dir,   recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

options(cmdstanr_write_stan_file_dir = stan_dir)


#### ALLOCATION ####
# How the total N is split over the three scarcity groups.
#   "equal_n"     : total N / 3 in every group
#   "equal_width" : n_g proportional to sd_b1^2 + se_g^2, so every group's slope HDI
#                   is expected to be equally wide (see code/01_set_group_sizes.R)

allocation <- "equal_width"


#### DESIGN ####

conditions      <- c(p20 = 0.2, p50 = 0.5, p80 = 0.8)   # reward probability per group
n_trials        <- 150                                  # trials per participant, no blocks
total_sizes     <- seq(250, 400, by = 25)               # total participants over the 3 groups
n_datasets      <- 20                                   # simulated data sets per total N
simulation_seed <- 2026


#### GENERATING POPULATION ####
# logit P(stay) = b0_i + b1_i * reward_prev, the same in every group.
# b0 and b1 are drawn independently: no correlation between the random effects.

mu_b0 <- -1.0    # intercept location
sd_b0 <-  0.5    # intercept SD
mu_b1 <-  1.0    # slope location (the reward effect)
sd_b1 <-  0.75   # slope SD


#### MODELS ####
# Both are fitted to every data set, on binomial counts: one row per participant and
# previous outcome. || : no correlation estimated between the random effects.
# shared : one reward effect for all groups -> the pooled effect (the target)
# groups : one reward effect per group      -> the per-group effects, and their average

formula_shared <- bf(stays | trials(n) ~ 0 + condition + reward_prev +
                       (1 + reward_prev || participant))
formula_groups <- bf(stays | trials(n) ~ 0 + condition + condition:reward_prev +
                       (1 + reward_prev || participant))
model_family   <- binomial()
model_priors   <- c(
  prior(normal(0, 1.5), class = b),   # group intercepts and reward effects
  prior(normal(1, 1),   class = sd)   # intercept SD and slope SD; brms truncates at 0
)


#### SAMPLING ####

chains            <- 4
warmup            <- 1000
iter_sampling     <- 1000
adapt_delta       <- 0.80
adapt_delta_rerun <- 0.95   # a fit with divergences is run again at this value


#### PRECISION ####

hdi_mass     <- 0.95   # 95% HDI of each reward effect
target_width <- 0.20   # for the pooled effect; drawn on the figure as a reference line
rhat_max     <- 1.01   # convergence target, used only to count fits above it


#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_set_group_sizes.R"))
source(file.path(code_dir, "02_simulate_data.R"))
source(file.path(code_dir, "03_compile_models.R"))
source(file.path(code_dir, "04_fit_models.R"))
source(file.path(code_dir, "05_summarise_hdi.R"))
source(file.path(code_dir, "06_plot_hdi_by_n.R"))
source(file.path(code_dir, "07_compare_allocations.R"))
