# WSLS across scarcity levels: qval_and_decay_eval agents

**Study:** model simulation (no fit).
**Generative model:** `models/qval_and_decay_eval/` (the winning model, README 2026-11-17).
**Fitted model:** none.
**Created:** 16 December 2026

**Question:** do agents with the *same* parameters show the same win-stay/lose-shift effect when the
reward probability changes? Scarcity levels p(win) = 0.2, 0.5 (the current task design) and 0.8.

## 1. Design (set in `main.R`)

- **Agents:** 200, drawn once and reused at every scarcity level. Population of the
  `n200_betaper_sd2` recovery (`parameter_recoveries/qval_and_decay_eval_param_recovery/`):
  - alpha_rl  = plogis(N(0, 1.5))
  - beta_rl   = exp(N(1, 0.5))
  - alpha_per = plogis(N(0, 1.5))
  - beta_per  = N(0, 2)
- **Environment:** 3 arms, 150 trials. Every arm pays with probability p(win) on every trial (luck
  machine). Each scarcity level is a separate 150-trial run starting from Q = 0.5, E = 0.
- **Seeds:** none (not requested). A rerun draws new agents; within a run the agents are shared.
- **Measure:** per agent per level, WSLS = P(stay | previous win) - P(stay | previous loss).
  Stay = same card as the previous trial; trial 1 dropped. An agent with no wins (or no losses)
  at a level gets NA, counted in `n_na`.

## 2. Steps

1. `01_draw_true_parameters.R`: draws the 200 agents -> `true_population.rds`, `true_parameters.rds`.
2. `02_generate_environment.R`: one p(win) matrix per level -> `environment.rds`.
3. `03_simulate_choices.R`: each agent plays each level with `sim.block()` -> `simulated_data.rds`.
4. `04_compute_wsls.R`: P(stay|win), P(stay|lose), WSLS per agent per level -> `wsls_by_agent.rds`,
   `output/04_wsls_by_scarcity.csv` (mean, 95% CI of the mean, SD per level).
5. `05_plot_effect_by_scarcity.R`: per-agent WSLS at each level, joined by lines, with the level
   mean +- 95% CI (the figure the researcher chose).
6. `06_plot_stay_by_reward.R`: P(stay) after loss and after win, coloured by level.
7. `07_plot_effect_by_parameters.R`: WSLS against each true parameter, coloured by level (4 panels).

Figures 06 and 07 were the other two options offered in the interview; the researcher asked for them
on 16 December 2026 ("create all the other plots you offered me"). Figure 07 shows all four
parameters, not only alpha and beta, because the winning model has four.

## 3. Artifacts

`true_population.rds`, `true_parameters.rds`, `environment.rds`, `simulated_data.rds`,
`wsls_by_agent.rds`

## 4. Findings

Run of 16 December 2026 on the cloud container (R 4.x from Ubuntu, about 3 minutes, no seed). Run by Claude at
the researcher's request; the researcher has not yet reviewed these.

- Observed reward rates 0.196 / 0.500 / 0.798. No agent lacked wins or losses at any level (`n_na` = 0).
- Mean WSLS effect (95% CI of the mean), `output/04_wsls_by_scarcity.csv`:

| p(win) | P(stay given win) | P(stay given loss) | WSLS |
|---|---|---|---|
| 0.2 | 0.634 | 0.376 | 0.258 (0.231 to 0.286) |
| 0.5 | 0.596 | 0.370 | 0.226 (0.201 to 0.251) |
| 0.8 | 0.538 | 0.327 | 0.211 (0.187 to 0.235) |

- Within agent (paired, computed outside the pipeline): WSLS at 0.2 minus 0.8 = 0.048 (95% CI 0.031 to 0.064);
  0.2 minus 0.5 = 0.032 (0.017 to 0.047); 0.5 minus 0.8 = 0.015 (0.001 to 0.030). Agents' WSLS correlates
  r = 0.80 to 0.84 across levels.
- Reading: the same parameters give a slightly larger WSLS when rewards are scarce. The shift is small next to the
  spread between agents (SD about 0.18). Both P(stay) values fall as p(win) rises (figure 06), and P(stay | win)
  falls more. WSLS rises with alpha_rl and beta_rl at every level (figure 07 A, B). The scarcity gap is widest for
  negative beta_per (D).
