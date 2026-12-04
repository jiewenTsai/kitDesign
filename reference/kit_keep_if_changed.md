# A reactive value that changes only when its value does

Follows `r()`, but only passes a new value on when it differs
([`identical()`](https://rdrr.io/r/base/identical.html)) from the last
one. Outputs that read it are not drawn again when a timer re-reads a
state that has not changed.

## Usage

``` r
kit_keep_if_changed(r, initial = NULL)
```

## Arguments

- r:

  A reactive expression (or any function that reads reactive values).

- initial:

  The value before `r()` has given one.

## Value

A function with no arguments that returns the kept value; call it in
reactive code like a reactive expression.

## Details

This matters for
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html): each redraw
makes the browser send the visibility of every output on the page back
to the server (the `.clientdata_output_*_hidden` inputs), and those
messages wake every reactive that depends on them. A state polled every
few seconds and passed straight to
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) keeps the
app busy even when nothing happens.

When `r()` stops with
[`shiny::req()`](https://rdrr.io/pkg/shiny/man/req.html) or
[`shiny::validate()`](https://rdrr.io/pkg/shiny/man/validate.html), the
last value is kept.

## See also

[`kit_every()`](https://jiewentsai.github.io/kitDesign/reference/kit_every.md),
[`kit_tick_ms()`](https://jiewentsai.github.io/kitDesign/reference/kit_tick_ms.md)

## Examples

``` r
if (interactive()) {
  server <- function(input, output, session) {
    now <- shiny::reactive({
      shiny::invalidateLater(2000)
      list.files(tempdir())
    })
    files <- kit_keep_if_changed(now)
    output$files <- shiny::renderUI(shiny::tags$ul(lapply(files(), shiny::tags$li)))
  }
}
```
