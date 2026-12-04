# 一次執行的快取：算過的留著

結果裡慢的部分：同一個鍵只算一次，下次再要同一個鍵時直接給留著的值。使用者改了一個設定、大部分沒變時用它，
例如十五個波次裡的一個，或題目沒變的分數對照表。kitsUI
排除一題後改回全部題目，以前要約 4 分鐘，用這樣的快取後 1 秒。

## Usage

``` r
kit_memo(max_mb = Inf)
```

## Arguments

- max_mb:

  最多留幾 MB；`Inf`（預設）全部留著。

## Value

一個 `kit_memo` 物件（一組函式）：

- `get(key, compute)`：`key` 留著的值；沒有時呼叫
  `compute()`（沒有參數的函式）並留下來；

- `has(key)`：`key` 有沒有留著的值；

- `clear()`：全部清掉；

- `keys()`：留著的鍵，舊的在前；

- `size()`：留著幾個值。

## Details

鍵是一個或幾個字串（波次、題目名稱、設定）。每一段前面寫上它的長度，所以
`c("a b", "c")` 和 `c("a", "b c")`
是不同的鍵，名字裡有什麼字都一樣。會改變結果的每一個輸入都要放進鍵裡。

`compute` 出錯不會被接住，也不留。`NULL` 和其他值一樣留著。有 `max_mb`
時，留著的值超過 `max_mb` MB 就從最舊的丟（用
[`utils::object.size()`](https://rdrr.io/r/utils/object.size.html)
量，只算 R 物件）。

一個快取屬於一個結果：資料或結果清掉時，快取也要清。[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)
回傳一個（`memo`）， 每次執行和結果過期時自動清掉。

## See also

[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)（`memo`）、[`kit_lazy_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_lazy_detail.md)、[`kit_file_cache()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_file_cache.md)（檔案）

## See also

[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)
(`memo`),
[`kit_lazy_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_lazy_detail.md),
[`kit_file_cache()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_file_cache.md)
(for files)

## Examples

``` r
memo <- kit_memo()
slow_mean <- function(wave, items) {
  memo$get(c("mean", wave, items), function() {
    message("computing wave ", wave)
    mean(seq_along(items))
  })
}
slow_mean("w1", c("a1", "a2"))  # computes
#> computing wave w1
#> [1] 1.5
slow_mean("w1", c("a1", "a2"))  # kept
#> [1] 1.5
slow_mean("w1", "a1")           # another key: computes
#> computing wave w1
#> [1] 1
memo$size()
#> [1] 2
memo$clear()
```
