# 讀寫檔案的小工具：kitJoin 與 kitsUI 原本各有一份一模一樣的

#' File helpers: encoding, SPSS variable names, compressed file paths, opening the browser
#'
#' - `kit_fix_utf8_chr()`: converts text to UTF-8 (characters that cannot be converted become `?`);
#'   returns non-text input as is.
#' - `kit_fix_utf8_df()`: converts every text column (and factor) of a data frame to UTF-8, keeping
#'   SAV variable labels and value labels.
#' - `kit_is_valid_utf8_df()`: whether the column names and text columns are all valid UTF-8.
#' - `kit_sav_safe_names()`: converts to valid SPSS variable names (tested against
#'   `haven::write_sav()`: only letters, digits, and `_ . @ # $`; starts with a letter or `@`; does
#'   not end with `.`; not a reserved word; at most 64 bytes; unique ignoring case, with `_2`, `_3`
#'   added from the second duplicate on).
#' - `kit_truncate_bytes()`: truncates by UTF-8 byte count without cutting a Chinese character in
#'   half.
#' - `kit_gz_path()`: readr decides whether to decompress from the extension; if the path does not end
#'   in `.gz`, it copies the file to a temp file ending in `.gz`.
#' - `kit_open_browser()`: opens the URL in the default browser (on Windows, unaffected by the
#'   RStudio viewer). In WSL (Linux on Windows), where R's default `xdg-open` usually has no
#'   browser to open, it uses the Windows browser (`wslview` or `explorer.exe`), unless a browser
#'   was set with `options(browser = )` or `R_BROWSER`.
#'   When the browser cannot be opened (for example, the Windows account has no default browser),
#'   it prints the address to type instead of stopping: the app keeps running.
#'
#' @param x A character vector (`kit_fix_utf8_chr()`) or a single string (`kit_truncate_bytes()`).
#' @param df A data frame.
#' @param cols Column names.
#' @param max_bytes Maximum number of bytes.
#' @param path A file path.
#' @param url A URL.
#' @param open The function that opens `url`; for tests.
#' @return An object of the same kind as the input; `kit_is_valid_utf8_df()` gives `TRUE` / `FALSE`;
#'   `kit_open_browser()` gives `NULL`.
#' @examples
#' kit_sav_safe_names(c("1st wave", "AND", "id", "ID"))
#' kit_truncate_bytes(strrep("測", 30), 64)
#' @name kit_files
NULL

#' @rdname kit_files
#' @export
kit_fix_utf8_chr <- function(x) {
  if (!is.character(x)) return(x)
  iconv(x, from = "", to = "UTF-8", sub = "?")
}

#' @rdname kit_files
#' @export
kit_fix_utf8_df <- function(df) {
  df[] <- lapply(df, function(x) {
    if (is.factor(x)) {
      label <- attr(x, "label", exact = TRUE)
      x <- kit_fix_utf8_chr(as.character(x))
      attr(x, "label") <- label
      return(x)
    }
    if (!is.character(x)) return(x)
    # iconv() 會清掉屬性（含 haven 的 class 與標籤），轉完再放回去
    attrs <- attributes(x)
    x <- kit_fix_utf8_chr(as.vector(unclass(x)))
    attributes(x) <- attrs
    x
  })
  df
}

#' @rdname kit_files
#' @export
kit_is_valid_utf8_df <- function(df) {
  chr_ok <- vapply(df, function(x) {
    !is.character(x) || all(validUTF8(x[!is.na(x)]))
  }, logical(1))
  all(validUTF8(names(df))) && all(chr_ok)
}

# SPSS 的保留字：不能當變項名稱
KIT_SPSS_RESERVED <- c(
  "ALL", "AND", "BY", "EQ", "GE", "GT", "LE", "LT", "NE", "NOT", "OR", "TO",
  "WITH"
)

#' @rdname kit_files
#' @export
kit_sav_safe_names <- function(cols) {
  out <- gsub("[^[:alnum:]_.@#$]", "_", cols)
  out <- sub("\\.+$", "", out)
  needs_prefix <- !grepl("^[[:alpha:]@]", out)
  out[needs_prefix] <- paste0("v_", out[needs_prefix])
  reserved <- toupper(out) %in% KIT_SPSS_RESERVED
  out[reserved] <- paste0(out[reserved], "_")
  out <- vapply(out, kit_truncate_bytes, character(1), max_bytes = 64L, USE.NAMES = FALSE)
  # Hash lookups instead of rescanning the names for each column: thousands of
  # same-named columns take milliseconds, not minutes. Same result as checking
  # each name against the names before it (renamed) and after it (as they are).
  up <- toupper(out)
  taken <- new.env(hash = TRUE, parent = emptyenv())
  later <- new.env(hash = TRUE, parent = emptyenv())
  first_k <- new.env(hash = TRUE, parent = emptyenv())
  for (u in up) later[[u]] <- (later[[u]] %||% 0L) + 1L
  for (i in seq_along(out)) {
    later[[up[i]]] <- later[[up[i]]] - 1L
    if (!is.null(taken[[up[i]]])) {
      # suffixes below first_k are taken for good, so the search starts there
      k <- first_k[[up[i]]] %||% 2L
      skip <- TRUE
      repeat {
        tail <- paste0("_", k)
        candidate <- paste0(kit_truncate_bytes(out[i], 64L - nchar(tail, "bytes")), tail)
        cu <- toupper(candidate)
        if (is.null(taken[[cu]])) {
          skip <- FALSE
          if ((later[[cu]] %||% 0L) == 0L) break
        } else if (skip) {
          first_k[[up[i]]] <- k + 1L
        }
        k <- k + 1L
      }
      out[i] <- candidate
      up[i] <- cu
    }
    taken[[up[i]]] <- TRUE
  }
  out
}

#' @rdname kit_files
#' @export
kit_truncate_bytes <- function(x, max_bytes) {
  while (nchar(x, "bytes") > max_bytes) x <- substr(x, 1, nchar(x) - 1)
  x
}

#' @rdname kit_files
#' @export
kit_gz_path <- function(path) {
  if (grepl("[.]gz$", path)) return(path)
  out <- tempfile(fileext = ".csv.gz")
  file.copy(path, out)
  out
}

#' @rdname kit_files
#' @export
kit_open_browser <- function(url, open = kit_open_browser_now) {
  # shiny::runApp() calls this after the app is already listening. An error here (Windows says
  # "file association for 'http://...' not available" when the account has no default browser)
  # would stop the app, and the desktop shortcut would report a failed start. Say what to type
  # instead and keep the app running.
  tryCatch(open(url), error = function(e) {
    # 原文：✖ 沒辦法自動打開瀏覽器：<原因>
    #       app 已經在執行。請自己打開瀏覽器（Edge、Chrome 都可以），在網址列輸入：<網址>
    message("\u2716 \u6c92\u8fa6\u6cd5\u81ea\u52d5\u6253\u958b\u700f\u89bd\u5668\uff1a", conditionMessage(e))
    message("app \u5df2\u7d93\u5728\u57f7\u884c\u3002\u8acb\u81ea\u5df1\u6253\u958b\u700f\u89bd\u5668\uff08Edge\u3001Chrome \u90fd\u53ef\u4ee5\uff09\uff0c\u5728\u7db2\u5740\u5217\u8f38\u5165\uff1a", url)
  })
  invisible(NULL)
}

kit_open_browser_now <- function(url) {
  if (.Platform$OS.type == "windows") {
    utils::browseURL(url, browser = NULL)
    return(invisible(NULL))
  }
  wsl <- kit_wsl_browser()
  if (nzchar(wsl)) {
    system2(wsl, shQuote(url), wait = FALSE, stdout = FALSE, stderr = FALSE)
  } else {
    utils::browseURL(url)
  }
  invisible(NULL)
}

# WSL（Windows 上的 Linux）：R 預設用 xdg-open 開網址，但 WSL 通常沒有設定預設瀏覽器，
# xdg-open 會退到 www-browser（例如文字介面的 w3m），在終端機裡開，或什麼都沒開。
# 這時改用 Windows 的瀏覽器：wslview（wslu）或 explorer.exe。使用者自己設了瀏覽器
# （options(browser = ) 或 R_BROWSER 不是 xdg-open）就照他的。不是 WSL 時回傳 ""。
kit_wsl_browser <- function(browser = getOption("browser"),
                            osrelease = "/proc/sys/kernel/osrelease",
                            distro = Sys.getenv("WSL_DISTRO_NAME"),
                            which = Sys.which) {
  if (!is.character(browser) || length(browser) != 1 || basename(browser) != "xdg-open") return("")
  rel <- if (file.exists(osrelease)) readLines(osrelease, warn = FALSE) else character(0)
  if (!nzchar(distro) && !any(grepl("microsoft", rel, ignore.case = TRUE))) return("")
  for (p in c("wslview", "explorer.exe")) {
    path <- unname(which(p))
    if (nzchar(path)) return(path)
  }
  ""
}
