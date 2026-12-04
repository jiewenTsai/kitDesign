# Summary card at the end of a turn

A card under a finished turn that says at a glance what came out and
what the user must decide: a status chip, one line of result, the
question, the choices, and a recommendation. On the latest turn each
choice is a button: pressing it puts its text in the input box and (with
`send = TRUE`) sends it, so the user can answer with one click. On older
turns the choices are plain text, since answering them would be out of
date.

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

  `"done"`, `"pass"`, `"fail"` or `"wait"` (the user must decide).
  `"wait"` is drawn the strongest.

- result:

  One line on what came out, or `NULL`.

- ask:

  The one question for the user, or `NULL`.

- options:

  Character vector of choices (numbered when drawn), or `NULL`.

- suggest:

  A recommendation and why, in one line, or `NULL`.

- id:

  The panel's name, as in
  [`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md):
  the choice buttons fill its input box.

- latest:

  `TRUE` on the latest turn: choices are buttons.

- send:

  `TRUE` (default): a choice button also sends; `FALSE`: it only fills
  the box.

- labels:

  Words for the four status chips, named `done`, `pass`, `fail`, `wait`.

## Value

`<div class="kit-chat-summary kit-chat-summary-<status>">`.

## Details

Where the fields come from is up to the app: for example, ask the model
to end each reply with a short block of `status:`, `result:`, `ask:`,
`option:` and `suggest:` lines, and read them from the reply.

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md),
[kit_chat_blocks](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)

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
