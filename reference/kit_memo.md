# Keep computed values for one run

A small cache for the slow parts of a result: compute a value once for a
key, and give the kept value back the next time the same key is asked
for. Use it when the user changes one setting and most parts stay the
same, for example one wave out of fifteen, or the score table of an item
set that did not change. In kitsUI, going back to all items after
excluding one took about 4 minutes and takes 1 second with a cache like
this.

## Usage

``` r
kit_memo(max_mb = Inf)
```

## Arguments

- max_mb:

  The most megabytes to keep; `Inf` (the default) keeps everything.

## Value

An object of class `kit_memo`, a list of functions:

- `get(key, compute)`: the kept value for `key`, or `compute()` (a
  function with no arguments), kept for next time;

- `has(key)`: `TRUE` when a value is kept for `key`;

- `clear()`: drop everything;

- `keys()`: the keys kept, oldest first, as written by `kit_memo_key()`;

- `size()`: the number of values kept.

## Details

The key is one or more character strings (wave, item names, settings).
Each part is written with its length in front, so `c("a b", "c")` and
`c("a", "b c")` are different keys, whatever characters the names hold.
Put every input that changes the value into the key.

An error in `compute` is not caught and nothing is kept. `NULL` is kept
like any other value. With `max_mb`, the oldest values are dropped once
the kept values take more than `max_mb` megabytes (measured with
[`utils::object.size()`](https://rdrr.io/r/utils/object.size.html), so
only R objects count).

One cache belongs to one result: clear it when the data or the result is
cleared.
[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_tab_ui.md)
gives one (`memo`) that it clears on each run and when the result goes
stale.

## See also

[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_tab_ui.md)
(`memo`),
[`kit_lazy_detail()`](https://jiewentsai.github.io/kitDesign/reference/kit_lazy_detail.md),
[`kit_file_cache()`](https://jiewentsai.github.io/kitDesign/reference/kit_file_cache.md)
(for files)

## Examples

``` r
memo <- kit_memo()
slow_mean <- function(wave, items) {
  memo$get(c("mean", wave, items), function() {
    message("computing wave ", wave)
    mean(seq_along(items))
  })
}
slow_mean("w1", c("a1", "a2"))  # computes
#> computing wave w1
#> [1] 1.5
slow_mean("w1", c("a1", "a2"))  # kept
#> [1] 1.5
slow_mean("w1", "a1")           # another key: computes
#> computing wave w1
#> [1] 1
memo$size()
#> [1] 2
memo$clear()
```
