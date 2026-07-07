#' Versioned coefficient library (calibrated)
#'
#' The shipped, version-stamped coefficient objects, rebuilt reproducibly by
#' `data-raw/build_coefficients.R`. The v1.0 values were locked at `1.0.0-calibrated`
#' (t26); library `1.1.0-calibrated` adds the FHAP condition crosswalk
#' ([hq_fhap_tiers], t21) without changing any v1.0 value.
#' Each value carries a `provenance_grade` + `source` resolving to
#' [hq_coefficient_sources]: **`sourced`** (scale/endpoint/ordering stated
#' directly by a cited source — HEP optimum = 1.0, HEA total service loss = 1.0,
#' the 0.50 mid-severity anchor, the Bisson type set, the Nickelson ordering),
#' **`calibrated`** (a defensible value on a cited 0–1 scale/ordering; the exact
#' number is unpublished and M5-sensitivity-bracketed), and **`provisional`**
#' (value not yet tied to a source). See `docs/coefficient-sourcing-proposal.md`.
#' Each object also carries a `library_version` attribute.
#'
#' @format Tibbles:
#' \describe{
#'   \item{hq_conventions}{key/value/note — horizon (100 yr, D4), discount rates
#'     (0% headline, 3% companion, D5), recovery model, and reporting units.}
#'   \item{hq_quality_tiers}{Categorical condition tiers (D3): `tier`,
#'     `condition_value`, `meaning`.}
#'   \item{hq_fhap_tiers}{BC FHAP condition crosswalk (§4.1, v1.1): `rating`
#'     (Good/Fair/Poor), `condition_value`, `meaning`.}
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
#' @source Calibrated v1.0 defaults graded against [hq_coefficient_sources]; see
#'   `docs/coefficient-sourcing-proposal.md`, `docs/methods.md`,
#'   `docs/quality-categorical-tiers.md`, `docs/severity-mapping.md`.
#' @name hq_library
#' @keywords datasets
NULL

#' @rdname hq_library
"hq_conventions"

#' @rdname hq_library
"hq_quality_tiers"

#' @rdname hq_library
"hq_fhap_tiers"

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
