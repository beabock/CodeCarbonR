# See what the same run would emit on other grids

Keeps the electricity a run measured and multiplies it by the average
carbon intensity of other countries' grids, from the data bundled with
codecarbon. Where an analysis runs can matter as much as how long it
runs; this shows by how much.

## Usage

``` r
emissions_on_other_grids(
  x,
  countries = c("NOR", "FRA", "SWE", "BRA", "GBR", "USA", "CHN", "IND", "ZAF")
)
```

## Arguments

- x:

  Tracker output: a `carbon_emissions` object, the result of
  [`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md),
  or an emissions log from
  [`read_emissions_log()`](https://beabock.github.io/CodeCarbonR/reference/read_emissions_log.md).

- countries:

  3-letter ISO codes to compare. The run's own country is added if it
  isn't listed. Call
  [`list_carbon_tracker_countries()`](https://beabock.github.io/CodeCarbonR/reference/list_carbon_tracker_countries.md)
  for the supported codes.

## Value

An `emissions_by_grid` data frame, lowest emissions first, with
`country_iso_code`, `country_name`, `carbon_intensity` (g CO2e per kWh),
`emissions` (kg CO2e) and `this_run` (`TRUE` for the run's own country).

## Details

These are national annual averages. codecarbon itself uses state or
province data in the US, Canada and a few other countries, so the row
for the run's own country can differ from what the run reported.

## Examples

``` r
# \donttest{
# Requires codecarbon to be installed (setup_carbon_tracker()).
if (carbon_tracker_ready()) {
  run <- structure(
    list(emissions = 0.0032, energy_consumed = 0.0084, duration = 1830,
         country_iso_code = "USA"),
    class = "carbon_emissions"
  )
  emissions_on_other_grids(run)
}
# }
```
