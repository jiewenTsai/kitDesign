# A reader that keeps what it read until the file changes

#' Read a file again only when it changes
#'
#' Wraps a reader such as `readLines` or `jsonlite::read_json` so that it reads each file once and
#' gives the kept value back until the file's size or modification time changes. The time is
#' compared to the microsecond, so a file rewritten within the same second is still read again on
#' file systems that keep sub-second times (NTFS, APFS, ext4). Use it for files a timer reads every
#' few seconds (a job's status file, settings, logs of finished runs).
#'
#' A file that does not exist gives `default` and is not kept. An error in `fun` is not caught and
#' nothing is kept for that file. The cache holds one value per path for as long as the returned
#' function exists.
#'
#' @param fun A function whose first argument is a file path.
#' @param default The value for a file that does not exist.
#' @return A function `function(path, refresh = FALSE)` that returns `fun(path)`, read again only
#'   when the file changed (or `refresh = TRUE`). `path` is one file path.
#' @examples
#' read_lines <- kit_file_cache(function(f) readLines(f, warn = FALSE), default = character(0))
#' f <- tempfile()
#' writeLines("a", f)
#' read_lines(f)
#' writeLines(c("a", "b"), f)
#' read_lines(f)  # the size changed, so it reads again
#' read_lines(tempfile())  # no such file: character(0)
#' @export
kit_file_cache <- function(fun, default = NULL) {
  if (!is.function(fun)) stop("`fun` must be a function.", call. = FALSE)
  force(default)
  store <- new.env(parent = emptyenv())
  function(path, refresh = FALSE) {
    if (!is.character(path) || length(path) != 1L || is.na(path) || !nzchar(path)) {
      stop("`path` must be one file path.", call. = FALSE)
    }
    i <- file.info(path, extra_cols = FALSE)
    if (is.na(i$size) || isTRUE(i$isdir)) {
      if (exists(path, envir = store, inherits = FALSE)) rm(list = path, envir = store)
      return(default)
    }
    key <- paste(i$size, format(i$mtime, "%Y-%m-%d %H:%M:%OS6"))
    hit <- if (!refresh) get0(path, envir = store, inherits = FALSE)
    if (!is.null(hit) && identical(hit$key, key)) return(hit$value)
    v <- fun(path)
    assign(path, list(key = key, value = v), envir = store)
    v
  }
}
