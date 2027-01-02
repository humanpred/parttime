# Parse date-time text to a matrix of partial time fields

These are the parsers that
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
can use as its `format`: the default `parse_iso8601_datetime()` reads
ISO 8601, `parse_cdisc_datetime()` reads the CDISC SDTM form, and
`parse_to_parttime_matrix()` reads text with a regular expression of
your own.

## Usage

``` r
parse_cdisc_datetime(x, warn = TRUE, ...)

parse_iso8601_datetime(x, warn = TRUE, expanded_years = FALSE, ...)

parse_to_parttime_matrix(dates, regex = re_iso8601)
```

## Arguments

- x:

  A `character` vector of iso8601 datetime strings

- warn:

  A `logical`: whether to warn of a value that is parsed but that a
  partial time holds only in part. `parse_iso8601_datetime()` warns of a
  week with no weekday, of which only the fields its days share are
  kept, with the class `parttime_week_resolution` (see
  [parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md));
  `parse_cdisc_datetime()` gives no such warning, and takes `warn` so
  that the parsers are called alike. A value that cannot be parsed is
  reported by
  [`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
  through `on.na`, whatever `warn` is.

- ...:

  Additional arguments unused

- expanded_years:

  A `logical`: whether `parse_iso8601_datetime()` also reads a year
  below 0000 or above 9999, which ISO 8601 writes with a sign and five
  or more digits (`"+12345"`, `"-12345-06-07"`) by agreement between the
  parties that exchange the text. Up to six digits are read, so the
  years run from -999999 to +999999; a signed year of seven digits or
  more is not parsed. That also keeps a signed date in the basic form,
  such as `"+120190607"`, from being read as one large year. Such a year
  is read in the extended form, with `-` between the parts of the date,
  or as a year alone, and not in the basic form, where the digits of the
  year could not be told from those of the month. By default it is not
  read. A year of four digits, with a sign or without (`"+2019"`,
  `"-0044"`), is read either way.

- dates:

  character vector of dates to parse for iso8601 components

- regex:

  A regular expression used for parsing parttime strings. Defaults to a
  parser for the ISO8601 standard. Should include named capture groups
  for the datetime fields it reads. See Details for more information.

## Value

A matrix of capture fields discovered while parsing CDISC-style
datetimes.

A matrix of capture fields discovered while parsing ISO8601-style
datetimes. The matrices of `parse_iso8601_datetime()` and
`parse_cdisc_datetime()` have the attribute `impossible`, which is
`TRUE` for each value read and judged to name no real date-time. The
matrix of `parse_iso8601_datetime()` also has the attribute
`unresolved_week`, which is `TRUE` for each week with no weekday whose
days share no year.

A character matrix of capture fields provided by the provided regular
expression

## Details

`parse_cdisc_datetime()` reads the form the SDTMIG gives for a `--DTC`
value, `YYYY-MM-DDThh:mm:ss(.n+)?(((+|-)hh:mm)|Z)?`. A component that
was not collected is left off the end or, before a component that is
known, written as `-`. A UTC offset is read only after a time, as an
uppercase `Z` or as a sign, hours and minutes with a colon (`+05:30`).
The time must have a known component: an offset after a time that is
unknown throughout (`"2003-12-15T-Z"`) is not parsed.

A value that names no real date-time is not parsed: its row is `NA`
throughout, and the parser marks it in the attribute `impossible` of the
matrix, so that
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
reports it through `on.na` with the class `parttime_impossible_date`.
That covers a day past the end of its month (`"2015-02-30"`, or
`"2015-02-29"` and `"2015-366"` in a year that is not a leap year), a
week its year does not have, a UTC offset written in the text that is
outside -12:00 to +14:00, and an offset with no time. A `format`
function of your own may set the attribute too, a logical vector with
one element for each value.

Text that does not fit the format is also `NA` but is not marked, and is
reported with the class `parttime_parse_failure`. So is a component out
of its range, such as month 13 or hour 25, which neither format reads,
and a `T` with no time after it. Neither parser reads an hour of 24. A
component that is unknown allows whatever it could be: `"--02-29"` is
kept because the year may be a leap year, and `"2015---31"` because the
month may have 31 days. The offset assumed from
`parttime.assume_tz_offset` (see
[parttime_options](https://humanpred.github.io/parttime/reference/parttime_options.md))
is the user's choice and is not checked.

`parse_iso8601_datetime()` reads a `Z` after the time as UTC, and a
lowercase `z` too, which RFC 3339 allows.

It reads a decimal fraction, written with a point or a comma, after the
last time component. A fraction of an hour gives the minute and the
second (`"T08.5"` is 08:30:00) and a fraction of a minute gives the
second (`"T08:30.5"` is 08:30:30), both to the nanosecond. A fraction
with more digits than a number holds, so that it would round up to the
next hour, minute or second (`"T08:30:59.99999999999999999"`), is kept a
nanosecond below it; the CDISC parser does the same for seconds.

It converts a week date such as `"2006-W02-5"` by the ISO 8601 rule:
week 1 is the week that holds 4 January, and weekday 1 is Monday. The
date can fall in the calendar year before or after the year written, so
`"2009-W01-1"` is 29 December 2008. A week that its year does not have
is not parsed: week 00, or week 53 of a year that has 52
(`"2019-W53-1"`). A week with no weekday keeps the fields that all seven
of its days share, with a warning, because a partial time cannot hold a
week: `"2009-W02"` (5 to 11 January 2009) is 2009-01 with an unknown
day, `"2005-W13"` (28 March to 3 April 2005) is 2005 with an unknown
month, and `"2009-W01"` (29 December 2008 to 4 January 2009) has no year
in common. A week with no field left, and no time, is `NA`, and is
marked in the attribute `unresolved_week` of the matrix. One warning, of
the class `parttime_week_resolution`, names the weeks that keep their
shared fields and those made `NA`;
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
does not report the latter again through `on.na`.
[`as.timespan()`](https://humanpred.github.io/parttime/reference/as.timespan.md)
reads such a week as the seven days from its Monday.

A format regular expression should separate the components of a valid
datetime string, capturing strings which can be coerced to numeric
values for each of the seven datetime fields:

- `year`

- `month`

- `day`

- `hour`

- `min`

- `sec`

- `tzhour`

A pattern may name only some of the fields, and a field it does not name
is unknown. So text that the default parser does not read, such as a
month or a day written with one digit, can be read with a pattern of
your own; the `format` argument of
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
has an example. Groups without a name, and named groups that are not a
field, are allowed and are not read. A pattern that names none of the
fields is an error of class `parttime_invalid_argument`.

## References

[CDISC SDTMIG
v3.4](https://www.cdisc.org/system/files/members/standard/foundational/SDTMIG_v3.4.pdf)

["ISO_8601" on Wikipedia](https://en.wikipedia.org/wiki/ISO_8601)
