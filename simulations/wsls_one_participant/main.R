rm(list = ls())

#### SETUP ####

library(here)
library(dplyr)
library(readr)
library(ggplot2)

project_root  <- here::here()
job_dir       <- file.path(project_root, "simulations", "wsls_one_participant")
code_dir      <- file.path(job_dir, "code")
artifacts_dir <- file.path(job_dir, "artifacts")
output_dir    <- file.path(job_dir, "output")
dir.create(artifacts_dir, showWarnings = FALSE)
dir.create(output_dir,    showWarnings = FALSE)

# The same seed as one_point_example.R: every run produces the same participant.
seed <- 1
set.seed(seed)


#### SETTING THE ENVIRONMENT ####

# A luck machine: each trial is rewarded with probability p_win, whatever the participant chose.
p_win            <- 0.5
n_blocks         <- 6
trials_per_block <- 25


#### GENERATING TRUE PARAMETERS ####

# The model:  logit P(stay) = b0 + b1 * reward_prev
#   b0 = log-odds of staying after a loss (reward_prev = 0)
#   b1 = what a win (reward_prev = 1) adds to those log-odds
# This participant's b0 and b1 are drawn once from these population distributions.
mu_b0 <- -1.09; sd_b0 <- 1.17
mu_b1 <-  1.00; sd_b1 <- 1.20


#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_draw_true_parameters.R"))   # who is the participant?
source(file.path(code_dir, "02_generate_environment.R"))   # which trials are rewarded?
source(file.path(code_dir, "03_generate_choices.R"))       # does the participant stay or switch?
source(file.path(code_dir, "04_plot_stay_by_reward.R"))    # observed vs true P(stay)
