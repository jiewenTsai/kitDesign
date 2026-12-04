# 可收合的逐行差異

一列
`<details>`：標題列是標題（通常是檔名）、加幾行減幾行，以及一個可有可無的小按鈕；
打開是
[`kit_line_diff()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_line_diff.md)
的各行，依種類上色（加的綠、刪的紅、略過的灰），放在可以捲動的框裡。
行首的記號留著，不靠顏色也分得出來。

## Usage

``` r
kit_diff_ui(
  diff,
  title = NULL,
  label = NULL,
  action = NULL,
  open = FALSE,
  empty = "沒有可以顯示的差異。"
)
```

## Arguments

- diff:

  [`kit_line_diff()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_line_diff.md)
  的結果。

- title:

  標題，通常是檔名（用程式碼字型）；`NULL` 不顯示。

- label:

  標題後面的一個詞，例如「修改」「新檔」。

- action:

  標題列右邊的小按鈕（或其他 tag）。

- open:

  一開始是不是打開的。

- empty:

  `diff` 沒有任何一行時顯示的字。

## Value

`<details class="kit-diff">`。

## Details

按 `action` 的按鈕不會打開或收起那一列（`kit.js` 處理）。

## See also

[`kit_line_diff()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_line_diff.md)

## Examples

``` r
d <- kit_line_diff(c("a", "b", "c"), c("a", "B", "c"))
kit_diff_ui(d, "R/app.R", label = "modified")
#> <details class="kit-diff">
#>   <summary>
#>     <code>R/app.R</code>
#>     <span class="kit-diff-label">modified</span>
#>     <span class="kit-diff-count">
#>       <span class="kit-diff-n-add">+1</span>
#>        
#>       <span class="kit-diff-n-del">−1</span>
#>     </span>
#>   </summary>
#>   <pre class="kit-diff-body"><span class="kit-diff-ctx"> a</span>
#> <span class="kit-diff-del">-b</span>
#> <span class="kit-diff-add">+B</span>
#> <span class="kit-diff-ctx"> c</span></pre>
#> </details>
```
