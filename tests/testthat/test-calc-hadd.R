# calc_hadd — loss-side scenarios (t37–t41), oracles from methods-edge-cases.md

test_that("zero-quality reach contributes nothing (t37)", {
  out <- calc_hadd(data.frame(area_m2 = 1000, quality = 0, severity = 1,
                              impact_type = "permanent"))
  expect_equal(out$hu_yr, 0)
  expect_equal(out$dsay, 0)
})

test_that("max-quality reach, design-life duration (t38)", {
  out <- calc_hadd(data.frame(area_m2 = 500, quality = 1.0, severity = 1,
                              impact_type = "design_life", duration_yr = 25))
  expect_equal(attr(out, "total_hu_yr"), 500 * 1 * 25)   # 12,500
})

test_that("permanent destruction: 60,000 HU.yr / ~18,959 DSAY (Case 1 / t41)", {
  out <- calc_hadd(data.frame(area_m2 = 1000, quality = 0.6, severity = 1,
                              impact_type = "permanent"))
  expect_equal(attr(out, "total_hu_yr"), 60000)
  expect_equal(attr(out, "total_dsay"), 1000 * 0.6 * sum(1 / (1.03)^(1:100)))
})

test_that("partial-recovery reach: 8,400 HU.yr with first-year peak retained (Case 3 / t40)", {
  out <- calc_hadd(data.frame(area_m2 = 1000, quality = 0.6, severity = 0.5,
                              impact_type = "recovering",
                              residual_severity = 0.1, recovery_yr = 20))
  expect_equal(attr(out, "total_hu_yr"), 8400)
  sev_yr <- function(t) {
    a <- t - 1
    b <- t
    ramp_end <- min(b, 20)
    ramp <- if (ramp_end > a) {
      0.1 * (ramp_end - a) + 0.4 * ((ramp_end - a) - (ramp_end^2 - a^2) / 40)
    } else 0
    tail_start <- max(a, 20)
    tail <- if (b > tail_start) 0.1 * (b - tail_start) else 0
    ramp + tail
  }
  ref <- 1000 * 0.6 * sum(vapply(1:100, function(t) sev_yr(t) / (1.03)^t, numeric(1)))
  expect_equal(attr(out, "total_dsay"), ref)
})

test_that("multi-reach mixed impact sums per-reach (t39)", {
  out <- calc_hadd(data.frame(
    area_m2     = c(1000, 500, 800),
    quality     = c(0.60, 1.0, 0.30),
    severity    = c(1.00, 0.5, 0.75),
    impact_type = c("permanent", "design_life", "temporary"),
    duration_yr = c(NA, 25, 5)))
  expect_equal(nrow(out), 3)
  expect_equal(attr(out, "total_hu_yr"), sum(out$hu_yr))
  expect_equal(out$hu_yr[2], 500 * 1.0 * 0.5 * 25)          # design-life reach
  expect_equal(out$hu_yr[3], 800 * 0.30 * 0.75 * 5)         # temporary reach
})

test_that("missing required columns error clearly", {
  expect_error(calc_hadd(data.frame(area_m2 = 100, quality = 0.5)), "severity")
})

test_that("calculator rejects invalid point inputs with row identifiers", {
  expect_error(
    calc_hadd(data.frame(reach_id = "R65", area_m2 = 100, quality = 65,
                         severity = 0.5, impact_type = "permanent")),
    "quality.*R65.*\\[0, 1\\]")
  expect_error(
    calc_hadd(data.frame(reach_id = "Rneg", area_m2 = -1, quality = 0.5,
                         severity = 0.5, impact_type = "permanent")),
    "area_m2.*Rneg.*>= 0")
  expect_error(
    calc_hadd(data.frame(reach_id = "Rres", area_m2 = 1, quality = 0.5,
                         severity = 0.2, residual_severity = 0.3,
                         impact_type = "recovering", recovery_yr = 5)),
    "residual_severity.*Rres.*<= severity")
  expect_error(
    calc_hadd(data.frame(reach_id = "Rtype", area_m2 = 1, quality = 0.5,
                         severity = 0.2, impact_type = "mystery")),
    "impact_type.*Rtype.*one of")
})

test_that("loss-side temporary/design-life durations cannot exceed the horizon by default", {
  expect_error(
    calc_hadd(data.frame(reach_id = "Rlong", area_m2 = 1, quality = 1,
                         severity = 1, impact_type = "temporary",
                         duration_yr = 101)),
    "duration_yr.*Rlong.*horizon")
})
