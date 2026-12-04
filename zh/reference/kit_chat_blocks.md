# 一輪對話的各個區塊

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)
裡一輪一輪顯示的東西：

- `kit_chat_turn()` 裝一輪：使用者的話，然後回來的東西；

- `kit_chat_user()`：使用者的話，照打的樣子（保留換行，不當
  Markdown），加上送出時間；

- `kit_chat_reply()`：模型的回答，用
  [`kit_safe_markdown()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_safe_markdown.md)
  顯示；

- `kit_chat_tools()`：模型在兩段話之間做了什麼（每件一短行，例如「讀了
  plan.md」），小的等寬字；

- `kit_chat_note()`：關於對話本身的一行（壓縮過了、開了新對話）；

- `kit_chat_wait()`：回答還在來時的「正在做…」；

- `kit_chat_status()`：一輪做完後下面那一行（完成、12
  秒、花費），各段用中間點隔開；

- `kit_chat_alert()`：一輪下面要使用者處理的事：被擋下的動作、等著開始的長工作。按鈕放在裡面。

## Usage

``` r
kit_chat_turn(..., running = FALSE, class = NULL)

kit_chat_user(text, when = NULL)

kit_chat_reply(text, markdown = TRUE)

kit_chat_tools(lines)

kit_chat_note(...)

kit_chat_wait(text = "正在做…")

kit_chat_status(..., state = "done")

kit_chat_alert(title = NULL, ..., warn = TRUE)
```

## Arguments

- ...:

  `kit_chat_turn()`：各個區塊。`kit_chat_note()` 和
  `kit_chat_alert()`：內容。 `kit_chat_status()`：這一行的各段；`NULL`
  和空的段不放。

- running:

  回答還在來時是 `TRUE`。

- class:

  另外加的 class。

- text:

  訊息（`kit_chat_user()`）、Markdown（`kit_chat_reply()`），或等待那一行（`kit_chat_wait()`）。

- when:

  什麼時候送的（文字），或 `NULL`。

- markdown:

  `FALSE`：回答照純文字顯示。

- lines:

  文字向量，一個動作一行；空的就不畫。

- state:

  狀態的種類：`"done"`、`"running"`、`"error"` 或
  `"stopped"`；出錯是紅字。

- title:

  粗體的第一行，或 `NULL`。

- warn:

  `TRUE`（預設）：黃色，要使用者處理；`FALSE`：天藍，只是告知。

## Value

HTML 標籤（`lines` 是空的時，`kit_chat_tools()` 給 `NULL`）。

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md),
[`kit_chat_summary()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_summary.md),
[`kit_meter()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_meter.md)

## Examples

``` r
kit_chat_turn(
  kit_chat_user("Run the gates", when = "2026-12-05 10:02"),
  kit_chat_tools(c("read plan.md", "ran Rscript gates.R")),
  kit_chat_reply("Gate 2 **failed**: the straw man is too weak."),
  kit_chat_status("done", "41 s", "US$0.12"),
  kit_chat_alert("Refused", shiny::tags$code("rm -rf out/"), kit_button("allow", "Allow once"))
)
#> <div class="kit-chat-turn">
#>   <div class="kit-chat-user">
#>     <span class="kit-chat-when">2026-12-05 10:02</span>
#>     <div class="kit-chat-user-text">Run the gates</div>
#>   </div>
#>   <div class="kit-chat-tools">
#>     <div>read plan.md</div>
#>     <div>ran Rscript gates.R</div>
#>   </div>
#>   <div class="kit-chat-reply"><p>Gate 2 <strong>failed</strong>: the straw man is too weak.</p>
#> </div>
#>   <div class="kit-chat-status kit-chat-st-done">done · 41 s · US$0.12</div>
#>   <div class="kit-chat-alert">
#>     <strong class="kit-chat-alert-title">Refused</strong>
#>     <code>rm -rf out/</code>
#>     <button class="btn btn-default action-button btn-sm btn-outline-secondary" id="allow" type="button"><span class="action-label">Allow once</span></button>
#>   </div>
#> </div>
```
