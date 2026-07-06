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
