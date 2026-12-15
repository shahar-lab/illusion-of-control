# reads: artifacts/fits/*.csv · writes: artifacts/df_hdi.rds, output/04_hdi_by_n.csv

#### COLLECT THE FITS ####
# One row per fit and effect: scenario, N, data set, effect, its 95% HDI, diagnostics
# size: 2 scenarios * 13 N * n_datasets * 7 effects = 182 rows with one data set per N

result_files <- list.files(fits_dir, pattern = "[.]csv$", full.names = TRUE)
df_hdi       <- read_csv(result_files, show_col_types = FALSE)

saveRDS(df_hdi, file.path(artifacts_dir, "df_hdi.rds"))

#### ONE ROW PER SCENARIO, N AND EFFECT ####
# Descriptive only: no sample size is chosen here. The researcher reads the figure from 05.
# With one data set per N, the SD of the width is NA and coverage is 0 or 1.

df_hdi_by_n <- df_hdi |>
  summarise(
    n_fits            = n(),
    width_mean        = mean(hdi_width),
    width_sd          = sd(hdi_width),
    prop_width_target = mean(hdi_width <= target_width),
    estimate_mean     = mean(estimate),
    bias              = mean(estimate - true_value),
    coverage          = mean(covered),
    n_rerun           = sum(adapt_delta == adapt_delta_rerun),
    n_divergent       = sum(divergences > 0),
    n_rhat_above_max  = sum(max_rhat > rhat_max),
    min_ess_bulk      = min(min_ess_bulk),
    mean_minutes      = mean(minutes),
    .by = c(scenario, sd_change, n_participants, effect)
  ) |>
  arrange(scenario, n_participants, effect)

print(df_hdi_by_n, n = Inf, width = Inf)

write_csv(df_hdi_by_n, file.path(output_dir, "04_hdi_by_n.csv"))
