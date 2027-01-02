lubridate_others <- list(
  Period = lubridate::days(1),
  Duration = lubridate::ddays(1),
  Interval = lubridate::interval(
    as.POSIXct("2020-01-01", tz = "UTC"), as.POSIXct("2020-02-01", tz = "UTC")
  )
)
lubridate_ops <- c(
  "+", "-", "*", "/", "^", "%%", "%/%",
  "==", "!=", "<", "<=", ">", ">=",
  "&", "|"
)

test_that("no operator is defined between a parttime class and a lubridate class, in either order, but a partial_time plus or minus a Period", {
  values <- list(
    partial_time = as.parttime("2020-03-04T10:00:00"),
    timespan = as.timespan("2020"),
    partial_difftime = as.parttime("2020") - as.parttime("2019")
  )
  defined <- c("partial_time + Period", "Period + partial_time", "partial_time - Period")
  withr::local_options(warn = 2)
  for (cls in names(values)) {
    for (type in names(lubridate_others)) {
      for (op in lubridate_ops) {
        if (!paste(cls, op, type) %in% defined) {
          expect_error(
            do.call(op, list(values[[cls]], lubridate_others[[type]])),
            sprintf("'%s' is not defined for \"%s\" and \"%s\" objects", op, cls, type),
            fixed = TRUE, class = "parttime_undefined_op", info = paste(cls, op, type)
          )
        }
        if (!paste(type, op, cls) %in% defined) {
          expect_error(
            do.call(op, list(lubridate_others[[type]], values[[cls]])),
            sprintf("'%s' is not defined for \"%s\" and \"%s\" objects", op, type, cls),
            fixed = TRUE, class = "parttime_undefined_op", info = paste(type, op, cls)
          )
        }
      }
    }
  }
})

test_that("a partial_time plus or minus a Period still gives a partial_time", {
  x <- as.parttime(c("2020-03-04T10:00:00", "2020-02", NA))
  fields <- function(v) unname(vctrs::field(v, "pttm_mat"))
  expect_identical(
    fields(x + lubridate::days(1)),
    rbind(c(2020, 3, 5, 10, 0, 0, 0), c(2020, 2, NA, NA, NA, NA, 0), rep(NA, 7))
  )
  expect_identical(fields(lubridate::days(1) + x), fields(x + lubridate::days(1)))
  expect_identical(
    fields(x - lubridate::period(month = 1, hour = 12)),
    rbind(c(2020, 2, 3, 22, 0, 0, 0), c(2020, 1, NA, NA, NA, NA, 0), rep(NA, 7))
  )
})
