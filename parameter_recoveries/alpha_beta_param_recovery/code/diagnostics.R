#### CONVERGENCE DIAGNOSTICS ####

fit <- read_rds(file.path(artifacts_dir, "fit.rds"))

cat("\n=== DIVERGENCE AND TREE-DEPTH SUMMARY ===\n")
fit$diagnostic_summary()

group_vars <- c("mu_alpha", "mu_beta", "sigma_alpha", "sigma_beta")
summary_table <- fit$summary(
  variables = group_vars,
  c("rhat", "ess_bulk", "ess_tail")
)
print(summary_table)

n_rhat_bad <- sum(summary_table$rhat > 1.01, na.rm = TRUE)
n_ess_bad  <- sum(summary_table$ess_bulk < 400, na.rm = TRUE)

cat("\n=== CONVERGENCE CHECK (vs. RUN_CONVENTIONS.md targets) ===\n")
cat("Rhat > 1.01:     ", n_rhat_bad, "/ 4 group-level parameters\n")
cat("ESS_bulk < 400:  ", n_ess_bad,  "/ 4 group-level parameters\n")
cat("Target: 0 on both counts\n\n")

nuts_params <- fit$diagnostic_summary()[c("divergences", "max_treedepth")]
if (!is.null(nuts_params)) {
  cat("Divergences and max treedepth hits: see table above\n")
}

Nsubjects <- read_rds(file.path(artifacts_dir, "cfg.rds"))$Nsubjects
subject_vars <- c(paste0("alpha_sbj[", 1:Nsubjects, "]"),
                  paste0("beta_sbj[",  1:Nsubjects, "]"))

df_diag <- fit$draws(variables = group_vars, format = "df")

pdf(file.path(output_dir, "Diagnostics.pdf"), width = 14, height = 10)

bayesplot::mcmc_trace(df_diag, facet_args = list(scales = "free_y"))
title("Trace Plots (group-level parameters)", line = 0)

bayesplot::mcmc_rank_overlay(df_diag)
title("Rank Plots (group-level parameters)", line = 0)

bayesplot::mcmc_pairs(df_diag)
title("Pairs Plot (group-level parameters)", line = 0)

subject_summary <- fit$summary(
  variables = subject_vars,
  c("rhat", "ess_bulk")
)
subject_summary <- subject_summary |>
  bind_rows(
    fit$summary(variables = group_vars, c("rhat", "ess_bulk"))
  )

rhat_vals <- subject_summary$rhat
ess_vals  <- subject_summary$ess_bulk

par(mfrow = c(1, 2))
hist(rhat_vals, breaks = 30, main = "Rhat Distribution (all parameters)", xlab = "Rhat")
abline(v = 1.01, col = "red", lty = 2, lwd = 2)
hist(ess_vals, breaks = 30, main = "ESS_bulk Distribution (all parameters)", xlab = "ESS_bulk")
abline(v = 400, col = "red", lty = 2, lwd = 2)
par(mfrow = c(1, 1))

dev.off()

cat("Saved: Diagnostics.pdf\n")
