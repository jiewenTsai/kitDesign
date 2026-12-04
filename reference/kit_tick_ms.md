# Wait longer while the browser tab is hidden

`kit.js` (added by
[`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md)
and
[`use_kit()`](https://jiewentsai.github.io/kitDesign/reference/use_kit.md))
sets the input `kit_visible` to `TRUE` or `FALSE` when the page connects
and whenever the tab is shown or hidden. `kit_tick_ms()` returns `ms`
while the tab is in front and at least `hidden_ms` while it is hidden,
so polling timers slow down in tabs nobody looks at. Coming back to the
tab sends `kit_visible` again, which re-runs the reactive that called
`kit_tick_ms()` at once.

## Usage

``` r
kit_tick_ms(ms, hidden_ms = 30000, session = shiny::getDefaultReactiveDomain())
```

## Arguments

- ms:

  Milliseconds while the tab is visible.

- hidden_ms:

  Milliseconds (at least) while the tab is hidden.

- session:

  The Shiny session.

## Value

A number of milliseconds, for
[`shiny::invalidateLater()`](https://rdrr.io/pkg/shiny/man/invalidateLater.html)
or
[`kit_every()`](https://jiewentsai.github.io/kitDesign/reference/kit_every.md).

## Details

It reads the input from the top-level session, so it works inside
modules too. Before the page has said anything, and outside a session,
it returns `ms`.

## See also

[`kit_every()`](https://jiewentsai.github.io/kitDesign/reference/kit_every.md),
[`kit_keep_if_changed()`](https://jiewentsai.github.io/kitDesign/reference/kit_keep_if_changed.md)

## Examples

``` r
kit_tick_ms(2000)  # outside a session: 2000
#> [1] 2000
if (interactive()) {
  server <- function(input, output, session) {
    state <- shiny::reactive({
      shiny::invalidateLater(kit_tick_ms(2000))
      Sys.time()
    })
  }
}
```
