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

test_that("partial-recovery reach: 8,280 HU.yr / 3,766 DSAY (Case 3 / t40)", {
  out <- calc_hadd(data.frame(area_m2 = 1000, quality = 0.6, severity = 0.5,
                              impact_type = "recovering",
                              residual_severity = 0.1, recovery_yr = 20))
  expect_equal(attr(out, "total_hu_yr"), 8280)
  sev <- function(t) 0.1 + 0.4 * max(0, 1 - t / 20)         # independent reference
  ref <- 1000 * 0.6 * sum(vapply(1:100, function(t) sev(t) / (1.03)^t, numeric(1)))
  expect_equal(attr(out, "total_dsay"), ref)
  expect_equal(round(ref), 3766)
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
