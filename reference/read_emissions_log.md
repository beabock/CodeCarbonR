# Read a tracker's run log

Every `$stop()` appends one row to an `emissions.csv` file in the
tracker's `output_dir`. This reads that file as a data frame, one row
per tracked run, so phases can be compared or added up. Printing it
shows the totals first.

## Usage

``` r
read_emissions_log(path = ".")
```

## Arguments

- path:

  Path to an `emissions.csv` file, or to the folder that holds one.
  Defaults to the working directory, where trackers write unless given
  an `output_dir`.

## Value

An `emissions_log` data frame with codecarbon's columns, including
`timestamp`, `project_name`, `duration` (seconds), `energy_consumed`
(kWh) and `emissions` (kg CO2e). It can be passed to
[`compare_emissions()`](https://beabock.github.io/CodeCarbonR/reference/compare_emissions.md)
and
[`emissions_statement()`](https://beabock.github.io/CodeCarbonR/reference/emissions_statement.md),
which use the totals.

## Examples

``` r
log_file <- tempfile(fileext = ".csv")
write.csv(
  data.frame(
    timestamp = c("2026-12-28T10:00:00", "2026-12-28T10:05:00"),
    project_name = c("prepare", "fit"),
    duration = c(120, 1800),
    emissions = c(0.0004, 0.0061),
    energy_consumed = c(0.001, 0.016),
    country_iso_code = "USA",
    country_name = "United States"
  ),
  log_file,
  row.names = FALSE
)
runs <- read_emissions_log(log_file)
runs
#> Emissions log: 2 runs, 6.5 g CO2e, 17 Wh, 32 minutes
#> 
#>            timestamp project_name duration energy_consumed emissions
#>  2026-12-28T10:00:00      prepare      120           0.001    0.0004
#>  2026-12-28T10:05:00          fit     1800           0.016    0.0061
compare_emissions(runs)
#> 6.5 g CO2e is about the same as:
#>   87 feet driven in a typical gasoline car
#>   52% of one smartphone charge
#>   1.6 hours of a 10 W LED bulb on the average US grid
#>   11 minutes of streaming video
#>   57 minutes of CO2 uptake by one young city tree
#>   43 seconds of electricity for an average US home
#>   0.56 teaspoons of gasoline burned
```
