fake_run <- function(...) {
  structure(
    utils::modifyList(list(
      emissions = 0.0032, energy_consumed = 0.0084, duration = 1830,
      country_iso_code = "USA", country_name = "United States",
      codecarbon_version = "3.3.0", cpu_tracking = "estimated (CPU load x TDP)"
    ), list(...)),
    class = "carbon_emissions"
  )
}

write_log <- function() {
  path <- tempfile(fileext = ".csv")
  utils::write.csv(
    data.frame(
      timestamp = c("2026-12-28T10:00:00", "2026-12-28T10:05:00"),
      project_name = c("prepare", "fit"),
      duration = c(120, 1800),
      emissions = c(0.0004, 0.0061),
      energy_consumed = c(0.001, 0.016),
      country_iso_code = "USA",
      country_name = "United States",
      codecarbon_version = "3.3.0"
    ),
    path,
    row.names = FALSE
  )
  path
}

test_that("emissions_statement describes a single run", {
  text <- as.character(emissions_statement(fake_run()))
  expect_match(text, "used 8.4 Wh of electricity and emitted an estimated 3.2 g CO2e over 30 minutes", fixed = TRUE)
  expect_match(text, "United States electricity grid", fixed = TRUE)
  expect_match(text, "(codecarbon 3.3.0)", fixed = TRUE)
  expect_match(text, "CPU power was estimated", fixed = TRUE)
  expect_match(text, "The estimate does not include cooling and data center overhead, disk, network, displays or other peripherals, or emissions from making the hardware.", fixed = TRUE)
  expect_output(print(emissions_statement(fake_run())), "Running this analysis")
})

test_that("emissions_statement leaves out what it doesn't know", {
  text <- as.character(emissions_statement(fake_run(
    country_name = NA, codecarbon_version = NA, cpu_tracking = "measured - RAPL"
  )))
  expect_false(grepl("grid", text))
  expect_false(grepl("codecarbon ", text))
  expect_false(grepl("estimated from CPU load", text))
  expect_error(emissions_statement(1), "must be tracker output")
})

test_that("read_emissions_log reads a file or a folder and adds runs up", {
  path <- write_log()
  runs <- read_emissions_log(path)
  expect_s3_class(runs, "emissions_log")
  expect_equal(nrow(runs), 2)
  expect_output(print(runs), "Emissions log: 2 runs, 6.5 g CO2e, 17 Wh, 32 minutes")
  expect_equal(attr(compare_emissions(runs), "kg_co2e"), 0.0065)
  expect_match(as.character(emissions_statement(runs)), "(2 tracked runs)", fixed = TRUE)

  folder <- tempfile()
  dir.create(folder)
  file.copy(path, file.path(folder, "emissions.csv"))
  expect_equal(nrow(read_emissions_log(folder)), 2)
})

test_that("read_emissions_log explains a wrong file", {
  expect_error(read_emissions_log(tempfile()), "No emissions log found")
  path <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(a = 1), path, row.names = FALSE)
  expect_error(read_emissions_log(path), "doesn't look like a codecarbon log")
})

test_that("emissions_on_other_grids rescales the measured energy", {
  local_mocked_bindings(grid_intensities = function() {
    data.frame(
      country_iso_code = c("NOR", "USA", "IND", "ATA"),
      country_name = c("Norway", "United States", "India", "Antarctica"),
      carbon_intensity = c(28, 384, 670, NA),
      stringsAsFactors = FALSE
    )
  })
  out <- emissions_on_other_grids(fake_run(), countries = c("IND", "NOR"))
  expect_equal(out$country_iso_code, c("NOR", "USA", "IND"))
  expect_equal(out$emissions, 0.0084 * c(28, 384, 670) / 1000)
  expect_equal(out$this_run, c(FALSE, TRUE, FALSE))
  expect_output(print(out), "United States +384 g/kWh +3.2 g CO2e  \\(this run\\)")
  expect_error(emissions_on_other_grids(fake_run(), countries = "XXX"), "Not in codecarbon's grid data: XXX")
  expect_error(emissions_on_other_grids(fake_run(), countries = "ATA"), "Not in codecarbon's grid data: ATA")
  expect_true(is.na(intensity_or_na(list(country_name = "Antarctica"))))
})

test_that("the chunk hook measures marked chunks", {
  skip_if_not_installed("knitr")
  on.exit(knitr::knit_hooks$restore(), add = TRUE)
  fake_tracker <- list(start = function() invisible(NULL), stop = function() fake_run())
  local_mocked_bindings(new_chunk_tracker = function(...) fake_tracker)

  track_chunk_emissions(country_iso_code = "USA")
  hook <- knitr::knit_hooks$get("track_emissions")
  expect_null(hook(TRUE, list(label = "skip", track_emissions = FALSE)))
  hook(TRUE, list(label = "fit", track_emissions = TRUE))
  note <- hook(FALSE, list(label = "fit", track_emissions = TRUE))
  expect_match(note, "Energy for this chunk: 8.4 Wh, 3.2 g CO2e, over 30 minutes.", fixed = TRUE)

  runs <- chunk_emissions()
  expect_s3_class(runs, "emissions_log")
  expect_equal(runs$chunk, "fit")
  expect_equal(runs$emissions, 0.0032)
})
