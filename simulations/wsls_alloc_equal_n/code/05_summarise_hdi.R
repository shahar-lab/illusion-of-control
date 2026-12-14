# reads: artifacts/fits/*.csv, artifacts/df_groups.rds · writes: artifacts/df_hdi.rds, output/05_hdi_by_n.csv

#### COLLECT THE FITS ####
# One row per fit and effect: total N, data set, model, effect, its 95% HDI, diagnostics

result_files <- list.files(fits_dir, pattern = "[.]csv$", full.names = TRUE)
df_hdi       <- read_csv(result_files, show_col_types = FALSE)

saveRDS(df_hdi, file.path(artifacts_dir, "df_hdi.rds"))

#### ONE ROW PER TOTAL N AND EFFECT ####
# Descriptive only: no sample size is chosen here. The researcher reads the figure from 06.
# n_group: the number of participants behind a per-group effect (the total N for the pooled ones)

df_groups <- readRDS(file.path(artifacts_dir, "df_groups.rds")) |>
  select(total_n, effect = condition, n_group)

df_hdi_by_n <- df_hdi |>
  summarise(
    n_fits            = n(),
    width_mean        = mean(hdi_width),
    width_sd          = sd(hdi_width),
    width_min         = min(hdi_width),
    width_max         = max(hdi_width),
    prop_width_target = mean(hdi_width <= target_width),
    bias              = mean(estimate) - mu_b1,
    coverage          = mean(covered),
    n_rerun           = sum(adapt_delta == adapt_delta_rerun),
    n_divergent       = sum(divergences > 0),
    n_rhat_above_max  = sum(max_rhat > rhat_max),
    min_ess_bulk      = min(min_ess_bulk),
    mean_minutes      = mean(minutes),
    .by = c(total_n, model, effect)
  ) |>
  left_join(df_groups, by = c("total_n", "effect")) |>
  mutate(n_group = coalesce(n_group, total_n), allocation = allocation) |>
  relocate(allocation, total_n, model, effect, n_group) |>
  arrange(total_n, model, effect)

print(df_hdi_by_n, n = Inf, width = Inf)

write_csv(df_hdi_by_n, file.path(output_dir, "05_hdi_by_n.csv"))
