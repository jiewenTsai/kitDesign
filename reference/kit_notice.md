# Notice with an action

A callout for something the app found that the user can fix in one step:
a bold title (what was found, with a count), the details, the button
that fixes it, and a line of small text on what the button will do.
Unlike
[`kit_callout()`](https://jiewentsai.github.io/kitDesign/reference/kit_callout.md),
whose buttons go outside the box, here the button belongs to the notice:
it fixes what the notice reports, and the notice goes away once the
problem is gone.

## Usage

``` r
kit_notice(title, ..., action = NULL, note = NULL, warn = TRUE, class = NULL)
```

## Arguments

- title:

  What was found, with a count where there is one.

- ...:

  Details: text, a list, small hints.

- action:

  The button that fixes it (for example
  [`kit_button()`](https://jiewentsai.github.io/kitDesign/reference/kit_button.md));
  `NULL` shows none.

- note:

  A line of small text under the button: what will happen when it is
  pressed.

- warn:

  `TRUE` (default): yellow caution; `FALSE`: sky-blue info.

- class:

  An extra class.

## Value

`<div class="kit-callout kit-notice">` (plus `kit-callout-warn` for
caution).

## Details

Leave `action` out (`NULL`) while the fix is already running, so it
cannot be pressed twice.

## See also

[`kit_callout()`](https://jiewentsai.github.io/kitDesign/reference/kit_callout.md)

## Examples

``` r
kit_notice("This project needs tidying (2 places)",
  shiny::tags$ul(shiny::tags$li("plan.md is too long (420 lines)")),
  action = kit_button("tidy", "Tidy"),
  note = "Lists the moves first; moves only when you agree.")
#> <div class="kit-callout kit-callout-warn kit-notice">
#>   <strong class="kit-notice-title">This project needs tidying (2 places)</strong>
#>   <ul>
#>     <li>plan.md is too long (420 lines)</li>
#>   </ul>
#>   <div class="kit-notice-action">
#>     <button class="btn btn-default action-button btn-sm btn-outline-secondary" id="tidy" type="button"><span class="action-label">Tidy</span></button>
#>   </div>
#>   <p class="kit-hint kit-notice-note">Lists the moves first; moves only when you agree.</p>
#> </div>
```
