# Coerce character date representations to parttime objects

Coerce character date representations to parttime objects

## Usage

``` r
# S3 method for class 'partial_time.character'
vec_cast(x, to, ..., format = parse_iso8601_datetime, on.na = warning)
```

## Arguments

- x:

  Vectors to cast.

- to:

  Type to cast to. If `NULL`, `x` will be returned as is.

- ...:

  Additional arguments passed to `format` if a function is provided.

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

A `partial_time` vector

## Examples

``` r
dates <- c(
  NA,
  "2001",
  "2002-01-01",
  "2004-245", # yearday
  "2005-W13", # yearweek
  "2006-W02-5", # yearweek + weekday
  "2007-10-01T08",
  "2008-09-20T08:35",
  "2009-08-12T08:35.048", # fractional minute
  "2010-07-22T08:35:32",
  "2011-06-13T08:35:32.123", # fractional second
  "2012-05-23T08:35:32.123Z", # Zulu time
  "2013-04-14T08:35:32.123+05", # time offset from GMT
  "2014-03-24T08:35:32.123+05:30", # time offset with min from GMT
  "20150101T083532.123+0530" # condensed form
)

as.parttime(dates)
#> Warning: A partial time cannot hold an ISO 8601 week, so a week date with no
#> weekday keeps only what all seven days of the week share. 1 kept the
#> year, and the month where the week is inside one ('2005-W13'). To avoid
#> loss of datetime resolution, such partial dates are best represented as
#> timespans. See `?timespan`.
#> <partial_time<YMDhms+tz>[15]> 
#>  [1] NA                              "2001"                         
#>  [3] "2002-01-01"                    "2004-09-01"                   
#>  [5] "2005"                          "2006-01-13"                   
#>  [7] "2007-10-01 08"                 "2008-09-20 08:35"             
#>  [9] "2009-08-12 08:35:02.880"       "2010-07-22 08:35:32"          
#> [11] "2011-06-13 08:35:32.123"       "2012-05-23 08:35:32.123"      
#> [13] "2013-04-14 08:35:32.123+05:00" "2014-03-24 08:35:32.123+05:30"
#> [15] "2015-01-01 08:35:32.123+05:30" 
```
