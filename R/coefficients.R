#' Versioned v1.0 coefficient library (provisional)
#'
#' The shipped, version-stamped coefficient objects, rebuilt reproducibly by
#' `data-raw/build_coefficients.R`. **All values are ratified provisional
#' defaults (methods.md D1–D5) not yet traceable to a published source** — every
#' object carries `provenance_status = "provisional-uncited"` (audit MAJ-2).
#' Each object also carries a `library_version` attribute.
#'
#' @format Tibbles:
#' \describe{
#'   \item{hq_conventions}{key/value/note — horizon (100 yr, D4), discount rates
#'     (0% headline, 3% companion, D5), recovery model, and reporting units.}
#'   \item{hq_quality_tiers}{Categorical condition tiers (D3): `tier`,
#'     `condition_value`, `meaning`.}
#'   \item{hq_habitat_base}{Habitat-type base values (D1): `habitat_type`,
#'     `base_value` (reference type = 1.0), `reference`.}
#'   \item{hq_severity_tiers}{Severity anchors (D2): `category`, `label`,
#'     `severity`, `basis`.}
#'   \item{hq_severity_crosswalk}{Pathways-of-Effects → severity lookup: 12 loss
#'     activities with `severity_default`/`severity_low`/`severity_high` and a
#'     `duration_basis`.}
#'   \item{hq_coefficient_sources}{Citation register (MAJ-2): `source_id` →
#'     `citation` for every published source the coefficients draw on.}
#'   \item{hq_library_manifest}{Version-of-record manifest (t26).}
#' }
#' @source Ratified provisional defaults; see `docs/methods.md`,
#'   `docs/quality-categorical-tiers.md`, `docs/severity-mapping.md`,
#'   `docs/quality-lookup-candidates.md`.
#' @name hq_library
#' @keywords datasets
NULL

#' @rdname hq_library
"hq_conventions"

#' @rdname hq_library
"hq_quality_tiers"

#' @rdname hq_library
"hq_habitat_base"

#' @rdname hq_library
"hq_severity_tiers"

#' @rdname hq_library
"hq_severity_crosswalk"

#' @rdname hq_library
"hq_coefficient_sources"

#' @rdname hq_library
"hq_library_manifest"
