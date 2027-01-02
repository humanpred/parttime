# Generic for coercing timestamps to GMT timezone

Each value is rewritten as the same instant at a UTC offset of zero.

## Usage

``` r
to_gmt(x)
```

## Arguments

- x:

  object to coerce to GMT time

## Value

A time object adjusted to GMT time, in which the values that could be
converted have the offset zero and the others are unchanged

## Details

A value whose UTC offset is unknown cannot be converted: which time it
is in GMT depends on the offset. It is returned as it is, its offset
still unknown.

Nor can a value that stops before the fields its offset moves. An offset
of whole hours moves the hour, and one with minutes moves the minute
too, so `"2020-01-01T10+05:30"`, which lies between 04:30 and 05:30 in
UTC, has no single UTC hour, and a date with an offset other than zero
has no single UTC date. Such a value is returned as it is, at its own
offset, as a value with an unknown offset is. A value at offset zero
needs no conversion.

## Examples

``` r
to_gmt(as.parttime(c("2015-04-13T23:30:00+02:00", "2015-04-13T02:30:00-05:00")))
#> <partial_time<YMDhmsZ>[2]> 
#> [1] "2015-04-13 21:30:00" "2015-04-13 07:30:00" 

# an hour at an offset with minutes has no single hour in UTC
to_gmt(as.parttime("2015-04-13T10+05:30"))
#> <partial_time<YMDhms+05:30>[1]> 
#> [1] "2015-04-13 10+05:30" 
```
