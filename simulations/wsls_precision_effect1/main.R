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
library(patchwork)

project_root  <- here::here()
job_dir       <- file.path(project_root, "simulations", "wsls_precision_effect1")
code_dir      <- file.path(job_dir, "code")
artifacts_dir <- file.path(job_dir, "artifacts")
output_dir    <- file.path(job_dir, "output")
fits_dir      <- file.path(artifacts_dir, "fits")   # one small results file per fit
stan_dir      <- file.path(artifacts_dir, "stan")   # the compiled Stan model

dir.create(fits_dir,   recursive = TRUE, showWarnings = FALSE)
dir.create(stan_dir,   recursive = TRUE, showWarnings = FALSE)
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

options(cmdstanr_write_stan_file_dir = stan_dir)


#### DESIGN ####

p_win           <- 0.5                         # reward probability: the 50% condition only
n_trials        <- 150                         # trials per participant
sample_sizes    <- c(50, 100, 200, 500, 1000)  # total number of participants
n_datasets      <- 20                          # ASSUMED[simulated data sets per sample size, as in the previous run]
simulation_seed <- 2026                        # ASSUMED[any fixed number; makes the data reproducible]


#### GENERATING POPULATION ####
# logit P(stay) = b0_i + b1_i * reward_prev
# b0 and b1 are drawn independently: no correlation between the random effects

mu_b0 <- -1.0    # intercept location
sd_b0 <-  0.5    # intercept SD
mu_b1 <-  1.0    # slope location (the reward effect)
sd_b1 <-  0.75   # slope SD


#### MODEL ####
# || : random intercept and slope, with no correlation estimated between them

model_formula <- bf(stay ~ 0 + Intercept + reward_prev + (1 + reward_prev || participant))
model_family  <- bernoulli()
model_priors  <- c(
  prior(normal(0, 1.5), class = b),   # intercept location and slope location
  prior(normal(1, 1),   class = sd)   # intercept SD and slope SD; brms truncates at 0
)


#### SAMPLING ####

chains            <- 4
warmup            <- 1000
iter_sampling     <- 1000
adapt_delta       <- 0.80
adapt_delta_rerun <- 0.95   # a fit with divergences is run again at this value

# Each fit uses all cores: the 4 chains run side by side, and each chain is split over
# threads_per_chain cores. Set n_cores by hand if the machine should keep some cores free.
n_cores           <- parallel::detectCores(logical = FALSE)
threads_per_chain <- max(1, floor(n_cores / chains))


#### PRECISION ####

hdi_mass     <- 0.95   # 95% HDI of the slope location
target_width <- 0.20   # drawn on the figure as a reference line only
rhat_max     <- 1.01   # convergence target, used only to count fits above it


#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_simulate_data.R"))
source(file.path(code_dir, "02_compile_model.R"))
source(file.path(code_dir, "03_fit_models.R"))
source(file.path(code_dir, "04_summarise_hdi.R"))
source(file.path(code_dir, "05_plot_hdi_by_n.R"))
source(file.path(code_dir, "06_plot_width_curve.R"))
