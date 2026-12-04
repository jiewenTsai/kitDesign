# Time the steps of a run, with peak memory

Runs each step once, in order, in the calling environment (so a step can
use what an earlier step assigned), and records the seconds it took and
the peak memory R used during it. Use it to measure an app's pipeline on
a real file before and after a change, with the same steps both times;
[`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench_compare.md)
puts the two side by side. kitsUI and kitJoin were made faster this way
(kitsUI's full run on 6,000 children x 15 waves: 1,426 s to 141 s).

## Usage

``` r
kit_bench(..., .quiet = FALSE)
```

## Arguments

- ...:

  Named steps: expressions, for example
  `read = df <- read_file(f), fit = fit <- run(df)`.

- .quiet:

  `FALSE` prints each step as it finishes.

## Value

A data.frame of class `kit_bench`: `step`, `seconds`, `peak_mb`.

## Details

Peak memory is R's own heap: `gc(reset = TRUE)` before the step, the
"max used" of [`gc()`](https://rdrr.io/r/base/gc.html) after it. Memory
that compiled code holds outside R (for example an RTMB tape) is not
counted. Run it in a fresh R session (`Rscript`), not while an app is
running, so other work does not change the numbers.

## See also

[`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench_compare.md),
[`kit_count_calls()`](https://jiewentsai.github.io/kitDesign/reference/kit_count_calls.md)

## Examples

``` r
b <- kit_bench(
  make = x <- rnorm(1e5),
  sort = y <- sort(x),
  .quiet = TRUE
)
b
#>  step seconds peak_mb
#>  make       0      82
#>  sort       0      83
```
