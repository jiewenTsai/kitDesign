# 用量條（Meter）

一條短短的條，看某樣東西用了多少：內容視窗、用量上限、配額。一半以下綠色，50%
起黃色， 80% 起紅色。`pct = NA`
時只顯示標籤和小字（例如「送出第一句後才知道」）。

## Usage

``` r
kit_meter(label, pct, note = NULL)
```

## Arguments

- label:

  量的是什麼。

- pct:

  百分比，0 到 100（會四捨五入，超出範圍會拉回來），或 `NA`。

- note:

  條後面的小字（什麼時候重置），或 `NULL`。

## Value

`<div class="kit-meter">`。

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_panel.md)

## Examples

``` r
kit_meter("Context 92k / 200k", 46)
#> <div class="kit-meter">
#>   <span>Context 92k / 200k</span>
#>   <div class="kit-meter-bar" role="meter" aria-valuemin="0" aria-valuemax="100" aria-valuenow="46" aria-label="Context 92k / 200k">
#>     <span style="width:46%"></span>
#>   </div>
#>   <span class="kit-meter-pct">46%</span>
#> </div>
kit_meter("This week", 85, note = "resets 12/08 09:00")
#> <div class="kit-meter">
#>   <span>This week</span>
#>   <div class="kit-meter-bar kit-meter-high" role="meter" aria-valuemin="0" aria-valuemax="100" aria-valuenow="85" aria-label="This week">
#>     <span style="width:85%"></span>
#>   </div>
#>   <span class="kit-meter-pct">85%</span>
#>   <span class="kit-hint">resets 12/08 09:00</span>
#> </div>
kit_meter("Context", NA, note = "known after the first message")
#> <div class="kit-meter">
#>   <span>Context</span>
#>   <span class="kit-hint">known after the first message</span>
#> </div>
```
