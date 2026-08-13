# Remote-sensing classification integration (M8 Phase 5; t76/t78, addresses t47):
# the validation gate, the accuracy report, and the reaches-from-RS method switch.

skip_if_not_installed("sf")

mk_sq <- function(xmin, xmax, ymin, ymax) {
  sf::st_polygon(list(rbind(
    c(xmin, ymin), c(xmax, ymin), c(xmax, ymax), c(xmin, ymax), c(xmin, ymin))))
}

crs <- 3005
classified_layer <- function(classifier_version = "0.1.0-test", ...) {
  x <- sf::st_sf(
    unit_id      = c("A", "B"),
    habitat_type = c("riffle", "run"),
    tier         = c("High", "Moderate"),
    severity     = c(1.0, 0.5),
    impact_type  = c("permanent", "design_life"),
    duration_yr  = c(NA, 25),
    class_prob   = c(0.88, 0.71),
    geometry     = sf::st_sfc(mk_sq(0, 100, 0, 100), mk_sq(100, 200, 0, 100), crs = crs),
    ...)
  attr(x, "classifier_version") <- classifier_version
  x
}
footprint <- sf::st_sf(geometry = sf::st_sfc(mk_sq(50, 150, 0, 50), crs = crs))

## ---- hq_rs_accuracy (plan 6) ----------------------------------------------

test_that("confusion matrix, overall/producer/user accuracy are correct", {
  predicted <- c("A", "A", "A", "A", "A", "B", "B", "B", "B", "B")  # map
  observed  <- c("A", "A", "A", "A", "B", "A", "A", "B", "B", "B")  # reference
  a <- hq_rs_accuracy(observed, predicted, classes = c("A", "B"))
  expect_equal(a$overall, 0.7)
  expect_equal(unname(a$user["A"]), 0.8)          # 4 correct / 5 mapped-as-A
  expect_equal(unname(a$user["B"]), 0.6)
  expect_equal(unname(a$producer["A"]), 4 / 6)    # 4 correct / 6 reference-A
  expect_equal(unname(a$producer["B"]), 0.75)
})

test_that("Pontius disagreement obeys quantity + allocation == 1 - overall", {
  predicted <- c("A", "A", "A", "A", "A", "B", "B", "B", "B", "B")
  observed  <- c("A", "A", "A", "A", "B", "A", "A", "B", "B", "B")
  a <- hq_rs_accuracy(observed, predicted, classes = c("A", "B"))
  expect_equal(unname(a$disagreement["quantity"]), 0.1)
  expect_equal(unname(a$disagreement["allocation"]), 0.2)
  expect_equal(unname(a$disagreement["total"]), 1 - a$overall)
})

test_that("Olofsson area-adjusted estimates reduce to simple accuracy when weights match strata", {
  predicted <- c("A", "A", "A", "A", "A", "B", "B", "B", "B", "B")
  observed  <- c("A", "A", "A", "A", "B", "A", "A", "B", "B", "B")
  # map_area proportional to the sample strata sizes (5, 5) -> W == n_i./n
  a <- hq_rs_accuracy(observed, predicted, classes = c("A", "B"),
                      map_area = c(A = 5, B = 5))
  expect_equal(a$overall_area_adjusted, a$overall)          # 0.70
  expect_equal(sum(a$area_adjusted$prop), 1)                 # proportions close
  expect_true(all(a$area_adjusted$area_ci >= 0))
  expect_true(a$overall_area_adjusted_se > 0)
})

test_that("hq_rs_accuracy validates its inputs", {
  expect_error(hq_rs_accuracy(c("A", "B"), "A"), "same length")
  expect_error(hq_rs_accuracy("A", "A", map_area = 5), "named")
  expect_error(hq_rs_accuracy("A", "A", classes = c("A", "B"), map_area = c(A = 5)),
               "missing area")
  expect_error(hq_rs_accuracy("C", "A", classes = c("A", "B")), "outside supplied classes")
  expect_error(hq_rs_accuracy(c("A", "B"), c("A", "B"), classes = c("A", "B"),
                              map_area = c(A = 5, B = -1)), "finite and nonnegative")
  expect_error(hq_rs_accuracy(c("A", "A", "B"), c("A", "A", "A"),
                              classes = c("A", "B"),
                              map_area = c(A = 5, B = 5)), "mapped class")
  expect_error(hq_rs_accuracy(c("A", "B"), c("A", "B"), classes = c("A", "B"),
                              map_area = c(A = 5, B = 5)), "at least two")
})

## ---- hq_rs_validate_layer (the defensibility gate) ------------------------

test_that("a well-formed classified layer validates", {
  expect_silent(hq_rs_validate_layer(classified_layer()))
  out <- hq_rs_validate_layer(classified_layer("v9"))
  expect_identical(attr(out, "classifier_version"), "v9")
})

test_that("an unstamped layer is rejected", {
  expect_error(hq_rs_validate_layer(classified_layer(classifier_version = NULL)),
               "classifier_version")
})

test_that("geographic coordinates are rejected (mirrors R/gis.R)", {
  ll <- sf::st_transform(classified_layer(), 4326)
  attr(ll, "classifier_version") <- "0.1.0-test"     # transform drops the attr
  expect_error(hq_rs_validate_layer(ll), "geographic")
})

test_that("labels outside the locked v1.0 vocabulary are rejected", {
  bad_type <- classified_layer()
  bad_type$habitat_type <- c("lava_tube", "run")
  expect_error(hq_rs_validate_layer(bad_type), "vocabulary")

  bad_tier <- classified_layer()
  bad_tier$tier <- c("Pristine", "Moderate")
  expect_error(hq_rs_validate_layer(bad_tier), "vocabulary")
})

test_that("a missing class-probability column warns but does not error", {
  no_prob <- classified_layer()
  no_prob$class_prob <- NULL
  expect_warning(hq_rs_validate_layer(no_prob), "probability")
})

test_that("a continuous quality column is accepted in place of tier", {
  q <- classified_layer()
  q$tier <- NULL
  q$habitat_type <- NULL
  q$quality <- c(0.45, 0.30)
  expect_silent(hq_rs_validate_layer(q))
  q$quality <- c(1.4, 0.30)                          # out of [0,1]
  expect_error(hq_rs_validate_layer(q), "\\[0, 1\\]")
})

## ---- hq_reaches_from_rs (the method switch) -------------------------------

test_that("classified layer flows through to engine-ready reaches with method + version stamped", {
  reaches <- hq_reaches_from_rs(footprint, classified_layer("0.1.0-prototype-synthetic"))
  expect_s3_class(reaches, "tbl_df")
  expect_identical(attr(reaches, "quality_method"), "remote_sensing")
  expect_identical(attr(reaches, "classifier_version"), "0.1.0-prototype-synthetic")
  # quality derived via D1 (riffle/High = 0.45; run/Moderate = 0.50 x 0.65)
  expect_equal(reaches$quality[reaches$unit_id == "A"], 0.45)
  out <- calc_hadd(reaches)
  expect_true(attr(out, "total_hu_yr") > 0)
})

test_that("hq_reaches_from_rs refuses an unstamped layer", {
  expect_error(
    hq_reaches_from_rs(footprint, classified_layer(classifier_version = NULL)),
    "classifier_version")
})

## ---- hq_rs_quality_bounds (condition-tier CI -> quality range) -------------

test_that("tier probabilities map to a quality point + plausible-tier range", {
  prob <- rbind(
    confident_mod = c(High = 0.05, Moderate = 0.85, Low = 0.10, Negligible = 0.00),
    mod_or_low    = c(High = 0.00, Moderate = 0.50, Low = 0.40, Negligible = 0.10),
    high_or_mod   = c(High = 0.45, Moderate = 0.45, Low = 0.10, Negligible = 0.00))
  qb <- hq_rs_quality_bounds(prob, habitat_type = c("run", "run", "run"), threshold = 0.15)
  # run base = 0.50; anchors High 1.0 / Moderate 0.65 / Low 0.35
  expect_equal(qb$quality, c(0.50 * 0.65, 0.50 * 0.65, 0.50 * 1.00))   # argmax tier
  expect_equal(qb$quality_low, c(0.50 * 0.65, 0.50 * 0.35, 0.50 * 0.65)) # min plausible
  expect_equal(qb$quality_high, c(0.50 * 0.65, 0.50 * 0.65, 0.50 * 1.00)) # max plausible
  expect_true(all(qb$quality_low <= qb$quality & qb$quality <= qb$quality_high))
})

test_that("hq_rs_quality_bounds validates its inputs", {
  ok <- matrix(c(0.2, 0.8), 1, dimnames = list(NULL, c("Moderate", "High")))
  expect_error(hq_rs_quality_bounds(matrix(0.5, 1, 1), "run"), "column names")
  bad <- matrix(0.5, 1, 2, dimnames = list(NULL, c("Moderate", "Pristine")))
  expect_error(hq_rs_quality_bounds(bad, "run"), "vocabulary")
  expect_error(hq_rs_quality_bounds(ok, c("run", "run")), "one row per")
  expect_error(hq_rs_quality_bounds(ok, "lava_tube"), "unknown habitat_type")
  expect_error(hq_rs_quality_bounds(ok, "run", threshold = 1.5), "threshold")
  expect_error(hq_rs_quality_bounds(matrix(c(0.5, -0.5), 1, 2,
                                           dimnames = list(NULL, c("High", "Low"))),
                                    "run"), "finite probabilities")
  expect_error(hq_rs_quality_bounds(matrix(c(0, 0), 1, 2,
                                           dimnames = list(NULL, c("High", "Low"))),
                                    "run"), "all zero")
  expect_error(hq_rs_quality_bounds(matrix(c(0.5, 0.2), 1, 2,
                                           dimnames = list(NULL, c("High", "Low"))),
                                    "run"), "sum to 1")
})

test_that("quality bounds feed hq_calc_interval end to end", {
  prob <- rbind(c(High = 0.0, Moderate = 0.5, Low = 0.4, Negligible = 0.1))
  qb <- hq_rs_quality_bounds(prob, "run")
  reach <- cbind(
    data.frame(area_m2 = 1000, severity = 1, impact_type = "permanent"), qb)
  iv <- hq_calc_interval(reach)
  b <- iv$balance[1, ]
  expect_equal(b$total_loss_base, 1000 * qb$quality * 100)
  expect_equal(b$total_loss_low, 1000 * qb$quality_low * 100)      # Low-tier corner
  expect_equal(b$total_loss_high, 1000 * qb$quality_high * 100)    # Moderate-tier corner
  expect_true(b$total_loss_low < b$total_loss_high)                # uncertainty is carried
})
