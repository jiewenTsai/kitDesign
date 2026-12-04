# Update manifest.json for Posit Connect Cloud: change only the packages you name

#' Update some packages in manifest.json
#'
#' Posit Connect Cloud installs the package versions written in the app's `manifest.json`.
#' Making the whole file again with `rsconnect::writeManifest()` writes the versions of this
#' computer for every package, so updating one package (for example the app's own analysis
#' package) can quietly move twenty others up or down (in kitsUI it would have taken shiny from
#' 1.14 back to 1.13). This function makes a new manifest, then keeps the old file and changes
#' only:
#' * the entries of `packages` (and of packages the new manifest needs that the old one lacks);
#' * the list of files and their checksums.
#'
#' It also handles three things that stop `writeManifest()`:
#' * a session that is not UTF-8 (R cannot read the Chinese text in the app's files); the
#'   character type is set to UTF-8 while it runs;
#' * packages installed from a local folder, which renv refuses: install the versions the
#'   manifest should name (from GitHub or CRAN) into a separate library and give it as `lib`; it
#'   is put first in `.libPaths()` while the manifest is made, and your own library is not
#'   changed;
#' * if anything fails, `manifest.json` is left as it was.
#'
#' Packages named in `packages` that were not installed from CRAN or GitHub (no `RemoteSha`, or a
#' `Source` other than CRAN or github) give a warning: Connect Cloud cannot install them.
#'
#' @param packages The packages to update (character vector), for example `"kits"`.
#' @param app_dir The app folder (holds `app.R` and `manifest.json`).
#' @param lib A library to put first while the manifest is made, or `NULL`.
#' @param app_primary_doc The app's main file.
#' @return Invisibly, a data.frame with one row per package that changed: `package`, `old`, `new`
#'   (versions; `NA` when the package was not there). It is also printed.
#' @examples
#' \dontrun{
#' # kits v0.32.2 from GitHub into a library of its own, then update only kits
#' lib <- file.path(tempdir(), "lib")
#' dir.create(lib)
#' remotes::install_github("jiewenTsai/kits@v0.32.2", lib = lib, upgrade = "never")
#' kit_manifest_update("kits", lib = lib)
#' }
#' @export
kit_manifest_update <- function(packages, app_dir = ".", lib = NULL, app_primary_doc = "app.R") {
  for (p in c("rsconnect", "jsonlite")) {
    if (!requireNamespace(p, quietly = TRUE)) {
      stop("kit_manifest_update() needs the '", p, "' package: install.packages(\"", p, "\").",
           call. = FALSE)
    }
  }
  if (!is.character(packages) || length(packages) == 0L || anyNA(packages)) {
    stop("`packages` must name one or more packages.", call. = FALSE)
  }
  path <- file.path(app_dir, "manifest.json")
  if (!file.exists(path)) stop("No manifest.json in ", app_dir, ".", call. = FALSE)
  old_text <- readLines(path, warn = FALSE, encoding = "UTF-8")
  old <- jsonlite::fromJSON(path, simplifyVector = FALSE)

  if (!is.null(lib)) {
    if (!dir.exists(lib)) stop("`lib` is not a folder: ", lib, call. = FALSE)
    old_libs <- .libPaths()
    on.exit(.libPaths(old_libs), add = TRUE)
    .libPaths(c(lib, old_libs))
  }
  if (!isTRUE(l10n_info()[["UTF-8"]])) {
    old_ctype <- Sys.getlocale("LC_CTYPE")
    on.exit(Sys.setlocale("LC_CTYPE", old_ctype), add = TRUE)
    for (loc in c("en_US.UTF-8", "C.UTF-8", "English_United States.utf8")) {
      if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break
    }
  }

  ok <- FALSE
  on.exit(if (!ok) writeLines(old_text, path, useBytes = TRUE), add = TRUE)
  rsconnect::writeManifest(appDir = app_dir, appPrimaryDoc = app_primary_doc, quiet = TRUE)
  new <- jsonlite::fromJSON(path, simplifyVector = FALSE)

  missing <- setdiff(packages, names(new$packages))
  if (length(missing) > 0L) {
    stop("The app does not use: ", paste(missing, collapse = ", "), ".", call. = FALSE)
  }
  added <- setdiff(names(new$packages), names(old$packages))
  take <- union(packages, added)
  version_of <- function(m, p) {
    v <- m$packages[[p]]$description$Version
    if (is.null(v)) NA_character_ else v
  }
  changes <- data.frame(package = take,
                        old = vapply(take, function(p) version_of(old, p), ""),
                        new = vapply(take, function(p) version_of(new, p), ""),
                        stringsAsFactors = FALSE, row.names = NULL)
  for (p in take) {
    entry <- new$packages[[p]]
    src <- entry$Source
    if (is.null(src) || !(src %in% c("CRAN", "github", "Bioconductor"))) {
      warning(p, " was not installed from CRAN or GitHub, so Connect Cloud cannot install it. ",
              "Install it from GitHub into a library and give it as `lib`.", call. = FALSE)
    }
    old$packages[[p]] <- entry
  }
  if (length(added) > 0L) old$packages <- old$packages[order(names(old$packages), method = "radix")]
  keep <- names(old$files)
  files <- names(new$files)
  old$files <- new$files[c(intersect(keep, files), setdiff(files, keep))]   # old order, new files last
  json <- jsonlite::toJSON(old, auto_unbox = TRUE, pretty = TRUE, null = "null", digits = NA)
  writeLines(json, path, useBytes = TRUE)
  ok <- TRUE

  changes <- changes[is.na(changes$old) | is.na(changes$new) | changes$old != changes$new, ,
                     drop = FALSE]
  if (nrow(changes) == 0L) {
    message("manifest.json: no package version changed; file checksums updated.")
  } else {
    message("manifest.json: ", paste0(changes$package, " ", ifelse(is.na(changes$old), "(new)", changes$old),
                                      " -> ", changes$new, collapse = "; "))
  }
  invisible(changes)
}
