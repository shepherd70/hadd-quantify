# Service-years primitive — the metric's Severity x Duration term (t36; §6)

test_that("permanent service-years match the annuity formula (Case 1)", {
  expect_equal(hq_service_years(1, "permanent", horizon = 100), 100)
  expect_equal(hq_service_years(1, "permanent", horizon = 100, rate = 0.03),
               sum(1 / (1.03)^(1:100)))
})

test_that("temporary and design-life cap at their duration", {
  expect_equal(hq_service_years(0.5, "temporary", duration_yr = 10), 5)
  expect_equal(hq_service_years(0.5, "design_life", duration_yr = 40), 20)
})

test_that("partial recovery = recovering triangle + residual to horizon (Case 3)", {
  # 0.5 -> 0.1 linearly over 20 yr, 0.1 held to 100 yr
  sy <- hq_service_years(0.5, "recovering", residual = 0.1, recovery_yr = 20, horizon = 100)
  expect_equal(sy, 13.8)   # 8.0 (floor 0.1 x 80) + 2.0 (floor over 1..20) + 3.8 (triangle)
})

test_that("full recovery leaves nothing after the recovery window", {
  sy <- hq_service_years(0.6, "recovering", residual = 0, recovery_yr = 10, horizon = 100)
  # linear 0.6 -> 0 over 10 yr, annual steps: sum_{t=1}^{10} 0.6(1 - t/10)
  expect_equal(sy, sum(0.6 * pmax(0, 1 - (1:100) / 10)))
})

test_that("service path validates inputs", {
  expect_error(hq_service_years(1.5, "permanent"))          # severity > 1
  expect_error(hq_service_years(0.5, "bogus"))              # unknown type
  expect_error(hq_service_years(0.5, "temporary"))          # missing duration
  expect_error(hq_service_years(0.5, "recovering", residual = 0.7))  # residual > severity? no: needs recovery_yr
})
