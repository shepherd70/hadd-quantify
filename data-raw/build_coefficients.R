# Build the versioned v1.0 coefficient library (M2: t18/t19/t21/t22/t23/t26-t29).
#
# Reproducible rebuild of every shipped coefficient object. Run with:
#   Rscript data-raw/build_coefficients.R
# Writes data/*.rda (package data) and inst/extdata/*.csv (auditable mirrors).
#
# PROVENANCE (MAJ-2). Values are ratified provisional defaults from docs/methods.md
# (D1-D5). Per the sourcing proposal (docs/coefficient-sourcing-proposal.md) each
# coefficient carries a provenance_grade + source citation (see hq_coefficient_sources):
#   sourced         - a published source states the framework/scale/value directly.
#   source-informed - the framework and 0-1 basis are cited; the specific tier VALUE
#                     is a calibration pending numeric extraction from that source at
#                     the library lock (t26). Stress-tested in M5.
# No coefficient is bare professional judgement ("convention").

suppressWarnings(suppressMessages({
  library(tibble)
}))

LIBRARY_VERSION <- "0.1.0-provisional"

stamp <- function(x) {
  attr(x, "library_version") <- LIBRARY_VERSION
  x
}

## --- Source register (MAJ-2 citations) --------------------------------------
hq_coefficient_sources <- stamp(tibble(
  source_id = c("S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8", "S9", "S10", "S11", "A3", "A4"),
  citation = c(
    "Johnston, N.T. & Slaney, P.A. 1996. Fish Habitat Assessment Procedures. Watershed Restoration Tech. Circular No. 8. BC Min. Environment, Lands and Parks.",
    "U.S. Fish & Wildlife Service. 1980. Habitat Evaluation Procedures (HEP). ESM 102 (current policy 870 FW 1). HU = HSI x area.",
    "McMahon, T.E. 1983. Habitat Suitability Index Models: Coho Salmon. USFWS FWS/OBS-82/10.49.",
    "Raleigh, R.F., Miller, W.J. & Nelson, P.C. 1986. HSI Models and Instream Flow Suitability Curves: Chinook Salmon. USFWS Biological Report 82(10.122).",
    "Bisson, P.A. et al. 1982. A system of naming habitat types in small streams. In Armantrout (ed.), Acquisition and Utilization of Aquatic Habitat Inventory Information, pp. 62-73. Western Division AFS.",
    "Nickelson, T.E., Rodgers, J.D., Johnson, S.L. & Solazzi, M.F. 1992. Seasonal changes in habitat use by juvenile coho salmon. Can. J. Fish. Aquat. Sci. 49:783-789.",
    "Hankin, D.G. & Reeves, G.H. 1988. Estimating total fish abundance and total habitat area in small streams. Can. J. Fish. Aquat. Sci. 45:834-844.",
    "Minns, C.K. 1997. Quantifying 'no net loss' of productivity of fish habitats. Can. J. Fish. Aquat. Sci. 54:2463-2473.",
    "NOAA Damage Assessment and Restoration Program. 1995. Habitat Equivalency Analysis: An Overview.",
    "Harman, W. et al. 2012. A Function-Based Framework for Stream Assessment and Restoration Projects. US EPA 843-K-12-006 (Stream Functions Pyramid / SQT).",
    "DFO CSAS. Review of the applicability of Habitat Suitability Index (HSI) models (waves-vagues 363803).",
    "DFO. Pathways of Effects framework (activity -> stressor -> effect).",
    "DFO. 2019. Policy for Applying Measures to Offset Harmful Impacts to Fish and Fish Habitat."
  ),
  role = c(
    "FHAP condition-rating method", "HEP/HSI metric basis (HU = HSI x area)",
    "coho HSI curves", "chinook HSI curves", "lotic mesohabitat classification",
    "mesohabitat-use ordering (rearing)", "abundance-by-habitat survey framework",
    "DFO productivity/SI weighting (Defensible Methods)", "service-loss basis for Severity",
    "0-1 condition index & functional-loss bands", "DFO HSI support",
    "impact category logic", "offsetting policy"
  ),
  stringsAsFactors = FALSE
))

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
            "discounted companion unit (3%)"),
  provenance_grade = "sourced",
  source = "S2;S9"
))

## --- Categorical condition tiers (t22; methods.md §4.2, D3) ------------------
hq_quality_tiers <- stamp(tibble(
  tier            = c("High", "Moderate", "Low", "Negligible"),
  condition_value = c(1.00,   0.65,       0.35,  0.10),
  meaning         = c("at/near reference condition for the type",
                      "functional but measurably degraded",
                      "substantially degraded; most attributes impaired",
                      "severely degraded; minimal residual function"),
  provenance_grade = "source-informed",
  source = "S1;S2;S10"
))

## --- Habitat-type base values (t18; D1 — Quality = type_base x condition) ----
# Provisional relative values, reference type (side_channel) = 1.0. Ordering
# grounded in S8 (Minns productivity weighting) + S6 (coho use) + S5; the numeric
# base values are set from S8 SI/productivity weights at lock (t26).
hq_habitat_base <- stamp(tibble(
  habitat_type = c("side_channel", "groundwater_channel", "scour_pool",
                   "beaver_pond", "plunge_pool", "spawning_gravels",
                   "riffle", "backwater", "dammed_pool",
                   "run", "glide", "rapid_cascade"),
  base_value   = c(1.00, 0.90, 0.85, 0.80, 0.75, 0.75,
                   0.70, 0.70, 0.60, 0.50, 0.50, 0.35),
  reference    = c(TRUE, rep(FALSE, 11)),
  provenance_grade = "source-informed",
  source = "S8;S6;S5"
))

## --- Severity tiers (t22; methods.md §5, D2) ---------------------------------
# Destruction = 1.0 is sourced (total service loss, S9); alteration/disruption
# tiers are source-informed pending extraction of functional-loss bands (S10) and
# service-loss examples (S9).
hq_severity_tiers <- stamp(tibble(
  category = c("Destruction", "Alteration", "Alteration", "Alteration", "Disruption"),
  label    = c("destruction", "severe", "moderate", "minor", "context"),
  severity = c(1.00, 0.75, 0.50, 0.25, NA_real_),
  basis    = c("habitat value eliminated for the duration",
               "most functions impaired; reach not destroyed",
               "about half of functions impaired",
               "a minor subset of functions impaired",
               "context-specific; assign by magnitude via crosswalk"),
  provenance_grade = c("sourced", "source-informed", "source-informed",
                       "source-informed", "source-informed"),
  source = c("S9;A3", "S9;S10;A3", "S9;S10;A3", "S9;S10;A3", "S9;S10;A3")
))

## --- PoE -> severity crosswalk (t12/t24; docs/severity-mapping.md) -----------
.xwalk_cat <- c("Destruction", "Alteration", "Alteration", "Alteration",
                "Alteration", "Disruption", "Disruption", "Disruption",
                "Disruption", "Disruption", "Disruption", "Disruption")
hq_severity_crosswalk <- stamp(tibble(
  id       = 1:12,
  activity = c("infill channel/bed", "bank hardening / rip-rap",
               "dredging / excavation", "riparian clearing (bank)",
               "temporary access / minor clearing", "flow / water extraction",
               "full passage barrier", "partial passage barrier",
               "suspended-sediment pulse", "water-temperature change",
               "contaminant / nutrient input", "in-water noise / explosives"),
  category = .xwalk_cat,
  severity_default = c(1.00, 0.75, 0.75, 0.50, 0.25, 0.30, 0.90, 0.40,
                       0.20, 0.30, 0.40, 0.10),
  severity_low     = c(1.00, 0.75, 0.75, 0.50, 0.25, 0.15, 0.60, 0.20,
                       0.05, 0.10, 0.10, 0.00),
  severity_high    = c(1.00, 0.75, 1.00, 0.50, 0.25, 0.70, 1.00, 0.60,
                       0.45, 0.55, 0.70, 0.30),
  duration_basis   = c("in-perpetuity", "in-perpetuity", "per permanence",
                       "recovery curve", "recovery curve", "abstraction period",
                       "barrier persistence", "barrier persistence",
                       "pulse window", "thermal-regime persistence",
                       "loading period", "event window"),
  provenance_grade = ifelse(.xwalk_cat == "Destruction", "sourced", "source-informed"),
  source = ifelse(.xwalk_cat == "Destruction", "S9;A3", "S9;S10;A3;A4")
))

## --- Write artifacts --------------------------------------------------------
objs <- c("hq_coefficient_sources", "hq_conventions", "hq_quality_tiers",
          "hq_habitat_base", "hq_severity_tiers", "hq_severity_crosswalk")

dir.create("data", showWarnings = FALSE)
dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)

for (nm in objs) {
  obj <- get(nm)
  save(list = nm, file = file.path("data", paste0(nm, ".rda")), version = 2)
  utils::write.csv(obj, file.path("inst/extdata", paste0(nm, ".csv")), row.names = FALSE)
}

# Version manifest (t26).
hq_library_manifest <- tibble(
  library_version = LIBRARY_VERSION,
  status          = "provisional; coefficients graded sourced / source-informed (MAJ-2)",
  methods_ref     = "docs/methods.md D1-D5; docs/coefficient-sourcing-proposal.md",
  objects         = paste(objs, collapse = "; ")
)
utils::write.csv(hq_library_manifest, "inst/extdata/hq_library_manifest.csv", row.names = FALSE)
save(hq_library_manifest, file = "data/hq_library_manifest.rda", version = 2)

cat(sprintf("Built coefficient library %s: %d objects + sources + manifest\n",
            LIBRARY_VERSION, length(objs)))
