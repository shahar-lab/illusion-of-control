#### SETUP ####

library(brms)
library(cmdstanr)
library(posterior)
library(HDInterval)
library(dplyr)
library(tidyr)
library(purrr)
library(readr)
library(ggplot2)
library(parallel)

worker_packages <- c("brms", "cmdstanr", "posterior", "HDInterval", "dplyr", "tidyr", "purrr", "readr")

job_dir       <- here::here("simulations", "wsls_precision_effect1")
code_dir      <- file.path(job_dir, "code")
output_dir    <- file.path(job_dir, "output")
artifacts_dir <- file.path(job_dir, "artifacts")
stan_dir      <- file.path(artifacts_dir, "stan")
reps_dir      <- file.path(artifacts_dir, "reps")
draws_dir     <- file.path(artifacts_dir, "draws")
for (d in c(output_dir, artifacts_dir, stan_dir, reps_dir, draws_dir)) dir.create(d, recursive = TRUE, showWarnings = FALSE)
options(cmdstanr_write_stan_file_dir = stan_dir)

#### RUN SETTINGS ####

args <- commandArgs(trailingOnly = TRUE)
run_mode <- if (length(args) >= 1) args[1] else "fit"              # "fit" or "summarise"
run_conditions <- if (length(args) >= 2) strsplit(args[2], ",")[[1]] else c("p20", "p50", "p80")
smoke_test     <- length(args) >= 3 && args[3] == "smoke"

n_workers         <- 6
chains            <- 4
warmup            <- 1000
iter_sampling     <- 1000
adapt_delta       <- 0.80
adapt_delta_rerun <- 0.95
rhat_max          <- 1.01

#### DESIGN ####

conditions       <- c(p20 = 0.2, p50 = 0.5, p80 = 0.8)
n_blocks         <- 6
trials_per_block <- 25

mu_b0       <- -1.09
sd_b0       <- 1.17
mu_b1       <- 1.0

scenarios <- tibble(
  sd_b1      = c(0.10, 1.20, 1.74),
  source     = c("Ben-Artzi preregistration", "Ben-Artzi et al. (2026) outcome-relevant WSLS", "own pilot (N = 35)"),
  n_grid     = list(c(20, 30, 40, 60, 80, 100, 130),
                    c(100, 150, 200, 300, 400, 500, 600),
                    c(200, 300, 400, 500, 700, 900, 1000))
) |>
  mutate(scenario = sprintf("sd%.2f", sd_b1), scenario_id = row_number())

n_reps        <- 20
target_widths <- c(0.20, 0.30, 0.40)

#### RUN ####

source(file.path(code_dir, "01_simulate_data.R"))
source(file.path(code_dir, "02_fit_functions.R"))

if (run_mode == "fit") {
  source(file.path(code_dir, "03_compile_and_check.R"))
  source(file.path(code_dir, "04_run_grid.R"))
}
source(file.path(code_dir, "05_summarise.R"))
source(file.path(code_dir, "06_figure.R"))
