# Add the validation report template to a package

Copies `validation.md` (the template of the KIT validation standard)
into `<path>/inst/validation/`, with the package name, version and
today's date filled in. An existing report is not overwritten.

## Usage

``` r
use_kit_validation(path = ".")
```

## Arguments

- path:

  The package folder (it has a `DESCRIPTION`).

## Value

The path of the report, invisibly.

## Examples

``` r
pkg <- file.path(tempdir(), "mypkg")
dir.create(pkg)
writeLines(c("Package: mypkg", "Version: 0.1.0"), file.path(pkg, "DESCRIPTION"))
use_kit_validation(pkg)
#> Wrote /tmp/Rtmp2IygO6/mypkg/inst/validation/validation.md
```
