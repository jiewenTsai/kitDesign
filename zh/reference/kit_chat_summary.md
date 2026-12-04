# 一輪結束的摘要卡

一輪做完後下面的卡片，一眼看出做出了什麼、使用者要決定什麼：狀態標籤、一行結果、問題、選項，
和建議。最新一輪的每個選項是按鈕：按下去，選項的字放進輸入框，並且（`send = TRUE`
時）送出，
使用者按一下就回答了。之前的輪次選項只是文字，因為現在回答已經過時。

## Usage

``` r
kit_chat_summary(
  status = c("done", "pass", "fail", "wait"),
  result = NULL,
  ask = NULL,
  options = NULL,
  suggest = NULL,
  id = "chat",
  latest = TRUE,
  send = TRUE,
  labels = c(done = "完成", pass = "通過", fail = "沒過", wait = "等你決定")
)
```

## Arguments

- status:

  `"done"`、`"pass"`、`"fail"` 或 `"wait"`（要使用者決定）。`"wait"`
  畫得最醒目。

- result:

  一行：做出了什麼，或 `NULL`。

- ask:

  要問使用者的那一個問題，或 `NULL`。

- options:

  選項的文字向量（畫的時候加編號），或 `NULL`。

- suggest:

  一行建議和理由，或 `NULL`。

- id:

  側欄的名字，和
  [`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)
  一樣：選項按鈕填進它的輸入框。

- latest:

  最新一輪是 `TRUE`：選項是按鈕。

- send:

  `TRUE`（預設）：按選項也直接送出；`FALSE`：只填進輸入框。

- labels:

  四種狀態標籤的字，名字是 `done`、`pass`、`fail`、`wait`。

## Value

`<div class="kit-chat-summary kit-chat-summary-<status>">`。

## Details

這些欄位從哪裡來由 app 決定：例如請模型每次回答最後附一小段
`status:`、`result:`、 `ask:`、`option:`、`suggest:`
的行，再從回答裡讀出來。

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md),
[kit_chat_blocks](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)

## Examples

``` r
kit_chat_summary("wait", result = "Gate 2 failed", ask = "Which straw man?",
                 options = c("Keep the old one", "Use the stronger one"),
                 suggest = "The stronger one: reviewers will ask for it.")
#> <div class="kit-chat-summary kit-chat-summary-wait">
#>   <div class="kit-chat-summary-head">
#>     <span class="kit-chat-chip">等你決定</span>
#>     <span class="kit-chat-summary-result">Gate 2 failed</span>
#>   </div>
#>   <div class="kit-chat-summary-ask">Which straw man?</div>
#>   <div class="kit-chat-summary-options">
#>     <button type="button" class="btn btn-sm kit-chat-option" data-kit-chat-fill="chat" data-kit-chat-go="1" data-text="1. Keep the old one">1. Keep the old one</button>
#>     <button type="button" class="btn btn-sm kit-chat-option" data-kit-chat-fill="chat" data-kit-chat-go="1" data-text="2. Use the stronger one">2. Use the stronger one</button>
#>   </div>
#>   <div class="kit-chat-summary-suggest">
#>     <strong>建議：</strong>
#>     The stronger one: reviewers will ask for it.
#>   </div>
#> </div>
```
