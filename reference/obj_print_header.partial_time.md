# parttime output header

The header names each field by a letter, styled by how many elements
know it. The last entry is the UTC offset: the offset itself when every
element that is not missing has the same known one (`Z` for UTC,
otherwise as `+05:30`), and `+tz` when the offsets differ or any is
unknown.

## Usage

``` r
# S3 method for class 'partial_time'
obj_print_header(x, ...)
```

## Arguments

- x:

  A `partial_time` object

- ...:

  Additional arguments unused

## Value

A `character` representation of `partial_time` metadata, as used to
describe its vector output header
