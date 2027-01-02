# Identical timespans

[`unique()`](https://rdrr.io/r/base/unique.html),
[`duplicated()`](https://rdrr.io/r/base/duplicated.html),
[`match()`](https://rdrr.io/r/base/match.html), `%in%`,
[`vctrs::vec_equal()`](https://vctrs.r-lib.org/reference/vec_equal.html)
and the joins and
[`distinct()`](https://dplyr.tidyverse.org/reference/distinct.html) of
dplyr find timespans that are identical records: the same fields,
offsets and inclusivity at both bounds, and the same open end. That is
not what `==` asks. `==` asks whether the intervals are the same, for
every time their partial bounds can denote, so it can be `NA`, and two
records written differently can be equal intervals:
`timespan("2019", "2020")` and
`timespan("2019-01-01T00:00:00", "2020-01-01T00:00:00")` are `==` but
not duplicates. A missing timespan is a duplicate of another missing
timespan.

## Usage

``` r
# S3 method for class 'timespan'
vec_proxy_equal(x, ...)

# S3 method for class 'timespan'
mtfrm(x)
```

## Arguments

- x:

  A `timespan` vector.

- ...:

  Not used.

## Value

For `vec_proxy_equal()`, a character vector with one key for each
timespan, `NA` for a missing one; for
[`mtfrm()`](https://rdrr.io/r/base/mtfrm.html), the same keys, which
[`match()`](https://rdrr.io/r/base/match.html) compares.

## Examples

``` r
x <- c(as.timespan("2019"), timespan("2019-01-01T00:00:00", "2020-01-01T00:00:00"))
x[1] == x[2]
#> [1] TRUE
duplicated(c(x, x[1]))
#> [1] FALSE FALSE  TRUE
```
