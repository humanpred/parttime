# Format a parttime object

Format a parttime object

## Usage

``` r
# S3 method for class 'partial_time'
format(x, ..., quote = TRUE)
```

## Arguments

- x:

  A `partial_time` object

- ...:

  Additional arguments passed to
  [format_field_matrix](https://humanpred.github.io/parttime/reference/format_field_matrix.md)

- quote:

  A `logical` indicating whether to add quotation marks around formatted
  objects

## Value

A `character` vector representation of a `partial_time` vector

## Details

The text is for a reader: a space between the date and the time, seconds
truncated to the millisecond, and the UTC offset where it is known and
is not the assumed one (see
[parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md)).
For text to store and read back, use
[as.character()](https://humanpred.github.io/parttime/reference/as.character.partial_time.md).

A value with no time of day that is written with its offset is not read
back: a year, a month or a date such as `"2020+05:30"`,
`"2020-03+05:30"` or `"2020-03-04+00:00"`. ISO 8601 has an offset only
after a time, so
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
gives `NA` for that text, with its warning.
