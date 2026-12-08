# reads: artifacts/template_single.rds · writes: artifacts/reps/<scenario>_<condition>_N<n>_rep<r>.csv, artifacts/draws/<same>.rds

#### GRID ####

grid <- scenarios |>
  select(scenario, scenario_id, sd_b1, n_grid) |>
  unnest(n_grid) |>
  rename(n_per_cond = n_grid) |>
  expand_grid(condition = run_conditions, rep = seq_len(n_reps)) |>
  mutate(
    cond_id  = match(condition, names(conditions)),
    seed     = ((scenario_id * 10 + cond_id) * 1e4 + n_per_cond) * 100 + rep,
    stem     = sprintf("%s_%s_N%04d_rep%02d", scenario, condition, n_per_cond, rep),
    out_file = file.path(reps_dir, paste0(stem, ".csv")),
    draws_file = file.path(draws_dir, paste0(stem, ".rds"))
  ) |>
  filter(!file.exists(out_file), !smoke_test | (rep == 1 & n_per_cond == min(n_per_cond)), .by = scenario) |>
  arrange(desc(n_per_cond), scenario, condition, rep)

#### FIT ONE CELL ####

run_task <- function(task) {
  if (!exists("worker_template")) {
    Sys.sleep(worker_id * 15)
    worker_template <<- readRDS(template_single_file)
  }
  csv_dir <- file.path(tempdir(), "cmdstan_csv")
  dir.create(csv_dir, showWarnings = FALSE)

  sim <- simulate_dataset(task$n_per_cond, mu_b1, task$sd_b1, task$seed, conds = task$condition)

  fit_and_extract <- function(delta) {
    t0  <- Sys.time()
    fit <- update(
      worker_template, newdata = sim$count, recompile = FALSE,
      chains = chains, cores = chains, warmup = warmup, iter = warmup + iter_sampling,
      control = list(adapt_delta = delta), seed = task$seed + 1,
      output_dir = csv_dir, refresh = 0
    )
    res <- extract_single(fit, mu_b1)
    res$row <- res$row |>
      mutate(adapt_delta = delta, fit_seconds = as.numeric(difftime(Sys.time(), t0, units = "secs")))
    rm(fit)
    unlink(list.files(csv_dir, full.names = TRUE))
    gc()
    res
  }

  res <- fit_and_extract(adapt_delta)
  diverged_initial <- res$row$divergences > 0
  if (diverged_initial) res <- fit_and_extract(adapt_delta_rerun)

  saveRDS(res$draws, task$draws_file)
  out <- task |>
    transmute(scenario, sd_b1, mu_b1 = mu_b1, condition, p_win = unname(conditions[condition]), n_per_cond, rep, seed) |>
    bind_cols(res$row) |>
    mutate(
      rerun         = diverged_initial,
      flag_rhat     = max_rhat > rhat_max,
      flag_diverged = divergences > 0
    )
  write_csv(out, task$out_file)
  task$out_file
}

#### RUN IN PARALLEL ####

cat(sprintf("[%s] %d fits to run on %d workers (conditions: %s)\n",
            format(Sys.time()), nrow(grid), n_workers, paste(run_conditions, collapse = ", ")))

if (nrow(grid) > 0) {
  t_start <- Sys.time()
  cl <- makePSOCKcluster(min(n_workers, nrow(grid)))
  clusterCall(cl, function(pkgs) invisible(lapply(pkgs, require, character.only = TRUE)), worker_packages)
  clusterExport(cl, setdiff(ls(globalenv()), c("cl", "grid")))
  clusterApply(cl, seq_along(cl), function(i) worker_id <<- i - 1)
  clusterCall(cl, function(d) options(cmdstanr_write_stan_file_dir = d), stan_dir)

  done <- parLapplyLB(cl, split(grid, seq_len(nrow(grid))), run_task, chunk.size = 1)
  stopCluster(cl)
  cat(sprintf("[%s] finished %d fits in %.1f min\n", format(Sys.time()), length(done),
              as.numeric(difftime(Sys.time(), t_start, units = "mins"))))
}
