# 值變了才變的 reactive 值

跟著
`r()`，但只有和上一個值不同（[`identical()`](https://rdrr.io/r/base/identical.html)）時才往下傳。
計時器重讀一個沒變的狀態時，讀它的 output 不會重畫。

## Usage

``` r
kit_keep_if_changed(r, initial = NULL)
```

## Arguments

- r:

  一個 reactive expression（或任何讀 reactive 值的函式）。

- initial:

  `r()` 還沒給值之前的值。

## Value

沒有參數的函式，回傳留著的值；在 reactive 程式碼裡像 reactive expression
一樣呼叫。

## Details

這對 [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html)
很重要：每重畫一次，瀏覽器就把頁面上每個 output 看不看得到送回伺服器
（`.clientdata_output_*_hidden` 這些 input），這些訊息又叫醒依賴它們的
reactive。 每幾秒輪詢一次、直接交給
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html)
的狀態，就算什麼事都沒發生，也讓 app 一直忙。

`r()` 被 [`shiny::req()`](https://rdrr.io/pkg/shiny/man/req.html) 或
[`shiny::validate()`](https://rdrr.io/pkg/shiny/man/validate.html)
擋下時，保留上一個值。

## See also

[`kit_every()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_every.md),
[`kit_tick_ms()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_tick_ms.md)

## Examples

``` r
if (interactive()) {
  server <- function(input, output, session) {
    now <- shiny::reactive({
      shiny::invalidateLater(2000)
      list.files(tempdir())
    })
    files <- kit_keep_if_changed(now)
    output$files <- shiny::renderUI(shiny::tags$ul(lapply(files(), shiny::tags$li)))
  }
}
```
