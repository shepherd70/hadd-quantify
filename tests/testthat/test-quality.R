# Quality as absolute cross-type value (D1) + type-changing offset (Case 4)

test_that("Quality = type_base x condition (D1)", {
  expect_equal(hq_quality(0.5, 0.8), 0.40)
  expect_equal(hq_quality(1.0, 0.7), 0.70)
  expect_error(hq_quality(1.2, 0.5))   # out of range
})

test_that("type-changing offset stays correctly signed under D1 (Case 4)", {
  q_base <- hq_quality(0.5, 0.8)   # run, good condition
  q_post <- hq_quality(1.0, 0.7)   # side-channel, establishing
  expect_equal(q_post - q_base, 0.30)      # correct positive uplift
  # the failure mode D1 prevents: a within-type (condition-only) score would go negative
  expect_lt(0.7 - 0.8, 0)
})

test_that("categorical quality uses the versioned library tables", {
  expect_equal(hq_quality_categorical("High", "side_channel"), 1.00)   # 1.00 x 1.00
  run_base <- hq_habitat_base$base_value[hq_habitat_base$habitat_type == "run"]
  expect_equal(hq_quality_categorical("Moderate", "run"), run_base * 0.65)
  expect_error(hq_quality_categorical("High", "lagoon"))       # unknown habitat
  expect_error(hq_quality_categorical("Pristine", "run"))      # unknown tier
})

test_that("FHAP quality maps Good/Fair/Poor x habitat base (v1.1, t21)", {
  expect_equal(hq_quality_fhap("Good", "side_channel"), 1.00)         # 1.00 x 1.00
  expect_equal(hq_quality_fhap("Good", "riffle"), 0.45)               # 0.45 x 1.00
  expect_equal(hq_quality_fhap("Fair", "run"), 0.50 * 0.50)           # 0.25
  expect_equal(hq_quality_fhap("Poor", "side_channel"), 0.15)         # 1.00 x 0.15 (floor)
  # vectorised
  expect_equal(hq_quality_fhap(c("Good", "Poor"), c("run", "run")),
               c(0.50 * 1.00, 0.50 * 0.15))
  expect_error(hq_quality_fhap("Excellent", "run"), "unknown FHAP rating")
  expect_error(hq_quality_fhap("Good", "lagoon"), "unknown habitat_type")
})

test_that("FHAP and categorical methods sit on one comparable [0,1] scale", {
  # both resolve Quality = habitat_base x condition, so a Good FHAP reach and a High
  # categorical reach of the same type agree at the reference ceiling
  expect_equal(hq_quality_fhap("Good", "scour_pool"),
               hq_quality_categorical("High", "scour_pool"))
})

test_that("hq_si_curve interpolates and clamps a published SI curve (t23)", {
  # triangular depth curve peaking at 0.4 m
  x <- c(0, 0.4, 1.2); si <- c(0, 1, 0)
  expect_equal(hq_si_curve(0.4, x, si), 1)                     # peak
  expect_equal(hq_si_curve(0.2, x, si), 0.5)                   # rising midpoint
  expect_equal(hq_si_curve(0.8, x, si), 0.5)                   # falling midpoint
  expect_equal(hq_si_curve(c(-1, 2), x, si), c(0, 0))          # clamped outside range (rule 2)
  expect_equal(hq_si_curve(c(0.2, 0.4, 0.8), x, si), c(0.5, 1, 0.5))  # vectorised
  expect_error(hq_si_curve(0.5, x = c(0, 0, 1), si = c(0, 1, 0)), "strictly increasing")
  expect_error(hq_si_curve(0.5, x = c(0, 1), si = c(0, 1.4)), "\\[0, 1\\]")
})

test_that("hq_quality_hsi is the (optionally weighted) geometric mean, used directly (t23)", {
  expect_equal(hq_quality_hsi(c(0.8, 0.6, 0.9)), (0.8 * 0.6 * 0.9)^(1 / 3))
  expect_equal(hq_quality_hsi(c(1, 1, 1)), 1)                  # reference habitat
  expect_equal(hq_quality_hsi(c(0.8, 0.0, 0.9)), 0)           # a limiting factor zeroes it
  # weighted geometric mean
  expect_equal(hq_quality_hsi(c(0.5, 0.8), weights = c(3, 1)), (0.5^3 * 0.8)^(1 / 4))
  # matrix -> one composite per reach (row)
  m <- rbind(c(0.8, 0.6, 0.9), c(1, 1, 1))
  expect_equal(hq_quality_hsi(m), c((0.8 * 0.6 * 0.9)^(1 / 3), 1))
  expect_error(hq_quality_hsi(c(0.8, 1.2)), "\\[0, 1\\]")
  expect_error(hq_quality_hsi(c(0.8, NA)), "NA")
  expect_error(hq_quality_hsi(c(0.5, 0.8), weights = c(1, 1, 1)), "length must match")
  expect_error(hq_quality_hsi(c(0.5, 0.8), weights = c(1, 0)), "weights")
})

test_that("HSI quality feeds calc_hadd directly (no base-value multiply, D1)", {
  # per-variable SIs -> composite HSI -> the reach `quality` column
  q <- hq_quality_hsi(c(hq_si_curve(0.35, c(0, 0.4, 1.2), c(0, 1, 0)),  # depth
                        0.7, 0.8))                                        # velocity, cover
  reach <- data.frame(area_m2 = 1000, quality = q, severity = 1, impact_type = "permanent")
  out <- calc_hadd(reach)
  expect_equal(attr(out, "total_hu_yr"), 1000 * q * 100)      # permanent, 100-yr horizon
})

test_that("hq_resolve_quality dispatches the project method and stamps it (t47)", {
  cat1 <- hq_resolve_quality(data.frame(tier = "Moderate", habitat_type = "run"), "categorical")
  expect_equal(cat1$quality, 0.50 * 0.65)
  expect_identical(attr(cat1, "quality_method"), "categorical")

  fh <- hq_resolve_quality(data.frame(fhap_rating = c("Good", "Poor"),
                                      habitat_type = c("scour_pool", "run")), "fhap")
  expect_equal(fh$quality, c(0.85 * 1.00, 0.50 * 0.15))

  hs <- hq_resolve_quality(data.frame(si_depth = 0.8, si_velocity = 0.6, si_cover = 0.9), "hsi")
  expect_equal(hs$quality, (0.8 * 0.6 * 0.9)^(1 / 3))         # geometric mean across si_* cols
  # weighted hsi
  hw <- hq_resolve_quality(data.frame(si_a = 0.5, si_b = 0.8), "hsi", weights = c(3, 1))
  expect_equal(hw$quality, (0.5^3 * 0.8)^(1 / 4))

  rs <- hq_resolve_quality(data.frame(quality = 0.42), "remote_sensing")
  expect_equal(rs$quality, 0.42)                              # scored upstream -> passthrough
})

test_that("hq_resolve_quality errors clearly when a method's inputs are missing (t47)", {
  expect_error(hq_resolve_quality(data.frame(habitat_type = "run"), "fhap"), "fhap.*fhap_rating")
  expect_error(hq_resolve_quality(data.frame(tier = "High"), "categorical"), "habitat_type")
  expect_error(hq_resolve_quality(data.frame(x = 1), "hsi"), "si_\\* columns")
  expect_error(hq_resolve_quality(data.frame(x = 1), "nonsense"))   # match.arg
})
