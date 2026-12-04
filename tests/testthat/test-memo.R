# kit_memo(), kit_lazy_detail(), kit_count_calls(), kit_bench()

test_that("kit_memo(): computes once per key, keeps NULL, does not keep errors", {
  memo <- kit_memo()
  n <- 0
  f <- function() { n <<- n + 1; n }
  expect_equal(memo$get(c("w1", "a"), f), 1)
  expect_equal(memo$get(c("w1", "a"), f), 1)
  expect_equal(memo$get(c("w1", "b"), f), 2)
  expect_true(memo$has(c("w1", "a")))
  expect_false(memo$has("w2"))
  expect_null(memo$get("nothing", function() NULL))
  expect_null(memo$get("nothing", function() stop("not again")))
  expect_error(memo$get("bad", function() stop("boom")), "boom")
  expect_false(memo$has("bad"))
  expect_equal(memo$size(), 3)
  expect_output(print(memo), "3 value")
  memo$clear()
  expect_equal(memo$size(), 0)
  expect_equal(memo$get(c("w1", "a"), f), 3)
})

test_that("kit_memo(): keys are unambiguous whatever the names hold", {
  memo <- kit_memo()
  memo$get(c("a b", "c"), function() 1)
  expect_false(memo$has(c("a", "b c")))
  memo$get(c("a|1:b"), function() 2)
  expect_false(memo$has(c("a", "b")))
  expect_equal(memo$get(c("中", "x"), function() 3), 3)
  expect_true(memo$has(c("中", "x")))
  expect_error(memo$get(character(0), function() 1), "key")
  expect_error(memo$get(NA, function() 1), "key")
  expect_error(kit_memo(max_mb = 0), "max_mb")
})

test_that("kit_memo(max_mb = ): drops the oldest values first", {
  memo <- kit_memo(max_mb = 1.5)
  big <- function() numeric(1e5)   # about 0.8 MB
  memo$get("a", big)
  memo$get("b", big)
  expect_false(memo$has("a"))
  expect_true(memo$has("b"))
  memo$get("c", function() 1)
  expect_equal(memo$keys(), c(kit_memo_key("b"), kit_memo_key("c")))
})

test_that("kit_lazy_detail(): a detail holding one uiOutput with a waiting line", {
  out <- html(kit_lazy_detail("信度", "mod-rel"))
  expect_match(out, '<details class="kit-detail kit-lazy">', fixed = TRUE)
  expect_match(out, '<div id="mod-rel" class="shiny-html-output">', fixed = TRUE)
  expect_match(out, '<p class="kit-lazy-wait">計算中…</p>', fixed = TRUE)
  expect_false(grepl("open", html(kit_lazy_detail("t", "x"))))
  expect_match(html(kit_lazy_detail("t", "x", open = TRUE, waiting = "wait")), "<details class=\"kit-detail kit-lazy\" open>.*wait")
})

test_that("kit_lazy_detail(): renderUI runs only when the output is shown", {
  slow <- kit_count_calls(function() shiny::tags$p("done"))
  shiny::testServer(function(input, output, session) {
    output$rel <- shiny::renderUI(slow$fn())
  }, {
    expect_equal(slow$n(), 0)   # nothing reads it until it is shown
    expect_match(output$rel$html, "done")
    expect_equal(slow$n(), 1)
  })
})

test_that("kit_count_calls() counts and resets", {
  cc <- kit_count_calls(function(x) x * 2)
  expect_equal(cc$fn(2), 4)
  cc$fn(3)
  expect_equal(cc$n(), 2)
  cc$reset()
  expect_equal(cc$n(), 0)
  expect_error(kit_count_calls(1), "function")
})

test_that("kit_bench(): seconds and peak memory per step, in the calling environment", {
  b <- kit_bench(make = x <- numeric(1e6), use = y <- sum(x), .quiet = TRUE)
  expect_s3_class(b, "kit_bench")
  expect_equal(b$step, c("make", "use"))
  expect_true(all(b$seconds >= 0))
  expect_true(b$peak_mb[1] > 7)   # 1e6 doubles = 7.6 MB
  expect_equal(y, 0)
  expect_output(print(b), "make")
  expect_message(kit_bench(a = 1), "a ")
  expect_error(kit_bench(1 + 1), "name")
  cmp <- kit_bench_compare(
    data.frame(step = c("read", "fit"), seconds = c(2, 60), peak_mb = c(300, 1500)),
    data.frame(step = c("fit", "read", "new"), seconds = c(12, 2, 1), peak_mb = c(900, 300, 10))
  )
  expect_equal(cmp$step, c("read", "fit", "new"))
  expect_equal(cmp$speedup, c(1, 5, NA))
  expect_equal(cmp$peak_mb_after, c(300, 900, 10))
})
