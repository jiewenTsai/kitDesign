# 對話側欄範例 app

一個有
[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)
的小 app，回答就是把你說的話照著回給你，不接模型也能試側欄：
送出一句話，看到一輪對話，裡面有做了什麼的那幾行、有公式和表格的
Markdown 回答、狀態列， 和按一下選項就回答的摘要卡。原始碼在
`system.file("examples/chat", package = "kitDesign")`。

## Usage

``` r
kit_chat_demo(...)
```

## Arguments

- ...:

  傳給 [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html)
  的參數。

## Value

[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html)
的結果（app 關掉時）。

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md),
[`kit_gallery()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_gallery.md)

## Examples

``` r
if (interactive()) kit_chat_demo()
```
