# manifest.json 只換指定的套件

Posit Connect Cloud 照 app 的 `manifest.json` 裝套件。用
[`rsconnect::writeManifest()`](https://rstudio.github.io/rsconnect/reference/writeManifest.html)
整份重做，會把每個套件 都寫成這台電腦的版本，所以只想更新一個套件（例如
app 自己的分析套件），可能悄悄讓其他二十個套件升版或降版 （kitsUI 會讓
shiny 從 1.14 退回 1.13）。這個函式先做一份新的
manifest，再留著舊檔，只換：

- `packages` 的項目（和新 manifest 需要、舊的沒有的套件）；

- 檔案清單和檢查碼（照舊的順序，新檔放最後）。

## Usage

``` r
kit_manifest_update(
  packages,
  app_dir = ".",
  lib = NULL,
  app_primary_doc = "app.R"
)
```

## Arguments

- packages:

  要換的套件（字串向量），例如 `"kits"`。

- app_dir:

  app 的資料夾（有 `app.R` 和 `manifest.json`）。

- lib:

  產生 manifest 時放在最前面的套件庫，或 `NULL`。

- app_primary_doc:

  app 的主檔。

## Value

不顯示地回傳一個
data.frame，每個有變的套件一列：`package`、`old`、`new`（版本；原本沒有時是
`NA`）。也會印出來。

## Details

它也處理三個讓 `writeManifest()` 停下來的情況：

- 不是 UTF-8 的 session（R 讀不了 app
  檔案裡的中文）：執行時把字元類型暫時設成 UTF-8；

- 從本機資料夾裝的套件 renv 不接受：把 manifest 要寫的版本（從 GitHub 或
  CRAN）裝到另一個套件庫，當作 `lib`； 產生 manifest 時它放在
  [`.libPaths()`](https://rdrr.io/r/base/libPaths.html)
  最前面，你自己的套件庫不動；

- 任何一步失敗，`manifest.json` 維持原樣。

`packages` 裡不是從 CRAN 或 GitHub 裝的套件會出警告：Connect Cloud
裝不了。

## Examples

``` r
if (FALSE) { # \dontrun{
# kits v0.32.2 from GitHub into a library of its own, then update only kits
lib <- file.path(tempdir(), "lib")
dir.create(lib)
remotes::install_github("jiewenTsai/kits@v0.32.2", lib = lib, upgrade = "never")
kit_manifest_update("kits", lib = lib)
} # }
```
