rm(list = ls())

#### SETUP ####

library(here)
library(dplyr)
library(tidyr)
library(tibble)
library(readr)
library(ggplot2)
library(patchwork)
library(ggdist)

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

# Null condition: the same agents play p(win) = 0.5 a second time. Its deviation from the
# first 0.5 run shows how much an agent's WSLS changes by chance alone (150 trials).
baseline_condition <- "0.5"
null_condition     <- "0.5_repeat"
Narms        <- 3
Ntrials      <- 150

#### GENERATING TRUE PARAMETERS ####

# The population of the n200_betaper_sd2 recovery
# (parameter_recoveries/qval_and_decay_eval_param_recovery/main.R)
Nsubjects <- 1000
population_params <- tribble(
  ~param,      ~mu, ~sigma, ~link,
  "alpha_rl",  0,   1.5,    "inv_logit",
  "beta_rl",   1,   0.5,    "exp",
  "alpha_per", 0,   1.5,    "inv_logit",
  "beta_per",  0,   2,      "identity"
)

# Colours per scarcity level, kept the same across every figure (Okabe-Ito)
scarcity_colours <- c("0.2" = "#D55E00", "0.5" = "#E69F00", "0.8" = "#0072B2")

# Deviations from baseline: the same orange and blue, grey for the null repeat
comparison_labels  <- c("0.2" = "0.2 - 0.5", "0.5_repeat" = "0.5 again - 0.5 (null)", "0.8" = "0.8 - 0.5")
comparison_colours <- setNames(c("#D55E00", "grey50", "#0072B2"), comparison_labels)

# One colour per measure (Paul Tol muted)
measure_labels  <- c(wsls_effect = "WSLS effect", p_stay_win = "P(stay | win)", p_stay_lose = "P(stay | lose)")
measure_colours <- setNames(c("#332288", "#44AA99", "#CC6677"), measure_labels)

#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_draw_true_parameters.R"))     # who are the agents?
source(file.path(code_dir, "02_generate_environment.R"))     # what do the three machines pay?
source(file.path(code_dir, "03_simulate_choices.R"))         # each agent plays each machine
source(file.path(code_dir, "04_compute_wsls.R"))             # WSLS per agent per level
source(file.path(code_dir, "05_plot_effect_by_scarcity.R"))  # main figure
source(file.path(code_dir, "06_plot_stay_by_reward.R"))      # which side of WSLS moves?
source(file.path(code_dir, "07_plot_effect_by_parameters.R"))# WSLS against true parameters
source(file.path(code_dir, "08_compute_scarcity_effect.R"))  # deviation from the agent's own 0.5
source(file.path(code_dir, "09_plot_deviation_dots.R"))      # every agent's deviation
source(file.path(code_dir, "10_plot_deviation_mean.R"))      # mean deviation +- 95% CI
source(file.path(code_dir, "11_plot_deviation_by_parameters.R")) # who is affected most?
