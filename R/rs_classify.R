# M8 Phase 5 — remote-sensing classification as a fourth, selectable quality
# method (docs/remote-sensing-habitat-classification-plan.md §7; tracker t78).
#
# Design: the classifier is a *feeder*, not a new engine term. Its deliverable is
# a classified habitat-unit `sf` layer carrying the two keys the engine already
# understands - `habitat_type` (a locked library class) and a condition `tier`
# (and/or a continuous `condition` in [0, 1]). This module (a) validates and
# version-stamps that layer with the same CRS discipline as R/gis.R and the same
# graded-provenance discipline as the coefficient library, and (b) flows it into
# the existing hq_reaches_from_sf() -> calc_hadd() path, tagging every output with
# `quality_method = "remote_sensing"` and the `classifier_version` of record.
# The classifier itself (Phases 1-4) is prototyped on synthetic data in
# data-raw/prototype_m8_phase1_classify.R; this module is the integration seam.

#' Remote-sensing classifier manifest (version-of-record)
#'
#' The version-of-record for the remote-sensing habitat classifier, mirroring
#' [hq_library_manifest] for the coefficient library (M8 Phase 5, t78). Read from
#' the shipped `inst/extdata/hq_classifier_manifest.csv`; rebuilt reproducibly by
#' `data-raw/build_classifier_manifest.R`. A submitted project pins to a fixed
#' `classifier_version` exactly as it pins the coefficient-library version.
#'
#' @return A tibble with one row per classifier version of record
#'   (`classifier_version`, `provenance_grade`, `algorithm`, `training_data`,
#'   `n_training`, `features`, `hyperparameters`, `overall_accuracy`,
#'   `accuracy_basis`, `crs`, `notes`).
#' @export
hq_classifier_manifest <- function() {
  path <- system.file("extdata", "hq_classifier_manifest.csv", package = "haddquantify")
  if (!nzchar(path)) stop("classifier manifest not found; rebuild with data-raw/build_classifier_manifest.R", call. = FALSE)
  tibble::as_tibble(utils::read.csv(path, stringsAsFactors = FALSE))
}

# Default classifier version of record (first manifest row); "unversioned" if the
# manifest is unavailable (e.g. package not yet installed).
.hq_classifier_version <- function() {
  m <- tryCatch(hq_classifier_manifest(), error = function(e) NULL)
  if (is.null(m) || !nrow(m)) return("unversioned")
  as.character(m$classifier_version[[1]])
}

#' Quality from the remote-sensing classification method
#'
#' The M8 fourth quality-scoring method (methods.md §4.5). Because the classifier
#' emits the same keys as the categorical method (§4.2), quality is resolved on
#' the identical `Quality = type_base x condition` basis (D1) - no new engine term
#' is introduced. Two variants:
#' \itemize{
#'   \item **categorical** (default): a condition `tier` -> [hq_quality_categorical()];
#'   \item **continuous**: a per-object `condition` in `[0, 1]` (e.g. an RF
#'     condition score) fed straight into `type_base x condition` via [hq_quality()],
#'     with the categorical tier retained separately as the defensible reporting bin.
#' }
#' `condition` takes precedence when both are supplied.
#'
#' @param habitat_type One of the locked [hq_habitat_base] `habitat_type` classes.
#' @param tier Condition tier (one of [hq_quality_tiers]); used when `condition` is `NULL`.
#' @param condition Optional continuous condition in `[0, 1]` (the continuous variant).
#' @param tiers Condition-tier table (defaults to [hq_quality_tiers]).
#' @param base Habitat-type base-value table (defaults to [hq_habitat_base]).
#' @return Quality in `[0, 1]`.
#' @export
#' @examples
#' hq_quality_remote_sensing("riffle", tier = "High")        # categorical: 0.45 x 1.00
#' hq_quality_remote_sensing("run", condition = 0.72)        # continuous:  0.50 x 0.72
hq_quality_remote_sensing <- function(habitat_type, tier = NULL, condition = NULL,
                                      tiers = hq_quality_tiers, base = hq_habitat_base) {
  bi <- match(habitat_type, base$habitat_type)
  if (anyNA(bi)) {
    stop("unknown habitat_type: ", paste(unique(habitat_type[is.na(bi)]), collapse = ", "),
         call. = FALSE)
  }
  if (!is.null(condition)) {
    return(hq_quality(base$base_value[bi], condition))   # continuous variant
  }
  if (!is.null(tier)) {
    return(hq_quality_categorical(tier, habitat_type, tiers = tiers, base = base))
  }
  stop("provide either a continuous `condition` in [0, 1] or a categorical `tier`", call. = FALSE)
}

#' Validate and version-stamp a remote-sensing classified habitat-unit layer
#'
#' Guards a classifier's output before it reaches the engine (M8 Phase 5, t78).
#' Mirrors the CRS discipline of `R/gis.R` (reject missing / geographic CRS so
#' areas are never computed in degrees) and the label discipline of
#' [hq_quality_categorical()] (every `habitat_type` must be a locked library class
#' and every `tier` a known condition tier). Stamps the returned layer with a
#' `classifier_version` attribute and `quality_method = "remote_sensing"`.
#'
#' @param x An `sf` habitat-unit polygon layer with a `habitat_type` column and at
#'   least one of: a condition `tier`, a continuous `condition` in `[0, 1]`, or a
#'   pre-computed `quality`. An optional per-object `class_prob` in `[0, 1]`
#'   (classification confidence) is validated and carried through as a diagnostic.
#' @param classifier_version Version of record to stamp; defaults to the first row
#'   of [hq_classifier_manifest()].
#' @param tiers Condition-tier table (defaults to [hq_quality_tiers]).
#' @param base Habitat-type base-value table (defaults to [hq_habitat_base]).
#' @return `x`, validated, with `classifier_version` and `quality_method`
#'   attributes attached.
#' @export
hq_rs_classified_layer <- function(x, classifier_version = NULL,
                                   tiers = hq_quality_tiers, base = hq_habitat_base) {
  if (!inherits(x, "sf")) stop("classified_units must be an sf object", call. = FALSE)
  if (is.na(sf::st_crs(x))) {
    stop("classified_units has no CRS; set a projected (metric) CRS", call. = FALSE)
  }
  if (isTRUE(sf::st_is_longlat(x))) {
    stop("classified_units is in geographic coordinates; project to a metric CRS first",
         call. = FALSE)
  }
  if (is.null(x$habitat_type)) {
    stop("classified_units needs a `habitat_type` column", call. = FALSE)
  }
  bad <- setdiff(unique(x$habitat_type), base$habitat_type)
  if (length(bad)) {
    stop("unknown habitat_type(s) not in the locked library: ", paste(bad, collapse = ", "),
         call. = FALSE)
  }

  has_tier <- !is.null(x$tier)
  has_cond <- !is.null(x$condition)
  has_qual <- !is.null(x$quality)
  if (!has_tier && !has_cond && !has_qual) {
    stop("classified_units needs a `tier`, a continuous `condition` in [0, 1], or a `quality` column",
         call. = FALSE)
  }
  if (has_tier) {
    bad_t <- setdiff(unique(x$tier[!is.na(x$tier)]), tiers$tier)
    if (length(bad_t)) {
      stop("unknown condition tier(s): ", paste(bad_t, collapse = ", "), call. = FALSE)
    }
  }
  if (has_cond) {
    if (!is.numeric(x$condition) || any(x$condition < 0 | x$condition > 1, na.rm = TRUE)) {
      stop("`condition` must be numeric in [0, 1]", call. = FALSE)
    }
  }
  # Optional per-object classification confidence (RF class probability / vote
  # margin) - a diagnostic carried through to the reaches (plan §8 uncertainty).
  if (!is.null(x$class_prob)) {
    if (!is.numeric(x$class_prob) || any(x$class_prob < 0 | x$class_prob > 1, na.rm = TRUE)) {
      stop("`class_prob` must be numeric in [0, 1]", call. = FALSE)
    }
  }

  if (is.null(classifier_version)) classifier_version <- .hq_classifier_version()
  attr(x, "classifier_version") <- classifier_version
  attr(x, "quality_method") <- "remote_sensing"
  x
}

#' Build engine-ready reaches from a remote-sensing classified layer
#'
#' The remote-sensing analogue of [hq_reaches_from_sf()] (M8 Phase 5, t78):
#' validates and version-stamps the classified layer ([hq_rs_classified_layer()]),
#' intersects it with the impact footprint ([hq_intersect_footprint()]), resolves
#' `quality` (continuous `condition` if present, else the categorical `tier`), and
#' returns a [calc_hadd()]-ready reaches table tagged with
#' `quality_method = "remote_sensing"` and the `classifier_version` of record. The
#' terminal `sf -> calc_hadd()` path is unchanged - this only records provenance.
#'
#' @param footprint An `sf`/`sfc` impact footprint (unioned before intersection).
#' @param classified_units An `sf` classified habitat-unit layer (see
#'   [hq_rs_classified_layer()]).
#' @param min_area_m2 Drop intersection slivers below this area (default 1 m2).
#' @param classifier_version Version of record to stamp; defaults to the manifest.
#' @return A tibble of reaches ready for [calc_hadd()], with an added
#'   `quality_method` column and a `classifier_version` attribute.
#' @export
hq_reaches_from_rs <- function(footprint, classified_units, min_area_m2 = 1,
                               classifier_version = NULL) {
  cu <- hq_rs_classified_layer(classified_units, classifier_version = classifier_version)
  ver <- attr(cu, "classifier_version")

  xi <- hq_intersect_footprint(footprint, cu, min_area_m2 = min_area_m2)
  # Continuous-condition variant takes precedence when present and quality is not
  # already supplied; otherwise hq_build_reaches() derives it from tier + type.
  if (is.null(xi$quality) && !is.null(xi$condition)) {
    xi$quality <- hq_quality_remote_sensing(xi$habitat_type, condition = xi$condition)
  }

  reaches <- hq_build_reaches(xi)
  reaches$quality_method <- "remote_sensing"
  attr(reaches, "classifier_version") <- ver
  attr(reaches, "quality_method") <- "remote_sensing"
  reaches
}

#' Remote-sensing classifier diagnostics
#'
#' Assembles the model diagnostics for a classifier run (plan §6 accuracy, §8
#' uncertainty). Always returns the version-of-record card from
#' [hq_classifier_manifest()]; when the prototype's accuracy outputs are present
#' (written by `data-raw/prototype_m8_phase1_classify.R`, git-ignored) it also
#' folds in the **measured** overall accuracy, per-class producer's / user's
#' accuracy, the confusion matrix, and variable importance. Kept out of the shipped
#' data objects on purpose: until real, spatially-validated accuracy exists
#' (Phases 3-4, t76/t77), the only version-of-record is the provisional manifest.
#'
#' @param dir Directory holding the prototype accuracy CSVs
#'   (`phase1_confusion_loocv.csv`, `phase1_importance.csv`); default
#'   `data-raw/m8-testdata`. Missing files are skipped (manifest-only diagnostics).
#' @param manifest Classifier manifest (defaults to [hq_classifier_manifest()]).
#' @return A list with `version_of_record` (a field/value tibble) and `measured`
#'   (logical). When measured diagnostics are available it also carries
#'   `overall_accuracy`, `per_class` (tibble), `confusion` (matrix), and
#'   `importance` (tibble).
#' @export
hq_classifier_diagnostics <- function(dir = file.path("data-raw", "m8-testdata"),
                                      manifest = hq_classifier_manifest()) {
  m <- manifest[1, , drop = FALSE]
  vor <- tibble::tibble(field = names(m),
                        value = vapply(m, as.character, character(1), USE.NAMES = FALSE))
  out <- list(version_of_record = vor, measured = FALSE)

  cm_path  <- file.path(dir, "phase1_confusion_loocv.csv")
  imp_path <- file.path(dir, "phase1_importance.csv")
  if (file.exists(cm_path)) {
    cm <- as.matrix(utils::read.csv(cm_path, row.names = 1, check.names = FALSE))
    d  <- diag(cm)
    out$measured         <- TRUE
    out$overall_accuracy <- sum(d) / sum(cm)
    out$per_class <- tibble::tibble(
      class    = rownames(cm),
      n        = as.integer(rowSums(cm)),
      producer = as.numeric(d / pmax(1, rowSums(cm))),   # producer's accuracy
      user     = as.numeric(d / pmax(1, colSums(cm))))   # user's accuracy
    out$confusion <- cm
  }
  if (file.exists(imp_path)) {
    out$importance <- tibble::as_tibble(utils::read.csv(imp_path, stringsAsFactors = FALSE))
  }
  out
}
