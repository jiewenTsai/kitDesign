# Compare two timings of the same steps

Compare two timings of the same steps

## Usage

``` r
kit_bench_compare(before, after)
```

## Arguments

- before, after:

  Two
  [`kit_bench()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench.md)
  results (or data.frames with `step`, `seconds`, `peak_mb`), matched by
  `step`.

## Value

A data.frame: `step`, `seconds_before`, `seconds_after`, `speedup`
(before / after), `peak_mb_before`, `peak_mb_after`. Steps in only one
of them have `NA` for the other.

## See also

[`kit_bench()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench.md)

## Examples

``` r
before <- data.frame(step = c("read", "fit"), seconds = c(2, 60), peak_mb = c(300, 1500))
after <- data.frame(step = c("read", "fit"), seconds = c(2, 12), peak_mb = c(300, 900))
kit_bench_compare(before, after)
#>   step seconds_before seconds_after speedup peak_mb_before peak_mb_after
#> 1 read              2             2       1            300           300
#> 2  fit             60            12       5           1500           900
```
