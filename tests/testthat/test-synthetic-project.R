test_that("shipped synthetic project fixture runs through the engine", {
  root <- system.file("extdata", "synthetic_project", package = "haddquantify")
  skip_if(!nzchar(root), "synthetic project fixture not installed")

  reaches <- read.csv(file.path(root, "impact_reaches.csv"), na.strings = "")
  offsets <- read.csv(file.path(root, "offsets.csv"), na.strings = "")
  attr(reaches, "quality_method") <- "categorical"

  loss <- calc_hadd(reaches)
  gain <- calc_offset_lift(offsets)
  balance <- net_balance(loss, gain)

  expect_equal(nrow(loss), nrow(reaches))
  expect_equal(nrow(gain), nrow(offsets))
  expect_true(all(is.finite(balance$total_loss)))
  expect_true(all(is.finite(balance$total_gain)))

  expected <- read.csv(file.path(root, "expected_balance.csv"))
  expect_equal(as.data.frame(balance)$net, expected$net, tolerance = 1e-8)

  iv <- hq_calc_interval(reaches, offsets)
  expect_s3_class(iv, "hq_interval")
  expect_true(all(c("net_low", "net_base", "net_high") %in% names(iv$balance)))
  expect_true(any(!iv$balance$degenerate_uncertainty))

  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, offsets, p, interval = iv,
                    provenance = c(project_id = "SYN-HADD-001"))
  expect_true(hq_verify_workbook(p)$ok)
})

test_that("synthetic remote-sensing fixtures validate accuracy and quality bounds", {
  root <- system.file("extdata", "synthetic_project", package = "haddquantify")
  skip_if(!nzchar(root), "synthetic project fixture not installed")

  refs <- read.csv(file.path(root, "rs_reference_samples.csv"))
  areas <- read.csv(file.path(root, "rs_map_area.csv"))
  map_area <- stats::setNames(areas$map_area_m2, areas$class)

  acc <- hq_rs_accuracy(refs$observed, refs$predicted,
                        classes = areas$class, map_area = map_area)
  expect_true(is.finite(acc$overall))
  expect_true(acc$overall > 0.5)

  expected_acc <- read.csv(file.path(root, "expected_rs_accuracy.csv"))
  expect_equal(unname(acc$overall),
               expected_acc$value[expected_acc$metric == "overall"],
               tolerance = 1e-8)

  probs <- read.csv(file.path(root, "rs_quality_probabilities.csv"))
  qb <- hq_rs_quality_bounds(probs[, c("High", "Moderate", "Low", "Negligible")],
                             habitat_type = probs$habitat_type)
  expect_true(all(c("quality", "quality_low", "quality_high") %in% names(qb)))
  expect_equal(nrow(qb), nrow(probs))
})

test_that("synthetic WKT spatial fixtures can be converted to reaches", {
  skip_if_not_installed("sf")
  root <- system.file("extdata", "synthetic_project", package = "haddquantify")
  skip_if(!nzchar(root), "synthetic project fixture not installed")

  units <- read.csv(file.path(root, "habitat_units_wkt.csv"), na.strings = "")
  footprint <- read.csv(file.path(root, "impact_footprint_wkt.csv"), na.strings = "")

  units_sf <- sf::st_as_sf(units, wkt = "wkt", crs = 3005)
  footprint_sf <- sf::st_as_sf(footprint, wkt = "wkt", crs = 3005)

  reaches <- hq_reaches_from_sf(footprint_sf, units_sf)
  expect_equal(nrow(reaches), nrow(units))
  expect_equal(sort(round(reaches$area_m2)), sort(round(units$area_m2)))
  expect_s3_class(calc_hadd(reaches), "tbl_df")
})
