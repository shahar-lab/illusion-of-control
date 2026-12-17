# reads: artifacts/wsls_by_agent.rds · writes: artifacts/scarcity_effect.rds, output/08_scarcity_effect.csv

#### DEVIATION FROM THE AGENT'S OWN BASELINE ####

wsls_by_agent <- read_rds(file.path(artifacts_dir, "wsls_by_agent.rds"))

measure_cols <- names(measure_labels)

# Long format: one row per agent x condition x measure
df_long <- wsls_by_agent |>
  select(condition, subject, all_of(measure_cols)) |>
  pivot_longer(all_of(measure_cols), names_to = "measure", values_to = "value")
# df_long: 12000 x 4 (4 conditions x 1000 agents x 3 measures)

df_baseline <- df_long |>
  filter(condition == baseline_condition) |>
  select(subject, measure, baseline = value)
# df_baseline: 3000 x 3 (1000 agents x 3 measures)

# deviation = value in a condition minus the same agent's value at p(win) = 0.5
scarcity_effect <- df_long |>
  filter(condition != baseline_condition) |>
  left_join(df_baseline, by = c("subject", "measure")) |>
  mutate(deviation  = value - baseline,
         comparison = factor(comparison_labels[condition], levels = comparison_labels),
         measure    = factor(measure_labels[measure], levels = measure_labels)) |>
  left_join(read_rds(file.path(artifacts_dir, "true_parameters.rds")), by = "subject")
# scarcity_effect: 9000 x 12 (3 comparisons x 1000 agents x 3 measures; deviation NA where a side is NA)

#### SUMMARY PER COMPARISON AND MEASURE ####

scarcity_summary <- scarcity_effect |>
  filter(!is.na(deviation)) |>
  group_by(comparison, measure) |>
  summarise(n_agents         = n(),
            mean_deviation   = mean(deviation),
            ci_lower         = mean_deviation - qt(0.975, n_agents - 1) * sd(deviation) / sqrt(n_agents),
            ci_upper         = mean_deviation + qt(0.975, n_agents - 1) * sd(deviation) / sqrt(n_agents),
            sd_deviation     = sd(deviation),
            share_above_zero = mean(deviation > 0),
            .groups          = "drop")
# scarcity_summary: 9 x 8 (3 comparisons x 3 measures)

write_rds(scarcity_effect,  file.path(artifacts_dir, "scarcity_effect.rds"))
write_csv(scarcity_summary, file.path(output_dir, "08_scarcity_effect.csv"))

print(scarcity_summary, width = Inf)
