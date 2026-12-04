# Markdown made safe for text from a model

Turns Markdown into HTML for showing text the app did not write (a
model's answer, a file):

- raw HTML in the text is shown as text, never run;

- only web (`http`, `https`) and mail links stay links, and they open in
  a new tab; other links (`javascript:`, local files) go nowhere;

- a wide table scrolls sideways in its own box;

- formulas (`$...$` and `$$...$$`, and the backslash forms with round or
  square brackets) are kept as written, outside code, and wrapped for
  MathJax; they are typeset when the app loads MathJax.

## Usage

``` r
kit_safe_markdown(text)
```

## Arguments

- text:

  Markdown (a character vector is joined with line breaks).

## Value

HTML
([`htmltools::HTML()`](https://rstudio.github.io/htmltools/reference/HTML.html)),
or `<div class="kit-md-plain">` without commonmark.

## Details

Needs the commonmark package (in Suggests). Without it the text is shown
as it is, with line breaks kept.

## See also

[`kit_chat_reply()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)

## Examples

``` r
kit_safe_markdown("**Done.** See <https://example.org>; $\\alpha = .05$.")
#> <p><strong>Done.</strong> See &lt;<a target="_blank" rel="noopener noreferrer" href="https://example.org%3E">https://example.org&gt;</a>; <span class="kit-math">\(\alpha = .05\)</span>.</p>
#> 
kit_safe_markdown("<script>alert(1)</script> stays text")
#> <p>&lt;script&gt;alert(1)&lt;/script&gt; stays text</p>
#> 
```
