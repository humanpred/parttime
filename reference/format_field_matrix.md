# Format individual components of a parttime matrix

Format individual components of a parttime matrix

## Usage

``` r
format_field_matrix(
  x,
  verbose = getOption("parttime.print_verbose", FALSE),
  tz,
  ...
)
```

## Arguments

- x:

  a parttime `matrix` to format

- verbose:

  a `logical` value indicating whether to include full timestamps, even
  if partially missing.

- tz:

  `TRUE` to write the UTC offset of every element that has one, `FALSE`
  to write none; anything else is an error. By default, an offset is
  displayed where it is known and differs from the assumed offset (see
  [parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md)),
  so the text of an element does not depend on the other elements. The
  two are compared in whole minutes, so an offset within half a minute
  of the assumed one is not displayed.

- ...:

  Ignored: the arguments
  [`format.data.frame()`](https://rdrr.io/r/base/format.html) passes to
  every column, such as `digits` and `justify`.
