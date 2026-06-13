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

### Added
- Initial repository scaffolding: README, PLAN, MILESTONES, methods placeholder.
- R package skeleton (`DESCRIPTION`, `R/`, `tests/testthat/`).
- Placeholder functions: `calc_hadd()`, `calc_offset_lift()`, `net_balance()`.
- `.gitignore` for R, sf/GIS, and Excel artifacts.
