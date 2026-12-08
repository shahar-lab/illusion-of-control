# WSLS: one simulated participant

**Generative model:** logit P(stay) = b0 + b1 · reward_prev (the model of `simulations/wsls_precision_effect1/one_point_example.R`, which was removed when that folder was rewritten on 8 December 2026; it is in commit `5c6a5ed`)
**Fitted model:** none. This folder generates data only.
**Created:** 8 December 2026

The researcher asked for a job-folder that generates a single participant's data under the WSLS precision model, written for maximum readability, so that the generating process can be followed step by step. It has no fit, no grid and no parallel machinery.

## 1. Design (set in `main.R`)

- **Participants / trials:** 1 participant. 6 blocks of 25 trials. The previous reward is lagged within a block and trial 1 of each block is dropped, which leaves 144 stay trials.
- **Environment:** a luck machine with p(win) = .5. Reward is drawn on every trial regardless of the choice.
- **Population the participant is drawn from:**
  - b0 (log-odds of staying after a loss) ~ N(−1.09, 1.17)
  - b1 (what a win adds to those log-odds) ~ N(1.00, 1.20)
- **Transform:** P(stay) = plogis(b0 + b1 · reward_prev).
- **Seed:** `set.seed(1)`, the same as `one_point_example.R`, so every run produces the same participant.

## 2. Steps

1. `01_draw_true_parameters.R` draws b0 and b1, prints them with P(stay | loss) and P(stay | win), and saves `true_parameters.rds`.
2. `02_generate_environment.R` builds the block × trial grid, draws the rewards and adds reward_prev. It saves `environment.rds`.
3. `03_generate_choices.R` computes p_stay on each trial and draws stay. It saves `simulated_data.rds` and `output/03_simulated_data.csv`.
4. `04_plot_stay_by_reward.R` plots observed (filled circle) against true (open diamond) P(stay) after a loss and after a win, with n per point. It saves `output/04_stay_by_reward.pdf` and `.png`.

## 3. Artifacts

`true_parameters.rds`, `environment.rds`, `simulated_data.rds`

## 4. Findings

[Left empty until the researcher has run `main.R`.]
