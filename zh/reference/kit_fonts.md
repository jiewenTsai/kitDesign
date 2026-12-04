# app 的字型

[`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)
寫的字型：全文用 Chiron GoRound TC（字重 400、500、700），程式碼用
JetBrains Mono（400、700）。

## Usage

``` r
kit_fonts(local = getOption("kitDesign.font_local", kit_font_local_default()))
```

## Arguments

- local:

  `TRUE`：字型從這台電腦的快取送出；`FALSE`：向 Google Fonts 拿。

## Value

[`htmltools::htmlDependency()`](https://rstudio.github.io/htmltools/reference/htmlDependency.html)，名字是
`kitDesign-fonts`。

## Details

`local = TRUE`（app 裡的預設）時，字型檔第一次從 Google Fonts
下載到這台電腦的快取
（`tools::R_user_dir("kitDesign", "cache")`），之後由 app
從那裡送出：打開頁面不用等 Google，沒有網路也一樣。 第一次要幾秒（約 18
MB，同時下載）；之後不再下載。瀏覽器還是只拿頁面用到的那幾片字型（中文字型依字碼範圍切成約一百片），
所以頁面不會變重。

`local = FALSE`，或下載失敗時，頁面改成向 Google Fonts
拿字型（由瀏覽器下載；沒有網路時退回系統的無襯線字）。 `R CMD check` 和
testthat 執行時預設是 `FALSE`，檢查時不會下載字型。要一律向 Google 拿：
`options(kitDesign.font_local = FALSE)`。

[`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)（所以
[`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)
也是）已經加上它；只有頁面沒有用
[`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)
時才要自己呼叫。

## See also

[`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)

## Examples

``` r
kit_fonts(local = FALSE)$name
#> [1] "kitDesign-fonts"
```
