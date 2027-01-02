# Test whether an object is a partial difftime

Test whether an object is a partial difftime

## Usage

``` r
is_partial_difftime(x)
```

## Arguments

- x:

  an object

## Value

`TRUE` when `x` is a `partial_difftime`, `FALSE` otherwise

## Examples

``` r
is_partial_difftime(as.parttime("2020") - as.parttime("2019"))
#> [1] TRUE
```
