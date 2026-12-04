# The app's typefaces: Chiron GoRound TC (all text) and JetBrains Mono (code).
# Apps serve them from a cache on this computer: downloaded from Google Fonts
# once, then the browser gets them from the app, with or without a network.
# The browser still fetches only the pieces (unicode ranges) a page uses.

KIT_FONT_WEIGHTS <- c(400L, 500L, 700L)
KIT_FONT_CSS_URL <- paste0(
  "https://fonts.googleapis.com/css2?family=Chiron+GoRound+TC:wght@",
  paste(KIT_FONT_WEIGHTS, collapse = ";"),
  "&family=JetBrains+Mono:wght@400;700&display=swap"
)
# a new name when the set of fonts changes, so an old cache is not used
KIT_FONT_SET <- "chiron-400-500-700-jbmono-400-700-v1"
# Google sends woff2 files with unicode ranges to modern browsers only
KIT_FONT_AGENT <- paste("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
                        "(KHTML, like Gecko) Chrome/124.0 Safari/537.36")

kit_font_env <- new.env(parent = emptyenv())

#' The app's typefaces
#'
#' An htmlDependency with the typefaces [kit_theme()] names: Chiron GoRound TC for all text (weights
#' 400, 500, 700) and JetBrains Mono for code (400, 700).
#'
#' With `local = TRUE` (the default in apps) the font files are downloaded from Google Fonts once,
#' into a cache on this computer (`tools::R_user_dir("kitDesign", "cache")`), and the app serves
#' them from there: pages open without waiting for Google, also without a network connection. The
#' first time takes a few seconds (about 18 MB, in parallel); after that nothing is downloaded. The
#' browser still fetches only the pieces of the typeface the page uses (a Chinese typeface is split
#' into about a hundred pieces by unicode range), so a page does not get heavier.
#'
#' With `local = FALSE`, or when the download fails, the page links the typefaces from Google Fonts
#' instead (the browser downloads them; without a network it falls back to the system sans-serif).
#' During `R CMD check` and testthat the default is `FALSE`, so checks never download fonts. Set
#' `options(kitDesign.font_local = FALSE)` to always link them.
#'
#' [kit_theme()] (and so [kit_page()]) already adds it; call it yourself only for a page without
#' `kit_theme()`.
#'
#' @param local `TRUE`: serve the fonts from the cache on this computer; `FALSE`: link them from
#'   Google Fonts.
#' @return An [htmltools::htmlDependency()] named `kitDesign-fonts`.
#' @seealso [kit_theme()]
#' @examples
#' kit_fonts(local = FALSE)$name
#' @export
kit_fonts <- function(local = getOption("kitDesign.font_local", kit_font_local_default())) {
  if (!isTRUE(local)) return(kit_font_remote_dep())
  if (!is.null(kit_font_env$dep)) return(kit_font_env$dep)
  dir <- tryCatch(kit_font_cache(), error = function(e) {
    message("kitDesign: could not download the fonts (", conditionMessage(e),
            "); the page links them from Google Fonts instead.")
    NULL
  })
  if (is.null(dir)) return(kit_font_remote_dep())
  dep <- htmltools::htmlDependency(name = "kitDesign-fonts", version = "1.0.0",
                                   src = c(file = dir), stylesheet = "fonts.css", all_files = TRUE)
  kit_font_env$dep <- dep
  dep
}

kit_font_local_default <- function() {
  !(identical(Sys.getenv("TESTTHAT"), "true") || nzchar(Sys.getenv("_R_CHECK_PACKAGE_NAME_")))
}

kit_font_remote_dep <- function() {
  htmltools::htmlDependency(
    name = "kitDesign-fonts", version = "0.0.1",
    src = c(href = "https://fonts.googleapis.com"),
    head = paste0(
      "<link rel=\"preconnect\" href=\"https://fonts.googleapis.com\">\n",
      "<link rel=\"preconnect\" href=\"https://fonts.gstatic.com\" crossorigin>\n",
      "<link rel=\"stylesheet\" href=\"", gsub("&", "&amp;", KIT_FONT_CSS_URL, fixed = TRUE), "\">"
    )
  )
}

kit_font_cache_root <- function() {
  getOption("kitDesign.font_cache", tools::R_user_dir("kitDesign", "cache"))
}

# The folder with fonts.css and its font files; downloads them the first time.
# fonts.css is written last, so a folder that has it is complete.
kit_font_cache <- function(root = kit_font_cache_root(), css_url = KIT_FONT_CSS_URL,
                           download = kit_font_download) {
  dir <- file.path(root, "fonts", KIT_FONT_SET)
  if (file.exists(file.path(dir, "fonts.css"))) return(dir)
  tmp <- file.path(root, "fonts", paste0(KIT_FONT_SET, "-part-", Sys.getpid()))
  unlink(tmp, recursive = TRUE)
  dir.create(tmp, recursive = TRUE, showWarnings = FALSE)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  css_file <- file.path(tmp, "google.css")
  download(css_url, css_file)
  css <- readLines(css_file, warn = FALSE, encoding = "UTF-8")
  urls <- unique(unlist(regmatches(css, gregexpr("https://fonts\\.gstatic\\.com/[^)\"' ]+", css))))
  if (!length(urls)) stop("no font files in the Google Fonts style sheet", call. = FALSE)
  # name each file by its format (Google serves this Chinese typeface as TrueType, also to Chrome)
  all_css <- paste(css, collapse = "\n")
  ext <- vapply(urls, function(u) {
    # "url(...)" with its closing bracket, so a URL that starts another one is not mixed up
    at <- regexpr(paste0(u, ")"), all_css, fixed = TRUE)
    after <- substr(all_css, at + nchar(u) + 1L, at + nchar(u) + 40L)
    if (grepl("^\\s*format\\('woff2'\\)", after)) ".woff2" else if (grepl("^\\s*format\\('woff'\\)", after)) ".woff" else ".ttf"
  }, "", USE.NAMES = FALSE)
  names <- sprintf("f%03d%s", seq_along(urls), ext)
  message("kitDesign: downloading the app fonts once (", length(urls), " files) to ", dir)
  download(urls, file.path(tmp, names))
  for (i in seq_along(urls)) css <- gsub(paste0(urls[i], ")"), paste0(names[i], ")"), css, fixed = TRUE)
  unlink(css_file)
  writeLines(css, file.path(tmp, "fonts.css"), useBytes = TRUE)
  unlink(dir, recursive = TRUE)
  if (!file.rename(tmp, dir)) stop("could not move the fonts into ", dir, call. = FALSE)
  dir
}

# Downloads one or more files at once (libcurl fetches a vector of URLs in parallel).
kit_font_download <- function(urls, files) {
  # download.file() takes the User-Agent from this option, not from `headers`
  old <- options(HTTPUserAgent = KIT_FONT_AGENT)
  on.exit(options(old), add = TRUE)
  status <- suppressWarnings(utils::download.file(urls, files, method = "libcurl", quiet = TRUE, mode = "wb"))
  ok <- file.exists(files) & file.size(files) > 0
  if (any(status != 0) || !all(ok)) stop("download failed", call. = FALSE)
  invisible(files)
}
