# Remote-sensing habitat classification -- engine-integration module (M8, Phase 5;
# t76/t78, addresses t47). This is the *runtime contract* between a remotely-sensed,
# machine-classified habitat-unit layer and the existing engine. It does three things:
#
#   1. hq_rs_validate_layer() -- the defensibility gate. A classified layer must clear
#      the same bar as the coefficient library: a projected (metric) CRS, class labels
#      drawn from the locked v1.0 vocabulary, and a classifier_version stamp.
#   2. hq_reaches_from_rs()   -- the "method switch" (methods.md 4.5). Validates, then
#      hands the layer to the existing GIS path (hq_reaches_from_sf -> calc_hadd),
#      recording `remote_sensing` as the quality method and carrying the classifier
#      version onto the result.
#   3. hq_rs_accuracy()       -- the accuracy report (plan 6) that must ship WITH any
#      map: confusion matrix + producer/user accuracy, Pontius & Millones (2011)
#      disagreement instead of kappa, and Olofsson et al. (2014) area-adjusted area
#      estimates with confidence intervals.
#
# The classifier itself (a two-stage OBIA + Random Forest) is *trained* in
# data-raw/build_habitat_classifier.R -- mirroring how data-raw/build_coefficients.R
# builds the locked library. The package consumes the versioned OUTPUT (a classified
# sf layer + a manifest), it does not ship the estimator, keeping the public API lean
# and the heavy/ML dependencies out of Imports (lean-deps ethos).

#' Validate a remotely-sensed classified habitat-unit layer
#'
#' The defensibility gate a machine-classified layer must clear before the engine will
#' trust it (M8, methods.md 4.5). It mirrors the CRS discipline of
#' [hq_intersect_footprint()] -- a missing or geographic CRS is rejected so areas are
#' never computed in degrees -- and adds the version-lock discipline of the coefficient
#' library: the layer must carry a `classifier_version`, and any `habitat_type` / `tier`
#' labels must come from the locked v1.0 vocabulary the engine understands.
#'
#' @param x An `sf` layer of classified habitat-unit polygons. Must carry either
#'   `habitat_type` + `tier` (consumed by [hq_quality_categorical()]) or a numeric
#'   `quality` column in `[0, 1]` (a continuous condition; methods.md 4.5).
#' @param classifier_version Version stamp of the classifier that produced `x`; defaults
#'   to `attr(x, "classifier_version")`. Required -- an unstamped layer is not auditable.
#' @param require_probability If `TRUE` (default), warn when no per-object class
#'   probability / confidence column (`class_prob` or `confidence`) is present; the plan
#'   ships per-object uncertainty *with* the map (plan 6).
#' @param base,tiers The locked habitat-type and condition-tier tables the labels are
#'   checked against (default to the shipped [hq_habitat_base] / [hq_quality_tiers]).
#' @return The validated layer `x`, invisibly, with `classifier_version` set as an
#'   attribute. Throws on any failure.
#' @seealso [hq_reaches_from_rs()], [hq_intersect_footprint()]
#' @export
hq_rs_validate_layer <- function(x,
                                 classifier_version = attr(x, "classifier_version"),
                                 require_probability = TRUE,
                                 base = hq_habitat_base,
                                 tiers = hq_quality_tiers) {
  if (!inherits(x, "sf")) {
    stop("classified layer must be an sf object", call. = FALSE)
  }
  if (is.na(sf::st_crs(x))) {
    stop("classified layer has no CRS; set a projected (metric) CRS", call. = FALSE)
  }
  if (isTRUE(sf::st_is_longlat(x))) {
    stop("classified layer is in geographic coordinates; project to a metric CRS first",
         call. = FALSE)
  }
  if (is.null(classifier_version) || is.na(classifier_version) ||
      !nzchar(as.character(classifier_version))) {
    stop("classified layer has no classifier_version; a remotely-sensed layer must be ",
         "version-stamped to be auditable (methods.md 4.5)", call. = FALSE)
  }

  cols <- names(x)
  has_cat <- all(c("habitat_type", "tier") %in% cols)
  has_q <- "quality" %in% cols
  if (!has_cat && !has_q) {
    stop("classified layer must carry `habitat_type` + `tier`, or a numeric `quality` ",
         "column", call. = FALSE)
  }
  if (has_cat) {
    bad_t <- setdiff(unique(x$habitat_type[!is.na(x$habitat_type)]), base$habitat_type)
    if (length(bad_t)) {
      stop("classified layer has habitat_type outside the locked v1.0 vocabulary: ",
           paste(bad_t, collapse = ", "), call. = FALSE)
    }
    bad_c <- setdiff(unique(x$tier[!is.na(x$tier)]), tiers$tier)
    if (length(bad_c)) {
      stop("classified layer has tier outside the locked v1.0 vocabulary: ",
           paste(bad_c, collapse = ", "), call. = FALSE)
    }
  }
  if (has_q) {
    q <- x$quality
    if (!is.numeric(q) || any(q < 0 | q > 1, na.rm = TRUE)) {
      stop("`quality` must be numeric in [0, 1]", call. = FALSE)
    }
  }
  if (require_probability && !any(c("class_prob", "confidence") %in% cols)) {
    warning("classified layer carries no per-object class probability/confidence ",
            "column; the plan ships per-object uncertainty with the map (plan 6)",
            call. = FALSE)
  }

  attr(x, "classifier_version") <- as.character(classifier_version)
  invisible(x)
}

#' Build engine-ready reaches from a remotely-sensed classified layer
#'
#' The M8 "method switch" (methods.md 4.5; addresses tracker t47). Validates a
#' machine-classified habitat-unit layer with [hq_rs_validate_layer()], intersects it
#' with the impact footprint exactly like the field-survey path
#' ([hq_reaches_from_sf()]), and records `remote_sensing` as the quality-scoring method
#' (methods.md 4.4) alongside the `classifier_version` -- so which method and which model
#' produced each `Quality` value travels with the result.
#'
#' @param footprint An `sf` object of the impact footprint (one or more polygons;
#'   they are unioned before intersection).
#' @param classified An `sf` layer of classified habitat-unit polygons (see
#'   [hq_rs_validate_layer()] for the requirements) carrying the engine attributes
#'   (`severity`, `impact_type`, ...) alongside the classified `habitat_type` + `tier`.
#' @param min_area_m2 Drop intersection slivers below this area (default 1 m2).
#' @param classifier_version Version stamp of the classifier; defaults to
#'   `attr(classified, "classifier_version")`.
#' @return A tibble of reaches ready for [calc_hadd()], with `quality_method`
#'   (`"remote_sensing"`) and `classifier_version` recorded as attributes.
#' @seealso [hq_reaches_from_sf()], [hq_rs_validate_layer()]
#' @export
hq_reaches_from_rs <- function(footprint, classified, min_area_m2 = 1,
                               classifier_version = attr(classified, "classifier_version")) {
  classified <- hq_rs_validate_layer(classified, classifier_version = classifier_version)
  reaches <- hq_reaches_from_sf(footprint, classified, min_area_m2 = min_area_m2)
  attr(reaches, "quality_method") <- "remote_sensing"
  attr(reaches, "classifier_version") <- as.character(classifier_version)
  reaches
}

#' Accuracy assessment for a classified habitat map
#'
#' Implements the plan's accuracy standard (plan 6) for a set of reference points:
#' a confusion matrix with overall / producer's / user's accuracy, Pontius & Millones
#' (2011) quantity and allocation disagreement (in place of kappa), and -- when
#' per-class mapped areas are supplied -- the Olofsson et al. (2014) stratified,
#' area-adjusted area estimates with standard errors and confidence intervals. This is
#' the regulatory-grade accuracy report that ships *with* an RS-derived layer, and the
#' area-adjusted estimate (not the raw pixel/object count) is the number that feeds the
#' engine's `area_m2` with an explicit interval.
#'
#' The confusion matrix convention is rows = map (predicted), columns = reference
#' (observed), matching Olofsson and Pontius.
#'
#' @param observed Reference (ground-truth) class labels.
#' @param predicted Map (classifier) labels; same length as `observed`.
#' @param classes Optional class ordering (default: sorted union of the labels).
#' @param map_area Optional named numeric vector of total mapped area per class (any
#'   unit). When supplied, area-adjusted estimates (Olofsson 2014) are returned; names
#'   must cover every class.
#' @param conf Confidence level for the area intervals (default 0.95).
#' @return A list with `confusion`, `overall`, `producer`, `user`, and `disagreement`
#'   (quantity / allocation / total). When `map_area` is given it also carries
#'   `area_adjusted` (per-class estimated proportion, area, SE and CI half-width),
#'   `overall_area_adjusted`, and `overall_area_adjusted_se`.
#' @references Olofsson et al. (2014) Remote Sens. Environ. 148:42-57; Pontius &
#'   Millones (2011) Int. J. Remote Sens. 32:4407-4429.
#' @export
hq_rs_accuracy <- function(observed, predicted, classes = NULL,
                           map_area = NULL, conf = 0.95) {
  observed <- as.character(observed)
  predicted <- as.character(predicted)
  if (length(observed) != length(predicted)) {
    stop("observed and predicted must be the same length", call. = FALSE)
  }
  if (!length(observed)) stop("no reference points supplied", call. = FALSE)
  if (anyNA(observed) || anyNA(predicted)) {
    stop("observed and predicted labels must not be NA", call. = FALSE)
  }
  if (is.null(classes)) classes <- sort(unique(c(observed, predicted)))
  classes <- as.character(classes)
  if (!length(classes) || anyNA(classes) || anyDuplicated(classes)) {
    stop("classes must be unique, non-missing labels", call. = FALSE)
  }
  outside <- setdiff(unique(c(observed, predicted)), classes)
  if (length(outside)) {
    stop("observed/predicted label(s) outside supplied classes: ",
         paste(outside, collapse = ", "), call. = FALSE)
  }
  if (!is.numeric(conf) || length(conf) != 1L || !is.finite(conf) ||
      conf <= 0 || conf >= 1) {
    stop("conf must be a finite scalar in (0, 1)", call. = FALSE)
  }

  p <- factor(predicted, levels = classes)   # map
  o <- factor(observed, levels = classes)     # reference
  cm <- table(map = p, reference = o)
  n <- sum(cm)
  oa <- sum(diag(cm)) / n
  ua <- diag(cm) / pmax(1, rowSums(cm))       # user's: correct / mapped-as
  pa <- diag(cm) / pmax(1, colSums(cm))       # producer's: correct / reference

  # Pontius & Millones (2011) on sample proportions (rows = map i, cols = ref j).
  P <- cm / n
  mi <- rowSums(P)                            # map proportion per category
  rj <- colSums(P)                            # reference proportion per category
  dii <- diag(P)
  quantity <- sum(abs(mi - rj)) / 2
  allocation <- sum(2 * pmin(mi - dii, rj - dii)) / 2

  user <- as.numeric(ua); names(user) <- classes
  producer <- as.numeric(pa); names(producer) <- classes
  out <- list(
    classes = classes, confusion = cm, n = as.integer(n),
    overall = as.numeric(oa),
    producer = producer, user = user,
    disagreement = c(quantity = quantity, allocation = allocation,
                     total = quantity + allocation))

  if (!is.null(map_area)) {
    if (is.null(names(map_area))) {
      stop("map_area must be a named vector (names = classes)", call. = FALSE)
    }
    area <- as.numeric(map_area[classes])
    if (anyNA(area)) {
      stop("map_area is missing area for class(es): ",
           paste(classes[is.na(area)], collapse = ", "), call. = FALSE)
    }
    if (any(!is.finite(area)) || any(area < 0)) {
      stop("map_area values must be finite and nonnegative", call. = FALSE)
    }
    a_tot <- sum(area)
    if (!is.finite(a_tot) || a_tot <= 0) {
      stop("map_area must contain positive total mapped area", call. = FALSE)
    }
    w <- area / a_tot                          # stratum weights W_i
    ni <- rowSums(cm)                           # sample size per map stratum
    if (any(ni == 0)) {
      stop("area-adjusted accuracy needs at least one reference sample in mapped class(es): ",
           paste(classes[ni == 0], collapse = ", "), call. = FALSE)
    }
    if (any(ni < 2)) {
      stop("area-adjusted accuracy needs at least two reference samples per mapped class ",
           "to estimate uncertainty", call. = FALSE)
    }
    r <- sweep(cm, 1, pmax(1, ni), "/")         # n_ij / n_i.
    phat <- sweep(r, 1, w, "*")                 # W_i * n_ij / n_i.  (Olofsson eq. 4)
    oa_adj <- sum(diag(phat))
    ui <- diag(cm) / pmax(1, ni)
    var_oa <- sum(w^2 * ui * (1 - ui) / pmax(1, ni - 1))      # Olofsson eq. 5
    pj <- colSums(phat)                                        # adj. reference proportion
    var_pj <- colSums(sweep(r * (1 - r), 1, w^2 / pmax(1, ni - 1), "*"))  # Olofsson eq. 10
    z <- stats::qnorm(1 - (1 - conf) / 2)
    out$area_adjusted <- data.frame(
      class = classes,
      prop = as.numeric(pj),
      prop_se = sqrt(as.numeric(var_pj)),
      area = as.numeric(pj) * a_tot,
      area_ci = z * sqrt(as.numeric(var_pj)) * a_tot,
      row.names = NULL, stringsAsFactors = FALSE)
    out$overall_area_adjusted <- as.numeric(oa_adj)
    out$overall_area_adjusted_se <- sqrt(var_oa)
    out$conf <- conf
  }
  out
}

#' Area of applicability of a remote-sensing classifier (extrapolation mask)
#'
#' Flags where a classifier's predictions are extrapolations -- feature-space
#' locations dissimilar to anything in the training sample -- following Meyer &
#' Pebesma (2021). Predictions outside the area of applicability (AOA) carry no
#' reliable accuracy guarantee and should be masked or field-verified before their
#' `Quality` is trusted by the engine (M8 Phase 4, t77). The method is
#' model-agnostic: it needs only the training and prediction feature tables and,
#' optionally, the model's variable-importance weights.
#'
#' For each prediction object the **dissimilarity index** (DI) is the minimum
#' distance to any training object in weighted, standardized feature space,
#' normalized by the mean pairwise distance among training objects. The AOA
#' threshold is the outlier-adjusted upper whisker (`Q3 + 1.5 * IQR`) of the
#' training objects' own leave-one-out DI; a prediction is inside the AOA when its
#' DI does not exceed the threshold. Because DI is normalized by the training-
#' distance scale, it is invariant to the overall magnitude of `weights` -- only
#' the relative variable importances matter.
#'
#' @param train A numeric matrix or data frame of training features (rows =
#'   training objects, columns = predictors). Zero-variance predictors are dropped
#'   with a warning (their standardization is undefined).
#' @param newdata A numeric matrix or data frame of prediction features with the
#'   same predictor columns as `train`.
#' @param weights Optional named numeric variable-importance weights (names =
#'   predictor columns), or a positional vector one-per-predictor. Default: equal
#'   weights. Only relative magnitudes matter.
#' @param threshold Optional numeric AOA threshold; by default derived from the
#'   training leave-one-out DI as `Q3 + 1.5 * IQR`.
#' @return A list with `di` (per-`newdata` dissimilarity index), `aoa` (logical;
#'   `TRUE` = inside the area of applicability), `threshold`, and `di_train` (the
#'   training leave-one-out DI). `sum(!aoa)` counts the extrapolating objects.
#' @references Meyer, H. & Pebesma, E. (2021) Predicting into unknown space?
#'   Estimating the area of applicability of spatial prediction models. Methods
#'   Ecol. Evol. 12:1620-1633.
#' @seealso [hq_rs_accuracy()], [hq_rs_validate_layer()]
#' @export
hq_rs_aoa <- function(train, newdata, weights = NULL, threshold = NULL) {
  train <- as.matrix(train)
  newdata <- as.matrix(newdata)
  if (!is.numeric(train) || !is.numeric(newdata)) {
    stop("train and newdata must be numeric", call. = FALSE)
  }
  if (anyNA(train) || anyNA(newdata)) {
    stop("train and newdata must not contain NA", call. = FALSE)
  }
  cn <- colnames(train)
  if (!is.null(cn) && !is.null(colnames(newdata))) {
    if (!identical(cn, colnames(newdata))) {
      stop("train and newdata must have the same predictor columns", call. = FALSE)
    }
  } else if (ncol(train) != ncol(newdata)) {
    stop("train and newdata must have the same number of predictors", call. = FALSE)
  }
  if (nrow(train) < 2L) stop("need at least two training objects", call. = FALSE)

  sdv <- apply(train, 2, stats::sd)
  if (any(sdv == 0)) {
    drop <- sdv == 0
    lab <- if (!is.null(cn)) cn[drop] else which(drop)
    warning("dropping zero-variance predictor(s): ", paste(lab, collapse = ", "),
            call. = FALSE)
    train <- train[, !drop, drop = FALSE]
    newdata <- newdata[, !drop, drop = FALSE]
    sdv <- sdv[!drop]
  }
  if (!ncol(train)) stop("no usable (non-constant) predictors", call. = FALSE)

  ctr <- colMeans(train)
  st <- scale(train, center = ctr, scale = sdv)      # standardize on TRAINING stats
  sn <- scale(newdata, center = ctr, scale = sdv)

  w <- rep(1, ncol(train))
  if (!is.null(weights)) {
    if (!is.null(names(weights)) && !is.null(colnames(train))) {
      w <- weights[colnames(train)]
      if (anyNA(w)) {
        stop("weights missing for predictor(s): ",
             paste(colnames(train)[is.na(w)], collapse = ", "), call. = FALSE)
      }
    } else if (length(weights) == ncol(train)) {
      w <- as.numeric(weights)
    } else {
      stop("weights must have one value per predictor", call. = FALSE)
    }
    if (any(w < 0)) stop("weights must be non-negative", call. = FALSE)
  }
  sw <- sqrt(as.numeric(w))                          # sqrt-weight coords -> w in sq. distance
  st <- sweep(st, 2, sw, "*")
  sn <- sweep(sn, 2, sw, "*")

  dt <- as.matrix(stats::dist(st))
  mean_pair <- mean(dt[upper.tri(dt)])
  if (mean_pair == 0) {
    stop("training objects are all identical; dissimilarity is undefined", call. = FALSE)
  }
  diag(dt) <- Inf
  di_train <- apply(dt, 1, min) / mean_pair          # leave-one-out nearest neighbour
  names(di_train) <- rownames(train)

  if (is.null(threshold)) {
    qq <- stats::quantile(di_train, c(0.25, 0.75), names = FALSE)
    threshold <- qq[2] + 1.5 * (qq[2] - qq[1])
  }

  di <- numeric(nrow(sn))
  for (k in seq_len(nrow(sn))) {
    di[k] <- min(sqrt(colSums((t(st) - sn[k, ])^2))) / mean_pair
  }
  names(di) <- rownames(newdata)

  list(di = di, aoa = di <= threshold,
       threshold = as.numeric(threshold), di_train = di_train)
}

#' Quality range from classifier condition-tier probabilities
#'
#' Turns a two-stage classifier's Stage-2 condition-tier probabilities into a
#' `quality` / `quality_low` / `quality_high` triple per object, so classification
#' uncertainty flows into [hq_calc_interval()] (methods.md 4.5; the plan's "a condition-tier
#' confidence interval becomes a quality range becomes an HU.yr range"). The point
#' `quality` uses the most-probable (argmax) tier; the range spans every *plausible* tier
#' (probability >= `threshold`, always including the argmax), each scored on the locked
#' condition anchors x the habitat-type base value -- a conservative envelope, consistent
#' with how [hq_calc_interval()] treats the documented coefficient ranges.
#'
#' @param prob A numeric matrix of tier probabilities: one row per object, one column per
#'   tier, with column names drawn from [hq_quality_tiers]`$tier`. Rows must sum to 1.
#' @param habitat_type Habitat type per object (one of [hq_habitat_base]`$habitat_type`).
#' @param threshold Minimum probability for a tier to count as plausible (default 0.15).
#' @param base,tiers Locked habitat-base and condition-tier tables (defaults shipped).
#' @return A data frame with `quality`, `quality_low`, `quality_high` (one row per object),
#'   ready to bind onto a reaches table for [hq_calc_interval()].
#' @seealso [hq_calc_interval()], [hq_quality_range()]
#' @export
hq_rs_quality_bounds <- function(prob, habitat_type, threshold = 0.15,
                                 base = hq_habitat_base, tiers = hq_quality_tiers) {
  prob <- as.matrix(prob)
  if (!is.numeric(prob)) stop("prob must be numeric", call. = FALSE)
  if (!is.numeric(threshold) || length(threshold) != 1L || !is.finite(threshold) ||
      threshold < 0 || threshold > 1) {
    stop("threshold must be a finite scalar in [0, 1]", call. = FALSE)
  }
  if (is.null(colnames(prob))) stop("prob must have tier column names", call. = FALSE)
  bad <- setdiff(colnames(prob), tiers$tier)
  if (length(bad)) {
    stop("prob has tier column(s) outside the locked vocabulary: ",
         paste(bad, collapse = ", "), call. = FALSE)
  }
  if (any(!is.finite(prob)) || any(prob < 0) || any(prob > 1)) {
    stop("prob values must be finite probabilities in [0, 1]", call. = FALSE)
  }
  row_total <- rowSums(prob)
  if (any(row_total == 0)) {
    stop("prob rows must not be all zero", call. = FALSE)
  }
  if (any(abs(row_total - 1) > 1e-6)) {
    stop("prob rows must sum to 1; this function does not normalize probabilities",
         call. = FALSE)
  }
  if (nrow(prob) != length(habitat_type)) {
    stop("prob must have one row per habitat_type", call. = FALSE)
  }
  bi <- match(habitat_type, base$habitat_type)
  if (anyNA(bi)) {
    stop("unknown habitat_type: ",
         paste(unique(habitat_type[is.na(bi)]), collapse = ", "), call. = FALSE)
  }
  cond <- tiers$condition_value[match(colnames(prob), tiers$tier)]   # condition per column
  bv <- base$base_value[bi]
  n <- nrow(prob)
  q <- ql <- qh <- numeric(n)
  for (i in seq_len(n)) {
    p <- prob[i, ]
    amax <- which.max(p)
    plaus <- which(p >= threshold)
    if (!(amax %in% plaus)) plaus <- c(plaus, amax)
    q[i] <- bv[i] * cond[amax]
    ql[i] <- bv[i] * min(cond[plaus])
    qh[i] <- bv[i] * max(cond[plaus])
  }
  data.frame(quality = q, quality_low = ql, quality_high = qh, row.names = NULL)
}
