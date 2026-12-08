# reads: settings from main.R · writes: artifacts/true_parameters.rds

#### DRAW THIS PARTICIPANT'S PARAMETERS ####

# One draw from each population distribution set in main.R.
b0 <- rnorm(1, mean = mu_b0, sd = sd_b0)
b1 <- rnorm(1, mean = mu_b1, sd = sd_b1)


#### WHAT THESE VALUES MEAN ####

# b0 and b1 are on the log-odds scale. plogis() turns log-odds into a probability.
# They give the only two probabilities this participant ever behaves by:
p_stay_after_loss <- plogis(b0)        # reward_prev = 0  ->  log-odds = b0
p_stay_after_win  <- plogis(b0 + b1)   # reward_prev = 1  ->  log-odds = b0 + b1

cat(sprintf("b0 = %5.2f  ->  P(stay | previous loss) = %.2f\n", b0, p_stay_after_loss))
cat(sprintf("b1 = %5.2f  ->  P(stay | previous win)  = %.2f\n", b1, p_stay_after_win))


#### SAVE ####

true_parameters <- tibble(
  b0                = b0,
  b1                = b1,
  p_stay_after_loss = p_stay_after_loss,
  p_stay_after_win  = p_stay_after_win
)

saveRDS(true_parameters, file.path(artifacts_dir, "true_parameters.rds"))
