# 兩份文字的逐行差異

逐行比對兩份文字，回傳改過的行，以及每處修改前後 `context` 行沒變的，像
unified diff。 每行開頭有一個記號：`"+"` 加的、`"-"` 刪的、`" "`
沒變的、`"@"` 是略過的一段沒變的行。

## Usage

``` r
kit_line_diff(old, new, context = 2L, max_cells = 4e+06)
```

## Arguments

- old, new:

  兩份文字，一行一個元素的字串向量（例如
  [`readLines()`](https://rdrr.io/r/base/readLines.html) 讀的）。

- context:

  每處修改前後留幾行沒變的。

- max_cells:

  只給 R
  自己的比對用：最多比幾組行（中間有改的那段，舊的行數乘新的行數）。

## Value

標好記號的行（字串向量）；兩份一樣時是 `character(0)`。

## Details

先跳過開頭和結尾相同的行，只比中間改過的那段。裝了
diffobj（Suggests）時用它編譯好的最短編輯腳本比，
很長的檔也很快；沒裝時用 R 自己的比對，中間那段非常大（超過 `max_cells`
組）時， 改成舊的全部算刪、新的全部算加。

## See also

[`kit_diff_ui()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_diff_ui.md)

## Examples

``` r
kit_line_diff(c("a", "b", "c", "d"), c("a", "B", "c", "d", "e"), context = 1)
#> [1] " a" "-b" "+B" " c" " d" "+e"
```
