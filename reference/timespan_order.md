# Timespans have no order

Two timespans can overlap, or one can hold the other, so there is no one
order to sort them in. [`sort()`](https://rdrr.io/r/base/sort.html),
[`order()`](https://rdrr.io/r/base/order.html),
[`xtfrm()`](https://rdrr.io/r/base/xtfrm.html),
[`rank()`](https://rdrr.io/r/base/rank.html),
[`is.unsorted()`](https://rdrr.io/r/base/is.unsorted.html),
[`min()`](https://rdrr.io/r/base/Extremes.html),
[`max()`](https://rdrr.io/r/base/Extremes.html),
[`range()`](https://rdrr.io/r/base/range.html),
[`pmin()`](https://rdrr.io/r/base/Extremes.html) and
[`pmax()`](https://rdrr.io/r/base/Extremes.html) of a `timespan` vector
are errors of class `parttime_timespan_unsupported`, and so is
[`vctrs::vec_compare()`](https://vctrs.r-lib.org/reference/vec_compare.html).
Sort by [`start()`](https://rdrr.io/r/stats/start.html) or
[`end()`](https://rdrr.io/r/stats/start.html), or compare timespans with
`<` and the other operators, which say for each pair whether one is
before the other.

## Usage

``` r
# S3 method for class 'timespan'
xtfrm(x)

# S3 method for class 'timespan'
vec_proxy_compare(x, ...)

# S3 method for class 'timespan'
vec_proxy_order(x, ...)

# S3 method for class 'timespan'
min(x, ..., na.rm = FALSE)

# S3 method for class 'timespan'
max(x, ..., na.rm = FALSE)

# S3 method for class 'timespan'
range(x, ..., na.rm = FALSE)
```

## Arguments

- x:

  A `timespan` vector.

- ...:

  Not used.

- na.rm:

  Not used.

## Value

For `vec_proxy_order()`, a data frame with a row for each timespan;
every other method stops with an error.

## Details

vctrs and dplyr need an order of the records themselves to find equal
ones, and `vec_proxy_order()` gives one: by the fields of the start as
recorded, year first, then those of the end, then whether the end is
open, with an unknown field last. It is what lets a join on a timespan
column work, and
[`vctrs::vec_sort()`](https://vctrs.r-lib.org/reference/vec_order.html),
[`vctrs::vec_order()`](https://vctrs.r-lib.org/reference/vec_order.html)
and
[`dplyr::arrange()`](https://dplyr.tidyverse.org/reference/arrange.html)
use it too. It orders records, not intervals: the start `"2019-06"`
comes before `"2019-06-01T00:00"`, which is the same time, and an
unknown offset or year is not resolved.

## Examples

``` r
x <- c(as.timespan("2019"), as.timespan("2018"))
try(sort(x))
#> Error : `xtfrm()` cannot order timespans, which can overlap; order them by `start()` or `end()`.
x[order(start(x))]
#> <timespan[2]>
#> [1] [2018 — 2019) [2019 — 2020) 

# the order of the records, which joins use
vctrs::vec_sort(x)
#> <timespan[2]>
#> [1] [2018 — 2019) [2019 — 2020) 
```
