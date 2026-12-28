#' Compare emissions with everyday things
#'
#' Puts an amount of CO2 equivalent next to everyday things, such as
#' distance driven, smartphone charges or minutes of streaming video. The
#' units grow with the number (feet to miles, seconds to years), and
#' comparisons that would be a tiny fraction are left out. These are the
#' same comparisons as on the package website's energy calculator.
#'
#' @param x Emissions to compare: a single number, a `carbon_emissions`
#'   object from [carbon_tracker()], the result of
#'   [with_emissions_tracked()], or an emissions log from
#'   [read_emissions_log()], whose runs are added up.
#' @param unit Unit of `x` when it is a number: `"kg"` (the default, which
#'   is what codecarbon reports), `"g"`, `"mg"` or `"t"` (metric tonnes).
#'   Tracker output is always in kg, so `unit` is ignored for it.
#' @return An `emissions_comparison` data frame with one row per comparison
#'   and the columns `comparison`, `value`, `unit` and `description`. The
#'   amount compared, in kg CO2e, is kept in the `kg_co2e` attribute.
#' @details
#' Factors, from the US EPA Greenhouse Gas Equivalencies Calculator unless
#' noted:
#'
#' - Driving: 393 g CO2e per mile in an average gasoline passenger vehicle.
#' - Gasoline: 8,887 g CO2 per gallon burned.
#' - Smartphone: 12.4 g CO2 per full charge.
#' - LED bulb: a 10 W bulb on the average US grid, 394 g CO2 per kWh
#'   (eGRID 2022).
#' - US home: 4,798 kg CO2 for a year of an average home's electricity.
#' - Tree: 60 kg CO2 taken up per year by one urban tree seedling, averaged
#'   over its first 10 years.
#' - Streaming video: 36 g CO2 per hour, the IEA's 2019 global average.
#' - Beef from beef-herd cattle (99.48 kg CO2e per kg) and dark chocolate
#'   (46.65 kg CO2e per kg): mean lifecycle emissions from Poore and
#'   Nemecek (2018).
#'
#' Some factors count CO2 only and others CO2 equivalent; at this scale the
#' difference is small. The comparisons are for a sense of scale, not for
#' reporting.
#' @references
#' US EPA, Greenhouse Gas Equivalencies Calculator: Calculations and
#' References. <https://www.epa.gov/energy/ghg-equivalencies-calculator-calculations-and-references>
#'
#' IEA (2020). The carbon footprint of streaming video: fact-checking the
#' headlines. <https://www.iea.org/commentaries/the-carbon-footprint-of-streaming-video-fact-checking-the-headlines>
#'
#' Poore, J. and Nemecek, T. (2018). Reducing food's environmental impacts
#' through producers and consumers. Science 360: 987 to 992.
#' \doi{10.1126/science.aaq0216}
#' @examples
#' compare_emissions(0.91, unit = "g")
#' compare_emissions(9.1e-4)
#' compare_emissions(1, unit = "t")
#' @export
compare_emissions <- function(x, unit = c("kg", "g", "mg", "t")) {
  unit <- match.arg(unit)
  kg <- emissions_kg(x, unit)
  rows <- Filter(Negate(is.null), list(
    compare_driving(kg),
    compare_phone(kg),
    time_row("led_bulb", kg / 0.394 / 0.01 * 3600, "of a 10 W LED bulb on the average US grid"),
    time_row("streaming", kg / 0.036 * 3600, "of streaming video"),
    time_row("tree", kg / 60 * seconds_per_year, "of CO2 uptake by one young city tree"),
    time_row("us_home", kg / 4798 * seconds_per_year, "of electricity for an average US home"),
    compare_gasoline(kg),
    compare_food(kg, "beef", 99.48, 0.227, "half-pound beef steak", "from beef-herd cattle"),
    compare_food(kg, "chocolate", 46.65, 0.1, "dark chocolate bar", "of 100 g each")
  ))
  out <- do.call(rbind, c(list(empty_comparison()), rows))
  rownames(out) <- NULL
  structure(out, class = c("emissions_comparison", "data.frame"), kg_co2e = kg)
}

seconds_per_year <- 365 * 24 * 3600

emissions_kg <- function(x, unit) {
  if (inherits(x, c("carbon_emissions_result", "carbon_emissions", "emissions_log"))) {
    return(emissions_totals(x)$kg)
  }
  if (!is.numeric(x) || length(x) != 1 || is.na(x) || x < 0) {
    stop("x must be a single non-negative number or tracker output.", call. = FALSE)
  }
  x * c(mg = 1e-6, g = 1e-3, kg = 1, t = 1e3)[[unit]]
}

empty_comparison <- function() {
  data.frame(
    comparison = character(), value = numeric(), unit = character(),
    description = character(), stringsAsFactors = FALSE
  )
}

comparison_row <- function(comparison, value, unit, description) {
  data.frame(
    comparison = comparison, value = value, unit = unit,
    description = description, stringsAsFactors = FALSE
  )
}

format_amount <- function(x) {
  if (x >= 100) {
    return(format(round(x), big.mark = ",", scientific = FALSE, trim = TRUE))
  }
  format(signif(x, 2), scientific = FALSE, trim = TRUE)
}

counted_row <- function(comparison, value, one, many, what = "") {
  amount <- format_amount(value)
  unit <- if (amount == "1") one else many
  comparison_row(comparison, value, unit, trimws(paste(amount, unit, what)))
}

time_row <- function(comparison, seconds, what) {
  if (seconds < 0.1) {
    return(NULL)
  }
  steps <- c(year = seconds_per_year, day = 86400, hour = 3600, minute = 60, second = 1)
  step <- steps[c(seconds >= steps[-5], TRUE)][1]
  counted_row(comparison, seconds / step, names(step), paste0(names(step), "s"), what)
}

compare_driving <- function(kg) {
  miles <- kg * 1000 / 393
  if (miles >= 0.1) {
    return(counted_row("driving", miles, "mile", "miles", "driven in a typical gasoline car"))
  }
  feet <- miles * 5280
  if (feet < 0.1) {
    return(NULL)
  }
  counted_row("driving", feet, "foot", "feet", "driven in a typical gasoline car")
}

compare_phone <- function(kg) {
  charges <- kg / 0.0124
  if (charges >= 1) {
    return(counted_row("smartphone", charges, "smartphone charge", "smartphone charges"))
  }
  if (charges < 0.01) {
    return(NULL)
  }
  percent <- charges * 100
  comparison_row("smartphone", percent, "%", paste0(format_amount(percent), "% of one smartphone charge"))
}

compare_gasoline <- function(kg) {
  gallons <- kg * 1000 / 8887
  if (gallons >= 1) {
    return(counted_row("gasoline", gallons, "gallon", "gallons", "of gasoline burned"))
  }
  if (gallons * 16 >= 1) {
    return(counted_row("gasoline", gallons * 16, "cup", "cups", "of gasoline burned"))
  }
  if (gallons * 768 < 0.1) {
    return(NULL)
  }
  counted_row("gasoline", gallons * 768, "teaspoon", "teaspoons", "of gasoline burned")
}

compare_food <- function(kg, comparison, kg_co2e_per_kg, item_kg, one, what) {
  items <- kg / (kg_co2e_per_kg * item_kg)
  if (items >= 1) {
    return(counted_row(comparison, items, one, paste0(one, "s"), what))
  }
  grams <- kg / kg_co2e_per_kg * 1000
  if (grams < 1) {
    return(NULL)
  }
  food <- if (comparison == "beef") "of beef from beef-herd cattle" else "of dark chocolate"
  counted_row(comparison, grams, "gram", "grams", food)
}

format_kg <- function(kg) {
  if (kg >= 1000) {
    return(paste(format_amount(kg / 1000), if (kg == 1000) "tonne" else "tonnes"))
  }
  if (kg >= 1) {
    return(paste(format_amount(kg), "kg"))
  }
  if (kg >= 1e-5) {
    return(paste(format_amount(kg * 1000), "g"))
  }
  paste(format_amount(kg * 1e6), "mg")
}

#' @export
print.emissions_comparison <- function(x, ...) {
  kg <- attr(x, "kg_co2e")
  if (nrow(x) == 0) {
    cat(format_kg(kg), "CO2e is too small for an everyday comparison.\n")
    return(invisible(x))
  }
  cat(format_kg(kg), "CO2e is about the same as:\n")
  cat(paste0("  ", x$description, "\n"), sep = "")
  invisible(x)
}
