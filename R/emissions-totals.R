emissions_totals <- function(x) {
  if (inherits(x, "carbon_emissions_result")) {
    x <- x$emissions
  }
  if (inherits(x, "carbon_emissions")) {
    return(list(
      kg = x$emissions,
      kwh = x$energy_consumed,
      duration = x$duration,
      runs = 1,
      country_iso_code = first_value(x$country_iso_code),
      country_name = first_value(x$country_name),
      codecarbon_version = first_value(x$codecarbon_version),
      cpu_tracking = first_value(x$cpu_tracking),
      pue = first_value(x$pue)
    ))
  }
  if (inherits(x, "emissions_log")) {
    return(list(
      kg = sum(x$emissions, na.rm = TRUE),
      kwh = sum(x$energy_consumed, na.rm = TRUE),
      duration = sum(x$duration, na.rm = TRUE),
      runs = nrow(x),
      country_iso_code = single_value(x$country_iso_code),
      country_name = single_value(x$country_name),
      codecarbon_version = single_value(x$codecarbon_version),
      cpu_tracking = NA,
      pue = single_value(x$pue)
    ))
  }
  stop(
    "x must be tracker output (carbon_emissions or the result of ",
    "with_emissions_tracked()) or an emissions log from read_emissions_log().",
    call. = FALSE
  )
}

first_value <- function(x) {
  if (is.null(x) || length(x) == 0) NA else x[[1]]
}

single_value <- function(x) {
  values <- unique(stats::na.omit(x))
  if (length(values) == 1) values[[1]] else NA
}

format_energy <- function(kwh) {
  if (kwh >= 1000) {
    return(paste(format_amount(kwh / 1000), "MWh"))
  }
  if (kwh >= 1) {
    return(paste(format_amount(kwh), "kWh"))
  }
  paste(format_amount(kwh * 1000), "Wh")
}

format_duration <- function(seconds) {
  if (seconds >= 3600) {
    return(paste(format_amount(seconds / 3600), "hours"))
  }
  if (seconds >= 60) {
    return(paste(format_amount(seconds / 60), "minutes"))
  }
  paste(format_amount(seconds), "seconds")
}
