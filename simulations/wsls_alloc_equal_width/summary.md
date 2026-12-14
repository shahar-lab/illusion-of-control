# WSLS allocation: three scarcity groups, group sizes for equal per-group HDI width

The sibling of `simulations/wsls_alloc_equal_n/`, with the same code and the same specification
except for one thing: how each total N is split over the three groups. Here every group's share
is chosen so that each group's own reward effect is expected to have an equally wide HDI.
The target is still the **pooled** effect (95% HDI about 0.20 wide); per-group widths are reported.

## Specification (researcher, 13 December 2026)
Everything in `simulations/wsls_alloc_equal_n/summary.md` (groups, generating values, total N
250–400 in steps of 25, 20 data sets, the two binomial fits, priors, sampling, 95% HDI), except:

- **Allocation, set from the formula:** n_g is proportional to sd_b1² + se_g², where se_g² is the
  expected sampling variance of one person's reward effect in group g:
  se_g² = 1 / (149 · p · q_win(1 − q_win)) + 1 / (149 · (1 − p) · q_loss(1 − q_loss)),
  with q_loss = logistic(−1.0) and q_win = logistic(0.0), the population means.
  - se² is 0.177 at p = .2, 0.122 at p = .5 and 0.204 at p = .8, so the shares are
    .337 / .313 / .350. At a total of 300 that is 101 / 94 / 105 participants.
  - Shares are rounded to whole people, with the leftover participants given to the largest remainders.
  - The run checks the formula: if it is right, the three group widths come out about equal.

## Comparison with equal N
`07_compare_allocations.R` reads `simulations/wsls_alloc_equal_n/output/05_hdi_by_n.csv` and draws
both allocations side by side, with the same y axis. Run the equal-N folder first. If it has not
finished, `07` stops with a message, and it can be rerun alone later.

### Assumed
As in the equal-N folder. In addition, the comparison figure is two facets, one per allocation.

## How to run
From the repo root: `Rscript simulations/wsls_alloc_equal_width/main.R`, after the equal-N folder.
About 2.5 hours.

## Files
- `code/01`–`06`: as in the equal-N folder; `output/01_group_sizes.csv` shows the unequal group sizes.
- `code/07_compare_allocations.R` → `output/07_compare_allocations.pdf` / `.png`

## Findings
Run 13 December 2026: 20 data sets × 7 total sizes × 2 models = 280 fits per folder, all finished. Mean 95% HDI width of the reward effect (SD across data sets in output/05_hdi_by_n.csv):

| Total N | Equal N: pooled (shared slope) | Equal N: p .2 / .5 / .8 | Equal width: pooled (shared slope) | Equal width: p .2 / .5 / .8 |
|---|---|---|---|---|
| 250 | 0.216 | 0.378 / 0.363 / 0.382 | 0.217 | 0.379 / 0.375 / 0.374 |
| 275 | 0.202 | 0.358 / 0.339 / 0.357 | 0.202 | 0.355 / 0.347 / 0.352 |
| 300 | 0.195 | 0.342 / 0.327 / 0.347 | 0.195 | 0.341 / 0.338 / 0.341 |
| 325 | 0.189 | 0.329 / 0.314 / 0.332 | 0.188 | 0.329 / 0.327 / 0.325 |
| 350 | 0.183 | 0.321 / 0.307 / 0.325 | 0.183 | 0.318 / 0.315 / 0.314 |
| 375 | 0.174 | 0.307 / 0.293 / 0.310 | 0.173 | 0.304 / 0.303 / 0.302 |
| 400 | 0.169 | 0.296 / 0.281 / 0.301 | 0.170 | 0.296 / 0.292 / 0.294 |

- **Pooled effect:** the two allocations give the same pooled width at every total N (difference ≤ 0.001). The mean width reaches 0.20 at about N = 280–290 (a 1/√N fit gives 288 for both). Most data sets (65–75%) are at or below 0.20 at N = 300, and every data set is at N = 350.
- **Shared slope vs average of group slopes:** these are nearly identical (within 0.003).
- **Per-group effects:** each group's HDI is about 1.75 times as wide as the pooled one, about 0.34 at N = 300 and 0.30 at N = 400. No group reaches 0.20 anywhere on the grid.
  - With equal N, the p .5 group is about 0.015–0.02 narrower than p .2 and p .8.
  - With the formula-based sizes, all three groups are within 0.01 of each other. The allocation equalises the per-group widths, as designed.
- **Calibration:** 95% HDI coverage 0.92–0.95 per model and allocation. Pooled bias within ±0.014; per-group bias within ±0.05.
- **Diagnostics:**
  - 0 divergences, so there were no reruns at adapt_delta 0.95.
  - Minimum bulk ESS ≥ 500.
  - R-hat above 1.01 on some population-level parameter: in equal_n, 2 shared and 4 groups fits; in equal_width, 2 shared and 1 groups fit.

