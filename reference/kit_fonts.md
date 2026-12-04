# The app's typefaces

An htmlDependency with the typefaces
[`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md)
names: Chiron GoRound TC for all text (weights 400, 500, 700) and
JetBrains Mono for code (400, 700).

## Usage

``` r
kit_fonts(local = getOption("kitDesign.font_local", kit_font_local_default()))
```

## Arguments

- local:

  `TRUE`: serve the fonts from the cache on this computer; `FALSE`: link
  them from Google Fonts.

## Value

An
[`htmltools::htmlDependency()`](https://rstudio.github.io/htmltools/reference/htmlDependency.html)
named `kitDesign-fonts`.

## Details

With `local = TRUE` (the default in apps) the font files are downloaded
from Google Fonts once, into a cache on this computer
(`tools::R_user_dir("kitDesign", "cache")`), and the app serves them
from there: pages open without waiting for Google, also without a
network connection. The first time takes a few seconds (about 18 MB, in
parallel); after that nothing is downloaded. The browser still fetches
only the pieces of the typeface the page uses (a Chinese typeface is
split into about a hundred pieces by unicode range), so a page does not
get heavier.

With `local = FALSE`, or when the download fails, the page links the
typefaces from Google Fonts instead (the browser downloads them; without
a network it falls back to the system sans-serif). During `R CMD check`
and testthat the default is `FALSE`, so checks never download fonts. Set
`options(kitDesign.font_local = FALSE)` to always link them.

[`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md)
(and so
[`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md))
already adds it; call it yourself only for a page without
[`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md).

## See also

[`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md)

## Examples

``` r
kit_fonts(local = FALSE)$name
#> [1] "kitDesign-fonts"
```
