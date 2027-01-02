# Coerce an object to a parttime object

Coerce an object to a parttime object

## Usage

``` r
as.parttime(x, ..., format = parse_iso8601_datetime, on.na = "warning")
```

## Arguments

- x:

  an object for coersion

- ...:

  Additional arguments passed to `format` when a function is provided.
  The default parser takes `warn` and `expanded_years`: with
  `expanded_years = TRUE` it also reads a year below 0000 or above 9999
  written with a sign and five or six digits, such as `"+12345"`. See
  [`parse_iso8601_datetime()`](https://humanpred.github.io/parttime/reference/parse_parttime.md).

- format:

  a `function` or `character` value that reads a character `x`. The
  parsers of the package, listed in the
  [Parsers](https://humanpred.github.io/parttime/reference/index.html#parsers)
  section of the reference index, are:

  - [`parse_iso8601_datetime()`](https://humanpred.github.io/parttime/reference/parse_parttime.md),
    the default, which reads ISO 8601;

  - [`parse_cdisc_datetime()`](https://humanpred.github.io/parttime/reference/parse_parttime.md),
    which reads the CDISC SDTM form, with `-` for a component that is
    unknown before a known one (`"2003---15"`);

  - [`parse_to_parttime_matrix()`](https://humanpred.github.io/parttime/reference/parse_parttime.md),
    which reads text with a regular expression.

  A `function` should accept a character vector and return a matrix of
  parttime components. A `character` value is a Perl regular expression,
  read by
  [`parse_to_parttime_matrix()`](https://humanpred.github.io/parttime/reference/parse_parttime.md),
  whose named capture groups give the components: `year`, `month`,
  `day`, `hour`, `min`, `sec` and `tzhour`, for example
  `format = "^(?<year>\\d{4})$"`. Anchor the pattern with `^` and `$`:
  without them it may match part of the text, so that `"12345"` would be
  read as the year 1234. A pattern may name only some of them, and the
  fields it does not name are unknown.

  The default parser reads ISO 8601 strictly, and does not read a month
  or a day written with one digit. Such text is read with a pattern:

      as.parttime(
        c("2024-7-3", "2022-5"),
        format = "^(?<year>\\d{4})(-(?<month>\\d{1,2})(-(?<day>\\d{1,2}))?)?$"
      )

  gives 2024-07-03 and 2022-05. See
  [`parse_to_parttime_matrix()`](https://humanpred.github.io/parttime/reference/parse_parttime.md)
  for more details.

- on.na:

  a `function` used to signal a condition for new `NA` values introduced
  by coercion, a `character` value among `"error"`, `"warning"` or
  `"suppress"` (for silencing messages) or `NULL` equivalent to
  `"suppress"`.

## Value

`parttime` vector. See the Details section of
[parttime](https://humanpred.github.io/parttime/reference/parttime.md)
for further information.

## Details

A value that names no real date-time, such as month 13 or 30 February,
is made `NA` and reported through `on.na`, whatever `x` is and whatever
`format` read it; the Details of
[`parttime()`](https://humanpred.github.io/parttime/reference/parttime.md)
list what is refused.

## Examples

``` r
as.parttime(c("1985-10-18", "1991-08-23", "1996-09-26"))
#> <partial_time<YMDhmsZ>[3]> 
#> [1] "1985-10-18" "1991-08-23" "1996-09-26" 
# <partial_time<YMDhmsZ>[3]>
# [1] "1985-10-18" "1991-08-23" "1996-09-26"

as.parttime(c("1234", "5678"), format = "^(?<year>\\d{4})$")
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "1234" "5678" 
# <partial_time<YMDhmsZ>[2]>
# [1] "1234" "5678"

# a year above 9999, which ISO 8601 writes with a sign, when asked
as.parttime(c("+12345", "-12345-06-07"), expanded_years = TRUE)
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "+12345"       "-12345-06-07" 
# <partial_time<YMDhmsZ>[2]>
# [1] "+12345"      "-12345-06-07"

# a month and a day written with one digit or two
as.parttime(
  c("2024-7-3", "2022-5"),
  format = "^(?<year>\\d{4})(-(?<month>\\d{1,2})(-(?<day>\\d{1,2}))?)?$"
)
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2024-07-03" "2022-05"    
# <partial_time<YMDhmsZ>[2]>
# [1] "2024-07-03" "2022-05"

# format function that returns a matrix of components
utf8_str <- function(x) intToUtf8(utf8ToInt(x) - 16)
as.parttime(c("B@@@", "B@A@"), format = function(x) cbind(year = sapply(x, utf8_str)))
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2000" "2010" 
# <partial_time<YMDhmsZ>[2]>
# [1] "2000" "2010"

# format function that returns a parttime object by first pre-processing input
as.parttime("B@BB", format = function(x) as.parttime(utf8_str(x)))
#> <partial_time<YMDhmsZ>[1]> 
#> [1] "2022" 
# <partial_time<YMDhmsZ>[1]>
# [1] "2022"

# format function that returns a parttime object by manual construction
as.parttime("AIII", format = function(x) parttime(year = as.numeric(utf8_str(x))))
#> <partial_time<YMDhmsZ>[1]> 
#> [1] "1999" 
# <partial_time<YMDhmsZ>[1]>
# [1] "1999"
```
