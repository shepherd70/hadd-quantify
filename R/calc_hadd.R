#' Calculate HADD impact in productivity-years (placeholder)
#'
#' Skeleton for the core HADD calculation. Implementation lands in M3.
#'
#' @param reaches A data frame with one row per impacted reach. Required
#'   columns (final names TBD): `area_m2`, `quality`, `productivity_g_m2_yr`,
#'   `severity`, `duration_yr`.
#' @return A tibble with per-reach and total HADD in productivity-years.
#' @export
calc_hadd <- function(reaches) {
  stop("calc_hadd() is not yet implemented. See MILESTONES.md (M3).")
}

#' Calculate offset uplift in productivity-years (placeholder)
#'
#' @inheritParams calc_hadd
#' @export
calc_offset_lift <- function(reaches) {
  stop("calc_offset_lift() is not yet implemented. See MILESTONES.md (M3).")
}

#' Compute the net balance of loss and gain (placeholder)
#'
#' @param loss Output of `calc_hadd()`.
#' @param gain Output of `calc_offset_lift()`.
#' @export
net_balance <- function(loss, gain) {
  stop("net_balance() is not yet implemented. See MILESTONES.md (M3).")
}
