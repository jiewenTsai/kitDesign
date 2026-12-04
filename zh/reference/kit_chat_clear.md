# 從伺服器清空輸入框、打開或收起側欄

`kit_chat_clear()`：app 拿到訊息後清空輸入框。
`kit_chat_open()`：打開或收起側欄（例如側欄關著時回答來了，要給使用者看）。

## Usage

``` r
kit_chat_clear(id = "chat", session = shiny::getDefaultReactiveDomain())

kit_chat_open(
  id = "chat",
  open = TRUE,
  session = shiny::getDefaultReactiveDomain()
)
```

## Arguments

- id:

  側欄的名字，和
  [`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)
  一樣。在模組裡給不含 namespace 的名字： session 會加上去。

- session:

  Shiny session。

- open:

  `TRUE` 打開，`FALSE` 收起來。

## Value

`NULL`（不顯示）。

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)

## Examples

``` r
if (interactive()) {
  server <- function(input, output, session) {
    shiny::observeEvent(input$chat_submit, {
      # ... hand input$chat_submit$text to the model ...
      kit_chat_clear("chat")
    })
  }
}
```
