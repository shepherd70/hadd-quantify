# Range-based uncertainty propagation (M3; t36): the coefficient-uncertainty envelope.

## ---- resolvers -------------------------------------------------------------

test_that("hq_severity_range reads the crosswalk band", {
  r <- hq_severity_range("flow / water extraction")
  expect_equal(r$default, 0.30)
  expect_equal(r$low, 0.15)
  expect_equal(r$high, 0.70)
  # numeric id also resolves; destruction is a point (1,1,1)
  expect_equal(hq_severity_range(1L)$high, 1)
  expect_error(hq_severity_range("teleportation"), "unknown activity")
})

test_that("hq_quality_range brackets the D3 base and variant anchors", {
  # run base = 0.50; Moderate anchor 0.65 (locked) vs 0.50 (variant)
  r <- hq_quality_range("Moderate", "run")
  expect_equal(r$base, 0.50 * 0.65)
  expect_equal(r$low, 0.50 * 0.50)
  expect_equal(r$high, 0.50 * 0.65)
  # High is a point at both anchors (1.0)
  hi <- hq_quality_range("High", "side_channel")
  expect_equal(c(hi$low, hi$base, hi$high), c(1, 1, 1))
  expect_error(hq_quality_range("Pristine", "run"), "unknown tier")
  expect_error(hq_quality_range("High", "lava_tube"), "unknown habitat_type")
})

## ---- corner correctness & degeneracy --------------------------------------

test_that("with no ranges the interval collapses to the point engine (Case 1)", {
  r <- data.frame(area_m2 = 600, quality = 1.0, severity = 1.0, impact_type = "permanent")
  iv <- hq_calc_interval(r)
  pt <- calc_hadd(r)
  expect_s3_class(iv, "hq_interval")
  b <- iv$balance[iv$balance$basis == "0% headline (HU.yr)", ]
  expect_equal(b$total_loss_low, attr(pt, "total_hu_yr"))
  expect_equal(b$total_loss_base, attr(pt, "total_hu_yr"))
  expect_equal(b$total_loss_high, attr(pt, "total_hu_yr"))    # 60,000, no spread
  bd <- iv$balance[iv$balance$basis == "3% discounted (DSAY)", ]
  expect_equal(round(bd$total_loss_base), round(attr(pt, "total_dsay")))
})

test_that("monotone metric -> output span is the coefficient-box corners", {
  r <- data.frame(area_m2 = 1000, quality = 0.4, severity = 0.6, impact_type = "design_life",
                  duration_yr = 25, severity_low = 0.4, severity_high = 0.8,
                  quality_low = 0.3, quality_high = 0.5)
  iv <- hq_calc_interval(r)
  sy <- function(s) hq_service_years(s, "design_life", duration_yr = 25, horizon = 100, rate = 0)
  b <- iv$balance[1, ]
  expect_equal(b$total_loss_low, 1000 * 0.3 * sy(0.4))       # low corner (q_lo, sev_lo)
  expect_equal(b$total_loss_high, 1000 * 0.5 * sy(0.8))      # high corner (q_hi, sev_hi)
  expect_equal(b$total_loss_base, 1000 * 0.4 * sy(0.6))
})

test_that("severity range is resolved from an activity column via the crosswalk", {
  r <- data.frame(area_m2 = 500, quality = 0.5, severity = 0.30, impact_type = "temporary",
                  duration_yr = 10, activity = "flow / water extraction")
  iv <- hq_calc_interval(r)
  b <- iv$balance[1, ]
  expect_equal(b$total_loss_low, 500 * 0.5 * 0.15 * 10)      # sev_low 0.15
  expect_equal(b$total_loss_high, 500 * 0.5 * 0.70 * 10)     # sev_high 0.70
})

## ---- net balance: the conservative direction -------------------------------

test_that("net_low pairs low gain with high loss; robust flag needs the whole range", {
  # base passes (gain 30k > loss 25k) but worst case fails (gain_low 20k < loss_high 45k)
  loss <- data.frame(area_m2 = 1000, quality = 0.5, severity = 0.5, impact_type = "permanent",
                     severity_low = 0.5, severity_high = 0.9)
  off  <- data.frame(area_m2 = 1000, delta_quality = 0.5, realization = 0.6,
                     persistence_yr = 100,
                     realization_low = 0.4, realization_high = 0.6)
  iv <- hq_calc_interval(loss, off)
  b <- iv$balance[1, ]
  expect_equal(b$total_loss_high, 1000 * 0.5 * 0.9 * 100)    # 45,000
  expect_equal(b$total_gain_low, 1000 * 0.5 * 0.4 * 100)     # 20,000
  expect_equal(b$net_low, b$total_gain_low - b$total_loss_high)
  expect_true(b$no_net_loss_base)                            # 30k - 25k >= 0
  expect_false(b$no_net_loss_robust)                         # 20k - 45k < 0
})

test_that("a genuinely robust surplus flags no_net_loss_robust TRUE on both bases", {
  loss <- data.frame(area_m2 = 1000, quality = 0.5, severity = 0.5, impact_type = "permanent")
  off  <- data.frame(area_m2 = 1000, delta_quality = 0.5, realization = 0.85,
                     persistence_yr = 100,
                     realization_low = 0.80, realization_high = 0.90)
  iv <- hq_calc_interval(loss, off)
  expect_true(all(iv$balance$no_net_loss_robust))            # gain_low 40k > loss 25k on both
})

## ---- clamping & guards -----------------------------------------------------

test_that("bounds clamp to [0,1] and severity_low cannot drop below residual", {
  # severity_high above 1 is clamped to 1
  r1 <- data.frame(area_m2 = 1, quality = 1, severity = 0.5, impact_type = "permanent",
                   severity_low = 0.5, severity_high = 1.5)
  expect_equal(hq_calc_interval(r1)$balance$total_loss_high[1], 1 * 1 * 1.0 * 100)

  # recovering impact: a severity_low below the residual is raised to the residual
  # (peak severity cannot fall below its own residual) rather than erroring
  r2 <- data.frame(area_m2 = 100, quality = 1, severity = 0.5, impact_type = "recovering",
                   residual_severity = 0.2, recovery_yr = 10, severity_low = 0.1)
  iv <- expect_silent(hq_calc_interval(r2))
  # with severity == residual == 0.2 the recovering path is flat at 0.2 -> 20 service-yr
  expect_equal(iv$balance$total_loss_low[1], 100 * 1 * 0.2 * 100)
})

test_that("swapped low/high bounds are ordered, keeping base inside the interval", {
  r <- data.frame(area_m2 = 1000, quality = 1, severity = 0.5, impact_type = "permanent",
                  severity_low = 0.9, severity_high = 0.3)   # inverted on purpose
  b <- hq_calc_interval(r)$balance[1, ]
  expect_equal(b$total_loss_low, 1000 * 1 * 0.3 * 100)       # 30,000 (true min)
  expect_equal(b$total_loss_high, 1000 * 1 * 0.9 * 100)      # 90,000 (true max)
  expect_true(b$total_loss_low <= b$total_loss_base &&
              b$total_loss_base <= b$total_loss_high)
})

test_that("print method renders without error", {
  r <- data.frame(area_m2 = 600, quality = 1, severity = 1, impact_type = "permanent")
  expect_output(print(hq_calc_interval(r)), "hq_interval")
})

test_that("quality interval resolution is method-aware", {
  r <- hq_resolve_quality(
    data.frame(area_m2 = 1000, habitat_type = "run", tier = "Moderate",
               fhap_rating = "Fair", severity = 0.5, impact_type = "permanent"),
    "fhap")
  iv <- hq_calc_interval(r)
  expect_true(all(iv$balance$total_loss_low == iv$balance$total_loss_base))
  expect_true(all(iv$balance$total_loss_high == iv$balance$total_loss_base))

  hsi <- hq_resolve_quality(
    data.frame(area_m2 = 1000, si_depth = 0.8, si_velocity = 0.6,
               severity = 0.5, impact_type = "permanent"),
    "hsi")
  expect_true(all(hq_calc_interval(hsi)$balance$degenerate_uncertainty))
})

test_that("degenerate uncertainty does not print as robust no-net-loss", {
  loss <- data.frame(area_m2 = 100, quality = 0.5, severity = 0.5,
                     impact_type = "permanent")
  off <- data.frame(area_m2 = 200, delta_quality = 0.5, realization = 0.5,
                    persistence_yr = 100)
  iv <- hq_calc_interval(loss, off)
  expect_true(all(iv$balance$degenerate_uncertainty))
  expect_true(all(iv$balance$no_net_loss_robust))
  expect_output(print(iv), "degenerate range")
  expect_output(print(iv), "ROBUST", fixed = TRUE, negate = TRUE)
})

test_that("invalid base point inputs are not clamped by interval propagation", {
  r <- data.frame(area_m2 = 100, quality = 65, severity = 0.5,
                  impact_type = "permanent", quality_low = 0.4,
                  quality_high = 0.6)
  expect_error(hq_calc_interval(r), "quality.*\\[0, 1\\]")
})
