ymdhms <- function(x) unname(vctrs::field(x, "pttm_mat")[, 1:6, drop = FALSE])
utc <- function(text) as.POSIXct(text, tz = "UTC")

test_that("not_before moves the earliest imputation to the bound where the value allows", {
  withr::local_options(parttime.assume_tz_offset = 0)
  nov <- as.parttime("2020-11")
  expect_identical(ymdhms(impute_time_min(nov, not_before = utc("2020-11-11 10:00"))), rbind(c(2020, 11, 11, 10, 0, 0)))
  # a bound past every time of the value is set aside
  expect_identical(ymdhms(impute_time_min(nov, not_before = as.Date("2020-12-06"))), rbind(c(2020, 11, 1, 0, 0, 0)))
  # a bound before every time of the value changes nothing
  expect_identical(ymdhms(impute_time_min(nov, not_before = as.Date("2020-10-06"))), rbind(c(2020, 11, 1, 0, 0, 0)))
  # a fraction of a second in the bound is kept where the second is unknown
  expect_identical(
    ymdhms(impute_time_min(as.parttime("2020-11-30T23"), not_before = utc("2020-11-30 23:30:15.5"))),
    rbind(c(2020, 11, 30, 23, 30, 15.5))
  )
  # a known field is never changed: the 31st after 15 April is 31 May
  expect_identical(ymdhms(impute_time_min(parttime(2020, NA, 31), not_before = as.Date("2020-04-15"))), rbind(c(2020, 5, 31, 0, 0, 0)))
})

test_that("not_after moves the latest imputation to the bound where the value allows", {
  withr::local_options(parttime.assume_tz_offset = 0)
  nov <- as.parttime("2020-11")
  expect_identical(ymdhms(impute_time_max(nov, not_after = as.Date("2020-11-11"))), rbind(c(2020, 11, 11, 23, 59, 59)))
  expect_identical(ymdhms(impute_time_max(nov, not_after = utc("2020-11-11 10:00:30"))), rbind(c(2020, 11, 11, 10, 0, 30)))
  expect_identical(ymdhms(impute_time_max(nov, not_after = as.Date("2020-10-01"))), rbind(c(2020, 11, 30, 23, 59, 59)))
  # 29 February of an unknown year: the latest leap year not after the bound
  expect_identical(ymdhms(impute_time_max(parttime(NA, 2, 29), not_after = as.Date("2021-01-01"))), rbind(c(2020, 2, 29, 23, 59, 59)))
})

test_that("a bound gives an unknown year", {
  withr::local_options(parttime.assume_tz_offset = 0)
  expect_identical(ymdhms(impute_time_min(parttime(NA, 3, 1), not_before = as.Date("2020-02-10"))), rbind(c(2020, 3, 1, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_min(parttime(NA, 3, 1), not_before = as.Date("2020-03-10"))), rbind(c(2021, 3, 1, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_max(parttime(NA, 3), not_after = as.Date("2020-02-10"))), rbind(c(2019, 3, 31, 23, 59, 59)))
})

test_that("bounds keep the resolution of impute_date_*()", {
  withr::local_options(parttime.assume_tz_offset = 0)
  nov <- as.parttime("2020-11")
  expect_identical(ymdhms(impute_date_min(nov, not_before = utc("2020-11-11 10:00"))), rbind(c(2020, 11, 11, NA, NA, NA)))
  expect_identical(ymdhms(impute_date_max(nov, not_after = as.Date("2020-11-11"))), rbind(c(2020, 11, 11, NA, NA, NA)))
})

test_that("bounds recycle, and NA is no bound", {
  withr::local_options(parttime.assume_tz_offset = 0)
  x <- as.parttime(c("2020-11", "2020", NA))
  out <- impute_time_min(x, not_before = as.Date(c("2020-11-11", NA, "2020-01-01")))
  expect_identical(ymdhms(out), rbind(c(2020, 11, 11, 0, 0, 0), c(2020, 1, 1, 0, 0, 0), rep(NA, 6)))
  out <- impute_time_min(x[1:2], not_before = as.Date("2020-11-11"))
  expect_identical(ymdhms(out), rbind(c(2020, 11, 11, 0, 0, 0), c(2020, 11, 11, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_min(x[1], not_before = NA)), rbind(c(2020, 11, 1, 0, 0, 0)))
  expect_identical(
    ymdhms(impute_time_min(x[1], not_before = parttime(2020, 11, 20, 0, 0, 0, tzhour = 0))),
    rbind(c(2020, 11, 20, 0, 0, 0))
  )
})

test_that("a bound with an offset is met at the offset of the result", {
  withr::local_options(parttime.assume_tz_offset = NA)
  # an unknown offset is imputed as +14:00 for the minimum, and 10:00 UTC is
  # 00:00 on the 12th there
  out <- impute_time_min(as.parttime("2020-11"), not_before = utc("2020-11-11 10:00"))
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 11, 12, 0, 0, 0, 14))
  expect_identical(as.numeric(as.POSIXct(out)), as.numeric(utc("2020-11-11 10:00")))
  # a recorded offset is kept, and 00:30 UTC is 05:30 at +05:00
  out <- impute_time_min(as.parttime("2020-11-11T05+05:00"), not_before = utc("2020-11-11 00:30"))
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 11, 11, 5, 30, 0, 5))
  # a Date is a clock time at the offset of the result
  out <- impute_time_min(as.parttime("2020-11"), not_before = as.Date("2020-11-11"))
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 11, 11, 0, 0, 0, 14))
})

test_that("a bound must be a complete time", {
  x <- as.parttime("2020-11")
  expect_error(impute_time_min(x, not_before = "2020-11-11"), "it is character", class = "parttime_invalid_argument")
  expect_error(impute_time_min(x, not_before = as.parttime("2020-11-11")), "element 1 is not known to the second", class = "parttime_invalid_argument")
  expect_error(impute_time_max(x, not_after = 2020), class = "parttime_invalid_argument")
  expect_error(
    impute_time_min(as.parttime(c("2020", "2021", "2022")), not_before = as.Date(c("2020-01-01", "2020-01-02"))),
    "it has 2 values for 3 to impute", class = "parttime_invalid_argument"
  )
  # the bound an imputation does not move to is checked too
  expect_error(impute_time_min(x, not_after = "2020-11-11"), "`not_after` must be", class = "parttime_invalid_argument")
  expect_error(impute_date_max(x, not_before = 2020), "`not_before` must be", class = "parttime_invalid_argument")
  # impute_time() takes no bound
  expect_error(impute_time(x, "2000-01-01", not_before = as.Date("2020-01-01")), class = "parttime_invalid_argument")
})

test_that("the matrix method takes bounds too", {
  withr::local_options(parttime.assume_tz_offset = 0)
  m <- vctrs::field(as.parttime("2020-11"), "pttm_mat")
  out <- impute_time_min(m, not_before = as.Date("2020-11-11"))
  expect_identical(unname(out[1, 1:6]), c(2020, 11, 11, 0, 0, 0))
})

test_that("an unknown year imputed with its placeholder warns once per call, with the count", {
  withr::local_options(parttime.assume_tz_offset = 0)
  x <- c(parttime(NA, 3, 1), parttime(NA, 4), parttime(2020, 5), parttime(NA, NA, NA, 10), as.parttime(NA))
  expect_warning(impute_time_min(x), "^3 values were imputed with an unknown year", class = "parttime_impute_unknown_year")
  expect_warning(impute_date_max(x[1]), "^1 value was imputed with an unknown year", class = "parttime_impute_unknown_year")
  expect_warning(impute_time_mid(x[2]), class = "parttime_impute_unknown_year")
  w <- testthat::capture_warnings(impute_time_min(x))
  expect_length(w, 1L)
  # a known year, a missing value, impute_time() and up_to give no warning
  expect_no_warning(impute_time_min(x[c(3, 5)]))
  expect_no_warning(impute_time(x, "2000-01-01T00:00:00"))
  expect_no_warning(impute_date(x, year = 2000))
  expect_no_warning(impute_time_min(x, up_to = "month"))
  # a bound that supplies the year gives no warning, one that does not does
  expect_no_warning(impute_time_min(x[1], not_before = as.Date("2020-02-10")))
  expect_no_warning(impute_time_max(x[1], not_after = as.Date("2020-02-10")))
  expect_no_warning(impute_time_mid(x[2], not_before = as.Date("2020-02-10")))
  expect_warning(impute_time_min(x[1:2], not_before = as.Date(c("2020-02-10", NA))), "^1 value was", class = "parttime_impute_unknown_year")
  # not_after supplies the year of the middle too
  expect_no_warning(impute_time_mid(x[2], not_after = as.Date("2020-02-10")))
  # the placeholder is still given
  expect_identical(
    unname(vctrs::field(suppressWarnings(impute_time_min(x[1])), "pttm_mat")[1, 1:3]),
    c(0, 3, 1)
  )
})

test_that("parttime.as_error raises the unknown year as an error of the same class", {
  withr::local_options(parttime.as_error = "parttime_impute_unknown_year")
  expect_error(impute_date_min(parttime(NA, 3, 1)), "^1 value was imputed", class = "parttime_impute_unknown_year")
  withr::local_options(parttime.as_error = character(0))
  expect_warning(impute_date_min(parttime(NA, 3, 1)), class = "parttime_impute_unknown_year")
})

test_that("a parttime.as_error that names anything else fails, warning or not", {
  for (bad in list("something_else", c("parttime_impossible_date", "typo"), TRUE, NA_character_, 1)) {
    withr::local_options(parttime.as_error = bad)
    # nothing here would warn
    expect_error(impute_date_min(parttime(2020, 3, 1)), "`parttime.as_error` must be a character vector", class = "parttime_invalid_argument")
    expect_error(impute_time(parttime(2020), "2020-01-01"), class = "parttime_invalid_argument")
    expect_error(impute_time_mid(parttime(2020)), class = "parttime_invalid_argument")
    expect_error(as.parttime("2020-03-01"), class = "parttime_invalid_argument")
    expect_error(as.timespan("2020-03-01"), class = "parttime_invalid_argument")
  }
  withr::local_options(parttime.as_error = c("parttime_impossible_date", "typo"))
  expect_error(as.parttime("2020"), "it names \"typo\"", class = "parttime_invalid_argument")
})

test_that("a bound that is not finite is an error", {
  x <- parttime(2020)
  expect_error(impute_time_min(x, not_before = as.Date(Inf)), "is not finite", class = "parttime_invalid_argument")
  expect_error(impute_time_max(x, not_after = as.POSIXct(-Inf, tz = "UTC")), "is not finite", class = "parttime_invalid_argument")
})

test_that("an unknown field before a known one steps to the nearest it allows", {
  withr::local_options(parttime.assume_tz_offset = NA)
  mid_month <- parttime(2001, NA, 15, tzhour = NA)
  # the 15th on or after 20 March is 15 April, and on or before 10 March is
  # 15 February
  expect_identical(ymdhms(impute_time_min(mid_month, tz = 0, not_before = as.Date("2001-03-20"))), rbind(c(2001, 4, 15, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_max(mid_month, tz = 0, not_after = as.Date("2001-03-10"))), rbind(c(2001, 2, 15, 23, 59, 59)))
  # no 15th of 2001 is after 20 December or before 10 January: the bound is
  # set aside
  expect_identical(ymdhms(impute_time_min(mid_month, tz = 0, not_before = as.Date("2001-12-20"))), rbind(c(2001, 1, 15, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_max(mid_month, tz = 0, not_after = as.Date("2001-01-10"))), rbind(c(2001, 12, 15, 23, 59, 59)))
  # an unknown hour before a known minute
  half_past <- parttime(2001, 6, 15, NA, 30, tzhour = NA)
  expect_identical(ymdhms(impute_time_min(half_past, tz = 0, not_before = utc("2001-06-15 10:40"))), rbind(c(2001, 6, 15, 11, 30, 0)))
  expect_identical(ymdhms(impute_time_max(half_past, tz = 0, not_after = utc("2001-06-15 10:20"))), rbind(c(2001, 6, 15, 9, 30, 59)))
  # an unknown day before a known hour, and an unknown minute before a known
  # second
  ten <- parttime(2001, 6, NA, 10, tzhour = NA)
  expect_identical(ymdhms(impute_time_min(ten, tz = 0, not_before = utc("2001-06-15 12:00"))), rbind(c(2001, 6, 16, 10, 0, 0)))
  expect_identical(ymdhms(impute_time_max(ten, tz = 0, not_after = utc("2001-06-15 08:00"))), rbind(c(2001, 6, 14, 10, 59, 59)))
  half_minute <- parttime(2001, 6, 15, 10, NA, 30, tzhour = NA)
  expect_identical(ymdhms(impute_time_min(half_minute, tz = 0, not_before = utc("2001-06-15 10:20:40"))), rbind(c(2001, 6, 15, 10, 21, 30)))
  expect_identical(ymdhms(impute_time_max(half_minute, tz = 0, not_after = utc("2001-06-15 10:20:10"))), rbind(c(2001, 6, 15, 10, 19, 30)))
})

test_that("the minimum and the maximum take both bounds", {
  withr::local_options(parttime.assume_tz_offset = 0)
  lo <- as.Date("2020-12-06")
  hi <- as.Date("2020-12-15")
  x <- as.parttime(c("2020-12", "2020", "2020-11", "2021-01", "2020-12-10", NA))
  # a value with no time within a bound sets that bound aside
  expect_identical(
    as.character(impute_date_min(x, not_before = lo, not_after = hi)),
    c("2020-12-06", "2020-12-06", "2020-11-01", "2021-01-01", "2020-12-10", NA)
  )
  expect_identical(
    as.character(impute_date_max(x, not_before = lo, not_after = hi)),
    c("2020-12-15", "2020-12-15", "2020-11-30", "2021-01-31", "2020-12-10", NA)
  )
  # a bound in the middle of a day, on both sides
  expect_identical(
    ymdhms(impute_time_min(x[5], not_before = utc("2020-12-10 08:00"), not_after = utc("2020-12-10 09:00"))),
    rbind(c(2020, 12, 10, 8, 0, 0))
  )
  expect_identical(
    ymdhms(impute_time_max(x[5], not_before = utc("2020-12-10 08:00"), not_after = utc("2020-12-10 09:00"))),
    rbind(c(2020, 12, 10, 9, 0, 0))
  )
})

test_that("the other bound alone does not move the minimum or the maximum", {
  withr::local_options(parttime.assume_tz_offset = 0)
  x <- as.parttime(c("2020-12", "2019"))
  expect_identical(impute_time_min(x, not_after = as.Date("2020-12-15")), impute_time_min(x))
  expect_identical(impute_time_max(x, not_before = as.Date("2020-12-15")), impute_time_max(x))
  # nor does it give an unknown year
  expect_warning(
    out <- impute_date_min(parttime(NA, 3, 1), not_after = as.Date("2020-02-10")),
    class = "parttime_impute_unknown_year"
  )
  expect_identical(as.character(out), "0000-03-01")
  expect_warning(
    out <- impute_date_max(parttime(NA, 3, 1), not_before = as.Date("2020-02-10")),
    class = "parttime_impute_unknown_year"
  )
  expect_identical(as.character(out), "9999-03-01")
})

test_that("bounds each met alone but not together are both set aside", {
  withr::local_options(parttime.assume_tz_offset = 0)
  lo <- as.Date("2019-05-10")
  hi <- as.Date("2019-05-20")
  seventh <- parttime(2019, NA, 7)
  expect_identical(ymdhms(impute_time_min(seventh, not_before = lo, not_after = hi)), rbind(c(2019, 1, 7, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_max(seventh, not_before = lo, not_after = hi)), rbind(c(2019, 12, 7, 23, 59, 59)))
  # met together by another day
  twelfth <- parttime(2019, NA, 12)
  expect_identical(ymdhms(impute_time_min(twelfth, not_before = lo, not_after = hi)), rbind(c(2019, 5, 12, 0, 0, 0)))
  expect_identical(ymdhms(impute_time_max(twelfth, not_before = lo, not_after = hi)), rbind(c(2019, 5, 12, 23, 59, 59)))
  # where one is not met alone, the other is kept: no 7th of 2019 is after 10
  # December or before 2 January
  expect_identical(
    ymdhms(impute_time_min(seventh, not_before = as.Date("2018-12-20"), not_after = as.Date("2019-01-02"))),
    rbind(c(2019, 1, 7, 0, 0, 0))
  )
  expect_identical(
    ymdhms(impute_time_max(seventh, not_before = as.Date("2019-12-10"), not_after = as.Date("2019-12-20"))),
    rbind(c(2019, 12, 7, 23, 59, 59))
  )
  # the bounds so set aside give an unknown year its placeholder
  expect_warning(
    out <- impute_date_min(parttime(NA, 3, 1), not_before = as.Date("2019-05-10"), not_after = as.Date("2019-05-20")),
    "meets together are set aside",
    class = "parttime_impute_unknown_year"
  )
  expect_identical(as.character(out), "0000-03-01")
})

test_that("a not_before later than its not_after is an error for the minimum and the maximum", {
  x <- as.parttime(c("2020-12", "2020-12"))
  lo <- as.Date(c("2020-12-06", "2020-12-16"))
  for (impute in list(impute_time_min, impute_time_max, impute_date_min, impute_date_max)) {
    expect_error(
      impute(x, not_before = lo, not_after = as.Date("2020-12-15")),
      "later than `not_after` for 1 value, the first element 2",
      class = "parttime_invalid_argument"
    )
  }
})

test_that("the bounded minimum and maximum are the least and greatest within the bounds", {
  withr::local_options(parttime.assume_tz_offset = 0)
  # every day of 2019 and 2020, against each value and pair of bounds
  days <- seq(as.Date("2019-01-01"), as.Date("2020-12-31"), by = 1)
  text <- format(days)
  values <- c("2019", "2019-05", "2020-02", "2019---07", "2020---31", "2019---29", "2020-05-15")
  recorded <- as.parttime(values, format = parse_cdisc_datetime)
  patterns <- c("^2019", "^2019-05", "^2020-02", "^2019-..-07", "^2020-..-31", "^2019-..-29", "^2020-05-15")
  ends <- as.Date(c("2018-12-01", "2019-05-10", "2019-05-20", "2019-12-30", "2020-02-29", "2020-05-15"))
  for (i in seq_along(ends)) for (j in seq(i, length(ends))) {
    low <- high <- character(length(values))
    for (k in seq_along(values)) {
      allowed <- days[grepl(patterns[[k]], text)]
      after <- allowed >= ends[[i]]
      before <- allowed <= ends[[j]]
      keep <- if (!any(after)) before else if (!any(before)) after else after & before
      if (!any(keep)) keep[] <- TRUE
      low[[k]] <- format(min(allowed[keep]))
      high[[k]] <- format(max(allowed[keep]))
    }
    expect_identical(as.character(impute_date_min(recorded, not_before = ends[[i]], not_after = ends[[j]])), low)
    expect_identical(as.character(impute_date_max(recorded, not_before = ends[[i]], not_after = ends[[j]])), high)
  }
})

test_that("a missing value takes its bound only when asked", {
  withr::local_options(parttime.assume_tz_offset = 0)
  x <- as.parttime(c("2020-11", NA, NA))
  bound <- as.POSIXct(c("2020-11-11 10:00", "2020-11-12 11:00", NA), tz = "UTC")
  kept <- rep(NA_real_, 6)
  expect_identical(ymdhms(impute_time_min(x, not_before = bound)), rbind(c(2020, 11, 11, 10, 0, 0), kept, kept, deparse.level = 0))
  # no warning of an unknown year, and no value without a bound
  expect_no_warning(low <- impute_time_min(x, not_before = bound, fill_missing = TRUE))
  expect_identical(ymdhms(low), rbind(c(2020, 11, 11, 10, 0, 0), c(2020, 11, 12, 11, 0, 0), kept, deparse.level = 0))
  expect_no_warning(high <- impute_time_max(x, not_after = bound, fill_missing = TRUE))
  expect_identical(ymdhms(high), rbind(c(2020, 11, 11, 10, 0, 0), c(2020, 11, 12, 11, 0, 0), kept, deparse.level = 0))
  # the offset is that of the values read from text, and a value left missing
  # has none
  expect_identical(unname(as.matrix(low)[, "tzhour"]), c(0, 0, NA))
  # a date, and every way of giving a missing value
  for (missing in list(NA, NA_character_, as.Date(NA), as.POSIXct(NA), parttime(NA))) {
    expect_identical(as.character(impute_date_min(missing, not_before = as.Date("2020-11-11"), fill_missing = TRUE)), "2020-11-11")
    expect_identical(as.character(impute_date_max(missing, not_after = as.Date("2020-11-11"), fill_missing = TRUE)), "2020-11-11")
  }
  expect_identical(length(impute_date_min(x[0], fill_missing = TRUE)), 0L)
})

test_that("a missing value is filled only from the bound the imputation moves to", {
  withr::local_options(parttime.assume_tz_offset = 0)
  x <- as.parttime(NA)
  lo <- as.Date("2020-11-11")
  hi <- as.Date("2020-11-20")
  expect_identical(as.character(impute_date_min(x, not_after = hi, fill_missing = TRUE)), NA_character_)
  expect_identical(as.character(impute_date_max(x, not_before = lo, fill_missing = TRUE)), NA_character_)
  for (impute in list(impute_time_min, impute_time_max, impute_time_mid)) {
    expect_no_warning(out <- impute(x, fill_missing = TRUE))
    expect_identical(unname(vctrs::field(out, "pttm_mat")), matrix(NA_real_, 1, 7))
  }
  expect_identical(as.character(impute_date_min(x, not_before = lo, not_after = hi, fill_missing = TRUE)), "2020-11-11")
  expect_identical(as.character(impute_date_max(x, not_before = lo, not_after = hi, fill_missing = TRUE)), "2020-11-20")
  # the middle of the year of the bound, moved into the bounds
  expect_identical(as.character(impute_date_mid(x, not_before = as.Date("2019-02-01"), fill_missing = TRUE)), "2019-07-02")
  expect_identical(as.character(impute_date_mid(x, not_after = as.Date("2019-02-01"), fill_missing = TRUE)), "2019-02-01")
  expect_identical(as.character(impute_date_mid(x, not_before = lo, not_after = hi, fill_missing = TRUE)), "2020-11-11")
})

test_that("a missing value is filled only where the year may be imputed", {
  withr::local_options(parttime.assume_tz_offset = 0)
  lo <- as.Date("2020-11-11")
  expect_identical(as.character(impute_date_min(NA, not_before = lo, up_to = "month", fill_missing = TRUE)), NA_character_)
  expect_identical(as.character(impute_date_min(NA, not_before = lo, up_to = "year", fill_missing = TRUE)), "2020-11-11")
  # res stops the fields that are filled
  expect_identical(as.character(impute_time_min(NA, not_before = lo, res = "month", fill_missing = TRUE)), "2020-11")
})

test_that("a filled value with no assumed offset takes that of tz", {
  withr::local_options(parttime.assume_tz_offset = NA)
  bound <- utc("2020-06-11 10:00")
  out <- impute_time_min(NA, not_before = bound, fill_missing = TRUE)
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 6, 12, 0, 0, 0, 14))
  expect_identical(as.numeric(as.POSIXct(out)), as.numeric(bound))
  out <- impute_time_max(NA, tz = "America/New_York", not_after = bound, fill_missing = TRUE)
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 6, 11, 6, 0, 0, -4))
  # a value left partial keeps an unknown offset, as any other does
  out <- impute_date_min(NA, tz = 0, not_before = bound, fill_missing = TRUE)
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 6, 11, NA, NA, NA, NA))
  # an assumed offset comes first, as for text
  withr::local_options(parttime.assume_tz_offset = -240)
  out <- impute_time_min(NA, not_before = bound, fill_missing = TRUE)
  expect_identical(unname(vctrs::field(out, "pttm_mat")[1, ]), c(2020, 6, 11, 6, 0, 0, -4))
})

test_that("fill_missing takes the matrix method, and only TRUE or FALSE", {
  withr::local_options(parttime.assume_tz_offset = 0)
  m <- vctrs::field(as.parttime(c("2020-11", NA)), "pttm_mat")
  out <- impute_time_min(m, not_before = as.Date("2020-11-11"), fill_missing = TRUE)
  expect_identical(unname(out), rbind(c(2020, 11, 11, 0, 0, 0, 0), c(2020, 11, 11, 0, 0, 0, 0)))
  for (bad in list(NA, "yes", c(TRUE, FALSE), 1)) {
    expect_error(impute_time_min(NA, fill_missing = bad), "`fill_missing` must be TRUE or FALSE", class = "parttime_invalid_argument")
  }
})
