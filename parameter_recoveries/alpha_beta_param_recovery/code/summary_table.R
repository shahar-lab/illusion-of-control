#### PARAMETER RECOVERY SUMMARY TABLE ####

individual_params <- read_csv(file.path(artifacts_dir, "individual_params.csv"), show_col_types = FALSE)
recovered_medians <- read_csv(file.path(artifacts_dir, "recovered_medians.csv"), show_col_types = FALSE)

recovery_summary <- tibble(
  param = c("alpha", "beta"),
  pearson_r = c(
    cor(individual_params$alpha, recovered_medians$alpha),
    cor(individual_params$beta, recovered_medians$beta)
  )
)

write_csv(recovery_summary, file.path(artifacts_dir, "recovery_summary.csv"))

cat("\n=== PARAMETER RECOVERY SUMMARY ===\n")
print(recovery_summary)
cat("\n")
