# GIS preprocessing: footprint x habitat-unit intersection (t33/t34/t35)

skip_if_not_installed("sf")

mk_sq <- function(xmin, xmax, ymin, ymax) {
  sf::st_polygon(list(rbind(
    c(xmin, ymin), c(xmax, ymin), c(xmax, ymax), c(xmin, ymax), c(xmin, ymin))))
}

# Two adjacent 100 x 100 m units (BC Albers, metres); footprint clips a
# 100 x 50 m strip overlapping 50 x 50 m of each -> 2,500 m2 per unit.
crs <- 3005
units_sf <- sf::st_sf(
  unit_id      = c("A", "B"),
  habitat_type = c("riffle", "run"),
  tier         = c("High", "Moderate"),
  severity     = c(1.0, 0.5),
  impact_type  = c("permanent", "design_life"),
  duration_yr  = c(NA, 25),
  geometry     = sf::st_sfc(mk_sq(0, 100, 0, 100), mk_sq(100, 200, 0, 100), crs = crs))
footprint <- sf::st_sf(geometry = sf::st_sfc(mk_sq(50, 150, 0, 50), crs = crs))

test_that("intersection attributes impacted area per unit (t33/t34)", {
  xi <- hq_intersect_footprint(footprint, units_sf)
  expect_s3_class(xi, "sf")
  expect_equal(nrow(xi), 2)
  expect_equal(sort(xi$area_m2), c(2500, 2500))
  expect_true(all(c("habitat_type", "tier", "severity") %in% names(xi)))  # carry-through
})

test_that("build_reaches derives quality and yields an engine-ready table (t35)", {
  reaches <- hq_reaches_from_sf(footprint, units_sf)
  expect_s3_class(reaches, "tbl_df")
  expect_false("geometry" %in% names(reaches))
  # quality = base_value x condition (D1): riffle/High = 0.45 x 1.00; run/Moderate = 0.50 x 0.65
  expect_equal(reaches$quality[reaches$unit_id == "A"], 0.45)
  expect_equal(reaches$quality[reaches$unit_id == "B"], 0.50 * 0.65)
  # feeds calc_hadd end-to-end:
  #   A permanent  2500 x 0.45  x 1.0 x 100        = 112,500
  #   B design 25y 2500 x 0.325 x 0.5 x 25         =  10,156.25
  out <- calc_hadd(reaches)
  expect_equal(nrow(out), 2)
  expect_true(all(out$hu_yr >= 0))
  expect_equal(attr(out, "total_hu_yr"), 2500 * 0.45 * 100 + 2500 * (0.50 * 0.65) * 0.5 * 25)
})

test_that("slivers below min_area_m2 are dropped", {
  tiny_fp <- sf::st_sf(geometry = sf::st_sfc(mk_sq(99.9, 100.1, 0, 0.1), crs = crs))
  xi <- hq_intersect_footprint(footprint = tiny_fp, habitat_units = units_sf,
                               min_area_m2 = 1)
  expect_equal(nrow(xi), 0)  # ~0.01-0.02 m2 pieces dropped
})

test_that("no overlap returns an empty result", {
  far_fp <- sf::st_sf(geometry = sf::st_sfc(mk_sq(500, 600, 500, 600), crs = crs))
  xi <- hq_intersect_footprint(far_fp, units_sf)
  expect_equal(nrow(xi), 0)
})

test_that("geographic (lon/lat) coordinates are rejected", {
  ll <- sf::st_transform(units_sf, 4326)
  fp_ll <- sf::st_transform(footprint, 4326)
  expect_error(hq_intersect_footprint(fp_ll, ll), "geographic")
  expect_error(hq_build_reaches(ll), "geographic")
})

test_that("mismatched CRS is rejected", {
  fp_utm <- sf::st_transform(footprint, 32610)
  expect_error(hq_intersect_footprint(fp_utm, units_sf), "CRS")
})

test_that("missing CRS and overlapping habitat units are rejected before area calculation", {
  no_crs <- suppressWarnings(sf::st_set_crs(units_sf, NA))
  fp_no_crs <- suppressWarnings(sf::st_set_crs(footprint, NA))
  expect_error(hq_intersect_footprint(fp_no_crs, no_crs), "no CRS")
  expect_error(hq_build_reaches(no_crs), "no CRS")

  overlapping <- units_sf
  sf::st_geometry(overlapping)[2] <- sf::st_geometry(overlapping)[1]
  expect_error(hq_intersect_footprint(footprint, overlapping), "overlapping")
})
