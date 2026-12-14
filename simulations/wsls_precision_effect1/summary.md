# WSLS precision: sample size for the reward effect, 50% condition

How precisely does a hierarchical Bernoulli model estimate the population slope of the
reward effect on staying, as the number of participants grows? This job simulates the 50%
condition only and plots the width of the 95% HDI of the slope location against N. It does not
choose a sample size: the researcher reads the figure.

## Change log
- **8 December 2026: rewritten.** The specification changed: one condition (p = .5), new generating
  values, new priors, no random-effect correlation, Bernoulli instead of binomial, a 95% HDI,
  and N = 50 to 1000 in total. The code was rewritten for readability: no custom functions, no
  `lapply`, and plain `for` loops. The previous version (three conditions, effect 1.0, 90% HDI) and
  its findings are in commit `5c6a5ed`. None of its results carry over.

## Specification (researcher, 8 December 2026)
- **Task:** one condition, p(win) = .5, 150 trials per participant.
- **Generative model:** logit P(stay) = b0_i + b1_i · reward_prev, with b0 and b1 drawn independently.
  - b0 ~ N(−1.0, 0.5)
  - b1 ~ N(1.0, 0.75)
- **Fit:** `stay ~ 0 + Intercept + reward_prev + (1 + reward_prev || participant)`, Bernoulli,
  on trial-level data. No correlation between the random effects.
- **Priors:** normal(0, 1.5) on the intercept and slope locations (`class = b`). normal(1, 1) on the
  intercept and slope SDs (`class = sd`), which brms truncates at 0.
- **Sampling:** 4 chains, 1000 warm-up + 1000 sampling, adapt_delta 0.80. A fit with divergences
  is rerun at 0.95.
- **Sample sizes:** N = 50, 100, 200, 500, 1000 participants in total.
- **Precision measure:** the width of the 95% HDI of the slope location (`b_reward_prev`).
  The target width of 0.20 is drawn on the figure as a reference line. No decision rule is applied.
- **Parallel:** each fit uses all the machine's physical cores. The 4 chains run side by side, and each
  chain is split over `floor(cores / 4)` threads (brms `threading()`). The fits themselves
  run one after another.

### Assumed (marked `ASSUMED[...]` in the code)
- 20 simulated data sets per sample size, 100 fits in total.
- The 150 trials form one continuous sequence with no blocks, which gives 149 stay
  observations per participant.
- Seeds: 2026 for the simulation, and `N * 100 + data set` for each fit's sampler.
- Figure: two panels, with the x axis on a log scale. (A) The 95% HDIs per data set, with the true slope
  location. (B) Their widths, with the mean per N and the 0.20 reference line.

## How to run
On the machine with the cores, from the repo root: `Rscript simulations/wsls_precision_effect1/main.R`.

- `01` simulates every data set. `02` compiles the model once. `03` fits each data set by
  `update()` on the compiled model.
- `03` writes one results file per fit to `artifacts/fits/` and skips fits whose file exists.
  An interrupted run continues where it stopped if you start `main.R` again.
- To rerun from scratch, delete `artifacts/`.
- Runtime has not been measured. `03` prints the minutes each fit took.

## Files
- `code/01_simulate_data.R` → `artifacts/df_sim.rds`
- `code/02_compile_model.R` → `artifacts/model_template.rds` (prints the priors, so you can check them)
- `code/03_fit_models.R` → `artifacts/fits/N<n>_dataset<d>.csv`
- `code/04_summarise_hdi.R` → `output/04_hdi_by_n.csv`: per N, the mean, SD and range of the width;
  the proportion of fits at or below 0.20; bias; coverage; and diagnostics.
- `code/05_plot_hdi_by_n.R` → `output/05_hdi_by_n.pdf` / `.png`
- `code/06_plot_width_curve.R` → `output/06_hdi_width_curve.pdf` / `.png`: every fit's width, the mean per N, and a 1/√N curve fitted to the means, marking the N at which it reaches 0.20

## Findings
Run on 11 December 2026, 09:09–19:26 (about 10 h 20 min), 100 fits, each with 4,000 draws.

| N | Mean width of the 95% HDI (range) | Data sets at or below 0.20 | Bias | Coverage |
|---|---|---|---|---|
| 50 | 0.48 (0.41–0.56) | 0/20 | −0.001 | 0.95 |
| 100 | 0.33 (0.29–0.35) | 0/20 | −0.039 | 0.95 |
| 200 | 0.23 (0.20–0.26) | 0/20 | −0.028 | 0.85 |
| 500 | 0.15 (0.13–0.16) | 20/20 | 0.004 | 0.95 |
| 1000 | 0.10 (0.10–0.11) | 20/20 | 0.004 | 1.00 |

- The target width of 0.20 is reached between N = 200 and N = 500. A 1/√N curve fitted to the five mean widths reaches 0.20 at about N = 275 (`output/06_hdi_width_curve.png`).
- Diagnostics: 0 divergences, no reruns at adapt_delta 0.95, no R-hat above the maximum, lowest bulk ESS 1,246. 22 fits (19 of 20 at N = 1000) hit the maximum tree depth on some transitions (up to 68%), which slowed sampling without affecting R-hat or ESS.
- These widths assume an SD of the reward effect of 0.75, below the pilot estimate (1.73, or about 1.2 without two reversed participants; see `analysis/wsls_pilot_sd/`). A larger SD would raise the required N.
