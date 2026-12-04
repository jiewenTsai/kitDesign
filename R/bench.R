# Timing an app's steps: seconds and peak memory per step, before and after a change

#' Time the steps of a run, with peak memory
#'
#' Runs each step once, in order, in the calling environment (so a step can use what an earlier
#' step assigned), and records the seconds it took and the peak memory R used during it. Use it to
#' measure an app's pipeline on a real file before and after a change, with the same steps both
#' times; [kit_bench_compare()] puts the two side by side. kitsUI and kitJoin were made faster
#' this way (kitsUI's full run on 6,000 children x 15 waves: 1,426 s to 141 s).
#'
#' Peak memory is R's own heap: `gc(reset = TRUE)` before the step, the "max used" of `gc()`
#' after it. Memory that compiled code holds outside R (for example an RTMB tape) is not counted.
#' Run it in a fresh R session (`Rscript`), not while an app is running, so other work does not
#' change the numbers.
#'
#' @param ... Named steps: expressions, for example
#'   `read = df <- read_file(f), fit = fit <- run(df)`.
#' @param .quiet `FALSE` prints each step as it finishes.
#' @return A data.frame of class `kit_bench`: `step`, `seconds`, `peak_mb`.
#' @seealso [kit_bench_compare()], [kit_count_calls()]
#' @examples
#' b <- kit_bench(
#'   make = x <- rnorm(1e5),
#'   sort = y <- sort(x),
#'   .quiet = TRUE
#' )
#' b
#' @export
kit_bench <- function(..., .quiet = FALSE) {
  steps <- as.list(substitute(list(...)))[-1L]
  if (length(steps) == 0L || is.null(names(steps)) || any(!nzchar(names(steps)))) {
    stop("Give each step a name: kit_bench(read = ..., fit = ...).", call. = FALSE)
  }
  env <- parent.frame()
  out <- data.frame(step = names(steps), seconds = NA_real_, peak_mb = NA_real_,
                    stringsAsFactors = FALSE)
  for (i in seq_along(steps)) {
    invisible(gc(reset = TRUE))
    t <- system.time(eval(steps[[i]], env))[["elapsed"]]
    g <- gc()
    out$seconds[i] <- t
    out$peak_mb[i] <- sum(g[, ncol(g)])
    if (!.quiet) message(sprintf("%-30s %9.2f s %9.0f MB", out$step[i], t, out$peak_mb[i]))
  }
  class(out) <- c("kit_bench", "data.frame")
  out
}

#' @export
print.kit_bench <- function(x, ...) {
  df <- as.data.frame(unclass(x), stringsAsFactors = FALSE)
  df$seconds <- round(df$seconds, 2)
  df$peak_mb <- round(df$peak_mb)
  print(df, row.names = FALSE)
  invisible(x)
}

#' Compare two timings of the same steps
#'
#' @param before,after Two [kit_bench()] results (or data.frames with `step`, `seconds`,
#'   `peak_mb`), matched by `step`.
#' @return A data.frame: `step`, `seconds_before`, `seconds_after`, `speedup` (before / after),
#'   `peak_mb_before`, `peak_mb_after`. Steps in only one of them have `NA` for the other.
#' @seealso [kit_bench()]
#' @examples
#' before <- data.frame(step = c("read", "fit"), seconds = c(2, 60), peak_mb = c(300, 1500))
#' after <- data.frame(step = c("read", "fit"), seconds = c(2, 12), peak_mb = c(300, 900))
#' kit_bench_compare(before, after)
#' @export
kit_bench_compare <- function(before, after) {
  b <- as.data.frame(unclass(before), stringsAsFactors = FALSE)[, c("step", "seconds", "peak_mb")]
  a <- as.data.frame(unclass(after), stringsAsFactors = FALSE)[, c("step", "seconds", "peak_mb")]
  out <- merge(b, a, by = "step", all = TRUE, suffixes = c("_before", "_after"), sort = FALSE)
  steps <- unique(c(b$step, a$step))
  out <- out[match(steps, out$step), , drop = FALSE]
  out$speedup <- round(out$seconds_before / out$seconds_after, 1)
  rownames(out) <- NULL
  out[, c("step", "seconds_before", "seconds_after", "speedup", "peak_mb_before", "peak_mb_after")]
}

#' Count how often a function is called (for tests)
#'
#' Wraps a function so a test can check that a slow step runs only when it should: once per run,
#' not again when the user opens the results page or a details row. Pass `counted$fn` where the
#' app takes the function, act in [shiny::testServer()], then check `counted$n()`.
#'
#' @param f The function.
#' @return A list: `fn` (calls `f` and counts), `n()` (the count so far), `reset()`.
#' @seealso [kit_run_tab_server()], [kit_bench()]
#' @examples
#' counted <- kit_count_calls(function(x) x + 1)
#' counted$fn(1)
#' counted$fn(2)
#' counted$n()
#' @export
kit_count_calls <- function(f) {
  if (!is.function(f)) stop("`f` must be a function.", call. = FALSE)
  n <- 0L
  list(fn = function(...) {
    n <<- n + 1L
    f(...)
  }, n = function() n, reset = function() {
    n <<- 0L
    invisible(NULL)
  })
}
