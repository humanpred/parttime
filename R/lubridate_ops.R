# A partial_time, a timespan and a partial_difftime have no operator with a
# lubridate Period, Duration or Interval, but for the partial_time plus or
# minus a Period (see add_period()), whose methods for `+` and `-` are found
# before these.  Without these methods lubridate's own, written for any class
# on the other side, are reached first, and they stop with untyped errors that
# differ by operator and order.  The file comes after those defining the
# classes.
for (parttime_class in c("partial_time", "timespan", "partial_difftime")) {
  for (lubridate_class in c("Period", "Duration", "Interval")) {
    for (group in c("Arith", "Compare", "Logic")) {
      methods::setMethod(
        group,
        methods::signature(parttime_class, lubridate_class),
        function(e1, e2) stop_undefined_op(.Generic, e1, e2)
      )
      methods::setMethod(
        group,
        methods::signature(lubridate_class, parttime_class),
        function(e1, e2) stop_undefined_op(.Generic, e1, e2)
      )
    }
  }
}
rm(parttime_class, lubridate_class, group)
