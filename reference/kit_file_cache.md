# Read a file again only when it changes

Wraps a reader such as `readLines` or
[`jsonlite::read_json`](https://rdrr.io/pkg/jsonlite/man/read_json.html)
so that it reads each file once and gives the kept value back until the
file's size or modification time changes. The time is compared to the
microsecond, so a file rewritten within the same second is still read
again on file systems that keep sub-second times (NTFS, APFS, ext4). Use
it for files a timer reads every few seconds (a job's status file,
settings, logs of finished runs).

## Usage

``` r
kit_file_cache(fun, default = NULL)
```

## Arguments

- fun:

  A function whose first argument is a file path.

- default:

  The value for a file that does not exist.

## Value

A function `function(path, refresh = FALSE)` that returns `fun(path)`,
read again only when the file changed (or `refresh = TRUE`). `path` is
one file path.

## Details

A file that does not exist gives `default` and is not kept. An error in
`fun` is not caught and nothing is kept for that file. The cache holds
one value per path for as long as the returned function exists.

## Examples

``` r
read_lines <- kit_file_cache(function(f) readLines(f, warn = FALSE), default = character(0))
f <- tempfile()
writeLines("a", f)
read_lines(f)
#> [1] "a"
writeLines(c("a", "b"), f)
read_lines(f)  # the size changed, so it reads again
#> [1] "a" "b"
read_lines(tempfile())  # no such file: character(0)
#> character(0)
```
