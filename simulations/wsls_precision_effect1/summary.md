# WSLS precision analysis, mean reward effect = 1.0 log-odds

Originally a clone of `simulations/wsls_precision/` (the 0.90 run, since deleted). One change: the mean reward effect is set to **1.0** log-odds instead of 0.898. One output was added: the width of the 90% HDI of the **intercept**, in answer to Ido's question about the intercept.

The researcher wrote the specification on 7 December 2026 ("the same analysis, with the effect set to 1.0") and asked for the run to be finished by the morning. Because of that, Malka's separate confirmation step was skipped.

## Specification
- Task: 3-armed luck machine at p(win) = .2, .5 or .8. 150 trials in 6 blocks of 25. The previous reward is lagged within a block, which leaves 144 stay observations per participant.
- Generative model: logit P(stay) = b0_i + b1_i · reward_prev.
  - b0 (intercept) ~ N(−1.09, 1.17).
  - b1 (reward effect, slope) ~ N(**1.0**, SD).
  - SD scenarios: 0.10 (Ben-Artzi preregistration), 1.20 (Ben-Artzi et al. 2026, outcome-relevant), 1.74 (own pilot, N = 35; see `analysis/wsls_pilot_sd/`).
- Fit: each condition separately, `stays | trials(n) ~ 0 + Intercept + reward_prev + (1 + reward_prev | participant)`, binomial.
  - Priors: normal(0, 2) on b, exponential(1) on sd, lkj(2) on cor.
  - Sampling: 4 chains, 1000 warm-up + 1000 sampling. Fits with divergences are rerun at adapt_delta 0.95.
- Grid: N per condition is 20–130 for SD 0.10, 100–600 for SD 1.20 and 200–1000 for SD 1.74, with 7 points each. There are 20 data sets per point (the same seeds as the 0.90 run), 1,260 fits in total.
- Required N is interpolated on the 1/sqrt(N) scale and rounded up to 10. The condition with the widest interval sets it.

## How to run
From the repo root: `Rscript simulations/wsls_precision_effect1/main.R fit`. Fits whose output file already exists are skipped. `... main.R summarise` only re-summarises.

To learn what a single fit does, run `one_point_example.R` (about 30 seconds). It covers one data set (p = .8, N = 100, SD 1.20, effect 1.0), with one fit and both HDIs printed, and none of the parallel machinery. In the test run it gave a slope width of 0.46, which matches the grid's 0.45 for that cell.

## Findings

Run on 7–8 December 2026, 23:25–03:18 (233 min).

### Required N per condition (slope, worst condition)

| SD | Width 0.20 | Width 0.30 | Width 0.40 | Same with effect 0.90 (0.20 / 0.30 / 0.40) |
|---|---|---|---|---|
| 0.10 | 80 | 40 | 30 | 80 / 40 / 30 |
| 1.20 | 480 | 230 | 130 | 490 / 220 / 130 |
| 1.74 | 940 | 420 | 250 | 930 / 430 / 250 |

**Setting the effect to 1.0 changed nothing that matters.** Every difference is ±10 participants, which is within the noise of 20 data sets per point. As expected, precision depends on the between-participant SD, not on the mean effect.

Totals and recruitment (×3; N / 0.85 for 15% exclusions) are in `output/required_n.csv`. For width 0.20 these are:

| SD | Total N | Recruit total |
|---|---|---|
| 0.10 | 240 | 285 |
| 1.20 | 1,440 | 1,695 |
| 1.74 | 2,820 | 3,318 |

### By condition (width 0.20)

| SD | p = .2 | p = .5 | p = .8 |
|---|---|---|---|
| 0.10 | 80 | 60 | 80 |
| 1.20 | 480 | 450 | 470 |
| 1.74 | 940 | 880 | 910 |

Both rare (p = .2) and frequent (p = .8) rewards cost precision in the slope. The slope is the difference between staying after a win and staying after a loss:
- At p = .2 there are few post-win trials.
- At p = .8 there are few post-loss trials. Those trials are what estimate the intercept, and the slope inherits their uncertainty.

The effect is large when the SD is small (SD 0.10: 80 vs 60) and small when the SD is large (SD 1.74: about 5%).

### Between-condition differences

At the N needed for a slope width of 0.20, the 90% HDI of a difference between two conditions is 0.25–0.28 wide. At the N for 0.30 it is 0.36–0.42, and at the N for 0.40 it is 0.42–0.55.

### The intercept (Ido's question)

Mean width of the 90% HDI of the intercept, at the N where the slope reaches 0.20:

| SD of slope | N | Intercept width, p = .2 / .5 / .8 |
|---|---|---|
| 0.10 | 80 | 0.45 / 0.44 / 0.48 |
| 1.20 | 500 | 0.17 / 0.18 / 0.19 |
| 1.74 | 900 | 0.13 / 0.13 / 0.14 |

The intercept's width depends on the spread of intercepts across participants (SD 1.17 in all scenarios), not on the slope's SD. At a given N it is therefore about the same in all three scenarios: about 0.28 at N = 200 and 0.20 at N = 400.
- **SD 1.20 or 1.74:** the intercept is estimated at least as precisely as the slope, as the PI expected.
- **SD 0.10:** the intercept is the less precise of the two. At N = 80 its width is about 0.45. A width of 0.20 would need about 400 per condition.

Scarcity barely moves the intercept: p = .8 is only slightly wider.

### Diagnostics
- 1,260 fits.
- 97 fits had divergences at adapt_delta 0.80 and were rerun at 0.95. After the rerun, 39 fits still had divergences, all in SD 0.10 at p = .8, where the slope SD is near zero and post-loss trials are few.
- 491 fits had R-hat > 1.01 (maximum 1.059; minimum bulk ESS 70). These are mostly in SD 0.10 and at p = .2. R-hat and ESS are computed over all b_, sd_ and cor_ parameters, so the flags most likely come from the SD and correlation parameters.
- The mean slope was recovered well: |bias| ≤ 0.06 log-odds in every cell, and coverage of the 90% HDI averaged 0.91.
- Per-cell details are in `output/cell_summary.csv`, including `width_intercept_mean`.

### Figure
`output/fig4_sample_size.png` / `.pdf`: the same layout as the 0.90 run. It is visually almost identical to it.

## Files
- `main.R`, `code/01–06`: the pipeline, the same as the source folder except `mu_b1 <- 1.0` in `main.R` and the intercept-width column in `02` and `05`.
- `one_point_example.R`: a readable single-fit version.
- `output/`: `precision_fits.csv` (one row per fit), `cell_summary.csv`, `required_n.csv`, `required_n_by_condition.csv`, `pairwise_fits.csv`, `binomial_vs_bernoulli.csv`.
- `output/logs/`: `smoke.log`, `smoke2.log`, `run_all.log`.
- `artifacts/`: compiled template, posterior draws and `reps/` (one CSV per fit). It is gitignored.
