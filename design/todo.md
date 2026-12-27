# Work left for later

Operations that are refused today with a typed error and could be defined in a
later release. Each entry says what it would mean, where it is refused now, and
which design note it comes from. An entry leaves this file in the change that
implements it.

## Arithmetic with `partial_difftime`

From `design/partial-difftime.md`. Each of these raises `parttime_undefined_op`
today.

- **Adding two partial difftimes** (`d1 + d2`, and `d1 - d2`): the range of
  sums is `[lower1 + lower2, upper1 + upper2]`, an end inclusive only where
  both ends it comes from are. `d1 - d2` is `d1 + (-d2)`, with unary minus
  swapping the ends and their inclusivities.
- **Scaling by a number** (`d * k`, `k * d`, `d / k`): multiply both ends,
  swapping them (with their inclusivities) for a negative `k`. An unbounded end
  stays unbounded; `k = 0` gives exactly zero, except that an unbounded end
  times zero has to be decided (NA or a typed error).
- **Adding a difference to a partial time** (`partial_time + partial_difftime`,
  and minus): the result is the set of times `a + d`. That is a range of times,
  not a `partial_time`, so it would return a `timespan` from
  `earliest(x) + lower` to `latest(x) + upper`, and needs a decision on what to
  return when an end is unbounded.
