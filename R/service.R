#' Annual service-loss (or gain) path over the analysis horizon
#'
#' Builds the per-year impairment (loss) or realization (gain) profile the metric
#' integrates. Internal; see [hq_service_years()] for the summed quantity.
#'
#' @param severity Peak severity / realization in (0, 1].
#' @param impact_type One of `"permanent"` (held to the horizon), `"design_life"`
#'   or `"temporary"` (held for `duration_yr`, then 0), or `"recovering"` (linear
#'   decline from `severity` to `residual` over `recovery_yr`, residual held to the
#'   horizon).
#' @param duration_yr Years held, for design-life/temporary impacts.
#' @param residual Residual severity after recovery (partial recovery); 0 = full.
#' @param recovery_yr Years to reach the residual, for recovering impacts.
#' @param lag Onset lag in years (offset maturation); service is 0 until `lag`.
#' @param horizon Analysis horizon in years.
#' @return Numeric vector of length `horizon` — severity in each year 1..horizon.
#' @keywords internal
hq_service_path <- function(severity, impact_type, duration_yr = NA_real_,
                            residual = 0, recovery_yr = NA_real_, lag = 0,
                            horizon = 100L) {
  stopifnot(
    is.numeric(severity), length(severity) == 1L, severity >= 0, severity <= 1,
    residual >= 0, residual <= 1, residual <= severity,
    lag >= 0, horizon >= 1
  )
  valid <- c("permanent", "design_life", "temporary", "recovering")
  if (!impact_type %in% valid) {
    stop(sprintf("impact_type '%s' must be one of: %s",
                 impact_type, paste(valid, collapse = ", ")), call. = FALSE)
  }
  if (impact_type %in% c("design_life", "temporary") &&
      (is.na(duration_yr) || duration_yr <= 0)) {
    stop("design_life/temporary impacts need a positive duration_yr", call. = FALSE)
  }
  if (impact_type == "recovering" && (is.na(recovery_yr) || recovery_yr <= 0)) {
    stop("recovering impacts need a positive recovery_yr", call. = FALSE)
  }

  horizon <- as.integer(horizon)
  path <- numeric(horizon)
  for (t in seq_len(horizon)) {
    te <- t - lag                       # elapsed years since onset
    if (te <= 0) next
    path[t] <- switch(impact_type,
      permanent   = severity,
      design_life = if (te <= duration_yr) severity else 0,
      temporary   = if (te <= duration_yr) severity else 0,
      recovering  = residual + (severity - residual) * max(0, 1 - te / recovery_yr)
    )
  }
  path
}

#' Discrete-annual discounted sum of an annual path
#'
#' HEA / NRDA convention: end-of-year discounting, `sum(path_t / (1 + rate)^t)`.
#'
#' @param path Numeric vector of annual service levels (see [hq_service_path()]).
#' @param rate Annual discount rate (e.g. 0 for the headline, 0.03 for the companion).
#' @return Scalar discounted service-years.
#' @keywords internal
hq_discount_sum <- function(path, rate = 0) {
  t <- seq_along(path)
  sum(path / (1 + rate)^t)
}

#' Service-years for one impact (the metric's Severity x Duration term)
#'
#' Collapses a time-varying severity profile to a single (optionally discounted)
#' service-years quantity: `ServiceYears = sum_t severity(t) (1 + rate)^{-t}`. This
#' is the general, load-bearing form of the scalar `Severity x Duration`
#' (methods.md §6; docs/methods-edge-cases.md Case 3).
#'
#' @inheritParams hq_service_path
#' @param rate Annual discount rate; 0 = undiscounted headline, 0.03 = companion.
#' @return Scalar service-years (undiscounted) or discounted service-years.
#' @export
#' @examples
#' # Permanent destruction over a 100-year horizon, undiscounted:
#' hq_service_years(1, "permanent", horizon = 100)          # 100
#' # Same, 3% discrete-annual:
#' hq_service_years(1, "permanent", horizon = 100, rate = 0.03)  # ~31.6
hq_service_years <- function(severity, impact_type, duration_yr = NA_real_,
                             residual = 0, recovery_yr = NA_real_, lag = 0,
                             horizon = 100L, rate = 0) {
  path <- hq_service_path(severity, impact_type, duration_yr, residual,
                          recovery_yr, lag, horizon)
  hq_discount_sum(path, rate)
}
