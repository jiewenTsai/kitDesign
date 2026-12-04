# 替套件加上驗證報告範本

把 `validation.md`（KIT 驗證標準的範本）複製到
`<path>/inst/validation/`，
填好套件名稱、版本與今天的日期。已經有報告時不會蓋掉。

## Usage

``` r
use_kit_validation(path = ".")
```

## Arguments

- path:

  套件資料夾（裡面有 `DESCRIPTION`）。

## Value

報告的路徑，不顯示。

## Examples

``` r
pkg <- file.path(tempdir(), "mypkg")
dir.create(pkg)
#> Warning: '/tmp/RtmplkInrI/mypkg' already exists
writeLines(c("Package: mypkg", "Version: 0.1.0"), file.path(pkg, "DESCRIPTION"))
use_kit_validation(pkg)
#> Already there: /tmp/RtmplkInrI/mypkg/inst/validation/validation.md
```
