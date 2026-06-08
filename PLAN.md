# HADD Quantification Tool — Development Plan

## 1. Goal

Build an internal-use tool that quantifies HADD (Harmful Alteration, Disruption, or Destruction) of freshwater lotic fish habitat in a metric that is comparable across projects, suitable for submission to DFO at prediction, offsetting, and verification stages of a project lifecycle.

## 2. Metric

```
Impact (productivity-years, m²·yr) = Σ_reach ( Area × Quality × P_rel × Severity × ServiceLossYears )
```

The currency is Habitat Equivalency Analysis productivity-weighted area-years (m²·yr):
`P_rel` is a dimensionless relative productivity weight (normalized P/B), `ServiceLossYears`
is the time integral of impairment. See `docs/methods.md` §2 for the resolved units.

The same equation, applied with positive sign to offset works, produces uplift. The net balance is loss − gain.

The standardization anchor — what makes results comparable across projects — is the **locked, versioned coefficient library**. Two projects analyzed with v1.0 of the tool use the same productivity coefficients, severity multipliers, and quality-method lookups by construction. Any change to the library bumps the version, and submitted projects record the version-of-record they used.

## 3. Design decisions (locked)

| Dimension | Decision |
| --- | --- |
| Lifecycle stage | Prediction + offset calc + post-construction verification |
| Metric framework | HEA-style currency: area × quality × relative-productivity weight × severity, integrated over impairment time (m²·yr) |
| Input format | GIS-first (sf in R) with tabular fallback |
| Platform | Excel workbook + R helper scripts |
| Habitat scope | Freshwater lotic (streams and rivers) only |
| Coefficient source | DFO + peer-reviewed literature defaults; locked & versioned |
| Quality scoring | Single 0–1 condition definition; versioned crosswalks: categorical tiers (default), composite HSI, BC FHAP (optional, caveated) |
| Severity treatment | Fraction of capacity lost × service-loss-years (productivity-years, m²·yr) |
| Offset side | Included in the same tool — produces a net-balance ledger |
| Distribution | Internal consulting use only |
| Timeline | Thorough (4–6 months); 22-week plan |
| Validation | Synthetic / example cases only at v1.0 |

## 4. Architecture

Four layered components:

1. **GIS preprocessing layer** — R with `sf`. Takes impact-footprint and habitat-unit polygons (shapefile / GeoPackage / sf), computes intersections, derives per-reach areas and attributes, and emits a populated input table for the workbook.
2. **Coefficient library** — versioned CSV / RDS in `/data` and `/inst/extdata`. Holds relative productivity weights `P_rel` (species × habitat type × life stage; normalized from source P/B values in g·m⁻²·yr⁻¹, which are stored alongside), the designated normalization reference, the optional reference absolute-productivity scalar, severity multipliers, the discount-rate parameter, and quality-method lookups (FHAP scoring grid, categorical tier multipliers, HSI suitability curves). Each row carries a citation.
3. **Calculation engine** — R functions: `calc_hadd()`, `calc_offset_lift()`, `net_balance()`, plus uncertainty-propagation helpers. Authoritative source of truth for results.
4. **Excel workbook UI** — separate sheets for Inputs, Coefficients (read-only, version-stamped), Quality Scoring (user picks method), Calculations (formulas mirror R), and Summary/Balance (DFO-ready output).

Round-trip: R preprocesses GIS → populates workbook → user reviews/finalizes in Excel → R re-runs from workbook for verification.

## 5. Standardization & versioning

- The `/data` coefficient library has a **version stamp** in every shipped object.
- Every workbook records the library version it used in the Summary sheet.
- Coefficient changes are made only via `data-raw/` build scripts; the resulting `/data` objects are re-built and the package version bumps.
- Past project workbooks remain pinned to their version-of-record so historical results don't silently shift.

## 6. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Coefficient drift undermines cross-project comparability | Locked + versioned library; version-of-record on every workbook |
| Synthetic-only validation may miss real-world edge cases | M6 internal pilot on a realistic case before declaring v1.0 |
| Quality-method choice introduces inconsistency across projects | Method recorded on every output; sensitivity report shows result spread across methods |
| Excel formulas drift from R logic | R is authoritative; Excel-to-R checker re-runs the math from the workbook |
| DFO policy or productivity conventions shift mid-build | Methods doc kept modular; library re-buildable from `data-raw/` |

## 7. Deliverables at v1.0

- R package (or scripts) with calculation engine, GIS preprocessing, and tests
- Locked, versioned coefficient library
- Excel workbook template (`inst/extdata/hadd_workbook_v1.xlsx`)
- Methods Document v1.0 (PDF/Word) — the standardization rationale
- User Guide (PDF) — workflow walkthrough
- Worked example (synthetic case) — vignette + workbook
- Sensitivity / defensibility report
- Versioning + changelog convention documented

## 8. Out of scope for v1.0

- Lentic, wetland, estuarine, or marine habitats (deferred)
- Regional coefficient sets beyond an initial Pacific-freshwater default (deferred)
- Public release, peer review, or DFO endorsement engagement (deferred)
- Web-app UI (Shiny) — workbook is the v1.0 interface
- Multi-user / multi-project comparison dashboard (deferred)
