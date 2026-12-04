# Chat panel demo app

A small app with
[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md)
that answers by echoing, so the panel can be tried without a model: send
a message, see a turn with tool lines, a reply in Markdown with a
formula and a table, a status line and a summary card whose choices
answer with one click. The source is in
`system.file("examples/chat", package = "kitDesign")`.

## Usage

``` r
kit_chat_demo(...)
```

## Arguments

- ...:

  Arguments passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html).

## Value

The result of
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html) (when the
app closes).

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md),
[`kit_gallery()`](https://jiewentsai.github.io/kitDesign/reference/kit_gallery.md)

## Examples

``` r
if (interactive()) kit_chat_demo()
```
