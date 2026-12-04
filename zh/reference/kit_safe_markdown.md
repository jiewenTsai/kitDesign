# 給模型的文字用的安全 Markdown

把 Markdown 變成 HTML，用來顯示不是 app
自己寫的文字（模型的回答、檔案）：

- 文字裡的 HTML 照字面顯示，不會執行；

- 只有網頁（`http`、`https`）和 email
  連結留著，而且開在新分頁；其他連結（`javascript:`、
  本機檔案）點了不會去任何地方；

- 很寬的表格在自己的框裡左右捲；

- 公式（`$...$` 和
  `$$...$$`，以及反斜線加圓括號或方括號的寫法）在程式碼以外照原樣保留，
  包起來給 MathJax；app 有載 MathJax 時就會排版。

要有 commonmark 套件（在 Suggests）。沒有的話照原文顯示，保留換行。

## Usage

``` r
kit_safe_markdown(text)
```

## Arguments

- text:

  Markdown（文字向量會用換行接起來）。

## Value

HTML（[`htmltools::HTML()`](https://rstudio.github.io/htmltools/reference/HTML.html)）；沒有
commonmark 時是 `<div class="kit-md-plain">`。

## See also

[`kit_chat_reply()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)

## Examples

``` r
kit_safe_markdown("**Done.** See <https://example.org>; $\\alpha = .05$.")
#> <p><strong>Done.</strong> See &lt;<a target="_blank" rel="noopener noreferrer" href="https://example.org%3E">https://example.org&gt;</a>; <span class="kit-math">\(\alpha = .05\)</span>.</p>
#> 
kit_safe_markdown("<script>alert(1)</script> stays text")
#> <p>&lt;script&gt;alert(1)&lt;/script&gt; stays text</p>
#> 
```
