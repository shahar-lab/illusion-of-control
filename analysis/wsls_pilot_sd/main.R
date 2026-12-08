rm(list = ls())

#### SETUP ####

library(here)
library(dplyr)
library(readr)
library(brms)
library(posterior)

project_root  <- here::here()
folder_dir    <- file.path(project_root, "analysis", "wsls_pilot_sd")
code_dir      <- file.path(folder_dir, "code")
artifacts_dir <- file.path(folder_dir, "artifacts")
output_dir    <- file.path(folder_dir, "output")
data_path     <- file.path(project_root, "data", "ioc-all-fixed-pilot", "task")

# Subsets: all participants, those who understood the instructions, and those who also felt the condition as instructed
misunderstood  <- c("67dae998d8f2cfb8a8e3bf03", "6a087d170d5521dd2055e045", "6a0ac6bc5fb56e6d7f8e6569")
felt_different <- c("677009b08130c3028f6a8a6d", "68598a1d4cebd213b2abb1d9", "69b7e04340b00585acbb91ac",
                    "6a0092581cd317f1ff1765a2", "5c41f9ce4fe4f800016dfaac", "651d64e4756ee3358eeb981f",
                    "6982544679288685d8a0199f", "69a7048762f2aacbfb3c2f02", "69de2b262f16bdb2c0122847",
                    "6a01c4c8248651c0157c76c5")

# Model and priors: the same as the preregistered model (simulations/wsls_precision_effect1)
model_formula <- bf(stays | trials(n) ~ 0 + Intercept + reward_prev + (1 + reward_prev | participant))
model_priors  <- c(prior(normal(0, 2), class = b), prior(exponential(1), class = sd), prior(lkj(2), class = cor))

chains        <- 4
iter_warmup   <- 1000
iter_sampling <- 2000
adapt_delta   <- 0.95
seed_stan     <- 1


#### EXECUTE PIPELINE ####

source(file.path(code_dir, "01_prep_data.R"))
source(file.path(code_dir, "02_fit_model.R"))
source(file.path(code_dir, "03_summarise.R"))
