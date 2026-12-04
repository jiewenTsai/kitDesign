# 用 Shiny 自己的計時器，每隔一段時間跑一次工作

現在跑一次 `fn()`，之後每隔 `ms` 毫秒再跑一次，用
[`shiny::observe()`](https://rdrr.io/pkg/shiny/man/observe.html) 和
[`shiny::invalidateLater()`](https://rdrr.io/pkg/shiny/man/invalidateLater.html)。給背景檢查用（跑完的工作、新的檔案、排隊的事）。

## Usage

``` r
kit_every(
  ms,
  fn,
  session = shiny::getDefaultReactiveDomain(),
  on_error = function(e) warning(conditionMessage(e), call. = FALSE)
)
```

## Arguments

- ms:

  兩次之間隔幾毫秒：一個數字，或回傳數字的函式（每次跑之前讀一次，節奏可以變；見
  [`kit_tick_ms()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_tick_ms.md)）。

- fn:

  沒有參數的函式。

- session:

  這個工作屬於哪個 session；`NULL` 是整個 app。

- on_error:

  `fn()` 出錯時用那個 condition 呼叫的函式。預設是發一個警告，然後繼續。

## Value

那個 observer（見
[`shiny::observe()`](https://rdrr.io/pkg/shiny/man/observe.html)），不顯示；對它呼叫
`$destroy()` 就停止。

## Details

不要用 [`later::later()`](https://later.r-lib.org/reference/later.html)
做這件事。有 `later` 的工作在排隊時，Shiny 的主迴圈把它的等待時間（秒）
當成毫秒，每幾毫秒就醒一次而不是睡著：app 只要開著，就一直用掉一大塊
CPU。

`session = NULL` 時，工作屬於 app 而不是某個瀏覽器分頁：app
開著就跑，有沒有開頁面都一樣。 只啟動一次（例如放在 server
函式開頭、用一個旗標擋住，或放在 `onStart`）；每呼叫一次就多一個工作。
在 session 裡（在 server 函式裡的預設）session 結束時工作就停。

`fn()` 在 isolate 裡跑：它讀到的 reactive 值不會讓它多跑。`fn()`
出錯時交給 `on_error`， 工作繼續；整個 app 的 observer
有沒接住的錯誤，會讓 app 停掉。

## See also

[`kit_tick_ms()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_tick_ms.md),
[`kit_keep_if_changed()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_keep_if_changed.md)

## Examples

``` r
if (interactive()) {
  # app-wide: checks a folder every 10 seconds while the app runs
  job <- kit_every(10000, function() message(length(list.files(tempdir()))), session = NULL)
  job$destroy()
}
```
