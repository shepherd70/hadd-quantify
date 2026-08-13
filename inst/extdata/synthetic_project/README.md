# Synthetic Project Fixture

This directory contains a compact, real-data-shaped HADD test project. It is
fully synthetic and is intended for acceptance testing, demos, workbook
round-trips, and schema validation.

## Files

- `project_meta.csv`: provenance fields for the fixture.
- `impact_reaches.csv`: direct calculator-ready loss-side table.
- `offsets.csv`: direct calculator-ready offset table.
- `habitat_units_wkt.csv`: projected habitat-unit polygons as WKT, EPSG:3005.
- `impact_footprint_wkt.csv`: projected impact footprint polygon as WKT.
- `offset_polygons_wkt.csv`: projected offset polygons as WKT.
- `rs_reference_samples.csv`: observed/predicted labels for RS accuracy testing.
- `rs_map_area.csv`: mapped area by RS class.
- `rs_quality_probabilities.csv`: condition-tier probabilities for RS quality bounds.
- `expected_balance.csv`: current engine balance for the direct tables.
- `expected_interval_balance.csv`: current interval balance for the direct tables.
- `expected_rs_accuracy.csv`: current RS accuracy summary for the reference sample.
- `synthetic_project_schema.csv`: compact file/column map.

## Example

```r
root <- system.file("extdata", "synthetic_project", package = "haddquantify")

reaches <- read.csv(file.path(root, "impact_reaches.csv"), na.strings = "")
offsets <- read.csv(file.path(root, "offsets.csv"), na.strings = "")
attr(reaches, "quality_method") <- "categorical"

loss <- calc_hadd(reaches)
gain <- calc_offset_lift(offsets)
net_balance(loss, gain)

iv <- hq_calc_interval(reaches, offsets)
iv$balance

probs <- read.csv(file.path(root, "rs_quality_probabilities.csv"))
hq_rs_quality_bounds(
  probs[, c("High", "Moderate", "Low", "Negligible")],
  habitat_type = probs$habitat_type
)

refs <- read.csv(file.path(root, "rs_reference_samples.csv"))
areas <- read.csv(file.path(root, "rs_map_area.csv"))
map_area <- setNames(areas$map_area_m2, areas$class)
hq_rs_accuracy(refs$observed, refs$predicted, classes = areas$class, map_area = map_area)
```

Spatial WKT loading requires `sf`:

```r
units <- read.csv(file.path(root, "habitat_units_wkt.csv"), na.strings = "")
footprint <- read.csv(file.path(root, "impact_footprint_wkt.csv"), na.strings = "")

units_sf <- sf::st_as_sf(units, wkt = "wkt", crs = 3005)
footprint_sf <- sf::st_as_sf(footprint, wkt = "wkt", crs = 3005)

derived <- hq_reaches_from_sf(footprint_sf, units_sf)
calc_hadd(derived)
```
