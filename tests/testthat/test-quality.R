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
