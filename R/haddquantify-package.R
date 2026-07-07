#' haddquantify: Quantify Harmful Alteration, Disruption, or Destruction of Fish Habitat
#'
#' A standardized, cross-project tool for quantifying HADD impact and offset
#' uplift to freshwater lotic fish habitat. The metric is habitat-unit-years
#' (HEP/HEA basis), anchored to a locked, versioned lookup library so that two assessments
#' produced under the same library version are directly comparable.
#'
#' See `vignette("worked-example")` (forthcoming) and `docs/methods.md` for
#' methods background.
#'
#' @keywords internal
"_PACKAGE"

# Shipped library tables used as default arguments / inside functions; declare them
# so R CMD check does not read them as undefined globals.
utils::globalVariables(c(
  "hq_conventions", "hq_quality_tiers", "hq_fhap_tiers", "hq_habitat_base",
  "hq_severity_tiers", "hq_severity_crosswalk"
))
