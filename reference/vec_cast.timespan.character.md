# Cast text to a timespan

Cast text to a timespan

## Usage

``` r
# S3 method for class 'timespan.character'
vec_cast(
  x,
  to,
  ...,
  format = parse_iso8601_datetime_as_timespan,
  on.na = "warning"
)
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

- format:

  a `function` used to read a character `x`. It accepts a character
  vector and returns the timespans it denotes, either as a `timespan`
  vector or as the array that
  [`timespan()`](https://humanpred.github.io/parttime/reference/timespan.md)
  describes. The default reads ISO 8601 date-times.

- on.na:

  a `function` used to signal a condition for new `NA` values introduced
  by coercion, a `character` value among `"error"`, `"warning"` or
  `"suppress"` (for silencing messages) or `NULL` equivalent to
  `"suppress"`.

## Value

A `timespan` vector
