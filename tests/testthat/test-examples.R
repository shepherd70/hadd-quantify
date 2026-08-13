# M5 synthetic validation cases (t54–t59) + Excel == R parity (t60)

cases <- hq_example_cases()

test_that("all six use-envelope cases are present (t54-t59)", {
  expect_setequal(names(cases),
    c("small_alteration", "large_destruction", "multi_reach_mixed",
      "temporary_disruption_recovery", "offset_only", "net_positive"))
})

test_that("small alteration (t54): 500 x 0.325 x 0.50 x 20 = 1,625 HU.yr", {
  out <- calc_hadd(cases$small_alteration$reaches)
  expect_equal(attr(out, "total_hu_yr"), 500 * (0.50 * 0.65) * 0.50 * 20)  # 1,625
})

test_that("large destruction (t55): 5000 x 1.0 x 1.0 x 100 = 500,000 HU.yr", {
  out <- calc_hadd(cases$large_destruction$reaches)
  expect_equal(attr(out, "total_hu_yr"), 500000)
})

test_that("multi-reach mixed (t56): per-reach sum = 10,842.5 HU.yr", {
  out <- calc_hadd(cases$multi_reach_mixed$reaches)
  r1 <- 200 * 0.45 * 0.25 * 3            # riffle/High (0.45), minor, temporary 3y
  r2 <- 800 * (0.85 * 0.65) * 0.50 * 25  # scour_pool/Moderate, moderate, design 25y
  r3 <- 400 * (0.50 * 0.35) * 0.75 * 100 # run/Low, severe, permanent
  expect_equal(attr(out, "total_hu_yr"), r1 + r2 + r3)   # 10,842.5
})

test_that("temporary disruption with partial recovery (t57): 5,850 HU.yr", {
  out <- calc_hadd(cases$temporary_disruption_recovery$reaches)
  # riffle/High (0.45); severity 0.50 -> 0.10 over 15 y, residual 0.10 to 100 y
  # service = 4.5 (linear ramp integral) + 8.5 (residual tail) = 13.0
  expect_equal(attr(out, "total_hu_yr"), 1000 * 0.45 * 13.0)
})

test_that("offset-only uplift (t58): 2000 x 0.6 x 0.9 x 50 = 54,000 HU.yr", {
  g <- calc_offset_lift(cases$offset_only$offsets)
  expect_equal(attr(g, "total_hu_yr"), 54000)
})

test_that("net-positive balance (t59): gain 126,000 - loss 100,000 = +26,000", {
  loss <- calc_hadd(cases$net_positive$reaches)
  gain <- calc_offset_lift(cases$net_positive$offsets)
  nb <- net_balance(loss, gain)
  expect_equal(nb$net[nb$basis == "0% headline (HU.yr)"], 126000 - 100000)  # +26,000
  expect_true(all(nb$no_net_loss))   # net-positive on both bases
})

test_that("Excel == R for every case with reaches (t60)", {
  skip_if_not_installed("openxlsx")
  for (nm in names(cases)) {
    cs <- cases[[nm]]
    if (is.null(cs$reaches)) next          # offset_only has no loss workbook
    p <- tempfile(fileext = ".xlsx")
    hq_write_workbook(cs$reaches, cs$offsets, p)
    v <- hq_verify_workbook(p)
    expect_true(v$ok, info = nm)
    expect_lt(v$max_diff, 1e-6)
  }
})
