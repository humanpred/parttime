# The exact value of a partial difftime

The exact value of a partial difftime

## Usage

``` r
# S4 method for class 'partial_difftime'
as.difftime(tim, ...)
```

## Arguments

- tim:

  a `partial_difftime`

- ...:

  unused; an argument given here is an error of class
  `parttime_invalid_argument`

## Value

a [`difftime()`](https://rdrr.io/r/base/difftime.html) in the unit of
`tim`, where every value of `tim` is one difference or missing. A value
that is a range of differences is an error of class
`parttime_inexact_difftime`;
[`lower()`](https://humanpred.github.io/parttime/reference/lower.md) and
[`upper()`](https://humanpred.github.io/parttime/reference/lower.md)
give its ends.

## Examples

``` r
as.difftime(as.parttime("2020-03-04T10:00:00") - as.parttime("2020-03-04T08:30:00"))
#> Time difference of 1.5 hours
```
