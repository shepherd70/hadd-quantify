# M8 Phase 5 — remote-sensing classification as a fourth quality method (t78)

skip_if_not_installed("sf")

mk_sq <- function(xmin, xmax, ymin, ymax) {
  sf::st_polygon(list(rbind(
    c(xmin, ymin), c(xmax, ymin), c(xmax, ymax), c(xmin, ymax), c(xmin, ymin))))
}

crs <- 3005
# Two adjacent 100 x 100 m classified units (BC Albers, metres); footprint clips a
# 100 x 50 m strip overlapping 50 x 50 m of each -> 2,500 m2 per unit (as test-gis.R).
units_sf <- sf::st_sf(
  unit_id      = c("A", "B"),
  habitat_type = c("riffle", "run"),
  tier         = c("High", "Moderate"),
  condition    = c(0.90, 0.72),
  severity     = c(1.0, 0.5),
  impact_type  = c("permanent", "design_life"),
  duration_yr  = c(NA, 25),
  geometry     = sf::st_sfc(mk_sq(0, 100, 0, 100), mk_sq(100, 200, 0, 100), crs = crs))
footprint <- sf::st_sf(geometry = sf::st_sfc(mk_sq(50, 150, 0, 50), crs = crs))

# ---- hq_quality_remote_sensing --------------------------------------------------

test_that("categorical variant equals the categorical method", {
  expect_equal(hq_quality_remote_sensing("riffle", tier = "High"), 0.45)          # 0.45 x 1.00
  expect_equal(hq_quality_remote_sensing("run", tier = "Moderate"), 0.50 * 0.65)
  expect_equal(hq_quality_remote_sensing("riffle", tier = "High"),
               hq_quality_categorical("High", "riffle"))
})

test_that("continuous variant is type_base x condition and takes precedence", {
  expect_equal(hq_quality_remote_sensing("run", condition = 0.72), 0.50 * 0.72)
  # condition wins when both supplied
  expect_equal(hq_quality_remote_sensing("run", tier = "High", condition = 0.72), 0.50 * 0.72)
})

test_that("unknown habitat_type and missing inputs error", {
  expect_error(hq_quality_remote_sensing("lake", tier = "High"), "unknown habitat_type")
  expect_error(hq_quality_remote_sensing("run"), "condition.*or.*tier")
})

# ---- hq_rs_classified_layer -----------------------------------------------------

test_that("valid layer is stamped with version + method", {
  cu <- hq_rs_classified_layer(units_sf, classifier_version = "test-1")
  expect_s3_class(cu, "sf")
  expect_equal(attr(cu, "classifier_version"), "test-1")
  expect_equal(attr(cu, "quality_method"), "remote_sensing")
})

test_that("default classifier_version comes from the shipped manifest", {
  cu <- hq_rs_classified_layer(units_sf)
  expect_equal(attr(cu, "classifier_version"), hq_classifier_manifest()$classifier_version[[1]])
})

test_that("CRS discipline mirrors R/gis.R", {
  no_crs <- sf::st_set_crs(units_sf, NA)
  expect_error(hq_rs_classified_layer(no_crs), "no CRS")
  ll <- sf::st_transform(units_sf, 4326)
  expect_error(hq_rs_classified_layer(ll), "geographic")
})

test_that("unknown labels are rejected", {
  bad_type <- units_sf; bad_type$habitat_type <- c("riffle", "lagoon")
  expect_error(hq_rs_classified_layer(bad_type), "unknown habitat_type")
  bad_tier <- units_sf; bad_tier$tier <- c("High", "Pristine")
  expect_error(hq_rs_classified_layer(bad_tier), "unknown condition tier")
})

test_that("out-of-range condition and no scoring key are rejected", {
  bad_cond <- units_sf; bad_cond$condition <- c(0.9, 1.4)
  expect_error(hq_rs_classified_layer(bad_cond), "\\[0, 1\\]")
  none <- units_sf[, c("unit_id", "habitat_type", "severity", "impact_type")]
  none$tier <- NULL
  expect_error(hq_rs_classified_layer(none), "tier.*condition.*quality")
})

# ---- hq_reaches_from_rs (end to end) --------------------------------------------

test_that("categorical path matches hq_reaches_from_sf plus provenance", {
  # drop the continuous condition so the categorical tier is used
  cat_units <- units_sf; cat_units$condition <- NULL
  reaches <- hq_reaches_from_rs(footprint, cat_units, classifier_version = "test-1")
  expect_s3_class(reaches, "tbl_df")
  expect_equal(unique(reaches$quality_method), "remote_sensing")
  expect_equal(attr(reaches, "classifier_version"), "test-1")
  # same quality numbers as the categorical GIS path
  ref <- hq_reaches_from_sf(footprint, cat_units)
  expect_equal(sort(reaches$quality), sort(ref$quality))
  # feeds calc_hadd end-to-end
  out <- calc_hadd(reaches)
  expect_equal(nrow(out), 2)
  expect_true(all(out$hu_yr >= 0))
})

test_that("continuous-condition variant feeds quality directly", {
  reaches <- hq_reaches_from_rs(footprint, units_sf)   # condition present -> continuous
  qa <- reaches$quality[reaches$unit_id == "A"]
  qb <- reaches$quality[reaches$unit_id == "B"]
  expect_equal(qa, 0.45 * 0.90)   # riffle base 0.45 x condition 0.90
  expect_equal(qb, 0.50 * 0.72)   # run    base 0.50 x condition 0.72
  expect_equal(unique(reaches$quality_method), "remote_sensing")
})

# ---- diagnostics: per-object confidence + model diagnostics ---------------------

test_that("out-of-range class_prob is rejected and valid class_prob carries through", {
  bad <- units_sf; bad$class_prob <- c(0.8, 1.2)
  expect_error(hq_rs_classified_layer(bad), "class_prob.*\\[0, 1\\]")

  ok <- units_sf; ok$class_prob <- c(0.91, 0.68)
  reaches <- hq_reaches_from_rs(footprint, ok)
  expect_true("class_prob" %in% names(reaches))
  expect_equal(sort(reaches$class_prob), c(0.68, 0.91))
})

test_that("diagnostics return the version-of-record card (manifest-only)", {
  d <- hq_classifier_diagnostics(dir = tempfile())   # no measured outputs
  expect_false(d$measured)
  expect_s3_class(d$version_of_record, "tbl_df")
  expect_true("classifier_version" %in% d$version_of_record$field)
  ver <- d$version_of_record$value[d$version_of_record$field == "classifier_version"]
  expect_equal(ver, hq_classifier_manifest()$classifier_version[[1]])
})

test_that("diagnostics fold in measured accuracy when prototype outputs exist", {
  dir <- tempfile(); dir.create(dir)
  # a tiny 2-class confusion matrix: riffle 3/3 right, run 1 confused as riffle
  cm <- data.frame(riffle = c(3, 1), run = c(0, 2), row.names = c("riffle", "run"))
  write.csv(cm, file.path(dir, "phase1_confusion_loocv.csv"))
  d <- hq_classifier_diagnostics(dir = dir)
  expect_true(d$measured)
  expect_equal(d$overall_accuracy, 5 / 6)                 # (3+2)/6
  expect_equal(d$per_class$producer[d$per_class$class == "run"], 2 / 3)
  expect_equal(d$per_class$user[d$per_class$class == "riffle"], 3 / 4)
})
