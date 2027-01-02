# Comparison of partial difftimes

Comparison of partial difftimes

## Usage

``` r
# S3 method for class 'partial_difftime'
Ops(e1, e2)
```

## Arguments

- e1, e2:

  a `partial_difftime` and a `partial_difftime` or a
  [`difftime()`](https://rdrr.io/r/base/difftime.html)

## Value

a logical vector that
[`definitely()`](https://humanpred.github.io/parttime/reference/definitely.md)
and
[`possibly()`](https://humanpred.github.io/parttime/reference/possibly.md)
read

## Details

A comparison is `TRUE` when it holds for every pair of differences the
two sides allow, `FALSE` when it holds for none, and `NA` otherwise; a
missing value on either side gives `NA`.
[`definitely()`](https://humanpred.github.io/parttime/reference/definitely.md)
and
[`possibly()`](https://humanpred.github.io/parttime/reference/possibly.md)
read the result. `x == y` is `TRUE` only where both are one and the same
difference. The sides are recycled to a common length by the rules of
[`vctrs::vec_recycle_common()`](https://vctrs.r-lib.org/reference/vec_recycle.html).
A `difftime` that is not finite is an error of class
`parttime_invalid_argument`. Any other operator, and any other type on
the other side, a number included, is an error of class
`parttime_undefined_op`.

## Examples

``` r
d <- as.parttime("2020-03") - as.parttime("2020-02-15")
d < as.difftime(30, units = "days")
#> [1] NA
definitely(d > as.difftime(2, units = "weeks"))
#> [1] TRUE
```
