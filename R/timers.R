# Server-side helpers that keep a Shiny app quiet when nothing changes:
# a reactive value that only moves when its value does, a periodic job on
# Shiny's own timer, and slower timers while the browser tab is hidden.

#' A reactive value that changes only when its value does
#'
#' Follows `r()`, but only passes a new value on when it differs ([identical()]) from the last one.
#' Outputs that read it are not drawn again when a timer re-reads a state that has not changed.
#'
#' This matters for `renderUI()`: each redraw makes the browser send the visibility of every output
#' on the page back to the server (the `.clientdata_output_*_hidden` inputs), and those messages
#' wake every reactive that depends on them. A state polled every few seconds and passed straight
#' to `renderUI()` keeps the app busy even when nothing happens.
#'
#' When `r()` stops with [shiny::req()] or [shiny::validate()], the last value is kept.
#'
#' @param r A reactive expression (or any function that reads reactive values).
#' @param initial The value before `r()` has given one.
#' @return A function with no arguments that returns the kept value; call it in reactive code like
#'   a reactive expression.
#' @seealso [kit_every()], [kit_tick_ms()]
#' @examples
#' if (interactive()) {
#'   server <- function(input, output, session) {
#'     now <- shiny::reactive({
#'       shiny::invalidateLater(2000)
#'       list.files(tempdir())
#'     })
#'     files <- kit_keep_if_changed(now)
#'     output$files <- shiny::renderUI(shiny::tags$ul(lapply(files(), shiny::tags$li)))
#'   }
#' }
#' @export
kit_keep_if_changed <- function(r, initial = NULL) {
  if (!is.function(r)) stop("`r` must be a reactive expression or a function.", call. = FALSE)
  v <- shiny::reactiveVal(initial)
  shiny::observe({
    x <- r()
    if (!identical(x, shiny::isolate(v()))) v(x)
  })
  function() v()
}

#' Run a job every few milliseconds on Shiny's own timer
#'
#' Calls `fn()` now and then again every `ms` milliseconds, with [shiny::observe()] and
#' [shiny::invalidateLater()]. Use it for background checks (finished jobs, new files, a queue).
#'
#' Do not use `later::later()` for this. While a `later` callback is pending, Shiny's main loop
#' reads its delay (given in seconds) as milliseconds and wakes every few milliseconds instead of
#' sleeping: the app then uses a large part of a CPU core for as long as it runs.
#'
#' With `session = NULL` the job belongs to the app, not to a browser tab: it runs while the app
#' runs, with or without an open page. Start it once (for example at the top of the server
#' function, guarded by a flag, or in `onStart`); every call starts another job. Inside a session
#' (the default inside a server function) the job stops when the session ends.
#'
#' `fn()` runs isolated: reactive values it reads do not make it run again. An error in `fn()` is
#' passed to `on_error` and the job keeps running; an uncaught error in an app-wide observer would
#' stop the app.
#'
#' @param ms Milliseconds between runs: a number, or a function returning one (read before each
#'   run, so the pace can change; see [kit_tick_ms()]).
#' @param fn A function with no arguments.
#' @param session The session the job belongs to; `NULL` for the whole app.
#' @param on_error A function called with the condition when `fn()` fails. The default gives a
#'   warning and keeps going.
#' @return The observer (see [shiny::observe()]), invisibly; call `$destroy()` on it to stop the
#'   job.
#' @seealso [kit_tick_ms()], [kit_keep_if_changed()]
#' @examples
#' if (interactive()) {
#'   # app-wide: checks a folder every 10 seconds while the app runs
#'   job <- kit_every(10000, function() message(length(list.files(tempdir()))), session = NULL)
#'   job$destroy()
#' }
#' @export
kit_every <- function(ms, fn, session = shiny::getDefaultReactiveDomain(),
                      on_error = function(e) warning(conditionMessage(e), call. = FALSE)) {
  if (!is.function(fn)) stop("`fn` must be a function.", call. = FALSE)
  if (!is.function(ms) && !(is.numeric(ms) && length(ms) == 1L && !is.na(ms) && ms > 0)) {
    stop("`ms` must be a positive number or a function returning one.", call. = FALSE)
  }
  force(session)
  force(on_error)
  obs <- shiny::observe({
    wait <- if (is.function(ms)) ms() else ms
    shiny::invalidateLater(wait, session = session)
    shiny::isolate(tryCatch(fn(), error = function(e) on_error(e)))
  }, domain = session)
  invisible(obs)
}

#' Wait longer while the browser tab is hidden
#'
#' `kit.js` (added by [kit_page()] and [use_kit()]) sets the input `kit_visible` to `TRUE` or
#' `FALSE` when the page connects and whenever the tab is shown or hidden. `kit_tick_ms()` returns
#' `ms` while the tab is in front and at least `hidden_ms` while it is hidden, so polling timers
#' slow down in tabs nobody looks at. Coming back to the tab sends `kit_visible` again, which
#' re-runs the reactive that called `kit_tick_ms()` at once.
#'
#' It reads the input from the top-level session, so it works inside modules too. Before the page
#' has said anything, and outside a session, it returns `ms`.
#'
#' @param ms Milliseconds while the tab is visible.
#' @param hidden_ms Milliseconds (at least) while the tab is hidden.
#' @param session The Shiny session.
#' @return A number of milliseconds, for [shiny::invalidateLater()] or [kit_every()].
#' @seealso [kit_every()], [kit_keep_if_changed()]
#' @examples
#' kit_tick_ms(2000)  # outside a session: 2000
#' if (interactive()) {
#'   server <- function(input, output, session) {
#'     state <- shiny::reactive({
#'       shiny::invalidateLater(kit_tick_ms(2000))
#'       Sys.time()
#'     })
#'   }
#' }
#' @export
kit_tick_ms <- function(ms, hidden_ms = 30000, session = shiny::getDefaultReactiveDomain()) {
  if (is.null(session)) return(ms)
  root <- if (is.function(session$rootScope)) session$rootScope() else session
  if (isFALSE(root$input[["kit_visible"]])) max(ms, hidden_ms) else ms
}
