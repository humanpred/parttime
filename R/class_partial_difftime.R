#' @importFrom methods setClass
methods::setClass("partial_difftime")



#' The difference of two partial times
#'
#' Subtracting one `partial_time` from another gives a `partial_difftime`: the
#' range of every difference between a time that the first can denote and a
#' time that the second can denote.  It is kept as its least and its greatest
#' difference, in seconds, and whether each is included.
#'
#' @details
#' A `partial_time` denotes the times its timespan holds (see
#' [as.timespan()]): `"2020-03"` is any time from 1 March 2020 to the end of
#' the month.  `x - y` runs from the earliest time of `x` less the latest of
#' `y` to the latest of `x` less the earliest of `y`, and an end is included
#' where both times it is made from are: the end of a timespan is not, so
#' `as.parttime("2020-03") - as.parttime("2020-02-15")` is `(14, 46) days`, more
#' than 14 days and less than 46.  The difference of two complete times is
#' exact: it is one value, printed without brackets, such as `1.5 hours`.
#'
#' * A value whose year is unknown can be in any year, so the difference has
#'   no bound on that side, printed `..`: `parttime(NA, 3, 1) -
#'   as.parttime("2020")` is `(.., ..)`.
#' * A value with an unknown UTC offset is read at the assumed offset, the
#'   option `parttime.assume_tz_offset` (UTC by default; see
#'   [parttime_options]).  Only where that option is `NA` is the offset taken
#'   to be anything from -12:00 to +14:00, so that the day of 4 March 2020 at
#'   an unknown offset, less midnight UTC of that day, is `[0, 1) days` by
#'   default and `[-14, 36) hours` with the option `NA`.  The comparisons of
#'   partial times (see [Ops.partial_time()]) differ: they always take an
#'   unknown offset to be anything from -12:00 to +14:00.
#' * A value with a missing field between known ones, such as `"2019---07"`
#'   (the 7th of an unknown month), denotes separate days, and the difference
#'   is the range from the least to the greatest of them, which holds
#'   differences that no pair of its times gives.
#' * A missing value on either side gives a missing difference.
#' * A difference is kept to the microsecond: a fraction of a second is
#'   recorded in decimals, which a number holds only nearly, so that
#'   `"00:00:00.3"` less `"00:00:00.2"` is 0.1 seconds, as written.
#'
#' A `Date`, a `POSIXct` or text on either side of a `partial_time` is read
#' with [as.parttime()] first, as for the comparisons.  A timespan less a
#' timespan, or a timespan and a `partial_time`, is the difference of the
#' times they hold, by the same rule.  A timespan whose end is before its
#' start, such as `timespan("2019-06", "2019")`, or whose end is its start and
#' excluded, is the one time it starts at, as `==` reads it.
#'
#' A `partial_difftime` is printed in one unit for the vector, as a
#' [difftime()] is: the unit of its smallest difference that is neither zero
#' nor unbounded, by the rule of `difftime(units = "auto")`, until [units()]
#' sets another.  [c()] gives the unit of its first vector with a bound to the
#' whole result.  [diff()] of a partial time gives the partial difftimes of
#' its steps, and none where it has too few values.
#'
#' It compares with a `difftime` or another `partial_difftime` by `<`, `<=`,
#' `>`, `>=`, `==` and `!=`, which are `TRUE` when the relation holds for every
#' pair of differences the two allow, `FALSE` when it holds for none, and `NA`
#' otherwise, so that [definitely()] and [possibly()] apply.  A number has no
#' unit and is not compared, and nor is anything else.  A `partial_difftime`
#' has no order: [sort()], [order()], [rank()], [min()], [max()], [range()],
#' [pmin()] and [pmax()] are errors of class `parttime_timespan_unsupported`.  Arithmetic on it, and
#' adding it to a `partial_time`, is an error of class `parttime_undefined_op`.
#'
#' @param x a `partial_difftime`
#' @param value the unit to give `x`: one of `"secs"`, `"mins"`, `"hours"`,
#'   `"days"` and `"weeks"`
#' @param units the unit of the result, as for `value`; the unit of `x` by
#'   default
#' @param ... unused; an argument given here is an error of class
#'   `parttime_invalid_argument`
#'
#' @return `units()` gives the unit of `x`, and `units<-` `x` in the unit
#'   `value`.  `as.numeric()` gives a matrix with a row for each value and the
#'   columns `lower` and `upper`, in `units`.
#'
#' @examples
#' x <- as.parttime(c("2020-03-04T10:00:00", "2020-03", "2020"))
#' y <- as.parttime(c("2020-03-04T08:30:00", "2020-02-15", "2019"))
#' d <- x - y
#' d
#' units(d) <- "weeks"
#' d
#' as.numeric(d, units = "days")
#' lower(d)
#'
#' # an unknown offset is read at the assumed offset, UTC by default
#' day <- parttime(2020, 3, 4, tzhour = NA)
#' day - as.parttime("2020-03-04T00:00:00Z")
#' # with no offset assumed, it is anything from -12:00 to +14:00
#' old <- options(parttime.assume_tz_offset = NA)
#' day - as.parttime("2020-03-04T00:00:00Z")
#' options(old)
#'
#' # whether the difference is less than 30 days
#' d < as.difftime(30, units = "days")
#' possibly(d < as.difftime(30, units = "days"))
#'
#' @name partial_difftime
NULL



# A partial_difftime from the least and the greatest difference, in seconds,
# and whether each is included, in the unit `units`
new_partial_difftime <- function(lower = double(), upper = double(),
                                 lower_inclusive = logical(),
                                 upper_inclusive = logical(), units = "secs") {
  vctrs::new_rcrd(
    fields = list(
      lower = lower,
      upper = upper,
      lower_inclusive = lower_inclusive,
      upper_inclusive = upper_inclusive
    ),
    units = units,
    class = "partial_difftime"
  )
}

#' Test whether an object is a partial difftime
#'
#' @param x an object
#' @return `TRUE` when `x` is a `partial_difftime`, `FALSE` otherwise
#' @examples
#' is_partial_difftime(as.parttime("2020") - as.parttime("2019"))
#' @export
is_partial_difftime <- function(x) {
  inherits(x, "partial_difftime")
}



# The units a partial_difftime or a difftime can have, and their seconds
difftime_units <- c(secs = 1, mins = 60, hours = 3600, days = 86400, weeks = 604800)

check_difftime_units <- function(units, what) {
  if (!is.character(units) || length(units) != 1L || !units %in% names(difftime_units)) {
    stop(errorCondition(
      paste0("`", what, "` must be one of ", spoken_list(names(difftime_units)), "."),
      class = c("parttime_invalid_argument", "parttime_error"),
      call = NULL
    ))
  }
  units
}

check_no_dots <- function(dots, fn) {
  if (length(dots)) {
    stop(errorCondition(
      paste0("`", fn, "()` of a partial_difftime takes no other argument."),
      class = c("parttime_invalid_argument", "parttime_error"),
      call = NULL
    ))
  }
}

# The unit that `difftime(units = "auto")` chooses for the smallest of
# `seconds` that is neither zero nor unbounded, or seconds where there is none
auto_difftime_units <- function(seconds) {
  s <- abs(seconds[is.finite(seconds) & seconds != 0])
  if (!length(s)) return("secs")
  units(difftime(.POSIXct(min(s), tz = "UTC"), .POSIXct(0, tz = "UTC"), units = "auto"))
}



# The difference `e1 - e2` of two partial times, timespans or values read as
# partial times, or `NULL` where an operand is none of these (see
# span_operand())
subtract_times <- function(e1, e2) {
  s1 <- span_operand(e1, e2)
  s2 <- span_operand(e2, e1)
  if (is.null(s1) || is.null(s2)) return(NULL)

  operands <- vctrs::vec_recycle_common(s1 = s1, s2 = s2)
  a <- span_instants(operands$s1)
  b <- span_instants(operands$s2)

  lower <- instant_difference(a$lower, b$upper)
  upper <- instant_difference(a$upper, b$lower)
  lower_inclusive <- a$lower_inclusive & b$upper_inclusive
  upper_inclusive <- a$upper_inclusive & b$lower_inclusive
  na <- a$na | b$na
  lower[na] <- NA_real_
  upper[na] <- NA_real_
  lower_inclusive[na] <- NA
  upper_inclusive[na] <- NA

  new_partial_difftime(
    lower, upper, lower_inclusive, upper_inclusive,
    units = auto_difftime_units(c(lower, upper))
  )
}

# `e1 - e2` (see subtract_times()), or the error that `-` is not defined for
# their classes
subtract_or_stop <- function(e1, e2) {
  out <- subtract_times(e1, e2)
  if (is.null(out)) stop_undefined_op("-", e1, e2)
  out
}

# `x` as a timespan, to subtract: a timespan as it is, and a partial time, or
# what a comparison reads as one, as its timespan.  Beside a timespan only a
# timespan or a partial time is.  `NULL` where `x` is none of these.
span_operand <- function(x, other) {
  if (is_timespan(x)) return(x)
  if (is_timespan(other) && !is.partial_time(x)) return(NULL)
  x <- comparable_parttime(x)
  if (is.null(x)) NULL else as.timespan(x)
}

# The earliest and the latest instant of each timespan (see bound_instant()),
# whether each is included, and whether the timespan is missing.  A bound
# whose offset is unknown is read at the assumed offset, or, where that is NA,
# at +14:00 for the start and -12:00 for the end, as complete_timespan() reads
# it; an unbounded end is -Inf or Inf.  An end before the start, or at it and
# excluded, is read at the start, as `==` and the comparisons by field read it
# (see latest_in_span()), so that the timespan is the one time it starts at.
span_instants <- function(span) {
  na <- is.na(span)
  open <- open_ends(span)
  assumed <- assumed_tz_offset()
  if (!is.na(assumed)) {
    arr <- vctrs::field(span, "tmspn_arr")
    for (bound in c("lb", "ub")) {
      arr[is.na(arr[, "tzhour", bound]), "tzhour", bound] <- assumed / 60
    }
    vctrs::field(span, "tmspn_arr") <- arr
  }
  done <- vctrs::field(complete_timespan(span), "tmspn_arr")

  lower <- bound_instant(done, "lb")
  upper <- bound_instant(done, "ub")
  lower_inclusive <- unname(done[, "inclusive", "lb"] == 1)
  upper_inclusive <- unname(done[, "inclusive", "ub"] == 1)
  lower$whole[open$below] <- -Inf
  lower$frac[open$below] <- 0
  upper$whole[open$above] <- Inf
  upper$frac[open$above] <- 0
  lower_inclusive[open$below] <- FALSE
  upper_inclusive[open$above] <- FALSE

  gap <- instant_difference(upper, lower)
  at_start <- which(gap < 0 | (gap == 0 & !upper_inclusive))
  upper$whole[at_start] <- lower$whole[at_start]
  upper$frac[at_start] <- lower$frac[at_start]
  lower_inclusive[at_start] <- TRUE
  upper_inclusive[at_start] <- TRUE

  list(
    lower = lower, upper = upper,
    lower_inclusive = lower_inclusive, upper_inclusive = upper_inclusive,
    na = na
  )
}

# The instant of the bound `bound` of each completed timespan array, from
# 1970-01-01 00:00 UTC, as its whole seconds and the fraction of a second
# after them, kept apart so that a difference of two keeps the fraction to
# the precision it was recorded with (see instant_difference())
bound_instant <- function(arr, bound) {
  m <- extract(arr, , datetime_parts, bound, drop = 3)
  sec <- m[, "sec"]
  m[, "sec"] <- floor(sec)
  list(
    whole = unname(clock_seconds(m[, clock_fields, drop = FALSE]) - offset_minutes(m[, "tzhour"]) * 60),
    frac = unname(sec - m[, "sec"])
  )
}

# The seconds from the instant `b` to the instant `a` (see bound_instant()),
# to the microsecond: the fractions of a second are recorded in decimals,
# which a double holds only nearly, so that 0.3 - 0.2 is not 0.1 until it is
# rounded
instant_difference <- function(a, b) {
  round_microseconds((a$whole - b$whole) + (a$frac - b$frac))
}

round_microseconds <- function(seconds) {
  round(seconds, 6L)
}



#' @rdname partial_difftime
#' @param lag,differences as for [diff()]; a `differences` above 1 subtracts
#'   partial difftimes, which is an error of class `parttime_undefined_op`
#' @export
diff.partial_time <- function(x, lag = 1L, differences = 1L, ...) {
  out <- NextMethod()
  # diff.default() gives `x[0]` where `x` has too few values to subtract
  if (is.partial_time(out)) {
    if (differences > 1L) {
      stop_undefined_op("-", new_partial_difftime(), new_partial_difftime())
    }
    out <- new_partial_difftime()
  }
  out
}



#' @rdname partial_difftime
#' @export
units.partial_difftime <- function(x) {
  attr(x, "units")
}

#' @rdname partial_difftime
#' @export
`units<-.partial_difftime` <- function(x, value) {
  attr(x, "units") <- check_difftime_units(value, "value")
  x
}

#' @rdname partial_difftime
#' @export
as.double.partial_difftime <- function(x, units = attr(x, "units"), ...) {
  check_no_dots(list(...), "as.numeric")
  scale <- difftime_units[[check_difftime_units(units, "units")]]
  cbind(
    lower = vctrs::field(x, "lower") / scale,
    upper = vctrs::field(x, "upper") / scale
  )
}



#' The least and the greatest of a partial difftime
#'
#' @param x a `partial_difftime`
#' @param ... unused; an argument given here is an error of class
#'   `parttime_invalid_argument`
#'
#' @return `lower()` and `upper()` give a [difftime()] in the unit of `x`: the
#'   least and the greatest difference that `x` allows, `-Inf` or `Inf` where
#'   it has no bound.  Whether each is included is not kept.
#'
#' @examples
#' d <- as.parttime("2020-03") - as.parttime("2020-02-15")
#' lower(d)
#' upper(d)
#' @export
lower <- function(x, ...) {
  UseMethod("lower")
}

#' @rdname lower
#' @export
upper <- function(x, ...) {
  UseMethod("upper")
}

#' @rdname lower
#' @export
lower.partial_difftime <- function(x, ...) {
  check_no_dots(list(...), "lower")
  seconds_difftime(vctrs::field(x, "lower"), units(x))
}

#' @rdname lower
#' @export
upper.partial_difftime <- function(x, ...) {
  check_no_dots(list(...), "upper")
  seconds_difftime(vctrs::field(x, "upper"), units(x))
}

# A difftime of `seconds`, in the unit `units`
seconds_difftime <- function(seconds, units) {
  out <- as.difftime(seconds, units = "secs")
  units(out) <- units
  out
}



#' The exact value of a partial difftime
#'
#' @param tim a `partial_difftime`
#' @param ... unused; an argument given here is an error of class
#'   `parttime_invalid_argument`
#'
#' @return a [difftime()] in the unit of `tim`, where every value of `tim` is
#'   one difference or missing.  A value that is a range of differences is an
#'   error of class `parttime_inexact_difftime`; [lower()] and [upper()] give
#'   its ends.
#'
#' @examples
#' as.difftime(as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:30:00"))
#'
#' @importMethodsFrom lubridate as.difftime
#' @export
methods::setMethod(
  "as.difftime",
  methods::signature("partial_difftime"),
  function(tim, ...) as_exact_difftime(tim, ...)
)

# A partial_difftime has no operator with a lubridate Period, Duration or
# Interval.  Without these methods lubridate's own methods, for any class on
# the other side, are reached first, and they stop with untyped errors that
# differ by operator and order.
for (lubridate_class in c("Period", "Duration", "Interval")) {
  for (group in c("Arith", "Compare", "Logic")) {
    methods::setMethod(
      group,
      methods::signature("partial_difftime", lubridate_class),
      function(e1, e2) stop_undefined_op(.Generic, e1, e2)
    )
    methods::setMethod(
      group,
      methods::signature(lubridate_class, "partial_difftime"),
      function(e1, e2) stop_undefined_op(.Generic, e1, e2)
    )
  }
}
rm(lubridate_class, group)

as_exact_difftime <- function(tim, ...) {
  check_no_dots(list(...), "as.difftime")
  lo <- vctrs::field(tim, "lower")
  inexact <- which(!is.na(lo) & lo != vctrs::field(tim, "upper"))
  if (length(inexact)) {
    stop(errorCondition(
      paste0(
        length(inexact), " of ", length(tim), " values ",
        if (length(inexact) > 1L) "are ranges" else "is a range",
        " of differences, not one, and cannot be a difftime; the first is ",
        "element ", inexact[[1L]], ", ", format(tim[inexact[[1L]]]),
        ".  Use `lower()` or `upper()` for an end of the range."
      ),
      class = c("parttime_inexact_difftime", "parttime_error"),
      call = NULL
    ))
  }
  seconds_difftime(lo, units(tim))
}



#' @rdname partial_difftime
#' @export
format.partial_difftime <- function(x, ...) {
  if (!length(x)) return(character())
  values <- as.numeric(x)
  text <- matrix(
    ifelse(is.finite(values), format_difftime_number(values), ".."),
    ncol = 2L
  )
  lo_inc <- vctrs::field(x, "lower_inclusive")
  up_inc <- vctrs::field(x, "upper_inclusive")
  exact <- !is.na(values[, 1L]) &
    vctrs::field(x, "lower") == vctrs::field(x, "upper")
  out <- ifelse(
    exact, text[, 1L],
    paste0(
      ifelse(lo_inc, "[", "("), text[, 1L], ", ", text[, 2L],
      ifelse(up_inc, "]", ")")
    )
  )
  out <- paste(out, units(x))
  out[is.na(values[, 1L])] <- NA_character_
  out
}

#' @rdname partial_difftime
#' @export
as.character.partial_difftime <- function(x, ...) {
  format(x)
}

# each of `x` written with up to seven significant digits, as `print()` does
format_difftime_number <- function(x) {
  vapply(x, format, character(1L), digits = 7L)
}

#' @exportS3Method vctrs::obj_print_data partial_difftime
obj_print_data.partial_difftime <- function(x, ...) {
  if (!length(x)) return(invisible(x))
  print(format(x), quote = FALSE)
  invisible(x)
}

#' @importFrom vctrs vec_ptype_abbr
#' @exportS3Method vctrs::vec_ptype_abbr partial_difftime
vec_ptype_abbr.partial_difftime <- function(x, ..., prefix_named, suffix_shape) {
  "pdtm"
}

#' @importFrom vctrs vec_ptype_full
#' @exportS3Method vctrs::vec_ptype_full partial_difftime
vec_ptype_full.partial_difftime <- function(x, ...) {
  paste0("partial_difftime<", units(x), ">")
}

#' @exportS3Method vctrs::vec_ptype2 partial_difftime.partial_difftime
vec_ptype2.partial_difftime.partial_difftime <- function(x, y, ...) {
  new_partial_difftime(units = units(x))
}

#' @rdname partial_difftime
#' @export
c.partial_difftime <- function(...) {
  # vctrs sees only empty prototypes when it chooses the unit, so the unit is
  # chosen here: that of the first vector with a bound, as a vector that is
  # all unbounded or missing has no unit of its own
  args <- list(...)
  pdtm <- vapply(args, is_partial_difftime, logical(1L))
  bounded <- pdtm & vapply(args, has_unit_bound, logical(1L))
  if (any(bounded)) {
    to <- units(args[[which(bounded)[[1L]]]])
    for (i in which(pdtm)) units(args[[i]]) <- to
  }
  do.call(vctrs::vec_c, args)
}

# whether `x` is a partial_difftime with a finite bound
has_unit_bound <- function(x) {
  is_partial_difftime(x) &&
    any(is.finite(c(vctrs::field(x, "lower"), vctrs::field(x, "upper"))))
}

#' @exportS3Method vctrs::vec_cast partial_difftime.partial_difftime
vec_cast.partial_difftime.partial_difftime <- function(x, to, ...) {
  units(x) <- units(to)
  x
}



#' @export
chooseOpsMethod.partial_difftime <- function(x, y, mx, my, cl, reverse) {
  TRUE
}

#' Comparison of partial difftimes
#'
#' @param e1,e2 a `partial_difftime` and a `partial_difftime` or a
#'   [difftime()]
#'
#' @details
#' A comparison is `TRUE` when it holds for every pair of differences the two
#' sides allow, `FALSE` when it holds for none, and `NA` otherwise; a missing
#' value on either side gives `NA`.  [definitely()] and [possibly()] read the
#' result.  `x == y` is `TRUE` only where both are one and the same
#' difference.  The sides are recycled to a common length by the rules of
#' [vctrs::vec_recycle_common()].  A `difftime` that is not finite is an error
#' of class `parttime_invalid_argument`.  Any other operator, and any other
#' type on the other side, a number included, is an error of class
#' `parttime_undefined_op`.
#'
#' @return a logical vector that [definitely()] and [possibly()] read
#'
#' @examples
#' d <- as.parttime("2020-03") - as.parttime("2020-02-15")
#' d < as.difftime(30, units = "days")
#' definitely(d > as.difftime(2, units = "weeks"))
#'
#' @export
Ops.partial_difftime <- function(e1, e2) {
  # rank() orders an object by comparing its elements in base's `.gt()`, and
  # pmin() and pmax() by comparing them directly
  caller <- sys.function(sys.parent())
  callers <- c(rank = ".gt", pmin = "pmin", pmax = "pmax")
  for (fn in names(callers)) {
    if (identical(caller, get(callers[[fn]], envir = baseenv()))) {
      stop_unordered(fn, "partial difftimes")
    }
  }
  if (missing(e2)) stop_undefined_op(.Generic, e1)
  if (!.Generic %in% comparison_generics) stop_undefined_op(.Generic, e1, e2)

  x1 <- comparable_difftime(e1)
  x2 <- comparable_difftime(e2)
  if (is.null(x1) || is.null(x2)) stop_undefined_op(.Generic, e1, e2)

  operands <- vctrs::vec_recycle_common(x1 = x1, x2 = x2)
  compare_difftimes(.Generic, operands$x1, operands$x2)
}

# `x` as a partial_difftime to compare, or `NULL` where it is neither a
# partial_difftime nor a difftime
comparable_difftime <- function(x) {
  if (is_partial_difftime(x)) return(x)
  if (!inherits(x, "difftime")) return(NULL)
  seconds <- as.numeric(x, units = "secs")
  if (any(is.infinite(seconds) | is.nan(seconds))) {
    stop(errorCondition(
      "A difftime compared with a partial_difftime must be finite or `NA`.",
      class = c("parttime_invalid_argument", "parttime_error"),
      call = NULL
    ))
  }
  inclusive <- !is.na(seconds)
  inclusive[!inclusive] <- NA
  new_partial_difftime(seconds, seconds, inclusive, inclusive)
}

# The comparison `generic` of two partial_difftimes of one length, by the
# range of `e1 - e2`: TRUE where every difference in it answers TRUE, FALSE
# where every one answers FALSE, and NA otherwise
compare_difftimes <- function(generic, e1, e2) {
  lo <- round_microseconds(vctrs::field(e1, "lower") - vctrs::field(e2, "upper"))
  hi <- round_microseconds(vctrs::field(e1, "upper") - vctrs::field(e2, "lower"))
  lo_inc <- vctrs::field(e1, "lower_inclusive") & vctrs::field(e2, "upper_inclusive")
  hi_inc <- vctrs::field(e1, "upper_inclusive") & vctrs::field(e2, "lower_inclusive")

  # whether every difference is below zero, at most zero, and so on
  below <- hi < 0 | (hi == 0 & !hi_inc)
  above <- lo > 0 | (lo == 0 & !lo_inc)
  at_most <- hi <= 0
  at_least <- lo >= 0
  zero <- lo == 0 & hi == 0

  answer <- switch(
    generic,
    "<" = ifelse(below, TRUE, ifelse(at_least, FALSE, NA)),
    "<=" = ifelse(at_most, TRUE, ifelse(above, FALSE, NA)),
    ">" = ifelse(above, TRUE, ifelse(at_most, FALSE, NA)),
    ">=" = ifelse(at_least, TRUE, ifelse(below, FALSE, NA)),
    "==" = ifelse(zero, TRUE, ifelse(below | above, FALSE, NA)),
    "!=" = ifelse(zero, FALSE, ifelse(below | above, TRUE, NA))
  )
  na <- is.na(lo)
  answer[na] <- NA
  # a first column that is NA only where a value is missing, so that
  # definitely() and possibly() tell a missing value from an uncertain one
  parttime_logical(cbind(na = ifelse(na, NA, FALSE), difference = answer))
}



#' @export
xtfrm.partial_difftime <- function(x) {
  stop_unordered("xtfrm", "partial difftimes")
}

#' @exportS3Method vctrs::vec_proxy_compare partial_difftime
vec_proxy_compare.partial_difftime <- function(x, ...) {
  stop_unordered("vec_proxy_compare", "partial difftimes")
}

#' @export
min.partial_difftime <- function(x, ..., na.rm = FALSE) {
  stop_unordered("min", "partial difftimes")
}

#' @export
max.partial_difftime <- function(x, ..., na.rm = FALSE) {
  stop_unordered("max", "partial difftimes")
}

#' @export
range.partial_difftime <- function(x, ..., na.rm = FALSE) {
  stop_unordered("range", "partial difftimes")
}
