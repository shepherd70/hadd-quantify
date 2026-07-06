# try-rs.R — a runnable demo of the M8 remote-sensing quality method (t78).
# Drives a classified habitat-unit sf layer through hq_reaches_from_rs() into the
# existing calc_hadd() engine. Run from the repo root:
#
#   RStudio / Positron / VS Code console:   source("try-rs.R")
#   PowerShell (headless):                  & "C:\Program Files\R\R-4.6.0\bin\Rscript.exe" --vanilla try-rs.R
#
# NOTE (headless only): keep the sf work in this file and load the package first
# (below). A bare inline `Rscript -e "sf::st_intersection(...)"` segfaults on the
# fresh R 4.6 build — a GDAL-init quirk, not a bug. The console and test suite run
# it fine.

suppressWarnings(suppressMessages({
  if (requireNamespace("pkgload", quietly = TRUE)) pkgload::load_all(".", quiet = TRUE) else library(haddquantify)
}))

# A classified habitat-unit layer, as a remote-sensing classifier would emit it:
# habitat_type + condition tier (+ an optional continuous condition in [0, 1]),
# plus the engine's impact columns. EPSG:3005 (BC Albers, metres) — matches R/gis.R.
mk <- function(a, b, y0, y1)
  sf::st_polygon(list(rbind(c(a, y0), c(b, y0), c(b, y1), c(a, y1), c(a, y0))))

classified_units <- sf::st_sf(
  unit_id           = c("U1", "U2", "U3"),
  habitat_type      = c("riffle", "scour_pool", "side_channel"),
  tier              = c("Moderate", "High", "High"),
  condition         = c(0.61, 0.93, 0.88),   # continuous variant; delete this line to use `tier`
  class_prob        = c(0.82, 0.94, 0.71),   # per-object classification confidence (RF vote margin)
  severity          = c(1.0, 0.5, 0.5),
  impact_type       = c("permanent", "design_life", "recovering"),
  duration_yr       = c(NA, 25, NA),
  residual_severity = c(0, 0, 0.10),
  recovery_yr       = c(NA, NA, 15),
  geometry = sf::st_sfc(mk(0, 60, 0, 12), mk(60, 130, 0, 12), mk(60, 110, 20, 30), crs = 3005))

footprint <- sf::st_sf(geometry = sf::st_sfc(mk(-5, 140, -5, 35), crs = 3005))

# The one call: classified sf layer -> engine-ready reaches (validated, stamped).
reaches <- hq_reaches_from_rs(footprint, classified_units)   # or: classifier_version = "my-run-2026"

cat("\n== hq_reaches_from_rs() ==\n")
cat("classifier_version:", attr(reaches, "classifier_version"),
    "| quality_method:", unique(reaches$quality_method), "\n\n")
print(as.data.frame(reaches)[, c("unit_id", "habitat_type", "quality", "class_prob",
                                 "quality_method", "area_m2", "severity", "impact_type")],
      row.names = FALSE)

loss <- calc_hadd(reaches)
cat(sprintf("\n== calc_hadd() ==\nTotal loss: %.1f HU.yr across %d reaches\n",
            attr(loss, "total_hu_yr"), nrow(loss)))

# ---- model diagnostics (plan §6 accuracy, §8 uncertainty) --------------------
# Always shows the version-of-record card; folds in MEASURED accuracy when the
# prototype outputs exist. Generate them once with:
#   Rscript --vanilla data-raw/prototype_m8_phase1_classify.R
diag <- hq_classifier_diagnostics()

cat("\n== hq_classifier_diagnostics() — version of record ==\n")
vor <- diag$version_of_record
cat(sprintf("  %-18s : %s\n", vor$field, vor$value), sep = "")

if (isTRUE(diag$measured)) {
  cat(sprintf("\n== measured accuracy (LOOCV, synthetic prototype) — overall %.0f%% ==\n",
              100 * diag$overall_accuracy))
  pc <- diag$per_class
  pc$producer <- sprintf("%.0f%%", 100 * pc$producer)
  pc$user     <- sprintf("%.0f%%", 100 * pc$user)
  print(as.data.frame(pc), row.names = FALSE)
  cat("\nConfusion matrix (rows = observed, cols = predicted):\n")
  print(diag$confusion)
  if (!is.null(diag$importance)) {
    cat("\nVariable importance (share):\n")
    print(as.data.frame(diag$importance), row.names = FALSE)
  }
} else {
  cat("\n(measured accuracy not found — run: Rscript --vanilla data-raw/prototype_m8_phase1_classify.R)\n")
}
