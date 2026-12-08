# reads: nothing · writes: nothing (defines formulas, priors and per-fit extraction)

#### MODEL ####

formula_count  <- bf(stays | trials(n) ~ 0 + condition + condition:reward_prev + (1 + reward_prev | participant))
formula_trial  <- bf(stay ~ 0 + condition + condition:reward_prev + (1 + reward_prev | participant))
formula_single <- bf(stays | trials(n) ~ 0 + Intercept + reward_prev + (1 + reward_prev | participant))

model_priors <- c(
  prior(normal(0, 2), class = b),
  prior(exponential(1), class = sd),
  prior(lkj(2), class = cor)
)

pair_list <- list(
  d50_20 = c("p50", "p20"),
  d50_80 = c("p50", "p80"),
  d80_20 = c("p80", "p20")
)

#### EXTRACT ONE SINGLE-CONDITION FIT ####

extract_single <- function(fit, mu_b1) {
  x  <- as_draws_df(fit, variable = "b_reward_prev")$b_reward_prev
  ci <- hdi(x, credMass = 0.90)
  ci0 <- hdi(as_draws_df(fit, variable = "b_Intercept")$b_Intercept, credMass = 0.90)
  pop_draws <- as_draws_df(fit, variable = c("^b_", "^sd_", "^cor_"), regex = TRUE)
  diag <- summarise_draws(pop_draws, rhat, ess_bulk)
  np   <- nuts_params(fit)
  list(
    draws = x,
    row = tibble(
      width        = unname(ci[2] - ci[1]),
      hdi_low      = unname(ci[1]),
      hdi_high     = unname(ci[2]),
      est_mean     = mean(x),
      est_median   = median(x),
      covered      = unname(ci[1] <= mu_b1 & ci[2] >= mu_b1),
      width_intercept = unname(ci0[2] - ci0[1]),
      max_rhat     = max(diag$rhat),
      min_ess_bulk = min(diag$ess_bulk),
      divergences  = sum(np$Value[np$Parameter == "divergent__"])
    )
  )
}
