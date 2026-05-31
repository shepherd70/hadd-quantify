# Methods Document — HADD Quantification Tool

**Status:** Draft v0.1 (M1, Weeks 1–3). Sections 1–9 drafted from the M1 literature
review (`docs/literature-review.md`). The §2 units question is resolved (see §2.1). Lookup
*values* in §4–6 are v1.0 placeholders to be locked in M2.

This document is the standardization rationale for the HADD quantification tool. It is the
artifact that travels with project submissions to DFO so that a regulator can audit:

1. The metric (production-equivalent, grams of fish production) and the equation that
   produces it.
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
Impact (g production) = Σ_reach ( Area × Quality × Productivity × Severity × Duration )
```

- **Area** — m² of impacted habitat (GIS-derived or tabular).
- **Quality** — dimensionless 0–1 score from one of three methods (§4): BC FHAP,
  categorical tiers, or composite HSI. Acts as a habitat-suitability surrogate that scales
  the reach's realized productivity relative to the coefficient's reference condition.
- **Productivity** — a species/habitat-type production *rate* (g·m⁻²·yr⁻¹) grounded in the
  production-to-biomass (P/B) framing of Randall & Minns (2000) [B1] and Randall (2002)
  [B2]. Their Habitat Productivity Index, HPI = Σ (B × P/B), is the closest published
  analogue and the source of the g·m⁻²·yr⁻¹ units.
- **Severity** — dimensionless multiplier capturing the degree of harm: Destruction = 1.0;
  Alteration and Disruption assigned per the documented rubric (§5), informed by Pathways
  of Effects [A3].
- **Duration** — years over which the impact persists.

The concept the metric operationalizes is DFO's long-standing **productive capacity** of
fish habitat, which has anchored Canadian fish-habitat policy since 1986 and is reviewed
in Minns et al. (2011) [B3]. That review groups productivity estimators by focus (habitat,
individual, population, community–ecosystem) and establishes where habitat-based
surrogates are defensible — the justification for the area × quality × productivity
composite used here.

### 2.1 Units and the metric name (resolved)

The metric's output unit is **grams of fish production** — i.e. the cumulative fish
production *foregone* (HADD) or *gained* (offset) over the duration of the impact. The
dimensional analysis is explicit:

```
m²  ×  (dimensionless)  ×  g·m⁻²·yr⁻¹  ×  (dimensionless)  ×  yr  =  g
 Area      Quality          Productivity        Severity      Duration   production
```

The earlier working label "productivity-years" was a misnomer: multiplying a per-year
production *rate* by a duration in years cancels the time dimension and yields a cumulative
mass of production, not an area-time or rate-time quantity. The tool therefore names its
output **production-equivalent (g)** and reports it as grams (or kg / t for large
projects). Loss and gain are expressed in the same unit so the net-balance ledger (§7)
subtracts like for like.

This resolution fixes the role of each term: `Productivity` carries the rate and units;
`Quality` and `Severity` are dimensionless modifiers in [0, 1]; `Duration` supplies the
integration window in years. The M3 engine and the workbook encode the metric exactly as
above, and the Summary sheet labels totals "production-equivalent (g of fish production),
library version v_x.y".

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

## 4. Quality scoring methods

`Quality` is a dimensionless value in [0, 1] that scales a reach's realized productivity
relative to the reference condition implied by its `Productivity` coefficient. A score of
1.0 means the reach is in the reference condition the coefficient was derived for; lower
scores discount it proportionally. The tool supports three interchangeable methods so that
the user can match the method to the data available for a given project. **The method is
chosen per project, recorded on every output, and held constant across all reaches within
a project** — mixing methods within one assessment is not permitted, because it would break
the internal comparability the tool exists to provide.

### 4.1 BC FHAP (Fish Habitat Assessment Procedure)

For projects with field habitat surveys, the BC Resources Inventory Committee FHAP scoring
grid rates habitat attributes (cover, substrate, pool/riffle structure, bank stability,
etc.). The tool maps the composite FHAP rating onto [0, 1] via a documented lookup
(M2 deliverable). Highest rating → 1.0; lowest → the floor value in the lookup.

### 4.2 Categorical tiers

For projects with only a professional judgement of habitat condition, the user assigns one
of four tiers, each mapped to a fixed multiplier:

| Tier | Quality |
| --- | --- |
| High | 1.00 |
| Moderate | 0.65 |
| Low | 0.35 |
| Negligible | 0.10 |

The tier→value mapping is part of the versioned library (§8); the values above are the
v1.0 defaults pending the M2 sensitivity check.

### 4.3 Composite HSI (Habitat Suitability Index)

For projects with species-specific habitat data, the user supplies suitability-index curves
for each governing variable; the geometric mean of the per-variable SIs gives the composite
HSI in [0, 1], used directly as `Quality`. This is the most data-intensive method and the
most defensible where the inputs exist.

### 4.4 Recording the method

Every workbook and every engine output records which method produced each `Quality` value.
The M5 sensitivity report runs identical inputs through all three methods to quantify the
spread attributable to method choice.

## 5. Severity multipliers

`Severity` is a dimensionless multiplier in (0, 1] that expresses how much of a reach's
productive capacity the impact removes. It maps directly onto the three statutory categories
of HADD, with the category determined from the Pathways of Effects activity → stressor →
effect logic [A3].

| Category | Severity | Basis |
| --- | --- | --- |
| **Destruction** | 1.00 | Productive capacity eliminated for the duration (e.g. infilling, permanent dewatering, channelization to bare substrate). |
| **Alteration** | 0.25 / 0.50 / 0.75 | Partial, persistent reduction in productive capacity. Tier set by the fraction of governing habitat functions impaired (see §5.1). |
| **Disruption** | context-specific | Temporary interference with habitat function (e.g. construction-window turbidity, noise, barrier to passage) without altering the physical habitat. Severity assigned with the duration in §6; rationale documented per project. |

### 5.1 Alteration tiers

Alteration severity is assigned by counting how many of the reach's governing habitat
functions (spawning, rearing, feeding, cover/refuge, migration) the impact materially
impairs:

| Functions impaired | Severity | Label |
| --- | --- | --- |
| Most functions; capacity largely lost but reach not destroyed | 0.75 | Severe alteration |
| About half of functions impaired | 0.50 | Moderate alteration |
| A minor subset impaired | 0.25 | Minor alteration |

The assessor records which functions were judged impaired and why. These tier values are
v1.0 defaults in the versioned library and are exercised in the M5 sensitivity sweep.

### 5.2 Disruption

Disruption does not alter the physical habitat, so its harm is dominated by *how long* the
disruption lasts relative to the affected life-history window. The assessor assigns a
severity reflecting the fraction of productive capacity foregone during the disruption and
pairs it with a short `Duration` (§6). Because disruption is inherently context-specific,
v1.0 provides guidance rather than a fixed table, and every disruption entry carries a
free-text rationale that travels to the workbook.

## 6. Duration accounting

`Duration` supplies the integration window (years) over which foregone production accrues.

- **Permanent impacts** are assigned the project's design life, or a DFO-convention default
  where the design life is undefined. The default and its source are recorded in the
  versioned library; v1.0 documents the chosen convention rather than leaving it implicit.
- **Temporary impacts** use the elapsed years of the impact (e.g. a two-season construction
  disruption → the fraction of a year the function is actually foregone).
- **Recovery trajectories.** Where a reach recovers gradually after the impact ends, the
  effective duration is the area under the recovery curve (full impact until recovery
  begins, then a declining fraction to baseline), not the calendar time to full recovery.
  v1.0 supports a simple linear-recovery option; non-linear trajectories are deferred to
  v1.1. The same recovery logic applies, with opposite sign, to the maturation of offset
  works (§7).

Because `Productivity` is a per-year rate (§2), `Duration` is the only term carrying the
time dimension; the product is a cumulative mass of production, as the §2.1 dimensional
analysis shows.

## 7. Offset lift

Offset works are computed with the **same equation** as HADD, applied with positive sign:
`Area × Quality × Productivity × Severity × Duration`, where for a gain `Severity`
represents the *gain in productive capacity* the work delivers (a restored reach moving from
Quality 0.2 to 0.8 contributes the difference) and `Duration` is the years the uplift
persists, net of any maturation lag (the time before the work reaches its target function,
handled with the §6 recovery logic in reverse).

The **net balance** is

```
Net = Σ gains − Σ losses        (g production)
```

A net result ≥ 0 indicates no-net-loss / net-gain in the tool's metric. Per the Offsetting
Policy [A4], offsetting is only credited after avoidance and mitigation have been applied;
the tool records (but does not itself enforce) that the avoid → mitigate → offset hierarchy
was followed, and supports the offset-ratio expectations by reporting gain and loss
separately as well as netted. Equivalency caveats — e.g. like-for-like habitat type and
the discounting of distant-future or uncertain gains — are documented as limitations (§9)
and surfaced in the M5 defensibility report.

## 8. Versioning

Standardization depends on a single, locked source of coefficients and lookups:

- The coefficient library (`/data/*.rda`, `/inst/extdata/*.csv`) carries a **version field**
  in every shipped object: productivity coefficients, the §4 quality lookups, the §5
  severity tiers, and the §6 duration defaults.
- Every workbook records, on its Summary sheet, the **library version-of-record** it was run
  against. Past project workbooks stay pinned to their version-of-record so historical
  results never silently shift when the library is updated.
- Coefficient and lookup changes are made only through `data-raw/` build scripts; the `/data`
  objects are rebuilt and the **package version bumps** in lockstep (workbook template and
  library versioned together).
- The changelog (`CHANGELOG.md`) records what changed between library versions and why, so a
  reviewer can trace any difference between two projects to a specific version delta.

## 9. Limitations

- **Synthetic-only validation at v1.0.** The tool is validated against synthetic test cases
  (M5) and one internal pilot (M6), not a broad field-validation program. Results are
  internally consistent and defensible in their assumptions, but absolute production
  estimates inherit the uncertainty of the underlying P/B coefficients [B1, B2, B3].
- **Freshwater lotic scope.** Streams and rivers only. Lentic, wetland, estuarine, and
  marine habitats are out of scope for v1.0.
- **Pacific-freshwater default coefficients.** The v1.0 library is a salmonid-oriented
  Pacific-freshwater default set; other regional coefficient sets are deferred to v1.1.
  Applying v1.0 outside that envelope requires documented professional judgement.
- **Coefficient uncertainty.** P/B-derived productivity values carry real uncertainty; the
  engine propagates range-based uncertainty and the M5 sweep reports the ±20 % spread, but
  the central estimates remain literature surrogates, not site-measured production.
- **Quality-method dependence.** The three §4 methods can return different `Quality` values
  for the same reach; the method is recorded per project and the M5 report quantifies the
  resulting spread, but cross-project comparisons are strictly valid only within a method.
