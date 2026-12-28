# Changelog

## CodeCarbonR (development version)

- New
  [`compare_emissions()`](https://beabock.github.io/CodeCarbonR/reference/compare_emissions.md)
  puts an amount of CO2e next to everyday things, such as miles driven,
  smartphone charges and minutes of streaming video. It takes a number
  in mg, g, kg or tonnes, or tracker output directly. Factors come from
  the US EPA Greenhouse Gas Equivalencies Calculator, the IEA and Poore
  and Nemecek (2018).
- [`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md)
  gains `compare = TRUE`, which prints the same everyday comparisons
  under the emissions summary. Tracker output from `$stop()` can show
  them with `print(x, compare = TRUE)`. Default output is unchanged.
- The website’s energy calculator has a matching box for comparing any
  CO2e amount.

## CodeCarbonR 0.1.1

CRAN release: 2026-09-21

- Corrected author metadata: fixed the spelling of Rachel Peterson’s
  surname and the capitalization of Dylan Van Bramer’s, and added
  Rachel’s ORCID iD.
- `citation("CodeCarbonR")` now also lists the accompanying preprint
  (Bock, Van Bramer & Peterson, 2026, <doi:10.33774/coe-2026-v69v8>).
- No functional changes to the package.

## CodeCarbonR 0.1.0

CRAN release: 2026-09-05

### New features

- [`setup_carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/setup_carbon_tracker.md)
  installs codecarbon into a dedicated `r-codecarbon` conda environment,
  with confirmation.
- [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md)
  wraps a codecarbon `OfflineEmissionsTracker` with
  `$start()`/`$stop()`/`$flush()` methods.
- [`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md)
  measures a single block of code in one call.
- [`list_carbon_tracker_countries()`](https://beabock.github.io/CodeCarbonR/reference/list_carbon_tracker_countries.md)
  lists supported `country_iso_code` values.
- [`carbon_tracker_ready()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker_ready.md)
  checks whether codecarbon is installed and importable.

### Fixes

- [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md)/[`with_emissions_tracked()`](https://beabock.github.io/CodeCarbonR/reference/with_emissions_tracked.md)
  now create `output_dir` if it doesn’t already exist, instead of
  crashing at `$stop()` after the tracked code has already run.

### codecarbon version compatibility

[`setup_carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/setup_carbon_tracker.md)
installs codecarbon `>= 2.2.2` – a floor, not an exact pin (see
[`?setup_carbon_tracker`](https://beabock.github.io/CodeCarbonR/reference/setup_carbon_tracker.md)
for why). Versions actually validated against so far:

- **2.2.2** – full local validation, Windows (comparison cases 01-06
  rendered end to end; `tests/testthat/test-tracker.R`’s tracker-restart
  regression test confirmed against this version directly).
- **3.3.0** – validated via GitHub Actions CI (Windows/Mac/Linux,
  `R CMD check` + `testthat`), and directly against the tracker-restart
  behavior in an isolated environment. Tracker-restart behavior differs
  from 2.2.2 (see Known limitations below) but CodeCarbonR’s own tests
  pass against both.

If you validate against a different version (e.g. a Monsoon HPC run),
add it to this list rather than replacing what’s here – the point is an
honest record of what’s actually been checked, not just the most recent.

### Known limitations

- Restarting a single
  [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md)
  instance (`$start()` after a prior `$stop()`) does not produce an
  independent measurement for the new phase – codecarbon’s underlying
  tracker never resets its internal clock on
  [`stop()`](https://rdrr.io/r/base/stop.html). What that produces
  downstream is codecarbon-version- dependent (frozen stale reading on
  2.2.2, inflated cumulative reading on 3.3.0 – see the “codecarbon
  version compatibility” section above), but it’s never a clean isolated
  measurement either way. Use a separate
  [`carbon_tracker()`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md)
  per phase instead. See
  [`?carbon_tracker`](https://beabock.github.io/CodeCarbonR/reference/carbon_tracker.md).
- GPU tracking (`comparison/07_gpu_neural_net`) is implemented but not
  yet validated on real GPU hardware.
- macOS/Apple Silicon and Linux: the package itself installs and passes
  `R CMD check`/`testthat` on both via GitHub Actions CI, but the
  comparison suite (cases 01-06) has only been rendered end to end on
  Windows so far. CI passing is a package-level signal, not evidence
  that the comparison suite’s accuracy validation holds on those
  platforms – don’t cite this as cross-platform accuracy validation
  without an actual comparison-suite render on Mac/Linux.

See `comparison/coverage_matrix.md` for full validation status per test
case and platform.
