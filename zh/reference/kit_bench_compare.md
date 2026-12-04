# 同樣步驟的兩次計時並排

把改程式前後的兩次
[`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)
放在一起比。

## Usage

``` r
kit_bench_compare(before, after)
```

## Arguments

- before, after:

  兩個
  [`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)
  結果（或有 `step`、`seconds`、`peak_mb` 的 data.frame），用 `step`
  對齊。

## Value

data.frame：`step`、`seconds_before`、`seconds_after`、`speedup`（前 /
後）、`peak_mb_before`、`peak_mb_after`。只出現在一邊的步驟，另一邊是
`NA`。

## See also

[`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)

## See also

[`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)

## Examples

``` r
before <- data.frame(step = c("read", "fit"), seconds = c(2, 60), peak_mb = c(300, 1500))
after <- data.frame(step = c("read", "fit"), seconds = c(2, 12), peak_mb = c(300, 900))
kit_bench_compare(before, after)
#>   step seconds_before seconds_after speedup peak_mb_before peak_mb_after
#> 1 read              2             2       1            300           300
#> 2  fit             60            12       5           1500           900
```
