# Methods Document — HADD Quantification Tool

**Status:** **v1.0 — final (tracker t66).** This is the version-of-record methods document, the
artifact that travels with a DFO submission. It supersedes v0.1 (review-complete, t17 signed off);
no methodological content changed in the promotion — decisions D1–D5 were resolved and applied at
v0.1 (§10) and MAJ-2 closed with the M2 library lock. v1.0 records that state as final, corrects the
§8 version-of-record description against the workbook the tool actually writes, and adds the
operator-facing cross-reference to `docs/user-guide.md`. Re-render the Word copy with
`pandoc docs/methods.md -o docs/methods-v1.0.docx --resource-path=docs`.

Sections 1–9 were drafted from the M1 literature
review (`docs/literature-review.md`); the §2 units question is resolved (§2.1, metric =
**habitat-unit-years (HU·yr)** on a HEP / HEA basis) and the five methodological sign-off decisions
D1–D5 are resolved and applied (see §10). The M2 quality-scoring and severity lookups are seeded in
`docs/quality-categorical-tiers.md`, `docs/severity-mapping.md`, and
`docs/quality-lookup-candidates.md`. The categorical-tier and alteration-severity anchors (§4.2,
§5.1) are **graded and locked** in the v1.0 library (`1.0.0-calibrated`; MAJ-2 resolved): their 0–1
scales, endpoints and orderings are sourced, and the intermediate values are documented
**calibrations** bracketed by the M5 sensitivity sweeps (see `docs/coefficient-sourcing-proposal.md`).
Any DFO-facing output should still carry the calibration caveat (§9). Library `1.1.0-calibrated`
adds the FHAP condition crosswalk (§4.1, t21) on the same graded basis, leaving every v1.0 value
unchanged.

This document is the standardization rationale for the HADD quantification tool. It is the
artifact that travels with project submissions to DFO so that a regulator can audit:

1. The metric (habitat-unit-years) and the equation that produces it.
2. The basis for each habitat quality-scoring method and its lookup.
3. The rationale for each severity multiplier and duration convention.
4. The three supported quality-scoring methods and their suitability tables.
5. The version-of-record convention that pins each project to a specific coefficient
   library version.

This document covers **why** the metric is defined and defended as it is. For **how** to run an
assessment — preparing inputs, choosing and stamping a quality method, producing and verifying the
workbook, and reading the two reporting bases — see the operator's companion,
`docs/user-guide.md`. The two are versioned together.

Citations refer to entries in the annotated bibliography (`docs/literature-review.md`),
given here as [A1]–[B8].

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
Impact (habitat-unit-years) = Σ_reach ( Area × Quality × Severity × Duration )
```

- **Area** — m² of impacted habitat (GIS-derived or tabular).
- **Quality** — dimensionless 0–1 habitat-suitability score from one of three methods (§4):
  BC FHAP, categorical tiers, or composite HSI. Quality is the habitat *value* weight and is an
  **absolute, cross-type** value: it carries *both* the intrinsic value of the habitat type and the
  reach's condition, so that 100 m² of prime rearing side-channel and 100 m² of marginal bedrock
  cascade in equal condition do **not** score alike (see §4 and D1 in §10). A reach at the best
  attainable lotic condition and type scores 1.0; lower value — from either a less productive type
  *or* degraded condition — scores proportionally less.
- **Severity** — dimensionless multiplier in (0, 1] capturing the degree of harm:
  Destruction = 1.0; Alteration and Disruption assigned per the documented rubric (§5),
  informed by Pathways of Effects [A3].
- **Duration** — years over which the impact persists.

The product **Area × Quality** is a *habitat unit* (HU) — the currency of the U.S. Fish &
Wildlife Service Habitat Evaluation Procedures (HEP) [B7], where HU = habitat suitability ×
area. Holding that habitat unit over time (× `Duration`) gives a **habitat-unit-year
(HU·yr)**, and the loss is the share of value the impact removes (× `Severity`). This is the
same accounting basis as NOAA's Habitat Equivalency Analysis (HEA), whose currency —
discounted service-acre-years (DSAYs) — is area × a 0–1 service level × time [B8]. The tool
adopts this established habitat-services accounting rather than an absolute production
estimate, because it is the framework DFO-side reviewers and offset practitioners already
recognize and it yields clean, comparable loss-to-gain offset ratios.

Mapped to HEP, `Quality` is the baseline habitat suitability index and `Quality × Severity`
is the with-vs-without-project change in suitability: a reach of baseline suitability 0.8
that is destroyed (Severity 1.0) loses 0.8 of value per unit area, exactly the HEP
"HU lost = area × (HSI_baseline − HSI_impacted)" quantity.

The concept the metric operationalizes is DFO's long-standing **productive capacity** of
fish habitat, reviewed in Minns et al. (2011) [B3]. Habitat suitability (Quality) is used as
the defensible surrogate for that capacity, consistent with the habitat-based estimators
that review endorses.

### 2.1 Units and the metric name (resolved)

The metric's output unit is the **habitat-unit-year (HU·yr)** — habitat units (area ×
quality) integrated over the duration of the impact, representing habitat value *foregone*
(HADD) or *gained* (offset). The dimensional analysis is explicit:

```
m²  ×  (dimensionless)  ×  (dimensionless)  ×  yr   =   m²·yr   (a habitat-unit-year)
 Area      Quality           Severity          Duration
```

Two earlier working labels are retired. **"Productivity-years"** was dimensionally
inconsistent — multiplying a per-year production *rate* by a duration in years cancels the
time dimension. An interim **"production-equivalent (grams)"** framing, which multiplied an
absolute productivity rate (g·m⁻²·yr⁻¹), was also set aside: it required a defensible
standing-biomass density for every reach and produced a number with no recognized regulatory
precedent. The tool instead adopts the HEP/HEA **habitat-unit-year**, where habitat *value*
is carried entirely by the dimensionless `Quality` score and no absolute production rate
appears in the equation.

Reporting variants follow the established frameworks:

- The cumulative figure is reported as **habitat-unit-years (HU·yr)**.
- Dividing by the analysis window gives **average annual habitat units (AAHUs)** — the HEP
  convention [B7].
- Applying a discount rate to future service gives **discounted service-area-years (DSAYs)**
  — the HEA convention [B8] — used where offset gains accrue years after the loss (§7).

The Summary sheet labels totals "habitat-unit-years (HU·yr), library version v_x.y." This
fixes the role of each term: `Quality` carries habitat value (0–1); `Severity` is the
dimensionless fraction of value removed (0–1); `Duration` supplies the integration window in
years; `Area` supplies the spatial extent. The M3 engine, the Excel workbook, and the worked
example all encode the metric exactly as above, so the worked example computes the official
metric — not a parallel approximation.

## 3. Habitat value (Quality) and the productive-capacity basis

The standardization anchor is the locked, versioned library of **quality-scoring lookups,
severity tiers, and duration defaults** (§8): two projects analyzed under the same library
version map identical field conditions to identical `Quality`, `Severity`, and `Duration`
values by construction. There is no absolute productivity coefficient in the metric (see
§2.1); the library's ecological content lives in how habitat condition maps to the 0–1
`Quality` score.

**Basis for Quality as a value surrogate.** Using habitat suitability as the weight on area
rests on the productive-capacity concept central to Canadian fish-habitat policy and on the
HEP precedent that habitat suitability indices are a defensible proxy for habitat value
[B3, B7]. DFO's own productivity-assessment framework [B6] and indicator evaluation [B5]
support habitat- and population-level surrogates where direct production measurement is
infeasible.

**Productivity literature (background).** The production-to-biomass (P/B) work of Randall &
Minns (2000) [B1] and Randall (2002) [B2] — the Habitat Productivity Index HPI = Σ(B × P/B) —
informed an earlier absolute-production framing of the metric. Under the habitat-unit-year
metric these remain useful *background* for interpreting the relative ecological value of
different habitat types when calibrating the `Quality` lookups, but they are **not** a
multiplied term in the equation and do not set the output unit.

**Selection criteria (draft) for quality lookups.**

- Prefer suitability scales traceable to peer-reviewed, agency (USFWS HEP / BC RISC), or DFO
  CSAS sources with explicit methods.
- Scope v1.0 to a Pacific-freshwater lotic / salmonid default set (per PLAN.md out-of-scope
  list); defer broader regional sets to v1.1.
- Each lookup row carries a citation and, where the source supports it, a documented range
  rather than a bare point value.

**Uncertainty.** The engine propagates range-based uncertainty (M3 deliverable) and the M5
sensitivity sweep varies the quality lookups and severity tiers to report the resulting
spread in HU·yr.

The concrete quality-lookup and severity-tier tables are tracker tasks t08/t09 and are built
in M2 from the sources above.

---

## 4. Quality scoring methods

`Quality` is a dimensionless value in [0, 1] expressing habitat suitability — the value
weight applied to area to form a habitat unit (HU = Area × Quality; §2). It is an **absolute,
cross-type** scale (D1, §10): a score of 1.0 is the best attainable lotic habitat value, and every
method must place a marginal habitat type below a prime one even when both are in good condition.
Habitat-type value is therefore carried *inside* `Quality` (as a documented type base-value ×
condition), not as a separate productivity term — the tool keeps the four-term HEP form (HU = Area ×
Quality) rather than adding a fifth `P_rel` factor. The tool supports three interchangeable methods
so that the user can match the method to the data available for a given project. **The method is
chosen per project, recorded on every output, and held constant across all reaches within a
project** — mixing methods within one assessment is not permitted, because it would break the
internal comparability the tool exists to provide. A fourth, remotely-sensed input method
(§4.5) feeds the same categorical machinery and is described below; it is a post-v1.0
addition, not part of the v1.0 supported set.

### 4.1 BC FHAP (Fish Habitat Assessment Procedure)

For projects with field habitat surveys, the BC Resources Inventory Committee FHAP scoring
grid rates habitat attributes (cover, substrate, pool/riffle structure, bank stability,
etc.) and returns a categorical **composite habitat rating**. FHAP is purely categorical —
Good / Fair / Poor, with no published 0–1 numbers (see `docs/coefficient-sourcing-proposal.md`).
The tool maps that composite rating onto the same `[0, 1]` **condition** scale the categorical
method uses and combines it with the habitat-type base value (D1): `Quality = base_value ×
fhap_condition`. This is implemented as `hq_quality_fhap(rating, habitat_type)` and shipped in
the versioned library as `hq_fhap_tiers` (**library v1.1**, tracker t21):

| FHAP rating | Condition | SQT band (S10) | Grade |
| --- | --- | --- | --- |
| Good | 1.00 | functioning (0.70–1.00) | sourced (HEP optimum; FHAP top class) |
| Fair | 0.50 | at-risk (0.30–0.70) | calibrated (band centre) |
| Poor | 0.15 | not-functioning (0.00–0.30) | calibrated (band centre; FHAP floor) |

Highest rating → 1.0; lowest → the floor (0.15). `Good = 1.00` is sourced (the HEP optimum, the
same anchor as the categorical `High`); `Fair` and `Poor` are calibrated as the **centres of the
Stream Quantification Tool condition bands** [S10], so the exact values are unpublished and
M5-bracketed (carry the calibration caveat on any DFO-facing output; §9). FHAP has no class below
Poor — a reach worse than not-functioning is scored with the categorical method's `Negligible`
tier (§4.2). Because both methods resolve `Quality = base × condition` on one `[0, 1]` scale, a
`Good` FHAP reach and a `High` categorical reach of the same type agree at the reference ceiling,
keeping the two methods directly comparable (the method is recorded per project; §4.4).

### 4.2 Categorical tiers

For projects with only a professional judgement of habitat condition, the user assigns one
of four **condition** tiers, each mapped to a fixed multiplier:

| Tier | Condition multiplier |
| --- | --- |
| High | 1.00 |
| Moderate | 0.65 |
| Low | 0.35 |
| Negligible | 0.10 |

Because `Quality` is an absolute cross-type value (§4, D1), the tier is a **condition** multiplier
that combines with the reach's **habitat-type base value** to give `Quality = type_base × condition`
— so a High-condition marginal type still scores below a High-condition prime type. The full
crosswalk (condition criteria, the type base-value table, and the aggregation rule) is seeded in
`docs/quality-categorical-tiers.md`. The tier→value mapping and the type base-values are part of the
versioned library (§8). **The 1.00 / 0.65 / 0.35 / 0.10 condition anchors are locked in the v1.0
library (D3, §10): High = 1.00 is sourced (HEP optimum) and the lower tiers are calibrated on the HEP
0–1 scale mapped to the FHAP Poor/Fair/Good tiers (MAJ-2 resolved; see
`docs/coefficient-sourcing-proposal.md`)** — the tighter 1.0 / 0.50 / 0.20 / 0.05 alternative is a
documented M5 sensitivity variant. The calibrated tiers are not published values, so any result that
depends on them should carry that caveat in a DFO-facing submission (see §9).

### 4.3 Composite HSI (Habitat Suitability Index)

For projects with species-specific habitat data, the user supplies suitability-index curves
for each governing variable; the geometric mean of the per-variable SIs gives the composite
HSI in [0, 1], used directly as `Quality`. This is the most data-intensive method and the
most defensible where the inputs exist, and it is the most direct expression of the HEP
habitat-unit basis (§2).

Implemented (**v1.1**, tracker t23) as `hq_si_curve()` + `hq_quality_hsi()`: `hq_si_curve(value,
x, si)` reads a published SI curve at a measured variable value by linear interpolation of its
breakpoints (clamped to the end SI outside the range, the standard tail behaviour), and
`hq_quality_hsi()` takes the resulting per-variable SIs and returns the (optionally weighted)
**geometric mean** — so a single limiting factor (`SI = 0`) zeroes the composite, per HEP. Under
D1 the HSI captures habitat-type value directly, so — unlike the categorical (§4.2) and FHAP
(§4.1) methods — there is **no** separate `type_base` multiply; the composite HSI **is** `Quality`.
The tool deliberately ships **no species curves** (they are not extractable without fabrication);
the project supplies its own published BC/Pacific curves as breakpoints, keeping the method honest.
With this, all three §4 quality methods are built.

### 4.4 Recording the method

Every workbook and every engine output records which method produced each `Quality` value.
The method is selected **per project** with `hq_resolve_quality(reaches, method)` (tracker t47),
which dispatches to the matching engine — `categorical` (§4.2), `fhap` (§4.1), `hsi` (§4.3), or
`remote_sensing` (§4.5) — from that method's input columns, resolves the `quality` column, and
stamps a `quality_method` attribute. `hq_write_workbook()` then records that method on the Meta
sheet and writes a read-only **Quality Scoring** sheet documenting how each reach's `quality` was
derived. The M5 sensitivity report runs identical inputs through the methods to quantify the spread
attributable to method choice. The remote-sensing path (§4.5) additionally stamps the
`classifier_version` onto the reaches (`hq_reaches_from_rs()`), so the model of record travels with
the result.

### 4.5 Remote-sensing classification (M8 — integration path built; post-v1.0)

A fourth quality-input method derives each reach's `habitat_type` and condition `tier` (or a
continuous 0–1 condition) from remote-sensing data (satellite / UAV optical + LiDAR) with a
machine-learning classifier, in place of — or alongside — a field survey. It feeds the **same
categorical machinery as §4.2** (`Quality = type_base × condition`), so it introduces no new engine
term.

As of M8 Phase 5 the *integration path* is built and tested (`R/rs_classify.R`). A classified `sf`
layer is admitted through `hq_rs_validate_layer()` — which enforces the same defensibility bar as the
coefficient library (a projected/metric CRS, class labels drawn from the locked v1.0 vocabulary, and a
`classifier_version` stamp) — after which `hq_reaches_from_rs()` runs the existing GIS path
(`hq_reaches_from_sf()` → `calc_hadd()`), recording the method and classifier version (§4.4). Accuracy
is reported with `hq_rs_accuracy()`: confusion matrix, producer/user accuracy, Pontius & Millones
(2011) disagreement in place of kappa, and Olofsson et al. (2014) area-adjusted area with confidence
intervals. The classifier itself (a two-stage OBIA + Random Forest) is trained out-of-package in
`data-raw/build_habitat_classifier.R` and version-stamped in
`inst/extdata/hq_classifier_manifest.csv`, exactly as the coefficient library is built and locked.

**Classification uncertainty → HU·yr interval.** The classifier's Stage-2 condition-tier
probabilities are turned into a `quality` / `quality_low` / `quality_high` range by
`hq_rs_quality_bounds()` (the point uses the most-probable tier; the range spans every plausible
tier), which feeds the M3 range machinery `hq_calc_interval()` (§9, t36) — so an uncertain
classification becomes an HU·yr interval and a `no_net_loss_robust` verdict rather than a single
point. **Outputs** are v1.0-aligned: a base-R habitat-map figure
(`Rscript docs/figures/make_habitat_map.R`) and a DFO-ready workbook whose Meta sheet records the
`quality_method` + `classifier_version` (via `hq_write_workbook(provenance = …)`) and whose
`Uncertainty` sheet carries the interval ledger (`interval = …`).

**Scope and status.** The classifier shipped to date is a **synthetic prototype**
(`0.1.0-prototype-synthetic`, n = 24 surrogate surveys) that exercises the pipeline end to end; it is
**not a fielded model**, and remote sensing remains **out of scope for v1.0** — the three field methods
above are the supported set. Its classes inherit the library's provenance grading (`sourced` /
`calibrated` / `provisional`) and carry the calibration caveat on any DFO-facing output (§9). Full
specification and roadmap: `docs/remote-sensing-habitat-classification-plan.md`; tracker milestone M8
(t73–t79).

## 5. Severity multipliers

`Severity` is a dimensionless multiplier in (0, 1] that expresses how much of a reach's
habitat value the impact removes. It maps directly onto the three statutory categories of
HADD, with the category determined from the Pathways of Effects activity → stressor →
effect logic [A3].

| Category | Severity | Basis |
| --- | --- | --- |
| **Destruction** | 1.00 | Habitat value eliminated for the duration (e.g. infilling, permanent dewatering, channelization to bare substrate). |
| **Alteration** | 0.25 / 0.50 / 0.75 | Partial, persistent reduction in habitat value. Tier set by the fraction of governing habitat functions impaired (see §5.1). |
| **Disruption** | context-specific | Temporary interference with habitat function (e.g. construction-window turbidity, noise, barrier to passage) without altering the physical habitat. Severity assigned with the duration in §6; rationale documented per project. |

**Severity is assigned by magnitude, not by the category label.** `Severity` is the *fraction of
function lost* and `Duration` (§6) is *how long it is lost* — two independent terms. The
Alteration/Disruption label must therefore carry **no independent numerical weight**: it guides the
plausible severity *range* and the recovery treatment (§6), but it does not set the number. This
matters at the boundary — an impact such as a multi-year water extraction can be labelled either
"long disruption" or "temporary alteration," and if the label were allowed to move both severity and
duration the same physical impact could swing an order of magnitude (see `docs/methods-edge-cases.md`
Case 2). The assessor sets severity from the fraction of function lost (justified against the PoE
crosswalk, `docs/severity-mapping.md`) and duration from the impact's actual persistence — so the
result is invariant to which category name is chosen.

### 5.1 Alteration tiers

Alteration severity is assigned by counting how many of the reach's governing habitat
functions (spawning, rearing, feeding, cover/refuge, migration) the impact materially
impairs:

| Functions impaired | Severity | Label |
| --- | --- | --- |
| Most functions; value largely lost but reach not destroyed | 0.75 | Severe alteration |
| About half of functions impaired | 0.50 | Moderate alteration |
| A minor subset impaired | 0.25 | Minor alteration |

The assessor records which functions were judged impaired and why, guided by the Pathways-of-Effects
→ severity crosswalk seeded in `docs/severity-mapping.md`, which pins common activities to a category
and severity by table lookup rather than free judgement. **The 0.75 / 0.50 / 0.25 anchors are locked
in the v1.0 library (D2, §10): destruction = 1.0 and moderate = 0.50 are sourced (HEA service loss /
SQT at-risk centre) and severe 0.75 / minor 0.25 are calibrated representative points within the SQT
bands (MAJ-2 resolved; see `docs/coefficient-sourcing-proposal.md`)** — the 0.80 / 0.50 / 0.20
alternative is a documented M5 sensitivity variant.

### 5.2 Disruption

Disruption does not alter the physical habitat, so its harm is dominated by *how long* the
disruption lasts relative to the affected life-history window. The assessor assigns a
severity reflecting the fraction of habitat value foregone during the disruption and pairs
it with a short `Duration` (§6). Because disruption is inherently context-specific, v1.0
provides guidance rather than a fixed table, and every disruption entry carries a free-text
rationale that travels to the workbook.

## 6. Duration accounting

`Duration` supplies the integration window (years) over which foregone habitat value
accrues.

- **Design-life-bounded impacts** are assigned the project's design life (e.g. a crossing or
  intake that occupies habitat for a defined operating period). `Duration = design life`.
- **In-perpetuity impacts** — destruction and non-recovering alteration, where the loss does not
  end with any structure — use a **version-stamped 100-year analysis horizon** as the v1.0 default
  (D4, §10), decoupled from any structure design life and overridable per project where DFO
  specifies a horizon. The 100-year default and its rationale are recorded in the versioned library;
  it is finite by construction so the undiscounted (0 %) figure remains bounded (see discounting,
  below).
- **Temporary impacts** use the elapsed years of the impact (e.g. a two-season construction
  disruption → the fraction of a year the function is actually foregone).
- **Recovery trajectories.** Where a reach recovers gradually after the impact ends, the
  effective duration is the area under the recovery curve (full impact until recovery
  begins, then a declining fraction to baseline), not the calendar time to full recovery.
  v1.0 supports a simple linear-recovery option; non-linear trajectories are deferred to
  v1.1. The same recovery logic applies, with opposite sign, to the maturation of offset
  works (§7). The scalar `Severity × Duration` is a convenience for constant-severity impacts;
  the general, load-bearing form is the **annual-step service sum** `ServiceLossYears =
  Σ_t severity(t)` (the discrete evaluation, at annual time steps, of the area under the recovery
  curve). **Partial recovery** — where a reach recovers to a residual impairment and no further — is
  a recovering component *plus* a permanent residual carried to the in-perpetuity horizon; the two
  compose in one impact (worked in `docs/methods-edge-cases.md` Case 3). Under the 3 % companion
  (below) each year's service loss is discounted, `Σ_t severity(t)(1 + r)^{−t}`, so near-term
  impairment weighs more.
- **Discounting.** Every result is reported two ways (D5, §10): a **0 % headline** figure in HU·yr
  (undiscounted) and an always-on **3 % discounted companion** in DSAYs, following the HEA / U.S.
  NRDA convention. Discounting is **discrete annual (end-of-year)** — service is evaluated at annual
  time steps and summed as `Σ_t service(t)(1 + r)^{−t}` — following HEA / NRDA practice; the tool uses
  one such convention throughout so results are reproducible. **Both figures use the same 100-year
  analysis horizon** (not perpetuity for the discounted one), so the only thing that differs between
  them is the rate — and loss and gain use that one shared horizon and rate, so the net balance never
  mixes bases (§7, and Case 5 of `docs/methods-edge-cases.md`). At 3 % the 100-year horizon already captures ~95 % of the perpetuity
  value, so the truncation costs almost nothing while keeping the two figures comparable. **Caveat:**
  for in-perpetuity impacts the 0 % headline is *horizon-fragile* — it scales linearly with the
  horizon (a 200-year horizon doubles it), whereas the 3 % figure is stable beyond ~100 years; the
  0 % figure must always be read with its horizon stated. The discounted figure also prevents delayed
  or uncertain offset gains from being over-credited against immediate losses (§7). The discount rate
  is a versioned library default (3 %), overridable per project where DFO specifies a rate.

`Area × Quality` forms a habitat unit (§2); `Duration` integrates it over time, so the
product is a cumulative **habitat-unit-year (HU·yr)**, as the §2.1 dimensional analysis
shows. `Severity` scales the share of that habitat value the impact removes.

## 7. Offset lift

Offset works are computed with the **same equation** as HADD, applied with positive sign:
`Area × Quality × Severity × Duration`. The two value-bearing terms are re-interpreted for a gain,
so the same four columns describe an uplift rather than a loss:

- **`Quality` carries the *uplift*** — the gain in habitat suitability the work delivers,
  `ΔQuality = Quality_post − Quality_baseline`. A reconnected side-channel moving from a baseline
  HSI of 0.2 to a target of 0.7 enters `Quality = 0.5`.
- **`Severity` becomes the *realization factor*** in (0, 1] — the degree to which the work is
  expected to achieve its target function: `1.0` = the work fully delivers the design uplift, and a
  value `< 1` discounts partial or uncertain delivery (e.g. `0.8` for a technique judged ~80 % likely
  to reach its target). This mirrors the loss-side role of `Severity` (the fraction of value
  *removed*) with the sign reversed (the fraction of design value *realized*).
- **`Duration`** is the years the uplift persists, net of any maturation lag — the time before the
  work reaches its target function — handled with the §6 recovery logic in reverse.

*Worked example (see `docs/examples/`):* a 1,400 m² side-channel reconnection with a 0.5 uplift,
full realization (`Severity = 1.0`), persisting 45 years (a 50-year window less a 5-year maturation
lag) yields `1400 × 0.5 × 1.0 × 45 = 31,500` HU·yr. Had delivery been only ~80 % certain
(`Severity = 0.8`), the credited gain would fall to `25,200` HU·yr.

So the same equation runs both sides with the column roles reversed: on the **loss** side `Quality`
= baseline suitability and `Severity` = fraction of value *removed*; on the **gain** side `Quality`
= value *uplift* and `Severity` = *realization* factor. Every workbook and engine output labels
which interpretation applies to each column so the two sides are never conflated. This is the
convention encoded in the worked-example workbook and the M3 engine.

The **net balance** is

```
Net = Σ gains − Σ losses        (habitat-unit-years)
```

A net result ≥ 0 indicates no-net-loss / net-gain in the tool's metric. Per the Offsetting
Policy [A4], offsetting is only credited after avoidance and mitigation have been applied;
the tool records (but does not itself enforce) that the avoid → mitigate → offset hierarchy
was followed, and supports the offset-ratio expectations by reporting gain and loss
separately as well as netted. Because offset gains typically accrue years after the loss,
the tool applies the §6 discounting convention (D5) — a 0 % headline plus an always-on 3 %
(HEA / NRDA) discounted companion reported as DSAYs (§2.1) — so that delayed or uncertain gains are
not over-credited relative to immediate losses; the 3 % rate is recorded in the versioned library. Further equivalency caveats — e.g.
like-for-like habitat type — are documented as limitations (§9) and surfaced in the M5
defensibility report.

## 8. Versioning

Standardization depends on a single, locked source of lookups and conventions:

- The library (`/data/*.rda`, `/inst/extdata/*.csv`) carries a **version field** in every
  shipped object: the §4 quality lookups, the §5 severity tiers, the §6 duration defaults,
  and the §7 discount convention.
- Every workbook records the **version of record** on its `Meta` sheet, written by
  `hq_write_workbook()`. Past project workbooks stay pinned to it so historical results never
  silently shift when the library is updated. The recorded fields are:

  | Field | Records |
  | --- | --- |
  | `tool` / `tool_version` | The package that produced the file |
  | `coefficient_library_version` | The locked library of record (currently `1.1.0-calibrated`) |
  | `quality_method` | The §4 method of record — comparison is valid only within a method (§4.4) |
  | `horizon_years` | The D4 horizon in force (100 yr) |
  | `headline_rate` / `discount_rate` | The D5 dual-basis convention (0 % headline, 3 % companion) |
  | `provenance` | The grading of the library used — counted from the shipped objects, not asserted |

  `hq_verify_workbook()` re-checks these against the running library, so version drift between a
  stored submission and the current library is detected rather than assumed away.

- **The tool version is part of the version of record, not bookkeeping.** Engine changes can move
  published figures. Changing the service integral to accumulate within annual buckets moved the
  worked partial-recovery case (`docs/methods-edge-cases.md` Case 3) from 8,280 to 8,400 HU·yr —
  13.8 to 14.0 severity-years — and its 3 % companion from 3,766 to 3,856 DSAY. Any figure quoted
  from a pre-0.0.0.9001 workbook is stale for that reason. Re-running a
  past project on a newer tool or library is a **new assessment** whose delta must be explained, not
  an update to the old one.
- Lookup and convention changes are made only through `data-raw/` build scripts; the `/data`
  objects are rebuilt and the **package version bumps** in lockstep (workbook template and
  library versioned together).
- The changelog (`CHANGELOG.md`) records what changed between library versions and why, so a
  reviewer can trace any difference between two projects to a specific version delta.

## 9. Limitations

- **Calibrated multipliers at v1.0.** The condition-tier quality values (§4.2) and the
  alteration-severity tiers (§5.1) are locked in the v1.0 library on a **calibrated** basis: their
  0–1 scales, endpoints and orderings are traceable to published sources (HEP, HEA, the Stream
  Functions / SQT framework, Bisson, Nickelson), but the specific intermediate values are calibrations
  on those, not published numbers (see `docs/coefficient-sourcing-proposal.md`). The M5 sensitivity
  sweeps quantify the resulting spread; any figure that depends on them should carry the calibration
  caveat in a DFO-facing submission. The documented coefficient ranges can now be propagated *per
  project* into an HU·yr / net-balance **interval** (`hq_calc_interval()`, M3/t36): the severity
  crosswalk's `[low, high]` band and the D3 quality anchors' base-vs-variant span are carried to the
  result as a coefficient-uncertainty envelope, and `no_net_loss_robust` reports whether no-net-loss
  survives the whole range. `groundwater_channel` and `spawning_gravels` are flagged provisional (no
  value basis yet).
- **Synthetic-only validation at v1.0.** The tool is validated against synthetic test cases
  (M5) and one internal pilot (M6), not a broad field-validation program. Results are
  internally consistent and defensible in their assumptions, but habitat-unit-year estimates
  inherit the uncertainty of the quality scoring and the HU·yr conventions (the
  suitability-to-value mapping, the severity tiers, and the duration / recovery / discount
  choices).
- **Freshwater lotic scope.** Streams and rivers only. Lentic, wetland, estuarine, and
  marine habitats are out of scope for v1.0.
- **Pacific-freshwater default quality lookups.** The v1.0 library is a salmonid-oriented
  Pacific-freshwater default set; other regional sets are deferred to v1.1. Applying v1.0
  outside that envelope requires documented professional judgement.
- **Quality-method dependence.** The three §4 methods can return different `Quality` values
  for the same reach; the method is recorded per project and the M5 report quantifies the
  resulting spread, but cross-project comparisons are strictly valid only within a method.
- **Remote-sensing classification (§4.5) is a post-v1.0 prototype.** The M8 integration path is
  built and tested, but the classifier shipped to date is trained on synthetic data
  (`0.1.0-prototype-synthetic`); it must be refit and its accuracy assessed on field-verified labels
  before any operational use. Classification error is an *additional* uncertainty source on top of the
  coefficient uncertainty above; it plugs into the now-built M3 range machinery (`hq_calc_interval()`,
  tracker t36) — a condition-tier confidence interval becoming a `quality_low`/`quality_high` range
  becoming an HU·yr range — rather than a bolt-on. Note that the M5 finding stands: coefficient
  uncertainty already
  dominates the result swing (~80%), so classification precision has bounded leverage on the final
  number.
- **Habitat-services framing.** The metric measures habitat *value* (area × suitability ×
  time), not site-measured fish production. This is the HEP/HEA convention and is the
  intended basis, but absolute biological production is not estimated; where a production
  figure is needed, the background P/B literature (§3) would have to be reintroduced as a
  separate calculation.

## 10. Review status and open sign-off decisions (t17)

The internal review of this document (tracker **t17**) is **complete**. The 2026-06 Code & Methods
Audit (`docs/hadd-quantify-audit-2026-06.md`) reviewed the doc and its remediation landed in PR #6;
audit findings MAJ-1 (offset parametrisation, §7), MAJ-3 (stale productivity framing), and MAJ-4
(citation status) are addressed, and MAJ-2 (uncited multipliers) is **resolved** — the v1.0 library is
locked (`1.0.0-calibrated`, t26) with each value graded sourced / calibrated / provisional (see
`docs/coefficient-sourcing-proposal.md`) and the M5 sweeps recording the spread. The five
methodological decisions below were reconciled against the alternative worked out on the closed
PR #5 branch and are **resolved as follows**; each is applied in the sections cited.

| # | Decision | Resolution | Rationale |
|---|---|---|---|
| **D1** | Metric structure | **4-term** `Area × Quality × Severity × Duration`; **`Quality` redefined as an absolute cross-type value** carrying habitat-type value × condition (§2, §4). No separate `P_rel` term. | Keeps the recognized HEP form (HU = Area × HSI) and avoids reopening the audit-flagged productivity framing, while closing the gap where a within-type categorical score would value all habitat types alike. PR #5's `P_rel` is retained *conceptually inside* `Quality`, not as a fifth factor. |
| **D2** | Alteration severity anchors | **0.75 / 0.50 / 0.25** locked as v1.0 (§5.1); destruction = 1.0 and moderate = 0.50 sourced, severe / minor calibrated. | State of record; ecologically defensible even spacing. The 0.80 / 0.50 / 0.20 set is a documented M5 sensitivity variant, not discarded. |
| **D3** | Categorical quality tiers | **1.00 / 0.65 / 0.35 / 0.10** locked as v1.0 (§4.2); High = 1.0 sourced (HEP), lower tiers calibrated. | State of record. The tighter 1.0 / 0.50 / 0.20 / 0.05 set is a documented M5 sensitivity variant. |
| **D4** | Permanent-impact duration | **Adopt a version-stamped 100-year in-perpetuity horizon** for non-recovering loss; keep design life for design-life-bounded loss (§6). | `main`'s prior "DFO default where undefined" left in-perpetuity loss uncomputable. A concrete, finite, overridable horizon makes it defensible and keeps the 0 % figure bounded. |
| **D5** | Discounting | **Adopt 0 % headline + always-on 3 % (HEA/NRDA) discounted companion** (§6, §7). | `main` set no rate. Dual reporting is HEA-standard, keeps the loss legible without a rate assumption, and prevents over-crediting delayed offset gains. |

With D1–D5 resolved and applied, this document is signed off as **review-complete (v0.1)** and t17 is
closed. MAJ-2 is now **resolved**: the v1.0 library is locked (`1.0.0-calibrated`, t26) with each value
graded sourced / calibrated / provisional (t18/t19; `docs/coefficient-sourcing-proposal.md`) and the M5
sensitivity spread recorded (t61–t63), including the D2/D3 alternative anchor sets.
