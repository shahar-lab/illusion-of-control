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
