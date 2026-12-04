# Meter

A short bar for how full something is: the context window, a usage
limit, a quota. Green below half, yellow from 50%, red from 80%. With
`pct = NA` only the label and the note are shown (for example "known
after the first message").

## Usage

``` r
kit_meter(label, pct, note = NULL)
```

## Arguments

- label:

  What is measured.

- pct:

  Percent, 0 to 100 (rounded and kept in range), or `NA`.

- note:

  Small text after the bar (when it resets), or `NULL`.

## Value

`<div class="kit-meter">`.

## See also

[`kit_chat_panel()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_panel.md)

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
