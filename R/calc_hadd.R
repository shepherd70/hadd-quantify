#' Calculate HADD impact in habitat-unit-years (placeholder)
#'
#' Skeleton for the core HADD calculation. Implementation lands in M3.
#' Metric: HU·yr = Area_m2 * quality * severity * duration_yr, summed over reaches
#' (HEP/HEA basis; see docs/methods.md s2).
#'
#' @param reaches A data frame with one row per impacted reach. Required
#'   columns (final names TBD): `area_m2`, `quality`, `severity`, `duration_yr`.
#' @return A tibble with per-reach and total HADD in habitat-unit-years (HU·yr).
#' @export
calc_hadd <- function(reaches) {
  stop("calc_hadd() is not yet implemented. See MILESTONES.md (M3).")
}

#' Calculate offset uplift in habitat-unit-years (placeholder)
#'
#' @inheritParams calc_hadd
#' @return A tibble with per-reach and total offset uplift in habitat-unit-years (HU·yr).
#' @export
calc_offset_lift <- function(reaches) {
  stop("calc_offset_lift() is not yet implemented. See MILESTONES.md (M3).")
}

#' Compute the net balance of loss and gain (placeholder)
#'
#' @param loss Output of `calc_hadd()`.
#' @param gain Output of `calc_offset_lift()`.
#' @return A tibble summarising total loss, total gain, and net balance (gain − loss) in
#'   habitat-unit-years (HU·yr).
#' @export
net_balance <- function(loss, gain) {
  stop("net_balance() is not yet implemented. See MILESTONES.md (M3).")
}
