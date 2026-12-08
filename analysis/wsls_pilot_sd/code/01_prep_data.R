# reads: data/ioc-all-fixed-pilot/task/*.csv · writes: artifacts/counts.rds

#### LOAD DATA ####

files <- list.files(data_path, pattern = "^ioc-all_[a-f0-9]{24}_SESSION.*[.]csv$", full.names = TRUE)

raw <- lapply(files, \(f) read_csv(f, show_col_types = FALSE, col_types = cols(.default = col_character())) |>
  mutate(participant = regmatches(f, regexpr("[a-f0-9]{24}", f)))) |>
  bind_rows()

#### STAY AFTER WIN / LOSS ####

trials <- raw |>
  filter(task == "gambling_choice", block_number != "training") |>
  mutate(trial_number = as.numeric(trial_number), reward = as.numeric(reward), valid = tolower(is_choice_valid) == "true") |>
  arrange(participant, block_number, trial_number) |>
  mutate(stay = as.integer(choice_key == lag(choice_key)), reward_prev = lag(reward), valid_prev = lag(valid),
         .by = c(participant, block_number)) |>
  filter(valid, valid_prev, !is.na(stay))

counts <- trials |> summarise(stays = sum(stay), n = n(), .by = c(participant, reward_prev))

cat("participants:", n_distinct(counts$participant), "| stay observations per participant:",
    round(nrow(trials) / n_distinct(counts$participant)), "\n")

saveRDS(counts, file.path(artifacts_dir, "counts.rds"))
