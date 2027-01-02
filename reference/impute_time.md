# Impute a partial time object with a timestamp or specific fields

Impute a partial time object with a timestamp or specific fields

## Usage

``` r
impute_time(x, time, tz, ...)

impute_date(x, time, ..., res = "day")

impute_time_min(
  x,
  tz = "+1400",
  ...,
  res = NULL,
  up_to = "year",
  not_before = NULL
)

impute_date_min(x, ..., res = "day")

impute_time_max(
  x,
  tz = "-1200",
  ...,
  res = NULL,
  up_to = "year",
  not_after = NULL
)

impute_date_max(x, ..., res = "day")

impute_time_mid(
  x,
  tz = "GMT",
  ...,
  res = NULL,
  up_to = "year",
  not_before = NULL,
  not_after = NULL
)

impute_date_mid(x, ..., res = "day")

# Default S3 method
impute_time(x, time, tz = "GMT", ...)

# S3 method for class 'POSIXt'
impute_time(x, time, tz = "GMT", ...)

# S3 method for class 'partial_time'
impute_time(x, time, tz = "GMT", ..., res = NULL, up_to = "year")
```

## Arguments

- x:

  a datetime-like object to impute

- time:

  the time to impute from: a `partial_time`, or a value that
  [`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
  converts to one, such as text, a `Date` or a `POSIXct`. A `POSIXct`
  gives its time of day and its own UTC offset, and a `Date` gives a
  date only. Text with no offset takes the assumed one, as any value
  read from text does (see
  [parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md)).

- tz:

  the UTC offset to impute where neither `x` nor `time` has one: a
  number of minutes, text among `"UTC"`, `"GMT"`, `"Z"`, `"+HHMM"`,
  `"+HH:MM"` and `"+HH"`, a time zone name among
  [`OlsonNames()`](https://rdrr.io/r/base/timezones.html), or `NA` to
  leave the offset unknown; one value, or one for each value of `x`, in
  which names, offsets and `NA` may be mixed. An offset is read as the
  option `parttime.assume_tz_offset` is (see
  [parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md)).
  A value given a zone takes the offset that the zone has at the value's
  imputed local date-time, so that New York gives -04:00 in June 2001
  and -05:00 in January. A value read from text has the assumed offset,
  UTC by default, so it takes a zone only where that option is `NA`. A
  local time that the zone skips, as its clocks are put forward, takes
  the offset after the change; one it shows twice, as they are put back,
  gets an unknown offset, since either is possible. The zone is read to
  the second and the offset written to the minute, truncated, so a local
  time shown twice by offsets a few seconds apart, as in a change of
  local mean time, gets an unknown offset too. Text or numbers of
  another class, such as `I("+0530")`, are read as their values; a
  factor, a date or a date-time is an error. Text that is neither an
  offset nor a zone name, such as a misspelt name, is an error of class
  `parttime_invalid_argument`. When `res` stops before the offset, the
  offset of `time` is set aside and `tz` is imputed in its place. An
  offset is imputed only into a value that imputation leaves complete to
  the second: a value left with an unknown field, as `impute_date()`
  leaves the time of day, keeps an unknown offset unknown. A recorded
  offset is always kept.

- ...:

  for `impute_time()` and `impute_date()` with no `time`, named fields
  to impute: any of "year", "month", "day", "hour", "min", "sec" and
  "tzhour". A field given with a `time`, and any argument that is not a
  field, named or not, is an error of class `parttime_invalid_argument`,
  as is `impute_time()` given neither a `time` nor a field. The
  `impute_time_min()`, `impute_time_max()` and `impute_time_mid()`
  families impute from their own time, so a `time`, a field or any other
  argument given to them in `...` is an error of the same class; use
  `impute_time()` to impute given fields.

- res:

  the last field to impute: one of `"year"`, `"month"`, `"day"`,
  `"hour"`, `"min"`, `"sec"` and `"tzhour"`, or `NULL` to impute every
  field, which `"tzhour"` does too. Anything else is an error. For the
  `impute_date` family of functions, defaults to `"day"`, or `NULL`
  otherwise.

- up_to:

  the coarsest field to impute: one of `"year"` (the default, which
  imputes every field), `"month"`, `"day"`, `"hour"`, `"minute"` and
  `"second"`. A value with an unknown field coarser than `up_to` is not
  imputed and gives `NA`: `impute_date_min(x, up_to = "day")` imputes
  only the day, and gives `NA` where the year or the month is unknown.
  [`coarsest_unknown()`](https://humanpred.github.io/parttime/reference/coarsest_unknown.md)
  says which field each value would be imputed from.

- not_before, not_after:

  bounds on the time imputed: `impute_time_min()` gives the earliest
  time that the known fields of a value allow and that is not before
  `not_before`, `impute_time_max()` the latest that is not after
  `not_after`, and `impute_time_mid()` takes both (see Details). A bound
  never changes a known field: where no time the value allows meets it,
  the bound is set aside and the value is imputed as without one. Each
  is a `POSIXct`, a `Date` or a `partial_time` known to the second,
  recycled to the length of `x`, and `NA` (or `NULL`, the default) is no
  bound; anything else is an error of class `parttime_invalid_argument`.
  A bound with a UTC offset is a moment, met at the offset the result
  has: its own, or `tz` where it has none. A bound with no offset, such
  as a `Date`, is a clock time at that offset; a `Date` is the start of
  its day as `not_before` and its last second as `not_after`. A bound
  that is not finite is an error of class `parttime_invalid_argument`.

## Value

a new `partial_time` with specified fields imputed by values provided by
the imputation `time`

## Details

`impute_time_min()` and `impute_time_max()` give the earliest and the
latest time a value can denote. Where the offset of a value is unknown
they impute the offset at which a clock time comes first, +14:00, and
last, -12:00. `impute_time_mid()` imputes UTC there.

`impute_time_mid()` gives the time nearest the middle of the timespan a
value denotes
([`as.timespan()`](https://humanpred.github.io/parttime/reference/as.timespan.md))
that has every field the value knows, the earlier of two that are as
near: `"2019"` gives 2 July 2019 at 12:00, `"2019-02"` 15 February at
00:00, and a known date its noon. An unknown year is the year 0000, as
for `impute_time_min()`, and the middle is taken within it. With
`not_before` or `not_after`, the middle is first moved into the bounds,
and the result is the time nearest it that the value allows within them.
A bound supplies an unknown year to the middle as it does to the minimum
and the maximum, and the middle is then taken in that year: 1 March of
an unknown year, not before 10 February 2020, is 1 March 2020 at 12:00.

Where both bounds are given:

- a `not_before` later than the `not_after` of the same value, both read
  at the value's offset, is an error of class
  `parttime_invalid_argument`. With a time zone name in `tz`, bounds
  with an offset are compared as instants; where both fall in an hour
  the zone shows twice, the later instant may read the earlier clock
  time, and the value is then imputed between the two clock times, the
  earlier first;

- a bound that no time the value allows meets on its own is set aside,
  and the other is kept;

- where each is met on its own but no time the value allows meets both,
  such as `"2019---07"` (the 7th of an unknown month of 2019) between 10
  and 20 May 2019, both are set aside and the middle is imputed as
  without them.

A recorded day is never changed. Where the year or month that would be
imputed does not have it, `impute_time_min()` and `impute_time_max()`
take the earliest and the latest that does: the maximum of 29 February
of an unknown year is in 9996, as 9999 is not a leap year. The middle of
the 31st of an unknown month is 31 July, as the middle of a year is 2
July. With any other `time`, or fields given in `...`, the imputation
names a date that does not exist, which is an error of class
`parttime_impute_day_conflict`. A day that is imputed is still the last
of its month where the month is shorter.

With a bound, the imputation takes what the bound says where the value
allows it: `"2020-11"` imputed with `impute_time_min()` and `not_before`
at 10:00 on 11 November 2020 gives that time, and with `not_before` on 6
December gives 1 November, as no time in November is after it. A bound
gives an unknown year: 1 March of an unknown year, not before 10
February 2020, is 1 March 2020.

An unknown year that no bound supplies is given a placeholder: 0000 by
`impute_time_min()` and `impute_time_mid()`, and 9999 (9996 for 29
February) by `impute_time_max()`. These functions then raise one warning
of class `parttime_impute_unknown_year` that counts the values; the
option `parttime.as_error` makes it an error (see
[parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md)).
A value that `up_to` leaves `NA`, and `impute_time()` with a `time` of
its own, give no warning.

## Examples

``` r
x <- as.parttime(c("2020-11", "2020-11-20"))
impute_time_min(x)
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2020-11-01 00:00:00" "2020-11-20 00:00:00" 
# a first dose given on 11 November: an event in November was not before it
impute_time_min(x, not_before = as.POSIXct("2020-11-11 10:00", tz = "UTC"))
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2020-11-11 10:00:00" "2020-11-20 00:00:00" 
impute_date_max(x, not_after = as.Date("2020-11-15"))
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2020-11-15" "2020-11-20" 

# an unknown year takes its year from the bound
impute_date_min(parttime(NA, 3, 1), not_before = as.Date("2020-02-10"))
#> <partial_time<YMDhmsZ>[1]> 
#> [1] "2020-03-01" 

# impute the day only, leaving NA where the month is unknown
impute_date_min(as.parttime(c("2020-11", "2020")), up_to = "day")
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2020-11-01" NA           

# a time zone name: each value with no offset takes the offset the zone
# has then (a value read from text takes the assumed offset, UTC unless
# the option parttime.assume_tz_offset says otherwise)
impute_time_mid(parttime(2001, c(6, 1), tzhour = NA), tz = "America/New_York")
#> <partial_time<YMDhms+tz>[2]> 
#> [1] "2001-06-16 00:00:00-04:00" "2001-01-16 12:00:00-05:00" 
```
