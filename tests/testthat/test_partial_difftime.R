pdtm_fields <- function(x) {
  list(
    lower = vctrs::field(x, "lower"),
    upper = vctrs::field(x, "upper"),
    lower_inclusive = vctrs::field(x, "lower_inclusive"),
    upper_inclusive = vctrs::field(x, "upper_inclusive")
  )
}

expect_pdtm <- function(x, lower, upper, lower_inclusive, upper_inclusive, units = NULL) {
  expect_s3_class(x, "partial_difftime")
  expect_identical(
    pdtm_fields(x),
    list(
      lower = lower, upper = upper,
      lower_inclusive = lower_inclusive, upper_inclusive = upper_inclusive
    )
  )
  if (!is.null(units)) expect_identical(units(x), units)
}

hours <- 3600
days <- 86400

test_that("the differences of the design's examples are exact", {
  expect_pdtm(
    as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:30:00"),
    1.5 * hours, 1.5 * hours, TRUE, TRUE, "hours"
  )
  expect_pdtm(
    as.parttime("2020-03") - as.parttime("2020-02-15"),
    14 * days, 46 * days, FALSE, FALSE, "days"
  )
  expect_pdtm(
    as.parttime("2020") - as.parttime("2019"),
    0, 731 * days, FALSE, FALSE, "days"
  )
  expect_pdtm(
    parttime(NA, 3, 1) - as.parttime("2020"),
    -Inf, Inf, FALSE, FALSE, "secs"
  )
  # a time known to the minute is a minute long
  expect_pdtm(
    as.parttime("2020-03-04T10:00") - as.parttime("2020-03-04T08:30"),
    89 * 60, 91 * 60, FALSE, FALSE, "hours"
  )
})

test_that("an unknown offset is read at the assumed offset, or over -12:00 to +14:00 where none is assumed", {
  day <- parttime(2020, 3, 4, tzhour = NA)
  midnight <- as.parttime("2020-03-04T00:00:00Z")
  expect_pdtm(day - midnight, 0, 24 * hours, TRUE, FALSE, "days")
  expect_pdtm(midnight - day, -24 * hours, 0, FALSE, TRUE, "days")

  withr::with_options(list(parttime.assume_tz_offset = "+0530"), {
    expect_pdtm(day - midnight, -5.5 * hours, 18.5 * hours, TRUE, FALSE, "hours")
  })
  withr::with_options(list(parttime.assume_tz_offset = NA), {
    expect_pdtm(day - midnight, -14 * hours, 36 * hours, TRUE, FALSE, "hours")
    expect_pdtm(midnight - day, -36 * hours, 14 * hours, FALSE, TRUE, "hours")
    # a known offset is kept
    expect_pdtm(
      parttime(2020, 3, 4, tzhour = 2) - midnight,
      -2 * hours, 22 * hours, TRUE, FALSE, "hours"
    )
    # text read with no offset assumed has an unknown offset too
    expect_pdtm(
      as.parttime("2020-03-04") - as.parttime("2020-03-04"),
      -50 * hours, 50 * hours, FALSE, FALSE, "days"
    )
  })
  # the comparisons widen an unknown offset whatever the option says
  expect_identical(as.logical(day < midnight), NA)
})

test_that("an unknown year leaves the difference unbounded on its side", {
  expect_pdtm(
    parttime(NA, 3, 1, tzhour = 0) - as.parttime("2020-01-01T00:00:00Z"),
    -Inf, Inf, FALSE, FALSE
  )
  expect_pdtm(
    as.parttime("2020-01-01T00:00:00Z") - as.timespan(timespan("2019", NA)),
    -Inf, 365 * days, FALSE, TRUE
  )
  expect_pdtm(
    as.timespan(timespan("2019", NA)) - as.parttime("2020-01-01T00:00:00Z"),
    -365 * days, Inf, TRUE, FALSE
  )
  expect_identical(format(parttime(NA, 3, 1) - as.parttime("2020")), "(.., ..) secs")
  expect_identical(
    format(as.parttime("2020-01-01T00:00:00Z") - as.timespan(timespan("2019", NA))),
    "(.., 365] days"
  )
})

test_that("a missing value on either side gives a missing difference", {
  d <- as.parttime(c("2020", NA, "2020")) - as.parttime(c(NA, "2019", "2019"))
  expect_pdtm(
    d, c(NA, NA, 0), c(NA, NA, 731 * days), c(NA, NA, FALSE), c(NA, NA, FALSE), "days"
  )
  expect_identical(is.na(d), c(TRUE, TRUE, FALSE))
  expect_identical(format(d), c(NA, NA, "(0, 731) days"))
  expect_identical(is.na(as.parttime("2020") - NA), TRUE)
  expect_identical(is.na(NA - as.parttime("2020")), TRUE)
})

test_that("a value missing a field between known ones gives the hull of its times", {
  expect_pdtm(
    parttime(2019, NA, 7) - as.parttime("2019-01-01T00:00:00"),
    6 * days, 341 * days, TRUE, FALSE, "days"
  )
})

test_that("an end is included where both times it is made from are", {
  closed <- timespan("2020-01-01T00:00:00", "2020-01-02T00:00:00", c(TRUE, TRUE))
  open <- timespan("2020-01-01T00:00:00", "2020-01-02T00:00:00", c(FALSE, FALSE))
  t0 <- as.parttime("2020-01-01T00:00:00")
  expect_pdtm(closed - t0, 0, days, TRUE, TRUE)
  expect_pdtm(open - t0, 0, days, FALSE, FALSE)
  expect_pdtm(t0 - closed, -days, 0, TRUE, TRUE)
  expect_pdtm(closed - open, -days, days, FALSE, FALSE)
  expect_identical(format(closed - t0), "[0, 1] days")
  expect_identical(format(t0 - open), "(-1, 0) days")
})

test_that("a Date, a POSIXct or text on either side of a partial time is read as one", {
  x <- as.parttime("2020-03")
  expect_pdtm(as.Date("2020-03-10") - x, -22 * days, 10 * days, FALSE, FALSE, "days")
  expect_pdtm(x - as.Date("2020-02-01"), 28 * days, 60 * days, FALSE, FALSE, "days")
  expect_pdtm(
    x - as.POSIXct("2020-02-01", tz = "UTC"), 29 * days, 60 * days, TRUE, FALSE, "days"
  )
  expect_pdtm(
    as.POSIXct("2020-04-01", tz = "UTC") - x, 0, 31 * days, FALSE, TRUE, "days"
  )
  expect_pdtm("2020-03" - as.parttime("2020-01"), 29 * days, 91 * days, FALSE, FALSE)
  expect_pdtm(x - "2020-01", 29 * days, 91 * days, FALSE, FALSE)
})

test_that("timespans subtract by the times they hold", {
  expect_pdtm(as.timespan("2020") - as.parttime("2019"), 0, 731 * days, FALSE, FALSE)
  expect_pdtm(as.parttime("2020") - as.timespan("2019"), 0, 731 * days, FALSE, FALSE)
  expect_pdtm(
    timespan("2019", "2021") - as.timespan("2018"), 0, 1096 * days, FALSE, FALSE
  )
  # beside a timespan only a timespan or a partial time is subtracted
  expect_error(as.timespan("2020") - as.Date("2019-01-01"), class = "parttime_undefined_op")
  expect_error("2019" - as.timespan("2020"), class = "parttime_undefined_op")
})

test_that("the two sides recycle, and a length of zero gives a length of zero", {
  d <- as.parttime(c("2020", "2021")) - as.parttime("2020")
  expect_pdtm(d, c(-366, 0) * days, c(366, 731) * days, c(FALSE, FALSE), c(FALSE, FALSE))
  empty <- as.parttime(character(0)) - as.parttime("2020")
  expect_pdtm(empty, double(), double(), logical(), logical(), "secs")
  expect_identical(format(empty), character())
  expect_identical(as.numeric(empty), cbind(lower = double(), upper = double()))
  expect_identical(lower(empty), as.difftime(double(), units = "secs"))
  expect_identical(as.difftime(empty), as.difftime(double(), units = "secs"))
  expect_error(
    as.parttime(c("2020", "2021")) - as.parttime(c("2020", "2021", "2022")),
    class = "vctrs_error_incompatible_size"
  )
})

# every instant at a step of `by` seconds from `from` to `to`, of which each
# is kept where its UTC text in `format` is `value`
instants <- function(from, to, by, format, value) {
  t <- seq(as.POSIXct(from, tz = "UTC"), as.POSIXct(to, tz = "UTC"), by = by)
  as.numeric(t[format(t, format, tz = "UTC") == value])
}

test_that("the bounds are the least and the greatest of the differences of the times enumerated", {
  # a month less a day, by the hour
  a <- instants("2020-01-20", "2020-03-10", 3600, "%Y-%m", "2020-02")
  b <- instants("2020-01-20", "2020-03-10", 3600, "%Y-%m-%d", "2020-01-31")
  diffs <- outer(a, b, "-")
  d <- as.parttime("2020-02") - as.parttime("2020-01-31")
  # the ends are excluded: each is an hour beyond the differences enumerated
  expect_identical(min(diffs), vctrs::field(d, "lower") + 3600)
  expect_identical(max(diffs), vctrs::field(d, "upper") - 3600)
  expect_identical(pdtm_fields(d)[3:4], list(lower_inclusive = FALSE, upper_inclusive = FALSE))

  # an hour less a minute, by the second
  a <- instants("2020-02-03 09:00", "2020-02-03 12:00", 1, "%Y-%m-%dT%H", "2020-02-03T10")
  b <- instants("2020-02-03 08:00", "2020-02-03 09:00", 1, "%Y-%m-%dT%H:%M", "2020-02-03T08:30")
  diffs <- outer(a, b, "-")
  d <- as.parttime("2020-02-03T10") - as.parttime("2020-02-03T08:30")
  expect_identical(min(diffs), vctrs::field(d, "lower") + 1)
  expect_identical(max(diffs), vctrs::field(d, "upper") - 1)

  # a day at an unknown offset, -12:00 to +14:00, less a known time
  withr::with_options(list(parttime.assume_tz_offset = NA), {
    local <- instants("2020-03-04", "2020-03-04 23:00", 3600, "%Y", "2020")
    a <- as.vector(outer(local, (-12:14) * 3600, "-"))
    b <- as.numeric(as.POSIXct("2020-03-04", tz = "UTC"))
    d <- parttime(2020, 3, 4, tzhour = NA) - as.parttime("2020-03-04T00:00:00Z")
    # the start of the day, at +14:00, is included; the end, at -12:00, is not
    expect_identical(min(a - b), vctrs::field(d, "lower"))
    expect_identical(max(a - b), vctrs::field(d, "upper") - 3600)
  })
})

test_that("a partial difftime prints in one unit for the vector", {
  x <- as.parttime(c("2020-03-04T10:00:00", "2020-03", "2020"))
  y <- as.parttime(c("2020-03-04T08:30:00", "2020-02-15", "2019"))
  d <- x - y
  expect_identical(units(d), "hours")
  expect_identical(format(d), c("1.5 hours", "(336, 1104) hours", "(0, 17544) hours"))
  # a subset keeps the unit of its vector
  expect_identical(format(d[2]), "(336, 1104) hours")
  expect_identical(format(x[2] - y[2]), "(14, 46) days")
  expect_identical(
    capture.output(print(x[2:3] - y[2:3])),
    c("<partial_difftime<days>[2]>", "[1] (14, 46) days (0, 731) days")
  )
  expect_identical(capture.output(print(d[0])), "<partial_difftime<hours>[0]>")
  expect_identical(vctrs::vec_ptype_abbr(d), "pdtm")
  expect_identical(vctrs::vec_ptype_full(d), "partial_difftime<hours>")
  expect_identical(format(d[1], digits = 1), "1.5 hours")
  expect_identical(format(as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:00:20")), "1.994444 hours")
  expect_identical(as.character(d), format(d))
  expect_identical(
    capture.output(print(data.frame(d = d[1:2]))),
    c("                  d", "1         1.5 hours", "2 (336, 1104) hours")
  )
})

test_that("units() reads and sets the unit, and as.numeric() gives both ends in it", {
  d <- as.parttime(c("2020-03", "2020-03-04T10:00:00")) -
    as.parttime(c("2020-02-15", "2020-03-04T08:30:00"))
  units(d) <- "weeks"
  expect_identical(units(d), "weeks")
  expect_identical(format(d), c("(2, 6.571429) weeks", "0.008928571 weeks"))
  expect_identical(
    as.numeric(d, units = "days"),
    cbind(lower = c(14, 0.0625), upper = c(46, 0.0625))
  )
  expect_identical(as.numeric(d)[, "lower"], c(2, 0.0625 / 7))
  expect_identical(as.double(d, units = "secs")[, "upper"], c(46 * days, 1.5 * hours))
  for (u in c("secs", "mins", "hours", "days", "weeks")) {
    units(d) <- u
    expect_identical(units(d), u)
  }
  expect_identical(pdtm_fields(d)$lower, c(14 * days, 1.5 * hours))

  units_msg <- "must be one of \"secs\", \"mins\", \"hours\", \"days\" and \"weeks\"."
  expect_error(units(d) <- "years", paste("`value`", units_msg), fixed = TRUE, class = "parttime_invalid_argument")
  expect_error(units(d) <- c("days", "secs"), class = "parttime_invalid_argument")
  expect_error(units(d) <- NA, class = "parttime_invalid_argument")
  expect_error(as.numeric(d, units = "auto"), paste("`units`", units_msg), fixed = TRUE, class = "parttime_invalid_argument")
  expect_error(as.numeric(d, "days", 2), "`as.numeric()` of a partial_difftime takes no other argument.", fixed = TRUE, class = "parttime_invalid_argument")
})

test_that("lower() and upper() give difftimes, and as.difftime() the exact value", {
  d <- as.parttime(c("2020-03", "2020-03-04T10:00:00", NA)) -
    as.parttime(c("2020-02-15", "2020-03-04T08:30:00", "2020"))
  units(d) <- "days"
  expect_identical(lower(d), as.difftime(c(14, 0.0625, NA), units = "days"))
  expect_identical(upper(d), as.difftime(c(46, 0.0625, NA), units = "days"))
  expect_identical(lower(parttime(NA, 3, 1) - as.parttime("2020")), as.difftime(-Inf, units = "secs"))
  expect_identical(as.difftime(d[2:3]), as.difftime(c(0.0625, NA), units = "days"))
  expect_identical(lubridate::as.difftime(d[2]), as.difftime(0.0625, units = "days"))
  expect_error(
    as.difftime(d),
    paste0(
      "1 of 3 values is a range of differences, not one, and cannot be a ",
      "difftime; the first is element 1, (14, 46) days.  Use `lower()` or ",
      "`upper()` for an end of the range."
    ),
    fixed = TRUE, class = "parttime_inexact_difftime"
  )
  expect_error(as.difftime(c(d, d)), "^2 of 6 values are ranges", class = "parttime_inexact_difftime")
  expect_error(lower(d, 1), "`lower()` of a partial_difftime takes no other argument.", fixed = TRUE, class = "parttime_invalid_argument")
  expect_error(upper(d, units = "days"), "`upper()` of a partial_difftime", fixed = TRUE, class = "parttime_invalid_argument")
  expect_error(as.difftime(d[2], units = "secs"), "`as.difftime()` of a partial_difftime", fixed = TRUE, class = "parttime_invalid_argument")
  # a number or a difftime is still for base's as.difftime()
  expect_identical(as.difftime(5, units = "mins"), base::as.difftime(5, units = "mins"))
})

test_that("comparisons with a difftime or a partial difftime are uncertain where the ranges allow", {
  d <- as.parttime(c("2020-03", "2020-03-04T10:00:00", "2020", NA)) -
    as.parttime(c("2020-02-15", "2020-03-04T08:30:00", "2019", "2020"))
  month <- as.difftime(30, units = "days")
  expect_s3_class(d < month, "partial_time_logical")
  expect_identical(as.logical(d < month), c(NA, TRUE, NA, NA))
  expect_identical(possibly(d < month), c(TRUE, TRUE, TRUE, NA))
  expect_identical(definitely(d < month), c(FALSE, TRUE, FALSE, NA))
  expect_identical(as.logical(month > d), c(NA, TRUE, NA, NA))
  expect_identical(as.logical(d > as.difftime(14, units = "days")), c(TRUE, FALSE, NA, NA))
  expect_identical(as.logical(d >= as.difftime(46, units = "days")), c(FALSE, FALSE, NA, NA))
  expect_identical(as.logical(d <= as.difftime(14, units = "days")), c(FALSE, TRUE, NA, NA))
  expect_identical(as.logical(d == as.difftime(1.5, units = "hours")), c(FALSE, TRUE, NA, NA))
  expect_identical(as.logical(d != as.difftime(90, units = "mins")), c(TRUE, FALSE, NA, NA))
  expect_identical(as.logical(d == as.difftime(800, units = "days")), c(FALSE, FALSE, FALSE, NA))
  expect_identical(as.logical(d == as.difftime(20, units = "days")), c(NA, FALSE, NA, NA))
  expect_identical(as.logical(d == as.difftime(NA_real_, units = "days")), rep(NA, 4))

  # an end that is excluded settles a comparison at it
  open <- as.parttime("2020-03") - as.parttime("2020-02-15")
  at_14 <- as.difftime(14, units = "days")
  at_46 <- as.difftime(46, units = "days")
  expect_identical(as.logical(c(open > at_14, open >= at_14, open < at_46, open <= at_46)), rep(TRUE, 4))
  expect_identical(as.logical(c(open <= at_14, open < at_14, open >= at_46, open > at_46)), rep(FALSE, 4))
  expect_identical(as.logical(c(open == at_14, open == at_46, open != at_46)), c(FALSE, FALSE, TRUE))
  closed <- timespan("2020-01-01T00:00:00", "2020-01-15T00:00:00", c(TRUE, TRUE)) -
    as.parttime("2020-01-01T00:00:00")
  expect_identical(as.logical(c(closed >= at_14, closed > at_14, closed < at_14, closed <= at_14)), c(NA, FALSE, NA, TRUE))
  expect_identical(as.logical(c(closed == at_14, closed != at_14)), c(NA, NA))

  # two partial difftimes compare by their ranges
  expect_identical(as.logical(d[2] < d[1]), TRUE)
  expect_identical(as.logical(d[1] < d[3]), NA)
  expect_identical(as.logical(d[2] == d[2]), TRUE)
  expect_identical(as.logical(d[1] == d[1]), NA)
  # an unbounded difference is never settled against a finite one
  forever <- parttime(NA, 3, 1) - as.parttime("2020")
  expect_identical(as.logical(c(forever < month, forever > month, forever == month)), c(NA, NA, NA))
  # recycling, and length 0
  expect_identical(as.logical(d[1:2] > as.difftime(c(1, 2), units = "hours")), c(TRUE, FALSE))
  expect_identical(as.logical(d[0] < month), logical())
  expect_error(d[1:2] < as.difftime(1:3, units = "days"), class = "vctrs_error_incompatible_size")
})

test_that("a difftime compared with a partial difftime must be finite", {
  d <- as.parttime("2020") - as.parttime("2019")
  for (v in c(Inf, -Inf, NaN)) {
    expect_error(
      d < as.difftime(v, units = "secs"),
      "A difftime compared with a partial_difftime must be finite or `NA`.",
      fixed = TRUE, class = "parttime_invalid_argument"
    )
  }
})

test_that("arithmetic and comparison with other types are not defined", {
  d <- as.parttime(c("2020-03", "2020")) - as.parttime("2019")
  x <- as.parttime("2020")
  msg <- function(op, a, b) sprintf("'%s' is not defined for \"%s\" and \"%s\" objects", op, a, b)
  withr::local_options(warn = 2)
  for (op in c("+", "-", "*", "/", "^", "%%", "%/%", "&", "|")) {
    expect_error(do.call(op, list(d, d)), msg(op, "partial_difftime", "partial_difftime"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(d, 2)), msg(op, "partial_difftime", "numeric"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(d, as.difftime(1, units = "days"))), msg(op, "partial_difftime", "difftime"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(x, d)), msg(op, "partial_time", "partial_difftime"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(d, x)), msg(op, "partial_difftime", "partial_time"), fixed = TRUE, class = "parttime_undefined_op")
  }
  for (op in c("==", "!=", "<", "<=", ">", ">=")) {
    expect_error(do.call(op, list(d, 1)), msg(op, "partial_difftime", "numeric"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(1, d)), msg(op, "numeric", "partial_difftime"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(d, x)), msg(op, "partial_difftime", "partial_time"), fixed = TRUE, class = "parttime_undefined_op")
    expect_error(do.call(op, list(d, "1 day")), msg(op, "partial_difftime", "character"), fixed = TRUE, class = "parttime_undefined_op")
  }
  for (op in c("-", "+", "!")) {
    expect_error(do.call(op, list(d)), sprintf("unary '%s' is not defined for \"partial_difftime\" objects", op), fixed = TRUE, class = "parttime_undefined_op")
  }
  expect_error(x - 1, msg("-", "partial_time", "numeric"), fixed = TRUE, class = "parttime_undefined_op")
  expect_error(x - as.difftime(1, units = "days"), msg("-", "partial_time", "difftime"), fixed = TRUE, class = "parttime_undefined_op")
})

test_that("a partial difftime has no order", {
  d <- as.parttime(c("2020-03", "2020")) - as.parttime("2019")
  unordered <- function(fn) {
    paste0(
      "`", fn, "()` cannot order partial difftimes, which can overlap; order ",
      "them by `lower()` or `upper()`."
    )
  }
  expect_error(sort(d), unordered("xtfrm"), fixed = TRUE, class = "parttime_timespan_unsupported")
  expect_error(order(d), unordered("xtfrm"), fixed = TRUE, class = "parttime_timespan_unsupported")
  expect_error(rank(d), unordered("rank"), fixed = TRUE, class = "parttime_timespan_unsupported")
  expect_error(vctrs::vec_order(d), unordered("vec_proxy_compare"), fixed = TRUE, class = "parttime_timespan_unsupported")
  for (fn in c("min", "max", "range")) {
    expect_error(do.call(fn, list(d)), unordered(fn), fixed = TRUE, class = "parttime_timespan_unsupported")
  }
  exact <- as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:30:00")
  for (fn in c("pmin", "pmax")) {
    expect_error(do.call(fn, list(d, exact)), unordered(fn), fixed = TRUE, class = "parttime_timespan_unsupported")
    expect_error(do.call(fn, list(exact, d)), unordered(fn), fixed = TRUE, class = "parttime_timespan_unsupported")
  }
  # timespans keep their own message
  expect_error(min(as.timespan("2020")), "order them by `start()` or `end()`.", fixed = TRUE, class = "parttime_timespan_unsupported")
})

test_that("c(), subsetting, rep() and unique() work through the record", {
  a <- as.parttime("2020-03") - as.parttime("2020-02-15")
  b <- as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:30:00")
  ab <- c(a, b)
  expect_identical(units(ab), "days")
  expect_identical(units(c(b, a)), "hours")
  expect_identical(pdtm_fields(ab)$lower, c(14 * days, 1.5 * hours))
  expect_identical(pdtm_fields(c(b, a))$upper, c(1.5 * hours, 46 * days))
  expect_identical(pdtm_fields(ab[2]), pdtm_fields(b))
  expect_identical(units(ab[2]), "days")
  expect_identical(pdtm_fields(rep(a, 3))$upper, rep(46 * days, 3))
  expect_identical(length(unique(c(a, b, a, b))), 2L)
  expect_identical(format(unique(c(a, b, a))), c("(14, 46) days", "0.0625 days"))
  expect_identical(vctrs::vec_ptype2(a, b), vctrs::vec_ptype(a))
  expect_identical(units(vctrs::vec_cast(b, a)), "days")
  expect_identical(is_partial_difftime(a), TRUE)
  expect_identical(is_partial_difftime(as.difftime(1, units = "days")), FALSE)
  expect_error(c(a, as.difftime(1, units = "days")), class = "vctrs_error_incompatible_type")
})

test_that("a fraction of a second is subtracted to the microsecond", {
  P <- as.parttime
  d <- P("2020-01-01T00:00:00.3") - P("2020-01-01T00:00:00.2")
  expect_pdtm(d, 0.1, 0.1, TRUE, TRUE, "secs")
  tenth <- as.difftime(0.1, units = "secs")
  expect_identical(as.logical(c(d == tenth, d >= tenth, d <= tenth, d > tenth)), c(TRUE, TRUE, TRUE, FALSE))
  expect_identical(format(P("2020-01-01T00:00:00.001") - P("2020-01-01T00:00:00")), "0.001 secs")
  # every difference of milliseconds is the exact one, decades from 1970
  ms <- c(0, 1, 7, 99, 123, 500, 999, 59999)
  text <- sprintf("2050-06-01T10:%02d:%06.3f", ms %/% 60000, (ms %% 60000) / 1000)
  pairs <- expand.grid(i = seq_along(ms), j = seq_along(ms))
  d <- P(text[pairs$i]) - P(text[pairs$j])
  expect_identical(vctrs::field(d, "lower"), (ms[pairs$i] - ms[pairs$j]) / 1000)
  expect_identical(
    as.logical(d == as.difftime((ms[pairs$i] - ms[pairs$j]) / 1000, units = "secs")),
    rep(TRUE, nrow(pairs))
  )
})

test_that("a timespan whose end is before its start is the one time it starts at", {
  backwards <- timespan("2019-06", "2019")
  d <- backwards - as.parttime("2019-01-01T00:00:00")
  expect_pdtm(d, 151 * days, 151 * days, TRUE, TRUE, "days")
  ten <- as.difftime(10, units = "days")
  expect_identical(as.logical(c(d < ten, d > ten)), c(FALSE, TRUE))
  # as an empty timespan, [t, t), is
  t0 <- as.parttime("2020-01-01T00:00:00")
  expect_pdtm(timespan(t0, t0) - t0, 0, 0, TRUE, TRUE, "secs")
  expect_pdtm(t0 - timespan(t0, t0), 0, 0, TRUE, TRUE, "secs")
})

test_that("diff() of fewer values than it steps over gives no partial difftime", {
  for (x in list(as.parttime("2020"), as.parttime(character(0)))) {
    expect_pdtm(diff(x), double(), double(), logical(), logical(), "secs")
  }
  expect_pdtm(diff(as.parttime(c("2020", "2021")), lag = 2), double(), double(), logical(), logical(), "secs")
  # a second difference subtracts partial difftimes, however few the values
  undefined <- "'-' is not defined for \"partial_difftime\" and \"partial_difftime\" objects"
  expect_error(diff(as.parttime(c("2019", "2020", "2021")), differences = 2), undefined, fixed = TRUE, class = "parttime_undefined_op")
  expect_error(diff(as.parttime("2020"), differences = 2), undefined, fixed = TRUE, class = "parttime_undefined_op")
})

test_that("c() takes the unit of the first vector with a bound", {
  m <- as.parttime("2020-03") - as.parttime("2020-02-15")
  b <- as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:30:00")
  missing <- as.parttime("2020") - as.parttime(NA)
  forever <- parttime(NA, 3, 1) - as.parttime("2020")
  expect_identical(units(missing), "secs")
  expect_identical(format(c(missing, m)), c(NA, "(14, 46) days"))
  expect_identical(format(c(forever, m)), c("(.., ..) days", "(14, 46) days"))
  expect_identical(format(c(missing, b, m)), c(NA, "1.5 hours", "(336, 1104) hours"))
  expect_identical(units(c(m, missing)), "days")
  expect_identical(units(c(missing, forever)), "secs")
  expect_identical(pdtm_fields(c(missing, m))$lower, c(NA, 14 * days))
})

test_that("no operator is defined with a lubridate Period, Duration or Interval, in either order", {
  d <- as.parttime("2020") - as.parttime("2019")
  others <- list(
    Period = lubridate::days(1),
    Duration = lubridate::ddays(1),
    Interval = lubridate::interval(
      as.POSIXct("2020-01-01", tz = "UTC"), as.POSIXct("2020-02-01", tz = "UTC")
    )
  )
  ops <- c("+", "-", "*", "/", "^", "%%", "%/%", "==", "!=", "<", "<=", ">", ">=", "&", "|")
  withr::local_options(warn = 2)
  for (type in names(others)) {
    for (op in ops) {
      expect_error(
        do.call(op, list(d, others[[type]])),
        sprintf("'%s' is not defined for \"partial_difftime\" and \"%s\" objects", op, type),
        fixed = TRUE, class = "parttime_undefined_op", info = paste("pdtm", op, type)
      )
      expect_error(
        do.call(op, list(others[[type]], d)),
        sprintf("'%s' is not defined for \"%s\" and \"partial_difftime\" objects", op, type),
        fixed = TRUE, class = "parttime_undefined_op", info = paste(type, op, "pdtm")
      )
    }
  }
})
