# A callout that reports a problem and carries the button that fixes it

#' Notice with an action
#'
#' A callout for something the app found that the user can fix in one step: a bold title (what
#' was found, with a count), the details, the button that fixes it, and a line of small text on
#' what the button will do. Unlike [kit_callout()], whose buttons go outside the box, here the
#' button belongs to the notice: it fixes what the notice reports, and the notice goes away once
#' the problem is gone.
#'
#' Leave `action` out (`NULL`) while the fix is already running, so it cannot be pressed twice.
#'
#' @param title What was found, with a count where there is one.
#' @param ... Details: text, a list, small hints.
#' @param action The button that fixes it (for example [kit_button()]); `NULL` shows none.
#' @param note A line of small text under the button: what will happen when it is pressed.
#' @param warn `TRUE` (default): yellow caution; `FALSE`: sky-blue info.
#' @param class An extra class.
#' @return `<div class="kit-callout kit-notice">` (plus `kit-callout-warn` for caution).
#' @seealso [kit_callout()]
#' @examples
#' kit_notice("This project needs tidying (2 places)",
#'   shiny::tags$ul(shiny::tags$li("plan.md is too long (420 lines)")),
#'   action = kit_button("tidy", "Tidy"),
#'   note = "Lists the moves first; moves only when you agree.")
#' @export
kit_notice <- function(title, ..., action = NULL, note = NULL, warn = TRUE, class = NULL) {
  kit_callout(
    warn = warn,
    class = paste(c("kit-notice", class), collapse = " "),
    shiny::tags$strong(class = "kit-notice-title", title),
    ...,
    if (!is.null(action)) shiny::tags$div(class = "kit-notice-action", action),
    if (!is.null(note)) shiny::tags$p(class = "kit-hint kit-notice-note", note)
  )
}
