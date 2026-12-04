test_that("kit_line_diff() marks changes with context and gaps", {
  old <- paste("line", 1:10)
  new <- old
  new[5] <- "changed"
  d <- kit_line_diff(old, new, context = 1)
  expect_equal(d, c("@ \u2026", " line 4", "-line 5", "+changed", " line 6", "@ \u2026"))
  expect_equal(kit_line_diff(old, old), character(0))
  expect_equal(kit_line_diff(character(0), c("a", "b")), c("+a", "+b"))
  expect_equal(kit_line_diff(c("a", "b"), NULL), c("-a", "-b"))
  # two changes far apart: one gap between them
  new2 <- old
  new2[c(2, 9)] <- c("x", "y")
  d2 <- kit_line_diff(old, new2, context = 1)
  expect_equal(sum(d2 == "@ \u2026"), 1L)
  expect_equal(sum(startsWith(d2, "+")), 2L)
  expect_equal(sum(startsWith(d2, "-")), 2L)
})

test_that("the base-R comparison finds a shortest edit like diffobj", {
  apply_ops <- function(ops) substring(ops[!startsWith(ops, "-")], 2)
  old_of <- function(ops) substring(ops[!startsWith(ops, "+")], 2)
  set.seed(1)
  for (k in 1:20) {
    a <- sample(letters[1:5], sample(1:15, 1), replace = TRUE)
    b <- sample(letters[1:5], sample(1:15, 1), replace = TRUE)
    ops <- kitDesign:::kit_ses_base(a, b)
    expect_equal(apply_ops(ops), b)
    expect_equal(old_of(ops), a)
    if (requireNamespace("diffobj", quietly = TRUE)) {
      ref <- kitDesign:::kit_ses_diffobj(a, b)
      expect_equal(sum(!startsWith(ops, " ")), sum(!startsWith(ref, " ")))
    }
  }
  # too large: everything removed, then everything added
  expect_equal(kitDesign:::kit_ses_base(c("a", "b"), c("b", "c"), max_cells = 1),
               c("-a", "-b", "+b", "+c"))
})

test_that("kit_diff_ui() shows counts, colours by kind, and escapes HTML", {
  d <- kit_line_diff(c("a", "<b>", "c"), c("a", "<B>", "c", "d"))
  out <- html(kit_diff_ui(d, "R/app.R", label = "modified",
                          action = kit_button("undo", "Undo")))
  expect_match(out, '<details class="kit-diff">', fixed = TRUE)
  expect_match(out, "<code>R/app.R</code>", fixed = TRUE)
  expect_match(out, '<span class="kit-diff-n-add">+2</span>', fixed = TRUE)
  expect_match(out, '<span class="kit-diff-n-del">\u22121</span>', fixed = TRUE)
  expect_match(out, '<span class="kit-diff-del">-&lt;b&gt;</span>', fixed = TRUE)
  expect_match(out, '<span class="kit-diff-add">+d</span>', fixed = TRUE)
  expect_match(out, '<span class="kit-diff-ctx"> a</span>\n', fixed = TRUE)
  expect_match(out, 'class="kit-diff-action"', fixed = TRUE)
  expect_false(grepl(" open", out, fixed = TRUE))
  expect_match(html(kit_diff_ui(d, open = TRUE)), "<details class=\"kit-diff\" open>", fixed = TRUE)

  empty <- html(kit_diff_ui(character(0), "data.rds", empty = "Not a text file."))
  expect_match(empty, "Not a text file.", fixed = TRUE)
  expect_false(grepl("kit-diff-body", empty, fixed = TRUE))
  expect_false(grepl("kit-diff-count", empty, fixed = TRUE))
})

test_that("kit_notice() puts the title, details, action and note in a callout", {
  out <- html(kit_notice("Needs tidying (2 places)", shiny::tags$ul(shiny::tags$li("x")),
                         action = kit_button("tidy", "Tidy"), note = "Lists first."))
  expect_match(out, '^<div class="kit-callout kit-callout-warn kit-notice">')
  expect_match(out, '<strong class="kit-notice-title">Needs tidying (2 places)</strong>', fixed = TRUE)
  expect_match(out, '<div class="kit-notice-action">', fixed = TRUE)
  expect_match(out, '<p class="kit-hint kit-notice-note">Lists first.</p>', fixed = TRUE)
  info <- html(kit_notice("FYI", warn = FALSE, class = "extra"))
  expect_match(info, '^<div class="kit-callout kit-notice extra">')
  expect_false(grepl("kit-notice-action", info, fixed = TRUE))
})
