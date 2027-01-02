# Parse iso8601 datetime strings as timespan array

Parse iso8601 datetime strings as timespan array

## Usage

``` r
parse_iso8601_datetime_as_timespan(x, expanded_years = FALSE, ...)
```

## Arguments

- x:

  A `character` vector of iso8601 datetime strings

- expanded_years:

  A `logical`: whether
  [`parse_iso8601_datetime()`](https://humanpred.github.io/parttime/reference/parse_parttime.md)
  also reads a year below 0000 or above 9999, which ISO 8601 writes with
  a sign and five or more digits (`"+12345"`, `"-12345-06-07"`) by
  agreement between the parties that exchange the text. Up to six digits
  are read, so the years run from -999999 to +999999; a signed year of
  seven digits or more is not parsed. That also keeps a signed date in
  the basic form, such as `"+120190607"`, from being read as one large
  year. Such a year is read in the extended form, with `-` between the
  parts of the date, or as a year alone, and not in the basic form,
  where the digits of the year could not be told from those of the
  month. By default it is not read. A year of four digits, with a sign
  or without (`"+2019"`, `"-0044"`), is read either way.

- ...:

  Additional arguments unused

## Value

An array of the lower and upper bounds, with the attribute `impossible`,
which is `TRUE` for each value read and judged to name no real
date-time.

## Note

A timespan array is an internal data structure used as the backend
representation of timespan objects. It consists of two parttime-like
matrices (with the addition of an "inclusive" column), one for the
lower- and upper-bounds of the timespan. Collectively, this amounts to a
three dimensional array.
