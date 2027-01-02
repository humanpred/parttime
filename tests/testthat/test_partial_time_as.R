test_that("as.character() writes each ISO 8601 form as extended ISO 8601 text", {
  withr::local_options(parttime.assume_tz_offset = 0)
  expect_silent({
    pttms <- as.parttime(iso8601_dates, warn = FALSE)
    pttms_chars <- as.character(pttms)
  })

  # the week dates are left to the tests of the parser
  week <- grepl("W", iso8601_dates)
  expect_identical(
    pttms_chars[!week],
    c(
      NA,
      "2001",
      "2002-03-04",
      "2003-04-05",  # day 95 of a common year
      "2006-07-08T09",
      "2007-08-09T10:11",
      # 0.2169 of a minute, which the parser resolves to the nanosecond
      "2008-09-10T11:12:13.014",
      "2009-10-11T12:13:14",
      "2010-11-12T13:14:15.016",
      "2011-12-13T14:15:16.017",  # UTC is the assumed offset, so it is left out
      "2012-01-14T15:16:17.018+07:00",
      "2013-02-15T16:17:18.019+07:30",
      "2014-03-16T17:18:19.02+08:00"
    )
  )
  expect_true(startsWith(pttms_chars[[5]], "2004"))
  expect_true(startsWith(pttms_chars[[6]], "2005"))

  back <- as.parttime(pttms_chars)
  expect_identical(
    unname(vctrs::field(back, "pttm_mat")),
    unname(vctrs::field(pttms, "pttm_mat"))
  )
})

test_that("as.parttime.character emits warnings when empty strings are converted to NA", {
  expect_warning(as.parttime(""), "could not be parsed")
  expect_warning(as.parttime("  "), "could not be parsed")
})

test_that("as.parttime.character emits warnings provides a sampling of unparsable formats", {
  expect_warning(
    as.parttime(c("2022", "2023", "Y13", "Y15", "1999-01")),
    "could not be parsed"
  )

  expect_warning(
    as.parttime(c("2022", "2023", "Y13", "Y15", "1999-01")),
    "Y13"  # first of Y## format is displayed as example
  )

  expect_warning(
    as.parttime(c("2022", "2023", "Y13", "Y15", "W3", "W5", "1999-01")),
    "Y13.*W3"  # first of each invalid format is displayed, Y## and W#
  )
})

test_that("as.parttime.character on.na respects character input options ", {
  expect_error(as.parttime(c("2022", "X13"), on.na = "error"))
  expect_warning(as.parttime(c("2022", "X13"), on.na = "warning"))
  expect_silent(as.parttime(c("2022", "X13"), on.na = "suppress"))
})

test_that("as.parttime.character on.na respects signaling function input options ", {
  expect_error(as.parttime(c("2022", "X13"), on.na = stop))
  expect_warning(as.parttime(c("2022", "X13"), on.na = warning))
})

test_that("as.parttime.character on.na respects NULL input options ", {
  expect_silent(as.parttime(c("2022", "X13"), on.na = NULL))
})

test_that("as.POSIXct can convert partial_time to representative posix time", {
  expect_silent({
    pttms <- as.parttime(iso8601_dates, warn = FALSE)
    pttms_ct <- as.POSIXct(pttms, warn = FALSE)
  })

  # expect that any date defined down to the day provides a valid POSIXct value
  expect_true(all(is.na(pttms_ct[is.na(pttms[, "day"])])))

  # expect that any date without day produces NA POSIXct value
  expect_true(all(!is.na(pttms_ct[!is.na(pttms[, "day"])])))
})

test_that("as.POSIXct can convert partial_time to representative posix time", {
  expect_silent({
    pttms <- as.parttime(iso8601_dates, warn = FALSE)
    pttms_ct <- as.POSIXlt(pttms, warn = FALSE)
  })

  # expect that any date defined down to the day provides a valid POSIXlt value
  expect_true(all(is.na(pttms_ct[is.na(pttms[, "day"])])))

  # expect that any date without day produces NA POSIXlt value
  expect_true(all(!is.na(pttms_ct[!is.na(pttms[, "day"])])))
})

test_that("text with a class of its own is read as plain text", {
  withr::local_options(parttime.assume_tz_offset = 0)
  # what sdtm.oak::create_iso8601() returns, attribute included
  oak <- structure(
    c("2019-03-04T10:30", "2019---07", NA),
    class = "iso8601",
    problems = data.frame(..i = 3L, ..var1 = "x")
  )
  x <- as.parttime(oak, format = parse_cdisc_datetime)
  expect_identical(x, as.parttime(c("2019-03-04T10:30", "2019---07", NA), format = parse_cdisc_datetime))
  expect_identical(as.character(x), c("2019-03-04T10:30", "2019---07", NA))

  # the default parser reports what it does not read, as for plain text
  expect_warning(y <- as.parttime(oak), class = "parttime_parse_failure")
  expect_identical(as.character(y), c("2019-03-04T10:30", NA, NA))

  march <- structure("2019-03", class = "iso8601")
  expect_identical(as.timespan(march), as.timespan("2019-03"))
  expect_true(definitely(as.parttime("2019-04") > march))
  expect_identical(as.parttime(I("2019-03")), as.parttime("2019-03"))
  expect_identical(as.parttime(oak[0]), as.parttime(character(0)))
  expect_identical(as.parttime(structure(NA_character_, class = "iso8601")), as.parttime(NA_character_))
})

test_that("a factor is not text, and is refused", {
  expect_error(as.parttime(factor("2019-03")), class = "vctrs_error_cast")
  expect_error(as.timespan(factor("2019-03")), class = "vctrs_error_cast")
})
