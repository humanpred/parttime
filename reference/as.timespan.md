# Cast an object to a timespan

Cast an object to a timespan

## Usage

``` r
as.timespan(
  x,
  ...,
  format = parse_iso8601_datetime_as_timespan,
  on.na = "warning"
)
```

## Arguments

- x:

  an object to cast

- ...:

  Additional arguments passed to the cast for the class of `x`. For a
  character `x` they are passed on to `format`. The default `format`
  takes `expanded_years`: with `expanded_years = TRUE` it also reads a
  year below 0000 or above 9999 written with a sign and five or six
  digits, such as `"+10000"`, the end of the timespan of the year 9999.
  See
  [`parse_iso8601_datetime()`](https://humanpred.github.io/parttime/reference/parse_parttime.md).

- format:

  a `function` used to read a character `x`. It accepts a character
  vector and returns the timespans it denotes, either as a `timespan`
  vector or as the array that
  [`timespan()`](https://humanpred.github.io/parttime/reference/timespan.md)
  describes. The default reads ISO 8601 date-times.

- on.na:

  a `function` used to signal a condition for new `NA` values introduced
  by coercion, a `character` value among `"error"`, `"warning"` or
  `"suppress"` (for silencing messages) or `NULL` equivalent to
  `"suppress"`.

## Value

A `timespan` object. See the Details section of
[timespan](https://humanpred.github.io/parttime/reference/timespan.md)
for more information.

## Details

What `x` becomes depends on its class:

- Text is read by `format`. Text that `format` cannot read becomes a
  missing timespan and is reported as `on.na` says, by default with a
  warning. That includes an interval written with a solidus, such as
  `"2003-12-15T10:00/2003-12-15T10:30"`, which the default `format` does
  not read.

- A `partial_time` becomes the span of the times it can denote: `"2019"`
  runs from the start of 2019 to the start of 2020.

- A `Date` or a date-time (`POSIXct`, `POSIXlt`) is cast as
  [`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
  casts it and then treated as a `partial_time`, so a `Date` is the
  whole of its day.

- A missing value of any type becomes a missing timespan.

- A `timespan` is returned as it is.

- A numeric array is taken as the internal representation that
  [`timespan()`](https://humanpred.github.io/parttime/reference/timespan.md)
  describes.

Any other value is an error.

## Examples

``` r
as.timespan(c("2019", "2019-03-04", NA))
#> <timespan[3]>
#> [1] [2019 — 2020)             [2019-03-04 — 2019-03-05)
#> [3] NA                        
as.timespan(as.parttime("2019-03-04T10:30"))
#> <timespan[1]>
#> [1] [2019-03-04 10:30 — 2019-03-04 10:31) 

# text that cannot be read is missing, with a warning unless `on.na` says
# otherwise
as.timespan(c("2019", "sometime in 2019"), on.na = "suppress")
#> <timespan[2]>
#> [1] [2019 — 2020) NA            
```
