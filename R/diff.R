# A line diff of two texts and a collapsible view of it

#' Line diff of two texts
#'
#' Compares two texts line by line and returns the changed lines with `context` unchanged lines
#' around each change, in the style of a unified diff. Every line starts with a mark: `"+"` added,
#' `"-"` removed, `" "` unchanged, and `"@"` for a gap of unchanged lines that is left out.
#'
#' Lines shared at the start and the end are skipped first; only the changed middle is compared.
#' With the 'diffobj' package installed (Suggests) the middle is compared by its compiled shortest
#' edit script, which is fast even for long files. Without it a base-R comparison is used; when the
#' changed middle is very large (more than `max_cells` line pairs) it then shows all old lines as
#' removed and all new lines as added.
#'
#' @param old,new The two texts as character vectors of lines (for example from [readLines()]).
#' @param context How many unchanged lines to keep around each change.
#' @param max_cells For the base-R comparison only: the largest number of line pairs (old lines
#'   times new lines in the changed middle) it compares.
#' @return A character vector of marked lines; `character(0)` when the texts are the same.
#' @seealso [kit_diff_ui()]
#' @examples
#' kit_line_diff(c("a", "b", "c", "d"), c("a", "B", "c", "d", "e"), context = 1)
#' @export
kit_line_diff <- function(old, new, context = 2L, max_cells = 4e6) {
  old <- as.character(old %||% character(0))
  new <- as.character(new %||% character(0))
  context <- max(0L, as.integer(context))
  n <- length(old)
  m <- length(new)
  pre <- 0L
  while (pre < min(n, m) && identical(old[pre + 1L], new[pre + 1L])) pre <- pre + 1L
  suf <- 0L
  while (suf < min(n, m) - pre && identical(old[n - suf], new[m - suf])) suf <- suf + 1L
  a <- old[seq_len(n - pre - suf) + pre]
  b <- new[seq_len(m - pre - suf) + pre]
  ops <- if (!length(a) || !length(b)) {
    c(kit_tag_lines("-", a), kit_tag_lines("+", b))
  } else if (requireNamespace("diffobj", quietly = TRUE)) {
    kit_ses_diffobj(a, b)
  } else {
    kit_ses_base(a, b, max_cells)
  }
  all <- c(kit_tag_lines(" ", old[seq_len(pre)]), ops, kit_tag_lines(" ", old[seq_len(suf) + n - suf]))
  changed <- which(!startsWith(all, " "))
  if (!length(changed)) return(character(0))
  keep <- rep(FALSE, length(all))
  for (k in changed) keep[max(1L, k - context):min(length(all), k + context)] <- TRUE
  # a run of left-out lines between kept lines becomes one gap line
  k <- which(keep)
  gap <- c(k[1] > 1L, diff(k) > 1L)
  out <- character(length(k) + sum(gap))
  pos <- seq_along(k) + cumsum(gap)
  out[pos] <- all[k]
  # gap line: "@ ..." (U+2026)
  out[pos[gap] - 1L] <- "@ \u2026"
  if (utils::tail(k, 1) < length(all)) out <- c(out, "@ \u2026")
  out
}

# paste0() on no lines would give one stray mark
kit_tag_lines <- function(mark, x) if (length(x)) paste0(mark, x) else character(0)

kit_ses_diffobj <- function(a, b) {
  e <- diffobj::ses_dat(a, b)
  paste0(c(Match = " ", Insert = "+", Delete = "-")[as.character(e$op)], e$val)
}

# Longest common subsequence, one row at a time. Row i of the table is the
# running maximum, from the right, of "match: below-right + 1, else below".
kit_ses_base <- function(a, b, max_cells = 4e6) {
  n <- length(a)
  m <- length(b)
  if (as.numeric(n) * m > max_cells) return(c(kit_tag_lines("-", a), kit_tag_lines("+", b)))
  u <- unique(c(a, b))
  ai <- match(a, u)
  bi <- match(b, u)
  len <- matrix(0L, n + 1L, m + 1L)
  for (i in n:1) {
    below <- len[i + 1L, ]
    t <- ifelse(bi == ai[i], below[-1L] + 1L, below[-(m + 1L)])
    len[i, ] <- c(rev(cummax(rev(t))), 0L)
  }
  out <- character(n + m)
  o <- 0L
  i <- 1L
  j <- 1L
  while (i <= n && j <= m) {
    o <- o + 1L
    if (ai[i] == bi[j]) {
      out[o] <- paste0(" ", a[i]); i <- i + 1L; j <- j + 1L
    } else if (len[i + 1L, j] >= len[i, j + 1L]) {
      out[o] <- paste0("-", a[i]); i <- i + 1L
    } else {
      out[o] <- paste0("+", b[j]); j <- j + 1L
    }
  }
  c(out[seq_len(o)], kit_tag_lines("-", a[seq_len(n - i + 1L) + i - 1L]),
    kit_tag_lines("+", b[seq_len(m - j + 1L) + j - 1L]))
}

#' Collapsible view of a line diff
#'
#' A `<details>` row: the summary shows the title (usually a file name), how many lines were added
#' and removed, and an optional small button; opened, it shows the lines of [kit_line_diff()]
#' coloured by kind (added green, removed red, gaps grey) in a scrolling box. The marks stay at the
#' start of each line, so the kinds can be told apart without colour.
#'
#' A button in `action` does not open or close the row when pressed (`kit.js` takes care of it).
#'
#' @param diff Marked lines from [kit_line_diff()].
#' @param title The title, usually a file name (shown as code); `NULL` shows none.
#' @param label A word after the title, such as "modified" or "new file".
#' @param action A small button (or other tag) shown at the right of the summary.
#' @param open Whether the row starts open.
#' @param empty What to show when `diff` has no lines.
#' @return `<details class="kit-diff">`.
#' @seealso [kit_line_diff()]
#' @examples
#' d <- kit_line_diff(c("a", "b", "c"), c("a", "B", "c"))
#' kit_diff_ui(d, "R/app.R", label = "modified")
#' @export
kit_diff_ui <- function(diff, title = NULL, label = NULL, action = NULL, open = FALSE,
                        empty = "\u6c92\u6709\u53ef\u4ee5\u986f\u793a\u7684\u5dee\u7570\u3002") {
  # empty: "No differences to show."
  d <- as.character(unlist(diff) %||% character(0))
  n_add <- sum(startsWith(d, "+"))
  n_del <- sum(startsWith(d, "-"))
  kind <- c("+" = "kit-diff-add", "-" = "kit-diff-del", "@" = "kit-diff-gap")[substr(d, 1, 1)]
  kind[is.na(kind)] <- "kit-diff-ctx"
  shiny::tags$details(
    class = "kit-diff",
    open = if (isTRUE(open)) NA,
    shiny::tags$summary(
      if (!is.null(title)) shiny::tags$code(title),
      if (!is.null(label)) shiny::tags$span(class = "kit-diff-label", label),
      if (length(d)) shiny::tags$span(class = "kit-diff-count",
        shiny::tags$span(class = "kit-diff-n-add", paste0("+", n_add)), " ",
        # minus sign U+2212
        shiny::tags$span(class = "kit-diff-n-del", paste0("\u2212", n_del))),
      if (!is.null(action)) shiny::tags$span(class = "kit-diff-action", action)
    ),
    if (length(d)) {
      # one string: whitespace between tags would show inside <pre>
      shiny::tags$pre(class = "kit-diff-body", shiny::HTML(paste0(
        '<span class="', kind, '">', htmltools::htmlEscape(d), "</span>", collapse = "\n")))
    } else {
      shiny::tags$p(class = "kit-hint", empty)
    }
  )
}
