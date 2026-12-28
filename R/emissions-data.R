new_carbon_emissions <- function(py_tracker) {
  data <- emissions_data_to_list(py_tracker$final_emissions_data)
  data$cpu_tracking <- describe_cpu_tracking(py_tracker)
  data$not_included <- paste(not_included(first_value(data$pue)), collapse = "; ")
  structure(data, class = "carbon_emissions")
}

# What codecarbon's estimate leaves out, from its methodology docs: it samples
# CPU, GPU and RAM power only, applies PUE (default 1, so no cooling or data
# center overhead) and counts electricity use, not making the hardware.
not_included <- function(pue = NA) {
  cooling <- if (!is.na(pue) && pue > 1) NULL else "cooling and data center overhead (PUE)"
  c(cooling, "disk, network, displays and other peripherals", "emissions from making the hardware")
}

emissions_data_to_list <- function(emissions_data) {
  if (!inherits(emissions_data, "python.builtin.object")) {
    stop("emissions_data must be a Python object, not ", class(emissions_data)[1], ".", call. = FALSE)
  }
  values <- reticulate::py_to_r(emissions_data$values)
  lapply(values, function(x) if (is.null(x)) NA else x)
}

# codecarbon doesn't expose which CPU backend was used (rapl, power gadget,
# or the cpu_load estimate) anywhere in its output schema. description() is
# the closest public signal, but it's a human-readable repr(), not a stable
# enum, so this string match is isolated here in case codecarbon reworks it.
describe_cpu_tracking <- function(py_tracker) {
  cpu <- find_hardware(py_tracker, "CPU")
  if (is.null(cpu)) {
    return("not tracked")
  }
  description <- cpu$description()
  if (grepl("Cpu Load", description, fixed = TRUE)) {
    return("estimated (CPU load x TDP)")
  }
  paste("measured -", description)
}

find_hardware <- function(py_tracker, class_suffix) {
  for (item in py_tracker$"_hardware") {
    if (grepl(paste0("\\.", class_suffix, "$"), class(item)[1])) {
      return(item)
    }
  }
  NULL
}

#' Print tracker output
#'
#' Prints the emissions, energy, duration and how the CPU was tracked, then
#' what the estimate leaves out. codecarbon measures or estimates the power
#' of the CPU, GPU and RAM only. It doesn't model disk, network, displays or
#' other peripherals, and it counts cooling and other data center overhead
#' only when a `pue` above 1 is passed to [carbon_tracker()]. The estimate
#' covers electricity use, not the emissions from making the hardware.
#'
#' @param x A `carbon_emissions` object.
#' @param compare If `TRUE`, also print everyday comparisons from
#'   [compare_emissions()].
#' @param ... Not used.
#' @return `x`, invisibly.
#' @keywords internal
#' @export
print.carbon_emissions <- function(x, compare = FALSE, ...) {
  cat("Carbon emissions:", format(x$emissions, scientific = TRUE), "kg CO2e\n")
  cat("Energy consumed: ", format(x$energy_consumed, scientific = TRUE), "kWh\n")
  cat("Duration:        ", round(x$duration, 1), "s\n")
  cat("CPU tracking:    ", x$cpu_tracking, "\n")
  excluded <- x$not_included
  if (is.null(excluded)) {
    excluded <- paste(not_included(first_value(x$pue)), collapse = "; ")
  }
  lines <- strwrap(excluded, width = getOption("width") - 18)
  cat(paste0(c("Not included:     ", rep(strrep(" ", 18), length(lines) - 1)), lines), sep = "\n")
  if (compare) {
    cat("\n")
    print(compare_emissions(x))
  }
  invisible(x)
}

#' @export
as.data.frame.carbon_emissions <- function(x, ...) {
  as.data.frame(unclass(x), stringsAsFactors = FALSE)
}
