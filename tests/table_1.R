# table_1.R
# Verify survey IDs against the source data, reproduce Table 1 independently,
# and compare the generated table, numbers and sensitivity estimates on disk.

source("scripts/lib/table_1.R")
d <- read.csv("tabs/pgap_dataset_master_rep.csv")
metadata <- read.csv(
  "data/roush_sood/item_metadata.csv",
  fileEncoding = "UTF-8-BOM"
)
stopifnot(
  nrow(d) == 187L,
  sum(d$n_rep + d$n_dem) == 162369L,
  setequal(d$item_name, metadata$item_name),
  !anyDuplicated(metadata$item_name),
  all(d$survey.y == metadata$survey[match(d$item_name, metadata$item_name)])
)

# 1. Reject both merges of distinct surveys and splits of a single survey.
pb <- haven::read_dta(
  "data/jerit_barabas/JeritBarabas_JOP_Data/PB1.dta",
  col_select = c("IEqid", "IEnumb")
)
key <- unique(pb)
stopifnot(!anyDuplicated(key$IEqid))
j <- d$survey.x == "jnj"
index <- match(d$item_name[j], paste0("jnj_", key$IEqid))
stopifnot(sum(j) == 128L, !anyNA(index))
survey <- paste(d$survey.x, d$year.x)
survey[j] <- paste("jnj", key$IEnumb[index])
stopifnot(
  length(unique(survey)) == 48L,
  identical(outer(survey, survey, "=="), outer(d$survey.y, d$survey.y, "=="))
)

# 2. Use the stored signed gap and a second covariance implementation.
models <- gap_models(d)
fit <- models$absolute
expected <- abs(d$sign_gap)
stopifnot(
  sum(d$sign_gap < 0) == 53L,
  max(abs(model.response(model.frame(fit)) - expected)) < 1e-10,
  identical(range(model.frame(fit)$response_options), c(0, 1)),
  sum(d$sign_gap > 0) == 134L
)
large <- d$sign_gap > 0 & d$n_dem >= 100 & d$n_rep >= 100
stopifnot(sum(large) == 118L, sum(large & d$p.value > .05) == 47L)

# Turning all predicted directions around must leave Table 1 unchanged.
flipped <- d
flipped$sign <- -d$sign
flipped$sign_gap <- -d$sign_gap
other <- gap_models(flipped)
stopifnot(
  identical(coef(fit), coef(other$absolute)),
  identical(coef(models$absolute_topic), coef(other$absolute_topic)),
  isTRUE(all.equal(coef(models$signed), -coef(other$signed)))
)

results <- gap_tests(fit, d$survey.y)
independent <- sandwich::vcovCL(fit, cluster = survey, type = "HC2")
term <- "response_open_int"
stopifnot(
  max(abs(sqrt(diag(independent)) - results$SE)) < 1e-7,
  abs(coef(fit)[term] - 0.04646238) < 1e-7,
  abs(coef(models$absolute_topic)[term] - 0.04397397) < 1e-7,
  abs(coef(models$signed)[term] - 0.06558567) < 1e-7,
  abs(results[term, "SE"] - 0.01816409) < 1e-7,
  abs(results[term, "p_Satt"] - 0.1428182) < 1e-6
)

# 3. Catch stale exhibits and stars recomputed with normal tails.
check_outputs <- function(generate) {
  dest <- tempfile()
  dir.create(dest)
  on.exit(unlink(dest, recursive = TRUE))
  generate(d, dest)
  for (file in c("table_1.tex", "table_1_numbers.tex")) {
    stopifnot(identical(
      readLines(file.path("tabs", file)),
      readLines(file.path(dest, file))
    ))
  }
  csv <- "table_1_sensitivity.csv"
  stopifnot(isTRUE(all.equal(
    read.csv(file.path("tabs", csv)),
    read.csv(file.path(dest, csv)),
    tolerance = 1e-7
  )))
  table <- readLines(file.path(dest, "table_1.tex"))
  row <- grep("Response open to interpretation", table, fixed = TRUE)
  stopifnot(
    length(row) == 1L,
    grepl("0.046", table[row], fixed = TRUE),
    !grepl("*", table[row], fixed = TRUE),
    grepl("(0.018)", table[row + 1L], fixed = TRUE)
  )
}
check_outputs(write_table_one)
message("Table 1 checks passed for 187 items in 48 surveys.")
