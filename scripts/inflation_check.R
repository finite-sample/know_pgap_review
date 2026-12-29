# BLS annual average CPI-U inflation changes by -1.7, +0.5 and +1.0 points.
# A decrease favors the incumbent Republican party, an increase the opposition.
# https://www.bls.gov/cpi/tables/historical-cpi-u-201707.pdf (Table 24)
source("scripts/lib/table_1.R")
d <- read.csv("tabs/pgap_dataset_master_rep.csv")
summary_row <- function(d) {
  fit <- gap_models(d)$absolute
  r <- gap_tests(fit, d$survey.y)["response_open_int", ]
  print(c(
    responses = sum(d$n_dem + d$n_rep), signed = 100 * mean(d$sign_gap),
    absolute = 100 * mean(abs(d$sign_gap)), vague = 100 * r$beta, se = 100 * r$SE, p = r$p_Satt
  ))
}
summary_row(d)
for (year in c(1986, 1988, 2008)) {
  a <- haven::read_dta(list.files(paste0("data/anes/anes_", year), "dta$", full.names = TRUE)[1])
  i <- match(year, c(1986, 1988, 2008))
  pid <- as.numeric(a[[c("V860300", "V880274", "V083098x")[i]]])
  x <- as.numeric(a[[c("V860379", "V880241", "V083089")[i]]])
  w <- if (i == 3) as.numeric(a$V080102) else rep(1, nrow(a))
  take <- x %in% c(1, 3, 5, if (i == 3) -8 else 8)
  rate <- function(g, answer) {
    use <- take & pid %in% g
    weighted.mean(x[use] == answer, w[use])
  }
  j <- which(d$item_name == paste0("infl_", year, "_anes"))
  stopifnot(abs(rate(4:6, 3) - d$prop_r_correct[j]) < 1e-10)
  key <- c(1, 5, 5)[i]
  d$prop_correct_all[j] <- rate(unique(pid), key)
  d$prop_r_correct[j] <- rate(4:6, key)
  d$prop_d_correct[j] <- rate(0:2, key)
  d$sign[j] <- c(1, -1, -1)[i]
  d$sign_gap[j] <- d$sign[j] * (rate(4:6, key) - rate(0:2, key))
  print(d[j, c("item_name", "prop_r_correct", "prop_d_correct", "sign_gap")])
}
summary_row(d)
