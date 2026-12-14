# Changelog

## kitDesign 0.11.2 (2026-12-14)

patch：打不開瀏覽器時，app 不再關掉。

### 修正

- [`kit_open_browser()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)
  打不開瀏覽器時（例如 Windows
  帳號還沒有預設瀏覽器，[`browseURL()`](https://rdrr.io/r/utils/browseURL.html)
  回「file association for ‘<http://127.0.0.1>:…’ not available or
  invalid」），改印出網址請使用者自己打開瀏覽器，app
  繼續執行。原本這個錯誤會讓
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html)
  停下來，桌面捷徑顯示「啟動失敗」，但其實 app 已經在執行。用 runas
  開的學生帳號實測時發現。 kitsUI 的 `run_kitsui()`、kitJoin 的
  `run_kitjoin()` 與桌面捷徑都經過這個函式。

## kitDesign 0.11.1 (2026-12-07)

patch：在 WSL 裡打開 app 時，用 Windows 的瀏覽器。

### 修正

- [`kit_open_browser()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)
  在 WSL（Windows 上的 Linux）改用 Windows 的瀏覽器開網址：有 `wslview`
  用它，沒有就用 `explorer.exe`。R 在 Linux 預設用 `xdg-open`，但 WSL
  通常沒有設定預設瀏覽器，`xdg-open` 會退到 `www-browser` （Ubuntu 26.04
  的 WSL 是文字介面的
  w3m），在終端機裡開或什麼都沒開，學員只看得到「Listening on
  <http://127.0.0.1>:…」。 kitsUI 的 `run_kitsui()`、kitJoin 的
  `run_kitjoin()` 與桌面捷徑都經過這個函式。用 `options(browser = )` 或
  `R_BROWSER` 指定了瀏覽器時照舊；不是 WSL 時照舊。

## kitDesign 0.11.0 (2026-12-05)

minor：kitsUI 與 kitJoin 變快、變省記憶體的做法放進來。舊的 app
不用改；新寫法見各函式說明。

### 下載不留資料

- 新的 `kit_download_writer(data, writer)`：做出
  [`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)
  的 `content`，按下載時才用 `isolate(data())` 讀資料。 按鈕只留著
  reactive 和寫檔函式，不留資料。在
  [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html) 裡直接寫的
  `content` 如果用到旁邊的大表，session 會一直留著那張表 （kitJoin
  因此多留了約 800
  MB）。[`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)
  的說明與範例改用這個寫法。

### 只算一次

- 新的
  [`kit_memo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_memo.md)：一次執行的快取。同一個鍵（波次、題目、設定）只算一次，鍵的每一段前面寫上長度，名字裡有什麼字都不會混；
  可設 `max_mb`，超過時從最舊的丟。kitsUI 排除一題後改回全部題目，從約 4
  分鐘變成 1 秒。
- 新的
  [`kit_lazy_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_lazy_detail.md)：打開才計算的細節。收起來的內容
  Shiny 不算，所以裡面 output 的
  [`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html)
  等使用者打開才執行； 回來之前顯示「計算中…」。kitsUI
  排除一題後的結果從約 17 分鐘變成 5 秒，慢的部分打開才算。
- [`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)
  多回傳
  `memo`（[`kit_memo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_memo.md)），開始執行與結果過期時清掉；說明加上「只算一次」：結果只在按主要按鈕時算，
  其他地方讀 `result()`（kitsUI 以前打開結果頁會再計分一次）。
- 新的
  [`kit_count_calls()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_count_calls.md)：包住一個函式數它被呼叫幾次，測試裡檢查慢的步驟沒有多跑。

### 開發者工具

- 新的
  [`kit_bench()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench.md)、[`kit_bench_compare()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_bench_compare.md)：每一步的秒數與尖峰記憶體（R
  的記憶體），改程式前後並排比。
- 新的 `kit_manifest_update(packages)`：雲端版的 `manifest.json`
  只換指定的套件（和新需要的套件）與檔案檢查碼，其他套件留在原本的版本；
  整份重做會把二十幾個套件換成這台電腦的版本（kitsUI 會讓 shiny 從 1.14
  退回 1.13）。session 不是 UTF-8 時暫時設成 UTF-8；
  從本機資料夾裝的套件可以改用 `lib` 指定的套件庫；失敗時 manifest
  不動。在 kitsUI 上做出的檔和手動改的一個位元都不差。
  rsconnect、jsonlite 加入 Suggests。

## kitDesign 0.10.1 (2026-12-05)

patch：效能。頁面打開不用等 Google
字型，圖和表少重排，輸出少重畫；樣子不變，app 不用改。

### 字型

- 新的
  [`kit_fonts()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_fonts.md)：app
  的字型（圓體 400、500、700，JetBrains Mono 400、700）第一次從 Google
  Fonts 下載到這台電腦的快取 （約 18 MB，同時下載，幾秒），之後由 app
  自己送出。打開頁面不用等
  Google，沒有網路也一樣；瀏覽器還是只拿頁面用到的那幾片字型。
  下載失敗時改回向 Google 拿；`R CMD check`
  與測試時不下載；`options(kitDesign.font_local = FALSE)` 一律向 Google
  拿。 （bslib
  自己的本機字型會在每次畫頁面時把全部字檔複製到新的暫存資料夾，所以不用它。）
- [`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)
  只寫字型名稱，字型檔由
  [`kit_fonts()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_fonts.md)
  跟著主題一起來；不再載入 900 字重（只有打勾記號用到，改顯示 700）。
- 網站（pkgdown）照舊由瀏覽器向 Google 拿字型，字重改成和 app 一樣的
  400、500、700。
- [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)
  在執行中的 app 裡不再替每張圖另外連 Google 字型（頁面已經有了）；app
  外（存成 HTML 檔）照舊。

### 少重排、少重畫

- 打開收合區塊：裡面有圖或表時才讓它們照新大小重畫，以前每打開一次就讓整頁的圖和表重新排版兩次。
  對話側欄開關、加寬：頁面真的讓出位置時才重排。
- 步驟卡（[`kit_stepcards_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_stepcards_ui.md)）：只重畫狀態有變的那一步，以前任何一步動了，每一步的標題和「還差」都重畫。
- 執行分頁的設定摘要（`kit_run_tab_server(settings = )`）與還差那一行、主要按鈕（[`kit_run_gate()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_gate.md)）：內容真的變了才重畫、才更新按鈕。
- [`kit_safe_markdown()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_safe_markdown.md)：同一段文字只轉一次（對話每輪結束時整段重畫，以前每一輪都重轉）。
- 自訂品牌的標誌：同一組檔案只算一次識別碼。

### 表格與存檔

- [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_static_table.md)：表身整欄一起組成文字，不再每一格做一個標籤；2,000
  列從約 1.7 秒變成 0.01 秒，輸出一樣。
- 存成 .sav 時的變項名稱（同名欄位加 `_2`、`_3`）：改用查表，3,000
  個同名欄位從約 4 分鐘變成 0.02 秒，取的名稱一樣。
- [`kit_preview_table()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_preview_table.md)（和
  [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_static_table.md)）：有值標籤的大欄位先取要顯示的列再轉，不再整欄複製一份；9
  萬列 × 600 題的檔案預覽少用約 350 MB 記憶體。

## kitDesign 0.10.0 (2026-12-05)

minor：對話側欄（從 treehouse
搬過來，只搬樣子和瀏覽器端，接模型的部分留在 app）；純粹加東西，app
不用改，現有元件的樣子與行為都不變。

### 對話側欄

- `kit_chat_panel(id, ..., title, sub, meta, input, fab_state, side)`：下方角落一顆圓鈕打開的側欄，標題列（加寬、收起來）、
  一行資訊、會捲動的對話、輸入框；寬螢幕時頁面讓出位置。瀏覽器記住開著沒有、加寬沒有；
  `input$<id>_open` 說側欄開著沒有，關著時裡面的 output
  不畫。一頁放一個。
- `kit_chat_input(id, ..., placeholder, send_label, rows)`：輸入框和一排按鈕。送出按鈕或
  Ctrl／⌘ + Enter 設定
  `input$<id>_submit`（`text`、`n`）；字留在框裡，直到伺服器呼叫
  [`kit_chat_clear()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_clear.md)，app
  不收的訊息不會不見。
- `kit_chat_clear(id)`、`kit_chat_open(id, open)`：從伺服器清空輸入框、打開或收起側欄；模組裡也能用。
- 一輪對話的區塊：[`kit_chat_turn()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)、[`kit_chat_user()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)（照打的樣子）、[`kit_chat_reply()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)（安全的
  Markdown）、
  [`kit_chat_tools()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)（做了什麼，小的等寬字）、[`kit_chat_note()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)、[`kit_chat_wait()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)、[`kit_chat_status()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)、
  [`kit_chat_alert()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_blocks.md)（被擋下的動作、等著開始的工作）。
- `kit_chat_summary(status, result, ask, options, suggest)`：一輪結束的摘要卡；最新一輪的選項是按鈕，按一下就回答。
- `kit_meter(label, pct, note)`：用量條（內容視窗、每週用量），50%
  起黃、80% 起紅。
- `kit_safe_markdown(text)`：給模型的文字用的 Markdown：HTML
  照字面顯示，只留網頁和 email 連結（開新分頁），
  寬表格自己左右捲，公式留給 MathJax（app 有載時排版）。要
  commonmark（Suggests），沒裝時照原文顯示。
- 有新內容時對話捲到最下面，使用者往上捲在讀時不動。
- [`kit_chat_demo()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chat_demo.md)：不接模型的範例
  app，回答就是照著回給你，用來看樣子和試操作。

## kitDesign 0.9.0 (2026-12-05)

minor：讓 app 閒著時不忙的伺服器小工具，加上逐行差異與有動作的提示框（從
treehouse 搬過來）；純粹加東西，app 不用改，現有元件的樣子與行為都不變。

### 伺服器小工具

- `kit_keep_if_changed(r, initial)`：跟著
  `r()`，但值真的變了才往下傳；輪詢的狀態包起來再畫，
  值沒變就不重畫（[`renderUI()`](https://rdrr.io/pkg/shiny/man/renderUI.html)
  每畫一次，瀏覽器就把每個 output 看不看得到送回來）。
- `kit_every(ms, fn, session, on_error)`：每隔 `ms` 毫秒跑一次
  `fn()`，用 Shiny 自己的計時器
  （[`observe()`](https://rdrr.io/pkg/shiny/man/observe.html) ＋
  [`invalidateLater()`](https://rdrr.io/pkg/shiny/man/invalidateLater.html)），不用
  [`later::later()`](https://later.r-lib.org/reference/later.html)（Shiny
  會把它的秒當毫秒，app 一直忙）。 `session = NULL` 是整個 app
  一個、沒開瀏覽器也跑；`fn()` 出錯交給 `on_error`，工作不會停；回傳的
  observer 可以 `$destroy()`。
- `kit_tick_ms(ms, hidden_ms = 30000)`：分頁在前面時是
  `ms`，藏到後面時至少 `hidden_ms`；模組裡也能用。 `kit.js` 新送一個
  input：`kit_visible`（連上時與每次切換分頁時）。
- `kit_file_cache(fun, default)`：包住讀檔函式，同一個檔的大小和修改時間（到微秒）沒變就不再讀。

### 元件

- `kit_line_diff(old, new, context = 2)`：兩份文字的逐行差異，每行開頭是
  `+`、`-`、空白或 `@`（略過的一段）。 裝了
  diffobj（Suggests）用它的編譯版比對，很快；沒裝用 R 自己的比對。
- `kit_diff_ui(diff, title, label, action, open, empty)`：可收合的一列，標題是檔名、加幾行減幾行、右邊一個小按鈕；
  打開是上色的差異（加的綠、刪的紅、略過的灰），行首的記號留著，不靠顏色也分得出來。按標題上的按鈕不會開合那一列。
- `kit_notice(title, ..., action, note, warn = TRUE)`：有動作的提示框：找到什麼（粗體）、細節、修好它的按鈕、
  按了會怎樣。和
  [`kit_callout()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_callout.md)
  不同，按鈕放在框裡，因為它修的就是框裡說的事。
- 新的 CSS
  class：`.kit-notice`、`.kit-notice-title`、`.kit-notice-action`、`.kit-notice-note`；
  `.kit-diff`、`.kit-diff-label`、`.kit-diff-count`、`.kit-diff-n-add`、`.kit-diff-n-del`、`.kit-diff-action`、
  `.kit-diff-body`、`.kit-diff-add`、`.kit-diff-del`、`.kit-diff-gap`、`.kit-diff-ctx`。

### 文件

- 套件開發須知新的一節「沒事的時候不要忙」：上面這些小工具什麼時候用，以及怎麼檢查
  app 閒著時的 CPU。

## kitDesign 0.8.0 (2026-11-04)

- The KIT validation standard: `inst/validation/criteria.md` (bounded
  checks by output and error type, a fixed quantity per layer,
  acceptance criteria before generation, a regression test for every
  fault, mutation testing, four metrics). Every KIT package keeps a
  report in `inst/validation/validation.md`.
- [`kit_validation()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_validation.md)
  opens a package’s report (or the standard);
  [`kit_validation_url()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_validation.md)
  gives its GitHub address;
  [`use_kit_validation()`](https://jiewentsai.github.io/kitDesign/zh/reference/use_kit_validation.md)
  adds the report template to a new package.
- `kit_page(validation = TRUE)` (and
  [`kit_header()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_header.md),
  [`kit_app_meta()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_app_meta.md))
  end the version line with a link “驗證報告” to the app’s report.

## kitDesign 0.7.1 (2026-11-02)

patch：頁首版本行的順序與寫法。

- 版本行先列套件、最後才是日期：app、`meta_extra`（另一個主要套件）、`show_kitdesign = TRUE`
  時的 kitDesign， 然後是日期。kitsUI 的頁首變成「kitsUI v0.8.3 · kits
  v0.25.2 · 2026-11-02」。
- kitDesign 的版本也加上 v（「kitDesign v0.7.1」），和其他版本一樣。
- 文件：kitDesign 只是模板，app
  的頁首通常不列（`show_kitdesign = FALSE`）；新 app
  範本（[`kit_new_app()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_new_app.md)）
  與 vignette 不再打開它。元件樣張的頁首改成「kitDesign v0.7.1 ·
  日期」。

## kitDesign 0.7.0 (2026-11-01)

minor：新的互動資料表與範圍選擇列（給 kitItemBank）；純粹加東西，app
不用改，現有元件的樣子與行為都不變。

### 元件

- `kit_dt(df, selection, page_length, search, wrap_cols, min_widths, ordering, options, ...)`：互動資料表
  （DT），放在
  [`DT::renderDT()`](https://rdrr.io/pkg/DT/man/dataTableOutput.html)
  裡，給要搜尋、換頁、點選的表（題目清單、搜尋結果）。和
  [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_static_table.md)
  同一個樣子：2px 框、黑表頭白字、斑馬紋、列之間的線、`small`
  字級、數字欄自動靠右（等寬數字）。 選到的列是淡萊姆、左邊一條 KIT
  綠，不是藍色；可以點選的表滑過時變淡、游標是手指。 文字是中文（「共 37
  列，第 1–20
  列」「上一頁」「下一頁」「沒有符合的資料」）；換頁按鈕長得像小按鈕 （≥
  36px、目前這一頁萊姆色），手機上只留上一頁、目前這一頁、下一頁。`page_length = 0`
  是全部顯示、不分頁； `wrap_cols`
  的欄換行，其他欄不換行。寬的表在自己的框裡左右捲，手機上整頁不左右捲。
  表頭與換頁按鈕可以用鍵盤到，焦點是藍框。DT 是 Suggests：用到的 app 要
  `Imports: DT`。
- `kit_scope_bar(input, line, actions, panel)`：範圍選擇列。全 app
  共用的一個選擇（例如用哪一份題庫），
  放在分頁列正下方、不加框：單選圓鈕、一行
  hint、右邊的小按鈕，以及選了以後要確認的內容。
- 新的 CSS class（只作用在新的 class 上，不碰現有的元件）：
  - `table.kit-dt`、`.kit-dt-selectable`、`.kit-dt-nowrap`、`.kit-dt-wrap`，以及
    [`kit_dt()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_dt.md)
    包在表外面的
    `.kit-dt-box`、`.kit-dt-top`、`.kit-dt-scroll`、`.kit-dt-foot`；
  - `.kit-scopebar`、`.kit-scopebar-line`、`.kit-scopebar-actions`、`.kit-scopebar-todo`、`.kit-scopebar-panel`；
  - `.kit-buttons`：一排按鈕（一般按鈕＋小按鈕），間距
    `sp-2`，放不下就換行。
- 設計語言 v1.2：資料表（DataTable）加上「結果的表用
  [`kit_static_table()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_static_table.md)、要操作的表用
  [`kit_dt()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_dt.md)」；
  新的一節「範圍選擇列（ScopeBar）」。
- 元件樣張（[`kit_gallery()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_gallery.md)）多了「互動表與範圍」分頁。

### 看得到的改變

- 沒有：現有的元件、函式、頁面一模一樣（`tools/check_gallery.R`
  每個分頁的截圖和 0.6.0 比過：只有版本行不同）。

### 修正

- 收合區塊（[`kit_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_detail.md)、[`kit_advanced()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_advanced.md)
  等所有 `<details>`）裡的 htmlwidget（plotly、DT、visNetwork）：
  打開時，`kit.js` 先通知 Shiny 裡面的 output
  看得到了，等版面排好（下一個畫面）再讓圖重新量大小， 300ms
  後再量一次（接住打開以後才畫好的
  output）。以前是同一刻就量，收起來時已經畫成細細一條的圖，
  打開後有時還是細細一條。畫面不變。
- `tools/check_gallery.R`：比的是
  `clientWidth`（視窗寬減掉直捲軸），有直捲軸的系統上不會誤報「左右捲」。

## kitDesign 0.6.1 (2026-11-01)

### 修正

- 收起來的
  `<details>`（[`kit_detail()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_detail.md)
  等）裡面的東西不排版（`display: none`）。新的 Chrome、Firefox
  收起來時只是看不到，裡面的元素還有寬高，Shiny 就以為裡面的圖看得到，在
  76px 寬的框裡畫 plotly： 圖畫壞（打開後擠成一條），還跳「axis
  scaling」的錯，連帶擋住同一頁其他畫面的更新（kitsUI 按「用這一回合的
  固定檔開始下一回合」後 ① 沒有更新）。現在收起來時 Shiny
  知道它藏著，打開才畫，寬度也對。

## kitDesign 0.6.0 (2026-11-01)

minor：圖的工具列可以下載投稿用的圖；app 不用改。

### 元件

- [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)
  的工具列：
  - 「下載 PNG」一律 2100 像素寬（7 吋、300
    dpi；長寬比照畫面，不受視窗大小影響），檔案裡寫 300 dpi： 插進 Word
    預設就是 7 吋寬（雙欄論文的寬度），投稿系統讀到的也是 300
    dpi。以前是畫面大小的 2 倍、沒寫 dpi。
  - 新的「下載 SVG」：向量圖，給要 600 dpi 以上、EPS 或 PDF 的期刊（用
    Inkscape、Illustrator 轉）。
    文字只記字型名稱，用打開它的電腦裡有的字型（圓體是網頁字型，沒裝的電腦會換成系統字型）。
  - 兩個都在瀏覽器裡做，不經過 R、不增加伺服器負擔；下載的單一 HTML
    檔裡也能用。存檔不經過頁面上的連結，外掛攔不到。

## kitDesign 0.5.2 (2026-11-01)

### 修正

- Firefox 裝了某些外掛（例如 Google PDF Viewer
  這類「線上檢視文件」的外掛）時，下載還是 Not Found：
  外掛會攔截頁面上的下載連結，自己把頁面導到下載網址。現在
  [`kit_download_button()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_download_button.md)
  是 `<button data-kit-href data-kit-download>`，不是
  `<a href download>`：按鈕上沒有連結，外掛攔不到； 按下去由 `kit.js`
  在背景拿檔案再存檔（存檔的連結不放進頁面，外掛也看不到）。
  畫面不變；app 的測試若讀按鈕的 `href`、`download` 屬性，改讀
  `data-kit-href`、`data-kit-download`。

## kitDesign 0.5.1 (2026-11-01)

### 修正

- Firefox：按下載按鈕時會跳出「離開前提醒」，按「離開」後頁面真的離開、連線斷掉，下載變成
  Not Found。現在下載不離開頁面：`kit.js` 在背景用 `fetch()`
  拿檔案，再直接存檔（所有瀏覽器都一樣）。
  下載中按鈕變淡、不能重複按（`.kit-downloading`）。
- [`?kitDesign`](https://jiewentsai.github.io/kitDesign/zh/reference/kitDesign-package.md)
  與所有函式的說明改成英文（R 裡的說明、英文網站）。中文說明放在
  `pkgdown/zh/man/`，中文網站照用。

## kitDesign 0.5.0 (2026-11-01)

minor：版本行可以寫 app 的名稱；現有的 app 不用改，畫面也不會變。

### 元件

- [`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)、[`kit_header()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_header.md)、[`kit_app_meta()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_app_meta.md)
  多了 `package`：app 的套件名稱寫在版本行最前面， 「kitsUI v0.5.0 ·
  2026-10-31 · kits 0.25.2」。回報問題時一看就知道是哪個 app 的哪一版。
  預設 `NULL`：不寫名稱，和以前一樣。

## kitDesign 0.4.0 (2026-10-31)

minor：kitJoin 與 kitsUI 各有一份的機制搬進 kitDesign；舊的 app
不用改，兩個 app 的畫面與下載的檔案一模一樣。

### 元件

- 檔案的小工具（原本 kitJoin、kitsUI
  各一份一模一樣的）：[`kit_fix_utf8_chr()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)、[`kit_fix_utf8_df()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)、
  [`kit_is_valid_utf8_df()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)、[`kit_sav_safe_names()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)、[`kit_truncate_bytes()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)、[`kit_gz_path()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)、[`kit_open_browser()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_files.md)。
- `kit_download_button(session, id, label, filename, content, class, app)`：下載按鈕（從兩個
  app 的 `R/download.R`
  搬過來）。中文檔名在每個瀏覽器都存得對：網址最後一段、`Content-Disposition`
  （`filename` 與 UTF-8 的 `filename*`）、`<a download>`
  都是同一個檔名。`.csv`、`.zip`、`.html` 用自己的 MIME，其他是
  `application/octet-stream`。寫檔出錯時寫 log、跳出紅色通知、回 500。
  `app`（預設 `getOption("kitDesign.app", "kit")`）是 log 裡的 app
  名稱，也是全中文檔名的 ASCII 備用名（小寫）；app 在 `.onLoad()`
  設一次。
- `kit_test_download(session, id, write = TRUE)`：[`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html)
  裡按下載，回傳 `httpResponse` 和檔名。
- [`kit_is_cloud()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_is_cloud.md)：是不是雲端版（`KIT_DEPLOY`，沒有時看
  `R_CONFIG_ACTIVE = "rsconnect"`）。
- `kit_cloud_footer(sections, links, title, id)`：雲端版使用須知（頁尾的灰色小字）；
  每一段的段名與內文、參考連結由 app
  給。[`kit_cloud_banner()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_cloud_banner.md)
  搬到同一個檔（`R/cloud.R`）。
- [`kit_run_tab_ui()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)／[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_run_tab_ui.md)：執行分頁的骨架（kitJoin
  的六個分頁都是這個樣子）。 UI 照頁面骨架排：這一頁做什麼 →
  分頁自己的設定（`...`）→ 設定摘要 → 還差 → 主要按鈕 → 狀態框 → 重點 →
  下載 → 細節列（結果的細節、用 R 怎麼做）→ 下一步。server 在分頁的
  [`moduleServer()`](https://rdrr.io/pkg/shiny/man/moduleServer.html)
  裡呼叫， 做好狀態流：還差與停用、設定摘要、按下去（`guard()` →
  進度條裡 `run()` → `done(result)`，出錯是 `error(e)`）→
  狀態框、通知、捲到狀態框；改了設定（`stale_on()`）→【要重新執行】；結果的重點、
  細節與「用 R
  怎麼做」。要使用者確認的錯誤（`confirm`）跳出視窗、不通知。回傳
  `result`、`status`、 `state`、`run(...)`。不是 Shiny 模組：設定的
  input 留在分頁自己的 namespace，id 不變
  （`<tab>-run`、`<tab>-status`、`<tab>-code`…）。

## kitDesign 0.3.0 (2026-10-31)

minor：新的函式與選項，舊的 app 不用改；KIT 的畫面一模一樣。

### 元件

- [`kit_brand()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_brand.md)：品牌物件（S3），標誌與顏色不再寫死，不是
  KIT 的計畫也能用。
  `kit_brand(name, logo, mark, logo_alt, colors)`：`logo`
  是頁首的標誌、`mark` 是瀏覽器分頁的 圖示（SVG 或
  PNG；檔案在建立時讀進來）；`colors` 用設計語言的名稱換顏色：
  `ink`、`page`、`card`、`accent`（`--nb-lime`）、`accent_light`（`--nb-bg-new`）、
  `primary`（`--nb-green`）、`primary_hover`（`--nb-green-hover`）、`success`（`--nb-mint`）、
  `warning`（`--nb-yellow`）、`danger`（`--nb-salmon`）、`info`（`--nb-sky`）。
  不認得的名稱會停下來，列出可以用的名稱。不給參數就是 KIT。
- [`kit_current_brand()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_current_brand.md)：`options(kitDesign.brand = kit_brand(...))`
  設定一次，所有函式都用它； 沒有設定時是 KIT。
- [`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)、[`kit_header()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_header.md)、[`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)、[`kit_colors()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_colors.md)、[`kit_chart_sequential()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chart_sequential.md)、
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)
  多一個 `brand =` 參數（預設
  [`kit_current_brand()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_current_brand.md)）：
  - 頁首的標誌、替代文字、分頁圖示從品牌來；自己的標誌檔在 Shiny
    裡由一個只有這些檔的 htmlDependency 提供，`logo = "inline"` 時寫成
    data URI。
  - 顏色和 KIT 不同時，頁首多一小段
    `<style>html:root { --nb-…: … }</style>`；bslib 主題的
    `primary`、`link-color`、`body-bg`、`border-color` 也換。KIT
    的品牌不放這一段。
  - 熱圖的色階從品牌來（淡端是 `accent_light` 的極淡色，中間在 Lab
    空間內插到 `primary`）； 類別色（Okabe–Ito）不換，維持色盲友善。
- `kit_gallery(brand = "demo")`：用藍色系的示範品牌看所有元件；`tools/check_gallery.R`
  的第三個參數 `demo` 也是。示範的標誌在 `inst/examples/brand/`。
- [`kit_new_app()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_new_app.md)
  的 README 多一個 `brand =` 的例子。

### 樣式

- `inst/www/` 的 CSS 不再寫死 KIT 的品牌色：`kit-base.css` 與
  `kit-brite.css` 改用 `--nb-*` 變數； `kit-brite.css` 的 `:root`
  多兩個變數：`--nb-green-hover`、`--nb-bg-new`。KIT
  的值不變，畫面不變。

### 修正

- [`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)
  不再讀工作目錄或上層資料夾的 `_brand.yml`（bslib 0.9 起 `bs_theme()`
  會自己找， 例如 `brand/_brand.yml`）：品牌只從
  [`kit_brand()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_brand.md)
  來。沒有 `_brand.yml` 的地方（部署的 app） 主題一模一樣；開發時旁邊有
  `_brand.yml` 的話，以前會被它改掉字型與顏色。

### 開發

- 網站（pkgdown，`_pkgdown.yml`、`pkgdown/extra.css`、`vignettes/articles/`）：首頁、開始使用、
  元件一覽（元件直接畫在頁面上，旁邊是程式碼）、圖、換成別的品牌、設計語言、版本與發布、函式參考
  （照元件分組）、更新紀錄。`.github/workflows/pkgdown.yaml` 會在 push
  到 main 時建好網站、 放到 `gh-pages` 分支；`docs/` 不進
  git。本機：[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html)。

## kitDesign 0.2.0 (2026-10-31)

minor：新的函式與選項，舊的 app 不用改。

### 元件

- [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)：plotly
  圖（例如 kits 的
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html)）套上 KIT
  的樣子，和 app 看起來是一套。 圓體字、`nb-ink` 字與軸線、`text-hint`
  刻度、`line-soft` 格線、`line` 零線、白底、靠左的粗體標題
  （放不下時換行）、每一條軸（包括並排的小圖）、Okabe–Ito 的
  `colorway`（plotly 的預設色換成同一個 位置的
  Okabe–Ito；指定的顏色不動）、熱圖換成 KIT
  的色階、白底黑框的滑過說明框、圖例的位置 （超過 4 項或太長、或圖寬小於
  600px 時放到下面）、精簡的工具列（下載 PNG、放大、縮小、
  回到原來的範圍；沒有 plotly 的標誌；繁體中文）。只改樣子，不改資料。
  `legend = "keep"`、`colorscale = FALSE` 可以不換圖例位置、不換色階。
  和 kits、kitsUI 一起用的順序：kits 的
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) → kitsUI 換色
  → kitsUI 換中文 →
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)。
- [`kit_plotly_fonts()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_fonts.md)：plotly
  圖附上 Google Fonts 的圓體（`data-external`，存成單一 HTML 時
  不把字型檔塞進去）；下載的 HTML 也是 app
  的字型。[`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)
  預設已經附上。
- [`kit_chart_sequential()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_chart_sequential.md)：連續數值的色階（極淡萊姆
  `#f3f7d3` → `bg-new` → `nb-green`）。最小值不是白色，0%
  和沒有施測的空格（白底）看得出來不同。
- plotly 與 htmlwidgets 是 Suggests：沒有用到
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)
  的 app 不用裝；沒有 plotly 時
  [`kit_plotly_style()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_plotly_style.md)
  停下來，說要裝什麼。
- 元件樣張的「圖」分頁換成兩張套好樣子的 plotly 圖（各世代的線圖、題目 ×
  波次的熱圖）。

### 看得到的改變

- 危險按鈕（`kit_button(kind = "danger")`）是鮭魚色（`nb-salmon`）底、墨色字，滑過、按下時也是；
  之前小按鈕的白底蓋掉了它，看起來是白色的。停用的危險按鈕照停用的樣子。設計語言本來就這樣寫，
  所以這是修正；但畫面會變，升級時看一下有危險按鈕的頁面。
  `tools/check_gallery.R` 也檢查危險按鈕的顏色。

### 修正

- [`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)：bslib
  比 0.11.0 舊（沒有 Brite 主題）時，先停下來說要更新 bslib， 不再在
  bslib 裡面出錯。
- [`kit_new_app()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_new_app.md)
  的 README：用 `pak::pkg_install("<帳號>/<app>")` 或
  `remotes::install_github(..., upgrade = "always")`
  安裝，太舊的套件（例如 bslib）會一起升級。

## kitDesign 0.1.0 (2026-10-31)

第一版：把 kitJoin 0.5.0 與 kitsUI 0.4.0 各自的介面合成一個套件（phase
1）。 兩個 app 還沒有改用它（phase 2、3）；名稱對照見
`brand/遷移對照.md`。

### 設定

- [`kit_page()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_page.md)、[`kit_theme()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_theme.md)、[`use_kit()`](https://jiewentsai.github.io/kitDesign/zh/reference/use_kit.md)、[`kit_header()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_header.md)、[`kit_app_meta()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_app_meta.md)、
  [`kit_app_description()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_app_description.md)、[`kit_versions()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_versions.md)、[`kit_logo_uri()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_logo_uri.md)、[`kit_colors()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_colors.md)。
- 樣式從 R 字串搬到
  `inst/www/`（`kit-base.css`、`kit-brite.css`、`kit-design.css`），
  小程式在 `inst/www/kit.js`；畫面和 kitJoin 0.5.0、kitsUI 0.4.0 一樣。
- 頁首的版本行可以接上 kitDesign 的版本（`show_kitdesign = TRUE`）。

### 元件

- 頁面說明、按鈕、提示框、細節列、進階設定、設定摘要、還差、下一步、圖解、資料表、
  步驟卡、檢查清單、步驟分頁（流程與分組兩種）、圖的顏色。
- 值物件：`kit_status`、`kit_check`／`kit_checklist`、`kit_code`（有
  `as.tags()`、
  [`format()`](https://rdrr.io/r/base/format.html)、[`print()`](https://rdrr.io/r/base/print.html)；建構時檢查內容）。
- 模組：`kit_stepcards_*`、`kit_step_tabs_*`、`kit_run_gate_*`、`kit_code_panel_*`。
- 「用 R 怎麼做」每行最多 70
  欄：[`kit_code_wrap()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_code_wrap.md)、[`kit_code_cols()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_code_cols.md)（演算法來自
  kitJoin）。

### 修正

- 「用 R
  怎麼做」打開時，很長的一行程式碼不再把版面撐寬（`.kit-details > .kit-detail`
  加上 `min-width: 0`）。

### 開發

- [`kit_new_app()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_new_app.md)：開一個新的
  KIT app 套件骨架。
- [`kit_gallery()`](https://jiewentsai.github.io/kitDesign/zh/reference/kit_gallery.md)：所有元件的樣張
  app。
- [`vignette("kitDesign")`](https://jiewentsai.github.io/kitDesign/zh/articles/kitDesign.md)：一步一步做一頁。
