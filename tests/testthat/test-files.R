# 檔案的小工具（原本 kitJoin、kitsUI 各一份）

test_that("kit_sav_safe_names(): legal SPSS names, reserved words, 64 bytes, case-insensitive duplicates", {
  out <- kit_sav_safe_names(c("1st wave", "AND", "id", "ID", "x.", "測驗"))
  expect_equal(out[1:5], c("v_1st_wave", "AND_", "id", "ID_2", "x"))
  expect_equal(out[6], "\u6e2c\u9a57")
  long <- kit_sav_safe_names(strrep("測", 40))
  expect_lte(nchar(long, "bytes"), 64)
  expect_true(validUTF8(long))
})

test_that("kit_truncate_bytes() never cuts a CJK character in half", {
  x <- kit_truncate_bytes(strrep("測", 30), 64)
  expect_equal(nchar(x, "bytes"), 63)
  expect_true(validUTF8(x))
})

test_that("kit_fix_utf8_df() keeps labels; kit_is_valid_utf8_df() checks names and text", {
  df <- data.frame(a = c("x", NA), b = 1:2)
  attr(df$a, "label") <- "題目"
  fixed <- kit_fix_utf8_df(df)
  expect_equal(attr(fixed$a, "label"), "題目")
  expect_true(kit_is_valid_utf8_df(fixed))
  bad <- data.frame(a = "\xff", stringsAsFactors = FALSE)
  expect_false(kit_is_valid_utf8_df(bad))
  expect_identical(kit_fix_utf8_chr(1:2), 1:2)
})

test_that("kit_gz_path() copies a non-.gz path to a .csv.gz temp file", {
  f <- tempfile(fileext = ".bin")
  writeLines("a", f)
  g <- kit_gz_path(f)
  expect_match(g, "\\.csv\\.gz$")
  expect_true(file.exists(g))
  expect_identical(kit_gz_path("x.csv.gz"), "x.csv.gz")
})

test_that("kit_sav_safe_names() renames many same-named columns quickly and skips names in use", {
  out <- kit_sav_safe_names(c("a", "A_2", "a", "a_3", "a"))
  expect_equal(out, c("a", "A_2", "a_4", "a_3", "a_5"))
  many <- kit_sav_safe_names(rep("item", 3000))
  expect_false(anyDuplicated(toupper(many)) > 0)
  expect_equal(many[c(1, 2, 3000)], c("item", "item_2", "item_3000"))
})

test_that("kit_wsl_browser uses the Windows browser only in WSL with the default xdg-open", {
  wsl_rel <- withr::local_tempfile(lines = "6.6.114.1-microsoft-standard-WSL2")
  linux_rel <- withr::local_tempfile(lines = "6.8.0-45-generic")
  have <- function(...) {
    paths <- c(...)
    function(p) stats::setNames(if (p %in% names(paths)) paths[[p]] else "", p)
  }
  explorer <- have(explorer.exe = "/mnt/c/WINDOWS/explorer.exe")
  # WSL, found from the kernel name or from WSL_DISTRO_NAME
  expect_identical(kit_wsl_browser("xdg-open", wsl_rel, "", explorer), "/mnt/c/WINDOWS/explorer.exe")
  expect_identical(kit_wsl_browser("/usr/bin/xdg-open", linux_rel, "Ubuntu", explorer),
                   "/mnt/c/WINDOWS/explorer.exe")
  # wslview first when it is there
  both <- have(wslview = "/usr/bin/wslview", explorer.exe = "/mnt/c/WINDOWS/explorer.exe")
  expect_identical(kit_wsl_browser("xdg-open", wsl_rel, "", both), "/usr/bin/wslview")
  # not WSL, a browser the user chose, or nothing to open with: R's own browseURL()
  expect_identical(kit_wsl_browser("xdg-open", linux_rel, "", explorer), "")
  expect_identical(kit_wsl_browser("firefox", wsl_rel, "Ubuntu", explorer), "")
  expect_identical(kit_wsl_browser(function(url) NULL, wsl_rel, "Ubuntu", explorer), "")
  expect_identical(kit_wsl_browser("xdg-open", wsl_rel, "Ubuntu", have()), "")
  expect_identical(kit_wsl_browser("xdg-open", tempfile(), "", explorer), "")
})

test_that("kit_open_browser keeps the app running when no browser can be opened", {
  # Windows without a default browser: browseURL() stops with "file association ... not available"
  fail <- function(url) stop("file association for '", url, "' not available or invalid")
  msgs <- testthat::capture_messages(res <- kit_open_browser("http://127.0.0.1:5018", open = fail))
  expect_null(res)
  expect_length(msgs, 2)
  expect_match(msgs[1], "file association", fixed = TRUE)
  expect_match(msgs[2], "http://127.0.0.1:5018", fixed = TRUE)
  # an opener that works: no message, and it gets the address
  got <- NULL
  expect_silent(kit_open_browser("http://127.0.0.1:1", open = function(url) got <<- url))
  expect_identical(got, "http://127.0.0.1:1")
})
