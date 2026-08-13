# calc_offset_lift + net_balance — gain-side scenarios (t42/t43), Case 5 / MIN-1

test_that("offset uplift: 31,500 HU.yr / ~14,805 DSAY (Case 5 / t42)", {
  out <- calc_offset_lift(data.frame(area_m2 = 1400, delta_quality = 0.5,
                                     realization = 1.0, maturation_yr = 5,
                                     persistence_yr = 45))
  expect_equal(attr(out, "total_hu_yr"), 31500)
  ref <- 1400 * 0.5 * sum(1 / (1.03)^(6:50))               # years 6..50 (5-yr lag)
  expect_equal(attr(out, "total_dsay"), ref)
  expect_equal(round(ref), 14805)
})

test_that("a failed offset (realization 0) credits nothing", {
  out <- calc_offset_lift(data.frame(area_m2 = 1400, delta_quality = 0.5,
                                     realization = 0, persistence_yr = 45))
  expect_equal(attr(out, "total_hu_yr"), 0)
  expect_equal(attr(out, "total_dsay"), 0)
})

test_that("a delayed offset flips no-net-loss between 0% and 3% (Case 5 / t43)", {
  loss <- calc_hadd(data.frame(area_m2 = 1000, quality = 0.6, severity = 1,
                               impact_type = "permanent"))
  gain <- calc_offset_lift(data.frame(area_m2 = 2000, delta_quality = 0.6,
                                      realization = 1, maturation_yr = 30,
                                      persistence_yr = 70))
  nb <- net_balance(loss, gain)
  expect_true(nb$no_net_loss[nb$basis == "0% headline (HU.yr)"])    # passes undiscounted
  expect_false(nb$no_net_loss[nb$basis == "3% discounted (DSAY)"])  # fails discounted
})

test_that("loss_recovered caps at 100% when over-offset (MIN-1)", {
  loss <- calc_hadd(data.frame(area_m2 = 1000, quality = 0.6, severity = 1,
                               impact_type = "design_life", duration_yr = 50))
  gain <- calc_offset_lift(data.frame(area_m2 = 2000, delta_quality = 0.6,
                                      realization = 1, persistence_yr = 50))
  nb <- net_balance(loss, gain)
  row0 <- nb[nb$basis == "0% headline (HU.yr)", ]
  expect_gt(row0$offset_ratio, 1)          # genuinely over-offset (ratio 2:1)
  expect_equal(row0$loss_recovered, 1)     # but "recovered" caps at 100%, not 200%
})

test_that("offset inputs reject invalid gains and silent permanent credit", {
  expect_error(
    calc_offset_lift(data.frame(offset_id = "OSbad", area_m2 = 10,
                                delta_quality = -0.1, realization = 1,
                                persistence_yr = 10)),
    "delta_quality.*OSbad.*\\[0, 1\\]")
  expect_error(
    calc_offset_lift(data.frame(offset_id = "OSbad", area_m2 = 10,
                                delta_quality = 1.2, realization = 1,
                                persistence_yr = 10)),
    "delta_quality.*OSbad.*\\[0, 1\\]")
  expect_error(
    calc_offset_lift(data.frame(offset_id = "OSperm", area_m2 = 10,
                                delta_quality = 0.5, realization = 1,
                                persistence_yr = 10, impact_type = "permanent")),
    "impact_type.*OSperm.*permanent offsets")
})
