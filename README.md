# hadd-quantify

A tool to quantify the area and ecological value impacted by a **Harmful Alteration, Disruption, or Destruction (HADD) of fish habitat**, in a metric that is comparable across projects.

The metric combines physical area, habitat quality (suitability), severity of harm, and duration into a standardized unit of **habitat-unit-years (HU·yr)** — on the Habitat Evaluation Procedures (HEP) / Habitat Equivalency Analysis (HEA) basis — anchored to a locked library of quality lookups, severity tiers, and duration conventions drawn from agency and peer-reviewed sources. The same library version is used across projects, so two HADD assessments produced by the tool are directly comparable.

## Scope

- **Regulator:** Fisheries and Oceans Canada (DFO), under the Fish and Fish Habitat Protection Policy (2019) and the Authorizations Concerning Fish and Fish Habitat Protection Regulations.
- **Habitat:** Freshwater lotic (streams and rivers).
- **Lifecycle stage:** Pre-project prediction, offset-requirement calculation, and post-construction verification — same metric carried through.
- **Sides of the ledger:** Both loss (HADD) and gain (offset uplift) computed in the same tool, producing a net-effect balance sheet.

## Form factor

Excel workbook (user-facing) backed by R helper scripts:

- **R side** (authoritative): GIS preprocessing with `sf`, the calculation engine, validation, and report generation.
- **Excel workbook** (transparent UI): Per-reach inputs, version-stamped coefficient sheet, selectable quality-scoring method, calculation sheet that mirrors R, and a DFO-submission-ready summary/balance sheet.

## Metric

```
HADD impact (habitat-unit-years) = Σ_reach ( Area × Quality × Severity × Duration )
```

where

- **Area** — m² of impacted habitat (from GIS or tabular entry)
- **Quality** — 0–1 habitat-suitability score from one of three supported methods: BC FHAP, categorical tiers, or composite HSI; `Area × Quality` is a habitat unit (HEP basis)
- **Severity** — multiplier: Destruction = 1.0; Alteration and Disruption assigned per documented rubric
- **Duration** — years of impact (permanent treated as project design life or per DFO convention)

Offset lift uses the same equation with positive sign; net balance is loss − gain.

## Repository structure

```
hadd-quantify/
├── R/                 # Calculation engine and helpers
├── data/              # Locked, versioned coefficient and lookup tables (RDS/CSV)
├── data-raw/          # Source spreadsheets and scripts that build /data
├── inst/extdata/      # Excel workbook template and example inputs
├── tests/testthat/    # Unit and synthetic-case tests
├── vignettes/         # Worked examples (planned, M6)
├── docs/              # Methods document, user guide, milestone schedule
├── man/               # Generated function docs
├── DESCRIPTION
├── PLAN.md
├── MILESTONES.md
└── README.md
```

## Status

**Phase: Implementation.** M1 (methods), M2 (coefficient library, locked v1.0), and M5 (validation & sensitivity) are complete; M3 (calculation engine) and M4 (Excel workbook) are largely complete — range-based uncertainty propagation and the selectable quality-scoring sheet (t47) remain open — with M6 (documentation & pilot) and M7 (release) still pending. v1.0 target is 22 weeks (thorough validation timeline). See `MILESTONES.md` for the schedule and `PLAN.md` for the full development plan.

## Authoring

Internal consulting tool. Single-author repo at this stage.

## License

Proprietary — internal consulting use only; all rights reserved (see `LICENSE`). No license for
redistribution, publication, or external distribution is granted at this time. A formal license
will be determined before any external release.
