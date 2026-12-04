# 數一個函式被呼叫幾次（測試用）

包住一個函式，讓測試檢查慢的步驟只在該跑的時候跑：每次執行一次，使用者打開結果頁或細節列時不再跑。
把 `counted$fn` 傳給 app 要的函式，在
[`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html)
裡操作，再檢查 `counted$n()`。

## Usage

``` r
kit_count_calls(f)
```

## Arguments

- f:

  函式。

## Value

一個 list：`fn`（呼叫 `f` 並計數）、`n()`（目前的次數）、`reset()`。

## See also

[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)、[`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)

## See also

[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md),
[`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)

## Examples

``` r
counted <- kit_count_calls(function(x) x + 1)
counted$fn(1)
#> [1] 2
counted$fn(2)
#> [1] 3
counted$n()
#> [1] 2
```
