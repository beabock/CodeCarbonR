#' Track the emissions of R Markdown and Quarto chunks
#'
#' Call this in a setup chunk. After that, any chunk with
#' `track_emissions = TRUE` is measured while it runs, and a short line
#' with its energy and emissions is added under it. Set `all_chunks = TRUE`
#' to measure every chunk without marking each one. [chunk_emissions()]
#' returns everything measured so far, for a table or a total at the end of
#' the document.
#'
#' @param country_iso_code 3-letter ISO code used to look up grid carbon
#'   intensity, e.g. `"USA"`. Call [list_carbon_tracker_countries()] for the
#'   supported codes.
#' @param all_chunks If `TRUE`, measure every chunk that follows.
#' @param show If `TRUE`, add a line with the chunk's energy and emissions
#'   to the document under each measured chunk.
#' @param ... Passed to [carbon_tracker()], e.g. `output_dir`.
#' @return `TRUE`, invisibly. Called for its side effect of setting a knitr
#'   chunk hook.
#' @examples
#' \dontrun{
#' # In a setup chunk of an R Markdown or Quarto document:
#' library(CodeCarbonR)
#' track_chunk_emissions(country_iso_code = "USA")
#'
#' # Then, in any chunk header:
#' # ```{r fit-model, track_emissions = TRUE}
#'
#' # And at the end:
#' chunk_emissions()
#' }
#' @export
track_chunk_emissions <- function(country_iso_code = NULL, all_chunks = FALSE, show = TRUE, ...) {
  if (!requireNamespace("knitr", quietly = TRUE)) {
    stop("track_chunk_emissions() needs the knitr package.", call. = FALSE)
  }
  tracker_args <- list(country_iso_code = country_iso_code, ...)
  chunk_state$runs <- list()
  knitr::knit_hooks$set(track_emissions = function(before, options) {
    if (!isTRUE(options$track_emissions)) {
      return(invisible(NULL))
    }
    if (before) {
      chunk_state$tracker <- do.call(new_chunk_tracker, tracker_args)
      chunk_state$tracker$start()
      return(invisible(NULL))
    }
    emissions <- chunk_state$tracker$stop()
    label <- if (is.null(options$label)) NA_character_ else options$label
    chunk_state$runs[[length(chunk_state$runs) + 1]] <- data.frame(
      chunk = label,
      duration = emissions$duration,
      energy_consumed = emissions$energy_consumed,
      emissions = emissions$emissions,
      stringsAsFactors = FALSE
    )
    if (!show) {
      return(invisible(NULL))
    }
    paste0(
      "\n\nEnergy for this chunk: ", format_energy(emissions$energy_consumed),
      ", ", format_kg(emissions$emissions), " CO2e, over ",
      format_duration(emissions$duration), ".\n\n"
    )
  })
  if (all_chunks) {
    knitr::opts_chunk$set(track_emissions = TRUE)
  }
  invisible(TRUE)
}

#' Emissions of the chunks measured so far
#'
#' @return A data frame with one row per measured chunk: `chunk` (its
#'   label), `duration` (seconds), `energy_consumed` (kWh) and `emissions`
#'   (kg CO2e). It has the class `emissions_log`, so it prints with totals
#'   and can be passed to [compare_emissions()] and [emissions_statement()].
#' @seealso [track_chunk_emissions()]
#' @export
chunk_emissions <- function() {
  runs <- if (length(chunk_state$runs) == 0) {
    data.frame(
      chunk = character(), duration = numeric(), energy_consumed = numeric(),
      emissions = numeric(), stringsAsFactors = FALSE
    )
  } else {
    do.call(rbind, chunk_state$runs)
  }
  structure(runs, class = c("emissions_log", "data.frame"))
}

chunk_state <- new.env(parent = emptyenv())
chunk_state$runs <- list()

new_chunk_tracker <- function(...) {
  carbon_tracker(...)
}
