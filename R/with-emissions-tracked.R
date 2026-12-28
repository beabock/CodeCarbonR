#' Track emissions for a single block of code
#'
#' @param expr Code to run and measure.
#' @param country_iso_code 3-letter ISO code used to look up grid carbon
#'   intensity, e.g. `"USA"`. Call [list_carbon_tracker_countries()] for the
#'   supported codes.
#' @param compare If `TRUE`, also put the emissions next to everyday
#'   things, such as miles driven or smartphone charges, using
#'   [compare_emissions()]. They print under the summary and are kept in
#'   `$comparison`.
#' @param ... Passed to [carbon_tracker()].
#' @return A `carbon_emissions_result`: `$result` holds the value of `expr`,
#'   `$emissions` holds the `carbon_emissions` object, and `$comparison`
#'   holds the everyday comparisons when `compare = TRUE`.
#' @examples
#' \donttest{
#' # Requires codecarbon to be installed (setup_carbon_tracker()); not run
#' # on CRAN's check machines, which don't have it.
#' if (carbon_tracker_ready()) {
#'   out <- with_emissions_tracked(
#'     Sys.sleep(1),
#'     country_iso_code = "USA",
#'     output_dir = tempdir(),
#'     compare = TRUE
#'   )
#'   print(out)
#' }
#' }
#' @export
with_emissions_tracked <- function(expr, country_iso_code = NULL, compare = FALSE, ...) {
  tracker <- carbon_tracker(country_iso_code = country_iso_code, ...)
  tracker$start()
  on.exit(tracker$stop())
  result <- expr
  on.exit()
  new_carbon_emissions_result(result, tracker$stop(), compare)
}

new_carbon_emissions_result <- function(result, emissions, compare = FALSE) {
  out <- list(result = result, emissions = emissions)
  if (compare) {
    out$comparison <- compare_emissions(emissions)
  }
  structure(out, class = "carbon_emissions_result")
}

#' @export
print.carbon_emissions_result <- function(x, ...) {
  print(x$emissions)
  if (!is.null(x$comparison)) {
    cat("\n")
    print(x$comparison)
  }
  invisible(x)
}
