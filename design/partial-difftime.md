# Design: the difference of two partial times (issue 42)

Status: decided 2026-12-27 (see "Decisions"); implemented in the development
version after parttime 0.1.2, in `R/class_partial_difftime.R`.

## The request

Issue 42 asks that `partial_time - partial_time` give a "partial difftime": the
widest range of differences that the two values allow, missing-in-the-middle
values included. Before this, `x - y` was the typed `parttime_undefined_op`
error; subtracting a lubridate period (`x - days(1)`) already worked and gave a
`partial_time`, and still does.

## What the difference is

A partial time `x` stands for a set of instants: the times consistent with its
known fields, at any offset its unknown offset allows. The difference `x - y` is
the set of every `a - b` with `a` in `x` and `b` in `y`. We keep its smallest
and largest values, which gives one interval of durations:

- `lower = earliest(x) - latest(y)` and `upper = latest(x) - earliest(y)`, where
  earliest and latest are the ends of `as.timespan()` read as instants. A value
  with an unknown offset is read at the assumed offset,
  `getOption("parttime.assume_tz_offset")` (UTC by default); it is not widened
  over every possible offset. When the option is NA (no assumption), the offset
  is widened over every offset it can be: an unknown offset can be anything
  from −12:00 to +14:00, the range the comparisons and `==` use. No other
  reading is defined.
- A timespan's end is exclusive, so `upper` is exclusive and `lower` is
  exclusive too when `y`'s end is. The record keeps both inclusivities, as
  timespans do. A complete time minus a complete time gives `lower == upper`,
  an exact difference.
- A missing-in-the-middle value (`"2019---07"`) is a set of separate days, but
  we keep only its extremes: the range is the hull, as the issue asks. Within
  the hull, some durations may be impossible. The docs say so plainly.
- An unknown year makes the end unbounded on that side: `-Inf` or `Inf`, not
  NA: an unknown year can be any year, so a bound that depends on it is
  unbounded. A missing value
  on either side gives a missing difference.

Examples (UTC):

| `x` | `y` | difference |
|---|---|---|
| `"2020-03-04T10:00:00"` | `"2020-03-04T08:30:00"` | exactly 1.5 hours |
| `"2020-03-04T10:00"` | `"2020-03-04T08:30"` | 89 to 91 minutes, open at both ends, as each is known only to the minute (printed `(1.483333, 1.516667) hours`) |
| `"2020-03"` | `"2020-02-15"` | (14, 46) days, open at both ends |
| `"2020"` | `"2019"` | (0, 731) days, open at both ends |
| `parttime(2020, 3, 4, tzhour = NA)` | `"2020-03-04T00:00:00Z"` | [0, 1) days at the default assumed offset, UTC; [−14, 36) hours if the option is NA, where the start is included because +14:00 is itself a possible offset |
| `parttime(NA, 3, 1)` | `"2020"` | (−Inf, Inf) |

## The class

A new vctrs record, `partial_difftime`:

- fields `lower` and `upper` in seconds (doubles, `±Inf` allowed), and
  `lower_inclusive` and `upper_inclusive` (logical);
- validity: `lower <= upper`. An empty range cannot arise from subtraction;
- `vec_ptype_abbr` "pdtm".

Alternatives considered:

1. **Return a timespan of durations.** Timespans hold partial times, which are
   anchored to a calendar; a difference is not, so it would misuse the class.
2. **Return two `difftime`s (a list or a data frame).** This is simple, but it
   doesn't print, compare or recycle as one vector, and every downstream
   function would need both columns.
3. **Return a lubridate `Interval`.** An Interval is anchored to a start
   instant; this is not.

Chosen: the new class. It is the smallest thing that works as a vector.

## What it does

- **Construction:**
  - `x - y` for partial times;
  - a partial time on one side and a `Date`, `POSIXct` or character on the
    other, the other side read with `as.parttime()`, as the comparisons do;
  - `timespan - timespan` (and a timespan with a partial time), by the same
    rule on the span's ends.
- **Printing:** in one unit chosen for the vector, as `difftime` does, e.g.
  `(14, 46) days`. An exact value prints as `1.5 hours`, and an unbounded end
  prints as `..`, as for timespans.
- **Units:** `units(x)` and `units(x) <- "days"`, plus
  `as.numeric(x, units =)`, which gives a two-column matrix of lower and upper.
- **Accessors:** `lower(x)` and `upper(x)` each give a `difftime`.
  `as.difftime(x)` gives the exact value, and is a typed error unless
  `lower == upper`.
- **Comparison with a `difftime`** (`x < as.difftime(30, units = "days")`)
  gives the package's uncertain-logical result, so `possibly()` and
  `definitely()` apply. Two partial difftimes compare by their ranges, in the
  same way. A bare number is refused (`parttime_undefined_op`), as for partial
  times, because it has no unit.
- **vctrs:** `c()`, subsetting, `rep()` and `unique()` work through the record.
  Ordering is undefined (`parttime_timespan_unsupported`), as for timespans.
- **Undefined, with the typed error:** `+` and `*` between partial difftimes,
  and `partial_time + partial_difftime`. These could come later.

## Decisions

1. **Class:** the new `partial_difftime` vctrs record.
2. **Unknown year:** `±Inf` bounds: an unknown year can be any year, so a
   bound that depends on it is unbounded.
3. **Offsets:** a value with an unknown offset is read at the assumed offset
   (`parttime.assume_tz_offset`), not widened. Only when that option is NA is
   the offset taken to be anything from −12:00 to +14:00, the range the
   comparisons and `==` use. The comparisons and `==` always widen, so the
   two differ, and the help page says so.
4. **Hull caveat:** a note in the docs; no warning.
5. **Scope:** construction, printing, units, accessors and comparisons, as above.
6. **Name:** `partial_difftime`, abbreviated "pdtm".

## Tests

`tests/testthat/test_partial_difftime.R` checks exact values (the examples
above among them), unknown offsets under each setting of the option, unknown
years, missing values, inclusivity, recycling and length 0, the bounds against
the differences of enumerated instants, and a typed error for every refused
operation.
