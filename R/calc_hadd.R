#' Calculate HADD impact in productivity-years (placeholder)
#'
#' Skeleton for the core HADD calculation. Implementation lands in M3.
#'
#' Computes the Habitat Equivalency Analysis currency defined in
#' `docs/methods.md` §2: per reach, `area_m2 * quality * p_rel * severity *
#' service_loss_years`, summed to a total in productivity-weighted
#' habitat-area-years (m^2.yr).
#'
#' @param reaches A data frame with one row per impacted reach. Required
#'   columns (final names TBD): `area_m2` (m^2), `quality` (0-1, condition
#'   relative to habitat-type potential), `p_rel` (dimensionless relative
#'   productivity weight, reference habitat = 1), `severity` (0-1, fraction of
#'   capacity lost), `service_loss_years` (yr; permanent = design life,
#'   temporary = area under the recovery curve).
#' @return A tibble with per-reach and total HADD in productivity-years
#'   (m^2.yr).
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
