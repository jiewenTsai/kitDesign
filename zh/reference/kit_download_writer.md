# 下載時才從 reactive 讀資料

從一個 reactive 和一個寫檔函式做出
[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)
的 `content`。使用者按下載時才用 `shiny::isolate(data())`
讀資料，所以按鈕只留著 reactive 和寫檔函式，不留資料。在
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) 裡直接寫的
`content` 如果用到旁邊的大表，那張表會一直留到 session 結束（kitJoin
因此多留了約 800 MB）；這個不會。

## Usage

``` r
kit_download_writer(data, writer, empty = "結果已清除，請重新執行。")
```

## Arguments

- data:

  給資料的 reactive（或任何沒有參數的函式）。

- writer:

  `function(df, file)`：把 `df` 寫到 `file`。

- empty:

  [`data()`](https://rdrr.io/r/utils/data.html) 是 `NULL` 時的訊息。

## Value

`function(file)`，給
[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)
的 `content`。

## Details

[`data()`](https://rdrr.io/r/utils/data.html) 是
`NULL`（結果已經清掉）時，下載失敗並顯示
`empty`，照原文給使用者看（[`kit_abort()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_abort.md)）。

## See also

[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)

## See also

[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)

## Examples

``` r
session <- shiny::MockShinySession$new()
data <- shiny::reactiveVal(data.frame(x = 1:3))
b <- kit_download_button(session, "dl", "CSV", "a.csv",
                         kit_download_writer(data, function(df, file) utils::write.csv(df, file)))
readLines(kit_test_download(session, "dl")$content$file)
#> [1] "\"\",\"x\"" "\"1\",1"    "\"2\",2"    "\"3\",3"   
```
