# WSLS allocation: three scarcity groups, equal N per group

The target is now the **pooled** reward effect over the three scarcity groups (p = .2, .5, .8):
the sample size is chosen so that its 95% HDI is about 0.20 wide. Each group's own effect is
estimated as well, and its width is only reported. This job splits every total N equally over
the three groups. Its sibling, `simulations/wsls_alloc_equal_width/`, runs the same code with
group sizes chosen so that every group's own HDI is expected to be equally wide.

The generating values, priors and sampling come from `simulations/wsls_precision_effect1/` (the
50%-only run, 11 December 2026), which put the required N for one group at about 275.

## Specification (researcher, 13 December 2026)
- **Groups:** p(win) = .2, .5 and .8. Each participant is in one group and plays 150 trials, one
  continuous sequence with no blocks: 149 stay observations per participant.
- **Allocation:** total N / 3 per group (rounded; leftover participants go to the first groups).
- **Generative model, the same in every group:** logit P(stay) = b0_i + b1_i · reward_prev, with
  b0 ~ N(−1.0, 0.5) and b1 ~ N(1.0, 0.75), drawn independently.
- **Total N:** 250, 275, 300, 325, 350, 375, 400. 20 data sets per total N, seed 2026.
- **Two fits per data set**, binomial on counts (`stays | trials(n)`, one row per participant and
  previous outcome):
  - shared: `0 + condition + reward_prev + (1 + reward_prev || participant)`. Its `reward_prev`
    slope is the pooled effect, **the target**.
  - groups: `0 + condition + condition:reward_prev + (1 + reward_prev || participant)`. Its three
    slopes are the per-group effects; their average is a second version of the pooled effect.
- **Priors:** normal(0, 1.5) on every `b`; normal(1, 1) on the two SDs, truncated at 0.
- **Sampling:** 4 chains, 1000 warm-up + 1000 sampling, adapt_delta 0.80; a fit with
  divergences is rerun at 0.95. R-hat target 1.01, used only to count fits above it.
- **Precision measure:** the width of the 95% HDI of each effect. 0.20 is drawn on the figure for the
  pooled effect. No decision rule is applied.

### Assumed (marked `ASSUMED[...]` in the code, or decided by the agent)
- One sampler seed per data set, `total N * 100 + data set`, used for both fits.
- No within-chain threading: the count data are small, so each fit uses 4 cores.
- The average of the three group effects is equally weighted.
- Figure: one panel, the mean width per total N with SD error bars, the points shifted
  slightly sideways so the error bars do not overlap.

## How to run
From the repo root: `Rscript simulations/wsls_alloc_equal_n/main.R`.
`04` writes one results file per fit to `artifacts/fits/` and skips fits whose file exists, so an
interrupted run continues. A sanity run (1 data set at N = 250 and 400) took 0.3–0.7 min per fit,
so the full run is about 2.5 hours.

## Files
- `code/01_set_group_sizes.R` → `output/01_group_sizes.csv`: per total N, each group's size and
  the expected per-person noise of its reward effect.
- `code/02_simulate_data.R` → `artifacts/df_sim.rds` (binomial counts)
- `code/03_compile_models.R` → `artifacts/template_shared.rds`, `artifacts/template_groups.rds`
  (prints the priors, so you can check them)
- `code/04_fit_models.R` → `artifacts/fits/N<n>_dataset<d>_<model>.csv`
- `code/05_summarise_hdi.R` → `output/05_hdi_by_n.csv`: per total N and effect, the group size,
  the mean, SD and range of the width, the share at or below 0.20, bias, coverage and diagnostics.
- `code/06_plot_hdi_by_n.R` → `output/06_hdi_by_n.pdf` / `.png`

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

