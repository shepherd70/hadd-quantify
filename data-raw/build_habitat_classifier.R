# Build the M8 remote-sensing habitat classifier (Phase 3-5; t76/t78) and its
# version-stamped manifest + sources register. This mirrors data-raw/build_coefficients.R:
# a reproducible, R-authoritative build script that trains the model from staged inputs
# and writes the small, auditable, committed artifacts (inst/extdata/*.csv), while the
# heavy outputs (the fitted model, the classified layer) land git-ignored in data-raw/.
#
# Run from the repo root:
#   Rscript data-raw/build_habitat_classifier.R
#
# Classifier: a compact, seed-deterministic Random Forest in BASE R (bootstrap bagging +
# random feature subspaces of rpart trees + majority vote) -- keeps the lean-deps ethos
# (rpart ships with R; declared under Suggests). Production at scale swaps in `ranger`;
# the fit/predict/assess contract and the package's integration path are unchanged.
#
# NOTE: n = 24 SYNTHETIC surveys is a deliberate prototype, not a validated model. The
# manifest records this ("prototype-synthetic"); accuracy figures are illustrative and
# demonstrate the pipeline (feature stack -> two-stage RF -> accuracy -> classified layer
# -> engine), not a fielded result.

suppressWarnings(suppressMessages({
  if (requireNamespace("pkgload", quietly = TRUE)) pkgload::load_all(".", quiet = TRUE) else library(haddquantify)
  library(sf)
}))
stopifnot(requireNamespace("rpart", quietly = TRUE))

CLASSIFIER_VERSION <- "0.1.0-prototype-synthetic"
DIR <- file.path("data-raw", "m8-testdata")
set.seed(2026)

## ---- staged inputs (regenerate the synthetic AOI + surveys if absent) ------
rds_path <- file.path(DIR, "m8_testdata.rds")
if (!file.exists(rds_path)) {
  message("synthetic test data not found -- generating first ...")
  invisible(capture.output(source("data-raw/build_m8_testdata.R")))
}
td <- readRDS(rds_path)
fs <- td$field_surveys
set.seed(2026)                                    # deterministic AFTER any regen

FEATURES <- c("ndvi", "mndwi", "chm_m", "slope_pct", "water_depth_m", "water_temp_c",
              "wetness", "turbulence")
mk_features <- function(d) with(d, data.frame(
  ndvi, mndwi, chm_m, slope_pct, water_depth_m, water_temp_c,
  wetness    = mndwi - ndvi,                       # open-water vs vegetation
  turbulence = slope_pct / (water_depth_m + 0.05)  # fast-shallow -> riffle/rapid proxy
))
feat <- mk_features(fs)
type <- factor(fs$habitat_type_obs)
tier <- factor(fs$tier_obs, levels = c("High", "Moderate", "Low", "Negligible"))

## ---- compact Random Forest (base R; production -> ranger) ------------------
rf_fit <- function(X, y, ntree = 400, mtry = ceiling(ncol(X) / 2), minsplit = 4) {
  y <- factor(y); lev <- levels(y); p <- ncol(X)
  trees <- feats <- vector("list", ntree)
  for (t in seq_len(ntree)) {
    b <- sample(nrow(X), replace = TRUE)           # bagging (bootstrap rows)
    ss <- sample(p, mtry)                            # random feature subspace
    d <- data.frame(.y = factor(y[b], levels = lev), X[b, ss, drop = FALSE])
    trees[[t]] <- rpart::rpart(.y ~ ., d, method = "class",
                   control = rpart::rpart.control(minsplit = minsplit, cp = 0, xval = 0))
    feats[[t]] <- ss
  }
  structure(list(trees = trees, feats = feats, lev = lev, mtry = mtry, ntree = ntree),
            class = "rf_mini")
}
rf_predict <- function(m, X) {
  V <- matrix(0, nrow(X), length(m$lev), dimnames = list(NULL, m$lev))
  for (t in seq_along(m$trees)) {
    pr <- as.character(predict(m$trees[[t]], X[, m$feats[[t]], drop = FALSE], type = "class"))
    idx <- cbind(seq_len(nrow(X)), match(pr, m$lev))
    V[idx] <- V[idx] + 1
  }
  V <- V / rowSums(V)
  list(class = m$lev[max.col(V, ties.method = "first")],
       prob = V[cbind(seq_len(nrow(X)), max.col(V, ties.method = "first"))], votes = V)
}
cv_predict <- function(X, y, folds, ...) {
  pred <- rep(NA_character_, length(y))
  for (f in sort(unique(folds))) {
    te <- which(folds == f); tr <- which(folds != f)
    pred[te] <- rf_predict(rf_fit(X[tr, , drop = FALSE], y[tr], ...), X[te, , drop = FALSE])$class
  }
  pred
}

## ---- accuracy assessment (plan 6; dogfoods hq_rs_accuracy) -----------------
n <- nrow(feat)
loo <- cv_predict(feat, type, folds = seq_len(n))                      # random leave-one-out
blk <- cut(fs$easting, stats::quantile(fs$easting, (0:3) / 3), include.lowest = TRUE, labels = FALSE)
sp <- cv_predict(feat, type, folds = blk)                             # spatial-block CV (leakage guard)
acc_loo <- hq_rs_accuracy(type, loo)
acc_sp <- hq_rs_accuracy(type, sp)
tier_cv <- cv_predict(feat, tier, folds = seq_len(n))                 # Stage 2
acc_tier <- hq_rs_accuracy(tier, tier_cv, classes = levels(tier))

## ---- final models + a classified example AOI layer -------------------------
rf_type <- rf_fit(feat, type)
rf_tier <- rf_fit(feat, tier)

# Attach per-object features to the AOI habitat units from the class-conditional feature
# means learned from the surveys (+ small seeded jitter), then classify -- a self-contained
# demonstration of the classify -> validate -> engine round-trip on the synthetic AOI.
hu <- td$habitat_units
mu <- aggregate(feat, list(cls = as.character(type)), mean)
rownames(mu) <- mu$cls
jit <- function(v, s) v + stats::rnorm(length(v), 0, s)
unit_feat <- do.call(rbind, lapply(hu$habitat_type, function(cl) mu[cl, FEATURES, drop = FALSE]))
for (nm in FEATURES) unit_feat[[nm]] <- jit(unit_feat[[nm]], 0.02 * stats::sd(feat[[nm]]))
pt <- rf_predict(rf_type, unit_feat)
pc <- rf_predict(rf_tier, unit_feat)

classified <- hu
classified$habitat_type <- pt$class                 # predicted mesohabitat type (Stage 1)
classified$tier <- pc$class                          # predicted condition tier (Stage 2)
classified$class_prob <- round(pt$prob, 3)           # per-object type probability (plan 6)
# Stage-2 tier probabilities -> a quality range (condition-tier CI -> quality range, plan 8):
qb <- hq_rs_quality_bounds(pc$votes, classified$habitat_type)
classified$quality      <- qb$quality                # argmax-tier point quality
classified$quality_low  <- qb$quality_low            # plausible-tier envelope (feeds t36)
classified$quality_high <- qb$quality_high
attr(classified, "classifier_version") <- CLASSIFIER_VERSION

## ---- prove the classified layer flows through the engine -------------------
reaches <- hq_reaches_from_rs(td$footprint, classified)  # validate + method switch
loss <- calc_hadd(reaches)
gain <- calc_offset_lift(sf::st_drop_geometry(td$offsets))
balance <- net_balance(loss, gain)
type_recovered <- mean(classified$habitat_type == hu$habitat_type)

# Classification uncertainty -> HU.yr interval (t36) and a DFO-ready workbook (t78):
iv <- hq_calc_interval(reaches, sf::st_drop_geometry(td$offsets))
wb_path <- file.path(DIR, "aoi_rs_workbook.xlsx")
hq_write_workbook(
  reaches, sf::st_drop_geometry(td$offsets), wb_path,
  provenance = c(quality_method = "remote_sensing",
                 classifier_version = CLASSIFIER_VERSION,
                 habitat_map = "docs/figures/fig-habitat-map.png",
                 stage1_type_oa_random_cv = sprintf("%.0f%%", 100 * acc_loo$overall),
                 stage2_tier_oa_random_cv = sprintf("%.0f%%", 100 * acc_tier$overall),
                 status = "SYNTHETIC prototype - illustrative, not a validated model"),
  interval = iv)

## ---- sources register (RS/ML method citations) -----------------------------
sources <- data.frame(
  source_id = sprintf("RS%d", seq_len(9)),
  citation = c(
    "Belgiu, M. & Dragut, L. (2016) Random forest in remote sensing: a review. ISPRS J. Photogramm. Remote Sens. 114:24-31.",
    "Breiman, L. (2001) Random forests. Machine Learning 45:5-32.",
    "Olofsson, P. et al. (2014) Good practices for estimating area and assessing accuracy of land change. Remote Sens. Environ. 148:42-57.",
    "Pontius, R.G. & Millones, M. (2011) Death to Kappa. Int. J. Remote Sens. 32:4407-4429.",
    "McFeeters, S.K. (1996) NDWI for open water features. Int. J. Remote Sens. 17:1425-1432.",
    "Xu, H. (2006) MNDWI for open water in remotely sensed imagery. Int. J. Remote Sens. 27:3025-3033.",
    "Roberts, D.R. et al. (2017) Cross-validation strategies for spatial data. Ecography 40:913-929.",
    "Meyer, H. & Pebesma, E. (2021) Area of applicability of spatial prediction models. Methods Ecol. Evol. 12:1620-1633.",
    "Blaschke, T. (2010) Object based image analysis for remote sensing. ISPRS J. Photogramm. Remote Sens. 65:2-16."),
  role = c("RF-in-remote-sensing basis", "random-forest method",
           "area-adjusted accuracy + CIs", "quantity/allocation disagreement",
           "NDWI water index", "MNDWI water index", "spatial-block cross-validation",
           "extrapolation / area-of-applicability", "OBIA object-based framework"),
  stringsAsFactors = FALSE)

## ---- version-stamped manifest (committed, auditable) -----------------------
manifest <- data.frame(
  classifier_version   = CLASSIFIER_VERSION,
  status               = "prototype (synthetic, n=24) -- illustrative pipeline, NOT a validated model; two-stage OBIA + base-R Random Forest",
  method               = "OBIA + Random Forest (base R: bagged rpart, random subspaces); production -> ranger",
  target_stage1        = "habitat_type (12-class locked vocabulary; 6 mapped in the synthetic AOI)",
  target_stage2        = "condition tier (High/Moderate/Low/Negligible)",
  n_train              = n,
  n_features           = length(FEATURES),
  features             = paste(FEATURES, collapse = "; "),
  ntree                = rf_type$ntree,
  mtry                 = rf_type$mtry,
  oa_stage1_random_cv  = round(acc_loo$overall, 3),
  oa_stage1_spatial_cv = round(acc_sp$overall, 3),
  oa_stage2_random_cv  = round(acc_tier$overall, 3),
  sources_ref          = "inst/extdata/hq_classifier_sources.csv",
  plan_ref             = "docs/remote-sensing-habitat-classification-plan.md; docs/methods.md 4.5",
  notes                = "Trained on synthetic FHAP/RISC/TEM surrogate surveys (data-raw/build_m8_testdata.R). Accuracy illustrative. Grade: provisional until fielded.",
  stringsAsFactors = FALSE)

utils::write.csv(sources, "inst/extdata/hq_classifier_sources.csv", row.names = FALSE)
utils::write.csv(manifest, "inst/extdata/hq_classifier_manifest.csv", row.names = FALSE)

## ---- heavy / example outputs (git-ignored data-raw) ------------------------
saveRDS(list(rf_type = rf_type, rf_tier = rf_tier), file.path(DIR, "classifier_model.rds"))
sf::st_write(classified, file.path(DIR, "aoi_classified.gpkg"), delete_dsn = TRUE, quiet = TRUE)
utils::write.csv(as.data.frame.matrix(acc_loo$confusion),
                 file.path(DIR, "classifier_confusion_loocv.csv"))
utils::write.csv(as.data.frame.matrix(acc_tier$confusion),
                 file.path(DIR, "classifier_tier_confusion_cv.csv"))

## ---- report ----------------------------------------------------------------
cat(sprintf("\nBuilt M8 habitat classifier %s (SYNTHETIC prototype)\n", CLASSIFIER_VERSION))
cat(sprintf("  Stage 1 type : OA random-CV %.0f%% | spatial-block %.0f%% (leakage-guarded)\n",
            100 * acc_loo$overall, 100 * acc_sp$overall))
cat(sprintf("  Stage 2 tier : OA random-CV %.0f%%\n", 100 * acc_tier$overall))
cat(sprintf("  Disagreement (Pontius): quantity %.3f + allocation %.3f = %.3f (== 1-OA %.3f)\n",
            acc_loo$disagreement["quantity"], acc_loo$disagreement["allocation"],
            acc_loo$disagreement["total"], 1 - acc_loo$overall))
cat(sprintf("  Classified AOI layer: %d units, %.0f%% recovered their true type\n",
            nrow(classified), 100 * type_recovered))
cat("  Round-trip through hq_reaches_from_rs -> calc_hadd -> net_balance:\n")
print(as.data.frame(balance), row.names = FALSE)
cat(sprintf("  quality_method stamped: %s | classifier_version: %s\n",
            attr(reaches, "quality_method"), attr(reaches, "classifier_version")))
cat("  Classification uncertainty -> HU.yr interval (tier CI -> quality range -> t36):\n")
print(iv)
cat(sprintf("  DFO workbook (provenance + Uncertainty sheet): %s\n", wb_path))
cat("\nWrote inst/extdata/hq_classifier_manifest.csv + hq_classifier_sources.csv (committed);\n")
cat(sprintf("model + classified layer + accuracy tables + workbook -> %s/ (git-ignored).\n", DIR))
cat("Habitat map: Rscript docs/figures/make_habitat_map.R -> docs/figures/fig-habitat-map.png\n")
