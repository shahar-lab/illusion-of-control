# reads: artifacts/fits/*.csv · writes: artifacts/df_hdi.rds, output/04_hdi_by_n.csv

#### COLLECT THE FITS ####
# One row per fit: sample size, data set, the 95% HDI of the slope location, diagnostics

result_files <- list.files(fits_dir, pattern = "\\.csv$", full.names = TRUE)
df_hdi       <- read_csv(result_files, show_col_types = FALSE)

saveRDS(df_hdi, file.path(artifacts_dir, "df_hdi.rds"))

#### ONE ROW PER SAMPLE SIZE ####
# Descriptive only: no sample size is chosen here. The researcher reads the figure from 05.

df_hdi_by_n <- df_hdi |>
  summarise(
    n_fits             = n(),
    width_mean         = mean(hdi_width),
    width_sd           = sd(hdi_width),
    width_min          = min(hdi_width),
    width_max          = max(hdi_width),
    prop_width_target  = mean(hdi_width <= target_width),
    slope_bias         = mean(slope_mean) - mu_b1,
    coverage           = mean(covered),
    n_rerun            = sum(adapt_delta == adapt_delta_rerun),
    n_divergent        = sum(divergences > 0),
    n_rhat_above_max   = sum(max_rhat > rhat_max),
    min_ess_bulk       = min(min_ess_bulk),
    mean_minutes       = mean(minutes),
    .by = n_participants
  ) |>
  arrange(n_participants)

print(df_hdi_by_n, width = Inf)

write_csv(df_hdi_by_n, file.path(output_dir, "04_hdi_by_n.csv"))
