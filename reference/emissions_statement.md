# Write a methods sentence about the energy an analysis used

Turns tracker output into a sentence or two that can go straight into
the methods or results section of a paper: the electricity used, the
estimated emissions, the runtime, the grid it was measured against, and
the versions of CodeCarbonR and codecarbon behind the numbers. It ends
with what the estimate leaves out: cooling and data center overhead
unless a `pue` above 1 was set, disk, network and other peripherals, and
the emissions from making the hardware.

## Usage

``` r
emissions_statement(x)
```

## Arguments

- x:

  Tracker output: a `carbon_emissions` object from
  [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md),
  the result of
  [`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md),
  or an emissions log from
  [`read_emissions_log()`](https://beabock.github.io/CodeCarbonR/reference/read_emissions_log.md),
  whose runs are added up.

## Value

An `emissions_statement`: a character string that prints as wrapped
text. Use [`as.character()`](https://rdrr.io/r/base/character.html) to
get the plain string.

## Examples

``` r
run <- structure(
  list(
    emissions = 0.0032, energy_consumed = 0.0084, duration = 1830,
    country_iso_code = "USA", country_name = "United States",
    codecarbon_version = "3.3.0", cpu_tracking = "estimated (CPU load x TDP)"
  ),
  class = "carbon_emissions"
)
emissions_statement(run)
#> Running this analysis used 8.4 Wh of electricity and emitted an
#> estimated 3.2 g CO2e over 30 minutes, based on the average carbon
#> intensity of the United States electricity grid. Energy use and
#> emissions were measured with CodeCarbonR 0.2.0 (codecarbon 3.3.0). CPU
#> power was estimated from CPU load and the processor's rated power (TDP)
#> rather than measured directly. The estimate does not include cooling
#> and data center overhead, disk, network, displays or other peripherals,
#> or emissions from making the hardware.
```
