# Download button

Looks the same as
[`shiny::downloadButton()`](https://rdrr.io/pkg/shiny/man/downloadButton.html),
but Chinese file names save correctly in every browser: the last part of
the URL, the `Content-Disposition` header (`filename` and `filename*`),
and `<a download>` all carry the same file name. Put it inside
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html): it is
registered again on each redraw, the URL changes with it, and you never
get a stale file.

## Usage

``` r
kit_download_button(
  session,
  id,
  label,
  filename,
  content,
  class = NULL,
  app = getOption("kitDesign.app", "kit")
)
```

## Arguments

- session:

  The module's session (the namespace is added to the id automatically).

- id:

  The button id (without namespace).

- label:

  The button text, e.g. "下載 CSV" ("Download CSV").

- filename:

  The download file name (a string; may contain Chinese and spaces).

- content:

  `function(file)`: writes the file to `file`.

- class:

  An extra class, e.g. `kit_btn_class("secondary")`, `"btn-primary"`.

- app:

  The app name: used in log messages; when the file name is all Chinese,
  the ASCII fallback name for old browsers is its lowercase form
  ("第一波.csv" → "kitjoin.csv"). Defaults to
  `getOption("kitDesign.app", "kit")`: the app sets it once in
  `.onLoad()`.

## Value

`<button type="button" class="btn btn-default kit-download" data-kit-href="網址" data-kit-download="檔名">`
(`data-kit-href` is the download URL, `data-kit-download` the file
name).

## Details

Memory: the session keeps `content` until it ends or the button is
registered again, and `content` keeps every object it can see. A
`content` written inside
[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) next to a
large table it uses keeps that table, even after the result is cleared
(in kitJoin this kept about 800 MB). Give it a reactive and read it on
click instead:
[`kit_download_writer()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_writer.md)
does that.

The file is written only when the user clicks download (`content(file)`,
which can read reactives). If writing fails: the error goes to the log
(" 下載失敗（檔名）：…", " download failed (file name): …"), this
session shows a red notification (which does not disappear on its own),
and the response is 500 with the same sentence. Messages from
[`kit_abort()`](https://jiewentsai.github.io/kitDesign/reference/kit_abort.md)
are shown to the user as written; other errors do not expose internal
messages.

The button is a `<button>`, not a link: the URL and the file name are in
`data-kit-href` and `data-kit-download`, and `kit.js` (loaded by
[`use_kit()`](https://jiewentsai.github.io/kitDesign/reference/use_kit.md))
fetches the file in the background and saves it, so the page never
leaves. Browser extensions that take over links on the page (some
"document viewer" add-ons do, and the download then fails with "Not
Found") find nothing to take.

`Content-Type` follows the extension: `.csv`, `.zip`, and `.html` get
their own MIME types; everything else (`.sav`, `.csv.gz`) is
`application/octet-stream`, so browsers that add an extension based on
MIME type don't add an extra one.

## See also

[`kit_download_writer()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_writer.md)
(read the data on click),
[`kit_test_download()`](https://jiewentsai.github.io/kitDesign/reference/kit_test_download.md)
(for tests)

## Examples

``` r
if (interactive()) {
  server <- function(input, output, session) {
    data <- shiny::reactive(mtcars)
    output$dl_ui <- shiny::renderUI(kit_download_button(
      session, "dl", "下載 CSV", "第一波 資料.csv",   # "Download CSV", "Wave 1 data.csv"
      kit_download_writer(data, function(df, file) utils::write.csv(df, file))
    ))
  }
}
```
