# Build the versioned coefficient library (M2: t18/t19/t22/t26-t29; v1.1 adds FHAP, t21).
#
# Reproducible rebuild of every shipped coefficient object. Run with:
#   Rscript data-raw/build_coefficients.R
# Writes data/*.rda (package data) and inst/extdata/*.csv (auditable mirrors).
#
# PROVENANCE (MAJ-2 / t26 lock). Coefficients are graded against the cited sources
# (docs/coefficient-sourcing-proposal.md; register: hq_coefficient_sources). The M2
# lock research established that the published sources fix the SCALES, ENDPOINTS and
# ORDERINGS, but not the specific intermediate VALUES, so the grades are:
#   sourced     - the value/endpoint/scale/ordering is stated directly by a source
#                 (HEP optimum = 1.0; HEA/SQT total service loss = 1.0; the 0.50
#                 mid-severity anchor; the Bisson type set; the Nickelson ordering).
#   calibrated  - a defensible value placed on a cited 0-1 scale/ordering; the exact
#                 number is not published (M5-sensitivity-bracketed, not extractable).
#   provisional - value not yet tied to a source (placeholder pending a citation).
# No coefficient is bare professional judgement ("convention").

suppressWarnings(suppressMessages({
  library(tibble)
}))

LIBRARY_VERSION <- "1.1.0-calibrated"   # v1.1: adds hq_fhap_tiers (t21); v1.0 values unchanged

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
# High = 1.0 is the HEP optimum (sourced). The lower anchors are calibrated on the
# HEP 0-1 suitability scale + FHAP's categorical Poor/Fair/Good tiers + the SQT
# condition bands (functioning 0.70-1.00 / at-risk 0.30-0.69 / not-functioning
# 0.00-0.29); the exact 0.65/0.35/0.10 values are not published (M5-bracketed).
hq_quality_tiers <- stamp(tibble(
  tier            = c("High", "Moderate", "Low", "Negligible"),
  condition_value = c(1.00,   0.65,       0.35,  0.10),
  meaning         = c("at/near reference condition for the type",
                      "functional but measurably degraded",
                      "substantially degraded; most attributes impaired",
                      "severely degraded; minimal residual function"),
  provenance_grade = c("sourced", "calibrated", "calibrated", "calibrated"),
  source = c("S2", "S1;S2;S10", "S1;S2;S10", "S1;S2;S10")
))

## --- BC FHAP condition crosswalk (t21; methods.md §4.1) — v1.1 addition ------
# The BC RISC FHAP (S1) is a field-survey procedure that returns a categorical
# composite habitat rating (Good / Fair / Poor) with NO published 0-1 numbers
# (docs/coefficient-sourcing-proposal.md). This crosswalk maps that composite rating
# onto the same [0,1] condition scale the categorical method uses, so a project with
# FHAP surveys scores Quality = habitat_base x fhap_condition (D1), directly comparable
# to the categorical method. Grading mirrors hq_quality_tiers:
#   Good = 1.0 is sourced (HEP optimum, S2; FHAP top/"functioning" class, S1);
#   Fair 0.50 and Poor 0.15 are calibrated as the CENTRES of the SQT condition bands
#   (at-risk 0.30-0.70 -> 0.50; not-functioning 0.00-0.30 -> 0.15; edges from S10),
#   the exact values unpublished and M5-bracketed. Highest -> 1.0, lowest -> floor
#   (methods.md §4.1). FHAP has no class below Poor; a worse reach uses the categorical
#   method's Negligible tier.
hq_fhap_tiers <- stamp(tibble(
  rating          = c("Good", "Fair", "Poor"),
  condition_value = c(1.00,   0.50,   0.15),
  meaning         = c("functioning: at/near reference condition (FHAP top class; SQT 0.70-1.00)",
                      "at-risk: measurably degraded but functional (SQT band 0.30-0.70)",
                      "not-functioning: substantially degraded (FHAP floor; SQT 0.00-0.30)"),
  provenance_grade = c("sourced", "calibrated", "calibrated"),
  source = c("S1;S2", "S1;S2;S10", "S1;S2;S10")
))

## --- Habitat-type base values (t18; D1 — Quality = type_base x condition) ----
# Reference type (side_channel) = 1.0. The relative ORDERING is sourced (S5 Bisson
# type set; S6 Nickelson rearing-use densities + prime/fair/poor ranking; S8 Minns
# method); the exact 0-1 magnitudes are a calibration on that ordering — no per-type
# weight table is published (Minns 1997 defines the area x suitability method, not
# values).
# t26 correction: riffle 0.70 -> 0.45. Nickelson (1992) ranks riffle the lowest
# rearing type except rapids (glide/run > riffle), so riffle now sits below run/glide
# (0.50) and above rapid_cascade (0.35), consistent with the sourced ordering.
# groundwater_channel and spawning_gravels are graded provisional: the former has no
# S5/S6/S8 basis for its value (needs a thermal-refugia citation); the latter scores
# spawning value on a different life-history axis (eggs/m2), carried on the rearing
# scale as a v1.0 modelling simplification.
hq_habitat_base <- stamp(tibble(
  habitat_type = c("side_channel", "groundwater_channel", "scour_pool",
                   "beaver_pond", "plunge_pool", "spawning_gravels",
                   "riffle", "backwater", "dammed_pool",
                   "run", "glide", "rapid_cascade"),
  base_value   = c(1.00, 0.90, 0.85, 0.80, 0.75, 0.75,
                   0.45, 0.70, 0.60, 0.50, 0.50, 0.35),
  reference    = c(TRUE, rep(FALSE, 11)),
  provenance_grade = c("calibrated", "provisional", "calibrated", "calibrated",
                       "calibrated", "provisional", "calibrated", "calibrated",
                       "calibrated", "calibrated", "calibrated", "calibrated"),
  source = c("S8;S6;S5", "S6", "S8;S6;S5", "S8;S6;S5",
             "S8;S6;S5", "S5;S6", "S8;S6;S5", "S8;S6;S5",
             "S8;S6;S5", "S8;S6;S5", "S8;S6;S5", "S8;S6;S5")
))

## --- Severity tiers (t22; methods.md §5, D2) ---------------------------------
# Severity = fraction of habitat service/function lost (HEA S9; SQT S10). Sourced:
# destruction = 1.0 (total service loss, S9; SQT Tier 6 "removal of all aquatic
# functions") and moderate = 0.50 (HEA's worked injury value, and the centre of the
# SQT 0.30-0.69 at-risk band). severe 0.75 and minor 0.25 are calibrated
# representative points — read as retained condition (0.25 / 0.75) they fall
# one-per-category in the SQT bands; the empirical category edges are 0.30 / 0.70.
hq_severity_tiers <- stamp(tibble(
  category = c("Destruction", "Alteration", "Alteration", "Alteration", "Disruption"),
  label    = c("destruction", "severe", "moderate", "minor", "context"),
  severity = c(1.00, 0.75, 0.50, 0.25, NA_real_),
  basis    = c("habitat value eliminated for the duration",
               "most functions impaired; reach not destroyed",
               "about half of functions impaired",
               "a minor subset of functions impaired",
               "context-specific; assign by magnitude via crosswalk"),
  provenance_grade = c("sourced", "calibrated", "sourced",
                       "calibrated", "calibrated"),
  source = c("S9;A3", "S9;S10;A3", "S9;S10;A3", "S9;S10;A3", "S9;S10;A3")
))

## --- PoE -> severity crosswalk (t12/t24; docs/severity-mapping.md) -----------
# Infill (destruction) = 1.0 is sourced (total service loss, S9). The remaining
# activity rows are calibrated: severity placed on the S9/S10 loss scale via the
# Pathways-of-Effects category logic (A3); per-activity values are not published.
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
  provenance_grade = ifelse(.xwalk_cat == "Destruction", "sourced", "calibrated"),
  source = ifelse(.xwalk_cat == "Destruction", "S9;A3", "S9;S10;A3;A4")
))

## --- Write artifacts --------------------------------------------------------
objs <- c("hq_coefficient_sources", "hq_conventions", "hq_quality_tiers",
          "hq_fhap_tiers", "hq_habitat_base", "hq_severity_tiers", "hq_severity_crosswalk")

dir.create("data", showWarnings = FALSE)
dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)

for (nm in objs) {
  obj <- get(nm)
  save(list = nm, file = file.path("data", paste0(nm, ".rda")), version = 2)
  utils::write.csv(obj, file.path("inst/extdata", paste0(nm, ".csv")), row.names = FALSE)
}

# Version manifest (t26 lock).
hq_library_manifest <- tibble(
  library_version = LIBRARY_VERSION,
  status          = "v1.1.0: adds the FHAP condition crosswalk (hq_fhap_tiers, t21/methods.md 4.1) to the locked v1.0 coefficients, which are UNCHANGED. Graded sourced / calibrated / provisional - scales, endpoints and orderings are sourced, intermediate values are calibrations on those (M5-bracketed)",
  methods_ref     = "docs/methods.md D1-D5, 4.1; docs/coefficient-sourcing-proposal.md",
  objects         = paste(objs, collapse = "; ")
)
utils::write.csv(hq_library_manifest, "inst/extdata/hq_library_manifest.csv", row.names = FALSE)
save(hq_library_manifest, file = "data/hq_library_manifest.rda", version = 2)

cat(sprintf("Built coefficient library %s: %d objects + sources + manifest\n",
            LIBRARY_VERSION, length(objs)))
