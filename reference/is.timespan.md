# Deprecated: check for a parttime timespan

`is.timespan()` is deprecated and will be removed in a future release:
use
[`is_timespan()`](https://humanpred.github.io/parttime/reference/is_timespan.md).
It masks
[`lubridate::is.timespan()`](https://lubridate.tidyverse.org/reference/is.timespan.html),
which asks whether an object is a lubridate duration, period or
interval, so the answer for the same object depended on which package
was attached last.

## Usage

``` r
is.timespan(x)
```

## Arguments

- x:

  object to test

## Value

As
[`is_timespan()`](https://humanpred.github.io/parttime/reference/is_timespan.md),
with a warning of class `"parttime_deprecated"` (and
`"deprecatedWarning"`, as
[`.Deprecated()`](https://rdrr.io/r/base/Deprecated.html) gives) on each
call.
