# M4 workbook I/O: R -> Excel handoff + Excel == R parity (t50/t51/t53)

skip_if_not_installed("openxlsx")

test_that("workbook writes the expected sheets and round-trips inputs (t50/t51)", {
  reaches <- data.frame(
    reach_id          = c("R1-infill", "R2-riparian"),
    area_m2           = c(1200, 800),
    quality           = c(1.00, 0.325),
    severity          = c(1.00, 0.50),
    impact_type       = c("permanent", "recovering"),
    duration_yr       = c(NA, NA),
    residual_severity = c(0, 0.10),
    recovery_yr       = c(NA, 15))
  offsets <- data.frame(
    offset_id = "OS1", area_m2 = 3000, delta_quality = 0.50,
    realization = 0.80, maturation_yr = 5, persistence_yr = 60)

  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, offsets, p)

  expect_true(file.exists(p))
  expect_true(all(c("Meta", "Reaches", "Offsets", "Coefficients", "Results", "Balance")
                  %in% openxlsx::getSheetNames(p)))

  inp <- hq_read_inputs(p)
  expect_equal(nrow(inp$reaches), 2)
  expect_equal(inp$reaches$area_m2, c(1200, 800))
  expect_equal(inp$reaches$impact_type, c("permanent", "recovering"))
  expect_equal(nrow(inp$offsets), 1)
})

test_that("stored balance equals a fresh R recompute from the workbook (t51/t60)", {
  reaches <- data.frame(
    reach_id = c("R1", "R2"), area_m2 = c(1000, 500),
    quality = c(0.6, 1.0), severity = c(1.0, 0.5),
    impact_type = c("permanent", "design_life"),
    duration_yr = c(NA, 25))
  offsets <- data.frame(offset_id = "OS1", area_m2 = 1400, delta_quality = 0.5,
                        realization = 1.0, maturation_yr = 5, persistence_yr = 45)
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, offsets, p)

  v <- hq_verify_workbook(p)
  expect_true(v$ok)
  expect_lt(v$max_diff, 1e-6)
  # sanity: the workbook's own loss total matches the engine (permanent reach = 60,000)
  expect_equal(v$stored$total_loss[v$stored$basis == "0% headline (HU.yr)"],
               1000 * 0.6 * 100 + 500 * 1.0 * 0.5 * 25)
})

test_that("verify catches a tampered balance (Excel != R)", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.6, severity = 1, impact_type = "permanent")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p)

  wb <- openxlsx::loadWorkbook(p)
  bad <- data.frame(basis = c("0% headline (HU.yr)", "3% discounted (DSAY)"),
                    total_loss = c(1, 1), total_gain = c(999, 999), net = c(998, 998))
  openxlsx::deleteData(wb, "Balance", cols = 1:10, rows = 1:20, gridExpand = TRUE)
  openxlsx::writeData(wb, "Balance", bad)
  openxlsx::saveWorkbook(wb, p, overwrite = TRUE)

  v <- hq_verify_workbook(p)
  expect_false(v$ok)
})

test_that("works with reaches only (no offsets)", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.6, severity = 1, impact_type = "permanent")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p)
  expect_false("Offsets" %in% openxlsx::getSheetNames(p))
  expect_true(hq_verify_workbook(p)$ok)
})
