test_that("kit_file_cache() reads a file once until its size or time changes", {
  calls <- 0L
  read <- kit_file_cache(function(f) { calls <<- calls + 1L; readLines(f, warn = FALSE) },
                         default = "none")
  f <- tempfile()
  on.exit(unlink(f))
  writeLines("a", f)
  expect_equal(read(f), "a")
  expect_equal(read(f), "a")
  expect_equal(calls, 1L)

  # same size, later time (to the microsecond)
  writeLines("b", f)
  Sys.setFileTime(f, Sys.time() + 1.5)
  expect_equal(read(f), "b")
  expect_equal(calls, 2L)

  # new size
  writeLines(c("b", "c"), f)
  expect_equal(read(f), c("b", "c"))
  expect_equal(calls, 3L)

  expect_equal(read(f, refresh = TRUE), c("b", "c"))
  expect_equal(calls, 4L)
})

test_that("kit_file_cache() gives the default for a missing file and forgets it", {
  read <- kit_file_cache(function(f) readLines(f, warn = FALSE), default = character(0))
  f <- tempfile()
  expect_equal(read(f), character(0))
  writeLines("x", f)
  expect_equal(read(f), "x")
  unlink(f)
  expect_equal(read(f), character(0))
  expect_equal(read(tempdir()), character(0))
})

test_that("kit_file_cache() keeps nothing when the reader fails, and checks its arguments", {
  calls <- 0L
  read <- kit_file_cache(function(f) { calls <<- calls + 1L; if (calls == 1L) stop("bad") else "ok" })
  f <- tempfile()
  on.exit(unlink(f))
  writeLines("x", f)
  expect_error(read(f), "bad")
  expect_equal(read(f), "ok")
  expect_error(read(c(f, f)), "one file path")
  expect_error(read(""), "one file path")
  expect_error(kit_file_cache("readLines"), "function")
})
