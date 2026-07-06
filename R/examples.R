# Internal builders for the synthetic cases (descriptors + resolved numeric inputs).
.hq_reach <- function(reach_id, habitat_type, tier, severity_tier, area_m2, impact_type,
                      duration_yr = NA_real_, residual_severity = 0, recovery_yr = NA_real_,
                      severity = NULL) {
  data.frame(
    reach_id = reach_id, habitat_type = habitat_type, tier = tier,
    severity_tier = severity_tier, area_m2 = area_m2,
    quality  = hq_quality_categorical(tier, habitat_type),
    severity = if (is.null(severity)) hq_severity_value(severity_tier) else severity,
    impact_type = impact_type, duration_yr = duration_yr,
    residual_severity = residual_severity, recovery_yr = recovery_yr,
    stringsAsFactors = FALSE)
}

.hq_offset <- function(offset_id, habitat_type, area_m2, delta_quality, realization,
                       persistence_yr, maturation_yr = 0, impact_type = "temporary") {
  data.frame(
    offset_id = offset_id, habitat_type = habitat_type, area_m2 = area_m2,
    delta_quality = delta_quality, realization = realization,
    maturation_yr = maturation_yr, persistence_yr = persistence_yr,
    impact_type = impact_type, stringsAsFactors = FALSE)
}

#' Synthetic validation cases covering the use envelope
#'
#' The six M5 validation scenarios (tracker t54–t59): each returns a `reaches`
#' and (optional) `offsets` table specified by qualitative descriptors
#' (`habitat_type`, condition `tier`, `severity_tier`) with the numeric `quality`
#' and `severity` resolved from the versioned library, so the same case drives
#' both the engine ([calc_hadd()]) and the sensitivity sweeps (which re-resolve
#' the descriptors under alternative anchors).
#'
#' @return A named list of cases, each a list of `reaches` and `offsets`.
#' @export
#' @examples
#' cases <- hq_example_cases()
#' calc_hadd(cases$large_destruction$reaches)
hq_example_cases <- function() {
  list(
    small_alteration = list(
      reaches = .hq_reach("A", "run", "Moderate", "moderate", 500, "design_life", duration_yr = 20),
      offsets = NULL),

    large_destruction = list(
      reaches = .hq_reach("A", "side_channel", "High", "destruction", 5000, "permanent"),
      offsets = NULL),

    multi_reach_mixed = list(
      reaches = rbind(
        .hq_reach("R1", "riffle",     "High",     "minor",    200, "temporary",   duration_yr = 3),
        .hq_reach("R2", "scour_pool", "Moderate", "moderate", 800, "design_life", duration_yr = 25),
        .hq_reach("R3", "run",        "Low",      "severe",   400, "permanent")),
      offsets = NULL),

    temporary_disruption_recovery = list(
      reaches = .hq_reach("A", "riffle", "High", "moderate", 1000, "recovering",
                          residual_severity = 0.10, recovery_yr = 15),
      offsets = NULL),

    offset_only = list(
      reaches = NULL,
      offsets = .hq_offset("OS1", "side_channel", 2000, 0.6, 0.9, persistence_yr = 50, maturation_yr = 5)),

    net_positive = list(
      reaches = .hq_reach("A", "side_channel", "High", "destruction", 1000, "permanent"),
      offsets = .hq_offset("OS1", "side_channel", 3000, 0.7, 1.0, persistence_yr = 60))
  )
}
