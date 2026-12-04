# kitDesign 對話側欄範例：不接模型，回答就是把你說的話照著回給你，用來看樣子和試操作
#
# shiny::runApp(system.file("examples/chat", package = "kitDesign"))
# 或 kitDesign::kit_chat_demo()
#
# 試試看：
# - 左下角的圓鈕打開側欄；↔ 加寬；重新整理後還是開著、一樣寬
# - Ctrl 或 ⌘ + Enter 送出；回答來之前再送，會被擋下來，輸入框裡的字不會不見
# - 每一輪最後的摘要卡：按選項就直接回答
# - 句子裡有「擋」：那一輪下面多一個「被擋下的動作」
# - 往上捲在讀的時候，新的回答不會把畫面拉走
#
# 公式用 MathJax 排版（shiny::withMathJax()，要連網）。

library(shiny)
library(kitDesign)

reply_md <- function(text) {
  paste0(
    "你說：\n\n> ", gsub("\n", "\n> ", text, fixed = TRUE), "\n\n",
    "這是 **echo** 的回答，只是用來看樣子。公式照樣排版：$\\bar{x} = \\frac{1}{n}\\sum_i x_i$。\n\n",
    "| 項目 | 數字 |\n|---|---:|\n| 字數 | ", nchar(text), " |\n| 行數 | ",
    length(strsplit(text, "\n", fixed = TRUE)[[1]]), " |\n\n",
    "連結只留網頁的：[kitDesign](https://jiewentsai.github.io/kitDesign/)；",
    "<b>HTML 標籤</b>會照字面顯示。"
  )
}

turn_block <- function(t, latest) {
  kit_chat_turn(
    running = !t$done,
    kit_chat_user(t$text, when = t$when),
    kit_chat_tools(c("讀了 plan.md", "跑了 Rscript gates.R")),
    if (t$done) kit_chat_reply(reply_md(t$text)),
    if (!t$done) kit_chat_wait(),
    if (t$done) kit_chat_status("完成", paste0(t$secs, " 秒"), "這一輪 US$0.00"),
    if (t$done && grepl("擋", t$text, fixed = TRUE)) kit_chat_alert(
      "被擋下的動作",
      div(code("rm -rf out/"),
          if (latest) tags$button(type = "button", class = "btn btn-sm btn-outline-secondary",
                                  onclick = "Shiny.setInputValue('allow', Math.random())",
                                  "允許一次再試"))
    ),
    if (t$done) kit_chat_summary(
      "wait", result = "照著回答了", ask = "接下來要做哪一個？",
      options = c("再說一次", "換個說法"), suggest = "再說一次：最快看到下一輪的樣子。",
      latest = latest
    )
  )
}

ui <- kit_page(
  "對話側欄範例", "kit_chat_panel() 與一輪對話的各個區塊",
  withMathJax(),
  kit_callout("左下角的「對話」打開側欄。這個範例不接模型：送出的話會照著回給你，讓你看各個區塊的樣子。"),
  kit_chat_panel(
    "chat",
    uiOutput("chat_log"),
    title = "對話",
    sub = "· echo 範例",
    meta = uiOutput("chat_meta"),
    input = kit_chat_input(
      "chat",
      kit_button("chat_new", "開新對話"),
      uiOutput("chat_count", inline = TRUE)
    ),
    fab_state = uiOutput("chat_state", inline = TRUE)
  )
)

server <- function(input, output, session) {
  turns <- reactiveVal(list())
  busy <- reactiveVal(FALSE)

  observeEvent(input$chat_submit, {
    if (busy()) {
      return(showNotification("還在回上一句，等它回完再送。", type = "warning"))
    }
    t <- list(text = input$chat_submit$text, when = format(Sys.time(), "%H:%M:%S"),
              started = Sys.time(), done = FALSE)
    turns(c(turns(), list(t)))
    busy(TRUE)
    kit_chat_clear("chat")
  })

  # 假裝模型在想：1.5 秒後回答
  observe({
    req(busy())
    invalidateLater(300)
    ts <- isolate(turns())
    n <- length(ts)
    secs <- as.numeric(difftime(Sys.time(), ts[[n]]$started, units = "secs"))
    if (secs < 1.5) return()
    ts[[n]]$done <- TRUE
    ts[[n]]$secs <- round(secs, 1)
    turns(ts)
    busy(FALSE)
  })

  observeEvent(input$chat_new, {
    if (busy()) return(showNotification("還在回，等它回完。", type = "warning"))
    turns(list())
  })
  observeEvent(input$allow, showNotification("範例：這裡會允許那個動作，再送一次。"))

  output$chat_log <- renderUI({
    ts <- turns()
    if (!length(ts)) return(p(class = "kit-hint", "還沒有對話。說點什麼吧。"))
    lapply(seq_along(ts), function(i) turn_block(ts[[i]], latest = i == length(ts)))
  })
  output$chat_state <- renderUI({
    if (busy()) span(class = "kit-chat-fab-state", " · 做中…")
  })
  output$chat_meta <- renderUI({
    n <- length(turns())
    tagList(
      div("模型 ", tags$b("echo"), " · 思考力道 ", tags$b("預設")),
      if (n == 0) kit_meter("內容", NA, note = "送出第一句後才知道")
      else kit_meter(sprintf("內容 %dk / 200k", 20 * n), min(100, 10 * n)),
      kit_meter("本週用量", 64, note = "12/08 09:00 重置")
    )
  })
  output$chat_count <- renderUI({
    span(class = "kit-hint", if (length(turns())) sprintf("這段對話 %d 輪", length(turns())) else "新對話")
  })
}

shinyApp(ui, server)
