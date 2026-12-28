# CodeCarbonR <img src="man/figures/logo.png" align="right" height="139" alt="CodeCarbonR hex logo: a leaf between code braces" />

<!-- badges: start -->
[![CRAN status](https://www.r-pkg.org/badges/version/CodeCarbonR)](https://CRAN.R-project.org/package=CodeCarbonR)
[![R-CMD-check](https://github.com/beabock/CodeCarbonR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/beabock/CodeCarbonR/actions/workflows/R-CMD-check.yaml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/beabock/CodeCarbonR/blob/main/LICENSE.md)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.22049425.svg)](https://doi.org/10.5281/zenodo.22049425)
<!-- badges: end -->

Only 1.9% of papers published in the journal *Environmental Data Science*
report the carbon footprint of their own computational methods. Python has
[codecarbon](https://github.com/mlco2/codecarbon) and a handful of other
tools for closing that gap; R didn't have one. CodeCarbonR wraps
codecarbon via [reticulate](https://rstudio.github.io/reticulate/) so R
users can track the energy consumption and estimated carbon emissions of
their own code in a couple of lines, with the same rigor.

<img src="man/figures/validation-plot.png" alt="Bar chart comparing R and Python wall-clock duration across six paired validation workloads" width="100%" />

## Installation

Install the released version from CRAN:

```r
install.packages("CodeCarbonR")
```

`compare_emissions()`, `emissions_statement()` and the other reporting
functions are new in version 0.2.0. If CRAN still lists 0.1.1, install the
development version from GitHub:

```r
# install.packages("pak")
pak::pak("beabock/CodeCarbonR")
```

## Setup

codecarbon runs in a dedicated conda environment, installed on first use:

```r
library(CodeCarbonR)
setup_carbon_tracker()
```

This installs Miniconda if needed, creates a conda environment named
`r-codecarbon`, and installs codecarbon into it. Nothing is installed
without confirmation.

## Usage

```r
result <- with_emissions_tracked(
  {
    Sys.sleep(2)
    sum(1:1e7)
  },
  country_iso_code = "USA"
)

result
#> Carbon emissions: 4.26e-06 kg CO2e
#> Energy consumed:  1.15e-05 kWh
#> Duration:         2.1 s
#> CPU tracking:     estimated (CPU load x TDP)
#> Not included:     cooling and data center overhead (PUE); disk, network,
#>                   displays and other peripherals; emissions from making the
#>                   hardware

result$result
#> [1] 50000005000000
```

`country_iso_code` is required, since codecarbon silently falls back to a
world-average carbon intensity if it's left unset. Call
`list_carbon_tracker_countries()` for the supported codes.

To put a result in everyday terms, pass it to `compare_emissions()`. It
also takes a plain number, in kg unless you say otherwise:

```r
compare_emissions(0.91, unit = "g")
#> 0.91 g CO2e is about the same as:
#>   12 feet driven in a typical gasoline car
#>   7.3% of one smartphone charge
#>   14 minutes of a 10 W LED bulb on the average US grid
#>   1.5 minutes of streaming video
#>   8 minutes of CO2 uptake by one young city tree
#>   6 seconds of electricity for an average US home
```

Or ask for them up front with `with_emissions_tracked(..., compare = TRUE)`,
which prints the comparisons under the emissions summary.

To report a result in a paper, `emissions_statement()` writes the sentence
for you:

```r
emissions_statement(result)
#> Running this analysis used 0.012 Wh of electricity and emitted an
#> estimated 4.3 mg CO2e over 2.1 seconds, based on the average carbon
#> intensity of the United States electricity grid. Energy use and
#> emissions were measured with CodeCarbonR 0.2.0 (codecarbon 3.3.0). The
#> estimate does not include cooling and data center overhead, disk,
#> network, displays or other peripherals, or emissions from making the
#> hardware.
```

`emissions_on_other_grids()` shows what the same run would emit elsewhere,
`read_emissions_log()` reads every run a tracker has logged, and
`track_chunk_emissions()` measures chunks in R Markdown and Quarto
documents.

For longer-running or multi-step tracking, use `carbon_tracker()` directly:

```r
tracker <- carbon_tracker(country_iso_code = "USA")
tracker$start()
# ... code to measure ...
tracker$stop()
```

## CPU tracking accuracy

codecarbon measures CPU power directly via RAPL on Linux (when readable
without root) and via Intel Power Gadget on Windows and Intel Macs. Power
Gadget was discontinued by Intel in December 2023 and is no longer
downloadable, so on most current Windows machines codecarbon falls back to
an estimate based on CPU load and the CPU's rated TDP rather than a real
measurement. `carbon_emissions` objects report which mode was actually used
via `cpu_tracking`, so this is visible at a glance rather than silently
assumed.

## Learn more

To get a rough number before you run anything, the
[energy calculator](https://beabock.github.io/CodeCarbonR/calculator/)
estimates energy use and emissions from hardware, runtime and location
using codecarbon's method.

The [quickstart vignette](https://beabock.github.io/CodeCarbonR/articles/quickstart.html)
is a five-minute walkthrough covering setup, tracking a block of code, and
reading the result. See [`comparison/coverage_matrix.md`](https://github.com/beabock/CodeCarbonR/blob/main/comparison/coverage_matrix.md)
in the repository for what's been validated against codecarbon directly, on which platforms.

## Citation

The paper this package accompanies is available as a preprint:

Bock, B., Van Bramer, D., & Peterson, R. (2026). *Environmental Footprint
Reporting as a Performance Metric in Environmental Data Science*. Cambridge
Open Engage. [doi:10.33774/coe-2026-v69v8](https://doi.org/10.33774/coe-2026-v69v8)

To cite the software itself, use `citation("CodeCarbonR")` in R or the
"Cite this repository" button on GitHub.
