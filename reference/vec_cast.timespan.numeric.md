# Cast an array to a timespan

The array is the internal representation that
[`timespan()`](https://humanpred.github.io/parttime/reference/timespan.md)
describes: one row for each timespan, the columns of a `partial_time`
followed by `inclusive`, and the two slices `lb` and `ub`. No end of it
is open (see
[`timespan()`](https://humanpred.github.io/parttime/reference/timespan.md)).
Any other number is refused, unless every value is missing, which gives
missing timespans.

## Usage

``` r
# S3 method for class 'timespan.numeric'
vec_cast(x, to, ...)
```

## Arguments

- x:

  Vectors to cast.

- to:

  Type to cast to. If `NULL`, `x` will be returned as is.

- ...:

  For `vec_cast_common()`, vectors to cast. For `vec_cast()`,
  `vec_cast_default()`, and `vec_restore()`, these dots are only for
  future extensions and should be empty.

## Value

A `timespan` vector
