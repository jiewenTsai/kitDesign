# Changelog

## kitDesign 0.11.0 (2026-12-05)

minor: what made kitsUI and kitJoin faster and lighter on memory, for
every app. Existing apps need no changes; the new ways are in each
function’s help.

### Downloads that keep no data

- New `kit_download_writer(data, writer)`: makes the `content` of
  [`kit_download_button()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_button.md)
  and reads the data with `isolate(data())` on click. The button keeps
  only the reactive and the writer, not the data. A `content` written
  inside [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html)
  next to a large table keeps that table for as long as the session
  lives (in kitJoin, about 800 MB). The help and example of
  [`kit_download_button()`](https://jiewentsai.github.io/kitDesign/reference/kit_download_button.md)
  now use it.

### Compute once

- New
  [`kit_memo()`](https://jiewentsai.github.io/kitDesign/reference/kit_memo.md):
  a cache for one run. A key (wave, items, settings) is computed once;
  each part of the key is written with its length, so names cannot run
  into each other; with `max_mb` the oldest values are dropped. In
  kitsUI, going back to all items after excluding one took about 4
  minutes and now takes 1 second.
- New
  [`kit_lazy_detail()`](https://jiewentsai.github.io/kitDesign/reference/kit_lazy_detail.md):
  a detail computed only when opened. Shiny does not compute what is not
  shown, so the
  [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) of its
  output runs when the user opens it; until then it shows “Computing…”.
  In kitsUI the results after excluding one item went from about 17
  minutes to 5 seconds, with the slow part computed when opened.
- [`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_tab_ui.md)
  also returns `memo` (a
  [`kit_memo()`](https://jiewentsai.github.io/kitDesign/reference/kit_memo.md)),
  cleared when a run starts and when the result goes out of date; its
  help has a “Compute once” note: the result is computed only by the
  primary button and the rest of the page reads `result()` (kitsUI used
  to score everyone again when the results page opened).
- New
  [`kit_count_calls()`](https://jiewentsai.github.io/kitDesign/reference/kit_count_calls.md):
  wraps a function and counts its calls, so tests can check that a slow
  step does not run again.

### Developer tools

- New
  [`kit_bench()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench.md)
  and
  [`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench_compare.md):
  seconds and peak memory (R’s) per step, before and after a change,
  side by side.
- New `kit_manifest_update(packages)`: changes only the named packages
  (and packages newly needed) and the file checksums in the cloud
  `manifest.json`, and keeps every other package at its version; making
  the whole file again would move twenty-odd packages to this computer’s
  versions (in kitsUI, shiny from 1.14 back to 1.13). It sets the
  session to UTF-8 while it runs when needed, takes a separate library
  (`lib`) for packages installed from a local folder, and leaves the
  manifest as it was on failure. On kitsUI it gave the same file, byte
  for byte, as the update made by hand. rsconnect and jsonlite are added
  to Suggests.

## kitDesign 0.10.1 (2026-12-05)

patch: performance. Pages open without waiting for Google Fonts, charts
and tables are laid out again less often, and outputs are drawn again
less often; nothing looks different and apps need no changes.

### Fonts

- New
  [`kit_fonts()`](https://jiewentsai.github.io/kitDesign/reference/kit_fonts.md):
  the app’s typefaces (Chiron GoRound TC 400, 500, 700; JetBrains Mono
  400, 700) are downloaded from Google Fonts once into a cache on this
  computer (about 18 MB, in parallel, a few seconds) and then served by
  the app. Pages open without waiting for Google, also offline; the
  browser still fetches only the pieces a page uses. When the download
  fails the page links Google Fonts as before; `R CMD check` and tests
  never download; `options(kitDesign.font_local = FALSE)` always links
  Google Fonts. (bslib’s own local fonts copy every font file into a new
  temporary folder each time a page is drawn, so they are not used.)
- [`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md)
  only names the typefaces; the font files come with the theme through
  [`kit_fonts()`](https://jiewentsai.github.io/kitDesign/reference/kit_fonts.md).
  Weight 900 is no longer loaded (only the check marks used it; they
  show at 700).
- The website (pkgdown) still has the browser fetch the fonts from
  Google, now in the same weights as the apps (400, 500, 700).
- [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md)
  no longer links Google Fonts again for every chart inside a running
  app (the page has them); outside an app (saved as HTML) it does as
  before.

### Fewer layouts and redraws

- Opening a collapsible section makes charts and tables redraw at their
  new size only when it holds some; before, every opening laid out every
  chart and table on the page twice. Opening, closing or widening the
  chat panel does so only when the page actually moves aside.
- Step cards
  ([`kit_stepcards_server()`](https://jiewentsai.github.io/kitDesign/reference/kit_stepcards_ui.md)):
  only the step whose state changed is drawn again; before, any move
  redrew the head and “still needed” of every step.
- The settings line of a run tab (`kit_run_tab_server(settings = )`) and
  the ready line and main button
  ([`kit_run_gate()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_gate.md)):
  drawn again, and the button updated, only when their content really
  changed.
- [`kit_safe_markdown()`](https://jiewentsai.github.io/kitDesign/reference/kit_safe_markdown.md):
  the same text is converted once (a conversation is drawn again as a
  whole when a turn ends; before, every turn was converted again).
- Custom brand logos: the id of the same files is worked out once.

### Tables and saving

- [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/reference/kit_static_table.md):
  the table body is built a column at a time as text, not one tag per
  cell; 2,000 rows take 0.01 s instead of about 1.7 s, with the same
  output.
- Variable names when saving to .sav (`_2`, `_3` for same-named
  columns): looked up in a table; 3,000 same-named columns take 0.02 s
  instead of about 4 minutes, with the same names.
- [`kit_preview_table()`](https://jiewentsai.github.io/kitDesign/reference/kit_preview_table.md)
  (and
  [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/reference/kit_static_table.md)):
  a large labelled column is cut to the rows shown before it is
  converted, not copied in full; previewing a 90,000-row × 600-item file
  uses about 350 MB less memory.

## kitDesign 0.10.0 (2026-12-05)

minor: a chat side panel (moved over from treehouse: only the look and
the browser side; talking to the model stays in the app); purely
additive, apps need no changes, and existing components look and behave
exactly as before.

### Chat panel

- `kit_chat_panel(id, ..., title, sub, meta, input, fab_state, side)`: a
  side panel opened by a round button in a bottom corner, with a title
  bar (wider, close), a line of facts, the conversation, which scrolls,
  and the input box; on wide screens the page moves aside. The browser
  remembers whether it was open and wide; `input$<id>_open` says whether
  the panel is open, and outputs inside a closed panel are not drawn.
  One panel per page.
- `kit_chat_input(id, ..., placeholder, send_label, rows)`: the input
  box and a row of buttons. The send button or Ctrl/Cmd + Enter sets
  `input$<id>_submit` (`text`, `n`); the text stays in the box until the
  server calls
  [`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_clear.md),
  so a message the app refuses is not lost.
- `kit_chat_clear(id)`, `kit_chat_open(id, open)`: clear the input box,
  or open or close the panel, from the server; they work inside modules.
- Blocks of a turn:
  [`kit_chat_turn()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md),
  [`kit_chat_user()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)
  (as typed),
  [`kit_chat_reply()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)
  (safe Markdown),
  [`kit_chat_tools()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)
  (what was done, in small monospace),
  [`kit_chat_note()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md),
  [`kit_chat_wait()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md),
  [`kit_chat_status()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md),
  [`kit_chat_alert()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_blocks.md)
  (a refused action, a job waiting to start).
- `kit_chat_summary(status, result, ask, options, suggest)`: the card at
  the end of a turn; on the latest turn the choices are buttons that
  answer with one click.
- `kit_meter(label, pct, note)`: a meter (context window, weekly usage),
  yellow from 50%, red from 80%.
- `kit_safe_markdown(text)`: Markdown for text from a model: raw HTML is
  shown as text, only web and mail links stay (opening in a new tab),
  wide tables scroll in their own box, and formulas are kept for MathJax
  (typeset when the app loads it). Needs commonmark (Suggests); without
  it the text is shown as it is.
- The conversation follows new text to the end, and stays put while the
  user has scrolled up to read.
- [`kit_chat_demo()`](https://jiewentsai.github.io/kitDesign/reference/kit_chat_demo.md):
  a demo app that echoes instead of calling a model, to see and try the
  panel.

## kitDesign 0.9.0 (2026-12-05)

minor: server helpers that keep an app quiet when idle, plus a line diff
and a notice with an action (moved over from treehouse); purely
additive, apps need no changes, and existing components look and behave
exactly as before.

### Server helpers

- `kit_keep_if_changed(r, initial)`: follows `r()` but passes a value on
  only when it really changed; wrap a polled state in it before drawing,
  so nothing is redrawn when the value did not change (each
  [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) redraw
  makes the browser send back whether every output is visible).
- `kit_every(ms, fn, session, on_error)`: runs `fn()` every `ms`
  milliseconds on Shiny’s own timer
  ([`observe()`](https://rdrr.io/pkg/shiny/man/observe.html) +
  [`invalidateLater()`](https://rdrr.io/pkg/shiny/man/invalidateLater.html)),
  not [`later::later()`](https://later.r-lib.org/reference/later.html)
  (Shiny reads its seconds as milliseconds and the app stays busy).
  `session = NULL` makes one job for the whole app that runs with no
  browser open; an error in `fn()` goes to `on_error` and the job keeps
  going; the returned observer can be `$destroy()`ed.
- `kit_tick_ms(ms, hidden_ms = 30000)`: `ms` while the tab is in front,
  at least `hidden_ms` while it is hidden; works inside modules.
  `kit.js` sends a new input, `kit_visible` (on connect and whenever the
  tab is shown or hidden).
- `kit_file_cache(fun, default)`: wraps a file reader so a file is not
  read again while its size and modification time (to the microsecond)
  stay the same.

### Components

- `kit_line_diff(old, new, context = 2)`: a line diff of two texts; each
  line starts with `+`, `-`, a space or `@` (a left-out run). With
  diffobj installed (Suggests) it uses diffobj’s compiled comparison,
  which is fast; without it, a base-R one.
- `kit_diff_ui(diff, title, label, action, open, empty)`: a collapsible
  row with the file name, lines added and removed and a small button on
  the right; opened, it shows the coloured diff (added green, removed
  red, left-out grey) with the marks kept at the start of each line, so
  the kinds can be told apart without colour. Pressing the button does
  not open or close the row.
- `kit_notice(title, ..., action, note, warn = TRUE)`: a notice with an
  action: what was found (bold), the details, the button that fixes it
  and what pressing it will do. Unlike
  [`kit_callout()`](https://jiewentsai.github.io/kitDesign/reference/kit_callout.md),
  the button goes inside the box, because it fixes what the box reports.
- New CSS classes: `.kit-notice`, `.kit-notice-title`,
  `.kit-notice-action`, `.kit-notice-note`; `.kit-diff`,
  `.kit-diff-label`, `.kit-diff-count`, `.kit-diff-n-add`,
  `.kit-diff-n-del`, `.kit-diff-action`, `.kit-diff-body`,
  `.kit-diff-add`, `.kit-diff-del`, `.kit-diff-gap`, `.kit-diff-ctx`.

### Docs

- The package development guide has a new section, “Stay quiet when
  nothing happens”: when to use these helpers and how to check an app’s
  CPU while idle.

## kitDesign 0.8.0 (2026-11-04)

- The KIT validation standard: `inst/validation/criteria.md` (bounded
  checks by output and error type, a fixed quantity per layer,
  acceptance criteria before generation, a regression test for every
  fault, mutation testing, four metrics). Every KIT package keeps a
  report in `inst/validation/validation.md`.
- [`kit_validation()`](https://jiewentsai.github.io/kitDesign/reference/kit_validation.md)
  opens a package’s report (or the standard);
  [`kit_validation_url()`](https://jiewentsai.github.io/kitDesign/reference/kit_validation.md)
  gives its GitHub address;
  [`use_kit_validation()`](https://jiewentsai.github.io/kitDesign/reference/use_kit_validation.md)
  adds the report template to a new package.
- `kit_page(validation = TRUE)` (and
  [`kit_header()`](https://jiewentsai.github.io/kitDesign/reference/kit_header.md),
  [`kit_app_meta()`](https://jiewentsai.github.io/kitDesign/reference/kit_app_meta.md))
  end the version line with a link “驗證報告” (“validation report”) to
  the app’s report.

## kitDesign 0.7.1 (2026-11-02)

patch: the order and format of the header’s version line.

- The version line lists the packages first and the date last: the app,
  `meta_extra` (another main package), kitDesign when
  `show_kitdesign = TRUE`, then the date. kitsUI’s header becomes
  “kitsUI v0.8.3 · kits v0.25.2 · 2026-11-02”.
- The kitDesign version also gets a “v” (“kitDesign v0.7.1”), like the
  others.
- Docs: kitDesign is only the template and an app’s header usually does
  not list it (`show_kitdesign = FALSE`); the new-app template
  ([`kit_new_app()`](https://jiewentsai.github.io/kitDesign/reference/kit_new_app.md))
  and the vignette no longer turn it on. The gallery’s header is now
  “kitDesign v0.7.1 · date”.

## kitDesign 0.7.0 (2026-11-01)

minor: a new interactive table and scope bar (for kitItemBank); purely
additive, apps need no changes, and existing components look and behave
exactly as before.

### 元件

- `kit_dt(df, selection, page_length, search, wrap_cols, min_widths, ordering, options, ...)`:
  an interactive table (DT) for
  [`DT::renderDT()`](https://rdrr.io/pkg/DT/man/dataTableOutput.html),
  for tables people search, page through and click (item lists, search
  results). Same look as
  [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/reference/kit_static_table.md):
  2px frame, black header with white text, zebra stripes, row lines,
  `small` type, numeric columns right-aligned automatically (tabular
  figures). Selected rows are pale lime with a KIT-green bar on the
  left, not blue; selectable tables lighten the hovered row and show a
  pointer. Text is Chinese (「共 37 列，第 1–20 列」, 「上一頁」,
  「下一頁」, 「沒有符合的資料」); page buttons look like small buttons
  (≥ 36px, the current page lime), and on a phone only previous, current
  and next remain. `page_length = 0` shows all rows without paging;
  `wrap_cols` columns wrap, the others do not. Wide tables scroll
  sideways inside their own box; the page never scrolls sideways on a
  phone. Headers and page buttons are keyboard reachable with a blue
  focus ring. DT is in Suggests: apps that use it need `Imports: DT`.
- `kit_scope_bar(input, line, actions, panel)`: the scope bar. One
  choice shared by the whole app (for example which item bank), right
  under the tab bar, without a frame: radio buttons, a hint line, small
  buttons on the right, and what must be confirmed after choosing.
- New CSS classes (rules apply only to the new classes and never touch
  existing components):
  - `table.kit-dt`, `.kit-dt-selectable`, `.kit-dt-nowrap`,
    `.kit-dt-wrap`, and the `.kit-dt-box`, `.kit-dt-top`,
    `.kit-dt-scroll`, `.kit-dt-foot` wrappers
    [`kit_dt()`](https://jiewentsai.github.io/kitDesign/reference/kit_dt.md)
    puts around the table;
  - `.kit-scopebar`, `.kit-scopebar-line`, `.kit-scopebar-actions`,
    `.kit-scopebar-todo`, `.kit-scopebar-panel`;
  - `.kit-buttons`: a row of buttons (regular and small), `sp-2` apart,
    wrapping when there is no room.
- Design language v1.2: Data table (DataTable) adds “result tables use
  [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/reference/kit_static_table.md),
  tables to work with use
  [`kit_dt()`](https://jiewentsai.github.io/kitDesign/reference/kit_dt.md)”;
  a new section “Scope bar (ScopeBar)”.
- The gallery
  ([`kit_gallery()`](https://jiewentsai.github.io/kitDesign/reference/kit_gallery.md))
  has a new tab 「互動表與範圍」 (interactive table and scope).

### 看得到的改變

- None: existing components, functions and pages are identical (every
  tab of the `tools/check_gallery.R` screenshots was compared with
  0.6.0: only the version line differs).

### 修正

- htmlwidgets (plotly, DT, visNetwork) inside collapsed sections
  ([`kit_detail()`](https://jiewentsai.github.io/kitDesign/reference/kit_detail.md),
  [`kit_advanced()`](https://jiewentsai.github.io/kitDesign/reference/kit_advanced.md)
  and every other `<details>`): on opening, `kit.js` first tells Shiny
  the outputs inside are visible, then resizes the widgets on the next
  frame (after layout) and once more 300ms later (for outputs that
  arrive after opening). Before, the resize ran in the same moment, so a
  chart drawn as a thin sliver while collapsed could stay thin after
  opening. No visual change.
- `tools/check_gallery.R` compares against `clientWidth` (window width
  minus the vertical scrollbar), so systems with a visible vertical
  scrollbar no longer report a false “scrolls sideways”.

## kitDesign 0.5.1 (2026-11-01)

### 修正

- Firefox: clicking a download button showed the “leave page” warning;
  choosing Leave Page really left the page, the connection closed, and
  the download was Not Found. Downloads no longer leave the page:
  `kit.js` fetches the file in the background and saves it (in every
  browser). While downloading the button is dimmed and cannot be clicked
  again (`.kit-downloading`).
- [`?kitDesign`](https://jiewentsai.github.io/kitDesign/reference/kitDesign-package.md)
  and every function’s help are now in English (help in R, the English
  website). The Chinese help is kept in `pkgdown/zh/man/` for the
  Chinese website.

## kitDesign 0.5.0 (2026-11-01)

minor: the version line can show the app’s name; existing apps need no
changes and their screens do not change.

### 元件

- [`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md),
  [`kit_header()`](https://jiewentsai.github.io/kitDesign/reference/kit_header.md)
  and
  [`kit_app_meta()`](https://jiewentsai.github.io/kitDesign/reference/kit_app_meta.md)
  gain `package`: the app’s package name goes at the start of the
  version line, “kitsUI v0.5.0 · 2026-10-31 · kits 0.25.2”. When someone
  reports a problem, you can see at once which app and which version it
  is. The default `NULL` writes no name, as before.

## kitDesign 0.4.0 (2026-10-31)

minor: mechanisms that kitJoin and kitsUI each had their own copy of
move into kitDesign; existing apps need no changes, and both apps’
screens and downloaded files are exactly the same.

### Components

- File helpers (previously identical copies in both kitJoin and kitsUI):
  [`kit_fix_utf8_chr()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md),
  [`kit_fix_utf8_df()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md),
  [`kit_is_valid_utf8_df()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md),
  [`kit_sav_safe_names()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md),
  [`kit_truncate_bytes()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md),
  [`kit_gz_path()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md),
  [`kit_open_browser()`](https://jiewentsai.github.io/kitDesign/reference/kit_files.md).
- `kit_download_button(session, id, label, filename, content, class, app)`:
  download button (moved from both apps’ `R/download.R`). Chinese file
  names save correctly in every browser: the last segment of the URL,
  `Content-Disposition` (`filename` and the UTF-8 `filename*`), and
  `<a download>` all use the same file name. `.csv`, `.zip`, and `.html`
  get their own MIME types; everything else is
  `application/octet-stream`. If writing the file fails, it writes to
  the log, shows a red notification, and returns 500. `app` (default
  `getOption("kitDesign.app", "kit")`) is the app name in the log, and
  also the lowercase ASCII fallback name for file names that are
  entirely Chinese; the app sets it once in `.onLoad()`.
- `kit_test_download(session, id, write = TRUE)`: clicks download inside
  [`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html)
  and returns the `httpResponse` and the file name.
- [`kit_is_cloud()`](https://jiewentsai.github.io/kitDesign/reference/kit_is_cloud.md):
  whether this is the cloud version (`KIT_DEPLOY`; if not set, checks
  `R_CONFIG_ACTIVE = "rsconnect"`).
- `kit_cloud_footer(sections, links, title, id)`: cloud-version usage
  notes (small gray text in the footer); the app supplies each section’s
  title and text and the reference links.
  [`kit_cloud_banner()`](https://jiewentsai.github.io/kitDesign/reference/kit_cloud_banner.md)
  moved to the same file (`R/cloud.R`).
- [`kit_run_tab_ui()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_tab_ui.md)/[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_tab_ui.md):
  the run tab skeleton (all six kitJoin tabs look like this). The UI
  follows the page skeleton: what this page does → the tab’s own
  settings (`...`) → settings summary → still needed → primary button →
  status box → key results → downloads → details row (result details,
  “How to do it in R”) → next step. The server is called inside the
  tab’s
  [`moduleServer()`](https://rdrr.io/pkg/shiny/man/moduleServer.html)
  and handles the state flow: still needed and disabling, settings
  summary, the click (`guard()` → `run()` inside a progress bar →
  `done(result)`; on error, `error(e)`) → status box, notification,
  scroll to the status box; settings changed (`stale_on()`) →
  【要重新執行】 (“Needs re-run”); key results, details, and “How to do
  it in R”. Errors that need user confirmation (`confirm`) open a dialog
  instead of a notification. Returns `result`, `status`, `state`,
  `run(...)`. Not a Shiny module: the settings inputs stay in the tab’s
  own namespace, and ids are unchanged (`<tab>-run`, `<tab>-status`,
  `<tab>-code`, …).

## kitDesign 0.3.0 (2026-10-31)

minor: new functions and options; existing apps need no changes; KIT’s
screens are exactly the same.

### Components

- [`kit_brand()`](https://jiewentsai.github.io/kitDesign/reference/kit_brand.md):
  a brand object (S3). The logo and colors are no longer hard-coded, so
  projects other than KIT can use the package.
  `kit_brand(name, logo, mark, logo_alt, colors)`: `logo` is the header
  logo, `mark` is the browser-tab icon (SVG or PNG; files are read in
  when the object is created); `colors` replaces colors using the design
  language names: `ink`, `page`, `card`, `accent` (`--nb-lime`),
  `accent_light` (`--nb-bg-new`), `primary` (`--nb-green`),
  `primary_hover` (`--nb-green-hover`), `success` (`--nb-mint`),
  `warning` (`--nb-yellow`), `danger` (`--nb-salmon`), `info`
  (`--nb-sky`). Unknown names stop with an error that lists the names
  you can use. With no arguments it is KIT.
- [`kit_current_brand()`](https://jiewentsai.github.io/kitDesign/reference/kit_current_brand.md):
  set `options(kitDesign.brand = kit_brand(...))` once and every
  function uses it; when not set, it is KIT.
- [`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md),
  [`kit_header()`](https://jiewentsai.github.io/kitDesign/reference/kit_header.md),
  [`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md),
  [`kit_colors()`](https://jiewentsai.github.io/kitDesign/reference/kit_colors.md),
  [`kit_chart_sequential()`](https://jiewentsai.github.io/kitDesign/reference/kit_chart_sequential.md),
  and
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md)
  gain a `brand =` argument (default
  [`kit_current_brand()`](https://jiewentsai.github.io/kitDesign/reference/kit_current_brand.md)):
  - The header logo, alt text, and tab icon come from the brand; in
    Shiny, your own logo files are served by an htmlDependency that
    contains only those files; with `logo = "inline"` they are written
    as data URIs.
  - When the colors differ from KIT, the header gets a short
    `<style>html:root { --nb-…: … }</style>`; the bslib theme’s
    `primary`, `link-color`, `body-bg`, and `border-color` change too.
    The KIT brand does not add this block.
  - The heatmap color scale comes from the brand (the light end is a
    very light tint of `accent_light`, interpolated in Lab space to
    `primary`); the categorical colors (Okabe–Ito) do not change, so
    they stay colorblind-friendly.
- `kit_gallery(brand = "demo")`: see all components with a blue demo
  brand; the third argument `demo` to `tools/check_gallery.R` does the
  same. The demo logos are in `inst/examples/brand/`.
- The README from
  [`kit_new_app()`](https://jiewentsai.github.io/kitDesign/reference/kit_new_app.md)
  adds a `brand =` example.

### Styles

- The CSS in `inst/www/` no longer hard-codes KIT’s brand colors:
  `kit-base.css` and `kit-brite.css` now use `--nb-*` variables;
  `kit-brite.css`’s `:root` gains two variables: `--nb-green-hover` and
  `--nb-bg-new`. KIT’s values are unchanged, and so are the screens.

### Fixes

- [`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md)
  no longer reads `_brand.yml` from the working directory or parent
  folders (since bslib 0.9, `bs_theme()` looks for it on its own, for
  example `brand/_brand.yml`): the brand comes only from
  [`kit_brand()`](https://jiewentsai.github.io/kitDesign/reference/kit_brand.md).
  Where there is no `_brand.yml` (deployed apps) the theme is exactly
  the same; during development, a `_brand.yml` nearby used to override
  the fonts and colors.

### Development

- Website (pkgdown, `_pkgdown.yml`, `pkgdown/extra.css`,
  `vignettes/articles/`): home page, getting started, component overview
  (components rendered directly on the page, with the code beside them),
  charts, switching to another brand, design language, versions and
  releases, function reference (grouped by component), changelog.
  `.github/workflows/pkgdown.yaml` builds the site on push to main and
  deploys it to the `gh-pages` branch; `docs/` is not tracked in git.
  Locally:
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

## kitDesign 0.2.0 (2026-10-31)

minor: new functions and options; existing apps need no changes.

### Components

- [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md):
  applies the KIT look to plotly charts (for example from kits’
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html)) so they
  match the app. Rounded typeface, `nb-ink` text and axis lines,
  `text-hint` tick labels, `line-soft` gridlines, `line` zero lines,
  white background, left-aligned bold title (wraps when it doesn’t fit),
  every axis (including side-by-side subplots), an Okabe–Ito `colorway`
  (plotly’s default colors are replaced with the Okabe–Ito color in the
  same position; colors you set are left alone), heatmaps switched to
  the KIT color scale, white hover boxes with black borders, legend
  placement (moved below when there are more than 4 entries or they are
  too long, or the chart is narrower than 600px), a trimmed toolbar
  (download PNG, zoom in, zoom out, reset to the original range; no
  plotly logo; Traditional Chinese). It only changes the look, not the
  data. `legend = "keep"` and `colorscale = FALSE` keep the legend
  position and color scale unchanged. Order when used with kits and
  kitsUI: kits’ [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
  → kitsUI recolor → kitsUI switch to Chinese →
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md).
- [`kit_plotly_fonts()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_fonts.md):
  attaches the rounded typeface from Google Fonts to plotly charts
  (`data-external`, so saving as a single HTML file does not embed the
  font files); downloaded HTML uses the app’s fonts too.
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md)
  attaches it by default.
- [`kit_chart_sequential()`](https://jiewentsai.github.io/kitDesign/reference/kit_chart_sequential.md):
  color scale for continuous values (very light lime `#f3f7d3` →
  `bg-new` → `nb-green`). The minimum is not white, so 0% is
  distinguishable from blank cells that were not administered (white
  background).
- plotly and htmlwidgets are in Suggests: apps that don’t use
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md)
  don’t need to install them; without plotly,
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/reference/kit_plotly_style.md)
  stops and says what to install.
- The “圖” (“Charts”) tab in the component sample app now shows two
  styled plotly charts (a line chart by cohort, and an item × wave
  heatmap).

### Visible changes

- Danger buttons (`kit_button(kind = "danger")`) have a salmon
  (`nb-salmon`) background with ink text, including on hover and when
  pressed; before, the secondary button’s white background overrode it
  and it looked white. Disabled danger buttons use the disabled look.
  The design language already said this, so this is a fix; but the
  screen changes, so check pages with danger buttons when upgrading.
  `tools/check_gallery.R` also checks the danger button color.

### Fixes

- [`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md):
  when bslib is older than 0.11.0 (no Brite theme), it stops first and
  says to update bslib, instead of failing inside bslib.
- README from
  [`kit_new_app()`](https://jiewentsai.github.io/kitDesign/reference/kit_new_app.md):
  install with `pak::pkg_install("<帳號>/<app>")` or
  `remotes::install_github(..., upgrade = "always")` so outdated
  packages (for example bslib) are upgraded too.

## kitDesign 0.1.0 (2026-10-31)

First version: merges the separate interfaces of kitJoin 0.5.0 and
kitsUI 0.4.0 into one package (phase 1). The two apps do not use it yet
(phases 2 and 3); for the name mapping, see `brand/en/migration.md`.

### Setup

- [`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md),
  [`kit_theme()`](https://jiewentsai.github.io/kitDesign/reference/kit_theme.md),
  [`use_kit()`](https://jiewentsai.github.io/kitDesign/reference/use_kit.md),
  [`kit_header()`](https://jiewentsai.github.io/kitDesign/reference/kit_header.md),
  [`kit_app_meta()`](https://jiewentsai.github.io/kitDesign/reference/kit_app_meta.md),
  [`kit_app_description()`](https://jiewentsai.github.io/kitDesign/reference/kit_app_description.md),
  [`kit_versions()`](https://jiewentsai.github.io/kitDesign/reference/kit_versions.md),
  [`kit_logo_uri()`](https://jiewentsai.github.io/kitDesign/reference/kit_logo_uri.md),
  [`kit_colors()`](https://jiewentsai.github.io/kitDesign/reference/kit_colors.md).
- Styles moved from R strings to `inst/www/` (`kit-base.css`,
  `kit-brite.css`, `kit-design.css`), and scripts are in
  `inst/www/kit.js`; the screens are the same as kitJoin 0.5.0 and
  kitsUI 0.4.0.
- The header’s version line can include the kitDesign version
  (`show_kitdesign = TRUE`).

### Components

- Page guide, buttons, callout, details row, advanced settings, settings
  summary, still needed, next step, diagram, data table, step cards,
  checklist, step tabs (flow and grouped), chart colors.
- Value objects: `kit_status`, `kit_check`/`kit_checklist`, `kit_code`
  (with `as.tags()`, [`format()`](https://rdrr.io/r/base/format.html),
  [`print()`](https://rdrr.io/r/base/print.html); contents checked at
  construction).
- Modules: `kit_stepcards_*`, `kit_step_tabs_*`, `kit_run_gate_*`,
  `kit_code_panel_*`.
- “How to do it in R” wraps to at most 70 columns per line:
  [`kit_code_wrap()`](https://jiewentsai.github.io/kitDesign/reference/kit_code_wrap.md),
  [`kit_code_cols()`](https://jiewentsai.github.io/kitDesign/reference/kit_code_cols.md)
  (algorithm from kitJoin).

### Fixes

- When “How to do it in R” is open, a very long line of code no longer
  stretches the layout (`.kit-details > .kit-detail` gets
  `min-width: 0`).

### Development

- [`kit_new_app()`](https://jiewentsai.github.io/kitDesign/reference/kit_new_app.md):
  creates a new KIT app package skeleton.
- [`kit_gallery()`](https://jiewentsai.github.io/kitDesign/reference/kit_gallery.md):
  a sample app with every component.
- [`vignette("kitDesign")`](https://jiewentsai.github.io/kitDesign/articles/kitDesign.md):
  build a page step by step.
