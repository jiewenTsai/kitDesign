# 對話側欄（Chat）

一邊和模型對話、一邊看得到頁面其他地方的側欄。下方角落的圓鈕打開它；側欄有標題列
（標題、一行短字例如專案、加寬和收起來的按鈕）、可以不放的一行資訊（`meta`：模型、
內容用了多少）、會捲動的對話，和輸入框。寬螢幕時頁面讓出位置，不會被蓋住。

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

  側欄的名字；輸入和元素的 id 都用它開頭。在模組裡給 `ns("chat")`。

- ...:

  對話內容：通常是
  [`shiny::uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html)。

- title:

  標題，也是圓鈕上的字。

- sub:

  標題旁邊一行短字（例如專案名稱）；文字或 output。

- meta:

  標題列下面的資訊（模型、[`kit_meter()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_meter.md)）；`NULL`
  不顯示。

- input:

  輸入框：[`kit_chat_input()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_input.md)。

- fab_state:

  圓鈕上標題後面的東西，例如
  `shiny::uiOutput("chat_state", inline = TRUE)`，
  顯示「做中…」或「做完了」。

- side:

  `"left"`（預設）或 `"right"`。

## Value

[`htmltools::tagList()`](https://rstudio.github.io/htmltools/reference/tagList.html)：圓鈕和側欄。

## Details

由
`kit.js`（[`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)
和
[`use_kit()`](https://jiewentsai.github.io/kitDesign/zh/reference/use_kit.md)
會加進頁面）負責：

- 瀏覽器記住側欄開著沒有、加寬沒有，每個 `id` 各記一份；

- `input$<id>_open` 是 `TRUE` 或 `FALSE`，伺服器可以在側欄關著時少做事；
  關著的側欄裡的 output 看不到，Shiny 不會畫；

- 每次送出（送出按鈕，或 Ctrl 或 Cmd + Enter），`input$<id>_submit` 是
  `list(text = , n = )`；拿到訊息後用
  [`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_clear.md)
  清空輸入框；

- 有新內容時對話捲到最下面，除非使用者往上捲在讀；

- app 有載 MathJax 時（例如
  [`shiny::withMathJax()`](https://rdrr.io/pkg/shiny/man/withMathJax.html)），
  [`kit_safe_markdown()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_safe_markdown.md)
  的公式會排版。

一頁放一個側欄。對話用畫
[`kit_chat_turn()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)
的 output 填進去。 送出什麼、回來什麼，由 app 決定。

## See also

[`kit_chat_input()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_input.md),
[`kit_chat_turn()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md),
[`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_clear.md),
[`kit_chat_demo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_demo.md)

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
