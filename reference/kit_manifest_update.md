# Update some packages in manifest.json

Posit Connect Cloud installs the package versions written in the app's
`manifest.json`. Making the whole file again with
[`rsconnect::writeManifest()`](https://rstudio.github.io/rsconnect/reference/writeManifest.html)
writes the versions of this computer for every package, so updating one
package (for example the app's own analysis package) can quietly move
twenty others up or down (in kitsUI it would have taken shiny from 1.14
back to 1.13). This function makes a new manifest, then keeps the old
file and changes only:

- the entries of `packages` (and of packages the new manifest needs that
  the old one lacks);

- the list of files and their checksums.

## Usage

``` r
kit_manifest_update(
  packages,
  app_dir = ".",
  lib = NULL,
  app_primary_doc = "app.R"
)
```

## Arguments

- packages:

  The packages to update (character vector), for example `"kits"`.

- app_dir:

  The app folder (holds `app.R` and `manifest.json`).

- lib:

  A library to put first while the manifest is made, or `NULL`.

- app_primary_doc:

  The app's main file.

## Value

Invisibly, a data.frame with one row per package that changed:
`package`, `old`, `new` (versions; `NA` when the package was not there).
It is also printed.

## Details

It also handles three things that stop `writeManifest()`:

- a session that is not UTF-8 (R cannot read the Chinese text in the
  app's files); the character type is set to UTF-8 while it runs;

- packages installed from a local folder, which renv refuses: install
  the versions the manifest should name (from GitHub or CRAN) into a
  separate library and give it as `lib`; it is put first in
  [`.libPaths()`](https://rdrr.io/r/base/libPaths.html) while the
  manifest is made, and your own library is not changed;

- if anything fails, `manifest.json` is left as it was.

Packages named in `packages` that were not installed from CRAN or GitHub
(no `RemoteSha`, or a `Source` other than CRAN or github) give a
warning: Connect Cloud cannot install them.

## Examples

``` r
if (FALSE) { # \dontrun{
# kits v0.32.2 from GitHub into a library of its own, then update only kits
lib <- file.path(tempdir(), "lib")
dir.create(lib)
remotes::install_github("jiewenTsai/kits@v0.32.2", lib = lib, upgrade = "never")
kit_manifest_update("kits", lib = lib)
} # }
```
