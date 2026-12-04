# Collapsible view of a line diff

A `<details>` row: the summary shows the title (usually a file name),
how many lines were added and removed, and an optional small button;
opened, it shows the lines of
[`kit_line_diff()`](https://jiewentsai.github.io/kitDesign/reference/kit_line_diff.md)
coloured by kind (added green, removed red, gaps grey) in a scrolling
box. The marks stay at the start of each line, so the kinds can be told
apart without colour.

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

  Marked lines from
  [`kit_line_diff()`](https://jiewentsai.github.io/kitDesign/reference/kit_line_diff.md).

- title:

  The title, usually a file name (shown as code); `NULL` shows none.

- label:

  A word after the title, such as "modified" or "new file".

- action:

  A small button (or other tag) shown at the right of the summary.

- open:

  Whether the row starts open.

- empty:

  What to show when `diff` has no lines.

## Value

`<details class="kit-diff">`.

## Details

A button in `action` does not open or close the row when pressed
(`kit.js` takes care of it).

## See also

[`kit_line_diff()`](https://jiewentsai.github.io/kitDesign/reference/kit_line_diff.md)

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
