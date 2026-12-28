test_that("small amounts use small units and drop tiny comparisons", {
  out <- compare_emissions(0.91, unit = "g")
  expect_s3_class(out, "emissions_comparison")
  expect_equal(attr(out, "kg_co2e"), 9.1e-4)
  expect_equal(out$description[out$comparison == "driving"], "12 feet driven in a typical gasoline car")
  expect_equal(out$description[out$comparison == "smartphone"], "7.3% of one smartphone charge")
  expect_false(any(c("gasoline", "beef", "chocolate") %in% out$comparison))
})

test_that("units give the same answer", {
  expect_equal(compare_emissions(9.1e-4)$description, compare_emissions(910, unit = "mg")$description)
})

test_that("large amounts scale up", {
  out <- compare_emissions(1, unit = "t")
  expect_equal(out$description[out$comparison == "driving"], "2,545 miles driven in a typical gasoline car")
  expect_match(out$description[out$comparison == "streaming"], "years of streaming video$")
  expect_true(all(c("gasoline", "beef", "chocolate") %in% out$comparison))
})

test_that("tracker output is read in kg", {
  fake <- structure(list(emissions = 0.0032, energy_consumed = 0.01, duration = 60), class = "carbon_emissions")
  expect_equal(attr(compare_emissions(fake), "kg_co2e"), 0.0032)
  wrapped <- structure(list(result = 1, emissions = fake), class = "carbon_emissions_result")
  expect_equal(compare_emissions(wrapped)$description, compare_emissions(fake)$description)
})

test_that("zero prints a short message and bad input errors", {
  expect_equal(nrow(compare_emissions(0)), 0)
  expect_output(print(compare_emissions(0)), "too small")
  expect_output(print(compare_emissions(0.91, unit = "g")), "0.91 g CO2e is about the same as")
  expect_error(compare_emissions("a"), "single non-negative number")
  expect_error(compare_emissions(c(1, 2)), "single non-negative number")
})

test_that("tracker output can print its comparisons", {
  fake <- structure(
    list(emissions = 0.0032, energy_consumed = 0.01, duration = 60, cpu_tracking = "estimated (CPU load x TDP)"),
    class = "carbon_emissions"
  )
  expect_output(print(fake, compare = TRUE), "3.2 g CO2e is about the same as")
  expect_false(any(grepl("about the same as", capture.output(print(fake)))))

  plain <- new_carbon_emissions_result(1, fake)
  expect_null(plain$comparison)
  expect_false(any(grepl("about the same as", capture.output(print(plain)))))

  compared <- new_carbon_emissions_result(1, fake, compare = TRUE)
  expect_s3_class(compared$comparison, "emissions_comparison")
  expect_output(print(compared), "43 feet driven in a typical gasoline car")
})
