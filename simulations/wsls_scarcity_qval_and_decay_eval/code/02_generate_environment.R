# reads: nothing · writes: artifacts/environment.rds

#### GENERATE ENVIRONMENT ####

# One cfg per scarcity level, in the format sim.block() expects:
# expvalues is an Narms x Ntrials matrix of p(win)
environment <- lapply(p_win_levels, function(p_win) {
  list(
    p_win     = p_win,
    Nsubjects = Nsubjects,
    Narms     = Narms,
    Ntrials   = Ntrials,
    expvalues = matrix(p_win, nrow = Narms, ncol = Ntrials)
    # expvalues: 3 x 150 (arm x trial)
  )
})
names(environment) <- as.character(p_win_levels)

stopifnot(all(vapply(environment, \(e) all(dim(e$expvalues) == c(Narms, Ntrials)), logical(1))))

write_rds(environment, file.path(artifacts_dir, "environment.rds"))

cat("Environment: p(win) =", paste(p_win_levels, collapse = ", "),
    "on all", Narms, "arms,", Ntrials, "trials\n")
