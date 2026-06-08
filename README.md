# hadd-quantify

A tool to quantify the area and ecological value impacted by a **Harmful Alteration, Disruption, or Destruction (HADD) of fish habitat**, in a metric that is comparable across projects.

The metric combines physical area, habitat quality, and species/habitat productivity into a standardized unit of **productivity-years lost or gained**, anchored to a locked library of coefficients drawn from DFO technical reports and peer-reviewed literature. The same coefficient library version is used across projects, so two HADD assessments produced by the tool are directly comparable.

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
HADD impact (productivity-years, m²·yr) = Σ_reach ( Area × Quality × P_rel × Severity × ServiceLossYears )
```

A Habitat Equivalency Analysis currency: a habitat area, scaled by dimensionless condition
and productivity factors, integrated over the time the service is impaired. Where

- **Area** — m² of impacted habitat (from GIS or tabular entry)
- **Quality** — 0–1 condition of the reach relative to its habitat type's potential; scored via categorical tiers (default), composite HSI, or BC FHAP (optional), each a versioned crosswalk to the same 0–1 scale (see methods §4)
- **P_rel** — dimensionless relative productivity weight of the habitat type (reference = 1.0), derived by normalizing the locked DFO/literature P/B coefficients
- **Severity** — fraction of productive capacity lost: Destruction = 1.0; Alteration and Disruption per documented rubric
- **ServiceLossYears** — years of impairment (permanent = project design life; temporary = area under the recovery curve)

Result units are m²·yr ("productivity-weighted habitat-area-years"). An optional reference
productivity scalar converts this to an estimated foregone production (g) for communication
— interpretive only, not the comparable currency. Offset lift uses the same equation with
quality uplift; net balance is loss − gain. See `docs/methods.md` §2 for the full definition.

## Repository structure

```
hadd-quantify/
├── R/                 # Calculation engine and helpers
├── data/              # Locked, versioned coefficient and lookup tables (RDS/CSV)
├── data-raw/          # Source spreadsheets and scripts that build /data
├── inst/extdata/      # Excel workbook template and example inputs
├── tests/testthat/    # Unit and synthetic-case tests
├── vignettes/         # Worked examples
├── docs/              # Methods document, user guide, milestone schedule
├── man/               # Generated function docs
├── DESCRIPTION
├── PLAN.md
├── MILESTONES.md
└── README.md
```

## Status

**Phase: Planning / Scoping.** v1.0 target is 22 weeks (thorough validation timeline). See `MILESTONES.md` for the schedule and `PLAN.md` for the full development plan.

## Authoring

Internal consulting tool. Single-author repo at this stage.

## License

To be determined before any external distribution.
