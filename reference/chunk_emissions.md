# Emissions of the chunks measured so far

Emissions of the chunks measured so far

## Usage

``` r
chunk_emissions()
```

## Value

A data frame with one row per measured chunk: `chunk` (its label),
`duration` (seconds), `energy_consumed` (kWh) and `emissions` (kg CO2e).
It has the class `emissions_log`, so it prints with totals and can be
passed to
[`compare_emissions()`](https://beabock.github.io/CodeCarbonR/reference/compare_emissions.md)
and
[`emissions_statement()`](https://beabock.github.io/CodeCarbonR/reference/emissions_statement.md).

## See also

[`track_chunk_emissions()`](https://beabock.github.io/CodeCarbonR/reference/track_chunk_emissions.md)
