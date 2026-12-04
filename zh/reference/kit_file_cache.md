# 檔案變了才重讀

包住
`readLines`、[`jsonlite::read_json`](https://rdrr.io/pkg/jsonlite/man/read_json.html)
這類讀檔函式：每個檔只讀一次，之後回傳留著的值，
直到檔案的大小或修改時間變了。時間比到微秒，所以在留有小於一秒時間的檔案系統上（NTFS、APFS、ext4），
同一秒內改寫的檔也會重讀。給計時器每幾秒讀一次的檔用（工作的狀態檔、設定、跑完的紀錄）。

## Usage

``` r
kit_file_cache(fun, default = NULL)
```

## Arguments

- fun:

  讀檔函式，第一個參數是檔案路徑。

- default:

  檔案不存在時的值。

## Value

一個函式 `function(path, refresh = FALSE)`，回傳
`fun(path)`；只有檔案變了（或 `refresh = TRUE`）才重讀。`path`
是一個檔案路徑。

## Details

檔案不存在時回傳 `default`，不留。`fun` 出錯不會被接住，那個檔也不留。
回傳的函式還在，快取就一直留著每個路徑一個值。

## Examples

``` r
read_lines <- kit_file_cache(function(f) readLines(f, warn = FALSE), default = character(0))
f <- tempfile()
writeLines("a", f)
read_lines(f)
#> [1] "a"
writeLines(c("a", "b"), f)
read_lines(f)  # the size changed, so it reads again
#> [1] "a" "b"
read_lines(tempfile())  # no such file: character(0)
#> character(0)
```
