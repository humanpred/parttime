# Create a partial timespan object

Create a partial timespan object

## Usage

``` r
timespan(start, end, inclusive = c(TRUE, FALSE))
```

## Arguments

- start:

  vector of datetime objects to start timespans

- end:

  vector of datetime objects to end timespans

- inclusive:

  whether each timespan includes its start and its end. Either a logical
  vector of length two, the start and then the end, which is used for
  every timespan; or a logical matrix with two columns, the start and
  then the end, and one row for each timespan (a matrix of one row is
  used for every timespan). Missing values are not allowed.

## Value

A `timespan` object. See Details for further information.

## Details

Partial timespans are vector representations of an array of (possibly
missing) datetime fields. They represent timespans while accounting for
the possibility that their start and end might not be fully known. The
start and end are represented similarly to `partial_time` objects, and
represent a lower and upper bound for the timespan, and may be either
inclusive or exclusive.

Internally, `timespan` objects are represented as a three-dimensional
array of partial time fields, with an added column representing whether
each time is inclusive or exclusive. You may inspect this representation
using `vctrs::field(<tmspn>, "tmspn_arr")`. A second field,
`vctrs::field(<tmspn>, "tmspn_open_end")`, says for each timespan
whether its end stands for no bound at all. It is `TRUE` only for the
timespan of a `partial_time` whose year is unknown, which can be any
year: its end is written in the last four-digit year that has its date,
and compares as later than any time. An end given explicitly is never
open, whatever its year.

A timespan whose end is before its start is an error. The two are
compared as partial times are compared with `<`, so the end is before
the start only when that holds for every time the two values can denote:
`timespan("2020", "2019")` is refused, while
`timespan("2019-06", "2019")` is kept, because a time in 2019 can be
after one in June 2019. A timespan with a missing start or end is kept,
as is one whose start and end are the same time.

## Examples

``` r
timespan("2019", "2020")
#> <timespan[1]>
#> [1] [2019 — 2020) 

# one row of `inclusive` for each timespan
timespan(
  c("2019", "2020"),
  c("2020", "2021"),
  inclusive = rbind(c(TRUE, FALSE), c(TRUE, TRUE))
)
#> <timespan[2]>
#> [1] [2019 — 2020) [2020 — 2021] 
```
