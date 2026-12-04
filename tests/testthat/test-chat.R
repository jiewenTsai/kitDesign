html <- function(x) as.character(htmltools::renderTags(x)$html)

test_that("kit_chat_panel() builds the button, the panel and the input box", {
  out <- html(kit_chat_panel("chat", shiny::uiOutput("log"), title = "Chat", sub = "proj",
                             meta = "model x", side = "right"))
  expect_match(out, 'id="chat_fab"', fixed = TRUE)
  expect_match(out, 'data-kit-chat-toggle="chat"', fixed = TRUE)
  expect_match(out, 'class="kit-chat-fab kit-chat-right"', fixed = TRUE)
  expect_match(out, 'id="chat_panel"', fixed = TRUE)
  expect_match(out, 'data-side="right"', fixed = TRUE)
  expect_match(out, 'aria-label="Chat"', fixed = TRUE)
  expect_match(out, 'data-kit-chat-wide="chat"', fixed = TRUE)
  expect_match(out, 'data-kit-chat-close="chat"', fixed = TRUE)
  expect_match(out, '<div class="kit-chat-meta">model x</div>', fixed = TRUE)
  expect_match(out, 'id="chat_scroll" class="kit-chat-scroll"', fixed = TRUE)
  expect_match(out, 'id="log"', fixed = TRUE)
  expect_match(out, 'id="chat_text"', fixed = TRUE)
  expect_match(out, 'data-kit-chat-send="chat"', fixed = TRUE)
  # no meta, no meta row; default side is left
  out2 <- html(kit_chat_panel("talk"))
  expect_false(grepl("kit-chat-meta", out2, fixed = TRUE))
  expect_match(out2, 'class="kit-chat-panel kit-chat-left"', fixed = TRUE)
  expect_match(out2, 'id="talk_text"', fixed = TRUE)
})

test_that("kit_chat_panel() and kit_chat_input() check their arguments", {
  expect_error(kit_chat_panel("1chat"), "one name")
  expect_error(kit_chat_panel(c("a", "b")), "one name")
  expect_error(kit_chat_panel("chat", side = "top"))
  expect_error(kit_chat_panel("chat", title = c("a", "b")), "one string")
  expect_error(kit_chat_input("a b"), "one name")
})

test_that("kit_chat_input() puts extra buttons after the send button", {
  out <- html(kit_chat_input("chat", kit_button("chat_stop", "Stop"), placeholder = "Say", send_label = "Go"))
  expect_match(out, 'placeholder="Say"', fixed = TRUE)
  expect_match(out, 'data-kit-chat-text="chat"', fixed = TRUE)
  expect_true(regexpr(">Go<", out, fixed = TRUE) < regexpr("chat_stop", out, fixed = TRUE))
})

test_that("kit_chat_clear() and kit_chat_open() send a kit-chat message with the namespaced id", {
  sent <- list()
  session <- list(ns = function(x) paste0("m-", x),
                  sendCustomMessage = function(type, msg) sent[[length(sent) + 1]] <<- list(type, msg))
  kit_chat_clear("chat", session = session)
  kit_chat_open("chat", FALSE, session = session)
  expect_equal(sent[[1]], list("kit-chat", list(id = "m-chat", clear = TRUE)))
  expect_equal(sent[[2]], list("kit-chat", list(id = "m-chat", open = FALSE)))
  expect_error(kit_chat_clear("chat", session = NULL), "server function")
})

test_that("the blocks of a turn draw as expected", {
  t <- html(kit_chat_turn(
    kit_chat_user("line 1\n<b>2</b>", when = "10:02"),
    kit_chat_tools(c("read a", "", NA, "ran b")),
    kit_chat_reply("**ok**"),
    kit_chat_note("compacted"),
    kit_chat_wait(),
    kit_chat_status("done", NULL, "", "12 s", state = "error"),
    kit_chat_alert("Refused", shiny::tags$code("rm"), warn = FALSE),
    running = TRUE
  ))
  expect_match(t, 'class="kit-chat-turn kit-chat-turn-running"', fixed = TRUE)
  expect_match(t, '<span class="kit-chat-when">10:02</span>', fixed = TRUE)
  expect_match(t, "line 1\n&lt;b&gt;2&lt;/b&gt;", fixed = TRUE)
  expect_match(t, "<div>read a</div>\n    <div>ran b</div>", fixed = TRUE)
  expect_match(t, "<strong>ok</strong>", fixed = TRUE)
  expect_match(t, '<div class="kit-chat-note">compacted</div>', fixed = TRUE)
  expect_match(t, 'role="status">\u6b63\u5728\u505a\u2026', fixed = TRUE)
  expect_match(t, 'class="kit-chat-status kit-chat-st-error">done \u00b7 12 s<', fixed = TRUE)
  expect_match(t, 'class="kit-chat-alert kit-chat-alert-info"', fixed = TRUE)
  expect_null(kit_chat_tools(character(0)))
  expect_null(kit_chat_tools(c("", NA)))
  expect_match(html(kit_chat_reply("**x**", markdown = FALSE)), "kit-md-plain\">**x**", fixed = TRUE)
  expect_error(kit_chat_status("x", state = "Bad state"), "lower-case")
  expect_false(grepl("kit-chat-when", html(kit_chat_user("hi")), fixed = TRUE))
})

test_that("kit_chat_summary() gives buttons on the latest turn and text on older ones", {
  s <- html(kit_chat_summary("wait", result = "Gate 2 failed", ask = "Which?",
                             options = c("Keep", "", "Change"), suggest = "Change", id = "c1"))
  expect_match(s, 'class="kit-chat-summary kit-chat-summary-wait"', fixed = TRUE)
  expect_match(s, ">\u7b49\u4f60\u6c7a\u5b9a<", fixed = TRUE)
  expect_match(s, 'data-kit-chat-fill="c1" data-kit-chat-go="1" data-text="1. Keep"', fixed = TRUE)
  expect_match(s, 'data-text="2. Change"', fixed = TRUE)
  expect_match(s, '<div class="kit-chat-summary-ask">Which?</div>', fixed = TRUE)
  expect_match(s, "\u5efa\u8b70\uff1a</strong>\\s+Change", perl = TRUE)
  old <- html(kit_chat_summary("pass", options = "Keep", latest = FALSE))
  expect_match(old, '<div class="kit-chat-option-old">1. Keep</div>', fixed = TRUE)
  expect_false(grepl("<button", old, fixed = TRUE))
  fill <- html(kit_chat_summary("done", options = "A", send = FALSE, labels = c(done = "Done")))
  expect_match(fill, 'data-kit-chat-go="0"', fixed = TRUE)
  expect_match(fill, ">Done<", fixed = TRUE)
  expect_false(grepl("kit-chat-summary-ask", html(kit_chat_summary()), fixed = TRUE))
  expect_error(kit_chat_summary("maybe"))
})

test_that("kit_meter() colours by level and copes with NA", {
  expect_match(html(kit_meter("ctx", 30)), 'class="kit-meter-bar" role="meter"', fixed = TRUE)
  expect_match(html(kit_meter("ctx", 50)), "kit-meter-bar kit-meter-mid", fixed = TRUE)
  hi <- html(kit_meter("ctx", 123.4, note = "resets"))
  expect_match(hi, "kit-meter-bar kit-meter-high", fixed = TRUE)
  expect_match(hi, "width:100%", fixed = TRUE)
  expect_match(hi, 'aria-valuenow="100"', fixed = TRUE)
  expect_match(hi, '<span class="kit-hint">resets</span>', fixed = TRUE)
  expect_match(html(kit_meter("ctx", -5)), "width:0%", fixed = TRUE)
  na <- html(kit_meter("ctx", NA, note = "later"))
  expect_false(grepl("kit-meter-bar", na, fixed = TRUE))
  expect_match(na, "later", fixed = TRUE)
  expect_error(kit_meter("ctx", "50"), "number")
  expect_error(kit_meter("ctx", c(1, 2)), "one number")
})

test_that("kit_safe_markdown() keeps raw HTML as text and only web and mail links", {
  skip_if_not_installed("commonmark")
  h <- as.character(kit_safe_markdown("<script>alert(1)</script> and <b>bold</b>"))
  expect_false(grepl("<script", h, fixed = TRUE))
  expect_match(h, "&lt;script&gt;", fixed = TRUE)
  expect_false(grepl("<b>", h, fixed = TRUE))
  links <- as.character(kit_safe_markdown(paste(
    "[a](javascript:alert(1)) [b](https://example.org) [c](mailto:x@example.org)",
    "[d](file:///etc/passwd) ![i](javascript:x) [e](#top)")))
  expect_match(links, '<a target="_blank" rel="noopener noreferrer" href="#">a</a>', fixed = TRUE)
  expect_match(links, 'href="https://example.org"', fixed = TRUE)
  expect_match(links, 'href="mailto:x@example.org"', fixed = TRUE)
  expect_false(grepl("javascript:", links, fixed = TRUE))
  expect_false(grepl("file:", links, fixed = TRUE))
  expect_match(links, 'href="#top"', fixed = TRUE)
  # code keeps its "<" as code
  code <- as.character(kit_safe_markdown("`a < b` and\n```\nx <- 1\n```"))
  expect_match(code, "<code>a &lt; b</code>", fixed = TRUE)
  expect_match(code, "x &lt;- 1", fixed = TRUE)
  expect_false(grepl("&amp;lt;", code, fixed = TRUE))
})

test_that("kit_safe_markdown() wraps tables and keeps formulas for MathJax", {
  skip_if_not_installed("commonmark")
  tab <- as.character(kit_safe_markdown("| a | b |\n|---|---|\n| 1 | 2 |"))
  expect_match(tab, '<div class="kit-md-table"><table>', fixed = TRUE)
  expect_match(tab, "</table></div>", fixed = TRUE)
  m <- as.character(kit_safe_markdown("Mean $x_1 + x_2$ and cost $5 or $6.\n\n$$a_{ij} < b$$"))
  expect_match(m, '<span class="kit-math">\\(x_1 + x_2\\)</span>', fixed = TRUE)
  expect_match(m, "$5 or $6", fixed = TRUE)
  expect_match(m, '<span class="kit-math kit-math-d">\\[a_{ij} &lt; b\\]</span>', fixed = TRUE)
  expect_false(grepl("<p><span class=\"kit-math kit-math-d\">", m, fixed = TRUE))
  # math inside code is left alone
  mc <- as.character(kit_safe_markdown("`$x_1$`"))
  expect_match(mc, "<code>$x_1$</code>", fixed = TRUE)
  expect_false(grepl("kit-math", mc, fixed = TRUE))
  expect_match(as.character(kit_safe_markdown(c("a", "b"))), "a\nb", fixed = TRUE)
})

test_that("kit.js runs the chat panel and the CSS has its rules", {
  js <- paste(readLines(system.file("www", "kit.js", package = "kitDesign"), warn = FALSE, encoding = "UTF-8"),
              collapse = "\n")
  for (s in c("data-kit-chat-toggle", "data-kit-chat-close", "data-kit-chat-wide", "data-kit-chat-send",
              "data-kit-chat-fill", "data-kit-chat-go", "data-kit-chat-text", "'_submit'", "'_open'",
              "addCustomMessageHandler('kit-chat', chatMessage)", "kitChat:", "typesetPromise",
              "'.kit-chat-scroll'", "e.ctrlKey || e.metaKey")) {
    expect_match(js, s, fixed = TRUE)
  }
  css <- paste(readLines(system.file("www", "kit-design.css", package = "kitDesign"), warn = FALSE,
                         encoding = "UTF-8"), collapse = "\n")
  for (s in c(".kit-chat-panel.kit-chat-is-open", "body.kit-chat-open", ".kit-chat-summary-wait",
              ".kit-meter-bar.kit-meter-high", ".kit-md-table")) {
    expect_match(css, s, fixed = TRUE)
  }
})

test_that("the chat demo app is installed and builds its page", {
  dir <- system.file("examples", "chat", package = "kitDesign")
  expect_true(nzchar(dir))
  expect_true(file.exists(file.path(dir, "app.R")))
  app <- shiny::shinyAppDir(dir)
  expect_s3_class(app, "shiny.appobj")
})
