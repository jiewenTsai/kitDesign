# A detail that computes its content only when opened

A
[`kit_detail()`](https://jiewentsai.github.io/kitDesign/reference/kit_detail.md)
holding one
[`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html). Shiny
does not compute outputs that are not shown, and the content of a closed
`<details>` is not shown, so the server's
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) for
`output_id` runs only when the user opens it (and again only if what it
reads changed). Use it for slow parts of a result that many users never
look at: reliability, validity, a long table. In kitsUI, the results
after excluding one item went from about 17 minutes to 5 seconds, plus
the slow part when its detail is opened.

## Usage

``` r
kit_lazy_detail(title, output_id, open = FALSE, waiting = "計算中…")
```

## Arguments

- title:

  The title, as in
  [`kit_detail()`](https://jiewentsai.github.io/kitDesign/reference/kit_detail.md).

- output_id:

  The output id; inside a module, with its namespace
  (`ns("reliability")`).

- open:

  Whether it starts open (then it computes at once).

- waiting:

  The text shown until the output arrives. The default is "計算中…"
  ("Computing...").

## Value

`<details class="kit-detail kit-lazy">` with a
[`uiOutput()`](https://rdrr.io/pkg/shiny/man/htmlOutput.html) inside.

## Details

Until the output arrives the detail shows `waiting`. To keep what was
computed when the user changes a setting and comes back, compute inside
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) through a
[`kit_memo()`](https://jiewentsai.github.io/kitDesign/reference/kit_memo.md).

Do not set
`shiny::outputOptions(output, output_id, suspendWhenHidden = FALSE)`:
the content would then be computed even when closed.

## See also

[`kit_memo()`](https://jiewentsai.github.io/kitDesign/reference/kit_memo.md),
[`kit_detail()`](https://jiewentsai.github.io/kitDesign/reference/kit_detail.md)

## Examples

``` r
kit_lazy_detail("信度", "reliability")  # "Reliability"
#> <details class="kit-detail kit-lazy">
#>   <summary>信度</summary>
#>   <div class="kit-detail-body">
#>     <div id="reliability" class="shiny-html-output">
#>       <p class="kit-lazy-wait">計算中…</p>
#>     </div>
#>   </div>
#> </details>
if (interactive()) {
  ui <- kit_page(kit_lazy_detail("Slow part", "slow"))
  server <- function(input, output, session) {
    output$slow <- shiny::renderUI({
      Sys.sleep(2)  # runs only after the detail is opened
      shiny::tags$p("done")
    })
  }
  shiny::shinyApp(ui, server)
}
```
