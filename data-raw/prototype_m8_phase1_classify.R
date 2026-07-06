# M8 prototype — first OBIA + Random Forest habitat classification on the synthetic
# Phase 0/1 test data. Stands up the classify-and-assess pipeline end to end so the
# M8 plan (docs/remote-sensing-habitat-classification-plan.md §4-§6) has a working
# skeleton to grow into. Run from the repo root:
#   Rscript data-raw/prototype_m8_phase1_classify.R
#
# OBIA framing: the classifier operates on OBJECTS (surveyed habitat-unit polygons),
# not pixels — each row of field_surveys.csv is one object with a feature vector.
#
# Classifier: a compact Random Forest built in BASE R (bootstrap bagging + random
# feature subspaces of rpart trees + majority vote). This keeps the lean-deps ethos
# (rpart ships with R; no ranger/randomForest install). Production would swap in
# `ranger` under Suggests — the fit/predict/assess scaffold below is unchanged.
#
# NOTE: n = 24 synthetic surveys is deliberately tiny (a prototype, not a validated
# model); accuracy is illustrative. The point is the pipeline: feature stack ->
# RF -> cross-validated confusion matrix / per-class accuracy -> variable importance,
# plus a spatial-block CV pass to show the autocorrelation-leakage guard (§6).

suppressWarnings(suppressMessages({
  if (requireNamespace("pkgload", quietly = TRUE)) pkgload::load_all(".", quiet = TRUE) else library(haddquantify)
}))
stopifnot(requireNamespace("rpart", quietly = TRUE))

DIR <- file.path("data-raw", "m8-testdata")
fs_path <- file.path(DIR, "field_surveys.csv")
if (!file.exists(fs_path)) {
  message("field_surveys.csv not found — generating test data first ...")
  invisible(capture.output(source("data-raw/build_m8_testdata.R")))
}
fs <- read.csv(fs_path, stringsAsFactors = FALSE)
set.seed(2026)                                   # deterministic AFTER any regen

## ---- feature stack (per-object RS features; §4) ---------------------------
feat <- with(fs, data.frame(
  ndvi, mndwi, chm_m, slope_pct, water_depth_m, water_temp_c,
  wetness    = mndwi - ndvi,                      # open water vs vegetation index
  turbulence = slope_pct / (water_depth_m + 0.05) # fast-shallow -> riffle/rapid proxy
))
type <- factor(fs$habitat_type_obs)                                  # Stage 1 target
tier <- factor(fs$tier_obs, levels = c("High","Moderate","Low","Negligible"))  # Stage 2

## ---- compact Random Forest (base R) ---------------------------------------
rf_fit <- function(X, y, ntree = 400, mtry = ceiling(ncol(X)/2), minsplit = 4) {
  y <- factor(y); lev <- levels(y); p <- ncol(X)
  trees <- feats <- vector("list", ntree)
  for (t in seq_len(ntree)) {
    b  <- sample(nrow(X), replace = TRUE)          # bagging (bootstrap rows)
    ss <- sample(p, mtry)                           # random subspace (feature subset)
    d  <- data.frame(.y = factor(y[b], levels = lev), X[b, ss, drop = FALSE])
    trees[[t]] <- rpart::rpart(.y ~ ., d, method = "class",
                    control = rpart::rpart.control(minsplit = minsplit, cp = 0, xval = 0))
    feats[[t]] <- ss
  }
  structure(list(trees = trees, feats = feats, lev = lev), class = "rf_mini")
}
rf_predict <- function(m, X) {
  V <- matrix(0, nrow(X), length(m$lev), dimnames = list(NULL, m$lev))
  for (t in seq_along(m$trees)) {
    pr  <- as.character(predict(m$trees[[t]], X[, m$feats[[t]], drop = FALSE], type = "class"))
    idx <- cbind(seq_len(nrow(X)), match(pr, m$lev))
    V[idx] <- V[idx] + 1
  }
  list(class = m$lev[max.col(V, ties.method = "first")], votes = V / rowSums(V))
}

## ---- accuracy assessment (§6) ---------------------------------------------
assess <- function(obs, pred, lev) {
  obs <- factor(obs, levels = lev); pred <- factor(pred, levels = lev)
  cm  <- table(observed = obs, predicted = pred)
  list(cm = cm, oa = sum(diag(cm)) / sum(cm),
       pa = diag(cm) / pmax(1, rowSums(cm)),      # producer's accuracy
       ua = diag(cm) / pmax(1, colSums(cm)))      # user's accuracy
}
cv_predict <- function(X, y, folds, ...) {
  pred <- rep(NA_character_, length(y))
  for (f in sort(unique(folds))) {
    te <- which(folds == f); tr <- which(folds != f)
    pred[te] <- rf_predict(rf_fit(X[tr, , drop = FALSE], y[tr], ...), X[te, , drop = FALSE])$class
  }
  pred
}

n <- nrow(feat); lev_t <- levels(type)
loo    <- cv_predict(feat, type, folds = seq_len(n))                      # random CV (leave-one-out)
a_loo  <- assess(type, loo, lev_t)
blk    <- cut(fs$easting, quantile(fs$easting, (0:3)/3), include.lowest = TRUE, labels = FALSE)
sp     <- cv_predict(feat, type, folds = blk)                            # spatial-block CV (leakage guard)
a_sp   <- assess(type, sp, lev_t)

rf  <- rf_fit(feat, type)                                                # final model
imp <- setNames(numeric(ncol(feat)), colnames(feat))                     # variable importance
for (tr in rf$trees) { vi <- tr$variable.importance; if (!is.null(vi)) imp[names(vi)] <- imp[names(vi)] + vi }
imp <- sort(imp / sum(imp), decreasing = TRUE)

tier_cv <- cv_predict(feat, tier, folds = seq_len(n))                    # Stage 2: condition tier
a_tier  <- assess(tier, tier_cv, levels(tier))

## ---- report ---------------------------------------------------------------
cat(sprintf("\nM8 Phase 1 prototype — OBIA + Random Forest on %d synthetic surveys, %d classes\n",
            n, length(lev_t)))
cat(sprintf("Features (%d): %s\n", ncol(feat), paste(colnames(feat), collapse = ", ")))
cat(sprintf("RF: %d rpart trees, mtry=%d (base R; production -> ranger)\n\n", length(rf$trees), ceiling(ncol(feat)/2)))

cat(sprintf("STAGE 1 habitat type — overall accuracy: random(LOO) %.0f%%  |  spatial-block %.0f%%\n",
            100*a_loo$oa, 100*a_sp$oa))
cat("  (spatial-block < random CV is the expected autocorrelation-leakage signal, §6)\n\n")
cat("Confusion matrix (LOOCV; rows = observed, cols = predicted):\n")
print(a_loo$cm)
cat("\nPer-class accuracy (LOOCV):\n")
print(data.frame(class = lev_t,
                 producer = sprintf("%.0f%%", 100*a_loo$pa),
                 user     = sprintf("%.0f%%", 100*a_loo$ua)), row.names = FALSE)
cat("\nVariable importance (share):\n")
print(data.frame(feature = names(imp), importance = sprintf("%.2f", imp)), row.names = FALSE)
cat(sprintf("\nSTAGE 2 condition tier — overall accuracy (LOOCV): %.0f%%\n", 100*a_tier$oa))

## ---- save outputs (git-ignored) -------------------------------------------
write.csv(as.data.frame.matrix(a_loo$cm), file.path(DIR, "phase1_confusion_loocv.csv"))
write.csv(data.frame(feature = names(imp), importance = round(as.numeric(imp), 3)),
          file.path(DIR, "phase1_importance.csv"), row.names = FALSE)
write.csv(data.frame(survey_id = fs$survey_id, observed = as.character(type),
                     pred_random_cv = loo, pred_spatial_cv = sp),
          file.path(DIR, "phase1_predictions.csv"), row.names = FALSE)
cat(sprintf("\nWrote confusion / importance / predictions to %s/ (git-ignored).\n", DIR))
cat("Next (Phase 2-3): real OBIA segmentation on imagery + ranger, then apply to the\n",
    "AOI units and round-trip predicted vs true types through calc_hadd (uncertainty, §8).\n", sep = "")
