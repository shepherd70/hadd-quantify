# Build a compact, real-data-shaped synthetic project fixture.
#
# Run from the repository root:
#   Rscript data-raw/build_synthetic_project.R
#
# Writes CSV/WKT fixtures to inst/extdata/synthetic_project/. The rows are fully
# synthetic, but they are shaped like operational project inputs: impacted
# reaches, offsets, mapped habitat units, remote-sensing reference samples,
# classifier tier probabilities, and provenance metadata.

suppressWarnings(suppressMessages({
  if (requireNamespace("pkgload", quietly = TRUE)) {
    pkgload::load_all(".", quiet = TRUE)
  } else {
    library(haddquantify)
  }
}))

OUT <- file.path("inst", "extdata", "synthetic_project")
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)

write_fixture <- function(x, name) {
  utils::write.csv(x, file.path(OUT, name), row.names = FALSE, na = "")
}

poly_wkt <- function(xmin, xmax, ymin, ymax) {
  sprintf(
    "POLYGON((%s %s,%s %s,%s %s,%s %s,%s %s))",
    xmin, ymin, xmax, ymin, xmax, ymax, xmin, ymax, xmin, ymin
  )
}

project_meta <- data.frame(
  field = c(
    "project_id",
    "project_name",
    "status",
    "crs_epsg",
    "quality_method",
    "coefficient_library_version",
    "classifier_version",
    "notes"
  ),
  value = c(
    "SYN-HADD-001",
    "Blackwater Creek synthetic acceptance fixture",
    "synthetic test data - not for ecological inference",
    "3005",
    "categorical",
    "1.1.0-calibrated",
    "0.1.0-prototype-synthetic",
    "Exercises permanent, design-life, temporary sub-annual, recovering, offsets, intervals, RS accuracy, and WKT spatial loading."
  ),
  stringsAsFactors = FALSE
)

impact_reaches <- data.frame(
  reach_id = sprintf("R%02d", 1:8),
  unit_id = sprintf("HU%02d", 1:8),
  waterbody = "Blackwater Creek",
  habitat_type = c(
    "side_channel", "riffle", "run", "glide",
    "scour_pool", "backwater", "spawning_gravels", "rapid_cascade"
  ),
  tier = c("High", "Moderate", "Moderate", "Low", "High", "Low", "Moderate", "High"),
  area_m2 = c(720, 720, 1200, 960, 840, 550, 320, 410),
  quality = c(1.0000, 0.2925, 0.3250, 0.1750, 0.8500, 0.2450, 0.4875, 0.3500),
  severity_tier = c(
    "destruction", "severe", "minor", "minor",
    "context", "context", "context", "context"
  ),
  activity = c(
    "infill channel/bed",
    "dredging / excavation",
    "temporary access / minor clearing",
    "temporary access / minor clearing",
    "riparian clearing (bank)",
    "water-temperature change",
    "full passage barrier",
    "partial passage barrier"
  ),
  severity = c(1.00, 0.75, 0.25, 0.25, 0.60, 0.30, 0.80, 0.40),
  impact_type = c(
    "permanent", "design_life", "temporary", "design_life",
    "recovering", "temporary", "recovering", "design_life"
  ),
  duration_yr = c(NA, 2.5, 0.25, 12, NA, 0.75, NA, 1.5),
  residual_severity = c(0, 0, 0, 0, 0.10, 0, 0.20, 0),
  recovery_yr = c(NA, NA, NA, NA, 15, NA, 8, NA),
  quality_low = NA_real_,
  quality_high = NA_real_,
  severity_low = NA_real_,
  severity_high = NA_real_,
  source_id = c(
    "synthetic_footprint", "synthetic_footprint", "synthetic_footprint",
    "synthetic_footprint", "synthetic_footprint", "synthetic_footprint",
    "synthetic_footprint", "synthetic_footprint"
  ),
  notes = c(
    "Permanent infill of high-value off-channel habitat.",
    "Short design-life construction pad on riffle habitat.",
    "Sub-annual access disturbance for partial-year service test.",
    "Longer minor design-life alteration.",
    "Linear recovery with permanent residual severity.",
    "Short thermal disruption in backwater habitat.",
    "Recovering passage barrier effect with residual impairment.",
    "Partial passage barrier with 1.5-year design life."
  ),
  stringsAsFactors = FALSE
)

offsets <- data.frame(
  offset_id = c("OS1-sidechannel", "OS2-riparian", "OS3-gravel", "OS4-flow"),
  offset_type = c(
    "side-channel reconstruction",
    "riparian planting",
    "spawning-gravel rehabilitation",
    "flow reconnection"
  ),
  habitat_type = c("side_channel", "run", "spawning_gravels", "backwater"),
  area_m2 = c(1800, 2400, 700, 1000),
  delta_quality = c(0.45, 0.25, 0.35, 0.50),
  delta_quality_low = c(0.35, 0.18, 0.25, 0.30),
  delta_quality_high = c(0.55, 0.32, 0.45, 0.60),
  realization = c(0.75, 0.85, 0.65, 0.40),
  realization_low = c(0.60, 0.70, 0.45, 0.20),
  realization_high = c(0.85, 0.95, 0.80, 0.60),
  maturation_yr = c(5, 8, 2, 1),
  persistence_yr = c(50, 60, 25, 15),
  impact_type = c("temporary", "temporary", "temporary", "temporary"),
  notes = c(
    "Primary offset with maturation lag and finite service life.",
    "Slow-maturing riparian treatment.",
    "Moderate-risk gravel enhancement.",
    "Low-realization hydrologic reconnection stress case."
  ),
  stringsAsFactors = FALSE
)

habitat_units_wkt <- data.frame(
  unit_id = impact_reaches$unit_id,
  habitat_type = impact_reaches$habitat_type,
  tier = impact_reaches$tier,
  area_m2 = impact_reaches$area_m2,
  severity = impact_reaches$severity,
  impact_type = impact_reaches$impact_type,
  duration_yr = impact_reaches$duration_yr,
  residual_severity = impact_reaches$residual_severity,
  recovery_yr = impact_reaches$recovery_yr,
  crs_epsg = 3005L,
  wkt = c(
    poly_wkt(1150000, 1150060, 1005000, 1005012),
    poly_wkt(1150060, 1150120, 1005000, 1005012),
    poly_wkt(1150120, 1150220, 1005000, 1005012),
    poly_wkt(1150220, 1150300, 1005000, 1005012),
    poly_wkt(1150300, 1150370, 1005000, 1005012),
    poly_wkt(1150130, 1150185, 1005020, 1005030),
    poly_wkt(1150370, 1150410, 1005000, 1005008),
    poly_wkt(1150410, 1150451, 1005000, 1005010)
  ),
  stringsAsFactors = FALSE
)

impact_footprint_wkt <- data.frame(
  footprint_id = "FP1",
  feature = "synthetic-project-disturbance-envelope",
  crs_epsg = 3005L,
  wkt = poly_wkt(1149995, 1150460, 1004995, 1005035),
  stringsAsFactors = FALSE
)

offset_polygons_wkt <- data.frame(
  offset_id = offsets$offset_id,
  crs_epsg = 3005L,
  wkt = c(
    poly_wkt(1150500, 1150560, 1005030, 1005060),
    poly_wkt(1150180, 1150280, 1005070, 1005094),
    poly_wkt(1150380, 1150450, 1005025, 1005035),
    poly_wkt(1150580, 1150630, 1005015, 1005035)
  ),
  stringsAsFactors = FALSE
)

rs_reference_samples <- data.frame(
  sample_id = sprintf("RS%02d", 1:42),
  predicted = rep(
    c("side_channel", "riffle", "run", "glide", "backwater", "scour_pool", "rapid_cascade"),
    each = 6
  ),
  observed = c(
    "side_channel", "side_channel", "run", "side_channel", "side_channel", "riffle",
    "riffle", "riffle", "riffle", "run", "riffle", "rapid_cascade",
    "run", "run", "run", "glide", "riffle", "run",
    "glide", "glide", "run", "glide", "backwater", "glide",
    "backwater", "backwater", "glide", "backwater", "side_channel", "backwater",
    "scour_pool", "scour_pool", "glide", "scour_pool", "scour_pool", "backwater",
    "rapid_cascade", "rapid_cascade", "riffle", "rapid_cascade", "rapid_cascade", "glide"
  ),
  easting = round(seq(1150010, 1150450, length.out = 42), 1),
  northing = round(rep(c(1005004, 1005009, 1005024), length.out = 42), 1),
  reference_method = rep(c("field", "photo_interpretation", "field"), length.out = 42),
  stringsAsFactors = FALSE
)

rs_map_area <- data.frame(
  class = c("side_channel", "riffle", "run", "glide", "backwater", "scour_pool", "rapid_cascade"),
  map_area_m2 = c(2520, 720, 1200, 960, 1550, 840, 410),
  stringsAsFactors = FALSE
)

rs_quality_probabilities <- data.frame(
  reach_id = impact_reaches$reach_id,
  habitat_type = impact_reaches$habitat_type,
  High = c(0.82, 0.12, 0.18, 0.06, 0.76, 0.08, 0.20, 0.55),
  Moderate = c(0.12, 0.70, 0.62, 0.20, 0.18, 0.18, 0.56, 0.30),
  Low = c(0.05, 0.15, 0.16, 0.62, 0.05, 0.58, 0.18, 0.12),
  Negligible = c(0.01, 0.03, 0.04, 0.12, 0.01, 0.16, 0.06, 0.03),
  stringsAsFactors = FALSE
)

schema <- data.frame(
  file = c(
    rep("impact_reaches.csv", length(names(impact_reaches))),
    rep("offsets.csv", length(names(offsets))),
    rep("rs_reference_samples.csv", 6),
    rep("rs_quality_probabilities.csv", 6)
  ),
  column = c(
    names(impact_reaches),
    names(offsets),
    names(rs_reference_samples),
    names(rs_quality_probabilities)
  ),
  required_for = c(
    rep("calc_hadd / hq_calc_interval", length(names(impact_reaches))),
    rep("calc_offset_lift / hq_calc_interval", length(names(offsets))),
    rep("hq_rs_accuracy", 6),
    rep("hq_rs_quality_bounds", 6)
  ),
  stringsAsFactors = FALSE
)

write_fixture(project_meta, "project_meta.csv")
write_fixture(impact_reaches, "impact_reaches.csv")
write_fixture(offsets, "offsets.csv")
write_fixture(habitat_units_wkt, "habitat_units_wkt.csv")
write_fixture(impact_footprint_wkt, "impact_footprint_wkt.csv")
write_fixture(offset_polygons_wkt, "offset_polygons_wkt.csv")
write_fixture(rs_reference_samples, "rs_reference_samples.csv")
write_fixture(rs_map_area, "rs_map_area.csv")
write_fixture(rs_quality_probabilities, "rs_quality_probabilities.csv")
write_fixture(schema, "synthetic_project_schema.csv")

attr(impact_reaches, "quality_method") <- "categorical"
loss <- calc_hadd(impact_reaches)
gain <- calc_offset_lift(offsets)
balance <- net_balance(loss, gain)
interval <- hq_calc_interval(impact_reaches, offsets)
write_fixture(as.data.frame(balance), "expected_balance.csv")
write_fixture(as.data.frame(interval$balance), "expected_interval_balance.csv")

classes <- rs_map_area$class
map_area <- stats::setNames(rs_map_area$map_area_m2, rs_map_area$class)
acc <- hq_rs_accuracy(
  observed = rs_reference_samples$observed,
  predicted = rs_reference_samples$predicted,
  classes = classes,
  map_area = map_area
)
write_fixture(data.frame(
  metric = c("overall", "quantity_disagreement", "allocation_disagreement", "total_disagreement"),
  value = c(
    acc$overall,
    acc$disagreement["quantity"],
    acc$disagreement["allocation"],
    acc$disagreement["total"]
  ),
  stringsAsFactors = FALSE
), "expected_rs_accuracy.csv")

cat(sprintf("Wrote synthetic project fixture to %s\n", OUT))
cat(sprintf("Rows: %d reaches, %d offsets, %d RS reference samples\n",
            nrow(impact_reaches), nrow(offsets), nrow(rs_reference_samples)))
cat(sprintf("Net balance: %.1f HU.yr, %.1f DSAY\n", balance$net[1], balance$net[2]))
