# Methods Document — HADD Quantification Tool

**Status:** Draft v0.1 (M1, Weeks 1–3). Sections 1–3 drafted from the M1 literature
review (`docs/literature-review.md`); sections 4–9 are outlined and pending. The §2 metric
units question is now resolved (HEA-style productivity-weighted area-years, m²·yr); §6/§8
carry the three sub-decisions it leaves open (normalization reference, discounting, recovery
curve).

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
quantity — **productivity-years**, in units of productivity-weighted habitat-area-years
(m²·yr) — summed over impacted reaches:

```
Impact (m²·yr) = Σ_reach ( Area × Quality × P_rel × Severity × ServiceLossYears )
```

This is a Habitat Equivalency Analysis (HEA) currency: an area, scaled by dimensionless
condition and productivity factors, integrated over the time the habitat service is
impaired. "Productivity-years" names that productivity-weighted area-time. Each factor is
defined so the dimensions resolve cleanly:

- **Area** — m² of impacted habitat (GIS-derived or tabular). *Unit: m².*
- **Quality** — current condition of *this reach* relative to the attainable potential for
  its habitat type, 0–1, from one of three methods (§4): BC FHAP, categorical tiers, or
  composite HSI. *Dimensionless.*
- **P_rel** — *relative* productivity weight of the habitat type, dimensionless, with a
  designated reference habitat fixed at 1.0. P_rel is derived from the production-to-biomass
  (P/B) literature [B1, B2] by **normalizing absolute productivities to the reference**, so
  the science enters as *ratios between habitat types* rather than as absolute predictions.
  *Dimensionless.*
- **Severity** — fraction of productive capacity lost, capturing the degree of harm:
  Destruction = 1.0; Alteration and Disruption assigned per the documented rubric (§5),
  informed by Pathways of Effects [A3]. *Dimensionless.*
- **ServiceLossYears** — the time integral of impairment, in years. For a permanent impact
  this is the duration T; for a temporary or recovering impact it is ∫₀ᵀ impairment(t) dt —
  the area under the recovery curve (§6). *Unit: yr.*

Dimensions multiply to m² × yr = **m²·yr**, the productivity-years currency. Because Quality
and Severity already carry the impairment, the offset (gain) side uses the same expression
with quality *uplift* and a service-gain integral, yielding gains in the same m²·yr units so
the net balance subtracts like-for-like (§7).

**Quality and P_rel are orthogonal by construction.** P_rel is the intrinsic productive
capacity of the habitat *type*; Quality is the condition of the specific reach relative to
that type's potential. The expected productivity of a reach is therefore
`Reference × P_rel × Quality`, with no double counting between the two terms.

The concept the metric operationalizes is DFO's long-standing **productive capacity** of
fish habitat, which has anchored Canadian fish-habitat policy since 1986 and is reviewed
in Minns et al. (2011) [B3]. That review groups productivity estimators by focus (habitat,
individual, population, community–ecosystem) and establishes where habitat-based
surrogates are defensible — the justification for the area × quality × productivity
composite used here. Framing the currency as HEA service-area-years also aligns the metric
with the equivalency and offset-ratio expectations of the Offsetting Policy [A4] (§7).

**Optional production readout (interpretive, not the currency).** The library stores one
reference absolute productivity scalar (g·m⁻²·yr⁻¹). Multiplying the m²·yr result by it
yields an *estimated foregone production* in grams for communication with stakeholders.
This is a clearly-labelled derived figure, not the comparable currency: the absolute P/B
values carry large uncertainty, so they are defensible as the basis for *relative* weights
(where systematic error partly cancels) but are not presented as calibrated absolute
predictions (§9).

> **Resolved (was: open units question).** The earlier draft multiplied an absolute P/B
> *rate* (g·m⁻²·yr⁻¹) by Duration, which yields cumulative grams, not productivity-years.
> This is resolved by taking option (a): productivity enters as the **dimensionless relative
> weight P_rel**, the per-year rate is retained only as the optional reference scalar above,
> and the currency is the HEA quantity m²·yr. Three sub-decisions this framing forces — the
> normalization reference for P_rel, whether to discount future service-years, and the
> recovery-curve shape for ServiceLossYears — are specified in §6 and §8.

## 3. Productivity coefficients

The coefficient library is the standardization anchor: two projects analyzed under the
same library version use identical productivity values by construction.

**Basis.** Candidate coefficients derive from the P/B literature [B1, B2]. Randall & Minns
(2000) [B1] computed species-specific P/B ratios for 79 freshwater fish species of eastern
Canada using allometry with weight-at-maturity and life expectancy; Randall (2002) [B2]
gives an allometric method for salmonid P/B from fish size, directly relevant to the
tool's freshwater lotic / salmonid scope. These absolute P/B values are not used directly
in the metric; they are **normalized to the reference habitat to produce the dimensionless
relative weights P_rel** of §2. The library stores both the relative weight (used in the
calculation) and the source absolute value with its citation (used to derive the weight and
to back the optional production readout).

**Selection criteria (draft).**

- Prefer values traceable to peer-reviewed or DFO CSAS sources with explicit methods.
- Scope v1.0 to a Pacific-freshwater lotic / salmonid default set (per PLAN.md out-of-scope
  list); defer broader regional sets to v1.1.
- Designate one Pacific-freshwater salmonid habitat type as the **normalization reference**
  (P_rel = 1.0); all other weights are expressed relative to it (see §8 for how the reference
  is version-stamped).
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
6. **Duration accounting** — defines `ServiceLossYears` (§2). Permanent impact = project
   design life T; temporary/recovering impact = ∫₀ᵀ impairment(t) dt, the area under the
   recovery curve. Open sub-decisions to settle here: (a) **recovery-curve shape** — linear
   vs. asymptotic return to baseline (v1.0 default proposed: linear, as the conservative and
   transparent choice); (b) **discounting** of future service-years to present value — the
   machinery is built but the v1.0 default is **0 % (undiscounted)** to avoid importing a
   contested NRDA-style discount rate, exposed as a documented, version-stamped parameter.
7. **Offset lift** — symmetry with the HADD calculation in the same m²·yr currency: gain =
   Area × Quality-uplift × P_rel × ServiceGainYears. Expected-uplift conventions; tie to the
   Offsetting Policy [A4] equivalency and offset-ratio expectations.
8. **Versioning** — coefficient library, workbook, and version-of-record convention. Must
   also version-stamp the **normalization reference habitat** (P_rel = 1.0), the **discount
   rate**, and the **reference absolute productivity scalar** used for the optional production
   readout, since changing any of these shifts results.
9. **Limitations** — synthetic-only v1.0 validation; freshwater lotic scope; Pacific-
   freshwater default coefficients. Note explicitly that absolute P/B values are used only as
   *relative* weights (more robust to systematic error than absolute production prediction),
   and that the optional production readout is interpretive, not the comparable currency.
