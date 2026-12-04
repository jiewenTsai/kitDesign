# A cache for one run: keep what was computed, keyed by its inputs

#' Keep computed values for one run
#'
#' A small cache for the slow parts of a result: compute a value once for a key, and give the kept
#' value back the next time the same key is asked for. Use it when the user changes one setting
#' and most parts stay the same, for example one wave out of fifteen, or the score table of an
#' item set that did not change. In kitsUI, going back to all items after excluding one took about
#' 4 minutes and takes 1 second with a cache like this.
#'
#' The key is one or more character strings (wave, item names, settings). Each part is written
#' with its length in front, so `c("a b", "c")` and `c("a", "b c")` are different keys, whatever
#' characters the names hold. Put every input that changes the value into the key.
#'
#' An error in `compute` is not caught and nothing is kept. `NULL` is kept like any other value.
#' With `max_mb`, the oldest values are dropped once the kept values take more than `max_mb`
#' megabytes (measured with [utils::object.size()], so only R objects count).
#'
#' One cache belongs to one result: clear it when the data or the result is cleared.
#' [kit_run_tab_server()] gives one (`memo`) that it clears on each run and when the result goes
#' stale.
#'
#' @param max_mb The most megabytes to keep; `Inf` (the default) keeps everything.
#' @return An object of class `kit_memo`, a list of functions:
#'   * `get(key, compute)`: the kept value for `key`, or `compute()` (a function with no
#'     arguments), kept for next time;
#'   * `has(key)`: `TRUE` when a value is kept for `key`;
#'   * `clear()`: drop everything;
#'   * `keys()`: the keys kept, oldest first, as written by `kit_memo_key()`;
#'   * `size()`: the number of values kept.
#' @seealso [kit_run_tab_server()] (`memo`), [kit_lazy_detail()], [kit_file_cache()] (for files)
#' @examples
#' memo <- kit_memo()
#' slow_mean <- function(wave, items) {
#'   memo$get(c("mean", wave, items), function() {
#'     message("computing wave ", wave)
#'     mean(seq_along(items))
#'   })
#' }
#' slow_mean("w1", c("a1", "a2"))  # computes
#' slow_mean("w1", c("a1", "a2"))  # kept
#' slow_mean("w1", "a1")           # another key: computes
#' memo$size()
#' memo$clear()
#' @export
kit_memo <- function(max_mb = Inf) {
  if (!is.numeric(max_mb) || length(max_mb) != 1L || is.na(max_mb) || max_mb <= 0) {
    stop("`max_mb` must be one positive number.", call. = FALSE)
  }
  store <- new.env(parent = emptyenv())
  order <- character(0)
  bytes <- numeric(0)
  limit <- max_mb * 1024^2
  drop_oldest <- function() {
    while (length(order) > 1L && sum(bytes) > limit) {
      rm(list = order[1L], envir = store)
      order <<- order[-1L]
      bytes <<- bytes[-1L]
    }
  }
  get <- function(key, compute) {
    k <- kit_memo_key(key)
    if (exists(k, envir = store, inherits = FALSE)) return(store[[k]])
    if (!is.function(compute)) stop("`compute` must be a function with no arguments.", call. = FALSE)
    value <- compute()
    assign(k, value, envir = store)
    order <<- c(order, k)
    bytes <<- c(bytes, if (is.finite(limit)) as.numeric(utils::object.size(value)) else 0)
    if (is.finite(limit)) drop_oldest()
    value
  }
  has <- function(key) exists(kit_memo_key(key), envir = store, inherits = FALSE)
  clear <- function() {
    rm(list = ls(store, all.names = TRUE), envir = store)
    order <<- character(0)
    bytes <<- numeric(0)
    invisible(NULL)
  }
  structure(list(get = get, has = has, clear = clear, keys = function() order,
                 size = function() length(order)),
            class = "kit_memo")
}

#' The key of kit_memo(): each part with its length in front
#'
#' @param key A character vector (or something `as.character()` can turn into one).
#' @return One string.
#' @noRd
kit_memo_key <- function(key) {
  key <- as.character(unlist(key, use.names = FALSE))
  if (length(key) == 0L || anyNA(key)) stop("`key` must be one or more strings, none NA.", call. = FALSE)
  paste0(nchar(key, type = "bytes"), ":", key, collapse = "|")
}

#' @export
print.kit_memo <- function(x, ...) {
  cat("<kit_memo> ", x$size(), " value(s) kept\n", sep = "")
  invisible(x)
}
