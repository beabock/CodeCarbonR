#' Read a tracker's run log
#'
#' Every `$stop()` appends one row to an `emissions.csv` file in the
#' tracker's `output_dir`. This reads that file as a data frame, one row
#' per tracked run, so phases can be compared or added up. Printing it shows
#' the totals first.
#'
#' @param path Path to an `emissions.csv` file, or to the folder that holds
#'   one. Defaults to the working directory, where trackers write unless
#'   given an `output_dir`.
#' @return An `emissions_log` data frame with codecarbon's columns,
#'   including `timestamp`, `project_name`, `duration` (seconds),
#'   `energy_consumed` (kWh) and `emissions` (kg CO2e). It can be passed to
#'   [compare_emissions()] and [emissions_statement()], which use the totals.
#' @examples
#' log_file <- tempfile(fileext = ".csv")
#' write.csv(
#'   data.frame(
#'     timestamp = c("2026-12-28T10:00:00", "2026-12-28T10:05:00"),
#'     project_name = c("prepare", "fit"),
#'     duration = c(120, 1800),
#'     emissions = c(0.0004, 0.0061),
#'     energy_consumed = c(0.001, 0.016),
#'     country_iso_code = "USA",
#'     country_name = "United States"
#'   ),
#'   log_file,
#'   row.names = FALSE
#' )
#' runs <- read_emissions_log(log_file)
#' runs
#' compare_emissions(runs)
#' @export
read_emissions_log <- function(path = ".") {
  if (dir.exists(path)) {
    path <- file.path(path, "emissions.csv")
  }
  if (!file.exists(path)) {
    stop("No emissions log found at ", path, ".", call. = FALSE)
  }
  log <- utils::read.csv(path, stringsAsFactors = FALSE)
  missing <- setdiff(c("duration", "emissions", "energy_consumed"), names(log))
  if (length(missing) > 0) {
    stop(
      path, " doesn't look like a codecarbon log: it has no ",
      paste(missing, collapse = ", "), " column.",
      call. = FALSE
    )
  }
  structure(log, class = c("emissions_log", "data.frame"))
}

#' @export
print.emissions_log <- function(x, ...) {
  totals <- emissions_totals(x)
  cat(
    "Emissions log: ", totals$runs, if (totals$runs == 1) " run, " else " runs, ",
    format_kg(totals$kg), " CO2e, ", format_energy(totals$kwh), ", ",
    format_duration(totals$duration), "\n\n",
    sep = ""
  )
  columns <- intersect(
    c("timestamp", "project_name", "duration", "energy_consumed", "emissions"),
    names(x)
  )
  print(as.data.frame(unclass(x))[columns], row.names = FALSE)
  invisible(x)
}
