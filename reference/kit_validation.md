# Validation report of a KIT package

Every KIT package keeps a validation report in
`inst/validation/validation.md`, written to the KIT validation standard
(`kit_validation("kitDesign", "criteria")`). `kit_validation()` finds
the installed report and opens it; `kit_validation_url()` gives its
address on GitHub (what the apps link to, see
[`kit_page()`](https://jiewentsai.github.io/kitDesign/reference/kit_page.md)).

## Usage

``` r
kit_validation(
  package,
  report = c("validation", "criteria"),
  open = interactive()
)

kit_validation_url(
  package,
  report = c("validation", "criteria"),
  branch = "main"
)
```

## Arguments

- package:

  Package name, e.g. `"kits"`, `"kitsUI"`.

- report:

  `"validation"` (the package's report) or `"criteria"` (the standard;
  only in kitDesign).

- open:

  Open the file (in the browser or the default program for `.md`).

- branch:

  Git branch (or tag) the link points to.

## Value

The path of the installed file, invisibly when it is opened; `NA` when
the installed package has no report.

`kit_validation_url()`: the GitHub address of the report. The repository
comes from the first GitHub address in the package's `URL` field; when
there is none, `https://github.com/jiewenTsai/<package>`.

## Examples

``` r
kit_validation("kitDesign", "criteria", open = FALSE)
#> [1] "/home/runner/work/_temp/Library/kitDesign/validation/criteria.md"
kit_validation_url("kits")
#> Warning: no package 'kits' was found
#> [1] "https://github.com/jiewenTsai/kits/blob/main/inst/validation/validation.md"
```
