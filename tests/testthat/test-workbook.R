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

test_that("verify catches tampered balance flags, results rows, and meta fields", {
  reaches <- data.frame(reach_id = "R1", area_m2 = 1000, quality = 0.6,
                        severity = 1, impact_type = "permanent")
  offsets <- data.frame(offset_id = "OS1", area_m2 = 2000, delta_quality = 0.6,
                        realization = 1, persistence_yr = 100)

  p_flag <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p_flag)
  wb <- openxlsx::loadWorkbook(p_flag)
  openxlsx::writeData(wb, "Balance", TRUE, startCol = 7, startRow = 2,
                      colNames = FALSE)
  openxlsx::saveWorkbook(wb, p_flag, overwrite = TRUE)
  expect_false(hq_verify_workbook(p_flag)$ok)

  p_ratio <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, offsets, p_ratio)
  wb <- openxlsx::loadWorkbook(p_ratio)
  openxlsx::writeData(wb, "Balance", 999, startCol = 5, startRow = 2,
                      colNames = FALSE)
  openxlsx::saveWorkbook(wb, p_ratio, overwrite = TRUE)
  expect_false(hq_verify_workbook(p_ratio)$ok)

  p_results <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, offsets, p_results)
  wb <- openxlsx::loadWorkbook(p_results)
  openxlsx::writeData(wb, "Results", 1, startCol = 8, startRow = 3,
                      colNames = FALSE)
  openxlsx::saveWorkbook(wb, p_results, overwrite = TRUE)
  expect_false(hq_verify_workbook(p_results)$ok)

  p_meta <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, offsets, p_meta)
  wb <- openxlsx::loadWorkbook(p_meta)
  openxlsx::writeData(wb, "Meta", "wrong-version", startCol = 2, startRow = 5,
                      colNames = FALSE)
  openxlsx::saveWorkbook(wb, p_meta, overwrite = TRUE)
  expect_false(hq_verify_workbook(p_meta)$ok)
})

test_that("works with reaches only (no offsets)", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.6, severity = 1, impact_type = "permanent")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p)
  expect_false("Offsets" %in% openxlsx::getSheetNames(p))
  expect_true(hq_verify_workbook(p)$ok)
})

test_that("zero-row Offsets sheets read back as NULL", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.6, severity = 1,
                        impact_type = "permanent")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p)
  wb <- openxlsx::loadWorkbook(p)
  openxlsx::addWorksheet(wb, "Offsets")
  openxlsx::saveWorkbook(wb, p, overwrite = TRUE)
  expect_null(hq_read_inputs(p)$offsets)
  expect_true(hq_verify_workbook(p)$ok)
})

test_that("provenance rows are recorded on the Meta sheet (t78)", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.6, severity = 1, impact_type = "permanent")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p, provenance = c(
    quality_method = "remote_sensing", classifier_version = "0.1.0-prototype-synthetic"))
  meta <- openxlsx::read.xlsx(p, sheet = "Meta")
  expect_true("classifier_version" %in% meta$field)
  expect_equal(meta$value[meta$field == "quality_method"], "remote_sensing")
  expect_true(hq_verify_workbook(p)$ok)                 # Balance sheet still verifies
  # a field/value data frame works too
  hq_write_workbook(reaches, NULL, p,
                    provenance = data.frame(field = "map_version", value = "v0.1"))
  expect_true("map_version" %in% openxlsx::read.xlsx(p, sheet = "Meta")$field)
  expect_error(.hq_provenance_df(data.frame(x = 1)), "field")
  expect_error(.hq_provenance_df(c("no name")), "named vector")
})

test_that("the Meta provenance caveat tracks the locked library, not a stale constant (t68)", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.6, severity = 1, impact_type = "permanent")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p)
  meta <- openxlsx::read.xlsx(p, sheet = "Meta")
  prov <- meta$value[meta$field == "provenance"]
  ver  <- meta$value[meta$field == "coefficient_library_version"]

  # The library is locked and graded; the sheet must not still call it provisional
  # wholesale while stamping a locked version one row above (the pre-t68 defect).
  expect_match(ver, "calibrated")
  expect_false(grepl("provisional v1.0", prov, fixed = TRUE))
  expect_match(prov, "locked & graded")

  # Counts are read from the shipped objects, so they cannot drift from the library.
  grades <- unlist(lapply(list(hq_quality_tiers, hq_fhap_tiers, hq_habitat_base,
                               hq_severity_tiers), function(o) as.character(o$provenance_grade)))
  expect_match(prov, sprintf("%d sourced", sum(grades == "sourced")))
  expect_match(prov, sprintf("%d calibrated", sum(grades == "calibrated")))
  expect_match(prov, sprintf("%d provisional", sum(grades == "provisional")))
})

test_that("interval = TRUE adds an Uncertainty sheet without disturbing verify (t78/t36)", {
  reaches <- data.frame(area_m2 = 1000, quality = 0.5, severity = 0.5, impact_type = "permanent",
                        severity_low = 0.4, severity_high = 0.7)
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p, interval = TRUE)
  expect_true("Uncertainty" %in% openxlsx::getSheetNames(p))
  unc <- openxlsx::read.xlsx(p, sheet = "Uncertainty", startRow = 2)
  expect_true(all(c("net_low", "net_high", "no_net_loss_robust") %in% names(unc)))
  expect_true(hq_verify_workbook(p)$ok)                 # point Balance sheet unaffected
  # passing a prebuilt hq_interval object is equivalent
  iv <- hq_calc_interval(reaches)
  hq_write_workbook(reaches, NULL, p, interval = iv)
  expect_true("Uncertainty" %in% openxlsx::getSheetNames(p))
})

test_that("selectable method adds a Quality Scoring sheet + records the method (t47)", {
  reaches <- hq_resolve_quality(
    data.frame(reach_id = c("R1", "R2"), area_m2 = c(1000, 500),
               fhap_rating = c("Good", "Poor"), habitat_type = c("scour_pool", "run"),
               severity = c(1, 0.5), impact_type = c("permanent", "permanent")),
    "fhap")
  p <- tempfile(fileext = ".xlsx")
  hq_write_workbook(reaches, NULL, p)                   # quality_method auto-detected from attr
  expect_true("Quality Scoring" %in% openxlsx::getSheetNames(p))
  expect_equal(attr(hq_read_inputs(p)$reaches, "quality_method"), "fhap")
  meta <- openxlsx::read.xlsx(p, sheet = "Meta")
  expect_equal(meta$value[meta$field == "quality_method"], "fhap")
  qs <- openxlsx::read.xlsx(p, sheet = "Quality Scoring", startRow = 2)
  expect_true(all(c("reach_id", "fhap_rating", "habitat_type", "quality") %in% names(qs)))
  expect_equal(qs$quality, c(0.85 * 1.00, 0.50 * 0.15))  # documented derivation
  expect_true(hq_verify_workbook(p)$ok)                  # Balance sheet still verifies
  # default (no method) writes no Quality Scoring sheet
  hq_write_workbook(data.frame(area_m2 = 100, quality = 0.5, severity = 1,
                               impact_type = "permanent"), NULL, p)
  expect_false("Quality Scoring" %in% openxlsx::getSheetNames(p))
})
