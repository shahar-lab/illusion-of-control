# reads: artifacts/reps/*.csv, artifacts/draws/*.rds · writes: output/precision_fits.csv, output/cell_summary.csv,
#        output/pairwise_fits.csv, output/required_n.csv, output/required_n_by_condition.csv

#### COMBINE FITS ####

fits <- list.files(reps_dir, pattern = "[.]csv$", full.names = TRUE) |>
  map(\(f) read_csv(f, show_col_types = FALSE)) |>
  list_rbind() |>
  arrange(sd_b1, condition, n_per_cond, rep)
write_csv(fits, file.path(output_dir, "precision_fits.csv"))
conds_done <- sort(unique(fits$condition))

#### PER-CONDITION CELL SUMMARY ####

cell_summary <- fits |>
  summarise(
    n_fits        = n(),
    width_mean    = mean(width),
    width_sd      = sd(width),
    width_intercept_mean = mean(width_intercept),
    coverage_90   = mean(covered),
    bias          = mean(est_mean - mu_b1),
    n_flag_rhat   = sum(flag_rhat),
    n_diverged    = sum(flag_diverged),
    n_rerun       = sum(rerun),
    max_rhat      = max(max_rhat),
    min_ess_bulk  = min(min_ess_bulk),
    mean_fit_min  = mean(fit_seconds) / 60,
    .by = c(scenario, sd_b1, condition, n_per_cond)
  ) |>
  arrange(sd_b1, condition, n_per_cond)
write_csv(cell_summary, file.path(output_dir, "cell_summary.csv"))

#### PAIRWISE DIFFERENCES ####

hdi_width <- function(x) { ci <- hdi(x, credMass = 0.90); unname(ci[2] - ci[1]) }

pairwise <- imap(pair_list, function(pr, nm) {
  if (!all(pr %in% conds_done)) return(NULL)
  fits |>
    filter(condition == pr[1]) |>
    distinct(scenario, sd_b1, n_per_cond, rep) |>
    semi_join(fits |> filter(condition == pr[2]), by = c("scenario", "n_per_cond", "rep")) |>
    mutate(
      pair = nm,
      width = pmap_dbl(list(scenario, n_per_cond, rep), function(s, n, r) {
        stem <- \(cond) file.path(draws_dir, sprintf("%s_%s_N%04d_rep%02d.rds", s, cond, n, r))
        hdi_width(readRDS(stem(pr[1])) - readRDS(stem(pr[2])))
      })
    )
}) |> list_rbind()
if (nrow(pairwise) > 0) write_csv(pairwise, file.path(output_dir, "pairwise_fits.csv"))

#### REQUIRED N ####

interp_at <- function(n, y, n_star) approx(1 / sqrt(n), y, xout = 1 / sqrt(n_star))$y

required_n <- function(n, w, target) {
  i <- which(w <= target)[1]
  if (is.na(i)) return(tibble(n_required = NA_real_, n_label = paste0("> ", max(n)), interpolated = FALSE))
  if (i == 1) return(tibble(n_required = n[1], n_label = paste0("<= ", n[1]), interpolated = FALSE))
  x <- 1 / sqrt(n[(i - 1):i])
  x_star <- x[1] + (target - w[i - 1]) * diff(x) / (w[i] - w[i - 1])
  n_star <- ceiling(1 / x_star^2 / 10) * 10
  tibble(n_required = n_star, n_label = paste0(n_star, " (interpolated)"), interpolated = TRUE)
}

required_by_condition <- cell_summary |>
  nest(cells = -c(scenario, sd_b1, condition)) |>
  expand_grid(target_width = target_widths) |>
  mutate(res = map2(cells, target_width, \(c, t) required_n(c$n_per_cond, c$width_mean, t))) |>
  unnest(res) |>
  select(-cells)
write_csv(required_by_condition, file.path(output_dir, "required_n_by_condition.csv"))

worst <- cell_summary |>
  summarise(width_worst = max(width_mean), worst_condition = condition[which.max(width_mean)],
            width_avg = mean(width_mean), .by = c(scenario, sd_b1, n_per_cond)) |>
  arrange(sd_b1, n_per_cond)

pair_cells <- if (nrow(pairwise) > 0) {
  pairwise |> summarise(width_mean = mean(width), .by = c(scenario, pair, n_per_cond)) |> arrange(n_per_cond)
} else tibble(scenario = character(), pair = character(), n_per_cond = numeric(), width_mean = numeric())

required <- worst |>
  nest(cells = -c(scenario, sd_b1)) |>
  expand_grid(target_width = target_widths) |>
  mutate(res = map2(cells, target_width, \(c, t) required_n(c$n_per_cond, c$width_worst, t))) |>
  unnest(res) |>
  mutate(
    conditions_included = paste(conds_done, collapse = ", "),
    diff_width = map2_chr(scenario, n_required, function(s, ns) {
      pc <- pair_cells |> filter(scenario == s)
      if (nrow(pc) == 0 || is.na(ns)) return(NA_character_)
      pc |>
        summarise(w = interp_at(n_per_cond, width_mean, min(max(ns, min(n_per_cond)), max(n_per_cond))), .by = pair) |>
        mutate(txt = sprintf("%s: %.2f", pair, w)) |>
        pull(txt) |>
        paste(collapse = "; ")
    }),
    n_total          = 3 * n_required,
    recruit_per_cond = ceiling(n_required / 0.85),
    recruit_total    = 3 * recruit_per_cond
  ) |>
  select(-cells) |>
  arrange(target_width, sd_b1)
write_csv(required, file.path(output_dir, "required_n.csv"))

print(cell_summary |> select(scenario, condition, n_per_cond, n_fits, width_mean, width_sd, coverage_90, bias, n_flag_rhat, n_diverged, mean_fit_min), n = Inf, width = Inf)
print(required_by_condition, n = Inf, width = Inf)
print(required, n = Inf, width = Inf)
