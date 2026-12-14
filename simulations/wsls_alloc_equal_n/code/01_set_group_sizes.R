# reads: nothing · writes: artifacts/df_groups.rds, output/01_group_sizes.csv

#### EXPECTED NOISE OF ONE PERSON'S REWARD EFFECT, PER GROUP ####
# A person's reward effect is a difference in log-odds of staying, after a win and after a
# loss. Its sampling variance is about 1 / (n_win * q_win * (1 - q_win)) + the same for losses,
# where q is P(stay) at the population means. Fewer wins (p = .2) or fewer losses (p = .8)
# make it noisier. This is used only by the "equal_width" allocation.

n_obs  <- n_trials - 1                 # stay observations per participant
q_loss <- plogis(mu_b0)
q_win  <- plogis(mu_b0 + mu_b1)

df_noise <- tibble(condition = names(conditions), p_win = unname(conditions)) |>
  mutate(
    se2    = 1 / (n_obs * p_win * q_win * (1 - q_win)) +
             1 / (n_obs * (1 - p_win) * q_loss * (1 - q_loss)),
    # between-person variance plus measurement noise: what one person adds to the group mean
    weight = sd_b1^2 + se2
  )

#### GROUP SIZES FOR EVERY TOTAL N ####
# Each group's share: equal, or proportional to its weight. Shares are turned into whole
# people by rounding down and giving the leftover people to the largest remainders.

if (allocation == "equal_n")     share <- rep(1 / 3, 3)
if (allocation == "equal_width") share <- df_noise$weight / sum(df_noise$weight)

groups <- list()
for (total_n in total_sizes) {
  exact    <- total_n * share
  n_group  <- floor(exact)
  leftover <- total_n - sum(n_group)
  extra    <- order(exact - n_group, decreasing = TRUE)[seq_len(leftover)]
  n_group[extra] <- n_group[extra] + 1

  groups[[length(groups) + 1]] <- df_noise |>
    mutate(total_n = total_n, n_group = n_group)
}

df_groups <- bind_rows(groups) |>
  select(total_n, condition, p_win, se2, weight, n_group)

# Check by eye: the three groups add up to the total N
print(df_groups, n = Inf)
stopifnot(all(summarise(df_groups, s = sum(n_group), .by = total_n)$s == total_sizes))

saveRDS(df_groups, file.path(artifacts_dir, "df_groups.rds"))
write_csv(df_groups, file.path(output_dir, "01_group_sizes.csv"))
