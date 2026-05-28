# Methods Document — HADD Quantification Tool

**Status:** Draft v0.1 (M1, Weeks 1–3). Sections 1–3 drafted from the M1 literature
review (`docs/literature-review.md`); sections 4–9 are outlined and pending.

This document is the standardization rationale for the HADD quantification tool. It is the
artifact that travels with project submissions to DFO so that a regulator can audit:

1. The metric (productivity-years) and the equation that produces it.
2. The source of every productivity coefficient.
3. The rationale for each severity multiplier and duration convention.
4. The three supported quality-scoring methods and their suitability tables.
5. The version-of-record convention that pins each project to a specific coefficient
   library version.

Citations refer to entries in the annotated bibliography (`docs/literature-review.md`),
given here as [A1]–[B6].

---

## 1. Regulatory context

The tool operates under the fish and fish habitat protection provisions of the modernized
*Fisheries Act* (Bill C-68, in force 28 August 2019). Those provisions prohibit the death
of fish by means other than fishing and the **harmful alteration, disruption, or
destruction (HADD)** of fish habitat, except as authorized.

Three instruments define the framework the tool must satisfy:

- **Fish and Fish Habitat Protection Policy Statement (2019) [A1].** Explains how DFO
  implements the provisions and confirms the avoid → mitigate → offset hierarchy that
  structures the tool's loss-and-gain ledger. The Policy Statement is informational; the
  Act and its Regulations prevail in any conflict.
- **Authorizations Concerning Fish and Fish Habitat Protection Regulations, SOR/2019-286
  [A2].** Set out the information a proponent must submit to obtain an authorization for a
  work or activity causing the death of fish and the HADD of fish habitat. These define
  the submission artifact the tool's workbook and summary sheet are designed to support.
- **Policy for Applying Measures to Offset Harmful Impacts to Fish and Fish Habitat
  (2019) [A4].** Requires proponents to demonstrate that avoidance and mitigation have been
  fully applied before offsetting residual harm, and frames the equivalency and
  offset-ratio expectations the tool's offset (gain) side must meet.

The **Pathways of Effects** framework [A3] characterizes how classes of in- or near-water
activities produce stressors that lead to effects on fish and fish habitat. The tool uses
this activity → stressor → effect logic as the basis for assigning the `Severity` term
(distinguishing alteration, disruption, and destruction; see §5).

**Why a quantitative tool.** Review of habitat-compensation outcomes in Canada found that,
of 124 authorizations examined, only a small minority could demonstrably show no net loss,
largely because assessments were qualitative and monitoring was inconsistent
[B4, Harper & Quigley 2005]. A standardized, quantitative, version-locked metric is the
direct response to that comparability gap.

## 2. Metric definition

The tool expresses HADD impact (and, with positive sign, offset uplift) as a single
quantity summed over impacted reaches:

```
Impact = Σ_reach ( Area × Quality × Productivity × Severity × Duration )
```

- **Area** — m² of impacted habitat (GIS-derived or tabular).
- **Quality** — 0–1 score from one of three methods (§4): BC FHAP, categorical tiers, or
  composite HSI. Acts as a habitat-suitability surrogate for relative productivity
  differences within a habitat type.
- **Productivity** — a species/habitat-type coefficient grounded in the production-to-
  biomass (P/B) framing of Randall & Minns (2000) [B1] and Randall (2002) [B2]. Their
  Habitat Productivity Index, HPI = Σ (B × P/B), is the closest published analogue and the
  source of the g·m⁻²·yr⁻¹ candidate units.
- **Severity** — multiplier capturing the degree of harm: Destruction = 1.0; Alteration
  and Disruption assigned per the documented rubric (§5), informed by Pathways of Effects
  [A3].
- **Duration** — years over which the impact persists.

The concept the metric operationalizes is DFO's long-standing **productive capacity** of
fish habitat, which has anchored Canadian fish-habitat policy since 1986 and is reviewed
in Minns et al. (2011) [B3]. That review groups productivity estimators by focus (habitat,
individual, population, community–ecosystem) and establishes where habitat-based
surrogates are defensible — the justification for the area × quality × productivity
composite used here.

> **Open question (to resolve before the M3 engine encodes the metric).** The
> `Productivity` term as drawn from [B1]/[B2] is already a *rate* (production per unit area
> per year, g·m⁻²·yr⁻¹). Multiplying a per-year rate by `Duration` (yr) yields cumulative
> grams of production, not "productivity-years." Either (a) `Productivity` should enter as a
> dimensionless suitability/index term with the per-year rate handled separately, or
> (b) the metric should be named for cumulative production. This must be settled here in §2
> and reflected consistently in the engine and workbook. (Carried from the project audit
> and the bibliography.)

## 3. Productivity coefficients

The coefficient library is the standardization anchor: two projects analyzed under the
same library version use identical productivity values by construction.

**Basis.** Candidate coefficients derive from the P/B literature [B1, B2]. Randall & Minns
(2000) [B1] computed species-specific P/B ratios for 79 freshwater fish species of eastern
Canada using allometry with weight-at-maturity and life expectancy; Randall (2002) [B2]
gives an allometric method for salmonid P/B from fish size, directly relevant to the
tool's freshwater lotic / salmonid scope.

**Selection criteria (draft).**

- Prefer values traceable to peer-reviewed or DFO CSAS sources with explicit methods.
- Scope v1.0 to a Pacific-freshwater lotic / salmonid default set (per PLAN.md out-of-scope
  list); defer broader regional sets to v1.1.
- Each coefficient row carries a citation and, where the source supports it, an uncertainty
  range rather than a bare point value (cf. the variability discussed in [B3]).

**Uncertainty.** Because P/B estimates carry real uncertainty, the engine propagates
range-based uncertainty (M3 deliverable) and the M5 sensitivity sweep varies coefficients
±20 % to report the resulting spread in outputs.

The concrete candidate coefficient list and provenance table are tracker tasks t08/t09 and
will be built in M2 from the sources above.

---

## Sections pending (outline)

4. **Quality scoring methods** — BC FHAP, categorical tiers, composite HSI; mapping rules to
   the 0–1 `Quality` term; how method choice is recorded per project.
5. **Severity multipliers** — Destruction = 1.0; Alteration tiers with criteria; Disruption
   with context-specific rationale; mapping from Pathways of Effects [A3].
6. **Duration accounting** — permanent (project design life) vs. temporary (years); recovery
   trajectory treatment; interaction with the §2 units question.
7. **Offset lift** — symmetry with the HADD calculation; expected-uplift conventions; tie to
   the Offsetting Policy [A4].
8. **Versioning** — coefficient library, workbook, and version-of-record convention.
9. **Limitations** — synthetic-only v1.0 validation; freshwater lotic scope; Pacific-
   freshwater default coefficients; CSAS citations [B5, B6] pending author confirmation.
