# The coarsest field of a partial time that is unknown

For each value, the coarsest of its date and time fields that is not
known, which is the field an imputation starts filling from. The UTC
offset is not one of these fields.

## Usage

``` r
coarsest_unknown(x)
```

## Arguments

- x:

  A `partial_time` vector. A `timespan` has two such values, so it is an
  error of class `parttime_timespan_unsupported`; use
  [`start()`](https://rdrr.io/r/stats/start.html) or
  [`end()`](https://rdrr.io/r/stats/start.html). Anything else is an
  error of class `parttime_invalid_argument`.

## Value

A character vector with one element for each value of `x`: one of
`"year"`, `"month"`, `"day"`, `"hour"`, `"minute"` and `"second"`, or
`NA` where every field is known. A missing value also gives `NA`; use
[`is.na()`](https://rdrr.io/r/base/NA.html) to tell the two apart.

## Examples

``` r
x <- as.parttime(c("2019", "2019-03-04", "2019-03-04T10:30:15", NA))
coarsest_unknown(x)
#> [1] "month" "hour"  NA      NA     

# The CDISC date and time imputation flags (--DTF, --TMF) of a value that
# imputation completes: the date flag says which date field the imputation
# started from, and the time flag which time field, or "H" where a date
# field was imputed, so that the whole time of day was too.
level <- coarsest_unknown(x)
dtf <- c(year = "Y", month = "M", day = "D")[level]
tmf <- c(year = "H", month = "H", day = "H", hour = "H", minute = "M",
         second = "S")[level]
data.frame(value = format(x), DTF = unname(dtf), TMF = unname(tmf))
#>                                                                                                                                                       value
#> 1                                                                                                                                                    "2019"
#> 2                                                      "2019\033[38;5;246m-\033[39m\033[38;5;246m0\033[39m3\033[38;5;246m-\033[39m\033[38;5;246m0\033[39m4"
#> 3 "2019\033[38;5;246m-\033[39m\033[38;5;246m0\033[39m3\033[38;5;246m-\033[39m\033[38;5;246m0\033[39m4 10\033[38;5;246m:\033[39m30\033[38;5;246m:\033[39m15"
#> 4                                                                                                                                        \033[31mNA\033[39m
#>    DTF  TMF
#> 1    M    H
#> 2 <NA>    H
#> 3 <NA> <NA>
#> 4 <NA> <NA>
```
