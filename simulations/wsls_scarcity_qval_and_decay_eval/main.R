rm(list = ls())

#### SETUP ####

library(here)
library(dplyr)
library(tidyr)
library(tibble)
library(readr)
library(ggplot2)
library(patchwork)

project_root  <- here::here()
job_dir       <- file.path(project_root, "simulations", "wsls_scarcity_qval_and_decay_eval")
code_dir      <- file.path(job_dir, "code")
artifacts_dir <- file.path(job_dir, "artifacts")
output_dir    <- file.path(job_dir, "output")
models_dir    <- file.path(project_root, "models")
dir.create(artifacts_dir, showWarnings = FALSE)
dir.create(output_dir,    showWarnings = FALSE)

# No seed: the researcher did not ask for one. Each run draws new agents,
# but within a run the same agents play every scarcity level.

#### GENERATIVE MODEL ####

generative_model <- "qval_and_decay_eval"   # the winning model (README, 2026-11-17)
source(file.path(models_dir, generative_model, paste0(generative_model, ".R")))

#### SETTING THE ENVIRONMENT ####

# A luck machine: every arm pays with p(win) on every trial, whatever is chosen.
# Each scarcity level is a separate run starting from Q = 0.5 and E = 0.
p_win_levels <- c(0.2, 0.5, 0.8)   # 0.5 is the current task design
Narms        <- 3
Ntrials      <- 150

#### GENERATING TRUE PARAMETERS ####

# The population of the n200_betaper_sd2 recovery
# (parameter_recoveries/qval_and_decay_eval_param_recovery/main.R)
Nsubjects <- 200
population_params <- tribble(
  ~param,      ~mu, ~sigma, ~link,
  "alpha_rl",  0,   1.5,    "inv_logit",
  "beta_rl",   1,   0.5,    "exp",
  "alpha_per", 0,   1.5,    "inv_logit",
  "beta_per",  0,   2,      "identity"
)

# Colours per scarcity level, kept the same across every figure (Okabe-Ito)
scarcity_colours <- c("0.2" = "#D55E00", "0.5" = "#E69F00", "0.8" = "#0072B2")

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_draw_true_parameters.R"))     # who are the agents?
source(file.path(code_dir, "02_generate_environment.R"))     # what do the three machines pay?
source(file.path(code_dir, "03_simulate_choices.R"))         # each agent plays each machine
source(file.path(code_dir, "04_compute_wsls.R"))             # WSLS per agent per level
source(file.path(code_dir, "05_plot_effect_by_scarcity.R"))  # main figure
source(file.path(code_dir, "06_plot_stay_by_reward.R"))      # which side of WSLS moves?
source(file.path(code_dir, "07_plot_effect_by_parameters.R"))# WSLS against true parameters
