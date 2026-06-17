#############################################################################
### Replication of										 				  ###
### What is a Patent Worth? Evidence from the U.S. Patent "Lottery",	  ###
### by Joan Farre-Mensa, Deepak Hegde, and Alexander Ljungqvist (JF 2019) ###
### Replicate original tables 										      ###
#############################################################################

# if (!requireNamespace("remotes")) {
#     install.packages("remotes")
# }
# remotes::install_github("kolesarm/ManyIV")
library(data.table)
library(dplyr)
library(readstata13)
library(ManyIV)
library(tidyr)
library(fixest)
library(ggplot2)

dblue <- rgb(0, 114, 178, maxColorValue = 255)
dred <- rgb(213, 94, 0, maxColorValue = 255)

# Create output directory if it does not already exist
dir.create("final_tables", showWarnings = FALSE)

# Table 1: Summary statistics -------------------------------------------------

# Prepare data and variables
fm <- read.dta13("jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta")
n_obs_step1 <- dim(fm)[1]
fm <- fm %>%
    mutate(
        examiner = as.factor(examiner), # Examiner dummy IV
        follow_up_patent_appl = ifelse(ln_total_patents_appl > 0, 1, 0),
        follow_up_patent_approved = ifelse(ln_total_patents_approved > 0, 1, 0),
        follow_up_citation = ifelse(ln_all_cites5 > 0, 1, 0),
        grant_eu = case_when(
            eu_grant == 1 & !is.na(eu_app_number) ~ 1,
            eu_grant == 0 & !is.na(eu_app_number) ~ 0,
            TRUE ~ NA
        ),
        grant_jp = case_when(
            jp_grant == 1 & !is.na(jp_app_number) ~ 1,
            jp_grant == 0 & !is.na(jp_app_number) ~ 0,
            TRUE ~ NA
        ),
        lag_app_to_first_action = as.numeric((fa_faom_dt - appl_dt) / 365.25),
        ln_published_claims = log(published_claims)
    ) %>%
    mutate(startup_count = length(unique(firm_id)), .by = c("pat_appl_year", "assignee_state")) %>%
    mutate(ln_startup_count = log(startup_count)) %>%
    mutate(ind_year = as.factor(cur_group_id()), .by = c("gau", "pat_appl_year")) %>%
    filter(!is.na(all_cites5))
n_obs_step2 <- dim(fm)[1]

# Merge in artclass groups
artclasses_groups <- fread("artclasses_groups_raw.csv", colClasses = "character")
artclasses_groups <- artclasses_groups %>%
    distinct() %>%
    mutate(
        artgroup = tolower(gsub(" ", "_", artgroup)),
        value = 1
    ) %>%
    pivot_wider(names_from = "artgroup", values_from = "value", values_fill = 0)
fm <- fm %>%
    left_join(artclasses_groups, by = c("artcls"), relationship = "many-to-one")


# Function to format estimates
fmt <- function(d, digits = digits) {
    return <- formatC(d, format = "f", digits = digits, big.mark = ",")
}

# Function to estimate mean, standard deviation, and number of observations
summ_stats <- function(outcome, digits = 3) {
    sample <- fm %>%
        filter(!is.na(!!sym(outcome))) # Filter out NA values for the outcome variable
    ujive <- ujive(paste0(outcome, " ~ dallowed + ind_year | examiner"),
        data = sample
    )
    cbind(
        fmt(mean(sample[-ujive$drop_obs, outcome]), digits),
        fmt(sd(sample[-ujive$drop_obs, outcome]), digits),
        fmt(ujive$IVData$n, 0)
    )
}

# Create table 1
table_1 <- cbind(
    rbind(
        "Any subsequent application", "\\# subsequent applications", "Any subsequent approved application",
        "\\# subsequent approved applications", "Any citation to subsequent patents",
        "\\# citations to subsequent patents", "Application approved",
        "Patent class group I", "Patent class group II",
        "Patent class group III", "\\# independent claims in application",
        "\\# VC rounds before application", "\\# startups in HQ state",
        "Approval by European Patent Office", "Approval by Japanese Patent Office",
        "Years from application to first action"
    ),
    rbind(
        summ_stats("follow_up_patent_appl"), summ_stats("total_patents_appl"),
        summ_stats("follow_up_patent_approved"), summ_stats("total_patents_approved"),
        summ_stats("follow_up_citation"), summ_stats("all_cites5"), summ_stats("dallowed"),
        summ_stats("group_i"), summ_stats("group_ii"), summ_stats("group_iii"),
        summ_stats("published_claims"), summ_stats("rounds_before_patent_APP"),
        summ_stats("startup_count", digits = 1), summ_stats("grant_eu"), summ_stats("grant_jp"),
        summ_stats("lag_app_to_first_action")
    )
)
table_1 <- apply(table_1, 1, function(x) paste0(x, collapse = " & "))
table_1 <- paste0(table_1, "\\\\")

# Write the table to a file
writeLines(table_1, "final_tables/table_1_summary_statistics.tex")



# Table 2: Balance checks -----------------------------------------------------

# Function to estimate balance using UJIVE
ujive_balance <- function(outcome) {
    ujive <- ujive(paste0(outcome, " ~ dallowed + ind_year | examiner"),
        data = fm
    )
    cbind(
        fmt(ujive$estimate[3, 1], 3),
        fmt(ujive$estimate[3, 3], 3), # Heterogenous LATE robust SEs
        fmt(ujive$IVData$n, 0)
    )
}

# Create table 2
table_2 <- cbind(
    rbind(
        "Patent class group I", "Patent class group II",
        "Patent class group III", "Log(\\# independent claims in application)",
        "Log(1 + \\# VC rounds before application)", "Log(\\# startups in HQ state)",
        "Approval by European Patent Office", "Approval by Japanese Patent Office",
        "Years from application to first action"
    ),
    rbind(
        ujive_balance("group_i"), ujive_balance("group_ii"), ujive_balance("group_iii"),
        ujive_balance("ln_published_claims"), ujive_balance("ln_rounds_before_patent_APP"),
        ujive_balance("ln_startup_count"), ujive_balance("grant_eu"), ujive_balance("grant_jp"),
        ujive_balance("lag_app_to_first_action")
    )
)
table_2 <- apply(table_2, 1, function(x) paste0(x, collapse = " & "))
table_2 <- paste0(table_2, "\\\\")

# Write the table to a file
writeLines(table_2, "final_tables/table_2_balance_checks.tex")


# Table 3: Treatment effect estimates -----------------------------------------

# Prepare data and variables
fm <- read.dta13("jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta")
fm <- fm %>%
    mutate(
        examiner = as.factor(examiner), # Examiner dummy IV
        follow_up_patent_appl = ifelse(ln_total_patents_appl > 0, 1, 0),
        follow_up_patent_approved = ifelse(ln_total_patents_approved > 0, 1, 0),
        follow_up_citation = ifelse(ln_all_cites5 > 0, 1, 0),
        hq_state_fe = as.factor(state_num),
        tech_subclass = as.factor(artsubcls),
        published_claims_missing = ifelse(is.na(published_claims), 1, 0),
        published_claims_control = ifelse(is.na(published_claims), 0, published_claims),
        orig_leniency = lenience
    ) %>%
    mutate(ind_year = as.factor(cur_group_id()), .by = c("gau", "pat_appl_year")) %>%
    mutate(startup_count = length(unique(firm_id)), .by = c("pat_appl_year", "assignee_state")) %>%
    filter(!is.na(all_cites5))

# Function to arrange estimates
mergeest <- function(est, digits = 3, est_types = c(1, 2, 3)) {
    t <- cbind(
        fmt(est$estimate[est_types, 1], digits),
        paste0("(", fmt(est$estimate[est_types, 3], digits), ")")
    )
    c(as.vector(t(t)))
}


## Estimate without controls

# Function to estimate IV specifications
estimate_IVs <- function(outcome) {
    sample <- fm %>%
        filter(!is.na(!!sym(outcome))) # Filter out NA values for the outcome variable
    dummy_est <- ujive(paste0(outcome, " ~ dallowed + ind_year | examiner"),
        data = sample
    )
    orig_leniency <- ujive(paste0(outcome, " ~ dallowed + ind_year | orig_leniency"),
        data = sample[-dummy_est$drop_obs, ]
    )
    # Record the estimation sample size (reported in the table notes, not a column)
    te_n[[outcome]] <<- dummy_est$IVData$n
    cbind(
        mergeest(dummy_est, digits = 3, est_types = c(3)),
        mergeest(orig_leniency, digits = 3, est_types = c(2)),
        mergeest(dummy_est, digits = 3, est_types = c(2)),
        mergeest(dummy_est, digits = 3, est_types = c(1))
    )
}

# Create table 3
te_n <- integer(0) # collects the estimation N for each treatment-effect specification
table_3 <- cbind(
    rbind(
        "Any subsequent application", "", "Log(1 + \\# subsequent applications)", "",
        "Any subsequent approved application", "", "Log(1 + \\# subsequent approved applications)", "",
        "Any citation to subsequent patents", "", "Log(1 + \\# citations to subsequent patents)", ""
    ),
    rbind(
        estimate_IVs("follow_up_patent_appl"),
        estimate_IVs("ln_total_patents_appl"),
        estimate_IVs("follow_up_patent_approved"),
        estimate_IVs("ln_total_patents_approved"),
        estimate_IVs("follow_up_citation"),
        estimate_IVs("ln_all_cites5")
    )
)
table_3 <- apply(table_3, 1, function(x) paste0(x, collapse = " & "))
table_3 <- paste0(table_3, "\\\\")

# Write the table to a file
writeLines(table_3, "final_tables/table_3_treatment_effect_estimates.tex")

# Confirm the sample size stated in the Table 3 notes ("32,514 in all specifications")
stopifnot(length(unique(te_n)) == 1)


## Estimate with additional controls

# Function to estimate IV specifications
estimate_IVs_controls <- function(outcome) {
    sample <- fm %>%
        filter(!is.na(!!sym(outcome))) # Filter out NA values for the outcome variable
    dummy_est <- ujive(
        paste0(
            outcome, " ~ dallowed + ind_year + hq_state_fe",
            " + published_claims_control + published_claims_missing + rounds_before_patent_APP + startup_count | examiner"
        ),
        data = sample
    )
    orig_leniency <- ujive(
        paste0(
            outcome, " ~ dallowed + ind_year + hq_state_fe",
            " + published_claims_control + published_claims_missing + rounds_before_patent_APP + startup_count | orig_leniency"
        ),
        data = sample[-dummy_est$drop_obs, ]
    )
    # Record the estimation sample size (reported in the table notes, not a column)
    te_n_controls[[outcome]] <<- dummy_est$IVData$n
    cbind(
        mergeest(dummy_est, digits = 3, est_types = c(3)),
        mergeest(orig_leniency, digits = 3, est_types = c(2)),
        mergeest(dummy_est, digits = 3, est_types = c(2)),
        mergeest(dummy_est, digits = 3, est_types = c(1))
    )
}

# Create appendix table 1 (treatment effects with additional controls)
te_n_controls <- integer(0) # collects the estimation N for each specification
appendix_table_1 <- cbind(
    rbind(
        "Any subsequent application", "", "Log(1 + \\# subsequent applications)", "",
        "Any subsequent approved application", "", "Log(1 + \\# subsequent approved applications)", "",
        "Any citation to subsequent patents", "", "Log(1 + \\# citations to subsequent patents)", ""
    ),
    rbind(
        estimate_IVs_controls("follow_up_patent_appl"),
        estimate_IVs_controls("ln_total_patents_appl"),
        estimate_IVs_controls("follow_up_patent_approved"),
        estimate_IVs_controls("ln_total_patents_approved"),
        estimate_IVs_controls("follow_up_citation"),
        estimate_IVs_controls("ln_all_cites5")
    )
)
appendix_table_1 <- apply(appendix_table_1, 1, function(x) paste0(x, collapse = " & "))
appendix_table_1 <- paste0(appendix_table_1, "\\\\")

# Write the table to a file
writeLines(appendix_table_1, "final_tables/appendix_table_1_treatment_effect_estimates_with_controls.tex")

# Confirm the sample size stated in the Table 3 and Appendix Table 1 notes
# ("32,514 in all specifications"). Written to file so the hardcoded value in the
# LaTeX table notes can be verified against the estimation output.
stopifnot(length(unique(te_n_controls)) == 1)
writeLines(
    c(
        paste0("Table 3 estimation sample size (all specifications): ", format(unique(te_n), big.mark = ",")),
        paste0("Appendix Table 1 estimation sample size (all specifications): ", format(unique(te_n_controls), big.mark = ","))
    ),
    "final_tables/treatment_effect_sample_sizes.txt"
)



# Monotonicity check figures ---------------------------------------------------

# Prepare data and variables
fm <- read.dta13("jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta")
fm <- fm %>%
    mutate(
        examiner = as.factor(examiner), # Examiner dummy IV
        dnotallowed = 1 - dallowed,
        follow_up_patent_appl = ifelse(ln_total_patents_appl > 0, 1, 0),
        follow_up_patent_approved = ifelse(ln_total_patents_approved > 0, 1, 0),
        hq_state_fe = as.factor(state_num),
        tech_subclass = as.factor(artsubcls),
        published_claims_missing = ifelse(is.na(published_claims), 1, 0),
        published_claims = ifelse(is.na(published_claims), 0, published_claims)
    ) %>%
    mutate(ind_year = as.factor(cur_group_id()), .by = c("gau", "pat_appl_year"))

# Create groups
fm <- fm %>%
    mutate(
        bin_total_patents_appl_0 = ifelse(total_patents_appl == 0, 1, 0),
        bin_total_patents_appl_1 = ifelse(total_patents_appl == 1, 1, 0),
        bin_total_patents_appl_2 = ifelse(total_patents_appl == 2, 1, 0),
        bin_total_patents_appl_3_4 = ifelse(total_patents_appl %in% 3:4, 1, 0),
        bin_total_patents_appl_5_plus = ifelse(total_patents_appl >= 5, 1, 0),
        bin_total_patents_approved_0 = ifelse(total_patents_approved == 0, 1, 0),
        bin_total_patents_approved_1 = ifelse(total_patents_approved == 1, 1, 0),
        bin_total_patents_approved_2 = ifelse(total_patents_approved == 2, 1, 0),
        bin_total_patents_approved_3_4 = ifelse(total_patents_approved %in% 3:4, 1, 0),
        bin_total_patents_approved_5_plus = ifelse(total_patents_approved >= 5, 1, 0),
        bin_all_cites5_0 = ifelse(all_cites5 == 0, 1, 0),
        bin_all_cites5_1 = ifelse(all_cites5 == 1, 1, 0),
        bin_all_cites5_2 = ifelse(all_cites5 == 2, 1, 0),
        bin_all_cites5_3_4 = ifelse(all_cites5 %in% 3:4, 1, 0),
        bin_all_cites5_5_plus = ifelse(all_cites5 >= 5, 1, 0)
    )

# Estimate outcomes by bins
estimate_bins <- function(outcome) {
    sample <- fm %>%
        filter(!is.na(!!sym(outcome))) # Filter out NA values for the outcome variable
    estimate_0_y1 <- ujive(paste0("I(bin_", outcome, "_0 * dallowed) ~ dallowed + ind_year | examiner"),
        data = sample
    )
    estimate_0_y0 <- ujive(paste0("I(bin_", outcome, "_0 * dnotallowed) ~ dnotallowed + ind_year | examiner"),
        data = sample
    )
    estimate_1_y1 <- ujive(paste0("I(bin_", outcome, "_1 * dallowed) ~ dallowed + ind_year | examiner"),
        data = sample
    )
    estimate_1_y0 <- ujive(paste0("I(bin_", outcome, "_1 * dnotallowed) ~ dnotallowed + ind_year | examiner"),
        data = sample
    )
    estimate_2_y1 <- ujive(paste0("I(bin_", outcome, "_2 * dallowed) ~ dallowed + ind_year | examiner"),
        data = sample
    )
    estimate_2_y0 <- ujive(paste0("I(bin_", outcome, "_2 * dnotallowed) ~ dnotallowed + ind_year | examiner"),
        data = sample
    )
    estimate_3_4_y1 <- ujive(paste0("I(bin_", outcome, "_3_4 * dallowed) ~ dallowed + ind_year | examiner"),
        data = sample
    )
    estimate_3_4_y0 <- ujive(paste0("I(bin_", outcome, "_3_4 * dnotallowed) ~ dnotallowed + ind_year | examiner"),
        data = sample
    )
    estimate_5_plus_y1 <- ujive(paste0("I(bin_", outcome, "_5_plus * dallowed) ~ dallowed + ind_year | examiner"),
        data = sample
    )
    estimate_5_plus_y0 <- ujive(paste0("I(bin_", outcome, "_5_plus * dnotallowed) ~ dnotallowed + ind_year | examiner"),
        data = sample
    )
    rbind(
        c(outcome, "0", "Y(1)", fmt(estimate_0_y1$estimate[3, 1], 3), fmt(estimate_0_y1$estimate[3, 3], 3)),
        c(outcome, "0", "Y(0)", fmt(estimate_0_y0$estimate[3, 1], 3), fmt(estimate_0_y0$estimate[3, 3], 3)),
        c(outcome, "1", "Y(1)", fmt(estimate_1_y1$estimate[3, 1], 3), fmt(estimate_1_y1$estimate[3, 3], 3)),
        c(outcome, "1", "Y(0)", fmt(estimate_1_y0$estimate[3, 1], 3), fmt(estimate_1_y0$estimate[3, 3], 3)),
        c(outcome, "2", "Y(1)", fmt(estimate_2_y1$estimate[3, 1], 3), fmt(estimate_2_y1$estimate[3, 3], 3)),
        c(outcome, "2", "Y(0)", fmt(estimate_2_y0$estimate[3, 1], 3), fmt(estimate_2_y0$estimate[3, 3], 3)),
        c(outcome, "3\u20134", "Y(1)", fmt(estimate_3_4_y1$estimate[3, 1], 3), fmt(estimate_3_4_y1$estimate[3, 3], 3)),
        c(outcome, "3\u20134", "Y(0)", fmt(estimate_3_4_y0$estimate[3, 1], 3), fmt(estimate_3_4_y0$estimate[3, 3], 3)),
        c(outcome, "5+", "Y(1)", fmt(estimate_5_plus_y1$estimate[3, 1], 3), fmt(estimate_5_plus_y1$estimate[3, 3], 3)),
        c(outcome, "5+", "Y(0)", fmt(estimate_5_plus_y0$estimate[3, 1], 3), fmt(estimate_5_plus_y0$estimate[3, 3], 3))
    )
}


## Plot the estimates
estimates <- rbind(
    estimate_bins("total_patents_appl"),
    estimate_bins("total_patents_approved"),
    estimate_bins("all_cites5")
)

# Plot number of subsequent applications
total_patents_appl <- data.frame(
    variable = estimates[, 1],
    bin = estimates[, 2],
    outcome = estimates[, 3],
    estimate = as.numeric(estimates[, 4]),
    se = as.numeric(estimates[, 5])
) %>%
    filter(variable == "total_patents_appl") %>%
    mutate(
        bin = factor(bin, levels = c("0", "1", "2", "3\u20134", "5+")),
        outcome = factor(outcome,
            labels = c("Untreated Outcome", "Treated Outcome"),
            levels = c("Y(0)", "Y(1)")
        )
    ) %>%
    ggplot(aes(x = bin, y = estimate, group = outcome, fill = outcome)) +
    geom_bar(stat = "identity", position = position_dodge(width = 0.9), aes(fill = outcome)) +
    geom_errorbar(aes(ymin = estimate - 1.96 * se, ymax = estimate + 1.96 * se, color = outcome), position = position_dodge(width = 0.9), width = 0.2) +
    geom_errorbar(aes(ymin = estimate - 1.96 * se, ymax = estimate + 1.96 * se), position = position_dodge(width = 0.9), width = 0.2, color = "black", alpha = 0.3) +
    facet_wrap(~outcome, nrow = 1) +
    scale_fill_manual(values = c("Untreated Outcome" = dblue, "Treated Outcome" = dred)) +
    scale_color_manual(values = c("Untreated Outcome" = dblue, "Treated Outcome" = dred)) +
    labs(x = NULL, y = "Probability for compliers") +
    theme_classic() +
    theme(
        panel.grid.minor.y = element_line(color = "grey90"),
        panel.grid.major.y = element_line(color = "grey90"),
        strip.text = element_text(size = 12)
    ) +
    guides(fill = "none", color = "none")
ggsave("final_tables/monotonicity_check_total_appl.png", width = 10, height = 3)

# Plot number of subsequent approvals
total_patents_approved <- data.frame(
    variable = estimates[, 1],
    bin = estimates[, 2],
    outcome = estimates[, 3],
    estimate = as.numeric(estimates[, 4]),
    se = as.numeric(estimates[, 5])
) %>%
    filter(variable == "total_patents_approved") %>%
    mutate(
        bin = factor(bin, levels = c("0", "1", "2", "3\u20134", "5+")),
        outcome = factor(outcome, labels = c("Untreated Outcome", "Treated Outcome"), levels = c("Y(0)", "Y(1)"))
    ) %>%
    ggplot(aes(x = bin, y = estimate, group = outcome, fill = outcome)) +
    geom_bar(stat = "identity", position = position_dodge(width = 0.9), aes(fill = outcome)) +
    geom_errorbar(aes(ymin = estimate - 1.96 * se, ymax = estimate + 1.96 * se, color = outcome), position = position_dodge(width = 0.9), width = 0.2) +
    geom_errorbar(aes(ymin = estimate - 1.96 * se, ymax = estimate + 1.96 * se), position = position_dodge(width = 0.9), width = 0.2, color = "black", alpha = 0.3) +
    facet_wrap(~outcome, nrow = 1) +
    scale_fill_manual(values = c("Untreated Outcome" = dblue, "Treated Outcome" = dred)) +
    scale_color_manual(values = c("Untreated Outcome" = dblue, "Treated Outcome" = dred)) +
    labs(x = NULL, y = "Probability for compliers") +
    theme_classic() +
    theme(
        panel.grid.minor.y = element_line(color = "grey90"),
        panel.grid.major.y = element_line(color = "grey90"),
        strip.text = element_text(size = 12)
    ) +
    guides(fill = "none", color = "none")
ggsave("final_tables/monotonicity_check_total_approved.png", width = 10, height = 3)

# Plot number of subsequent citations
total_cites <- data.frame(
    variable = estimates[, 1],
    bin = estimates[, 2],
    outcome = estimates[, 3],
    estimate = as.numeric(estimates[, 4]),
    se = as.numeric(estimates[, 5])
) %>%
    filter(variable == "all_cites5") %>%
    mutate(
        bin = factor(bin, levels = c("0", "1", "2", "3\u20134", "5+")),
        outcome = factor(outcome, labels = c("Untreated Outcome", "Treated Outcome"), levels = c("Y(0)", "Y(1)"))
    ) %>%
    ggplot(aes(x = bin, y = estimate, group = outcome, fill = outcome)) +
    geom_bar(stat = "identity", position = position_dodge(width = 0.9), aes(fill = outcome)) +
    geom_errorbar(aes(ymin = estimate - 1.96 * se, ymax = estimate + 1.96 * se, color = outcome), position = position_dodge(width = 0.9), width = 0.2) +
    geom_errorbar(aes(ymin = estimate - 1.96 * se, ymax = estimate + 1.96 * se), position = position_dodge(width = 0.9), width = 0.2, color = "black", alpha = 0.3) +
    facet_wrap(~outcome, nrow = 1) +
    scale_fill_manual(values = c("Untreated Outcome" = dblue, "Treated Outcome" = dred)) +
    scale_color_manual(values = c("Untreated Outcome" = dblue, "Treated Outcome" = dred)) +
    labs(x = NULL, y = "Probability for compliers") +
    theme_classic() +
    theme(
        panel.grid.minor.y = element_line(color = "grey90"),
        panel.grid.major.y = element_line(color = "grey90"),
        strip.text = element_text(size = 12)
    ) +
    guides(fill = "none", color = "none")
ggsave("final_tables/monotonicity_check_total_cites.png", width = 10, height = 3)



# Table 4: Complier characteristics --------------------------------------------

# Prepare data and variables
fm <- read.dta13("jofi12867-sup-0002-replication-code/Farre-Mensa_Hegde_Ljungqvist_JF2019_MainData_NETSscrambled.dta")
fm <- fm %>%
    mutate(
        examiner = as.factor(examiner), # Examiner dummy IV
        dallowed_dnotallowed = (2 * dallowed) - 1,
        hq_state_fe = as.factor(state_num),
        tech_subclass = as.factor(artsubcls),
        published_claims_missing = ifelse(is.na(published_claims), 1, 0),
        published_claims_control = ifelse(is.na(published_claims), 0, published_claims),
        grant_eu = case_when(
            eu_grant == 1 & !is.na(eu_app_number) ~ 1,
            eu_grant == 0 & !is.na(eu_app_number) ~ 0,
            TRUE ~ NA
        ),
        grant_jp = case_when(
            jp_grant == 1 & !is.na(jp_app_number) ~ 1,
            jp_grant == 0 & !is.na(jp_app_number) ~ 0,
            TRUE ~ NA
        )
    ) %>%
    mutate(startup_count = length(unique(firm_id)), .by = c("pat_appl_year", "assignee_state")) %>%
    mutate(ind_year = as.factor(cur_group_id()), .by = c("gau", "pat_appl_year")) %>%
    filter(!is.na(all_cites5))

# Merge in artclass groups
artclasses_groups <- fread("artclasses_groups_raw.csv", colClasses = "character")
artclasses_groups <- artclasses_groups %>%
    distinct() %>%
    mutate(
        artgroup = tolower(gsub(" ", "_", artgroup)),
        value = 1
    ) %>%
    pivot_wider(names_from = "artgroup", values_from = "value", values_fill = 0)
fm <- fm %>%
    left_join(artclasses_groups, by = c("artcls"), relationship = "many-to-one")


# Function to arrange estimates
mergeest <- function(est, digits = 3, est_types = c(3)) {
    t <- cbind(
        fmt(est$estimate[est_types, 1], digits),
        paste0("(", fmt(est$estimate[est_types, 3], digits), ")")
    )
    t(t)
}


## Estimate without controls

# Function to estimate complier characteristics
estimate_complier_characteristics <- function(outcome, digits = 3) {
    sample <- fm %>%
        filter(!is.na(!!sym(outcome))) # Filter out NA values for the outcome variable
    ujive <- ujive(paste0("I(", outcome, " * dallowed_dnotallowed) ~ dallowed_dnotallowed + ind_year | examiner"),
        data = sample
    )
    mean <- mean(sample[-ujive$drop_obs, outcome])
    cbind(
        rbind(fmt(mean, digits), ""),
        mergeest(ujive, digits = digits, est_types = c(3)),
        rbind(fmt(ujive$IVData$n, 0), "")
    )
}

# Create table 4
table_4 <- cbind(
    rbind(
        "Patent class group I", "", "Patent class group II", "",
        "Patent class group III", "", "\\# independent claims in application", "",
        "\\# VC rounds before application", "", "\\# startups in HQ state", "",
        "Approval by European Patent Office", "", "Approval by Japanese Patent Office", ""
    ),
    rbind(
        estimate_complier_characteristics("group_i"),
        estimate_complier_characteristics("group_ii"),
        estimate_complier_characteristics("group_iii"),
        estimate_complier_characteristics("published_claims"),
        estimate_complier_characteristics("rounds_before_patent_APP"),
        estimate_complier_characteristics("startup_count", digits = 1),
        estimate_complier_characteristics("grant_eu"),
        estimate_complier_characteristics("grant_jp")
    )
)
table_4 <- apply(table_4, 1, function(x) paste0(x, collapse = " & "))
table_4 <- paste0(table_4, "\\\\")

# Write the complier characteristics table to a file
writeLines(table_4, "final_tables/table_4_complier_characteristics.tex")


## Estimate with additional controls

# Function to estimate complier characteristics with additional controls
estimate_complier_characteristics_controls <- function(outcome, digits = 3) {
    sample <- fm %>%
        filter(!is.na(!!sym(outcome))) # Filter out NA values for the outcome variable
    ujive <- ujive(paste0("I(", outcome, " * dallowed_dnotallowed) ~ dallowed_dnotallowed + ind_year + hq_state_fe + published_claims_control + published_claims_missing + rounds_before_patent_APP + startup_count | examiner"),
        data = sample
    )
    mean <- mean(sample[-ujive$drop_obs, outcome])
    cbind(
        rbind(fmt(mean, digits), ""),
        mergeest(ujive, digits = digits, est_types = c(3)),
        rbind(fmt(ujive$IVData$n, 0), "")
    )
}

# Create appendix table 2 (complier characteristics with additional controls)
appendix_table_2 <- cbind(
    rbind(
        "Patent class group I", "", "Patent class group II", "",
        "Patent class group III", "", "\\# independent claims in application", "",
        "\\# VC rounds before application", "", "\\# startups in HQ state", "",
        "Approval by European Patent Office", "", "Approval by Japanese Patent Office", ""
    ),
    rbind(
        estimate_complier_characteristics_controls("group_i"),
        estimate_complier_characteristics_controls("group_ii"),
        estimate_complier_characteristics_controls("group_iii"),
        estimate_complier_characteristics_controls("published_claims"),
        estimate_complier_characteristics_controls("rounds_before_patent_APP"),
        estimate_complier_characteristics_controls("startup_count", digits = 1),
        estimate_complier_characteristics_controls("grant_eu"),
        estimate_complier_characteristics_controls("grant_jp")
    )
)
appendix_table_2 <- apply(appendix_table_2, 1, function(x) paste0(x, collapse = " & "))
appendix_table_2 <- paste0(appendix_table_2, "\\\\")

# Write the complier characteristics table with additional controls to a file
writeLines(appendix_table_2, "final_tables/appendix_table_2_complier_characteristics_with_controls.tex")
