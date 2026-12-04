# Run a job every few milliseconds on Shiny's own timer

Calls `fn()` now and then again every `ms` milliseconds, with
[`shiny::observe()`](https://rdrr.io/pkg/shiny/man/observe.html) and
[`shiny::invalidateLater()`](https://rdrr.io/pkg/shiny/man/invalidateLater.html).
Use it for background checks (finished jobs, new files, a queue).

## Usage

``` r
kit_every(
  ms,
  fn,
  session = shiny::getDefaultReactiveDomain(),
  on_error = function(e) warning(conditionMessage(e), call. = FALSE)
)
```

## Arguments

- ms:

  Milliseconds between runs: a number, or a function returning one (read
  before each run, so the pace can change; see
  [`kit_tick_ms()`](https://jiewentsai.github.io/kitDesign/reference/kit_tick_ms.md)).

- fn:

  A function with no arguments.

- session:

  The session the job belongs to; `NULL` for the whole app.

- on_error:

  A function called with the condition when `fn()` fails. The default
  gives a warning and keeps going.

## Value

The observer (see
[`shiny::observe()`](https://rdrr.io/pkg/shiny/man/observe.html)),
invisibly; call `$destroy()` on it to stop the job.

## Details

Do not use
[`later::later()`](https://later.r-lib.org/reference/later.html) for
this. While a `later` callback is pending, Shiny's main loop reads its
delay (given in seconds) as milliseconds and wakes every few
milliseconds instead of sleeping: the app then uses a large part of a
CPU core for as long as it runs.

With `session = NULL` the job belongs to the app, not to a browser tab:
it runs while the app runs, with or without an open page. Start it once
(for example at the top of the server function, guarded by a flag, or in
`onStart`); every call starts another job. Inside a session (the default
inside a server function) the job stops when the session ends.

`fn()` runs isolated: reactive values it reads do not make it run again.
An error in `fn()` is passed to `on_error` and the job keeps running; an
uncaught error in an app-wide observer would stop the app.

## See also

[`kit_tick_ms()`](https://jiewentsai.github.io/kitDesign/reference/kit_tick_ms.md),
[`kit_keep_if_changed()`](https://jiewentsai.github.io/kitDesign/reference/kit_keep_if_changed.md)

## Examples

``` r
if (interactive()) {
  # app-wide: checks a folder every 10 seconds while the app runs
  job <- kit_every(10000, function() message(length(list.files(tempdir()))), session = NULL)
  job$destroy()
}
```
