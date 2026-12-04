# 有動作的提示框（Notice）

app
找到一件使用者一鍵就能修好的事：粗體標題（找到什麼、幾處）、細節、修好它的按鈕，
以及一行小字說按了會怎樣。和
[`kit_callout()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_callout.md)
不同（那裡按鈕放在框外面），
這裡的按鈕屬於這個提示：它修的就是框裡說的事，問題沒了，提示也就不見了。

## Usage

``` r
kit_notice(title, ..., action = NULL, note = NULL, warn = TRUE, class = NULL)
```

## Arguments

- title:

  找到什麼，有數量就寫數量。

- ...:

  細節：文字、清單、小字。

- action:

  修好它的按鈕（例如
  [`kit_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_button.md)）；`NULL`
  不顯示。

- note:

  按鈕下面一行小字：按了會怎樣。

- warn:

  `TRUE`（預設）：黃色的注意；`FALSE`：天藍的資訊。

- class:

  另外加的 class。

## Value

`<div class="kit-callout kit-notice">`（注意時再加
`kit-callout-warn`）。

## Details

修的工作已經在跑時，不要給 `action`（`NULL`），免得按兩次。

## See also

[`kit_callout()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_callout.md)

## Examples

``` r
kit_notice("This project needs tidying (2 places)",
  shiny::tags$ul(shiny::tags$li("plan.md is too long (420 lines)")),
  action = kit_button("tidy", "Tidy"),
  note = "Lists the moves first; moves only when you agree.")
#> <div class="kit-callout kit-callout-warn kit-notice">
#>   <strong class="kit-notice-title">This project needs tidying (2 places)</strong>
#>   <ul>
#>     <li>plan.md is too long (420 lines)</li>
#>   </ul>
#>   <div class="kit-notice-action">
#>     <button class="btn btn-default action-button btn-sm btn-outline-secondary" id="tidy" type="button"><span class="action-label">Tidy</span></button>
#>   </div>
#>   <p class="kit-hint kit-notice-note">Lists the moves first; moves only when you agree.</p>
#> </div>
```
