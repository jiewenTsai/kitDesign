# The chat side panel: its frame, the input box, the blocks a conversation is
# drawn with, and Markdown made safe for text that comes from a model.
# Only the look and the browser side are here. How an app talks to a model
# (a command-line program, an API) stays in the app.

kit_chat_check_id <- function(id) {
  if (!is.character(id) || length(id) != 1L || is.na(id) || !grepl("^[A-Za-z][A-Za-z0-9_-]*$", id)) {
    stop("`id` must be one name: a letter, then letters, digits, `_` or `-`.", call. = FALSE)
  }
  id
}

kit_chat_drop_empty <- function(x) {
  Filter(function(v) !is.null(v) && !(is.character(v) && (length(v) == 0L || all(!nzchar(v)))), x)
}

#' Chat side panel
#'
#' A side panel for talking to a model while the rest of the page stays in view. A round button
#' at the bottom corner opens it; the panel has a title bar (title, a short line such as the
#' project, a button that makes it wider and one that closes it), an optional line of facts
#' (`meta`: model, how full the context is), the conversation, which scrolls, and the input box.
#' On wide screens the page moves aside instead of being covered.
#'
#' `kit.js` (added by [kit_page()] and [use_kit()]) runs it:
#' - the browser remembers whether the panel was open and wide, per `id`;
#' - `input$<id>_open` is `TRUE` or `FALSE`, so the server can skip work while the panel is
#'   closed; outputs inside a closed panel are hidden, and Shiny does not draw them;
#' - `input$<id>_submit` is `list(text = , n = )` each time the user sends (the send button, or
#'   Ctrl or Cmd + Enter); clear the box with [kit_chat_clear()] once the message is taken;
#' - the conversation follows new text to the end, unless the user has scrolled up to read;
#' - formulas from [kit_safe_markdown()] are typeset when the app loads MathJax
#'   (for example with [shiny::withMathJax()]).
#'
#' Put one panel on a page. Fill the conversation with outputs (`shiny::uiOutput()`) that draw
#' [kit_chat_turn()]s. What is sent, and what comes back, is up to the app.
#'
#' @param id The panel's name; inputs and the element ids start with it. Inside a module, pass
#'   `ns("chat")`.
#' @param ... The conversation: usually `shiny::uiOutput()`s.
#' @param title The title, also the label of the round button.
#' @param sub A short line next to the title (for example the project); text or an output.
#' @param meta Facts under the title bar (model, [kit_meter()]s); `NULL` for none.
#' @param input The input box: [kit_chat_input()].
#' @param fab_state Something to show on the round button after the title, such as
#'   `shiny::uiOutput("chat_state", inline = TRUE)` saying "working..." or "answered".
#' @param side `"left"` (default) or `"right"`.
#' @return A [htmltools::tagList()]: the round button and the panel.
#' @seealso [kit_chat_input()], [kit_chat_turn()], [kit_chat_clear()], [kit_chat_demo()]
#' @examples
#' kit_chat_panel("chat", shiny::uiOutput("chat_log"), title = "Chat")
#' if (interactive()) kit_chat_demo()
#' @export
kit_chat_panel <- function(id = "chat", ..., title = "\u5c0d\u8a71", sub = NULL, meta = NULL,
                           input = kit_chat_input(id), fab_state = NULL,
                           side = c("left", "right")) {
  kit_chat_check_id(id)
  side <- match.arg(side)
  if (!is.character(title) || length(title) != 1L) stop("`title` must be one string.", call. = FALSE)
  panel_id <- paste0(id, "_panel")
  htmltools::tagList(
    shiny::tags$button(
      type = "button", id = paste0(id, "_fab"),
      class = paste0("kit-chat-fab kit-chat-", side),
      `data-kit-chat-toggle` = id, `aria-controls` = panel_id, `aria-expanded` = "false",
      shiny::tags$span(class = "kit-chat-fab-label", title), fab_state
    ),
    shiny::tags$div(
      id = panel_id, class = paste0("kit-chat-panel kit-chat-", side),
      `data-kit-chat` = id, `data-side` = side, role = "complementary", `aria-label` = title,
      shiny::tags$div(
        class = "kit-chat-top",
        shiny::tags$strong(title),
        shiny::tags$span(class = "kit-chat-sub", sub),
        shiny::tags$button(type = "button", class = "btn btn-sm kit-chat-iconbtn",
                           `data-kit-chat-wide` = id, title = "\u52a0\u5bec\u6216\u7e2e\u7a84",
                           `aria-label` = "\u52a0\u5bec\u6216\u7e2e\u7a84", "\u2194"),
        shiny::tags$button(type = "button", class = "btn btn-sm kit-chat-iconbtn",
                           `data-kit-chat-close` = id, title = "\u6536\u8d77\u4f86",
                           `aria-label` = "\u6536\u8d77\u4f86", "\u2715")
      ),
      if (!is.null(meta)) shiny::tags$div(class = "kit-chat-meta", meta),
      shiny::tags$div(id = paste0(id, "_scroll"), class = "kit-chat-scroll", ...),
      input
    )
  )
}

#' Chat input box
#'
#' The box at the bottom of [kit_chat_panel()]: a text area and a row of buttons. The send
#' button and Ctrl or Cmd + Enter set `input$<id>_submit` to `list(text = , n = )`; an empty
#' message is not sent. The text stays in the box until the server calls [kit_chat_clear()],
#' so a message the app refuses (for example while a reply is still coming) is not lost.
#'
#' @param id The panel's name, as in [kit_chat_panel()].
#' @param ... More buttons or small text after the send button (for example
#'   `kit_button("chat_stop", "Stop")`); small text (`kit-hint`) goes to the right end.
#' @param placeholder The hint inside the empty box.
#' @param send_label The send button's label.
#' @param rows Lines of text the box shows.
#' @return `<div class="kit-chat-input">`.
#' @seealso [kit_chat_panel()], [kit_chat_clear()]
#' @examples
#' kit_chat_input("chat", kit_button("chat_stop", "Stop"))
#' @export
kit_chat_input <- function(id = "chat", ...,
                           placeholder = "\u8f38\u5165\u8a0a\u606f\u2026\uff08Ctrl \u6216 \u2318 + Enter \u9001\u51fa\uff09",
                           send_label = "\u9001\u51fa", rows = 3L) {
  kit_chat_check_id(id)
  shiny::tags$div(
    class = "kit-chat-input",
    shiny::tags$textarea(id = paste0(id, "_text"), class = "form-control kit-chat-text",
                         rows = as.character(as.integer(rows)), placeholder = placeholder,
                         `data-kit-chat-text` = id, `aria-label` = placeholder),
    shiny::tags$div(
      class = "kit-chat-buttons",
      shiny::tags$button(type = "button", id = paste0(id, "_send"), class = "btn btn-primary btn-sm",
                         `data-kit-chat-send` = id, send_label),
      ...
    )
  )
}

#' Clear or open the chat panel from the server
#'
#' `kit_chat_clear()` empties the input box once the app has taken the message.
#' `kit_chat_open()` opens or closes the panel (for example to show an answer that came while
#' it was closed).
#'
#' @param id The panel's name, as in [kit_chat_panel()]. Inside a module, the name without the
#'   namespace: the session adds it.
#' @param open `TRUE` opens, `FALSE` closes.
#' @param session The Shiny session.
#' @return `NULL`, invisibly.
#' @seealso [kit_chat_panel()]
#' @examples
#' if (interactive()) {
#'   server <- function(input, output, session) {
#'     shiny::observeEvent(input$chat_submit, {
#'       # ... hand input$chat_submit$text to the model ...
#'       kit_chat_clear("chat")
#'     })
#'   }
#' }
#' @export
kit_chat_clear <- function(id = "chat", session = shiny::getDefaultReactiveDomain()) {
  kit_chat_message(id, list(clear = TRUE), session)
}

#' @rdname kit_chat_clear
#' @export
kit_chat_open <- function(id = "chat", open = TRUE, session = shiny::getDefaultReactiveDomain()) {
  kit_chat_message(id, list(open = isTRUE(open)), session)
}

kit_chat_message <- function(id, msg, session) {
  kit_chat_check_id(id)
  if (is.null(session)) stop("Call this inside a Shiny server function.", call. = FALSE)
  full <- if (is.function(session$ns)) session$ns(id) else id
  session$sendCustomMessage("kit-chat", c(list(id = full), msg))
  invisible(NULL)
}

#' Blocks of a conversation
#'
#' The pieces [kit_chat_panel()] shows, one turn at a time:
#' - `kit_chat_turn()` holds one turn: the user's message, then what came back;
#' - `kit_chat_user()`: the user's message, as typed (line breaks kept, no Markdown), with the
#'   time it was sent;
#' - `kit_chat_reply()`: the model's answer, as [kit_safe_markdown()];
#' - `kit_chat_tools()`: what the model did between its messages (one short line each, such as
#'   "read plan.md"), in small monospace;
#' - `kit_chat_note()`: a line about the conversation itself (it was compacted, a new one
#'   started);
#' - `kit_chat_wait()`: "working..." while the answer is still coming;
#' - `kit_chat_status()`: the line under a finished turn (done, 12 s, the cost), parts joined
#'   with a middle dot;
#' - `kit_chat_alert()`: something under a turn that needs the user: an action that was refused,
#'   a long job waiting to start. Buttons go inside.
#'
#' @param ... For `kit_chat_turn()`: the blocks. For `kit_chat_note()` and `kit_chat_alert()`:
#'   the content. For `kit_chat_status()`: the parts of the line; `NULL` and empty parts are left
#'   out.
#' @param running `TRUE` while the answer is still coming.
#' @param text The message (`kit_chat_user()`), the Markdown (`kit_chat_reply()`), or the
#'   waiting line (`kit_chat_wait()`).
#' @param when When it was sent (text), or `NULL`.
#' @param markdown `FALSE` shows the reply as plain text.
#' @param lines Character vector, one line per action; nothing is drawn when it is empty.
#' @param state The kind of status: `"done"`, `"running"`, `"error"` or `"stopped"`; an error is
#'   shown in red.
#' @param title A bold first line, or `NULL`.
#' @param warn `TRUE` (default): yellow, needs the user; `FALSE`: sky blue, for information.
#' @param class An extra class.
#' @return An HTML tag (`kit_chat_tools()` gives `NULL` when `lines` is empty).
#' @seealso [kit_chat_panel()], [kit_chat_summary()], [kit_meter()]
#' @examples
#' kit_chat_turn(
#'   kit_chat_user("Run the gates", when = "2026-12-05 10:02"),
#'   kit_chat_tools(c("read plan.md", "ran Rscript gates.R")),
#'   kit_chat_reply("Gate 2 **failed**: the straw man is too weak."),
#'   kit_chat_status("done", "41 s", "US$0.12"),
#'   kit_chat_alert("Refused", shiny::tags$code("rm -rf out/"), kit_button("allow", "Allow once"))
#' )
#' @name kit_chat_blocks
NULL

#' @rdname kit_chat_blocks
#' @export
kit_chat_turn <- function(..., running = FALSE, class = NULL) {
  shiny::tags$div(
    class = paste(c("kit-chat-turn", if (isTRUE(running)) "kit-chat-turn-running", class), collapse = " "),
    ...
  )
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_user <- function(text, when = NULL) {
  shiny::tags$div(
    class = "kit-chat-user",
    if (!is.null(when) && nzchar(when)) shiny::tags$span(class = "kit-chat-when", when),
    shiny::tags$div(class = "kit-chat-user-text", paste(text, collapse = "\n"))
  )
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_reply <- function(text, markdown = TRUE) {
  shiny::tags$div(
    class = "kit-chat-reply",
    if (isTRUE(markdown)) kit_safe_markdown(text)
    else shiny::tags$div(class = "kit-md-plain", paste(text, collapse = "\n"))
  )
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_tools <- function(lines) {
  lines <- as.character(unlist(lines))
  lines <- lines[!is.na(lines) & nzchar(lines)]
  if (!length(lines)) return(NULL)
  shiny::tags$div(class = "kit-chat-tools", lapply(lines, shiny::tags$div))
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_note <- function(...) {
  shiny::tags$div(class = "kit-chat-note", ...)
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_wait <- function(text = "\u6b63\u5728\u505a\u2026") {
  shiny::tags$div(class = "kit-chat-wait", role = "status", text)
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_status <- function(..., state = "done") {
  if (!is.character(state) || length(state) != 1L || !grepl("^[a-z]+$", state)) {
    stop("`state` must be one lower-case word, such as \"done\" or \"error\".", call. = FALSE)
  }
  parts <- kit_chat_drop_empty(list(...))
  parts <- unlist(lapply(parts, as.character))
  shiny::tags$div(class = paste0("kit-chat-status kit-chat-st-", state),
                  paste(parts, collapse = " \u00b7 "))
}

#' @rdname kit_chat_blocks
#' @export
kit_chat_alert <- function(title = NULL, ..., warn = TRUE) {
  shiny::tags$div(
    class = paste(c("kit-chat-alert", if (!isTRUE(warn)) "kit-chat-alert-info"), collapse = " "),
    if (!is.null(title)) shiny::tags$strong(class = "kit-chat-alert-title", title),
    ...
  )
}

#' Summary card at the end of a turn
#'
#' A card under a finished turn that says at a glance what came out and what the user must
#' decide: a status chip, one line of result, the question, the choices, and a recommendation.
#' On the latest turn each choice is a button: pressing it puts its text in the input box and
#' (with `send = TRUE`) sends it, so the user can answer with one click. On older turns the
#' choices are plain text, since answering them would be out of date.
#'
#' Where the fields come from is up to the app: for example, ask the model to end each reply
#' with a short block of `status:`, `result:`, `ask:`, `option:` and `suggest:` lines, and read
#' them from the reply.
#'
#' @param status `"done"`, `"pass"`, `"fail"` or `"wait"` (the user must decide). `"wait"` is
#'   drawn the strongest.
#' @param result One line on what came out, or `NULL`.
#' @param ask The one question for the user, or `NULL`.
#' @param options Character vector of choices (numbered when drawn), or `NULL`.
#' @param suggest A recommendation and why, in one line, or `NULL`.
#' @param id The panel's name, as in [kit_chat_panel()]: the choice buttons fill its input box.
#' @param latest `TRUE` on the latest turn: choices are buttons.
#' @param send `TRUE` (default): a choice button also sends; `FALSE`: it only fills the box.
#' @param labels Words for the four status chips, named `done`, `pass`, `fail`, `wait`.
#' @return `<div class="kit-chat-summary kit-chat-summary-<status>">`.
#' @seealso [kit_chat_panel()], [kit_chat_blocks]
#' @examples
#' kit_chat_summary("wait", result = "Gate 2 failed", ask = "Which straw man?",
#'                  options = c("Keep the old one", "Use the stronger one"),
#'                  suggest = "The stronger one: reviewers will ask for it.")
#' @export
kit_chat_summary <- function(status = c("done", "pass", "fail", "wait"), result = NULL, ask = NULL,
                             options = NULL, suggest = NULL, id = "chat", latest = TRUE,
                             send = TRUE,
                             labels = c(done = "\u5b8c\u6210", pass = "\u901a\u904e",
                                        fail = "\u6c92\u904e", wait = "\u7b49\u4f60\u6c7a\u5b9a")) {
  status <- match.arg(status)
  kit_chat_check_id(id)
  opts <- as.character(unlist(options))
  opts <- opts[!is.na(opts) & nzchar(opts)]
  txt <- if (length(opts)) paste0(seq_along(opts), ". ", opts) else character(0)
  chip <- if (!is.null(labels[[status]])) labels[[status]] else status
  shiny::tags$div(
    class = paste0("kit-chat-summary kit-chat-summary-", status),
    shiny::tags$div(
      class = "kit-chat-summary-head",
      shiny::tags$span(class = "kit-chat-chip", chip),
      if (length(result) && nzchar(result[1])) shiny::tags$span(class = "kit-chat-summary-result", result)
    ),
    if (length(ask) && nzchar(ask[1])) shiny::tags$div(class = "kit-chat-summary-ask", ask),
    if (length(txt)) shiny::tags$div(
      class = "kit-chat-summary-options",
      lapply(txt, function(t) {
        if (isTRUE(latest)) {
          shiny::tags$button(type = "button", class = "btn btn-sm kit-chat-option",
                             `data-kit-chat-fill` = id, `data-kit-chat-go` = if (isTRUE(send)) "1" else "0",
                             `data-text` = t, t)
        } else {
          shiny::tags$div(class = "kit-chat-option-old", t)
        }
      })
    ),
    if (length(suggest) && nzchar(suggest[1])) shiny::tags$div(
      class = "kit-chat-summary-suggest",
      shiny::tags$strong("\u5efa\u8b70\uff1a"), suggest
    )
  )
}

#' Meter
#'
#' A short bar for how full something is: the context window, a usage limit, a quota. Green
#' below half, yellow from 50%, red from 80%. With `pct = NA` only the label and the note are
#' shown (for example "known after the first message").
#'
#' @param label What is measured.
#' @param pct Percent, 0 to 100 (rounded and kept in range), or `NA`.
#' @param note Small text after the bar (when it resets), or `NULL`.
#' @return `<div class="kit-meter">`.
#' @seealso [kit_chat_panel()]
#' @examples
#' kit_meter("Context 92k / 200k", 46)
#' kit_meter("This week", 85, note = "resets 12/08 09:00")
#' kit_meter("Context", NA, note = "known after the first message")
#' @export
kit_meter <- function(label, pct, note = NULL) {
  if (!is.numeric(pct) && !(length(pct) == 1L && is.na(pct))) stop("`pct` must be a number or NA.", call. = FALSE)
  if (length(pct) != 1L) stop("`pct` must be one number.", call. = FALSE)
  note_tag <- if (!is.null(note) && nzchar(note)) shiny::tags$span(class = "kit-hint", note)
  if (is.na(pct)) return(shiny::tags$div(class = "kit-meter", shiny::tags$span(label), note_tag))
  p <- as.integer(round(min(100, max(0, pct))))
  level <- if (p >= 80L) "kit-meter-high" else if (p >= 50L) "kit-meter-mid"
  shiny::tags$div(
    class = "kit-meter",
    shiny::tags$span(label),
    shiny::tags$div(class = paste(c("kit-meter-bar", level), collapse = " "),
                    role = "meter", `aria-valuemin` = "0", `aria-valuemax` = "100",
                    `aria-valuenow` = as.character(p), `aria-label` = label,
                    shiny::tags$span(style = sprintf("width:%d%%", p))),
    shiny::tags$span(class = "kit-meter-pct", sprintf("%d%%", p)),
    note_tag
  )
}

#' Markdown made safe for text from a model
#'
#' Turns Markdown into HTML for showing text the app did not write (a model's answer, a file):
#' - raw HTML in the text is shown as text, never run;
#' - only web (`http`, `https`) and mail links stay links, and they open in a new tab; other
#'   links (`javascript:`, local files) go nowhere;
#' - a wide table scrolls sideways in its own box;
#' - formulas (`$...$` and `$$...$$`, and the backslash forms with round or square brackets) are
#'   kept as written, outside code, and
#'   wrapped for MathJax; they are typeset when the app loads MathJax.
#'
#' Needs the commonmark package (in Suggests). Without it the text is shown as it is, with line
#' breaks kept.
#'
#' @param text Markdown (a character vector is joined with line breaks).
#' @return HTML ([htmltools::HTML()]), or `<div class="kit-md-plain">` without commonmark.
#' @seealso [kit_chat_reply()]
#' @examples
#' kit_safe_markdown("**Done.** See <https://example.org>; $\\alpha = .05$.")
#' kit_safe_markdown("<script>alert(1)</script> stays text")
#' @export
kit_safe_markdown <- function(text) {
  text <- paste(as.character(unlist(text)), collapse = "\n")
  if (!requireNamespace("commonmark", quietly = TRUE)) {
    return(shiny::tags$div(class = "kit-md-plain", text))
  }
  # A conversation is drawn again as a whole when a turn ends: the same texts come back each time,
  # so the last few hundred are kept.
  hit <- match(text, kit_md_cache$keys)
  if (!is.na(hit)) return(kit_md_cache$values[[hit]])
  out <- kit_safe_markdown_render(text)
  if (length(kit_md_cache$keys) >= 300L) {
    kit_md_cache$keys <- kit_md_cache$keys[-(1:100)]
    kit_md_cache$values <- kit_md_cache$values[-(1:100)]
  }
  kit_md_cache$keys <- c(kit_md_cache$keys, text)
  kit_md_cache$values <- c(kit_md_cache$values, list(out))
  out
}

kit_md_cache <- new.env(parent = emptyenv())
kit_md_cache$keys <- character(0)
kit_md_cache$values <- list()

kit_safe_markdown_render <- function(text) {
  pm <- kit_math_protect(text)
  lines <- strsplit(pm$text, "\n", fixed = TRUE)[[1]]
  fence <- FALSE
  for (i in seq_along(lines)) {
    if (grepl("^\\s*(```|~~~)", lines[i])) { fence <- !fence; next }
    if (fence) next
    # escape "<" outside inline code; inside code, Markdown escapes it itself
    m <- gregexpr("`+[^`]*`+", lines[i])
    code <- regmatches(lines[i], m)[[1]]
    rest <- gsub("<", "&lt;", regmatches(lines[i], m, invert = TRUE)[[1]], fixed = TRUE)
    out <- rest[1]
    for (k in seq_along(code)) out <- paste0(out, code[k], rest[k + 1])
    lines[i] <- out
  }
  html <- commonmark::markdown_html(paste(lines, collapse = "\n"), extensions = TRUE)
  html <- gsub('(href|src)="(?!https?://|mailto:|#)[^"]*"', '\\1="#"', html, perl = TRUE, ignore.case = TRUE)
  html <- gsub("<a href=", '<a target="_blank" rel="noopener noreferrer" href=', html, fixed = TRUE)
  html <- gsub("<table>", '<div class="kit-md-table"><table>', html, fixed = TRUE)
  html <- gsub("</table>", "</table></div>", html, fixed = TRUE)
  htmltools::HTML(kit_math_restore(html, pm$math))
}

# LaTeX in Markdown: taken out before the Markdown is rendered (so _ and \ stay
# as written) and put back as \( \) or \[ \] spans for MathJax. Code blocks
# and inline code are left alone.
kit_math_protect <- function(text) {
  math <- list()
  put <- function(tex, display) {
    math[[length(math) + 1L]] <<- list(tex = tex, display = display)
    paste0("KITMATH", length(math), "X")
  }
  sub_all <- function(x, re, display) {
    m <- gregexpr(re, x, perl = TRUE)
    hits <- regmatches(x, m)[[1]]
    if (!length(hits)) return(x)
    parts <- regmatches(x, m, invert = TRUE)[[1]]
    tex <- vapply(hits, function(h) sub(re, "\\1", h, perl = TRUE), "", USE.NAMES = FALSE)
    out <- parts[1]
    for (k in seq_along(hits)) out <- paste0(out, put(tex[k], display), parts[k + 1])
    out
  }
  one <- function(x) {
    codes <- character()
    m <- gregexpr("`+[^`]*`+", x)
    cs <- regmatches(x, m)[[1]]
    if (length(cs)) {
      parts <- regmatches(x, m, invert = TRUE)[[1]]
      x <- parts[1]
      for (k in seq_along(cs)) { codes[k] <- cs[k]; x <- paste0(x, "KITCODE", k, "X", parts[k + 1]) }
    }
    x <- sub_all(x, "(?s)\\$\\$(.+?)\\$\\$", TRUE)
    x <- sub_all(x, "(?s)\\\\\\[(.+?)\\\\\\]", TRUE)
    x <- sub_all(x, "(?s)\\\\\\((.+?)\\\\\\)", FALSE)
    x <- sub_all(x, "(?<![\\\\$\\w])\\$(?=[^\\s$])([^$\\n]*?[^\\s$\\\\])\\$(?![\\w$])", FALSE)
    for (k in rev(seq_along(codes))) x <- sub(paste0("KITCODE", k, "X"), codes[k], x, fixed = TRUE)
    x
  }
  lines <- strsplit(text, "\n", fixed = TRUE)[[1]]
  if (!length(lines)) return(list(text = text, math = math))
  fence <- grepl("^\\s*(```|~~~)", lines)
  inside <- (cumsum(fence) %% 2 == 1) | fence
  # runs of lines outside code fences are worked on together ($$ may span lines)
  run <- cumsum(c(TRUE, diff(inside) != 0))
  out <- vapply(split(seq_along(lines), run), function(ix) {
    chunk <- paste(lines[ix], collapse = "\n")
    if (inside[ix[1]]) chunk else one(chunk)
  }, "")
  list(text = paste(out, collapse = "\n"), math = math)
}

kit_math_restore <- function(html, math) {
  for (k in rev(seq_along(math))) {
    m <- math[[k]]
    tex <- htmltools::htmlEscape(trimws(m$tex))
    rep <- if (m$display) paste0('<span class="kit-math kit-math-d">\\[', tex, "\\]</span>")
           else paste0('<span class="kit-math">\\(', tex, "\\)</span>")
    html <- gsub(paste0("KITMATH", k, "X"), rep, html, fixed = TRUE)
  }
  # a display formula alone in its paragraph does not need the paragraph
  gsub('<p>(<span class="kit-math kit-math-d">.*?</span>)</p>', "\\1", html, perl = TRUE)
}

#' Chat panel demo app
#'
#' A small app with [kit_chat_panel()] that answers by echoing, so the panel can be tried
#' without a model: send a message, see a turn with tool lines, a reply in Markdown with a
#' formula and a table, a status line and a summary card whose choices answer with one click.
#' The source is in `system.file("examples/chat", package = "kitDesign")`.
#'
#' @param ... Arguments passed to [shiny::runApp()].
#' @return The result of [shiny::runApp()] (when the app closes).
#' @seealso [kit_chat_panel()], [kit_gallery()]
#' @examples
#' if (interactive()) kit_chat_demo()
#' @export
kit_chat_demo <- function(...) {
  dir <- system.file("examples", "chat", package = "kitDesign")
  if (!nzchar(dir)) stop("Could not find the chat demo app. Try re-installing kitDesign.", call. = FALSE)
  shiny::runApp(dir, ...)
}
