# Cast a Date or a date-time to a timespan

The value is cast to a `partial_time`, as
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
does, and then to the span of the times that denotes: a `Date` is the
whole of its day, and a date-time is the one time it names.

## Usage

``` r
# S3 method for class 'timespan.Date'
vec_cast(x, to, ...)

# S3 method for class 'timespan.POSIXct'
vec_cast(x, to, ...)

# S3 method for class 'timespan.POSIXlt'
vec_cast(x, to, ...)
```

## Arguments

- x:

  Vectors to cast.

- to:

  Type to cast to. If `NULL`, `x` will be returned as is.

- ...:

  Additional arguments passed to the cast to a `partial_time`, such as
  `missing_day`; see
  [`vec_cast.partial_time.Date()`](https://humanpred.github.io/parttime/reference/vec_cast.partial_time.Date.md)
  and
  [`vec_cast.partial_time.POSIXt()`](https://humanpred.github.io/parttime/reference/vec_cast.partial_time.POSIXt.md).

## Value

A `timespan` vector

## Examples

``` r
as.timespan(as.Date("2019-03-04"))
#> <timespan[1]>
#> [1] [2019-03-04 — 2019-03-05) 
as.timespan(as.POSIXct("2019-03-04 10:30:15", tz = "UTC"))
#> <timespan[1]>
#> [1] [2019-03-04 10:30:15 — 2019-03-04 10:30:15] 

# a date collected only to the month
as.timespan(as.Date("2019-03-01"), missing_day = TRUE)
#> <timespan[1]>
#> [1] [2019-03 — 2019-04) 
```
