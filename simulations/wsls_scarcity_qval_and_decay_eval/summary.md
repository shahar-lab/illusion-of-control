# WSLS across scarcity levels: qval_and_decay_eval agents

**Study:** model simulation (no fit).
**Generative model:** `models/qval_and_decay_eval/` (the winning model, README 2026-11-17).
**Fitted model:** none.
**Created:** 16 December 2026

**Question:** do agents with the *same* parameters show the same win-stay/lose-shift effect when the
reward probability changes? Scarcity levels p(win) = 0.2, 0.5 (the current task design) and 0.8.

## 1. Design (set in `main.R`)

- **Agents:** 1000 (200 until 17 Dec 2026), drawn once and reused at every scarcity level. Population of the
  `n200_betaper_sd2` recovery (`parameter_recoveries/qval_and_decay_eval_param_recovery/`):
  - alpha_rl  = plogis(N(0, 1.5))
  - beta_rl   = exp(N(1, 0.5))
  - alpha_per = plogis(N(0, 1.5))
  - beta_per  = N(0, 2)
- **Environment:** 3 arms, 150 trials. Every arm pays with probability p(win) on every trial (luck
  machine). Each scarcity level is a separate 150-trial run starting from Q = 0.5, E = 0.
- **Null condition (`0.5_repeat`):** the same agents play p(win) = 0.5 a second, independent time.
  Its deviation from the first 0.5 run shows how much an agent's measures move by chance alone.
  Figures 05-07 leave it out; figures 09-11 show it in grey.
- **Seeds:** none (not requested). A rerun draws new agents; within a run the agents are shared.
- **Measure:** per agent per level, WSLS = P(stay | previous win) - P(stay | previous loss).
  Stay = same card as the previous trial; trial 1 dropped. An agent with no wins (or no losses)
  at a level gets NA, counted in `n_na`.
- **Scarcity effect (deviation):** per agent, the value at p(win) minus the same agent's value at 0.5,
  for WSLS, P(stay | win) and P(stay | lose); for 0.2, 0.8 and the null repeat.

## 2. Steps

1. `01_draw_true_parameters.R`: draws the 1000 agents -> `true_population.rds`, `true_parameters.rds`.
2. `02_generate_environment.R`: one p(win) matrix per condition, plus the null repeat -> `environment.rds`.
3. `03_simulate_choices.R`: each agent plays each level with `sim.block()` -> `simulated_data.rds`.
4. `04_compute_wsls.R`: P(stay|win), P(stay|lose), WSLS per agent per level -> `wsls_by_agent.rds`,
   `output/04_wsls_by_scarcity.csv` (mean, 95% CI of the mean, SD per level).
5. `05_plot_effect_by_scarcity.R`: per-agent WSLS at each level, joined by lines, with the level
   mean +- 95% CI (the figure the researcher chose).
6. `06_plot_stay_by_reward.R`: P(stay) after loss and after win, coloured by level.
7. `07_plot_effect_by_parameters.R`: WSLS against each true parameter, coloured by level (4 panels).
8. `08_compute_scarcity_effect.R`: deviations from the agent's own 0.5 -> `scarcity_effect.rds`,
   `output/08_scarcity_effect.csv` (mean, 95% CI of the mean, SD, share of agents above zero).
9. `09_plot_deviation_dots.R`: dot histogram of every agent's deviation, one panel per measure, one
   row per comparison, mean +- 95% CI under each row.
10. `10_plot_deviation_mean.R`: mean deviation +- 95% CI at 0.2, 0.5 (the null repeat) and 0.8, one
    line per measure.
11. `11_plot_deviation_by_parameters.R`: deviation against each true parameter (rows: measures,
    columns: parameters; beta_rl on its log scale), coloured by comparison, loess curves.

Figures 06 and 07 were the other two options offered in the interview; the researcher asked for them
on 16 December 2026 ("create all the other plots you offered me"). Figure 07 shows all four
parameters, not only alpha and beta, because the winning model has four.

## 3. Artifacts

`true_population.rds`, `true_parameters.rds`, `environment.rds`, `simulated_data.rds`,
`wsls_by_agent.rds`, `scarcity_effect.rds`

`ggdist` (figure 09) is not in Ubuntu's R packages; on the cloud container it was built from its
GitHub source, v3.3.1. On the laptop install it from CRAN.

## Changes

- 2026-12-17: Nsubjects 200 -> 1000, at the researcher's request, for less noise in the condition
  means. Added the null repeat at 0.5 and steps 08-11 (the scarcity effect as each agent's deviation
  from their own 0.5), chosen by the researcher: dot histogram, mean +- CI, and deviation vs
  parameters, on WSLS and both stay sides. All outputs and the Findings were regenerated.

## 4. Findings

[Being rewritten from the 1000-agent run.]
