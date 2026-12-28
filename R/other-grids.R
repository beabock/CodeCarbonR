#' See what the same run would emit on other grids
#'
#' Keeps the electricity a run measured and multiplies it by the average
#' carbon intensity of other countries' grids, from the data bundled with
#' codecarbon. Where an analysis runs can matter as much as how long it
#' runs; this shows by how much.
#'
#' @param x Tracker output: a `carbon_emissions` object, the result of
#'   [with_emissions_tracked()], or an emissions log from
#'   [read_emissions_log()].
#' @param countries 3-letter ISO codes to compare. The run's own country is
#'   added if it isn't listed. Call [list_carbon_tracker_countries()] for
#'   the supported codes.
#' @return An `emissions_by_grid` data frame, lowest emissions first, with
#'   `country_iso_code`, `country_name`, `carbon_intensity` (g CO2e per kWh),
#'   `emissions` (kg CO2e) and `this_run` (`TRUE` for the run's own country).
#' @details
#' These are national annual averages. codecarbon itself uses state or
#' province data in the US, Canada and a few other countries, so the row
#' for the run's own country can differ from what the run reported.
#' @examples
#' \donttest{
#' # Requires codecarbon to be installed (setup_carbon_tracker()).
#' if (carbon_tracker_ready()) {
#'   run <- structure(
#'     list(emissions = 0.0032, energy_consumed = 0.0084, duration = 1830,
#'          country_iso_code = "USA"),
#'     class = "carbon_emissions"
#'   )
#'   emissions_on_other_grids(run)
#' }
#' }
#' @export
emissions_on_other_grids <- function(x, countries = c("NOR", "FRA", "SWE", "BRA", "GBR", "USA", "CHN", "IND", "ZAF")) {
  totals <- emissions_totals(x)
  grids <- grid_intensities()
  own <- totals$country_iso_code
  wanted <- unique(c(countries, if (!is.na(own)) own))
  unknown <- setdiff(wanted, grids$country_iso_code[!is.na(grids$carbon_intensity)])
  if (length(unknown) > 0) {
    stop(
      "Not in codecarbon's grid data: ", paste(unknown, collapse = ", "),
      ". Call list_carbon_tracker_countries() for the supported codes.",
      call. = FALSE
    )
  }
  out <- grids[match(wanted, grids$country_iso_code), ]
  out$emissions <- totals$kwh * out$carbon_intensity / 1000
  out$this_run <- !is.na(own) & out$country_iso_code == own
  out <- out[order(out$emissions), ]
  rownames(out) <- NULL
  structure(out, class = c("emissions_by_grid", "data.frame"), kwh = totals$kwh)
}

grid_intensities <- function() {
  ensure_codecarbon_available()
  data_source <- reticulate::import("codecarbon.input")$DataSource()
  energy_mix <- reticulate::py_to_r(data_source$get_global_energy_mix_data())
  data.frame(
    country_iso_code = names(energy_mix),
    country_name = vapply(energy_mix, function(x) x$country_name, character(1)),
    carbon_intensity = vapply(energy_mix, intensity_or_na, numeric(1)),
    row.names = NULL,
    stringsAsFactors = FALSE
  )
}

intensity_or_na <- function(country) {
  if (is.null(country$carbon_intensity)) NA_real_ else as.numeric(country$carbon_intensity)
}

#' @export
print.emissions_by_grid <- function(x, ...) {
  cat("The same ", format_energy(attr(x, "kwh")), " of electricity on other grids:\n", sep = "")
  width <- max(nchar(x$country_name))
  lines <- sprintf(
    "  %-*s %5.0f g/kWh  %s CO2e%s",
    width, x$country_name, x$carbon_intensity,
    vapply(x$emissions, format_kg, character(1)),
    ifelse(x$this_run, "  (this run)", "")
  )
  cat(lines, sep = "\n")
  invisible(x)
}
