# Package index

## Setup

Install the Python backend once per machine, and check it’s ready

- [`setup_carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/setup_carbon_tracker.md)
  : Install codecarbon into a dedicated conda environment
- [`carbon_tracker_ready()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker_ready.md)
  : Check whether codecarbon is installed and importable

## Track emissions

Measure a block of code, or a longer-running/multi-phase session

- [`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md)
  : Track emissions for a single block of code
- [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md)
  : Create a carbon emissions tracker
- [`track_chunk_emissions()`](https://beabock.github.io/CodeCarbonR/reference/track_chunk_emissions.md)
  : Track the emissions of R Markdown and Quarto chunks
- [`chunk_emissions()`](https://beabock.github.io/CodeCarbonR/reference/chunk_emissions.md)
  : Emissions of the chunks measured so far

## Report and put results in context

Write up results, compare them with everyday things and other grids

- [`emissions_statement()`](https://beabock.github.io/CodeCarbonR/reference/emissions_statement.md)
  : Write a methods sentence about the energy an analysis used
- [`read_emissions_log()`](https://beabock.github.io/CodeCarbonR/reference/read_emissions_log.md)
  : Read a tracker's run log
- [`compare_emissions()`](https://beabock.github.io/CodeCarbonR/reference/compare_emissions.md)
  : Compare emissions with everyday things
- [`emissions_on_other_grids()`](https://beabock.github.io/CodeCarbonR/reference/emissions_on_other_grids.md)
  : See what the same run would emit on other grids

## Reference data

- [`list_carbon_tracker_countries()`](https://beabock.github.io/CodeCarbonR/reference/list_carbon_tracker_countries.md)
  : List supported country codes for carbon intensity lookup
