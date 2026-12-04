test_that("kit_keep_if_changed() passes on new values only", {
  shiny::testServer(function(input, output, session) {
    src <- shiny::reactiveVal(list(a = 1))
    kept <- kit_keep_if_changed(src)
    runs <- 0L
    shiny::observe({ kept(); runs <<- runs + 1L })
    session$userData$src <- src
    session$userData$kept <- kept
    session$userData$runs <- function() runs
  }, {
    session$flushReact()
    expect_equal(session$userData$kept(), list(a = 1))
    n <- session$userData$runs()
    # same value again (a new but identical object): no new run downstream
    session$userData$src(list(a = 1))
    session$flushReact()
    expect_equal(session$userData$runs(), n)
    session$userData$src(list(a = 2))
    session$flushReact()
    expect_equal(session$userData$kept(), list(a = 2))
    expect_equal(session$userData$runs(), n + 1L)
  })
})

test_that("kit_keep_if_changed() keeps the last value when r() stops with req()", {
  shiny::testServer(function(input, output, session) {
    src <- shiny::reactiveVal(1)
    r <- shiny::reactive({ shiny::req(src() > 0); src() })
    session$userData$src <- src
    session$userData$kept <- kit_keep_if_changed(r, initial = 0)
  }, {
    session$flushReact()
    expect_equal(session$userData$kept(), 1)
    session$userData$src(-1)
    session$flushReact()
    expect_equal(session$userData$kept(), 1)
  })
  expect_error(kit_keep_if_changed(1), "reactive")
})

test_that("kit_every() runs on Shiny's timer, keeps going after errors, and stops on destroy", {
  shiny::testServer(function(input, output, session) {
    n <- 0L
    job <- kit_every(1000, function() {
      n <<- n + 1L
      if (n == 2L) stop("boom")
    }, on_error = function(e) session$userData$err <- conditionMessage(e))
    session$userData$n <- function() n
    session$userData$job <- job
  }, {
    session$flushReact()
    expect_equal(session$userData$n(), 1L)
    session$elapse(1000)
    expect_equal(session$userData$n(), 2L)
    expect_equal(session$userData$err, "boom")
    session$elapse(2000)
    expect_equal(session$userData$n(), 4L)
    session$userData$job$destroy()
    session$elapse(3000)
    expect_equal(session$userData$n(), 4L)
  })
})

test_that("kit_every() takes a function for the pace and checks its arguments", {
  shiny::testServer(function(input, output, session) {
    n <- 0L
    kit_every(function() if (n < 2L) 500 else 5000, function() n <<- n + 1L)
    session$userData$n <- function() n
  }, {
    session$flushReact()
    session$elapse(1000)
    expect_equal(session$userData$n(), 3L)
    session$elapse(1000)
    expect_equal(session$userData$n(), 3L)
  })
  expect_error(kit_every(0, function() NULL, session = NULL), "positive")
  expect_error(kit_every(1000, "x", session = NULL), "function")
})

test_that("kit_every() never uses later::later()", {
  body_text <- paste(deparse(kit_every), collapse = "\n")
  expect_false(grepl("later::", body_text, fixed = TRUE))
  expect_match(body_text, "invalidateLater", fixed = TRUE)
})

test_that("kit_tick_ms() slows down only while the tab is hidden", {
  expect_equal(kit_tick_ms(2000, session = NULL), 2000)
  shiny::testServer(function(input, output, session) NULL, {
    expect_equal(kit_tick_ms(2000), 2000)
    session$setInputs(kit_visible = TRUE)
    expect_equal(kit_tick_ms(2000), 2000)
    session$setInputs(kit_visible = FALSE)
    expect_equal(kit_tick_ms(2000), 30000)
    expect_equal(kit_tick_ms(2000, hidden_ms = 10000), 10000)
    expect_equal(kit_tick_ms(60000), 60000)
  })
})

test_that("kit_tick_ms() reads the top-level input inside a module", {
  shiny::testServer(function(input, output, session) {
    shiny::moduleServer("m", function(input, output, session) {
      session$userData$tick <- function() kit_tick_ms(1000)
    })
  }, {
    session$setInputs(kit_visible = FALSE)
    expect_equal(session$userData$tick(), 30000)
  })
})

test_that("kit.js sends kit_visible and keeps diff buttons from toggling the row", {
  js <- paste(readLines(system.file("www", "kit.js", package = "kitDesign"), warn = FALSE),
              collapse = "\n")
  expect_match(js, "setInputValue('kit_visible', !document.hidden)", fixed = TRUE)
  expect_match(js, "visibilitychange", fixed = TRUE)
  expect_match(js, ".kit-diff > summary .kit-diff-action", fixed = TRUE)
})
