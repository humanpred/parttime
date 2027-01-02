# Retrieve the start or end of a timespan

Methods for [`stats::start()`](https://rdrr.io/r/stats/start.html) and
[`stats::end()`](https://rdrr.io/r/stats/start.html) on `timespan`
objects, returning the lower or upper bound as a `partial_time`.

## Usage

``` r
# S3 method for class 'timespan'
start(x, ...)

# S3 method for class 'timespan'
end(x, ...)
```

## Arguments

- x:

  A `timespan` object.

- ...:

  Additional arguments passed to methods.

## Value

The starting or ending `partial_time` of a `timespan` object.
