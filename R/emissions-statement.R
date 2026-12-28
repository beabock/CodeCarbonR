#' Write a methods sentence about the energy an analysis used
#'
#' Turns tracker output into a sentence or two that can go straight into
#' the methods or results section of a paper: the electricity used, the
#' estimated emissions, the runtime, the grid it was measured against, and
#' the versions of CodeCarbonR and codecarbon behind the numbers. It ends
#' with what the estimate leaves out: cooling and data center overhead
#' unless a `pue` above 1 was set, disk, network and other peripherals, and
#' the emissions from making the hardware.
#'
#' @param x Tracker output: a `carbon_emissions` object from
#'   [carbon_tracker()], the result of [with_emissions_tracked()], or an
#'   emissions log from [read_emissions_log()], whose runs are added up.
#' @return An `emissions_statement`: a character string that prints as
#'   wrapped text. Use `as.character()` to get the plain string.
#' @examples
#' run <- structure(
#'   list(
#'     emissions = 0.0032, energy_consumed = 0.0084, duration = 1830,
#'     country_iso_code = "USA", country_name = "United States",
#'     codecarbon_version = "3.3.0", cpu_tracking = "estimated (CPU load x TDP)"
#'   ),
#'   class = "carbon_emissions"
#' )
#' emissions_statement(run)
#' @export
emissions_statement <- function(x) {
  totals <- emissions_totals(x)
  runs <- if (totals$runs > 1) paste0(" (", totals$runs, " tracked runs)") else ""
  grid <- if (is.na(totals$country_name)) {
    ""
  } else {
    paste0(", based on the average carbon intensity of the ", totals$country_name, " electricity grid")
  }
  versions <- paste0("CodeCarbonR ", utils::packageVersion("CodeCarbonR"))
  if (!is.na(totals$codecarbon_version)) {
    versions <- paste0(versions, " (codecarbon ", totals$codecarbon_version, ")")
  }
  text <- paste0(
    "Running this analysis", runs, " used ", format_energy(totals$kwh),
    " of electricity and emitted an estimated ", format_kg(totals$kg),
    " CO2e over ", format_duration(totals$duration), grid,
    ". Energy use and emissions were measured with ", versions, "."
  )
  if (!is.na(totals$cpu_tracking) && startsWith(totals$cpu_tracking, "estimated")) {
    text <- paste(
      text,
      "CPU power was estimated from CPU load and the processor's rated power (TDP) rather than measured directly."
    )
  }
  text <- paste(text, excluded_sentence(not_included(totals$pue)))
  structure(text, class = "emissions_statement")
}

excluded_sentence <- function(items) {
  items <- sub(" (PUE)", "", items, fixed = TRUE)
  items <- sub("disk, network, displays and other peripherals", "disk, network, displays or other peripherals", items, fixed = TRUE)
  listed <- if (length(items) == 1) {
    items
  } else {
    paste0(paste(items[-length(items)], collapse = ", "), ", or ", items[length(items)])
  }
  paste0("The estimate does not include ", listed, ".")
}

#' @export
print.emissions_statement <- function(x, ...) {
  writeLines(strwrap(unclass(x)))
  invisible(x)
}

#' @export
as.character.emissions_statement <- function(x, ...) {
  unclass(x)
}
