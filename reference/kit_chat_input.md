# Chat input box

The box at the bottom of
[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md):
a text area and a row of buttons. The send button and Ctrl or Cmd +
Enter set `input$<id>_submit` to `list(text = , n = )`; an empty message
is not sent. The text stays in the box until the server calls
[`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_clear.md),
so a message the app refuses (for example while a reply is still coming)
is not lost.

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

  The panel's name, as in
  [`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md).

- ...:

  More buttons or small text after the send button (for example
  `kit_button("chat_stop", "Stop")`); small text (`kit-hint`) goes to
  the right end.

- placeholder:

  The hint inside the empty box.

- send_label:

  The send button's label.

- rows:

  Lines of text the box shows.

## Value

`<div class="kit-chat-input">`.

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md),
[`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_clear.md)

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
