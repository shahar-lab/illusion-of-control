# Lab rules for this project

<!-- Lab rules version: 3.0.0 -->
**Lab rules: 3.0.0** · Shahar-Lab, Tel Aviv University · refresh with the `project-setup` skill.

This file is the project's constitution. It is in context on every request, so it holds the
rules that apply to all work here and nothing that applies to only one kind of job. The craft —
how to write a preprocessing step, a brms fit, a figure — lives in the
`shaharlab-behavioral-data-analysis` plugin's skills, which load when they are needed.

Everything above **This project** is Shahar-Lab's and arrives with the plugin. **This project** is
yours.

---

## 1. Terms

| Term | Meaning |
|---|---|
| researcher | the person prompting you |
| main-folder | one of the five directories at the project root |
| job | one unit of work |
| job-folder | the directory that one job writes into |
| collected-data | the data exactly as the testing machine produced it |
| raw-data | a tidied version: real columns only, correct classes, proper `NA` |
| processed-data | raw-data after exclusions and calculated columns — what analyses read |
| reserved value | one of the decisions in section 4, which the researcher makes |

## 2. The five main folders

A project has these five top-level folders and no others.

```text
project_root/
├── data/
│   ├── collected/
│   ├── raw/
│   └── processed/
├── preprocessing/
├── models/
├── analysis/
└── simulation/
```

Read and write permissions are the point of this section. Keeping them is what keeps a
project's provenance intact.

| Folder | Who may read it | Who may write to it |
|---|---|---|
| `data/collected/` | `preprocessing/` only | nobody — it stays exactly as it arrived |
| `data/raw/` | `preprocessing/` only | `preprocessing/` only |
| `data/processed/` | anyone | `preprocessing/` only |
| `preprocessing/` | anyone, for its `output/` reports | the preprocessing job |
| `models/` | `analysis/`, `simulation/` | the researcher, or an approved job |
| `analysis/` | anyone, for its `output/` | its own job-folder |
| `simulation/` | anyone, for its `output/` | its own job-folder |

- `analysis/` reads real data from `data/processed/`.
- `simulation/` generates its own data and reads nothing from `data/`.
- `models/` holds model definitions only — the fitting and the evaluation live in the job-folder
  that calls them.

## 3. The job-folder

Every job writes into exactly one job-folder, shaped like this:

```text
[job-folder]/
├── code/        short numbered R scripts, one step each
├── artifacts/   machine-readable intermediates (.rds, .csv) — the researcher never opens these
├── output/      human-facing results: figures, tables, reports, manuscript excerpts
├── main.R       the orchestrator: setup, paths, then one source() per step
└── summary.md   the notebook: what was decided, and later what was found
```

- A `code/` script carries a two-digit prefix giving its position in `main.R`. Every file it
  writes to `output/` takes that same prefix. Inserting a step renumbers what follows, in the
  same edit.
- `preprocessing/` is the only job-folder with subfolders in `output/`:
  `reports-collected/`, `reports-raw/`, `reports-processed/`.
- `models/` job-folders are the one exception to this shape — they hold only the two model files.

### How many job-folders is the work?

| The job-folder produces | How many |
|---|---|
| a fitted model object (`brm()`, `stan()`, any saved fit) | **one job-folder per fit** |
| plots, tables, descriptives, data checks | **one job-folder for the coherent set** |

One formula fitted to three subsets is three fits, so three job-folders. A folder of five plot
scripts is one job-folder. A job that counts more than one fit for itself stops and says so.

This count is an `analysis/` rule. A `simulation/` study holds as many fits as its design needs —
a recovery study with a hundred fits is one study in one job-folder.

## 4. The reserved set — the researcher's to decide

These are claims about the science. The researcher sets each one, and each one reaches a
manuscript. Code is written with these values only once the researcher has stated them.

- **formula** and random-effects structure
- **family**
- **priors** — family and parameters
- **sampling** — chains, iterations, warmup
- **exclusion criteria and cutoffs**
- **plot type**, and the researcher-chosen values on that figure
- **threshold** — any number deciding what counts as a case, a group, or an effect
- **recovery criterion** — the correlation, bias or precision a recovery study is judged by

A job whose specification is silent on one of these stops and asks for it, in the researcher's
terms. **This rule holds in every session, with or without the `malka` skill.**

Everything else — how a script is split, what an object is called, panel order — is the agent's
to decide, marked in the file with an `ASSUMED[...]` comment where the specification left it open.

## 5. How a job runs here

Two questions decide how a request is handled. Does it change a value in section 4? Does
it create a new job-folder?

| Level | The request… | What to do |
|---|---|---|
| **Direct** | changes no reserved value and creates no job-folder | Do it. Load the craft skills you need. |
| **Confirm** | changes a reserved value inside a job-folder that exists | State the change and what it makes stale, in one or two sentences. Wait for yes. Then edit the code and `summary.md` together. |
| **Build** | creates a job-folder, or sets up a project | Load the `malka` skill and follow it. |

**Direct** covers answering a question, explaining code or output, reading a result, fixing an
error the researcher brought back from R, renaming or splitting a script, a cosmetic change to a
figure, and any change **outside section 4** that the researcher has already specified exactly.
This is most of the work in a project that is set up. A value in section 4 is never Direct, however
exactly it was specified: "use a 250 ms cutoff" is a cutoff, so it is Confirm.

A request to write where the section 2 table allows no writing — `data/collected/` above all — is
refused at any level, naming the rule. Sections 1–4 bound every level; the levels decide only how
much checking the work needs.

**Confirm** covers a new cutoff, a changed formula, a different prior, a new covariate, a new
figure of an existing fit. The approval is one sentence and one yes, in the conversation.

**Build** covers a new preprocessing pipeline, a new regression, a new recovery study, a new
project, a cloned job-folder, and any request where the researcher asks for the interview.

When the `malka` skill is not available, say that the Shahar-Lab plugin is not installed on this
machine and stop before writing a new job-folder. Sections 1–4 still govern every session.

### Changing a job-folder that already exists

1. Read its `summary.md` first. It states the formula, cutoffs and settings the code implements.
2. When a reserved value changes, update `summary.md` in the same change, with one dated line
   saying what changed and why.
3. Name what the change makes stale. A new cutoff in `preprocessing/` rewrites `data/processed/`,
   so every `analysis/` folder reading it needs rerunning. Name those folders.

## 6. Writing R here

Code in this project is read by students who need to verify it. That is what these rules are for.

- **One step per script, 50–80 lines.** A longer step is two steps with two names. This is the
  single most important rule in this file: a script nobody reads is a result nobody checked.
- Each script reads its inputs from `artifacts_dir` at the top and saves its product at the
  bottom, so it runs on its own in a fresh session. Open it with one line naming both ends:
  `# reads: artifacts/df_trials.rds · writes: artifacts/df_stay.rds`
- `rm(list = ls())`, every `library()` call, and every path variable live in `main.R` only.
  Sourced scripts inherit them and define none of their own.
- Headers: `#### MAIN HEADER ####` and `# smaller subtitle`. `main.R` uses `#### SETUP ####`
  then `#### EXECUTE PIPELINE ####`.
- `project_root <- here::here()`. Build every path with `file.path()` from it.
- Base pipe `|>`. Call functions directly after `library()`; reach for `pkg::fun()` to resolve a
  real name conflict.
- Hold every cutoff in a named variable set once in `main.R`, and use that variable both in the
  filter and in the text that reports it.
- Prefer explicit intermediate objects over nested expressions. Write a `function()` when the
  researcher asked for one, or when the same block would otherwise repeat.
- Follow the style of the R already in this project before introducing a new pattern. Align
  `<-` and `=` within a related block where it helps, and use the fewest headers that make a
  script easy to navigate.
- Comment where the code is not readable from its names. Leave the rest to the names.
- Reach for these where the task calls for them: `set.seed()` where the researcher asked for
  reproducible random output, `tryCatch()` where there is a clear reason to recover from an
  expected error, `stop()` where the error prevents an incorrect result, and `apply`, `vapply`
  and their like where a vectorised expression or an explicit loop genuinely will not serve.
- Calling an external tool: pass absolute paths and escape any that may contain spaces —
  `system2("python", args = c(script_path, shQuote(data_path), shQuote(output_dir)))`.

**Preferred libraries:** `tidyverse`, `ggplot2`, `ggdist`, `brms`, `cmdstanr`, `posterior`,
`bayesplot`, `patchwork`, `here`, `knitr`.

**Lab variable names:** `df` for the main data frame; `reward`, `reward_oneback`, `choice`,
`stay_ch` where they apply.

## 7. Running the code

The agent writes code and leaves the running to the researcher, who runs `main.R` and brings back
the output. This is deliberate: it is the point at which a person looks at the result.

---

## This project

<!-- Everything above is Shahar-Lab's and is replaced when the Shahar-Lab rules are refreshed.
     Everything below is yours and is never touched. -->

**Study:** "Illusion of control" / uncontrollable-learning task. Hierarchical Bayesian reinforcement-learning
models (R + Stan via cmdstanr), parameter recoveries for them, and fits and plots on pilot data.
There is no build, lint or test suite: the tests are parameter recoveries.

**Task:** Participants repeatedly choose among 3 arms (cards) and receive binary rewards.

**Key variables:** `choice`, `reward`; model parameters such as `alpha` (via `inv_logit`) and `beta` (via `exp`).
Recovery populations use `mu ~ N(0, 3)`, `sigma ~ half-N(0, 3)`, `raw ~ N(0, 1)`, matching sibling models.

**Anything unusual about this project's data:**
- `data/` holds gitignored raw PsychoPy CSVs (`ioc-all_<prolific_id>_SESSION_*.csv`). The current pilot is
  `data/ioc-all-fixed-pilot/{task,wm}`. There is no `data/collected|raw|processed/` split yet.

### Folder names that differ from the lab layout

This project predates lab rules 3.0.0 and keeps its own folder names. Do not rename them without being asked.

| Lab rules say | This project has | Notes |
|---|---|---|
| `simulation/` | `parameter_recoveries/<model>[_<env>]_param_recovery/` | recovery studies, one folder per model and environment |
| `simulation/` | `simulations/` | older exploratory model simulations, with `figs/` |
| `analysis/` | `analysis/` | empirical analyses of pilot data, one subfolder per question |
| `models/` | `models/<model_name>/` | holds `<model_name>.stan` and `<model_name>.R`; compiled binaries sit beside the `.stan` and are gitignored |
| (none) | `functions/`, `stan_modeling/` | legacy `my_starter.R` / `set_workingmodel()` workflow; new work uses `models/` + `parameter_recoveries/` |
| (none) | `archive/` | retired code, do not extend |

- **One model, one folder.** `<model_name>.R` defines `sim.block(subject, parameters, cfg)`, the trial-by-trial
  simulator, and it must implement the same choice and update rule as the Stan model.
- Model names describe the mechanism (`classic_qval`, `qval_and_decay_eval`, ...). Use `classic_qval`,
  never `ab`, for the alpha/beta Q-learning model.
- Exception to the rule that `main.R` holds every path: scripts in `analysis/param_estimation/` use paths
  relative to their own folder (`../../data/...`) and `rstan`, so run them with that folder as the working directory.

### Parameter recoveries

- `main.R` loads all libraries, sets the run settings (`run_name`, `Nsubjects`, iterations, seeds), the
  environment and the generating population, then sources the model's `.R` and `code/NN_*.R` in order.
- Outputs are split per run: `artifacts/<run_name>/` (`df.rds`, `fit.rds`, summaries) and
  `output/<run_name>/` (figures, report). Run names: `sanity_n20`, `n35`, `n200`.
- Sibling folders for the same model (e.g. `classic_qval_randomwalk` and `classic_qval_p50`) differ only in
  `main.R`'s environment block and `01_generate_data.R`'s reward schedule. Keep everything else identical.
- Sanity run first (10–50 subjects, 100–500 iterations), then the full run (4 chains, 2000 warmup).
- Convergence targets: 0 divergences, group-level Rhat ≤ 1.01, ESS_bulk ≥ 400.
- Never save per-trial `log_lik` in recovery models (out-of-memory).
- A `fit.rds` near GitHub's 100 MB limit is gitignored.
- Seeds: the classic_qval recoveries keep `set.seed()` because the researcher asked for them.

### Running things

- Run R from the repo root (`project.Rproj`); paths resolve with `here::here()`:
  `Rscript parameter_recoveries/<model>_param_recovery/main.R`.
- Section 7 stands: the researcher runs `main.R` and brings back the output. When the researcher asks you to
  run a long recovery (30 min to 2.5+ h), run it in the background, e.g. `nohup Rscript ... > log 2>&1 &`,
  and wait for completion rather than polling.
- Compile-check an edited `.stan` file before a full run:
  `<cmdstan_path>/bin/stanc --o=<tmp>.hpp models/<model>/<model>.stan`.

### Local Windows environment (the researcher's laptop)

- R 4.6.1 at `C:\Program Files\R\R-4.6.1` (not on PATH; call `Rscript.exe` by full path). Rtools 4.5 at `C:\rtools45`.
- Packages in `C:\Users\alonk\R\win-library\4.6` via the user env var `R_LIBS_USER` (the Claude desktop app
  redirects AppData writes into its sandbox, so the default `%LOCALAPPDATA%\R` library is invisible to RStudio).
- cmdstanr 0.9.0, CmdStan 2.40.0 at `C:\Users\alonk\.cmdstan\cmdstan-2.40.0`. Spaces in the repo path are fine.
- Smart App Control is off and Defender has a folder exclusion for `models/`; both are needed for compiled
  model `.exe` files to run (Defender flags them as a false-positive trojan).
- Two runs of the same model cannot start at the same instant: cmdstanr locks the model `.exe` (system error 32).
  Start the second once the first is sampling.
- Screen-off triggers Modern Standby, which pauses fits; keep screen and sleep at Never during long runs.
- `Rscript -e` with `|` breaks under cmd; put code in a script file.

### Style notes

- The researcher works in plan mode: show the plan for each step and wait for approval.
