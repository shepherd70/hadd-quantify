# Synthetic M8 test data — a self-consistent "Blackwater Creek" AOI standing in
# for the four project inputs the Phase 0 scoping note asks the team to confirm
# (docs/remote-sensing-phase0-scoping.md §10 / decision register D0-1..D0-7):
#
#   ITEM 1  AOI footprint GIS (impacted + offset reaches)  -> sf layers (EPSG:3005)
#   ITEM 2  Acquisition-tier decision                      -> scoping_decisions.csv
#   ITEM 3  Existing FHAP/RISC/TEM field data              -> field_surveys.csv
#   ITEM 4  Class-scope (subset of the 12 mesohabitat types)-> scoping_decisions.csv
#
# Reproducible, R-authoritative, entirely SYNTHETIC (validation ethos, PLAN.md §3).
# Run from the repo root:
#   Rscript data-raw/build_m8_testdata.R
# Writes data-raw/m8-testdata/ (git-ignored) and prints a HADD balance proving the
# AOI layers flow through the EXISTING engine (hq_reaches_from_sf -> calc_hadd ->
# net_balance) — the path M8's classifier will one day populate automatically.

suppressWarnings(suppressMessages({
  if (requireNamespace("pkgload", quietly = TRUE)) pkgload::load_all(".", quiet = TRUE) else library(haddquantify)
  library(sf)
}))

set.seed(2026)                       # deterministic geometry + field-survey jitter
CRS_BCALBERS <- 3005L                # BC Albers, metres — matches R/gis.R
OUT <- file.path("data-raw", "m8-testdata")
dir.create(OUT, showWarnings = FALSE, recursive = TRUE)

# axis-aligned rectangle polygon (metres), same idiom as tests/testthat/test-gis.R
mk_sq <- function(xmin, xmax, ymin, ymax)
  sf::st_polygon(list(rbind(
    c(xmin, ymin), c(xmax, ymin), c(xmax, ymax), c(xmin, ymax), c(xmin, ymin))))

## ===== ITEM 1 — AOI footprint GIS ==========================================
# A ~560 m synthetic headwater reach of "Blackwater Creek" on the Nechako Plateau,
# segmented into a realistic mesohabitat sequence plus one off-channel side unit.
x0 <- 1150000; y0 <- 1005000; wch <- 12          # BC Albers origin; ~12 m wetted width

main <- data.frame(
  habitat_type = c("riffle","run","scour_pool","glide","riffle","run","glide","backwater"),
  tier         = c("Moderate","Moderate","High","Low","Moderate","Low","Moderate","Low"),
  len_m        = c(45, 70, 55, 60, 40, 75, 65, 50),
  stringsAsFactors = FALSE)
xb <- x0 + c(0, head(cumsum(main$len_m), -1))     # unit west edges
xe <- x0 + cumsum(main$len_m)                     # unit east edges
main_geom <- Map(function(a, b) mk_sq(a, b, y0, y0 + wch), xb, xe)
side_geom <- mk_sq(x0 + 180, x0 + 250, y0 + wch + 8, y0 + wch + 17)   # off-channel

hu <- rbind(main[, c("habitat_type", "tier")],
            data.frame(habitat_type = "side_channel", tier = "High", stringsAsFactors = FALSE))
hu$unit_id           <- sprintf("BWC-%02d", seq_len(nrow(hu)))
# Impact scenario carried on the units (the engine reads severity/impact_type here):
#   the access-road crossing DESTROYS unit 1 (permanent, sev 1.0);
#   the laydown pad ALTERS units 2-3 (design-life 25 y, moderate severity);
#   temporary dewatering DISRUPTS the side channel (recovering, 15 y).
hu$severity          <- c(1.00, 0.50, 0.50, 0, 0, 0, 0, 0, 0.50)
hu$impact_type       <- c("permanent","design_life","design_life","permanent","permanent",
                          "permanent","permanent","permanent","recovering")
hu$duration_yr       <- c(NA, 25, 25, NA, NA, NA, NA, NA, NA)
hu$residual_severity <- c(0, 0, 0, 0, 0, 0, 0, 0, 0.10)
hu$recovery_yr       <- c(NA, NA, NA, NA, NA, NA, NA, NA, 15)
habitat_units <- sf::st_sf(hu, geometry = sf::st_sfc(c(main_geom, list(side_geom)), crs = CRS_BCALBERS))

# Impact footprint: road crossing + laydown pad (over units 1-3) and a separate
# side-channel dewatering extent (over the off-channel unit).
footprint <- sf::st_sf(
  feature  = c("road_crossing_and_pad", "side_channel_dewatering"),
  geometry = sf::st_sfc(mk_sq(x0 - 5, x0 + 170, y0 - 5, y0 + wch + 5),
                        mk_sq(x0 + 175, x0 + 255, y0 + wch + 3, y0 + wch + 20),
                        crs = CRS_BCALBERS))

# Offsets as GIS polygons: side-channel reconstruction + riparian planting.
os_geom <- sf::st_sfc(mk_sq(x0 + 320, x0 + 380, y0 + 30, y0 + 60),    # 1,800 m2
                      mk_sq(x0 + 120, x0 + 220, y0 + 70, y0 + 94),    # 2,400 m2
                      crs = CRS_BCALBERS)
offsets <- sf::st_sf(
  offset_id      = c("OS1-sidechannel", "OS2-riparian"),
  area_m2        = as.numeric(sf::st_area(os_geom)),
  delta_quality  = c(0.45, 0.30),
  realization    = c(0.75, 0.85),
  maturation_yr  = c(5, 8),
  persistence_yr = c(50, 60),
  geometry       = os_geom)

## ===== Proof: the synthetic AOI runs through the EXISTING engine ===========
reaches <- hq_reaches_from_sf(footprint, habitat_units)   # intersect + derive quality
loss    <- calc_hadd(reaches)
gain    <- calc_offset_lift(sf::st_drop_geometry(offsets))
balance <- net_balance(loss, gain)

## ===== ITEM 3 — synthetic FHAP/RISC/TEM field surveys (training labels) =====
classes <- c("riffle", "run", "scour_pool", "glide", "backwater", "side_channel")
tier_by <- c(riffle="Moderate", run="Moderate", scour_pool="High",
             glide="Low", backwater="Low", side_channel="High")
# per-class remote-sensing feature profiles (means): depth, %slope, NDVI, MNDWI, temp, canopy
prof <- list(
  riffle       = c(depth=0.15, slope=2.6, ndvi=0.22, mndwi=0.45, temp=12.2, chm=4),
  run          = c(depth=0.35, slope=0.9, ndvi=0.25, mndwi=0.50, temp=12.8, chm=5),
  scour_pool   = c(depth=0.95, slope=0.3, ndvi=0.30, mndwi=0.60, temp=13.5, chm=8),
  glide        = c(depth=0.45, slope=0.5, ndvi=0.28, mndwi=0.52, temp=13.0, chm=6),
  backwater    = c(depth=0.55, slope=0.1, ndvi=0.55, mndwi=0.55, temp=14.5, chm=7),
  side_channel = c(depth=0.25, slope=0.4, ndvi=0.62, mndwi=0.48, temp=13.8, chm=9))
n_per <- 4L
tier_levels <- c("High", "Moderate", "Low", "Negligible")
attr_cols <- c("riparian","instream_cover","bank_stability","substrate",
               "channel_complexity","connectivity","flow_thermal")

fs <- do.call(rbind, lapply(classes, function(cl) {
  p <- prof[[cl]]
  d <- data.frame(
    method           = sample(c("FHAP","RISC-recce","TEM"), n_per, replace = TRUE),
    habitat_type_obs = cl,
    tier_obs         = unname(tier_by[[cl]]),
    ndvi          = round(pmax(0, pmin(1, rnorm(n_per, p[["ndvi"]],  0.05))), 3),
    mndwi         = round(rnorm(n_per, p[["mndwi"]], 0.05), 3),
    chm_m         = round(pmax(0,    rnorm(n_per, p[["chm"]],   1.2)), 2),
    slope_pct     = round(pmax(0,    rnorm(n_per, p[["slope"]], 0.4)), 2),
    water_depth_m = round(pmax(0.02, rnorm(n_per, p[["depth"]], 0.06)), 2),
    water_temp_c  = round(rnorm(n_per, p[["temp"]], 0.6), 1),
    stringsAsFactors = FALSE)
  # condition attributes: centred on the unit tier, +/-1 tier of jitter
  for (a in attr_cols) d[[a]] <- vapply(seq_len(n_per), function(i) {
    j <- match(unname(tier_by[[cl]]), tier_levels) + sample(c(-1, 0, 0, 0, 1), 1)
    tier_levels[min(length(tier_levels), max(1L, j))]
  }, character(1))
  d
}))
fs$survey_id <- sprintf("FS-%03d", seq_len(nrow(fs)))
fs$easting   <- round(x0 + runif(nrow(fs), 0, 560), 1)     # BC Albers point locations
fs$northing  <- round(y0 + runif(nrow(fs), -5, 30), 1)
field_surveys <- fs[, c("survey_id","method","easting","northing","habitat_type_obs","tier_obs",
                        attr_cols, "ndvi","mndwi","chm_m","slope_pct","water_depth_m","water_temp_c")]

## ===== ITEMS 2 & 4 (+ full register) — scoping decisions with test values ===
mapped     <- classes
all12      <- c("side_channel","groundwater_channel","scour_pool","beaver_pond","plunge_pool",
                "spawning_gravels","backwater","dammed_pool","run","glide","riffle","rapid_cascade")
not_mapped <- setdiff(all12, mapped)
decisions <- data.frame(
  id       = c("D0-1","D0-2","D0-3","D0-4","D0-5","D0-6","D0-7"),
  decision = c("AOI reaches (impact + offset)","Class subset to map","LidarBC coverage over AOI",
               "Acquisition tier","Training/reference data","Reference-sample design","Metadata/accuracy standard"),
  test_value = c(
    "aoi_habitat_units.gpkg (8 main + 1 side unit, EPSG:3005) + aoi_impact_footprint.gpkg + aoi_offsets.gpkg",
    paste0("MAP (", length(mapped), "/12): ", paste(mapped, collapse = ", "),
           "  |  NOT-OBSERVED: ", paste(not_mapped, collapse = ", ")),
    "synthetic — assume LidarBC-covered",
    "T1 (free satellite + LidarBC) + targeted T2 (UAV) on the impact/offset footprints",
    "field_surveys.csv (24 surveys across the 6 mapped classes)",
    "stratified random; ~4 reference points per mapped class, independent of training",
    "BC RISC/TEM map units + ISO 19115 lineage; accuracy per Olofsson 2014 + Pontius 2011"),
  status = "CLOSED (synthetic)",
  stringsAsFactors = FALSE)

## ===== write everything (git-ignored data-raw outputs) =====================
sf::st_write(habitat_units, file.path(OUT, "aoi_habitat_units.gpkg"),   delete_dsn = TRUE, quiet = TRUE)
sf::st_write(footprint,     file.path(OUT, "aoi_impact_footprint.gpkg"),delete_dsn = TRUE, quiet = TRUE)
sf::st_write(offsets,       file.path(OUT, "aoi_offsets.gpkg"),         delete_dsn = TRUE, quiet = TRUE)
write.csv(field_surveys,                 file.path(OUT, "field_surveys.csv"),   row.names = FALSE)
write.csv(decisions,                     file.path(OUT, "scoping_decisions.csv"),row.names = FALSE)
write.csv(sf::st_drop_geometry(reaches), file.path(OUT, "derived_reaches.csv"), row.names = FALSE)
write.csv(as.data.frame(balance),        file.path(OUT, "derived_balance.csv"), row.names = FALSE)
saveRDS(list(habitat_units = habitat_units, footprint = footprint, offsets = offsets,
             field_surveys = field_surveys, decisions = decisions, balance = balance),
        file.path(OUT, "m8_testdata.rds"))

## ===== summary =============================================================
cat(sprintf("\nM8 synthetic test data written to %s/ (git-ignored)\n", OUT))
cat(sprintf("  ITEM 1  AOI GIS : %d habitat units, %d footprint features, %d offsets (EPSG:3005)\n",
            nrow(habitat_units), nrow(footprint), nrow(offsets)))
cat(sprintf("  ITEM 2  tier    : %s\n", decisions$test_value[decisions$id == "D0-4"]))
cat(sprintf("  ITEM 3  field   : %d synthetic FHAP/RISC/TEM surveys, %d classes\n",
            nrow(field_surveys), length(unique(field_surveys$habitat_type_obs))))
cat(sprintf("  ITEM 4  classes : %d of 12 mapped (%s)\n", length(mapped), paste(mapped, collapse = ", ")))
cat("\n-- Proof: the synthetic AOI flows through the EXISTING engine --\n")
cat(sprintf("  impacted reaches intersected: %d (%.0f m2)\n", nrow(reaches), sum(reaches$area_m2)))
print(as.data.frame(balance), row.names = FALSE)
