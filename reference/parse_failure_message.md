# Format a message communicating parse failure information

Format a message communicating parse failure information

## Usage

``` r
parse_failure_message(
  input,
  output,
  mask_fail = is.na(output) & !is.na(input),
  header = "Values could not be parsed "
)
```

## Arguments

- input:

  The input provided to the parser

- output:

  The parttimes returned by the parser

## Value

A message communicating failure modes for NAs introduced into output
that were not present in the input
