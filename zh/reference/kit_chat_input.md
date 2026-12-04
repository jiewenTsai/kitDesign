# 對話輸入框

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)
最下面的框：一個文字框和一排按鈕。送出按鈕和 Ctrl 或 Cmd + Enter 把
`input$<id>_submit` 設成 `list(text = , n = )`；空的訊息不送。
字會留在框裡，直到伺服器呼叫
[`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_clear.md)，
所以 app 不收的訊息（例如上一句還在回）不會不見。

## Usage

``` r
kit_chat_input(
  id = "chat",
  ...,
  placeholder = "輸入訊息…（Ctrl 或 ⌘ + Enter 送出）",
  send_label = "送出",
  rows = 3L
)
```

## Arguments

- id:

  側欄的名字，和
  [`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)
  一樣。

- ...:

  送出按鈕後面的其他按鈕或小字（例如
  `kit_button("chat_stop", "停止")`）； 小字（`kit-hint`）靠最右邊。

- placeholder:

  空的輸入框裡的提示。

- send_label:

  送出按鈕上的字。

- rows:

  輸入框顯示幾行。

## Value

`<div class="kit-chat-input">`。

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md),
[`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_clear.md)

## Examples

``` r
kit_chat_input("chat", kit_button("chat_stop", "Stop"))
#> <div class="kit-chat-input">
#>   <textarea id="chat_text" class="form-control kit-chat-text" rows="3" placeholder="輸入訊息…（Ctrl 或 ⌘ + Enter 送出）" data-kit-chat-text="chat" aria-label="輸入訊息…（Ctrl 或 ⌘ + Enter 送出）"></textarea>
#>   <div class="kit-chat-buttons">
#>     <button type="button" id="chat_send" class="btn btn-primary btn-sm" data-kit-chat-send="chat">送出</button>
#>     <button class="btn btn-default action-button btn-sm btn-outline-secondary" id="chat_stop" type="button"><span class="action-label">Stop</span></button>
#>   </div>
#> </div>
```
