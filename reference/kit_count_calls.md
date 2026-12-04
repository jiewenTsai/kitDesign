# Count how often a function is called (for tests)

Wraps a function so a test can check that a slow step runs only when it
should: once per run, not again when the user opens the results page or
a details row. Pass `counted$fn` where the app takes the function, act
in
[`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html),
then check `counted$n()`.

## Usage

``` r
kit_count_calls(f)
```

## Arguments

- f:

  The function.

## Value

A list: `fn` (calls `f` and counts), `n()` (the count so far),
`reset()`.

## See also

[`kit_run_tab_server()`](https://jiewentsai.github.io/kitDesign/reference/kit_run_tab_ui.md),
[`kit_bench()`](https://jiewentsai.github.io/kitDesign/reference/kit_bench.md)

## Examples

``` r
counted <- kit_count_calls(function(x) x + 1)
counted$fn(1)
#> [1] 2
counted$fn(2)
#> [1] 3
counted$n()
#> [1] 2
```
