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
#' @return Numeric vector of length `horizon` — service-years credited within
#'   each annual bucket 1..horizon.
#' @keywords internal
hq_service_path <- function(severity, impact_type, duration_yr = NA_real_,
                            residual = 0, recovery_yr = NA_real_, lag = 0,
                            horizon = 100L) {
  scalar_finite <- function(x) is.numeric(x) && length(x) == 1L && is.finite(x)
  if (!scalar_finite(severity) || severity < 0 || severity > 1) {
    stop("severity must be a finite scalar in [0, 1]", call. = FALSE)
  }
  if (!scalar_finite(residual) || residual < 0 || residual > 1 || residual > severity) {
    stop("residual must be a finite scalar in [0, severity]", call. = FALSE)
  }
  if (!scalar_finite(lag) || lag < 0) {
    stop("lag must be a finite nonnegative scalar", call. = FALSE)
  }
  if (!scalar_finite(horizon) || horizon < 1) {
    stop("horizon must be a finite positive scalar", call. = FALSE)
  }
  valid <- c("permanent", "design_life", "temporary", "recovering")
  if (!impact_type %in% valid) {
    stop(sprintf("impact_type '%s' must be one of: %s",
                 impact_type, paste(valid, collapse = ", ")), call. = FALSE)
  }
  if (impact_type %in% c("design_life", "temporary") &&
      (!scalar_finite(duration_yr) || duration_yr <= 0)) {
    stop("design_life/temporary impacts need a finite positive duration_yr", call. = FALSE)
  }
  if (impact_type == "recovering" && (!scalar_finite(recovery_yr) || recovery_yr <= 0)) {
    stop("recovering impacts need a finite positive recovery_yr", call. = FALSE)
  }

  horizon <- as.integer(horizon)
  path <- numeric(horizon)
  for (t in seq_len(horizon)) {
    a <- max(0, t - 1 - lag)
    b <- max(0, t - lag)
    if (b <= a) next
    path[t] <- switch(impact_type,
      permanent = severity * (b - a),
      design_life = {
        overlap <- max(0, min(b, duration_yr) - a)
        severity * overlap
      },
      temporary = {
        overlap <- max(0, min(b, duration_yr) - a)
        severity * overlap
      },
      recovering = {
        delta <- severity - residual
        ramp_end <- min(b, recovery_yr)
        ramp <- if (ramp_end > a) {
          residual * (ramp_end - a) +
            delta * ((ramp_end - a) - (ramp_end^2 - a^2) / (2 * recovery_yr))
        } else 0
        tail_start <- max(a, recovery_yr)
        tail <- if (b > tail_start) residual * (b - tail_start) else 0
        ramp + tail
      }
    )
  }
  path
}

#' Discrete-annual discounted sum of an annual service path
#'
#' HEA / NRDA convention: end-of-year discounting, `sum(path_t / (1 + rate)^t)`.
#'
#' @param path Numeric vector of annual service-year bucket integrals (see
#'   [hq_service_path()]).
#' @param rate Annual discount rate (e.g. 0 for the headline, 0.03 for the companion).
#' @return Scalar discounted service-years.
#' @keywords internal
hq_discount_sum <- function(path, rate = 0) {
  if (!is.numeric(path) || any(!is.finite(path))) {
    stop("path must be finite numeric", call. = FALSE)
  }
  if (!is.numeric(rate) || length(rate) != 1L || !is.finite(rate) || rate < 0) {
    stop("rate must be a finite nonnegative scalar", call. = FALSE)
  }
  t <- seq_along(path)
  sum(path / (1 + rate)^t)
}

#' Service-years for one impact (the metric's Severity x Duration term)
#'
#' Collapses a time-varying severity profile to a single (optionally discounted)
#' service-years quantity: `ServiceYears = sum_t service_years_t (1 + rate)^{-t}`.
#' This is the general, load-bearing form of the scalar `Severity x Duration`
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
