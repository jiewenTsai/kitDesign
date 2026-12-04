# Blocks of a conversation

The pieces
[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md)
shows, one turn at a time:

- `kit_chat_turn()` holds one turn: the user's message, then what came
  back;

- `kit_chat_user()`: the user's message, as typed (line breaks kept, no
  Markdown), with the time it was sent;

- `kit_chat_reply()`: the model's answer, as
  [`kit_safe_markdown()`](https://jiewentsai.github.io/kitDesign/reference/kit_safe_markdown.md);

- `kit_chat_tools()`: what the model did between its messages (one short
  line each, such as "read plan.md"), in small monospace;

- `kit_chat_note()`: a line about the conversation itself (it was
  compacted, a new one started);

- `kit_chat_wait()`: "working..." while the answer is still coming;

- `kit_chat_status()`: the line under a finished turn (done, 12 s, the
  cost), parts joined with a middle dot;

- `kit_chat_alert()`: something under a turn that needs the user: an
  action that was refused, a long job waiting to start. Buttons go
  inside.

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

  For `kit_chat_turn()`: the blocks. For `kit_chat_note()` and
  `kit_chat_alert()`: the content. For `kit_chat_status()`: the parts of
  the line; `NULL` and empty parts are left out.

- running:

  `TRUE` while the answer is still coming.

- class:

  An extra class.

- text:

  The message (`kit_chat_user()`), the Markdown (`kit_chat_reply()`), or
  the waiting line (`kit_chat_wait()`).

- when:

  When it was sent (text), or `NULL`.

- markdown:

  `FALSE` shows the reply as plain text.

- lines:

  Character vector, one line per action; nothing is drawn when it is
  empty.

- state:

  The kind of status: `"done"`, `"running"`, `"error"` or `"stopped"`;
  an error is shown in red.

- title:

  A bold first line, or `NULL`.

- warn:

  `TRUE` (default): yellow, needs the user; `FALSE`: sky blue, for
  information.

## Value

An HTML tag (`kit_chat_tools()` gives `NULL` when `lines` is empty).

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md),
[`kit_chat_summary()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_summary.md),
[`kit_meter()`](https://jiewentsai.github.io/kitDesign/reference/kit_meter.md)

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
