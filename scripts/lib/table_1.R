# table_1.R
# Estimate absolute gaps across items, with separate checks for direction,
# topic, and clustering. Write tabs/table_1.tex, table_1_numbers.tex, and
# table_1_sensitivity.csv.

# 1. Model and inference ----------------------------------------------------

unit_range <- function(x) (x - min(x)) / diff(range(x))

gap_tests <- function(fit, groups) {
  clubSandwich::coef_test(
    fit,
    vcov = "CR2",
    cluster = groups,
    test = "Satterthwaite"
  )
}

gap_models <- function(items) {
  difference <- items$prop_r_correct - items$prop_d_correct
  stopifnot(
    !anyDuplicated(items$item_name),
    !anyNA(items$survey.y),
    all(items$sign %in% c(-1, 1)),
    all(abs(items$sign_gap - items$sign * difference) < 1e-10)
  )
  items$absolute_gap <- abs(difference)
  items$response_options <- unit_range(items$response_options)
  items$dk <- items$exp_dk + items$exp_ns
  items$ambiguous <- items$tbyk + items$afayk + items$dyt +
    items$other_enc_wording
  items$difficulty <- unit_range(-items$prop_correct_all)
  items$study <- factor(
    items$study.x,
    levels = c("ANES", "Bullock et al.", "Jerit & Barabas", "Prior et al.")
  )
  fit <- lm(
    absolute_gap ~ partisan_cue + response_options + dk + ambiguous +
      response_open_int + address_misinfo + difficulty +
      asked_election_year + study,
    data = items,
    na.action = na.fail
  )
  list(
    absolute = fit,
    absolute_topic = update(fit, . ~ . + factor(topic)),
    signed = update(fit, sign_gap ~ .),
    signed_topic = update(fit, sign_gap ~ . + factor(topic))
  )
}

# 2. Sensitivity of the response-options estimate ---------------------------

gap_sensitivity <- function(models, items) {
  # Survey items can share respondents. A collection can share item
  # selection and coding practices. There are only four collections.
  groups <- list(survey = items$survey.y, collection = items$study.x)
  results <- list()
  for (model in names(models)) {
    fit <- models[[model]]
    term <- "response_open_int"
    for (unit in names(groups)) {
      g <- groups[[unit]]
      test <- gap_tests(fit, g)[term, ]
      results[[length(results) + 1L]] <- data.frame(
        model = model,
        cluster = unit,
        groups = length(unique(g)),
        items = nobs(fit),
        estimate_pp = 100 * test$beta,
        se_pp = 100 * test$SE,
        df = test$df_Satt,
        p = test$p_Satt
      )
    }
  }
  do.call(rbind, results)
}

# 3. Table and inline estimates --------------------------------------------

write_table_one <- function(items, out = "tabs") {
  models <- gap_models(items)
  main <- gap_tests(models$absolute, items$survey.y)
  topic <- gap_tests(models$absolute_topic, items$survey.y)
  sensitivity <- gap_sensitivity(models, items)
  print(sensitivity, row.names = FALSE)
  write.csv(
    sensitivity,
    file.path(out, "table_1_sensitivity.csv"),
    row.names = FALSE
  )

  labels <- c(
    "Partisan Cue", "Number of response options", "Don't know/not sure",
    "Encourages guessing", "Response open to interpretation",
    "Addresses misinformation", "Question difficulty",
    "Asked in fall of election year", "Bullock et al.", "Jerit and Barabas",
    "Prior et al.", "Constant"
  )
  # Supplying only SEs would let stargazer recompute stars using normal tails.
  stopifnot(identical(rownames(main), names(coef(models$absolute))))
  table <- capture.output(stargazer::stargazer(
    models$absolute,
    se = list(setNames(main$SE, rownames(main))),
    p = list(setNames(main$p_Satt, rownames(main))),
    p.auto = FALSE,
    t.auto = FALSE,
    covariate.labels = labels,
    omit.stat = "all",
    label = "tab:tab1",
    dep.var.labels = "Absolute Partisan Gap",
    title = "Predicting Absolute Value of the Partisan Gap",
    notes.label = "",
    notes = c(
      sprintf("%d items in %d surveys. CR2 standard errors by survey.",
              nrow(items), length(unique(items$survey.y))),
      "Two-sided tests use Satterthwaite degrees of freedom."
    ),
    header = FALSE
  ))
  stopifnot(any(grepl("tab:tab1", table, fixed = TRUE)))
  writeLines(trimws(table, which = "right"), file.path(out, "table_1.tex"))

  signed <- items$sign_gap
  positive <- signed > 0
  large <- items$n_rep >= 100 & items$n_dem >= 100
  jerit <- items$study.x == "Jerit & Barabas"
  relevant <- items$actual_partisan == 1
  numbers <- c(
    surveyCount = length(unique(items$survey.y)),
    signedMean = sprintf("%.1f", 100 * mean(signed)),
    signedMedian = sprintf("%.1f", 100 * median(signed)),
    absoluteMean = sprintf("%.1f", 100 * mean(abs(signed))),
    positiveNonsig = round(100 * mean(items$p.value[positive] > .05)),
    largeNonsig = round(100 * mean(items$p.value[positive & large] > .05)),
    vagueGap = sprintf("%.2f", 100 * main["response_open_int", "beta"]),
    vagueSE = sprintf("%.2f", 100 * main["response_open_int", "SE"]),
    vagueDf = sprintf("%.2f", main["response_open_int", "df_Satt"]),
    vagueP = sprintf("%.3f", main["response_open_int", "p_Satt"]),
    topicGap = sprintf("%.2f", 100 * topic["response_open_int", "beta"]),
    misinfoGap = sprintf("%.1f", 100 * main["address_misinfo", "beta"]),
    misinfoSE = sprintf("%.1f", 100 * main["address_misinfo", "SE"]),
    jeritUnclear = round(100 * mean(!relevant[jerit])),
    jeritP = sprintf("%.3f", main["studyJerit & Barabas", "p_Satt"]),
    relevantMean = sprintf("%.1f", 100 * mean(signed[relevant]))
  )
  stopifnot(!any(numbers %in% c("NA", "NaN", "Inf")))
  writeLines(
    sprintf("\\newcommand{\\%s}{%s}", names(numbers), numbers),
    file.path(out, "table_1_numbers.tex")
  )
}
