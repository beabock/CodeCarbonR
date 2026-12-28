# Compare emissions with everyday things

Puts an amount of CO2 equivalent next to everyday things, such as
distance driven, smartphone charges or minutes of streaming video. The
units grow with the number (feet to miles, seconds to years), and
comparisons that would be a tiny fraction are left out. These are the
same comparisons as on the package website's energy calculator.

## Usage

``` r
compare_emissions(x, unit = c("kg", "g", "mg", "t"))
```

## Arguments

- x:

  Emissions to compare: a single number, a `carbon_emissions` object
  from
  [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md),
  the result of
  [`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md),
  or an emissions log from
  [`read_emissions_log()`](https://beabock.github.io/CodeCarbonR/reference/read_emissions_log.md),
  whose runs are added up.

- unit:

  Unit of `x` when it is a number: `"kg"` (the default, which is what
  codecarbon reports), `"g"`, `"mg"` or `"t"` (metric tonnes). Tracker
  output is always in kg, so `unit` is ignored for it.

## Value

An `emissions_comparison` data frame with one row per comparison and the
columns `comparison`, `value`, `unit` and `description`. The amount
compared, in kg CO2e, is kept in the `kg_co2e` attribute.

## Details

Factors, from the US EPA Greenhouse Gas Equivalencies Calculator unless
noted:

- Driving: 393 g CO2e per mile in an average gasoline passenger vehicle.

- Gasoline: 8,887 g CO2 per gallon burned.

- Smartphone: 12.4 g CO2 per full charge.

- LED bulb: a 10 W bulb on the average US grid, 394 g CO2 per kWh (eGRID
  2022).

- US home: 4,798 kg CO2 for a year of an average home's electricity.

- Tree: 60 kg CO2 taken up per year by one urban tree seedling, averaged
  over its first 10 years.

- Streaming video: 36 g CO2 per hour, the IEA's 2019 global average.

- Beef from beef-herd cattle (99.48 kg CO2e per kg) and dark chocolate
  (46.65 kg CO2e per kg): mean lifecycle emissions from Poore and
  Nemecek (2018).

Some factors count CO2 only and others CO2 equivalent; at this scale the
difference is small. The comparisons are for a sense of scale, not for
reporting.

## References

US EPA, Greenhouse Gas Equivalencies Calculator: Calculations and
References.
<https://www.epa.gov/energy/ghg-equivalencies-calculator-calculations-and-references>

IEA (2020). The carbon footprint of streaming video: fact-checking the
headlines.
<https://www.iea.org/commentaries/the-carbon-footprint-of-streaming-video-fact-checking-the-headlines>

Poore, J. and Nemecek, T. (2018). Reducing food's environmental impacts
through producers and consumers. Science 360: 987 to 992.
[doi:10.1126/science.aaq0216](https://doi.org/10.1126/science.aaq0216)

## Examples

``` r
compare_emissions(0.91, unit = "g")
#> 0.91 g CO2e is about the same as:
#>   12 feet driven in a typical gasoline car
#>   7.3% of one smartphone charge
#>   14 minutes of a 10 W LED bulb on the average US grid
#>   1.5 minutes of streaming video
#>   8 minutes of CO2 uptake by one young city tree
#>   6 seconds of electricity for an average US home
compare_emissions(9.1e-4)
#> 0.91 g CO2e is about the same as:
#>   12 feet driven in a typical gasoline car
#>   7.3% of one smartphone charge
#>   14 minutes of a 10 W LED bulb on the average US grid
#>   1.5 minutes of streaming video
#>   8 minutes of CO2 uptake by one young city tree
#>   6 seconds of electricity for an average US home
compare_emissions(1, unit = "t")
#> 1 tonne CO2e is about the same as:
#>   2,545 miles driven in a typical gasoline car
#>   80,645 smartphone charges
#>   29 years of a 10 W LED bulb on the average US grid
#>   3.2 years of streaming video
#>   17 years of CO2 uptake by one young city tree
#>   76 days of electricity for an average US home
#>   113 gallons of gasoline burned
#>   44 half-pound beef steaks from beef-herd cattle
#>   214 dark chocolate bars of 100 g each
```
