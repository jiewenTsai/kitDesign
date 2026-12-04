# Line diff of two texts

Compares two texts line by line and returns the changed lines with
`context` unchanged lines around each change, in the style of a unified
diff. Every line starts with a mark: `"+"` added, `"-"` removed, `" "`
unchanged, and `"@"` for a gap of unchanged lines that is left out.

## Usage

``` r
kit_line_diff(old, new, context = 2L, max_cells = 4e+06)
```

## Arguments

- old, new:

  The two texts as character vectors of lines (for example from
  [`readLines()`](https://rdrr.io/r/base/readLines.html)).

- context:

  How many unchanged lines to keep around each change.

- max_cells:

  For the base-R comparison only: the largest number of line pairs (old
  lines times new lines in the changed middle) it compares.

## Value

A character vector of marked lines; `character(0)` when the texts are
the same.

## Details

Lines shared at the start and the end are skipped first; only the
changed middle is compared. With the 'diffobj' package installed
(Suggests) the middle is compared by its compiled shortest edit script,
which is fast even for long files. Without it a base-R comparison is
used; when the changed middle is very large (more than `max_cells` line
pairs) it then shows all old lines as removed and all new lines as
added.

## See also

[`kit_diff_ui()`](https://jiewentsai.github.io/kitDesign/reference/kit_diff_ui.md)

## Examples

``` r
kit_line_diff(c("a", "b", "c", "d"), c("a", "B", "c", "d", "e"), context = 1)
#> [1] " a" "-b" "+B" " c" " d" "+e"
```
