# Analysis: between-participant SD of the WSLS reward effect (pilot, N = 35)

**Formula:** `stays | trials(n) ~ 0 + Intercept + reward_prev + (1 + reward_prev | participant)`, binomial
**Data:** `data/ioc-all-fixed-pilot/task/` (35 participants, 144 stay observations each)
**Created:** 2026-12-08

## 1. Question

How much does the reward (win-stay) effect vary between participants? The SD of the per-participant effect is the input that sets the sample size in the preregistration's precision simulation (`simulations/wsls_precision_effect1/`, scenario SD = 1.74).

The pooled model in `analysis/wsls_pilot/` has one `beta` for everyone. It cannot answer this question, and its interval is too narrow because it ignores the differences between participants.

## 2. Variables

- **Outcome:** `stays` out of `n`: the number of times the participant repeated their previous choice, counted separately after a loss and after a win. Stays are counted within a block. A trial counts only if it and the previous trial were valid.
- **Predictors:** `reward_prev` (0 = loss, 1 = win on the previous trial).
- **Grouping / random effects:** an intercept and a reward effect per participant, with their correlation.
- **Subsets:** all participants (35); those who understood the instructions (32); those who also felt the condition as instructed (22). The ID lists are in `main.R`.

## 3. Approved settings

- **Family:** binomial.
- **Priors:** the preregistered ones: normal(0, 2) on `b` (intercept included, via `0 + Intercept`), exponential(1) on `sd`, lkj(2) on `cor`.
- **Sampling:** 4 chains, 1000 warm-up + 2000 sampling, adapt_delta 0.95, seed 1.
- **Figures:** none.

Run from the repo root: `Rscript analysis/wsls_pilot_sd/main.R`.

## 4. Findings

Convergence: 0 divergences in all three fits; max R-hat 1.01; min bulk ESS 575 (`output/03_diagnostics.csv`).

Median [90% CI] (`output/03_population_estimates.csv`):

| Subset | N | Mean reward effect | **SD of reward effect** | Mean intercept | SD of intercept | Correlation |
|---|---|---|---|---|---|---|
| All | 35 | 0.95 [0.46, 1.46] | **1.73 [1.42, 2.18]** | −1.10 [−1.47, −0.71] | 1.31 [1.05, 1.66] | −0.48 [−0.69, −0.21] |
| Understood | 32 | 0.98 [0.43, 1.51] | **1.74 [1.42, 2.19]** | −1.16 [−1.57, −0.75] | 1.32 [1.06, 1.69] | −0.53 [−0.72, −0.27] |
| Felt as instructed | 22 | 1.16 [0.55, 1.81] | **1.70 [1.31, 2.24]** | −1.43 [−1.89, −0.98] | 1.19 [0.90, 1.62] | −0.32 [−0.60, 0.04] |

- **The SD of the reward effect is about 1.7 in every subset.** It is larger than the mean effect: about one participant in five has a negative effect.
- A model-free check gave the same result. Per-participant log-odds differences have an SD of 1.90; after removing the sampling noise of about 72 trials per side, the SD is about 1.8.
- **The SD of the intercept is 1.31.** The precision simulation used 1.17.
- **The intercept and the reward effect are negatively correlated (about −0.5).** Participants who stay more after a loss show a smaller reward effect. The precision simulation assumes a correlation of 0.
