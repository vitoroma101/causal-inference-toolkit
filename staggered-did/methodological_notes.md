
# Staggered DiD: Methodological Notes

**Script:** `staggered_did.R`  
**Requirements:** R >= 4.1

## Requirements (R)

```r
install.packages(c("dplyr", "tidyr", "fixest", "did", "ggplot2"))
```

## What it does

- Simulates a panel of 2,000 children nested in 100 communities, covering the period 2008–2027.
- Implements staggered treatment adoption: communities enter treatment in 2012, 2014, or remain untreated throughout the study period.
- Introduces attrition by dropping 15% of the sample in 2027.
- Estimates the Average Treatment Effect on the Treated (ATT) using `did::att_gt()` (Callaway & Sant'Anna, 2021), clustering standard errors at the community level (`clustervars = "community_id"`).
- Compares the staggered DiD estimate against a change-score OLS specification with clustered standard errors using `fixest::feols()`.
- Produces three diagnostic plots:
  1. Raw outcome trends by treatment cohort.
  2. Event-study estimates using `ggdid()`.
  3. Density distributions of change scores by treatment status.

## Key results

| Metric | Estimated value |
|---|---:|
| True simulated treatment effect | +5.00 points |
| Staggered DiD ATT | ~5.32 points |
| Change-score OLS coefficient | ~5.44 points |

## Methodological choices

- **Clustering:** Treatment is assigned at the community level. Since children within the same community may share unobserved characteristics and are therefore not statistically independent, standard errors are clustered by `community_id` in both the DiD and OLS specifications.

- **Pre-trends:** The Wald pre-treatment test is not reported under the chosen clustering specification. Instead, pre-treatment group-time ATT(g,t) estimates are examined through their bootstrap confidence intervals. All pre-treatment confidence intervals contain zero, providing no evidence of statistically significant differences in pre-treatment trends. This should not be interpreted as proof that the parallel trends assumption holds.

- **Attrition:** For simplicity, units with missing outcomes are excluded from the estimation sample. In a full empirical application, attrition should be investigated as a potential source of selection bias. Inverse Probability Weighting (IPW) is a possible adjustment, as discussed in the script comments.
```
