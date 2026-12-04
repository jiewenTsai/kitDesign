# 打開才計算的細節

裝著一個 [`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html)
的
[`kit_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_detail.md)。Shiny
不算看不到的 output，收起來的 `<details>` 裡的內容看不到，所以伺服器端
`output_id` 的
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html)
要等使用者打開才執行（之後只有它讀的東西變了才重算）。
給很多人不會看的慢部分用：信度、效度、很長的表。kitsUI
排除一題後的結果，從約 17 分鐘變成 5 秒，慢的部分打開時才算。

## Usage

``` r
kit_lazy_detail(title, output_id, open = FALSE, waiting = "計算中…")
```

## Arguments

- title:

  標題，和
  [`kit_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_detail.md)
  一樣。

- output_id:

  output 的 id；在模組裡要加命名空間（`ns("reliability")`）。

- open:

  一開始是否打開（打開就馬上算）。

- waiting:

  output 回來之前顯示的字。

## Value

`<details class="kit-detail kit-lazy">`，裡面一個
[`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html)。

## Details

output 回來之前顯示 `waiting`。要讓使用者改了設定再改回來時不重算，在
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) 裡透過
[`kit_memo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_memo.md)
計算。

不要設
`shiny::outputOptions(output, output_id, suspendWhenHidden = FALSE)`：那樣收起來也會算。

## See also

[`kit_memo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_memo.md)、[`kit_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_detail.md)

## See also

[`kit_memo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_memo.md),
[`kit_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_detail.md)

## Examples

``` r
kit_lazy_detail("信度", "reliability")  # "Reliability"
#> <details class="kit-detail kit-lazy">
#>   <summary>信度</summary>
#>   <div class="kit-detail-body">
#>     <div id="reliability" class="shiny-html-output">
#>       <p class="kit-lazy-wait">計算中…</p>
#>     </div>
#>   </div>
#> </details>
if (interactive()) {
  ui <- kit_page(kit_lazy_detail("Slow part", "slow"))
  server <- function(input, output, session) {
    output$slow <- shiny::renderUI({
      Sys.sleep(2)  # runs only after the detail is opened
      shiny::tags$p("done")
    })
  }
  shiny::shinyApp(ui, server)
}
```
