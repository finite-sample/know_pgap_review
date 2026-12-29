# Check the archived estimates against the individual survey files.
tab <- read.csv("tabs/anes_results.csv")
check <- function(name, year, pid, correct, weights = rep(1, length(pid))) {
  row <- tab[tab$item_name == name & tab$year == year, ]
  rate <- function(group) {
    take <- pid %in% group & !is.na(correct)
    weighted.mean(correct[take], as.numeric(weights[take]))
  }
  stopifnot(
    nrow(row) == 1,
    row$n_rep == sum(pid %in% 4:6 & !is.na(correct)),
    row$n_dem == sum(pid %in% 0:2 & !is.na(correct)),
    abs(row$prop_r_correct - rate(4:6)) < 1e-10,
    abs(row$prop_d_correct - rate(0:2)) < 1e-10,
    abs(row$dem_minus_rep_nolean - (rate(0:1) - rate(5:6))) < 1e-10
  )
}

a <- haven::read_dta("data/anes/anes_1986/nes1986.dta")
for (item in c("unemp", "infl")) {
  v <- if (item == "unemp") a$V860377 else a$V860379
  check(
    paste0(item, "_1986_anes"), 1986, a$V860300,
    ifelse(v %in% c(1, 3, 5, 8), v == 3, NA)
  )
}
a <- haven::read_dta("data/anes/anes_2000/anes2000TS.dta")
stopifnot(!any(a$V000811 > 0 & a$V001593 > 0))
v <- pmax(as.numeric(a$V000811), as.numeric(a$V001593))
check("poor_1992_corr", 2000, a$V000523, ifelse(v %in% c(1, 3, 5, 8), v == 1, NA), a$V000002)

a <- haven::read_dta("data/anes/anes_2008/anes_timeseries_2008_stata12.dta")
keys <- c(unemp_2008_anes = 5, infl_2008_anes = 3, ineq_corr = 1)
for (i in seq_along(keys)) {
  v <- a[[c("V083087", "V083089", "V085080")[i]]]
  check(
    names(keys)[i], 2008, a$V083098x,
    ifelse(v %in% c(1, 3, 5, -8), v == keys[i], NA), a$V080102
  )
}
a <- haven::read_dta("data/anes/anes_2016/anes_timeseries_2016_Stata13.dta")
v <- a$V161137
check(
  "ineq_corr", 2016, as.numeric(a$V161158x) - 1,
  ifelse(v %in% c(1, 2, 3, -8), v == 1, NA), a$V160102
)
