#### SETUP ####

library(brms)
library(dplyr)
library(HDInterval)

n_participants    <- 100
p_win             <- 0.8
n_blocks          <- 6
trials_per_block  <- 25
mu_b0 <- -1.09; sd_b0 <- 1.17
mu_b1 <-  1.00; sd_b1 <- 1.20

#### SIMULATE ####

set.seed(1)
participants <- tibble(
  participant = 1:n_participants,
  b0 = rnorm(n_participants, mu_b0, sd_b0),
  b1 = rnorm(n_participants, mu_b1, sd_b1)
)

trials <- participants |>
  reframe(block = rep(1:n_blocks, each = trials_per_block), trial = rep(1:trials_per_block, n_blocks), .by = c(participant, b0, b1)) |>
  mutate(reward = rbinom(n(), 1, p_win)) |>
  mutate(reward_prev = lag(reward), .by = c(participant, block)) |>
  filter(trial > 1) |>
  mutate(stay = rbinom(n(), 1, plogis(b0 + b1 * reward_prev)))

counts <- trials |> summarise(stays = sum(stay), n = n(), .by = c(participant, reward_prev))
print(head(counts, 6))

#### FIT ####

fit <- brm(
  stays | trials(n) ~ 0 + Intercept + reward_prev + (1 + reward_prev | participant),  # 0 + Intercept: normal(0, 2) prior covers the intercept too, as in the main grid
  data = counts, family = binomial(),
  prior = c(prior(normal(0, 2), class = b), prior(exponential(1), class = sd), prior(lkj(2), class = cor)),
  chains = 4, cores = 4, warmup = 1000, iter = 2000, backend = "cmdstanr", seed = 1
)

#### PRECISION ####

draws <- as_draws_df(fit)
slope_hdi     <- hdi(draws$b_reward_prev, credMass = 0.90)
intercept_hdi <- hdi(draws$b_Intercept,  credMass = 0.90)
cat(sprintf("slope:     90%% HDI [%.2f, %.2f], width %.2f (true %.2f)\n", slope_hdi[1], slope_hdi[2], diff(slope_hdi), mu_b1))
cat(sprintf("intercept: 90%% HDI [%.2f, %.2f], width %.2f (true %.2f)\n", intercept_hdi[1], intercept_hdi[2], diff(intercept_hdi), mu_b0))
