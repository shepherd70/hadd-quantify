# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Version-of-record applies to the coefficient library and the workbook template
in lockstep with the package version.

## [Unreleased]

### Added
- **M8 Phase 5 — remote-sensing classification wired into the engine (t78).** New `R/rs_classify.R`
  makes the remote-sensing classifier a fourth, selectable quality method (methods.md §4.5) without a
  new engine term. `hq_reaches_from_rs()` (the RS analogue of `hq_reaches_from_sf()`) validates a
  classified habitat-unit `sf` layer with the same CRS discipline as `R/gis.R` and the same label
  discipline as `hq_quality_categorical()`, then flows it into `calc_hadd()`; `hq_quality_remote_sensing()`
  resolves quality from either a categorical `tier` or a continuous `condition ∈ [0, 1]`
  (`Quality = type_base × condition`, D1). Every output is stamped `quality_method = "remote_sensing"`
  and the `classifier_version` of record from a new version-of-record manifest
  (`hq_classifier_manifest()` → `inst/extdata/hq_classifier_manifest.csv`, rebuilt by
  `data-raw/build_classifier_manifest.R`), mirroring the coefficient-library discipline. The classifier
  itself remains a **provisional** synthetic-data prototype (accuracy/uncertainty Phases 3–4 open), so
  the method is not part of the locked v1.0 supported set. `.gitignore` extended for RS/LiDAR/model
  artifacts (`.las/.laz/.img/.jp2/.nc/.vrt/.rds/.onnx`). Tests in `tests/testthat/test-rs-classify.R`.
- **M2 coefficient library locked — v1.0 (`1.0.0-calibrated`, t26).** The lock research read the cited
  sources directly and found they fix the 0–1 scales, endpoints and orderings but **not** the specific
  intermediate values (no per-tier or per-habitat weight table is published). Each value is therefore
  graded **`sourced`** (scales/endpoints/orderings — HEP optimum = 1.0, HEA/SQT total loss = 1.0, the
  0.50 mid-severity anchor, the Bisson type set, the Nickelson ordering), **`calibrated`** (intermediate
  values, bracketed by the M5 sweeps), or **`provisional`** (`groundwater_channel`, `spawning_gravels`
  — no value basis yet). One ordering error was corrected: `riffle` base value **0.70 → 0.45**, since
  Nickelson (1992) ranks riffle below run/glide. `hq_library_manifest` records the version-of-record;
  rationale in `docs/coefficient-sourcing-proposal.md`. Resolves audit **MAJ-2**.
- **MAJ-2 coefficient citations.** The library now carries a graded provenance
  (`provenance_grade` = *sourced* / *calibrated* / *provisional*) and `source` citations resolving to a new
  `hq_coefficient_sources` register — Minns 1997 (DFO productivity/SI weighting), USFWS HEP/HSI,
  NOAA HEA (severity = service loss), the Stream Functions Pyramid (Harman et al. 2012), FHAP
  (Johnston & Slaney 1996), Bisson et al. 1982, Nickelson et al. 1992, and others — replacing the
  blanket `provisional-uncited`. Rationale and grades in `docs/coefficient-sourcing-proposal.md`.
  The values were locked and graded at t26 (see the library-lock entry above).
- **M2 coefficient library (provisional v1.0).** Versioned, reproducibly-built data objects
  (`data-raw/build_coefficients.R` → `data/*.rda`, `inst/extdata/*.csv`): categorical condition
  tiers (D3), habitat-type base values (D1), severity tiers (D2), the Pathways-of-Effects → severity
  crosswalk, and the analysis conventions (D4/D5). Every value carries
  `provenance_status = "provisional-uncited"` (audit MAJ-2) and a `library_version` stamp
  (`0.1.0-provisional`); `hq_library_manifest` records the version-of-record.
- **M3 calculation engine.** `calc_hadd()`, `calc_offset_lift()`, and `net_balance()` implement the
  metric with the annual-step service integral (`hq_service_years()`), discrete-annual 0% / 3% dual
  reporting, the 100-year in-perpetuity horizon, partial-recovery composition, and absolute
  cross-type `Quality` (`hq_quality()` / `hq_quality_categorical()`). `net_balance()` caps
  `loss_recovered` at 100% (resolves audit MIN-1).
- **GIS preprocessing layer (`R/gis.R`).** `hq_intersect_footprint()` clips habitat-unit polygons
  to the impact footprint and attributes impacted area (m2) per unit (projected/metric CRS required;
  lon/lat and CRS mismatch rejected; slivers dropped). `hq_build_reaches()` carries attributes to
  the engine schema and derives `Quality` (D1) from `tier` + `habitat_type`; `hq_reaches_from_sf()`
  chains the two into an engine-ready `reaches` table.
- **M4 Excel workbook I/O (`R/workbook_io.R`).** `hq_write_workbook()` runs the engine and writes a
  version-stamped DFO-ready workbook (Meta, Reaches, Offsets, read-only Coefficients, Results, and a
  machine-readable Balance ledger on both 0%/3% bases). `hq_read_inputs()` reads the inputs back and
  `hq_verify_workbook()` recomputes the balance in R and checks it against the stored sheet (Excel ≡ R,
  catches manual edits). *Calculations are R-computed and written; live in-cell Excel formula parity is
  a follow-up (t48).*
- **M5 validation & sensitivity.** `hq_example_cases()` provides the six synthetic use-envelope cases
  (t54–t59), each validated to a hand-calculated total and to Excel ≡ R (t60). `hq_sweep_coefficients()`,
  `hq_sweep_quality()`, and `hq_sweep_severity()` (`R/sensitivity.R`) quantify how far results move under
  ±20% coefficient uncertainty and the D2/D3 anchor variants (t61–t63); findings are written up in
  `docs/sensitivity-report.md` (t64) — coefficient uncertainty dominates (up to ~80% swing), and the
  net-positive conclusion is robust. The report now ships with three figures (a coefficient-sensitivity
  tornado, the D3-vs-D2 anchor comparison, and the net-positive robustness bars) generated by
  `docs/figures/make_sensitivity_figures.R` in base R graphics (no `ggplot2` dependency added) and a
  Word render (`docs/sensitivity-report.docx`, via pandoc) — closing t64 and M5.
- **Unit-test suite (130 tests, all passing).** Covers the metric edge-case oracles (Cases 1/3/4/5),
  tasks t37–t43, the GIS preprocessing flow (t33–t35), the M4 workbook round-trip/parity
  (t50/t51/t53), and the M5 validation cases + sensitivity sweeps (t54–t63) via `testthat`.

### Changed
- **Metric unit changed to habitat-unit-years (HU·yr)** on the HEP/HEA basis. Equation is
  now `Area × Quality × Severity × Duration` (the absolute productivity rate is removed).
  Supersedes the interim "production-equivalent (grams)" resolution and the earlier
  "productivity-years" label. Updated across `docs/methods.md` (§2, §2.1, §3, §4, §6, §7, §9),
  `docs/literature-review.md` (new HEP [B7] and HEA [B8] entries; Randall/Minns P/B demoted to
  background), `README.md`, `PLAN.md`, `DESCRIPTION`, R roxygen, and `man/`.
- Worked example (`docs/examples/`) computes the official metric directly.
- **Offset (gain) parametrisation clarified and aligned with the worked example** (`methods.md §7`):
  for a gain, `Quality` carries the suitability *uplift* (ΔQuality) and `Severity` is a *realization
  factor* in (0, 1]; the methods text now matches the workbook column semantics (resolves audit MAJ-1).
- Milestone deliverables (`MILESTONES.md` M1/M2) re-worded from "productivity coefficient" to
  "quality-lookup / coefficient library," consistent with the §2.1 metric resolution.

### Fixed
- Scrubbed residual "productivity-based metric" framing from `literature-review.md` B2/B3/B5/B6
  relevance notes (the productivity term was removed from the metric in §2.1) — audit MAJ-3.
- Completed the B6 citation (Bradford et al. 2014, CSAS Res. Doc. 2013/067, v + 25 p.), made the
  bibliography verification legend truthful, and reconciled Smokorowski's initials to K.E. across
  B3/B6 — audit MAJ-4 / MIN-3.
- Flagged the categorical-tier (§4.2) and alteration-severity (§5.1) multipliers as provisional,
  uncited v1.0 placeholders pending M2 derivation, with a matching §9 limitation — audit MAJ-2.
- Worked example: `Loss recovered` now computes `MIN(gain, loss) / loss` (caps at 100 %) instead of
  duplicating the offset ratio — audit MIN-1.
- Documented `@return` for `calc_offset_lift()` and `net_balance()`; regenerated `man/` — audit MIN-2.
- Renamed `R/hadd-package.R` → `R/haddquantify-package.R` to match the package name — audit MIN-4.
- `DESCRIPTION`: removed `LazyData: true` (no `data/` directory yet) and added `purrr` to Imports —
  audit MIN-6 / MIN-7.
- `.gitignore`: ignore primary/regulated GIS data formats (`*.shp`, `*.gpkg`, `*.geojson`, `*.tif`,
  …) — audit MIN-9.
- `README.md` license section now references the proprietary `LICENSE` (was "to be determined") —
  audit MIN-5.

### Added
- Initial repository scaffolding: README, PLAN, MILESTONES, methods placeholder.
- R package skeleton (`DESCRIPTION`, `R/`, `tests/testthat/`).
- Placeholder functions: `calc_hadd()`, `calc_offset_lift()`, `net_balance()`.
- `.gitignore` for R, sf/GIS, and Excel artifacts.
