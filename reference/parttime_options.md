# Options that parttime reads

parttime reads three options. None is set when the package loads: an
option that is unset takes the default given here.

## `parttime.assume_tz_offset`

The UTC offset given to a value that was recorded without one, such as
`"2019-07-01T10:00"`. The default is UTC, so that a script gives the
same result on every computer, whatever time zone it is run in.

The offset is assumed when a value is made (by
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
or
[`parttime()`](https://humanpred.github.io/parttime/reference/parttime.md)),
so changing the option does not change values that already exist. A
value that was recorded with an offset keeps it.

The option takes one of:

- unset (`NULL`), `0`, `"UTC"`, `"GMT"` or `"Z"`: assume UTC.

- a number: a fixed offset in minutes, such as `-240` for four hours
  behind UTC.

- text: a fixed offset written as `"+HHMM"` (`"+0530"`, `"-0400"`),
  `"+HH:MM"` (`"+05:30"`) or `"+HH"` (`"-04"`). In the `"+HHMM"` form
  the sign and a leading zero may be left out (`"530"`); the other two
  forms need the sign and both digits of the hour.

- `NA` (or `NaN`): assume nothing. The offset stays unknown, so two such
  values a few hours apart cannot be put in order, and the value does
  not convert to a `POSIXct`.

The size of the offset is not checked, only that the minutes of a text
form are below 60. Any other text is an error, among it a bare number
such as `"5"`, which does not say whether it counts hours or minutes.

The `tz` argument of
[`impute_time()`](https://humanpred.github.io/parttime/reference/impute_time.md)
and the functions beside it is read in the same way.

A time zone name such as `"America/New_York"` is an error of class
`parttime_invalid_argument` here. An assumed offset is read whenever a
value is made, and a zone's offset depends on the date-time, which a
partial value may not settle. A zone name is accepted by the `tz` of
[`impute_time()`](https://humanpred.github.io/parttime/reference/impute_time.md)
and the functions beside it, which find the zone's offset at each value
they complete. Handling of time zones in comparisons and conversions,
including local time and the uncertainty of an offset that was not
recorded, is planned for a later version.

## `parttime.print_verbose`

`TRUE` or `FALSE` (the default): whether a value is printed with the
fields that are unknown, shown as `?`, where they are otherwise left
out.

## `parttime.as_error`

A character vector of the classes of parttime's warnings to raise as
errors instead, with the same class, so that a script stops where data
would otherwise pass with a warning. The default, unset or
`character(0)`, raises them all as warnings. The classes are:

- `parttime_impute_unknown_year`: an imputation gave an unknown year its
  placeholder, 0000 or 9999 (see
  [`impute_time()`](https://humanpred.github.io/parttime/reference/impute_time.md)).

- `parttime_impossible_date`: a value was read, as text or as fields,
  and names no real date-time, so it was made `NA`: a day past the end
  of its month (`"2021-02-29"`, `"2020-02-31"`), a week its year does
  not have, day 366 of a year that is not a leap year, or a UTC offset
  with no time.

- `parttime_parse_failure`: text that no parser read, so it was made
  `NA`. This includes a component out of its range, such as month 13
  (`"2020-13"`) or hour 25 (`"T25:00"`), which the formats do not
  accept.

- `parttime_week_resolution`: an ISO 8601 week date with no weekday,
  such as `"2009-W02"`, was read by
  [`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
  and kept only the fields its seven days share (see
  [`parse_iso8601_datetime()`](https://humanpred.github.io/parttime/reference/parse_parttime.md)).
  It is raised when the parser's `warn` is `TRUE`, the default.

`parttime_impossible_date` and `parttime_parse_failure` come from
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
and
[`as.timespan()`](https://humanpred.github.io/parttime/reference/as.timespan.md)
with `on.na = "warning"`, the default, where `on.na = "error"` raises
them as errors of the same classes.

Anything other than a character vector of these classes is an error of
class `parttime_invalid_argument`, raised by
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md),
[`as.timespan()`](https://humanpred.github.io/parttime/reference/as.timespan.md)
and the imputation functions whether or not a warning would be raised.

## Examples

``` r
as.parttime("2019-07-01T10:00") < as.parttime("2019-07-01T11:00+02:00")
#> [1] FALSE

# a fixed offset, with the option restored afterwards
old <- options(parttime.assume_tz_offset = "+0200")
as.parttime("2019-07-01T10:00") < as.parttime("2019-07-01T11:00+02:00")
#> [1] TRUE
options(old)

# stop on an unknown year imputed to its placeholder
old <- options(parttime.as_error = "parttime_impute_unknown_year")
try(impute_date_min(parttime(NA, 3, 1)))
#> Error : 1 value was imputed with an unknown year, given the placeholder year 0000 (minimum and middle) or 9999 (maximum).  Give `not_before` or `not_after` to supply the year, or `up_to` to leave such values NA.
options(old)
```
