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

job_name <- "wsls_within_scarcity"

project_root  <- here::here()
job_dir       <- file.path(project_root, "simulations", job_name)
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
# Within-subject: every participant plays all three scarcity conditions, one per day.
# No seeds: the researcher asked for none, so every run draws new data.

conditions  <- c(p20 = 0.2, p50 = 0.5, p80 = 0.8)   # reward probability per condition (day)
n_trials    <- 150                                  # trials per day, one sequence, no blocks
n_sizes     <- seq(100, 400, by = 25)               # participants (each does all 3 days)
n_datasets  <- 1                                    # simulated data sets per N and scenario


#### GENERATING POPULATION ####
# logit P(stay) = b0_i + (b1_i + c20_i * [p = .2] + c80_i * [p = .8]) * reward_prev
# b0 does not change with condition. All person-level values are drawn independently.

mu_b0 <- -1.0    # intercept location
sd_b0 <-  0.5    # intercept SD
mu_b1 <-  1.0    # reward effect at p = .5: location
sd_b1 <-  0.75   # reward effect at p = .5: SD
mu_c  <-  0      # population mean change in the reward effect at .2 and at .8 (vs .5)

# Two scenarios for the between-person SD of the change (c20 and c80 share it)
sd_change_scenarios <- c(0.25, 0.75)


#### MODEL ####
# Dummy coding with p = .5 as reference: d20 = 1 on the p = .2 day, d80 = 1 on the p = .8 day.
# Binomial counts, one row per participant, condition and previous outcome.
# || : no correlation estimated between the random effects.

model_formula <- bf(stays | trials(n) ~ 0 + Intercept + d20 + d80 +
                      reward_prev + reward_prev:d20 + reward_prev:d80 +
                      (1 + reward_prev + reward_prev:d20 + reward_prev:d80 || participant))
model_family  <- binomial()
model_priors  <- c(
  prior(normal(0, 1.5), class = b),   # intercept, condition shifts, reward effect and its changes
  prior(normal(1, 1),   class = sd)   # the four person-level SDs; brms truncates at 0
)


#### SAMPLING ####

chains            <- 4
warmup            <- 1000
iter_sampling     <- 1000
adapt_delta       <- 0.80
adapt_delta_rerun <- 0.95   # a fit with divergences is run again at this value


#### PRECISION ####

hdi_mass     <- 0.95   # 95% HDI of each effect
target_width <- 0.20   # for the reward effect at p = .5; drawn on the figure as a reference line
rhat_max     <- 1.01   # convergence target, used only to count fits above it


#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_simulate_data.R"))
source(file.path(code_dir, "02_compile_model.R"))
source(file.path(code_dir, "03_fit_models.R"))
source(file.path(code_dir, "04_summarise_hdi.R"))
source(file.path(code_dir, "05_plot_hdi_by_n.R"))
