# Milestone Schedule — HADD Quantification Tool v1.0

Thorough validation timeline. 22 calendar weeks. Each milestone has a single owner (Travis) at this stage; durations assume part-time effort interleaved with consulting workload.

| # | Milestone | Weeks | Key deliverables |
| --- | --- | --- | --- |
| M1 | Methods & scoping | 1–3 | Methods Document v0.1; severity rubric; duration convention; coefficient candidate list |
| M2 | Coefficient library & lookup tables | 4–5 | Locked v1.0 coefficient library; quality-method lookups; sensitivity notes |
| M3 | Calculation engine in R | 6–9 | `calc_hadd()`, `calc_offset_lift()`, `net_balance()`; sf-based GIS preprocessing; unit tests |
| M4 | Excel workbook UI | 10–13 | Workbook template; R↔Excel handoff scripts; formula parity with R |
| M5 | Validation & sensitivity | 14–16 | 4–6 synthetic test cases; defensibility report; sensitivity analysis |
| M6 | Documentation & internal pilot | 17–20 | User Guide; Methods Document v1.0; worked example; internal pilot results |
| M7 | Release & versioning | 21–22 | v1.0 tag; changelog; version-of-record convention; v1.1 backlog |

## M1 — Methods & Scoping (Weeks 1–3)

**Objective.** Settle the methodological foundation that everything else builds on.

- Literature review: DFO Fish and Fish Habitat Protection Policy (2019), Authorizations Regulations, Pathways of Effects, counterbalance / offset guidance, and the productivity framing in Bradford, Minns, Randall, and primary literature.
- Compile a candidate quality-lookup / coefficient list (habitat type × condition, with species and life-stage suitability where applicable) with citations.
- Define severity multipliers: Destruction = 1.0; Alteration tiers (e.g., 0.25 / 0.50 / 0.75) with criteria; Disruption with context-specific rationale.
- Define duration accounting (permanent treated as project design life or per DFO convention; temporary in years; recovery trajectory if any).
- **Deliverable:** Methods Document v0.1 (Word) — the standardization rationale, sufficient to defend the math to a DFO reviewer.

## M2 — Coefficient Library & Lookup Tables (Weeks 4–5)

**Objective.** Lock the data layer that makes results comparable.

- Build the quality-lookup and coefficient tables from the M1 candidate list.
- Build quality-method lookups: BC FHAP scoring grid, categorical tier multipliers (high / moderate / low / negligible), composite HSI suitability curves.
- Run internal sensitivity checks on the most uncertain coefficients; flag any that warrant a documented range rather than a point value.
- Lock v1.0 of the library; tag and version-stamp the data objects.
- **Deliverable:** `/data/*.rda` and `/inst/extdata/*.csv` with version field; coefficient provenance table.

## M3 — Calculation Engine in R (Weeks 6–9)

**Objective.** Authoritative computation, exercised by tests.

- R package skeleton (DESCRIPTION, NAMESPACE, `R/`).
- Core functions: `calc_hadd()`, `calc_offset_lift()`, `net_balance()`.
- GIS preprocessing helpers using `sf`: footprint × habitat-unit intersection, area attribution, attribute carry-through.
- Uncertainty propagation helpers (range-based, since coefficients carry uncertainty).
- Unit tests against synthetic inputs (`tests/testthat/`): zero-quality reach, max-quality reach, multi-reach, temporary disruption, permanent destruction, offset-only, net-positive.
- **Deliverable:** Working R package passing all unit tests.

## M4 — Excel Workbook UI (Weeks 10–13)

**Objective.** The user-facing interface and the DFO-submission artifact.

- Workbook sheets: Inputs, Coefficients (read-only, version-stamped), Quality Scoring (selectable method), Calculations (mirrors R), Summary / Balance.
- R-to-Excel handoff: from GIS preprocessing output, populate a fresh workbook with one row per reach.
- Excel-to-R verification: re-run the math in R from a finalized workbook to confirm no manual edits broke parity.
- **Deliverable:** `inst/extdata/hadd_workbook_v1.xlsx`; `R/workbook_io.R`.

## M5 — Validation & Sensitivity (Weeks 14–16)

**Objective.** Confirm the tool behaves as designed and document where uncertainty lives.

- Build 4–6 synthetic test cases covering the use envelope: small alteration; large destruction; multi-reach mixed impact; temporary disruption with recovery; offset-only uplift; net-positive balance.
- Verify Excel ≡ R outputs to within rounding for every case.
- Sensitivity sweep: vary coefficients ±20 %, swap quality methods on identical inputs, vary severity assumptions; tabulate output spread.
- **Deliverable:** Defensibility / Sensitivity Report (Word) with figures.

## M6 — Documentation & Internal Pilot (Weeks 17–20)

**Objective.** Make the tool usable without the author present.

- User Guide (PDF): step-by-step workflow, screenshots, how to interpret outputs.
- Methods Document v1.0 (PDF): finalized version of M1 doc, the artifact that travels with DFO submissions.
- Worked example vignette: run a synthetic project from raw GIS to finished workbook.
- Internal pilot: apply the full tool to a realistic case; capture usability issues; fix blockers.
- **Deliverable:** Documentation package; pilot lessons-learned note.

## M7 — Release & Versioning (Weeks 21–22)

**Objective.** Cut a stable v1.0 and set up the maintenance pattern.

- Tag v1.0 in git (workbook + R + coefficient library all versioned together).
- Write `CHANGELOG.md` and document the version-of-record convention.
- Backlog v1.1: lentic / wetland habitats, additional regional coefficient sets, refined offset module, optional Shiny front-end.
- **Deliverable:** Git tag `v1.0.0`; CHANGELOG; v1.1 backlog issue list.

## Dependencies and slack

M1 → M2 → M3 are sequential; M4 can start mid-M3 once the engine API is stable. M5 depends on M3 and M4 both being complete. M6 and M7 strictly follow M5.

Slack: ~2 weeks distributed across the timeline. If consulting workload eats more than that, the most compressible milestones are M5 (cut to 3 cases) and M6 (defer the vignette to v1.1).
