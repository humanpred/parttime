# The difference of two partial times

Subtracting one `partial_time` from another gives a `partial_difftime`:
the range of every difference between a time that the first can denote
and a time that the second can denote. It is kept as its least and its
greatest difference, in seconds, and whether each is included.

## Usage

``` r
# S3 method for class 'partial_time'
diff(x, lag = 1L, differences = 1L, ...)

# S3 method for class 'partial_difftime'
units(x)

# S3 method for class 'partial_difftime'
units(x) <- value

# S3 method for class 'partial_difftime'
as.double(x, units = attr(x, "units"), ...)

# S3 method for class 'partial_difftime'
format(x, ...)

# S3 method for class 'partial_difftime'
as.character(x, ...)

# S3 method for class 'partial_difftime'
c(...)
```

## Arguments

- x:

  a `partial_difftime`

- lag, differences:

  as for [`diff()`](https://rdrr.io/r/base/diff.html); a `differences`
  above 1 subtracts partial difftimes, which is an error of class
  `parttime_undefined_op`

- ...:

  unused; an argument given here is an error of class
  `parttime_invalid_argument`

- value:

  the unit to give `x`: one of `"secs"`, `"mins"`, `"hours"`, `"days"`
  and `"weeks"`

- units:

  the unit of the result, as for `value`; the unit of `x` by default

## Value

[`units()`](https://rdrr.io/r/base/units.html) gives the unit of `x`,
and `units<-` `x` in the unit `value`.
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) gives a matrix
with a row for each value and the columns `lower` and `upper`, in
`units`.

## Details

A `partial_time` denotes the times its timespan holds (see
[`as.timespan()`](https://humanpred.github.io/parttime/reference/as.timespan.md)):
`"2020-03"` is any time from 1 March 2020 to the end of the month.
`x - y` runs from the earliest time of `x` less the latest of `y` to the
latest of `x` less the earliest of `y`, and an end is included where
both times it is made from are: the end of a timespan is not, so
`as.parttime("2020-03") - as.parttime("2020-02-15")` is `(14, 46) days`,
more than 14 days and less than 46. The difference of two complete times
is exact: it is one value, printed without brackets, such as
`1.5 hours`.

- A value whose year is unknown can be in any year, so the difference
  has no bound on that side, printed `..`:
  `parttime(NA, 3, 1) - as.parttime("2020")` is `(.., ..)`.

- A value with an unknown UTC offset is read at the assumed offset, the
  option `parttime.assume_tz_offset` (UTC by default; see
  [parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md)).
  Only where that option is `NA` is the offset taken to be anything from
  -12:00 to +14:00, so that the day of 4 March 2020 at an unknown
  offset, less midnight UTC of that day, is `[0, 1) days` by default and
  `[-14, 36) hours` with the option `NA`. The comparisons of partial
  times (see
  [`Ops.partial_time()`](https://humanpred.github.io/parttime/reference/Ops.partial_time.md))
  differ: they always take an unknown offset to be anything from -12:00
  to +14:00.

- A value with a missing field between known ones, such as `"2019---07"`
  (the 7th of an unknown month), denotes separate days, and the
  difference is the range from the least to the greatest of them, which
  holds differences that no pair of its times gives.

- A missing value on either side gives a missing difference.

- A difference is kept to the microsecond: a fraction of a second is
  recorded in decimals, which a number holds only nearly, so that
  `"00:00:00.3"` less `"00:00:00.2"` is 0.1 seconds, as written.

A `Date`, a `POSIXct` or text on either side of a `partial_time` is read
with
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
first, as for the comparisons. A timespan less a timespan, or a timespan
and a `partial_time`, is the difference of the times they hold, by the
same rule. A timespan whose end is before its start, such as
`timespan("2019-06", "2019")`, or whose end is its start and excluded,
is the one time it starts at, as `==` reads it.

A `partial_difftime` is printed in one unit for the vector, as a
[`difftime()`](https://rdrr.io/r/base/difftime.html) is: the unit of its
smallest difference that is neither zero nor unbounded, by the rule of
`difftime(units = "auto")`, until
[`units()`](https://rdrr.io/r/base/units.html) sets another.
[`c()`](https://rdrr.io/r/base/c.html) gives the unit of its first
vector with a bound to the whole result.
[`diff()`](https://rdrr.io/r/base/diff.html) of a partial time gives the
partial difftimes of its steps, and none where it has too few values.

It compares with a `difftime` or another `partial_difftime` by `<`,
`<=`, `>`, `>=`, `==` and `!=`, which are `TRUE` when the relation holds
for every pair of differences the two allow, `FALSE` when it holds for
none, and `NA` otherwise, so that
[`definitely()`](https://humanpred.github.io/parttime/reference/definitely.md)
and
[`possibly()`](https://humanpred.github.io/parttime/reference/possibly.md)
apply. A number has no unit and is not compared, and nor is anything
else. A `partial_difftime` has no order:
[`sort()`](https://rdrr.io/r/base/sort.html),
[`order()`](https://rdrr.io/r/base/order.html),
[`rank()`](https://rdrr.io/r/base/rank.html),
[`min()`](https://rdrr.io/r/base/Extremes.html),
[`max()`](https://rdrr.io/r/base/Extremes.html),
[`range()`](https://rdrr.io/r/base/range.html),
[`pmin()`](https://rdrr.io/r/base/Extremes.html) and
[`pmax()`](https://rdrr.io/r/base/Extremes.html) are errors of class
`parttime_timespan_unsupported`. Arithmetic on it, and adding it to a
`partial_time`, is an error of class `parttime_undefined_op`.

## Examples

``` r
x <- as.parttime(c("2020-03-04T10:00:00", "2020-03", "2020"))
y <- as.parttime(c("2020-03-04T08:30:00", "2020-02-15", "2019"))
d <- x - y
d
#> <partial_difftime<hours>[3]>
#> [1] 1.5 hours         (336, 1104) hours (0, 17544) hours 
units(d) <- "weeks"
d
#> <partial_difftime<weeks>[3]>
#> [1] 0.008928571 weeks   (2, 6.571429) weeks (0, 104.4286) weeks
as.numeric(d, units = "days")
#>        lower    upper
#> [1,]  0.0625   0.0625
#> [2,] 14.0000  46.0000
#> [3,]  0.0000 731.0000
lower(d)
#> Time differences in weeks
#> [1] 0.008928571 2.000000000 0.000000000

# an unknown offset is read at the assumed offset, UTC by default
day <- parttime(2020, 3, 4, tzhour = NA)
day - as.parttime("2020-03-04T00:00:00Z")
#> <partial_difftime<days>[1]>
#> [1] [0, 1) days
# with no offset assumed, it is anything from -12:00 to +14:00
old <- options(parttime.assume_tz_offset = NA)
day - as.parttime("2020-03-04T00:00:00Z")
#> <partial_difftime<hours>[1]>
#> [1] [-14, 36) hours
options(old)

# whether the difference is less than 30 days
d < as.difftime(30, units = "days")
#> [1] TRUE   NA   NA
possibly(d < as.difftime(30, units = "days"))
#> [1] TRUE TRUE TRUE
```
