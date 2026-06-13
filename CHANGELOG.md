# Changelog

All notable changes to this project will be documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Version-of-record applies to the coefficient library and the workbook template
in lockstep with the package version.

## [Unreleased]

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
