# kit_manifest_update(): only the named packages and the file list change

fake_manifest <- function(pkgs, files) {
  list(version = 1, locale = "en_US", platform = "4.5.3",
       metadata = list(appmode = "shiny", primary_rmd = NULL),
       packages = lapply(pkgs, function(p) list(Source = if (is.null(p$src)) "CRAN" else p$src, Repository = NULL,
                                                description = list(Package = p$name, Version = p$v))) |>
         stats::setNames(vapply(pkgs, `[[`, "", "name")),
       files = stats::setNames(lapply(files, function(f) list(checksum = f)), names(files)),
       users = NULL)
}
write_manifest <- function(m, dir) {
  writeLines(jsonlite::toJSON(m, auto_unbox = TRUE, pretty = TRUE, null = "null", digits = NA),
             file.path(dir, "manifest.json"), useBytes = TRUE)
}

test_that("kit_manifest_update(): changes only the named packages and new ones; keeps file order", {
  skip_if_not_installed("rsconnect")
  skip_if_not_installed("jsonlite")
  dir <- withr_tempdir()
  old <- fake_manifest(list(list(name = "kits", v = "0.32.1", src = "github"),
                            list(name = "shiny", v = "1.14.0")),
                       c(app.R = "a1", "R/b.R" = "b1"))
  write_manifest(old, dir)
  new <- fake_manifest(list(list(name = "kits", v = "0.32.2", src = "github"),
                            list(name = "shiny", v = "1.13.0"), list(name = "zip", v = "2.3.3")),
                       c("R/b.R" = "b2", app.R = "a1", "R/c.R" = "c1"))
  testthat::local_mocked_bindings(writeManifest = function(appDir, ...) write_manifest(new, appDir),
                                  .package = "rsconnect")
  expect_message(ch <- kit_manifest_update("kits", app_dir = dir), "kits 0.32.1 -> 0.32.2; zip \\(new\\) -> 2.3.3")
  expect_equal(ch$package, c("kits", "zip"))
  got <- jsonlite::fromJSON(file.path(dir, "manifest.json"), simplifyVector = FALSE)
  expect_equal(got$packages$kits$description$Version, "0.32.2")
  expect_equal(got$packages$shiny$description$Version, "1.14.0")   # not moved back
  expect_equal(got$packages$zip$description$Version, "2.3.3")
  expect_equal(names(got$files), c("app.R", "R/b.R", "R/c.R"))
  expect_equal(got$files[["R/b.R"]]$checksum, "b2")
  expect_null(got$users)
})

test_that("kit_manifest_update(): warns for a local package; leaves the file on error", {
  skip_if_not_installed("rsconnect")
  skip_if_not_installed("jsonlite")
  dir <- withr_tempdir()
  old <- fake_manifest(list(list(name = "kits", v = "0.32.1", src = "github")), c(app.R = "a1"))
  write_manifest(old, dir)
  before <- readLines(file.path(dir, "manifest.json"))
  new <- fake_manifest(list(list(name = "kits", v = "0.32.2", src = "unknown")), c(app.R = "a1"))
  testthat::local_mocked_bindings(writeManifest = function(appDir, ...) write_manifest(new, appDir),
                                  .package = "rsconnect")
  expect_warning(suppressMessages(kit_manifest_update("kits", app_dir = dir)), "not installed from CRAN or GitHub")
  write_manifest(old, dir)
  expect_error(kit_manifest_update("other", app_dir = dir), "does not use: other")
  expect_equal(readLines(file.path(dir, "manifest.json")), before)
  testthat::local_mocked_bindings(writeManifest = function(appDir, ...) stop("renv refused"),
                                  .package = "rsconnect")
  expect_error(kit_manifest_update("kits", app_dir = dir), "renv refused")
  expect_equal(readLines(file.path(dir, "manifest.json")), before)
  expect_error(kit_manifest_update("kits", app_dir = tempfile()), "No manifest.json")
  expect_error(kit_manifest_update(character(0), app_dir = dir), "packages")
  expect_error(kit_manifest_update("kits", app_dir = dir, lib = tempfile()), "not a folder")
})
