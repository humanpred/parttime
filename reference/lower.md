# The least and the greatest of a partial difftime

The least and the greatest of a partial difftime

## Usage

``` r
lower(x, ...)

upper(x, ...)

# S3 method for class 'partial_difftime'
lower(x, ...)

# S3 method for class 'partial_difftime'
upper(x, ...)
```

## Arguments

- x:

  a `partial_difftime`

- ...:

  unused; an argument given here is an error of class
  `parttime_invalid_argument`

## Value

`lower()` and `upper()` give a
[`difftime()`](https://rdrr.io/r/base/difftime.html) in the unit of `x`:
the least and the greatest difference that `x` allows, `-Inf` or `Inf`
where it has no bound. Whether each is included is not kept.

## Examples

``` r
d <- as.parttime("2020-03") - as.parttime("2020-02-15")
lower(d)
#> Time difference of 14 days
upper(d)
#> Time difference of 46 days
```
