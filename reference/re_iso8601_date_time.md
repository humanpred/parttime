# slightly modified from parsedate - added 'secfrac' capture group

`re_iso8601_expanded` also reads an expanded year, a sign and five or
six digits, when the date is in the extended form or is a year alone. In
the basic form the digits of the year could not be told from the
month's.

## Usage

``` r
re_iso8601_date_time

re_iso8601

re_iso8601_expanded
```
