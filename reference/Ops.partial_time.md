# Handler for Ops generics for partial_time objects

Handler for Ops generics for partial_time objects

## Usage

``` r
# S3 method for class 'partial_time'
Ops(e1, e2)
```

## Arguments

- e1:

  objects

- e2:

  objects

## Value

the binary operator result of `partial_time` `e1` with `e2`. See Details
for more information on operator behaviors.

## Details

The six comparison operators and `-` are defined. `==` and `!=` compare
the fields of the two values; for `<`, `<=`, `>` and `>=` the values are
first converted to timespans. `x - y` gives the range of differences
between the times the two can denote, a
[partial_difftime](https://humanpred.github.io/parttime/reference/partial_difftime.md),
and so does [`diff()`](https://rdrr.io/r/base/diff.html). Every other
operator, such as `+` with a number or a unary `-`, stops with an error
of class `parttime_undefined_op` that names the operator and the classes
of its operands, as `-` does with a number. Adding a lubridate `Period`,
or subtracting one, has a method of its own.

`<`, `<=`, `>` and `>=` answer for every time the two values can denote:
an unknown field can be anything in its range, an unknown year any year
at all, and an unknown offset anything from -12:00 to +14:00. The answer
is `TRUE` when the relation holds for every such pair of times, `FALSE`
when it holds for none, and `NA` otherwise. The result also answers at
each field, for
[`definitely()`](https://humanpred.github.io/parttime/reference/definitely.md)
and
[`possibly()`](https://humanpred.github.io/parttime/reference/possibly.md)
with `by`: there the two values are compared truncated to that field, so
`"2019-05" < "2019-06"` is `FALSE` by year and `TRUE` by month. An open
end of a timespan likewise reaches before or after any time, so March of
an unknown year is neither before year -1 nor after 10001, and
`timespan(NA, "2015")` is neither before nor after -0044.

`==` is `TRUE` only for two values that each denote one time, and the
same one. It is `FALSE` when one value ends before the other begins, or
when both are recorded at the same offset and a field known to both
differs. In every other case it is `NA`; that includes two values at
different or unknown offsets whose times interleave without ever
coinciding. `!=` is the negation of `==`.

A `Date`, a `POSIXct` or `POSIXlt`, or a character vector on either side
of a comparison is read with
[`as.parttime()`](https://humanpred.github.io/parttime/reference/as.parttime.md)
first. A `Date` therefore compares as a day whose time of day is
unknown, at the assumed UTC offset, and a date-time as the one time it
is, at its own UTC offset. A value of any other type is an error.

A bare `NA`, which is logical, compares as a missing value, so `x == NA`
is `NA` for every element. A missing number is still a number:
`x == NA_real_` and `x == NA_integer_` stop with the error that the
operator is not defined for a `partial_time` and a number, as `x == 1`
does.

The two sides are recycled to a common length by the rules of
[`vctrs::vec_recycle_common()`](https://vctrs.r-lib.org/reference/vec_recycle.html):
a side of length one is repeated, and any other pair of unequal lengths
is an error.

## See also

possibly definitely

## Examples

``` r
#                 when assume_tz "GMT"         when assume_tz NA
#                 ---------------------------  ---------------------------
#                 raw    possibly  definitely  raw   possibly  definitely
#                 -----  --------- ----------  ----- --------- -----------
#     1998 < 1999 TRUE   TRUE      TRUE        NA    TRUE      FALSE
#     1998 < 1997 FALSE  FALSE     FALSE       NA    TRUE      FALSE
#     1999 < 1999 NA     TRUE      FALSE       NA    TRUE      FALSE
# 1998 < 1999/1/3 TRUE   TRUE      TRUE        TRUE  TRUE      TRUE

parttime(1998) < parttime(1999)
#> [1] TRUE
parttime(1998) < parttime(1997)
#> [1] FALSE
parttime(1999) < parttime(1999)
#> [1] NA
parttime(1998) < parttime(1999, 1, 3)
#> [1] TRUE
```
