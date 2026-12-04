# Clear or open the chat panel from the server

`kit_chat_clear()` empties the input box once the app has taken the
message. `kit_chat_open()` opens or closes the panel (for example to
show an answer that came while it was closed).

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

  The panel's name, as in
  [`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md).
  Inside a module, the name without the namespace: the session adds it.

- session:

  The Shiny session.

- open:

  `TRUE` opens, `FALSE` closes.

## Value

`NULL`, invisibly.

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md)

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
