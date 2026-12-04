# 分頁在後面時等久一點

`kit.js`（[`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)
與
[`use_kit()`](https://jiewentsai.github.io/kitDesign/zh/reference/use_kit.md)
會加）在頁面連上時、以及每次分頁被切到前面或後面時， 把 input
`kit_visible` 設成 `TRUE` 或 `FALSE`。`kit_tick_ms()` 在分頁在前面時回傳
`ms`， 藏起來時至少
`hidden_ms`，沒人看的分頁就少輪詢幾次。回到分頁時會再送一次
`kit_visible`， 呼叫 `kit_tick_ms()` 的 reactive 馬上重跑。

## Usage

``` r
kit_tick_ms(ms, hidden_ms = 30000, session = shiny::getDefaultReactiveDomain())
```

## Arguments

- ms:

  分頁在前面時的毫秒數。

- hidden_ms:

  分頁藏起來時（至少）的毫秒數。

- session:

  Shiny 的 session。

## Value

毫秒數，給
[`shiny::invalidateLater()`](https://rdrr.io/pkg/shiny/man/invalidateLater.html)
或
[`kit_every()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_every.md)。

## Details

它讀最上層 session 的
input，所以在模組裡也能用。頁面還沒送任何東西之前、以及不在 session
裡時，回傳 `ms`。

## See also

[`kit_every()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_every.md),
[`kit_keep_if_changed()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_keep_if_changed.md)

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
