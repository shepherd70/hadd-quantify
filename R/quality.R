#' Habitat Quality as an absolute cross-type value
#'
#' `Quality = type_base x condition` (methods.md §4, decision D1): habitat-type
#' value (between-type) times reach condition (within-type), on a single 0–1
#' absolute scale so a prime type and a marginal type are not valued alike. This
#' is the form that keeps type-changing offsets correctly signed
#' (docs/methods-edge-cases.md Case 4).
#'
#' @param type_base Habitat-type base value in `[0, 1]` (reference type = 1.0).
#' @param condition Reach condition in `[0, 1]` (reference condition = 1.0).
#' @return Quality in `[0, 1]`.
#' @export
#' @examples
#' hq_quality(0.5, 0.8)   # a good-condition run: 0.40
#' hq_quality(1.0, 0.7)   # an establishing side-channel: 0.70
hq_quality <- function(type_base, condition) {
  stopifnot(is.numeric(type_base), is.numeric(condition),
            all(type_base >= 0 & type_base <= 1),
            all(condition >= 0 & condition <= 1))
  type_base * condition
}

#' Quality from the categorical-tier method
#'
#' The v1.0 default quality-scoring method (methods.md §4.2): a condition tier
#' times the habitat-type base value, using the versioned library tables.
#'
#' @param tier Condition tier: one of the `tier` values in [hq_quality_tiers].
#' @param habitat_type One of the `habitat_type` values in [hq_habitat_base].
#' @param tiers Condition-tier table (defaults to the shipped [hq_quality_tiers]).
#' @param base Habitat-type base-value table (defaults to [hq_habitat_base]).
#' @return Quality in `[0, 1]` (`base_value x condition_value`).
#' @export
hq_quality_categorical <- function(tier, habitat_type,
                                   tiers = hq_quality_tiers,
                                   base = hq_habitat_base) {
  ti <- match(tier, tiers$tier)
  bi <- match(habitat_type, base$habitat_type)
  if (anyNA(ti)) stop("unknown tier: ", paste(tier[is.na(ti)], collapse = ", "), call. = FALSE)
  if (anyNA(bi)) stop("unknown habitat_type: ", paste(habitat_type[is.na(bi)], collapse = ", "), call. = FALSE)
  hq_quality(base$base_value[bi], tiers$condition_value[ti])
}

#' Quality from the BC FHAP method
#'
#' The FHAP quality-scoring method (methods.md §4.1; added in library v1.1): a field-survey
#' composite habitat rating (`Good` / `Fair` / `Poor`) times the habitat-type base value,
#' using the versioned library tables. `Quality = base_value x fhap_condition`, on the same
#' `[0, 1]` scale as [hq_quality_categorical()] so the two methods are directly comparable
#' (the method is recorded per project; methods.md §4.4).
#'
#' @param rating FHAP composite rating: one of the `rating` values in [hq_fhap_tiers]
#'   (`Good` / `Fair` / `Poor`).
#' @param habitat_type One of the `habitat_type` values in [hq_habitat_base].
#' @param ratings FHAP condition crosswalk (defaults to the shipped [hq_fhap_tiers]).
#' @param base Habitat-type base-value table (defaults to [hq_habitat_base]).
#' @return Quality in `[0, 1]` (`base_value x condition_value`).
#' @seealso [hq_quality_categorical()]
#' @export
#' @examples
#' hq_quality_fhap("Good", "riffle")   # 0.45 x 1.00 = 0.45
#' hq_quality_fhap("Fair", "run")      # 0.50 x 0.50 = 0.25
hq_quality_fhap <- function(rating, habitat_type,
                            ratings = hq_fhap_tiers,
                            base = hq_habitat_base) {
  ri <- match(rating, ratings$rating)
  bi <- match(habitat_type, base$habitat_type)
  if (anyNA(ri)) stop("unknown FHAP rating: ", paste(rating[is.na(ri)], collapse = ", "),
                      " (expected ", paste(ratings$rating, collapse = " / "), ")", call. = FALSE)
  if (anyNA(bi)) stop("unknown habitat_type: ", paste(habitat_type[is.na(bi)], collapse = ", "), call. = FALSE)
  hq_quality(base$base_value[bi], ratings$condition_value[ri])
}

#' Suitability index from a published SI curve
#'
#' Evaluates a habitat suitability index (SI in `[0, 1]`) at a measured variable value by
#' linear interpolation of a published curve's breakpoints (the USFWS HEP/HSI convention;
#' methods.md §4.3). Values outside the curve's range are clamped to the nearest end SI —
#' the standard SI-curve tail behaviour. The published curves themselves are supplied by
#' the project (this tool does not ship species curves); pair the result with
#' [hq_quality_hsi()].
#'
#' @param value Measured value(s) of the governing variable (e.g. depth, velocity).
#' @param x Curve breakpoint values of the variable (strictly increasing).
#' @param si Suitability index at each breakpoint, in `[0, 1]` (same length as `x`).
#' @return SI in `[0, 1]` for each `value`.
#' @seealso [hq_quality_hsi()]
#' @export
#' @examples
#' # a triangular depth SI curve peaking at 0.4 m:
#' hq_si_curve(c(0.1, 0.4, 1.0), x = c(0, 0.4, 1.2), si = c(0, 1, 0))
hq_si_curve <- function(value, x, si) {
  stopifnot(is.numeric(value), is.numeric(x), is.numeric(si),
            length(x) == length(si), length(x) >= 2)
  if (is.unsorted(x, strictly = TRUE)) {
    stop("`x` breakpoints must be strictly increasing", call. = FALSE)
  }
  if (any(si < 0 | si > 1)) stop("`si` must be in [0, 1]", call. = FALSE)
  stats::approx(x, si, xout = value, rule = 2)$y   # rule = 2 clamps to the end SI values
}

#' Quality from the composite HSI method
#'
#' The HSI quality-scoring method (methods.md §4.3): the composite Habitat Suitability
#' Index — the geometric mean of the per-variable suitability indices — used **directly**
#' as `Quality`. Under D1 the HSI already captures habitat-type value (a prime type scores
#' high on the curves, a marginal type low), so there is no separate base-value multiply.
#' The geometric mean makes any single limiting factor (`SI = 0`) zero the composite, per
#' the HEP convention. Optionally weighted.
#'
#' @param si Per-variable suitability indices in `[0, 1]`: a numeric vector (one reach) or
#'   a matrix with one row per reach and one column per governing variable.
#' @param weights Optional positive per-variable weights (length = number of variables);
#'   default equal (a plain geometric mean). A weighted geometric mean is a documented HSI
#'   variant where some governing variables dominate suitability.
#' @return Composite HSI in `[0, 1]` used as `Quality`: a scalar (vector `si`) or one value
#'   per row (matrix `si`).
#' @seealso [hq_si_curve()], [hq_quality_categorical()]
#' @export
#' @examples
#' hq_quality_hsi(c(0.8, 0.6, 0.9))   # geometric mean ~ 0.756
#' hq_quality_hsi(c(0.8, 0.0, 0.9))   # a limiting factor -> 0
hq_quality_hsi <- function(si, weights = NULL) {
  if (!is.null(weights)) {
    stopifnot(is.numeric(weights), all(weights > 0))
  }
  gm <- function(v) {
    v <- as.numeric(v)
    if (!length(v)) stop("need at least one suitability index", call. = FALSE)
    if (anyNA(v)) stop("suitability indices must not be NA", call. = FALSE)
    if (any(v < 0 | v > 1)) stop("suitability indices must be in [0, 1]", call. = FALSE)
    if (!is.null(weights) && length(weights) != length(v)) {
      stop("`weights` length must match the number of variables", call. = FALSE)
    }
    if (any(v == 0)) return(0)                       # a limiting factor zeroes the composite
    if (is.null(weights)) exp(mean(log(v))) else exp(sum(weights * log(v)) / sum(weights))
  }
  if (is.matrix(si)) apply(si, 1, gm) else gm(si)
}

#' Resolve reach Quality by the project's chosen scoring method
#'
#' The selectable-method layer (methods.md §4/§4.4, tracker t47): resolves the `quality`
#' column for every reach using ONE project-level method — methods must not be mixed within
#' an assessment (§4) — from that method's input columns, and records the choice as a
#' `quality_method` attribute so it travels to the workbook (§4.4, [hq_write_workbook()]).
#'
#' @param reaches A reaches data frame carrying the method's inputs: `categorical` needs
#'   `tier` + `habitat_type`; `fhap` needs `fhap_rating` + `habitat_type`; `hsi` needs one
#'   or more `si_*` suitability-index columns (geometric mean across them); `remote_sensing`
#'   is scored upstream (uses an existing `quality`, else `tier` + `habitat_type`).
#' @param method One of `"categorical"`, `"fhap"`, `"hsi"`, `"remote_sensing"`.
#' @param weights Optional positive per-variable weights for `hsi` (length = number of
#'   `si_*` columns).
#' @return `reaches` with a resolved `quality` column and a `quality_method` attribute.
#' @seealso [hq_quality_categorical()], [hq_quality_fhap()], [hq_quality_hsi()],
#'   [hq_write_workbook()]
#' @export
#' @examples
#' r <- data.frame(habitat_type = "run", fhap_rating = "Fair")
#' hq_resolve_quality(r, "fhap")$quality   # 0.50 x 0.50 = 0.25
hq_resolve_quality <- function(reaches,
                               method = c("categorical", "fhap", "hsi", "remote_sensing"),
                               weights = NULL) {
  method <- match.arg(method)
  reaches <- as.data.frame(reaches, stringsAsFactors = FALSE)
  need <- function(cols) {
    miss <- setdiff(cols, names(reaches))
    if (length(miss)) {
      stop(sprintf("quality method '%s' needs column(s): %s",
                   method, paste(miss, collapse = ", ")), call. = FALSE)
    }
  }
  reaches$quality <- switch(method,
    categorical = {
      need(c("tier", "habitat_type"))
      hq_quality_categorical(reaches$tier, reaches$habitat_type)
    },
    fhap = {
      need(c("fhap_rating", "habitat_type"))
      hq_quality_fhap(reaches$fhap_rating, reaches$habitat_type)
    },
    hsi = {
      si_cols <- grep("^si_", names(reaches), value = TRUE)
      if (!length(si_cols)) stop("quality method 'hsi' needs one or more si_* columns", call. = FALSE)
      hq_quality_hsi(as.matrix(reaches[si_cols]), weights = weights)
    },
    remote_sensing = {
      if (!is.null(reaches$quality)) reaches$quality
      else {
        need(c("tier", "habitat_type"))
        hq_quality_categorical(reaches$tier, reaches$habitat_type)
      }
    }
  )
  attr(reaches, "quality_method") <- method
  reaches
}
