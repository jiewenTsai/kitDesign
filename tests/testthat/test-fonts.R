fake_css <- function(urls, formats) {
  paste0("@font-face {\n  font-family: 'X';\n  src: url(", urls, ") format('", formats, "');\n}\n",
         collapse = "")
}

fake_download <- function(css) {
  calls <- 0L
  f <- function(urls, files) {
    calls <<- calls + 1L
    if (length(urls) == 1L && grepl("googleapis", urls)) writeLines(css, files)
    else for (x in files) writeBin(as.raw(1:3), x)
    invisible(files)
  }
  list(f = f, calls = function() calls)
}

test_that("kit_font_cache() downloads once, renames the files and rewrites the style sheet", {
  root <- tempfile()
  on.exit(unlink(root, recursive = TRUE))
  urls <- c("https://fonts.gstatic.com/l/font?kit=abc", "https://fonts.gstatic.com/l/font?kit=abcd",
            "https://fonts.gstatic.com/s/jb/v1/x.woff2")
  dl <- fake_download(fake_css(urls, c("truetype", "truetype", "woff2")))
  expect_message(dir <- kit_font_cache(root, "https://fonts.googleapis.com/css2?x", dl$f), "downloading")
  expect_equal(dl$calls(), 2L)
  expect_setequal(list.files(dir), c("fonts.css", "f001.ttf", "f002.ttf", "f003.woff2"))
  css <- paste(readLines(file.path(dir, "fonts.css")), collapse = "\n")
  # a URL that starts another one is not mixed up
  expect_match(css, "url(f001.ttf) format('truetype')", fixed = TRUE)
  expect_match(css, "url(f002.ttf) format('truetype')", fixed = TRUE)
  expect_match(css, "url(f003.woff2) format('woff2')", fixed = TRUE)
  expect_false(grepl("https://", css, fixed = TRUE))
  # a complete folder is used as it is
  expect_equal(kit_font_cache(root, "https://fonts.googleapis.com/css2?x", dl$f), dir)
  expect_equal(dl$calls(), 2L)
  expect_false(any(grepl("-part-", list.files(file.path(root, "fonts")))))
})

test_that("kit_font_cache() leaves nothing half-done when a download fails", {
  root <- tempfile()
  on.exit(unlink(root, recursive = TRUE))
  bad <- function(urls, files) stop("offline")
  expect_error(kit_font_cache(root, "https://fonts.googleapis.com/css2?x", bad), "offline")
  expect_length(list.files(file.path(root, "fonts")), 0)
  empty <- fake_download("body { color: red; }")
  expect_error(kit_font_cache(root, "https://fonts.googleapis.com/css2?x", empty$f), "no font files")
})

test_that("kit_fonts() links Google Fonts when not local, and falls back to it when the download fails", {
  remote <- kit_fonts(local = FALSE)
  expect_equal(remote$name, "kitDesign-fonts")
  expect_equal(remote$src$href, "https://fonts.googleapis.com")
  expect_match(remote$head, "Chiron+GoRound+TC:wght@400;500;700&amp;family=JetBrains+Mono", fixed = TRUE)
  # during tests the default is not local, so nothing is downloaded
  expect_equal(kit_fonts()$src$href, "https://fonts.googleapis.com")
  old <- kitDesign:::kit_font_env$dep
  on.exit(assign("dep", old, envir = kitDesign:::kit_font_env))
  assign("dep", NULL, envir = kitDesign:::kit_font_env)
  local_mocked_bindings(kit_font_cache = function(...) stop("offline"))
  expect_message(dep <- kit_fonts(local = TRUE), "could not download")
  expect_equal(dep$src$href, "https://fonts.googleapis.com")
})

test_that("kit_fonts() serves a complete cache from this computer and remembers it", {
  root <- tempfile()
  dir <- file.path(root, "fonts", kitDesign:::KIT_FONT_SET)
  dir.create(dir, recursive = TRUE)
  writeLines("@font-face {}", file.path(dir, "fonts.css"))
  on.exit(unlink(root, recursive = TRUE))
  old <- kitDesign:::kit_font_env$dep
  on.exit(assign("dep", old, envir = kitDesign:::kit_font_env), add = TRUE)
  assign("dep", NULL, envir = kitDesign:::kit_font_env)
  old_opt <- options(kitDesign.font_cache = root)
  on.exit(options(old_opt), add = TRUE)
  dep <- kit_fonts(local = TRUE)
  expect_equal(normalizePath(dep$src$file), normalizePath(dir))
  expect_equal(dep$stylesheet, "fonts.css")
  unlink(root, recursive = TRUE)
  expect_identical(kit_fonts(local = TRUE), dep)
})

test_that("kit_theme() names the typefaces and brings the font dependency", {
  theme <- kit_theme()
  deps <- vapply(bslib::bs_theme_dependencies(theme), function(d) d$name, "")
  expect_true("kitDesign-fonts" %in% deps)
  vars <- bslib::bs_get_variables(theme, c("font-family-base", "font-family-monospace"))
  expect_match(vars[["font-family-base"]], "Chiron GoRound TC", fixed = TRUE)
  expect_match(vars[["font-family-monospace"]], "JetBrains Mono", fixed = TRUE)
})

test_that("kit_safe_markdown() gives the kept result for a text it has seen", {
  skip_if_not_installed("commonmark")
  text <- paste("cache test", stats::runif(1))
  a <- kit_safe_markdown(text)
  n <- 0L
  local_mocked_bindings(kit_safe_markdown_render = function(text) { n <<- n + 1L; htmltools::HTML("x") })
  expect_identical(kit_safe_markdown(text), a)
  expect_equal(n, 0L)
  kit_safe_markdown(paste(text, "new"))
  expect_equal(n, 1L)
})

test_that("the brand id is worked out once for the same files", {
  files <- list(list(file = "a.svg", raw = as.raw(1:50)))
  id <- kit_brand_id(files)
  n <- 0L
  local_mocked_bindings(kit_brand_id_compute = function(files) { n <<- n + 1L; "z" })
  expect_equal(kit_brand_id(files), id)
  expect_equal(n, 0L)
  expect_equal(kit_brand_id(list(list(file = "b.svg", raw = as.raw(1:50)))), "z")
})

test_that("kit_plotly_style() links the fonts only outside a running app", {
  expect_identical(formals(kit_plotly_style)$fonts, quote(!shiny::isRunning()))
})

test_that("kit.js resizes widgets only when something with widgets opened or the page moved", {
  js <- paste(readLines(system.file("www", "kit.js", package = "kitDesign"), warn = FALSE, encoding = "UTF-8"),
              collapse = "\n")
  expect_match(js, "if (n > 0) raf(resizeWidgets);", fixed = TRUE)
  expect_match(js, "countWidgets(d) > n", fixed = TRUE)
  expect_match(js, "resizeIfMoved(before)", fixed = TRUE)
  expect_false(grepl("setTimeout(resizeWidgets, 300)", js, fixed = TRUE))
})
