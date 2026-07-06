# Reproducible builder for the remote-sensing classifier manifest — the M8
# version-of-record, mirroring data-raw/build_coefficients.R for the coefficient
# library (Phase 5, t78). Writes inst/extdata/hq_classifier_manifest.csv, read at
# runtime by hq_classifier_manifest(). Run from the repo root:
#   Rscript data-raw/build_classifier_manifest.R
#
# If the Phase-1 prototype outputs exist (data-raw/m8-testdata/phase1_confusion_
# loocv.csv, produced by data-raw/prototype_m8_phase1_classify.R), the measured
# leave-one-out overall accuracy is folded in; otherwise the illustrative label is
# kept. Provenance grade stays `provisional` until a stratified reference sample
# and area-adjusted accuracy (Olofsson 2014) are reported on real imagery.

OUT <- file.path("inst", "extdata", "hq_classifier_manifest.csv")
dir.create(dirname(OUT), showWarnings = FALSE, recursive = TRUE)

# Measured LOOCV overall accuracy from the prototype, if available.
overall_accuracy <- "illustrative-only (synthetic n=24)"
cm_path <- file.path("data-raw", "m8-testdata", "phase1_confusion_loocv.csv")
if (file.exists(cm_path)) {
  cm <- as.matrix(read.csv(cm_path, row.names = 1, check.names = FALSE))
  oa <- sum(diag(cm)) / sum(cm)
  overall_accuracy <- sprintf("LOOCV %.0f%% on synthetic n=%d (illustrative)", 100 * oa, sum(cm))
}

manifest <- data.frame(
  classifier_version = "0.1.0-prototype",
  provenance_grade   = "provisional",
  algorithm          = "OBIA + Random Forest (base-R rpart bagging; production -> ranger)",
  training_data      = "synthetic Blackwater Creek FHAP/RISC/TEM surveys (data-raw/build_m8_testdata.R)",
  n_training         = 24L,
  features           = "ndvi; mndwi; chm_m; slope_pct; water_depth_m; water_temp_c; wetness; turbulence",
  hyperparameters    = "ntree=400; mtry=4; minsplit=4; seed=2026",
  overall_accuracy   = overall_accuracy,
  accuracy_basis     = paste("LOOCV + spatial-block CV; area-adjusted accuracy + CIs (Olofsson 2014)",
                             "and quantity/allocation (Pontius 2011) pending real reference data"),
  crs                = "EPSG:3005",
  notes              = paste("Prototype on SYNTHETIC data - NOT a validated model",
                             "(docs/remote-sensing-habitat-classification-plan.md Phases 3-4 open).",
                             "Grade stays provisional until a stratified reference sample and",
                             "area-adjusted accuracy are reported on real imagery."),
  stringsAsFactors = FALSE)

write.csv(manifest, OUT, row.names = FALSE)
cat(sprintf("Wrote %s (%d version-of-record row).\n", OUT, nrow(manifest)))
cat(sprintf("  classifier_version : %s (%s)\n", manifest$classifier_version, manifest$provenance_grade))
cat(sprintf("  overall_accuracy   : %s\n", manifest$overall_accuracy))
