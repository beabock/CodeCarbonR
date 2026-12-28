# Track the emissions of R Markdown and Quarto chunks

Call this in a setup chunk. After that, any chunk with
`track_emissions = TRUE` is measured while it runs, and a short line
with its energy and emissions is added under it. Set `all_chunks = TRUE`
to measure every chunk without marking each one.
[`chunk_emissions()`](https://beabock.github.io/CodeCarbonR/reference/chunk_emissions.md)
returns everything measured so far, for a table or a total at the end of
the document.

## Usage

``` r
track_chunk_emissions(
  country_iso_code = NULL,
  all_chunks = FALSE,
  show = TRUE,
  ...
)
```

## Arguments

- country_iso_code:

  3-letter ISO code used to look up grid carbon intensity, e.g. `"USA"`.
  Call
  [`list_carbon_tracker_countries()`](https://beabock.github.io/CodeCarbonR/reference/list_carbon_tracker_countries.md)
  for the supported codes.

- all_chunks:

  If `TRUE`, measure every chunk that follows.

- show:

  If `TRUE`, add a line with the chunk's energy and emissions to the
  document under each measured chunk.

- ...:

  Passed to
  [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md),
  e.g. `output_dir`.

## Value

`TRUE`, invisibly. Called for its side effect of setting a knitr chunk
hook.

## Examples

``` r
if (FALSE) { # \dontrun{
# In a setup chunk of an R Markdown or Quarto document:
library(CodeCarbonR)
track_chunk_emissions(country_iso_code = "USA")

# Then, in any chunk header:
# ```{r fit-model, track_emissions = TRUE}

# And at the end:
chunk_emissions()
} # }
```
