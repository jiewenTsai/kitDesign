# Write a download from a reactive, read on click

Makes the `content` of
[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_button.md)
from a reactive and a writer. The data are read with
`shiny::isolate(data())` when the user clicks download, so the button
keeps only the reactive and the writer, not the data. A `content`
written inside
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) next to a
large table keeps that table for as long as the session lives; this does
not.

## Usage

``` r
kit_download_writer(data, writer, empty = "結果已清除，請重新執行。")
```

## Arguments

- data:

  A reactive (or any function with no arguments) that gives the data.

- writer:

  `function(df, file)`: writes `df` to `file`.

- empty:

  The message when [`data()`](https://rdrr.io/r/utils/data.html) is
  `NULL`. The default is "結果已清除，請重新執行。" ("The result was
  cleared; run again.").

## Value

`function(file)`, for `content` of
[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_button.md).

## Details

When [`data()`](https://rdrr.io/r/utils/data.html) is `NULL` (the result
was cleared), the download fails with `empty`, shown to the user as
written
([`kit_abort()`](https://jiewentsai.github.io/kitDesign/reference/kit_abort.md)).

## See also

[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_button.md)

## Examples

``` r
session <- shiny::MockShinySession$new()
data <- shiny::reactiveVal(data.frame(x = 1:3))
b <- kit_download_button(session, "dl", "CSV", "a.csv",
                         kit_download_writer(data, function(df, file) utils::write.csv(df, file)))
readLines(kit_test_download(session, "dl")$content$file)
#> [1] "\"\",\"x\"" "\"1\",1"    "\"2\",2"    "\"3\",3"   
```
