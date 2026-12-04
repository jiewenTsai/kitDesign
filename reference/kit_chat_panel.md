# Chat side panel

A side panel for talking to a model while the rest of the page stays in
view. A round button at the bottom corner opens it; the panel has a
title bar (title, a short line such as the project, a button that makes
it wider and one that closes it), an optional line of facts (`meta`:
model, how full the context is), the conversation, which scrolls, and
the input box. On wide screens the page moves aside instead of being
covered.

## Usage

``` r
kit_chat_panel(
  id = "chat",
  ...,
  title = "對話",
  sub = NULL,
  meta = NULL,
  input = kit_chat_input(id),
  fab_state = NULL,
  side = c("left", "right")
)
```

## Arguments

- id:

  The panel's name; inputs and the element ids start with it. Inside a
  module, pass `ns("chat")`.

- ...:

  The conversation: usually
  [`shiny::uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html)s.

- title:

  The title, also the label of the round button.

- sub:

  A short line next to the title (for example the project); text or an
  output.

- meta:

  Facts under the title bar (model,
  [`kit_meter()`](https://jiewentsai.github.io/kitDesign/reference/kit_meter.md)s);
  `NULL` for none.

- input:

  The input box:
  [`kit_chat_input()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_input.md).

- fab_state:

  Something to show on the round button after the title, such as
  `shiny::uiOutput("chat_state", inline = TRUE)` saying "working..." or
  "answered".

- side:

  `"left"` (default) or `"right"`.

## Value

A
[`htmltools::tagList()`](https://rstudio.github.io/htmltools/reference/tagList.html):
the round button and the panel.

## Details

`kit.js` (added by
[`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md)
and
[`use_kit()`](https://jiewentsai.github.io/kitDesign/reference/use_kit.md))
runs it:

- the browser remembers whether the panel was open and wide, per `id`;

- `input$<id>_open` is `TRUE` or `FALSE`, so the server can skip work
  while the panel is closed; outputs inside a closed panel are hidden,
  and Shiny does not draw them;

- `input$<id>_submit` is `list(text = , n = )` each time the user sends
  (the send button, or Ctrl or Cmd + Enter); clear the box with
  [`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_clear.md)
  once the message is taken;

- the conversation follows new text to the end, unless the user has
  scrolled up to read;

- formulas from
  [`kit_safe_markdown()`](https://jiewentsai.github.io/kitDesign/reference/kit_safe_markdown.md)
  are typeset when the app loads MathJax (for example with
  [`shiny::withMathJax()`](https://rdrr.io/pkg/shiny/man/withMathJax.html)).

Put one panel on a page. Fill the conversation with outputs
([`shiny::uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html))
that draw
[`kit_chat_turn()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)s.
What is sent, and what comes back, is up to the app.

## See also

[`kit_chat_input()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_input.md),
[`kit_chat_turn()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md),
[`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_clear.md),
[`kit_chat_demo()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_demo.md)

## Examples

``` r
kit_chat_panel("chat", shiny::uiOutput("chat_log"), title = "Chat")
#> <button type="button" id="chat_fab" class="kit-chat-fab kit-chat-left" data-kit-chat-toggle="chat" aria-controls="chat_panel" aria-expanded="false">
#>   <span class="kit-chat-fab-label">Chat</span>
#> </button>
#> <div id="chat_panel" class="kit-chat-panel kit-chat-left" data-kit-chat="chat" data-side="left" role="complementary" aria-label="Chat">
#>   <div class="kit-chat-top">
#>     <strong>Chat</strong>
#>     <span class="kit-chat-sub"></span>
#>     <button type="button" class="btn btn-sm kit-chat-iconbtn" data-kit-chat-wide="chat" title="加寬或縮窄" aria-label="加寬或縮窄">↔</button>
#>     <button type="button" class="btn btn-sm kit-chat-iconbtn" data-kit-chat-close="chat" title="收起來" aria-label="收起來">✕</button>
#>   </div>
#>   <div id="chat_scroll" class="kit-chat-scroll">
#>     <div id="chat_log" class="shiny-html-output"></div>
#>   </div>
#>   <div class="kit-chat-input">
#>     <textarea id="chat_text" class="form-control kit-chat-text" rows="3" placeholder="輸入訊息…（Ctrl 或 ⌘ + Enter 送出）" data-kit-chat-text="chat" aria-label="輸入訊息…（Ctrl 或 ⌘ + Enter 送出）"></textarea>
#>     <div class="kit-chat-buttons">
#>       <button type="button" id="chat_send" class="btn btn-primary btn-sm" data-kit-chat-send="chat">送出</button>
#>     </div>
#>   </div>
#> </div>
if (interactive()) kit_chat_demo()
```
