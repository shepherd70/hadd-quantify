# Build the versioned v1.0 coefficient library (M2: t18/t19/t21/t22/t23/t26–t29).
#
# Reproducible rebuild of every shipped coefficient object. Run with:
#   Rscript data-raw/build_coefficients.R
# Writes data/*.rda (package data) and inst/extdata/*.csv (auditable mirrors).
#
# IMPORTANT — provenance. Every value here is a RATIFIED PROVISIONAL DEFAULT from
# docs/methods.md (D1–D5, §4–§6). None is yet traceable to a published DFO/CSAS or
# agency source (audit finding MAJ-2): each row carries provenance_status =
# "provisional-uncited". Locking the library at v1.0 (t26) requires replacing these
# with cited/derived values from source documents.

suppressWarnings(suppressMessages({
  library(tibble)
}))

LIBRARY_VERSION <- "0.1.0-provisional"
STATUS <- "provisional-uncited"   # MAJ-2: pending source extraction in M2

stamp <- function(x) {
  attr(x, "library_version") <- LIBRARY_VERSION
  attr(x, "provenance_status") <- STATUS
  x
}

## --- Conventions (D4/D5; methods.md §6) -------------------------------------
hq_conventions <- stamp(tibble(
  key   = c("horizon_years", "headline_rate", "discount_rate",
            "recovery_model", "metric_unit", "discount_unit"),
  value = c("100", "0", "0.03", "linear", "HU.yr", "DSAY"),
  note  = c("in-perpetuity analysis horizon (D4)",
            "undiscounted headline rate (D5)",
            "discrete-annual end-of-year discount rate (D5)",
            "v1.0 recovery trajectory shape",
            "cumulative loss/gain unit (0% headline)",
            "discounted companion unit (3%)")
))

## --- Categorical condition tiers (t22; methods.md §4.2, D3) ------------------
hq_quality_tiers <- stamp(tibble(
  tier              = c("High", "Moderate", "Low", "Negligible"),
  condition_value   = c(1.00,   0.65,       0.35,  0.10),
  meaning           = c("at/near reference condition for the type",
                        "functional but measurably degraded",
                        "substantially degraded; most attributes impaired",
                        "severely degraded; minimal residual function"),
  provenance_status = STATUS
))

## --- Habitat-type base values (t18; D1 — Quality = type_base x condition) ----
# Provisional relative values, reference type (side_channel) = 1.0. Ecologically
# ordered (rearing-rich off-channel/pool high; high-gradient low) but UNCITED —
# the derivation/citation of this table is the top M2 sourcing task (see
# docs/quality-lookup-candidates.md).
hq_habitat_base <- stamp(tibble(
  habitat_type      = c("side_channel", "groundwater_channel", "scour_pool",
                        "beaver_pond", "plunge_pool", "spawning_gravels",
                        "riffle", "backwater", "dammed_pool",
                        "run", "glide", "rapid_cascade"),
  base_value        = c(1.00, 0.90, 0.85, 0.80, 0.75, 0.75,
                        0.70, 0.70, 0.60, 0.50, 0.50, 0.35),
  reference         = c(TRUE, rep(FALSE, 11)),
  provenance_status = STATUS
))

## --- Severity tiers (t22; methods.md §5, D2) ---------------------------------
hq_severity_tiers <- stamp(tibble(
  category          = c("Destruction", "Alteration", "Alteration", "Alteration", "Disruption"),
  label             = c("destruction", "severe", "moderate", "minor", "context"),
  severity          = c(1.00, 0.75, 0.50, 0.25, NA_real_),
  basis             = c("habitat value eliminated for the duration",
                        "most functions impaired; reach not destroyed",
                        "about half of functions impaired",
                        "a minor subset of functions impaired",
                        "context-specific; assign by magnitude via crosswalk"),
  provenance_status = STATUS
))

## --- PoE -> severity crosswalk (t12/t24; docs/severity-mapping.md) -----------
hq_severity_crosswalk <- stamp(tibble(
  id                = 1:12,
  activity          = c("infill channel/bed", "bank hardening / rip-rap",
                        "dredging / excavation", "riparian clearing (bank)",
                        "temporary access / minor clearing", "flow / water extraction",
                        "full passage barrier", "partial passage barrier",
                        "suspended-sediment pulse", "water-temperature change",
                        "contaminant / nutrient input", "in-water noise / explosives"),
  category          = c("Destruction", "Alteration", "Alteration", "Alteration",
                        "Alteration", "Disruption", "Disruption", "Disruption",
                        "Disruption", "Disruption", "Disruption", "Disruption"),
  severity_default  = c(1.00, 0.75, 0.75, 0.50, 0.25, 0.30, 0.90, 0.40,
                        0.20, 0.30, 0.40, 0.10),
  severity_low      = c(1.00, 0.75, 0.75, 0.50, 0.25, 0.15, 0.60, 0.20,
                        0.05, 0.10, 0.10, 0.00),
  severity_high     = c(1.00, 0.75, 1.00, 0.50, 0.25, 0.70, 1.00, 0.60,
                        0.45, 0.55, 0.70, 0.30),
  duration_basis    = c("in-perpetuity", "in-perpetuity", "per permanence",
                        "recovery curve", "recovery curve", "abstraction period",
                        "barrier persistence", "barrier persistence",
                        "pulse window", "thermal-regime persistence",
                        "loading period", "event window"),
  provenance_status = STATUS
))

## --- Write artifacts --------------------------------------------------------
objs <- c("hq_conventions", "hq_quality_tiers", "hq_habitat_base",
          "hq_severity_tiers", "hq_severity_crosswalk")

dir.create("data", showWarnings = FALSE)
dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)

for (nm in objs) {
  obj <- get(nm)
  save(list = nm, file = file.path("data", paste0(nm, ".rda")), version = 2)
  utils::write.csv(obj, file.path("inst/extdata", paste0(nm, ".csv")), row.names = FALSE)
}

# Version manifest (t26) — one row, records the library version-of-record.
hq_library_manifest <- tibble(
  library_version = LIBRARY_VERSION,
  status          = STATUS,
  methods_ref     = "docs/methods.md D1-D5; docs/methods-edge-cases.md",
  objects         = paste(objs, collapse = "; ")
)
utils::write.csv(hq_library_manifest, "inst/extdata/hq_library_manifest.csv", row.names = FALSE)
save(hq_library_manifest, file = "data/hq_library_manifest.rda", version = 2)

cat(sprintf("Built coefficient library %s (%s): %d objects + manifest\n",
            LIBRARY_VERSION, STATUS, length(objs)))
