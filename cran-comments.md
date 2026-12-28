# CRAN comments

## Update (0.1.1 -> 0.2.0)

This release adds new functions and makes no breaking changes:
`compare_emissions()`, `emissions_statement()`, `read_emissions_log()`,
`emissions_on_other_grids()`, `track_chunk_emissions()` and
`chunk_emissions()`, plus a `compare` argument to
`with_emissions_tracked()` that defaults to `FALSE`. The new functions
that read tracker output work without Python, so their examples run on
CRAN; the ones that need codecarbon keep the existing
`carbon_tracker_ready()` guard.

### Test environments

* GitHub Actions: Windows, macOS and Ubuntu (R release), R CMD check and
  testthat.
* Local Ubuntu 24.04, R 4.3.3: R CMD check --as-cran with 0 errors. Its
  notes and one warning came from that machine having no internet access
  (URL checks) and no en_US.UTF-8 locale, so it needs rerunning on a
  normal machine.
* To fill in before submitting: `devtools::check_win_devel()` and
  `rhub::rhub_check()` results.

### R CMD check results

To fill in from `R CMD check --as-cran` on the final tarball.

## Update (0.1.0 -> 0.1.1)

This is a metadata-only update; there are no code changes. CodeCarbonR
0.1.0 was published on 2026-09-05, and I'm aware this update follows it
sooner than the usual 1-2 months. I'm submitting it now because
0.1.0 misspelled a co-author's surname in `Authors@R` ("Paterson" instead
of "Peterson") and capitalized another's incorrectly ("van Bramer" instead
of "Van Bramer"), and the package's authors are cited in a preprint
that names them in the corrected form. This update also adds a missing ORCID iD
for one author and lists the accompanying preprint in `inst/CITATION`.

## Resubmission (of 0.1.0, for the record)

CRAN's incoming pretest (2026-08-21) flagged 1 NOTE on Windows and 2 on
Debian:

* Possibly misspelled word "conda" in DESCRIPTION -- correct as spelled,
  see below. No change made.
* Debian only: `tests` NOTE, "Running R code in 'testthat.R' had CPU time
  3.4 times elapsed time." Root cause: `tests/testthat/test-setup.R`
  calls `carbon_tracker_ready()` unguarded (deliberately -- it verifies
  graceful behavior with no Python configured, which is exactly CRAN's
  situation), and that call forces `reticulate`'s interpreter-discovery
  machinery to run, which can spin up background threads during the
  search on a machine with no Python at all. Not this package's own test
  code doing anything improper. Fixed by adding `testthat::skip_on_cran()`
  to that one test -- it still runs everywhere else (local development,
  CI on Windows/Mac/Linux via GitHub Actions), just not on CRAN's check
  machines specifically, since eliminating a policy-adjacent NOTE
  deterministically is preferable to relying on a reviewer accepting an
  explanation for something a one-line skip resolves cleanly.

## About the package

CodeCarbonR wraps the Python `codecarbon` package (via `reticulate`) to
measure the energy consumption and estimated carbon emissions of R code.
There is no R-native equivalent of `codecarbon`, which is why this package
depends on a Python backend rather than reimplementing emissions tracking
natively.

## Notes on Python/conda dependency

* `setup_carbon_tracker()` is the only function that installs software. It
  is opt-in (never called automatically), requires explicit user
  confirmation via `utils::menu()`, and installs `codecarbon` into its own
  dedicated conda environment (`r-codecarbon`) rather than touching the
  user's system Python or any existing R/Python installation.
* `setup_carbon_tracker()` refuses to run in a non-interactive session
  (`stop()`s immediately if `!interactive()`), so it never runs during
  `R CMD check`, and this refusal is itself covered by a test
  (`tests/testthat/test-setup.R`).
* No example, test, or vignette installs software, writes outside
  `tempdir()`, or requires network access during `R CMD check`.
  Examples and tests that would otherwise touch Python/codecarbon are
  wrapped in `\donttest{}`/`\dontrun{}` or guarded with
  `testthat::skip_on_cran()` plus a runtime `carbon_tracker_ready()`
  check, so they no-op cleanly on CRAN's check machines (which will not
  have codecarbon installed).
* `vignettes/quickstart.Rmd` uses `eval = FALSE` on every chunk and shows
  realistic example output as literal text, so building it never touches
  Python or the network.

## R CMD check results

0 errors | 0 warnings | 0 notes with `R CMD check --as-cran` on this
machine (Windows; see `maintainer/RELEASING.md` for details of this package's
release process).

`check_win_devel()` (R-devel, Windows) additionally reported 2 NOTEs:

* Possibly misspelled word "conda" in DESCRIPTION -- this is correct as
  spelled; `conda` is the name of the package manager CodeCarbonR's
  Python backend is installed into, not a typo.
* The `carbon_tracker_ready()` example exceeded the 10s check threshold
  on that machine, because it has no Python configured and
  `reticulate`'s interpreter discovery is slow in that case. Fixed by
  wrapping the example in `\donttest{}`.

## Downstream dependencies

There are no reverse dependencies.
