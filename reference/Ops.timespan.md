# Handler for Ops generics for timespan objects

Handler for Ops generics for timespan objects

## Usage

``` r
# S3 method for class 'timespan'
Ops(e1, e2)
```

## Arguments

- e1:

  objects

- e2:

  objects

## Value

the binary operator result of `timespan` `e1` with `e2`, a logical
vector that
[`definitely()`](https://humanpred.github.io/parttime/reference/definitely.md)
and
[`possibly()`](https://humanpred.github.io/parttime/reference/possibly.md)
also read at each field. See Details for more information on operator
behaviors.

## Details

`-` between two timespans, or a timespan and a `partial_time`, gives the
range of differences between the times they hold, a
[partial_difftime](https://humanpred.github.io/parttime/reference/partial_difftime.md).

The six comparison operators are defined, and only between two
timespans: `==` and `!=`, like `<`, refuse a `partial_time`, text, a
`Date`, a date-time, a bare `NA` or a number on either side. The two
timespans are recycled to a common length by the rules of
[`vctrs::vec_recycle_common()`](https://vctrs.r-lib.org/reference/vec_recycle.html).
Every other operator, and every other type on the other side, stops with
an error of class `parttime_undefined_op` that names the operator and
the classes of its operands.

`<`, `<=`, `>` and `>=` say whether one timespan lies before the other,
as described for
[`Ops.partial_time()`](https://humanpred.github.io/parttime/reference/Ops.partial_time.md).

`==` says whether two timespans are the same interval: the same start
and the same end, each included or excluded alike.
`timespan("2019", "2020")` is `==` to `as.timespan("2019")` and to
`timespan("2019-01-01T00:00:00", "2020-01-01T00:00:00")`, and not to
`timespan("2019", "2020", c(TRUE, TRUE))`, which runs to the end of
2020. A bound with an unknown UTC offset can be anywhere from -12:00 to
+14:00, so `==` is `NA` where the offset decides it. An open end is the
same as another open end on the same side and as no bound that is not
open. A bound whose year is unknown can be in any year: `==` is `NA`
against a bound that is not open, and `FALSE` only where a field that
both bounds know, at the same known offset, differs. A missing timespan
gives `NA`. `!=` is the negation of `==`.

At a field resolution, for
[`definitely()`](https://humanpred.github.io/parttime/reference/definitely.md)
and
[`possibly()`](https://humanpred.github.io/parttime/reference/possibly.md)
with `by`, `==` compares each start, and the last time of each timespan,
truncated to that field, as `<` does:
`timespan("2019-01-01T05:00:00", "2020")` is `==` to
`as.timespan("2019")` by day but not by hour.

`==` compares the intervals the timespans denote;
[`duplicated()`](https://rdrr.io/r/base/duplicated.html),
[`unique()`](https://rdrr.io/r/base/unique.html),
[`match()`](https://rdrr.io/r/base/match.html) and `%in%` compare the
records (see
[timespan_identity](https://humanpred.github.io/parttime/reference/timespan_identity.md)).

Timespans have no order, so
[`sort()`](https://rdrr.io/r/base/sort.html),
[`order()`](https://rdrr.io/r/base/order.html),
[`rank()`](https://rdrr.io/r/base/rank.html),
[`min()`](https://rdrr.io/r/base/Extremes.html),
[`max()`](https://rdrr.io/r/base/Extremes.html),
[`pmin()`](https://rdrr.io/r/base/Extremes.html) and
[`pmax()`](https://rdrr.io/r/base/Extremes.html) are errors (see
[timespan_order](https://humanpred.github.io/parttime/reference/timespan_order.md)).

## Examples

``` r
x <- as.timespan("2019")
x == timespan("2019-01-01T00:00:00", "2020-01-01T00:00:00")
#> [1] TRUE
x == timespan("2019", "2020", c(TRUE, TRUE))
#> [1] FALSE
definitely(timespan("2019-01-01T05:00:00", "2020") == x, by = "day")
#> [1] TRUE

```
