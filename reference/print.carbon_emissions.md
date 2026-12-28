# Print tracker output

Prints the emissions, energy, duration and how the CPU was tracked, then
what the estimate leaves out. codecarbon measures or estimates the power
of the CPU, GPU and RAM only. It doesn't model disk, network, displays
or other peripherals, and it counts cooling and other data center
overhead only when a `pue` above 1 is passed to
[`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md).
The estimate covers electricity use, not the emissions from making the
hardware.

## Usage

``` r
# S3 method for class 'carbon_emissions'
print(x, compare = FALSE, ...)
```

## Arguments

- x:

  A `carbon_emissions` object.

- compare:

  If `TRUE`, also print everyday comparisons from
  [`compare_emissions()`](https://beabock.github.io/CodeCarbonR/reference/compare_emissions.md).

- ...:

  Not used.

## Value

`x`, invisibly.
