# WSLS precision, within-subject scarcity: every participant plays p = .2, .5 and .8

How precisely is the WSLS reward effect estimated when every participant plays all three scarcity
conditions, one per day, rather than one condition each? This job reports the width of the 95% HDI
of the reward effect in each condition, of the differences between conditions, and of their average,
as N grows. It does not choose a sample size: the researcher reads the figure.

The between-subject studies it is compared with are `simulations/wsls_precision_effect1/` (p = .5
only) and `simulations/wsls_alloc_equal_n/` / `wsls_alloc_equal_width/` (three groups).

## Specification (researcher, 15 December 2026)
- **Design:** each participant plays p(win) = .2, .5 and .8, one condition per day. 150 trials per
  day as one continuous sequence: 149 stay observations per day, 447 per participant. No day or
  order effects, no dropout.
- **Generative model:** logit P(stay) = b0_i + (b1_i + c20_i · [p = .2] + c80_i · [p = .8]) · reward_prev
  - b0 ~ N(−1.0, 0.5), the same in every condition (no condition effect on the baseline stay rate)
  - b1 ~ N(1.0, 0.75): the reward effect at p = .5
  - c20, c80 ~ N(0, SD_change): the change in the reward effect at .2 and .8 relative to .5.
    The population mean change is 0.
  - All drawn independently.
- **Scenarios:** SD_change = 0.25 and 0.75 (unknown, so both are run).
- **Sample sizes:** N = 100 to 400 in steps of 25, one data set per N and scenario: 26 fits.
- **Seeds:** none. Every run draws new data and new sampler seeds.
- **Fit:** binomial counts, one row per participant × condition × previous outcome. Dummy coding,
  p = .5 as reference (d20, d80 are 0/1):
  `stays | trials(n) ~ 0 + Intercept + d20 + d80 + reward_prev + reward_prev:d20 + reward_prev:d80 + (1 + reward_prev + reward_prev:d20 + reward_prev:d80 || participant)`
  Four person-level SDs, no correlations.
- **Priors:** normal(0, 1.5) on every `b`; normal(1, 1) on every `sd`, truncated at 0.
- **Sampling:** 4 chains, 1000 warm-up + 1000 sampling, adapt_delta 0.80; a fit with divergences is
  rerun at 0.95. R-hat target 1.01, used only to count fits above it.
- **Effects reported** (95% HDI width, bias, coverage): the reward effect at .5 (**target width 0.20**,
  drawn on the figure), at .2 and at .8; the changes .2 − .5, .8 − .5 and .8 − .2; the average of the
  three reward effects. No decision rule is applied.
- **Figure:** width against N, one coloured line per effect, a dashed line at 0.20, one panel per
  scenario.

### Assumed (marked `ASSUMED[...]` in the code, or decided by the agent)
- Each scenario's data sets are drawn independently of the other's.
- No within-chain threading: 4 chains on 4 cores.
- No environment or population figures (the researcher asked to keep it simple).
- Figure: the per-condition effects solid, the differences dashed, the same colour for a condition
  and its change from .5; the average in grey.

## How to run
From the repo root: `Rscript simulations/wsls_within_scarcity/main.R`.
`03` writes one results file per fit to `artifacts/fits/` and skips fits whose file exists, so an
interrupted run continues. To rerun from scratch, delete `artifacts/`.

## Files
- `code/01_simulate_data.R` → `artifacts/df_sim.rds` (binomial counts)
- `code/02_compile_model.R` → `artifacts/model_template.rds` (prints the priors, so you can check them)
- `code/03_fit_models.R` → `artifacts/fits/S<scenario>_N<n>_dataset<d>.csv`
- `code/04_summarise_hdi.R` → `output/04_hdi_by_n.csv`: per scenario, N and effect, the width, the
  estimate, bias, coverage and diagnostics
- `code/05_plot_hdi_by_n.R` → `output/05_hdi_by_n.pdf` / `.png`

## Findings
Run on 15 December 2026, 11:13–11:46 (about 33 min, in the cloud: 4 cores, R 4.3.3, brms 2.20.4,
cmdstanr 0.9.0, CmdStan 2.36.0). 26 fits, each with 4,000 draws. No seeds, so a rerun gives
different numbers. With one data set per N, each width is noisy (it jumps by ±0.01–0.02 between
neighbouring N), so read the trend.

Width of the 95% HDI (`output/04_hdi_by_n.csv`, `output/05_hdi_by_n.png`). The last two columns come from
a 1/√N curve fitted to the 13 widths of each effect (width = k/√N). That curve was computed outside
the pipeline, from `output/04_hdi_by_n.csv`.

| Effect | SD change | N = 100 | N = 200 | N = 300 | N = 400 | Curve: width at N = 300 | Curve: N at width 0.20 |
|---|---|---|---|---|---|---|---|
| Reward effect, p = .5 (target) | 0.25 | 0.33 | 0.22 | 0.19 | 0.16 | 0.19 | 265 |
| | 0.75 | 0.31 | 0.23 | 0.19 | 0.17 | 0.19 | 267 |
| Reward effect, p = .2 / p = .8 | 0.25 | 0.38 | 0.25 | 0.20 | 0.18 | 0.21 | ~325 |
| | 0.75 | 0.46 | 0.31 | 0.26 | 0.23 | 0.26 | ~515 |
| Average of the three | 0.25 | 0.33 | 0.22 | 0.18 | 0.16 | 0.18 | 245 |
| | 0.75 | 0.33 | 0.23 | 0.20 | 0.18 | 0.20 | 286 |
| Change .2 − .5 / .8 − .5 | 0.25 | 0.27 | 0.18 | 0.14 | 0.12 | 0.15 | ~160 |
| | 0.75 | 0.41 | 0.24 | 0.21 | 0.18 | 0.22 | ~350 |
| Change .8 − .2 | 0.25 | 0.32 | 0.21 | 0.17 | 0.15 | 0.17 | 220 |
| | 0.75 | 0.54 | 0.33 | 0.27 | 0.24 | 0.29 | 612 |

- **The target (reward effect at p = .5, width 0.20) is reached at about N = 265**, whatever the
  SD of the scarcity change. That is the same as the between-subject p = .5 study
  (`wsls_precision_effect1`, N ≈ 275): playing the other two conditions adds little to the p = .5
  estimate, because its width is set mostly by the between-person SD of the reward effect (0.75).
- **The per-condition effects at .2 and .8** reach 0.20 at about N = 325 (SD change 0.25) or 515
  (SD change 0.75). In the three-group between-subject design, each group's effect was 0.34 wide
  at a total N of 300; here it is 0.20–0.26 at N = 300.
- **The scarcity changes** are where the within-subject design gains most, and their width depends
  on the unknown SD of the change. At N = 300, .2 − .5 and .8 − .5 are 0.14 wide (SD 0.25) or 0.21
  wide (SD 0.75), and .8 − .2 is 0.17 or 0.27. By comparison, the between-subject per-group
  widths in `wsls_alloc_equal_n` (0.34 per group at a total N of 300) imply roughly 0.48 for a
  difference between two groups.
- **The average of the three reward effects** comes out close to the p = .5 effect: 0.20 at
  N ≈ 245–286.
- **Calibration:** coverage of the true value 0.92–1.00 per effect, over 26 fits. Mean bias within
  ±0.03 per effect; the largest single deviation is 0.21 (change .8 − .2, one fit).
- **Diagnostics:** 0 divergences, so there were no reruns. Six fits hit the maximum tree depth on 1–48 of 4,000
  transitions. 8 of 26 fits have a maximum R-hat above 1.01 (all ≤ 1.02), 7 of them in the
  SD 0.25 scenario. The run did not record which parameter; the small SDs of the scarcity change,
  close to 0, are the likely candidate. Lowest bulk ESS 272.
- These widths assume an SD of the reward effect of 0.75. The pilot estimate is 1.73 (about 1.2
  without two reversed participants; `analysis/wsls_pilot_sd/`). A larger SD would raise the N
  needed for every per-condition effect and the average. It would barely move the scarcity
  changes, which depend on the SD of the change instead.
