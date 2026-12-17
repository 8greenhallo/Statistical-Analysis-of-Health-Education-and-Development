################################################################################
# Assignment - Statistical Analysis of Health, Education, and Development
# Cluster 2: Underdeveloped Countries (n = 31, Year = 2022)
# --------------------------------------------------------------
# This script performs all analyses required by the assignment:
#  Q1: Descriptive Statistics & Visualization
#  Q2: Confidence Intervals (95% & 99%)
#  Q3: Hypothesis Testing for Life Expectancy (z-test)
################################################################################

# ==============================================================================
# SETUP ENVIRONMENT
# ==============================================================================

# Clear environment
rm(list = ls())

# Load required libraries
library(tidyverse)
library(ggplot2)
library(scales)
library(gridExtra)
library(writexl)

# ==============================================================================
# LOAD DATA
# ==============================================================================

# Sets working directory to the currently open script in RStudio.
setwd(dirname(rstudioapi::getActiveDocumentContext()$path))
getwd()

# Check & print RData file
if (file.exists("Underdeveloped_Countries_C2.RData")) {
  load("Underdeveloped_Countries_C2.RData")
} else {
  message("Invalid dataset's path\n")
  break
}

# Display structure of the data
str(data)
head(data)

# Check for the actual variable names in the database
names(data)

# Identify and assign the main dataframe from the RData
objects <- ls()
dfs <- names(mget(objects))[sapply(mget(objects), is.data.frame)]
if(length(dfs) > 1) {
  message("Multiple dataframes found: ", paste(dfs, collapse=", "))
}
df <- get(dfs[1])  # Use the first dataframe found

# Preview data
cat("Dataset preview:\n")
print(head(df))
cat("\nSummary of variables:\n")
print(summary(df))

# Rename columns to be sure for later use
colnames(df) <- c("Country", "Year", "GDP.per.cap", "Gov.Health.Exp", 
                  "Gov.Edu.Exp", "Life.Exp")[1:ncol(df)]
cat("Renamed columns to be sure for later use\n")

# Remove unnecessary column
#df$Year <- NULL
#df$Country <- NULL

#print(head(df))

# ==============================================================================
# QUESTION 1: UNDERSTANDING THE DATA
# ==============================================================================

cat("\n--- QUESTION 1: UNDERSTANDING THE DATA ---\n")

cat("\n Descriptive Statistics \n")
# Calculate descriptive statistics for all key variables
summary_table <- df %>%
  summarise(
    # GDP per capita
    GDP_Mean = mean(GDP.per.cap, na.rm = TRUE),
    GDP_Median = median(GDP.per.cap, na.rm = TRUE),
    GDP_SD = sd(GDP.per.cap, na.rm = TRUE),
    
    # Government Health Expenditure
    HealthExp_Mean = mean(Gov.Health.Exp, na.rm = TRUE),
    HealthExp_Median = median(Gov.Health.Exp, na.rm = TRUE),
    HealthExp_SD = sd(Gov.Health.Exp, na.rm = TRUE),
    
    # Government Education Expenditure
    EduExp_Mean = mean(Gov.Edu.Exp, na.rm = TRUE),
    EduExp_Median = median(Gov.Edu.Exp, na.rm = TRUE),
    EduExp_SD = sd(Gov.Edu.Exp, na.rm = TRUE),
    
    # Life Expectancy
    LifeExp_Mean = mean(Life.Exp, na.rm = TRUE),
    LifeExp_Median = median(Life.Exp, na.rm = TRUE),
    LifeExp_SD = sd(Life.Exp, na.rm = TRUE)
  )
  
summary_table <- data.frame(
  Variable = c("GDP per capita (US$)", 
               "Health Expenditure (% GDP)", 
               "Education Expenditure (% GDP)", 
               "Life Expectancy (years)"),
  Mean = c(summary_table$GDP_Mean, 
           summary_table$HealthExp_Mean, 
           summary_table$EduExp_Mean, 
           summary_table$LifeExp_Mean),
  Median = c(summary_table$GDP_Median, 
             summary_table$HealthExp_Median, 
             summary_table$EduExp_Median, 
             summary_table$LifeExp_Median),
  SD = c(summary_table$GDP_SD, 
         summary_table$HealthExp_SD, 
         summary_table$EduExp_SD, 
         summary_table$LifeExp_SD)
)

print(summary_table)

cat("\n Data Visualization: \n")

# Graph 1: Histogram of GDP per capita
histogram_gdp <- ggplot(df, aes(x = GDP.per.cap)) +
  geom_histogram(fill = "#2E86AB", color = "white", bins = 10, alpha = 0.8) +
  labs(
    title = "Distribution of GDP per Capita in Underdeveloped Countries (2022)",
    x = "GDP per Capita (constant 2015 US$)",
    y = "Frequency"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
    axis.title = element_text(size = 10),
    panel.grid.minor = element_blank()
  ) +
  scale_x_continuous(labels = comma)

# Display & save histogram
print(histogram_gdp)
ggsave("q1_histogram_gdp.pdf")

# Graph 2: Scatterplot of Gov.Health.Exp vs Life.Exp
scatter_health_life <- ggplot(df, aes(x = Gov.Health.Exp, y = Life.Exp)) +
  geom_point(color = "#A23B72", size = 3, alpha = 0.7) +
  geom_smooth(method = "lm", se = TRUE, color = "#F18F01", 
              fill = "#F18F01", alpha = 0.2) +
  labs(
    title = "Relationship Between Health Expenditure and Life Expectancy",
    subtitle = "Underdeveloped Countries (2022)",
    x = "Government Health Expenditure (% of GDP)",
    y = "Life Expectancy (years)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
    plot.subtitle = element_text(size = 10, hjust = 0.5, color = "gray40"),
    axis.title = element_text(size = 10),
    panel.grid.minor = element_blank()
  )

# Display scatterplot
print(scatter_health_life)
ggsave("q1_scatter_health_life.pdf")

# ==============================================================================
# QUESTION 2: CONFIDENCE INTERVAL ANALYSIS
# ==============================================================================

cat("\n--- QUESTION 2: CONFIDENCE INTERVAL ANALYSIS ---\n")

cat("\nConstructing Confidence Intervals:\n")

# Function to calculate confidence intervals
calculate_ci <- function(x, conf_level = 0.95) {
  n <- length(na.omit(x))
  mean_x <- mean(x, na.rm = TRUE)
  sd_x <- sd(x, na.rm = TRUE)
  se_x <- sd_x / sqrt(n)
  
  # t-critical value
  t_crit <- qt((1 + conf_level) / 2, df = n - 1)
  
  # Margin of error
  margin <- t_crit * se_x
  
  # CI bounds
  lower <- mean_x - margin
  upper <- mean_x + margin
  
  return(data.frame(
    Mean = mean_x,
    SE = se_x,
    Lower = lower,
    Upper = upper,
    CI_Width = upper - lower
  ))
}

# Calculate 95% Confidence Intervals
ci_95_gdp <- calculate_ci(df$GDP.per.cap, 0.95)
ci_95_health <- calculate_ci(df$Gov.Health.Exp, 0.95)
ci_95_edu <- calculate_ci(df$Gov.Edu.Exp, 0.95)
ci_95_life <- calculate_ci(df$Life.Exp, 0.95)

# Calculate 99% Confidence Intervals
ci_99_gdp <- calculate_ci(df$GDP.per.cap, 0.99)
ci_99_health <- calculate_ci(df$Gov.Health.Exp, 0.99)
ci_99_edu <- calculate_ci(df$Gov.Edu.Exp, 0.99)
ci_99_life <- calculate_ci(df$Life.Exp, 0.99)

# Create comprehensive CI table
ci_table <- data.frame(
  Variable = rep(c("GDP per capita", "Health Expenditure", 
                   "Education Expenditure", "Life Expectancy"), 2),
  Confidence_Level = c(rep("95%", 4), rep("99%", 4)),
  Mean = c(ci_95_gdp$Mean, ci_95_health$Mean, ci_95_edu$Mean, ci_95_life$Mean,
           ci_99_gdp$Mean, ci_99_health$Mean, ci_99_edu$Mean, ci_99_life$Mean),
  Lower_Bound = c(ci_95_gdp$Lower, ci_95_health$Lower, ci_95_edu$Lower, 
                  ci_95_life$Lower, ci_99_gdp$Lower, ci_99_health$Lower, 
                  ci_99_edu$Lower, ci_99_life$Lower),
  Upper_Bound = c(ci_95_gdp$Upper, ci_95_health$Upper, ci_95_edu$Upper, 
                  ci_95_life$Upper, ci_99_gdp$Upper, ci_99_health$Upper, 
                  ci_99_edu$Upper, ci_99_life$Upper),
  CI_Width = c(ci_95_gdp$CI_Width, ci_95_health$CI_Width, ci_95_edu$CI_Width, 
               ci_95_life$CI_Width, ci_99_gdp$CI_Width, ci_99_health$CI_Width, 
               ci_99_edu$CI_Width, ci_99_life$CI_Width)
)

print(ci_table)

# ==============================================================================
# QUESTION 3: HYPOTHESIS TESTING AND POLICY INSIGHT
# ==============================================================================

cat("\n--- QUESTION 3: HYPOTHESIS TESTING AND POLICY INSIGHT ---\n")

cat("\nLife Expectancy Test:\n")

# CLUSTER 2: Population SD is KNOWN (σ = 5) → Use Z-test
global_life_exp <- 73.4  # Global average
sigma_known <- 5         # Known population SD for Cluster 2
alpha_005 <- 0.05       # Significance level

# Sample statistics
n_life <- length(na.omit(data$Life.Exp))
mean_life <- mean(data$Life.Exp, na.rm = TRUE)
se_life <- sigma_known / sqrt(n_life)

# Test at α = 0.05
# H₀: μ = 73.4 (Life expectancy equals global average)
# H₁: μ ≠ 73.4 (Life expectancy differs from global average)

# Calculate Z-statistic
z_stat_005 <- (mean_life - global_life_exp) / se_life

# Calculate p-value (two-tailed test)
p_value_005 <- 2 * pnorm(-abs(z_stat_005))

# Critical values for two-tailed test
z_critical_005 <- qnorm(1 - alpha_005/2)

# Decision
reject_005 <- abs(z_stat_005) > z_critical_005

# Results for α = 0.05
cat("\n=== HYPOTHESIS TEST RESULTS (α = 0.05) ===\n")
cat("Sample size (n):", n_life, "\n")
cat("Sample mean:", round(mean_life, 2), "years\n")
cat("Population mean (H₀):", global_life_exp, "years\n")
cat("Known population SD (σ):", sigma_known, "\n")
cat("Standard Error:", round(se_life, 4), "\n")
cat("Z-statistic:", round(z_stat_005, 4), "\n")
cat("P-value:", round(p_value_005, 4), "\n")
cat("Critical Z-values: ±", round(z_critical_005, 4), "\n")
cat("Decision:", ifelse(reject_005, "REJECT H₀", "FAIL TO REJECT H₀"), "\n")
cat("Interpretation:\nLife expectancy in underdeveloped countries",
    ifelse(reject_005, 
" is significantly differs from the global average.",
" is not significantly differ from the global average."), "\n")

cat("\nSignificance Level Comparison:\n")

# Test at α = 0.01
alpha_001 <- 0.01

# Calculate p-value (same as before - p-value doesn't change)
# Critical values change
z_critical_001 <- qnorm(1 - alpha_001/2)

# Decision
reject_001 <- abs(z_stat_005) > z_critical_001

# Results for α = 0.01
cat("\n=== HYPOTHESIS TEST RESULTS (α = 0.01) ===\n")
cat("Z-statistic:", round(z_stat_005, 4), "(same as before)\n")
cat("P-value:", round(p_value_005, 4), "(same as before)\n")
cat("Critical Z-values: ±", round(z_critical_001, 4), "\n")
cat("Decision:", ifelse(reject_001, "REJECT H₀", "FAIL TO REJECT H₀"), "\n")
cat("Interpretation:\n", 
    ifelse(reject_001, 
"Even at the more stringent 1% level, life expectancy significantly differs from the global average.",
"At the 1% significance level, we do not have sufficient evidence to conclude a significant difference."),
"\n")

# Comparison table
hypothesis_results <- data.frame(
  Significance_Level = c("α = 0.05", "α = 0.01"),
  Z_Statistic = rep(round(z_stat_005, 4), 2),
  P_Value = rep(round(p_value_005, 4), 2),
  Critical_Value = c(paste("±", round(z_critical_005, 4)), 
                     paste("±", round(z_critical_001, 4))),
  Decision = c(ifelse(reject_005, "Reject H₀", "Fail to Reject H₀"),
               ifelse(reject_001, "Reject H₀", "Fail to Reject H₀"))
)

print(hypothesis_results)

cat("\nVisualization\n")

# Visualization of hypothesis test
test_viz <- ggplot(data.frame(x = c(-4, 4)), aes(x = x)) +
  stat_function(fun = dnorm, args = list(mean = 0, sd = 1), 
                color = "black", size = 1) +
  # Rejection regions for α = 0.05
  geom_area(stat = "function", fun = dnorm, 
            xlim = c(-4, -z_critical_005),
            fill = "#E63946", alpha = 0.4) +
  geom_area(stat = "function", fun = dnorm, 
            xlim = c(z_critical_005, 4),
            fill = "#E63946", alpha = 0.4) +
  # Test statistic
  geom_vline(xintercept = z_stat_005, color = "#2E86AB", 
             size = 1.2, linetype = "dashed") +
  labs(
    title = "Hypothesis Test Visualization (alpha = 0.05)",
    subtitle = paste("Z-statistic =", round(z_stat_005, 3), 
                     "| P-value =", round(p_value_005, 4)),
    x = "Z-score",
    y = "Density"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 12, hjust = 0.5),
    plot.subtitle = element_text(size = 10, hjust = 0.5)
  )

print(test_viz)
ggsave("q3_test_viz.pdf")

# ==============================================================================
# EXPORT SUMMARY STATISTICS FOR WORD REPORT
# ==============================================================================

# Copy these tables directly into Word document
cat("\n=== SUMMARY STATISTICS TABLE ===\n")
print(summary_table)
write_xlsx(summary_table, path = "summary_table.xlsx")

cat("\n=== CONFIDENCE INTERVALS TABLE ===\n")
print(ci_table)
write_xlsx(ci_table, path = "ci_table.xlsx")

cat("\n=== HYPOTHESIS TEST COMPARISON ===\n")
print(hypothesis_results)
write_xlsx(hypothesis_results, path = "hypothesis_results.xlsx")