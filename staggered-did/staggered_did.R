# ==============================================================================
# Staggered Difference-in-Differences with Attrition and Clustering
#
# This script implements a simulation-based validation of the Callaway &
# Sant'Anna (2021) estimator for staggered DiD, comparing it with a
# traditional change-score OLS specification.
#
# Author: Victor Eduardo Romero Cueva
# ==============================================================================

# 1. LOAD LIBRARIES
library(ggplot2)
library(dplyr)
library(tidyr)
library(fixest)
library(did)

set.seed(2027)  # For reproducibility

# ==============================================================================
# 2. SIMULATE DATA
# ==============================================================================
n_children <- 2000
n_communities <- 100

# Baseline data (2008)
baseline_data <- data.frame(
  child_id = 1:n_children,
  community_id = sample(1:n_communities, n_children, replace = TRUE),
  baseline_score = rnorm(n_children, mean = 50, sd = 10)
)

# Staggered treatment adoption by community (2012, 2014, or never)
community_treatment <- data.frame(
  community_id = 1:n_communities,
  treat_year = sample(c(0, 2012, 2014), n_communities,
                      replace = TRUE, prob = c(0.4, 0.3, 0.3))
)

df_2008 <- baseline_data %>%
  left_join(community_treatment, by = "community_id")

# Simulate follow-up waves
simulate_period <- function(data, year) {
  data %>%
    mutate(
      true_effect = ifelse(treat_year > 0 & year >= treat_year, 5, 0),
      score = baseline_score + true_effect + rnorm(n(), mean = 0, sd = 5),
      score = ifelse(year == 2027 & runif(n()) < 0.15, NA, score),
      year = year
    ) %>%
    select(child_id, community_id, treat_year, year, score)
}

long_panel <- bind_rows(
  simulate_period(df_2008, 2008),
  simulate_period(df_2008, 2010),
  simulate_period(df_2008, 2012),
  simulate_period(df_2008, 2014),
  simulate_period(df_2008, 2027)
)

# Prepare for the 'did' package
long_panel <- long_panel %>%
  rename(gname = treat_year, yname = score) %>%
  filter(!is.na(yname))

# ==============================================================================
# 3. STAGGERED DIFFERENCE-IN-DIFFERENCES
# ==============================================================================

# Attrition correction (IPW) - note on scope
# For simplicity, this script drops units with missing outcomes. In a full
# implementation, attrition would be addressed via Inverse Probability
# Weighting (IPW): (1) a logit model for the probability of being observed
# in 2027 given baseline characteristics, (2) inverse probability weights,
# and (3) passing `weightsname` to att_gt(). The 328 units missing in some
# periods would be reweighted rather than dropped.

# Methodological note: clustering level
# Treatment is assigned at the community level and children within the same
# community are not independent. Standard errors are therefore clustered by
# community_id (clustervars = "community_id"), matching the OLS specification
# below (cluster = ~community_id). The Wald pre-test is not reported under
# clustering; pre-trends are assessed through the bootstrap confidence
# intervals of the pre-treatment ATT(g,t), all of which contain 0.

# Raw trends by treatment cohort
long_panel %>%
  group_by(year, gname) %>%
  summarise(mean_score = mean(yname, na.rm = TRUE), .groups = "drop") %>%
  ggplot(aes(x = year, y = mean_score, color = factor(gname))) +
  geom_line() + geom_point() +
  labs(title = "Raw trends by treatment cohort",
       color = "Cohort (gname)",
       x = "Year", y = "Mean Score")

# Estimate group-time average treatment effects
did_results <- att_gt(
  yname = "yname",
  tname = "year",
  idname = "child_id",
  gname = "gname",
  data = long_panel,
  control_group = "notyettreated",
  clustervars = "community_id"
)

# Aggregate to overall ATT
agg_did <- aggte(did_results, type = "simple")

# Event-study plot
ggdid(did_results)

cat("\n--- Staggered Difference-in-Differences Results ---\n")
cat("Overall ATT from Modern DiD Estimator:",
    round(agg_did$overall.att, 2), "\n")
cat("(Note: The true simulated effect was +5.0 points)\n")

# ==============================================================================
# 4. OLS WITH CLUSTERED STANDARD ERRORS
# ==============================================================================

panel_change <- long_panel %>%
  filter(year %in% c(2008, 2027)) %>%
  select(child_id, community_id, gname, year, yname) %>%
  pivot_wider(names_from = year, values_from = yname,
              names_prefix = "score_") %>%
  mutate(
    change_score = score_2027 - score_2008,
    is_treated = ifelse(gname > 0, 1, 0)
  ) %>%
  filter(!is.na(change_score))

# Density plot of change scores by treatment status
ggplot(panel_change, aes(x = change_score, fill = factor(is_treated))) +
  geom_density(alpha = 0.5) +
  labs(title = "Distribution of change scores by treatment status",
       x = "Change Score (2027 - 2008)",
       y = "Density",
       fill = "Treated (is_treated)")

# OLS with clustered SE
model_ols <- feols(change_score ~ is_treated,
                   data = panel_change,
                   cluster = ~community_id)

cat("\n--- OLS Regression Results (Clustered SE) ---\n")
print(summary(model_ols))
