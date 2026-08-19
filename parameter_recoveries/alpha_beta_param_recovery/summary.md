# Parameter Recovery: alpha_beta

## Goal

Validate that the hierarchical Rescorla-Wagner model with learning rate (α) and inverse temperature (β) can recover its own parameters when fit to simulated data. This ensures the model's parameters are identifiable and that the Stan fitting pipeline produces valid posteriors.

## Model

**alpha_beta**: A two-parameter reinforcement learning model with no perseveration component.

- **α (learning rate)**: Controls how quickly Q-values are updated based on prediction errors. Bounded [0, 1] via `inv_logit` transform.
- **β (inverse temperature)**: Controls the softmax inverse temperature parameter governing choice stochasticity. Bounded > 0 via `exp` transform (log-normal).

The model uses standard Rescorla-Wagner value updating:
```
Q[chosen_card] ← Q[chosen_card] + α × (reward − Q[chosen_card])
```

Choices are made via softmax with inverse temperature β:
```
P(choice | Q-values) ∝ exp(β × Q[choice])
```

This is a simplified variant of the classic_qval_and_eval_param_recovery model, dropping the perseveration and per-arm learning parameters for a minimal validation case.

## Simulation Setup

- **N = 35 subjects** (matching project sample size from git history)
- **Ntrials = 200** per subject
- **Narms = 4** (four-card bandit)
- **Nblocks = 1** (single block to simplify)
- **Reward schedule**: Flat 0.5 win probability on all arms (unbiased bandit)

**Population distributions**:
- α: inv_logit-normal(μ = 0, σ = 0.75) → median ≈ 0.5
- β: log-normal(μ = −0.25, σ = 0.75) → median ≈ 0.78

## Pipeline (via main.R)

1. **generate_data.R**: Sample individual parameters from population distributions, simulate 35 subjects × 200 trials each using the model's `sim.block()` function.
2. **plot_param_distributions.R**: Sanity-check the simulated parameter distributions before fitting.
3. **fit_stan.R**: Fit the Stan model to simulated data (4 chains, 2000 warmup + 3000 sampling iterations).
4. **diagnostics.R**: Assess convergence (Rhat, ESS, divergences) and save Diagnostics.pdf.
5. **plot_recovery.R**: Scatter plots of true vs. recovered parameters (one panel per parameter).
6. **plot_population_posteriors.R**: Posterior distributions of population-level parameters overlaid with true generating values.
7. **summary_table.R**: Pearson r table for each parameter.

## Outputs

- **artifacts/**
  - `cfg.rds`: Simulation config (Nsubjects, Narms, etc.)
  - `df.rds`: Full simulated behavioral dataset
  - `population_params.csv`: True generating population means/SDs
  - `individual_params.csv`: True individual-level parameters
  - `recovered_medians.csv`: Posterior medians from Stan fit
  - `population_posteriors.rds`: Population-level posterior draws
  - `recovery_summary.csv`: Pearson r per parameter
  - `fit.rds`: Full Stan fit object (regenerates locally via main.R)

- **output/**
  - `param_distributions.png/pdf`: Sanity-check plots of simulated parameters
  - `param_recovery.png/pdf`: True vs. recovered scatter + Pearson r
  - `population_posteriors.png/pdf`: Population posteriors vs. true values
  - `Diagnostics.pdf`: Trace, rank, pairs plots + ESS/Rhat histograms

## Results

### Full run: 35 subjects, 200 trials, 2000+3000 iterations

*(To be filled in after running `Rscript main.R` in an R environment with cmdstanr installed.)*

**Expected** (based on other 2-parameter models in this lab):
- Runtime: ~30–45 minutes on 4 parallel chains
- Divergences: 0
- Rhat ≤ 1.01 on all group-level parameters
- ESS_bulk ≥ 400 on all group-level parameters
- Pearson r ≥ 0.90 on both α and β

If results deviate from these targets, check `Diagnostics.pdf`'s pairs plot for pathological posterior geometry and consider whether the generating population SDs need widening.

---

## How to Run

```bash
cd parameter_recoveries/alpha_beta_param_recovery
Rscript main.R
```

The script sources all pipeline stages in order, prints convergence diagnostics to console, and saves all artifacts and outputs to `artifacts/` and `output/` respectively.
