# KIT 套件的驗證報告

每個 KIT 套件在 `inst/validation/validation.md` 放一份驗證報告，照 KIT
驗證標準寫
（`kit_validation("kitDesign", "criteria")`）。`kit_validation()`
找到裝好的報告並打開； `kit_validation_url()` 給它在 GitHub
上的網址（app 連過去的就是這個，見
[`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)）。

## Usage

``` r
kit_validation(
  package,
  report = c("validation", "criteria"),
  open = interactive()
)

kit_validation_url(
  package,
  report = c("validation", "criteria"),
  branch = "main"
)
```

## Arguments

- package:

  套件名稱，例如 `"kits"`、`"kitsUI"`。

- report:

  `"validation"`（這個套件的報告）或 `"criteria"`（驗證標準；只有
  kitDesign 有）。

- open:

  要不要打開那個檔（用瀏覽器，或系統預設開 `.md` 的程式）。

- branch:

  連結指到的 Git 分支（或 tag）。

## Value

裝好的檔案路徑，打開時不顯示；裝好的套件沒有報告時是 `NA`。

`kit_validation_url()`：報告在 GitHub 上的網址。儲存庫取自套件 `URL`
欄位裡的第一個 GitHub 網址； 沒有的話是
`https://github.com/jiewenTsai/<package>`。

## Examples

``` r
kit_validation("kitDesign", "criteria", open = FALSE)
#> [1] "/home/runner/work/_temp/Library/kitDesign/validation/criteria.md"
kit_validation_url("kits")
#> Warning: no package 'kits' was found
#> [1] "https://github.com/jiewenTsai/kits/blob/main/inst/validation/validation.md"
```
