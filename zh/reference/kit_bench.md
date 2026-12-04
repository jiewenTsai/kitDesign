# 每一步的秒數與尖峰記憶體

照順序把每一步跑一次（在呼叫的環境裡，所以後面的步驟可以用前面指定的變數），記下花了幾秒、這一步裡
R 用到的
尖峰記憶體。改程式前後，用同一份真實的檔案、同樣的步驟各量一次；[`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench_compare.md)
把兩次並排。 kitsUI 與 kitJoin 就是這樣變快的（kitsUI 6,000 個孩子 × 15
波的完整分析：1,426 秒到 141 秒）。

## Usage

``` r
kit_bench(..., .quiet = FALSE)
```

## Arguments

- ...:

  有名字的步驟：運算式，例如
  `read = df <- read_file(f), fit = fit <- run(df)`。

- .quiet:

  `FALSE` 時每一步跑完就印出來。

## Value

`kit_bench` 類別的 data.frame：`step`、`seconds`、`peak_mb`。

## Details

尖峰記憶體是 R 自己的記憶體：每一步前 `gc(reset = TRUE)`，之後看
[`gc()`](https://rdrr.io/r/base/gc.html) 的 max used。編譯程式碼在 R
外面 用的記憶體（例如 RTMB 的磁帶）不算。在新的
R（`Rscript`）裡跑，不要在 app 執行時跑，免得其他工作影響數字。

## See also

[`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench_compare.md)、[`kit_count_calls()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_count_calls.md)

## See also

[`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench_compare.md),
[`kit_count_calls()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_count_calls.md)

## Examples

``` r
b <- kit_bench(
  make = x <- rnorm(1e5),
  sort = y <- sort(x),
  .quiet = TRUE
)
b
#>  step seconds peak_mb
#>  make       0     240
#>  sort       0     241
```
