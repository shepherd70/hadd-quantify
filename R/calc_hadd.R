#' Look up a versioned library convention
#' @param key Convention key (see [hq_conventions]).
#' @param conventions Conventions table (defaults to the shipped [hq_conventions]).
#' @return The convention value as a string.
#' @keywords internal
hq_convention <- function(key, conventions = hq_conventions) {
  v <- conventions$value[match(key, conventions$key)]
  if (length(v) != 1L || is.na(v)) stop("unknown convention: ", key, call. = FALSE)
  v
}

.hq_row_label <- function(df, id_col, rows) {
  if (id_col %in% names(df)) {
    vals <- as.character(df[[id_col]][rows])
    vals[is.na(vals) | !nzchar(vals)] <- paste0("row ", rows[is.na(vals) | !nzchar(vals)])
    vals
  } else {
    paste0("row ", rows)
  }
}

.hq_stop_bad <- function(df, rows, col, id_col, context, message) {
  refs <- paste(.hq_row_label(df, id_col, rows), collapse = ", ")
  stop(sprintf("%s invalid `%s` at %s: %s", context, col, refs, message), call. = FALSE)
}

.hq_numeric_col <- function(df, col, id_col, context, allow_na = FALSE) {
  v <- suppressWarnings(as.numeric(df[[col]]))
  bad <- if (allow_na) !is.na(v) & !is.finite(v) else !is.finite(v)
  if (any(bad)) {
    .hq_stop_bad(df, which(bad), col, id_col, context,
                 "value must be finite and non-missing")
  }
  v
}

.hq_validate_nonnegative <- function(df, col, id_col, context, allow_na = FALSE) {
  v <- .hq_numeric_col(df, col, id_col, context, allow_na = allow_na)
  bad <- !is.na(v) & v < 0
  if (any(bad)) {
    .hq_stop_bad(df, which(bad), col, id_col, context, "value must be >= 0")
  }
  v
}

.hq_validate_unit_interval <- function(df, col, id_col, context, allow_na = FALSE) {
  v <- .hq_numeric_col(df, col, id_col, context, allow_na = allow_na)
  bad <- !is.na(v) & (v < 0 | v > 1)
  if (any(bad)) {
    .hq_stop_bad(df, which(bad), col, id_col, context, "value must be in [0, 1]")
  }
  v
}

.hq_validate_impact_type <- function(df, col, allowed, id_col, context) {
  v <- as.character(df[[col]])
  bad <- is.na(v) | !v %in% allowed
  if (any(bad)) {
    .hq_stop_bad(df, which(bad), col, id_col, context,
                 paste("value must be one of:", paste(allowed, collapse = ", ")))
  }
  v
}

.hq_validate_required_positive <- function(df, col, required, id_col, context) {
  if (!any(required)) return(invisible(NULL))
  v <- suppressWarnings(as.numeric(df[[col]]))
  bad <- required & (!is.finite(v) | v <= 0)
  if (any(bad)) {
    .hq_stop_bad(df, which(bad), col, id_col, context,
                 "value must be finite and > 0 for this impact_type")
  }
  invisible(NULL)
}

.hq_validate_convention_scalar <- function(value, key) {
  x <- suppressWarnings(as.numeric(value))
  if (length(x) != 1L || !is.finite(x)) {
    stop("convention `", key, "` must be a finite scalar", call. = FALSE)
  }
  x
}

#' Calculate HADD impact in habitat-unit-years
#'
#' Sums `Area x Quality x ServiceYears` over impacted reaches, reporting both the
#' 0% headline (HU.yr) and the 3% discrete-annual discounted companion (DSAY),
#' per methods.md §2/§6 (decisions D4/D5). `ServiceYears` is the annual-step,
#' optionally discounted, severity integral (see [hq_service_years()]).
#'
#' @param reaches A data frame with one row per impacted reach and columns:
#'   `area_m2`, `quality` (0–1, absolute cross-type; see [hq_quality()]),
#'   `severity` (0–1), `impact_type` (see [hq_service_years()]), and — as needed —
#'   `duration_yr`, `residual_severity`, `recovery_yr`, `reach_id`.
#' @param conventions Versioned library conventions (defaults to [hq_conventions]).
#' @return A tibble with per-reach `service_yr`, `service_yr_disc`, `hu_yr` (0%)
#'   and `dsay` (3%); totals are attached as attributes `total_hu_yr` /
#'   `total_dsay`.
#' @export
calc_hadd <- function(reaches, conventions = hq_conventions) {
  reaches <- as.data.frame(reaches, stringsAsFactors = FALSE)
  req <- c("area_m2", "quality", "severity", "impact_type")
  miss <- setdiff(req, names(reaches))
  if (length(miss)) stop("reaches missing column(s): ", paste(miss, collapse = ", "), call. = FALSE)

  if (is.null(reaches$reach_id)) reaches$reach_id <- paste0("reach_", seq_len(nrow(reaches)))
  if (is.null(reaches$duration_yr)) reaches$duration_yr <- NA_real_
  if (is.null(reaches$recovery_yr)) reaches$recovery_yr <- NA_real_
  if (is.null(reaches$residual_severity)) reaches$residual_severity <- 0

  horizon <- .hq_validate_convention_scalar(hq_convention("horizon_years", conventions),
                                            "horizon_years")
  r0 <- .hq_validate_convention_scalar(hq_convention("headline_rate", conventions),
                                       "headline_rate")
  rd <- .hq_validate_convention_scalar(hq_convention("discount_rate", conventions),
                                       "discount_rate")

  reaches$area_m2 <- .hq_validate_nonnegative(reaches, "area_m2", "reach_id", "reaches")
  reaches$quality <- .hq_validate_unit_interval(reaches, "quality", "reach_id", "reaches")
  reaches$severity <- .hq_validate_unit_interval(reaches, "severity", "reach_id", "reaches")
  reaches$impact_type <- .hq_validate_impact_type(
    reaches, "impact_type", c("permanent", "design_life", "temporary", "recovering"),
    "reach_id", "reaches")
  reaches$residual_severity <- .hq_validate_unit_interval(reaches, "residual_severity",
                                                          "reach_id", "reaches")
  reaches$duration_yr <- .hq_validate_nonnegative(reaches, "duration_yr", "reach_id",
                                                  "reaches", allow_na = TRUE)
  reaches$recovery_yr <- .hq_validate_nonnegative(reaches, "recovery_yr", "reach_id",
                                                  "reaches", allow_na = TRUE)
  bad_resid <- reaches$residual_severity > reaches$severity
  if (any(bad_resid)) {
    .hq_stop_bad(reaches, which(bad_resid), "residual_severity", "reach_id", "reaches",
                 "residual_severity must be <= severity")
  }
  duration_required <- reaches$impact_type %in% c("design_life", "temporary")
  .hq_validate_required_positive(reaches, "duration_yr", duration_required,
                                 "reach_id", "reaches")
  too_long <- duration_required & reaches$duration_yr > horizon
  if (any(too_long)) {
    .hq_stop_bad(reaches, which(too_long), "duration_yr", "reach_id", "reaches",
                 "loss-side temporary/design_life duration exceeds the analysis horizon")
  }
  recovery_required <- reaches$impact_type == "recovering"
  .hq_validate_required_positive(reaches, "recovery_yr", recovery_required,
                                 "reach_id", "reaches")

  sy <- function(i, rate) hq_service_years(
    severity = reaches$severity[i], impact_type = reaches$impact_type[i],
    duration_yr = reaches$duration_yr[i], residual = reaches$residual_severity[i],
    recovery_yr = reaches$recovery_yr[i], lag = 0, horizon = horizon, rate = rate)

  n <- nrow(reaches)
  syr0 <- vapply(seq_len(n), sy, numeric(1), rate = r0)
  syrd <- vapply(seq_len(n), sy, numeric(1), rate = rd)
  hu_yr <- reaches$area_m2 * reaches$quality * syr0
  dsay  <- reaches$area_m2 * reaches$quality * syrd

  out <- tibble::tibble(
    reach_id = reaches$reach_id, area_m2 = reaches$area_m2,
    quality = reaches$quality, severity = reaches$severity,
    impact_type = reaches$impact_type,
    service_yr = syr0, service_yr_disc = syrd, hu_yr = hu_yr, dsay = dsay)
  attr(out, "total_hu_yr") <- sum(hu_yr)
  attr(out, "total_dsay")  <- sum(dsay)
  attr(out, "library_version") <- attr(conventions, "library_version")
  out
}

#' Calculate offset uplift in habitat-unit-years
#'
#' The same integral as [calc_hadd()] applied with positive sign (methods.md §7):
#' `Quality` carries the uplift (`delta_quality`), `severity` is the realization
#' factor, and the gain accrues after a maturation lag.
#'
#' @param offsets A data frame with one row per offset and columns: `area_m2`,
#'   `delta_quality` (uplift, 0–1), `realization` (0–1 delivery factor),
#'   `persistence_yr`, and optionally `maturation_yr`, `impact_type`
#'   (`"temporary"` default; `"permanent"` is rejected for offsets), `offset_id`.
#' @param conventions Versioned library conventions (defaults to [hq_conventions]).
#' @return A tibble with per-offset `gain_hu_yr` (0%) and `gain_dsay` (3%); totals
#'   attached as attributes `total_hu_yr` / `total_dsay`.
#' @export
calc_offset_lift <- function(offsets, conventions = hq_conventions) {
  offsets <- as.data.frame(offsets, stringsAsFactors = FALSE)
  req <- c("area_m2", "delta_quality", "realization", "persistence_yr")
  miss <- setdiff(req, names(offsets))
  if (length(miss)) stop("offsets missing column(s): ", paste(miss, collapse = ", "), call. = FALSE)

  if (is.null(offsets$offset_id)) offsets$offset_id <- paste0("offset_", seq_len(nrow(offsets)))
  if (is.null(offsets$maturation_yr)) offsets$maturation_yr <- 0
  if (is.null(offsets$impact_type)) offsets$impact_type <- "temporary"

  horizon <- .hq_validate_convention_scalar(hq_convention("horizon_years", conventions),
                                            "horizon_years")
  r0 <- .hq_validate_convention_scalar(hq_convention("headline_rate", conventions),
                                       "headline_rate")
  rd <- .hq_validate_convention_scalar(hq_convention("discount_rate", conventions),
                                       "discount_rate")

  offsets$area_m2 <- .hq_validate_nonnegative(offsets, "area_m2", "offset_id", "offsets")
  offsets$delta_quality <- .hq_validate_unit_interval(offsets, "delta_quality", "offset_id",
                                                      "offsets")
  offsets$realization <- .hq_validate_unit_interval(offsets, "realization", "offset_id",
                                                    "offsets")
  offsets$maturation_yr <- .hq_validate_nonnegative(offsets, "maturation_yr", "offset_id",
                                                    "offsets")
  offsets$persistence_yr <- .hq_validate_nonnegative(offsets, "persistence_yr", "offset_id",
                                                     "offsets")
  .hq_validate_required_positive(offsets, "persistence_yr", rep(TRUE, nrow(offsets)),
                                 "offset_id", "offsets")
  offsets$impact_type <- as.character(offsets$impact_type)
  permanent <- offsets$impact_type == "permanent"
  if (any(permanent, na.rm = TRUE)) {
    .hq_stop_bad(offsets, which(permanent), "impact_type", "offset_id", "offsets",
                 "permanent offsets are not allowed; supply a finite persistence_yr")
  }
  offsets$impact_type <- .hq_validate_impact_type(
    offsets, "impact_type", c("temporary", "design_life"), "offset_id", "offsets")

  sy <- function(i, rate) hq_service_years(
    severity = offsets$realization[i], impact_type = offsets$impact_type[i],
    duration_yr = offsets$persistence_yr[i], residual = 0, recovery_yr = NA_real_,
    lag = offsets$maturation_yr[i], horizon = horizon, rate = rate)

  n <- nrow(offsets)
  syr0 <- vapply(seq_len(n), sy, numeric(1), rate = r0)
  syrd <- vapply(seq_len(n), sy, numeric(1), rate = rd)
  gain_hu_yr <- offsets$area_m2 * offsets$delta_quality * syr0
  gain_dsay  <- offsets$area_m2 * offsets$delta_quality * syrd

  out <- tibble::tibble(
    offset_id = offsets$offset_id, area_m2 = offsets$area_m2,
    delta_quality = offsets$delta_quality, realization = offsets$realization,
    gain_hu_yr = gain_hu_yr, gain_dsay = gain_dsay)
  attr(out, "total_hu_yr") <- sum(gain_hu_yr)
  attr(out, "total_dsay")  <- sum(gain_dsay)
  out
}

#' Net balance of loss and gain
#'
#' Combines [calc_hadd()] loss and [calc_offset_lift()] gain into a no-net-loss
#' ledger, reported on both bases (methods.md §7). The offset ratio and the
#' "loss recovered" fraction (capped at 100%, per audit finding MIN-1) are
#' computed on a **consistent** basis within each row, so a delayed offset that
#' passes at 0% can correctly fail at 3% (docs/methods-edge-cases.md Case 5).
#'
#' @param loss Output of [calc_hadd()].
#' @param gain Output of [calc_offset_lift()].
#' @return A two-row tibble (0% headline; 3% discounted) with `total_loss`,
#'   `total_gain`, `net`, `offset_ratio`, `loss_recovered`, and `no_net_loss`.
#' @export
net_balance <- function(loss, gain) {
  mk <- function(basis, L, G) {
    tibble::tibble(
      basis = basis, total_loss = L, total_gain = G, net = G - L,
      offset_ratio   = if (L > 0) G / L else NA_real_,
      loss_recovered = if (L > 0) min(G, L) / L else NA_real_,   # MIN-1: capped at 100%
      no_net_loss    = (G - L) >= 0)
  }
  rbind(
    mk("0% headline (HU.yr)",  sum(loss$hu_yr), sum(gain$gain_hu_yr)),
    mk("3% discounted (DSAY)", sum(loss$dsay),  sum(gain$gain_dsay))
  )
}
