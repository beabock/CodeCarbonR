# CodeCarbonR 0.2.0

- Added Dylan Van Bramer's ORCID iD to the package and citation metadata.
- New `compare_emissions()` puts an amount of CO2e next to everyday
  things, such as miles driven, smartphone charges and minutes of
  streaming video. It takes a number in mg, g, kg or tonnes, or tracker
  output directly. Factors come from the US EPA Greenhouse Gas
  Equivalencies Calculator, the IEA and Poore and Nemecek (2018).
- `with_emissions_tracked()` gains `compare = TRUE`, which prints the
  same everyday comparisons under the emissions summary. Tracker output
  from `$stop()` can show them with `print(x, compare = TRUE)`. Default
  output is unchanged.
- New `emissions_statement()` writes a sentence for a paper's methods or
  results: electricity used, estimated emissions, runtime, grid, and the
  CodeCarbonR and codecarbon versions.
- New `read_emissions_log()` reads a tracker's `emissions.csv` as a data
  frame and prints the totals across runs. `compare_emissions()` and
  `emissions_statement()` accept it.
- New `emissions_on_other_grids()` shows what a run's measured
  electricity would emit on other countries' grids.
- New `track_chunk_emissions()` measures R Markdown and Quarto chunks
  marked `track_emissions = TRUE` (or every chunk), and
  `chunk_emissions()` collects the results.
- Printed tracker output and `emissions_statement()` now say what the
  estimate leaves out: cooling and data center overhead (unless a `pue`
  above 1 is set), disk, network, displays and other peripherals, and the
  emissions from making the hardware. Tracker output also keeps this in
  `$not_included`.
- The website's energy calculator has a matching box for comparing any
  CO2e amount.

# CodeCarbonR 0.1.1

- Corrected author metadata: fixed the spelling of Rachel Peterson's
  surname and the capitalization of Dylan Van Bramer's, and added Rachel's
  ORCID iD.
- `citation("CodeCarbonR")` now also lists the accompanying preprint
  (Bock, Van Bramer & Peterson, 2026, [doi:10.33774/coe-2026-v69v8](https://doi.org/10.33774/coe-2026-v69v8)).
- No functional changes to the package.

# CodeCarbonR 0.1.0

## New features

- `setup_carbon_tracker()` installs codecarbon into a dedicated
  `r-codecarbon` conda environment, with confirmation.
- `carbon_tracker()` wraps a codecarbon `OfflineEmissionsTracker` with
  `$start()`/`$stop()`/`$flush()` methods.
- `with_emissions_tracked()` measures a single block of code in one call.
- `list_carbon_tracker_countries()` lists supported `country_iso_code`
  values.
- `carbon_tracker_ready()` checks whether codecarbon is installed and
  importable.

## Fixes

- `carbon_tracker()`/`with_emissions_tracked()` now create `output_dir`
  if it doesn't already exist, instead of crashing at `$stop()` after the
  tracked code has already run.

## codecarbon version compatibility

`setup_carbon_tracker()` installs codecarbon `>= 2.2.2`, a floor rather
than an exact pin (see `?setup_carbon_tracker` for why). Versions actually
validated against so far:

- **2.2.2:** full local validation, Windows (comparison cases 01-06
  rendered end to end; `tests/testthat/test-tracker.R`'s tracker-restart
  regression test confirmed against this version directly).
- **3.3.0:** validated via GitHub Actions CI (Windows/Mac/Linux,
  `R CMD check` + `testthat`), and directly against the tracker-restart
  behavior in an isolated environment. Tracker-restart behavior differs
  from 2.2.2 (see Known limitations below) but CodeCarbonR's own tests
  pass against both.

## Known limitations

- Restarting a single `carbon_tracker()` instance (`$start()` after a
  prior `$stop()`) does not produce an independent measurement for the
  new phase, because codecarbon's underlying tracker never resets its
  internal clock on `stop()`. What that produces depends on the codecarbon
  version (a frozen stale reading on 2.2.2, an inflated cumulative reading
  on 3.3.0; see "codecarbon version compatibility" above), but
  it's never a clean isolated measurement either way. Use a separate
  `carbon_tracker()` per phase instead. See `?carbon_tracker`.
- GPU tracking (`comparison/07_gpu_neural_net`) is implemented but not
  yet validated on real GPU hardware.
- macOS/Apple Silicon and Linux: the package itself installs and passes
  `R CMD check`/`testthat` on both via GitHub Actions CI, but the
  comparison suite (cases 01-06) has only been rendered end to end on
  Windows so far. CI passing is a package-level signal, not evidence
  that the comparison suite's accuracy validation holds on those
  platforms. It shouldn't be cited as cross-platform accuracy validation
  until the comparison suite has been rendered on Mac and Linux.

See [`comparison/coverage_matrix.md`](https://github.com/beabock/CodeCarbonR/blob/main/comparison/coverage_matrix.md)
for full validation status per test case and platform.
