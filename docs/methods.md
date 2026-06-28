# Methods Document — HADD Quantification Tool

**Status:** Draft v0.3 (M1, Weeks 1–3). All sections (1–9) drafted from the M1 literature
review (`docs/literature-review.md`); severity tiers (§5), recovery/discount conventions
(§6), and quality anchors (§4) carry **draft values for internal review** (tracker t10–t15,
t17). The §2 metric units question is resolved (HEA-style productivity-weighted area-years,
m²·yr). §4 fixes the `Quality` definition independent of scoring method and demotes BC FHAP
from a load-bearing default to a caveated optional crosswalk. §9 records scope limits and the
validation/defensibility plan.

**v0.2 — internal-review pass (tracker t17).** This revision incorporates the M1 internal
review: §5 states severity as a fraction of the reach's *current* (Quality-adjusted) capacity
and records the intent behind the re-anchored Alteration tiers; §6 separates in-perpetuity loss
(destruction, non-recovering alteration) from design-life-bounded impacts and makes the
undiscounted-vs-discounted treatment explicit; §7 reconciles why `Severity` appears on the loss
side but not the gain side; §2–§3 note that `P_rel` ratios are invariant to the
normalization-reference choice and relabel the production readout as reference-equivalent. These were
flagged for author confirmation and are now **resolved (v0.3, t17 sign-off):** the permanent-loss
horizon uses a **100-year default analysis horizon** (overridable, version-stamped, §6);
discounting keeps a **0 % headline with a 3 % discounted companion** (§6); the Alteration severity
anchors are set to **0.80 / 0.50 / 0.20** (§5); and `P_rel` is derived as a **relative
habitat-suitability/capacity surrogate** (§3), not from absolute biomass density.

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
  designated reference habitat fixed at 1.0. P_rel is a **relative habitat-suitability/capacity
  weight between types** (each type's capacity at reference condition, normalized to the reference;
  see §3), so the science enters as *ratios between habitat types* rather than as absolute predictions.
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
Because the m²·yr already carries the relative weighting, this figure is in
**reference-equivalent grams** (production expressed as its equivalent in the reference
habitat), not a calibrated count of fish biomass at the impacted reach — it must be labelled
as such wherever it is reported. It is a clearly-labelled derived figure, not the comparable
currency: the absolute P/B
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
tool's freshwater lotic / salmonid scope. These absolute P/B values do **not** set `P_rel`
directly. Per the v0.3 decision (see `docs/coefficient-candidates.md`), `P_rel` is derived as a
**relative habitat-suitability/capacity weight between habitat types** — each type's intrinsic
capacity at reference condition, normalized to the reference type — because the metric needs only
*relative* between-type weights and the absolute biomass densities required to compute productivity
from P/B directly are not available for Pacific lotic habitats. The P/B literature [B1, B2] is
retained for the productivity framing and to back the optional production readout (§2); the library
stores the suitability-based weight, the supporting P/B values, and their citations.

**Selection criteria (draft).**

- Prefer values traceable to peer-reviewed or DFO CSAS sources with explicit methods.
- Scope v1.0 to a Pacific-freshwater lotic / salmonid default set (per PLAN.md out-of-scope
  list); defer broader regional sets to v1.1.
- Designate one Pacific-freshwater salmonid habitat type as the **normalization reference**
  (P_rel = 1.0); all other weights are expressed relative to it (see §8 for how the reference
  is version-stamped). The *ratios* between habitat types — and therefore every comparative
  result and net balance — are invariant to which type is fixed at 1.0; the reference choice
  sets only the interpretation of the weights and the scale of the optional production readout
  (§2), not the comparability of outputs. The specific reference habitat is selected and
  version-stamped in M2 from the candidate list.
- Each coefficient row carries a citation and, where the source supports it, an uncertainty
  range rather than a bare point value (cf. the variability discussed in [B3]).

**Uncertainty.** Because P/B estimates carry real uncertainty, the engine propagates
range-based uncertainty (M3 deliverable) and the M5 sensitivity sweep varies coefficients
±20 % to report the resulting spread in outputs.

The concrete candidate coefficient list and provenance table are tracker tasks t08/t09 and
will be built in M2 from the sources above.

## 4. Quality scoring methods

The `Quality` term (§2) has a single, method-independent definition: **the condition of a
reach relative to the attainable potential of its habitat type, expressed on 0–1**, and
interpreted as the expected fraction of reference-condition productivity the reach retains.
A reference-condition reach of its type scores 1.0; a fully degraded reach approaches 0.
This is the quantity the metric needs, and it is deliberately distinct from `P_rel`, which
carries the *between-type* productivity differences (§2).

**Methods are crosswalks, not definitions.** The tool supports three scoring methods, but
none of them *is* the `Quality` definition — each is a documented, version-stamped
**crosswalk** that maps its native outputs onto the single 0–1 condition scale above. The
crosswalk tables live in the coefficient library and are versioned with it (§8), so the
mapping a project used is auditable and reproducible. This keeps the definition of `Quality`
fixed while letting projects use whatever field data they already hold.

### 4.1 Supported methods

- **Categorical tiers (proposed v1.0 default).** Habitat is classed high / moderate / low /
  negligible against documented criteria, each tier mapping to a fixed anchor point on the
  0–1 scale (anchors 1.0 / 0.50 / 0.20 / 0.05; see `docs/quality-categorical-tiers.md`). Most transparent and least
  data-hungry; the explicit anchor points *are* the entire crosswalk, so nothing is hidden.
- **Composite HSI.** A Habitat Suitability Index built from suitability curves for key
  variables (e.g. depth, velocity, substrate, cover, temperature) combined into a 0–1
  composite (geometric mean, per standard USFWS Habitat Evaluation Procedures practice).
  The composite already lives on [0,1], so the crosswalk is near-identity and its
  defensibility rests on the published suitability curves cited in the library. Most
  data-intensive; appropriate where species-specific curves exist for the reach.
- **BC FHAP (optional; not load-bearing).** The British Columbia Fish Habitat Assessment
  Procedure yields diagnostic channel- and habitat-unit metrics. It is offered as a
  convenience crosswalk for projects that already hold FHAP field data, mapping FHAP habitat
  ratings onto the 0–1 condition scale. It is **not** the default and carries explicit
  caveats (§4.3); the tool does not depend on it.

### 4.2 Method recording and cross-method comparability

Supporting more than one scoring method is a comparability risk: two analysts could score
the same reach differently. The tool manages this rather than ignoring it:

- Every project records, in the workbook Summary sheet, **which method it used and the
  crosswalk version**, so the choice travels with the submission and is auditable.
- The tool produces a **method-spread report**: each reach is re-scored under every
  available method and the resulting range of `Quality` (and of the final productivity-years)
  is reported. A small spread is evidence the result is robust to the choice; a large spread
  flags reaches where the choice matters and warrants justification.

This makes method choice a transparent, quantified sensitivity rather than a hidden degree of
freedom — the same logic the M5 sensitivity sweep applies to coefficients (§3).

### 4.3 Defensibility note on BC FHAP

FHAP is supported but deliberately demoted, for reasons that should be stated plainly in any
submission that uses it:

- **Purpose mismatch.** FHAP was designed to *diagnose* habitat condition and prioritize
  *restoration*, not to produce a normalized quality coefficient for regulatory impact
  accounting. Re-purposing it requires a crosswalk the procedure itself does not define.
- **Jurisdictional scope.** It is a *provincial* (BC) procedure used to support a *federal*
  authorization; the choice should be justified, not assumed.
- **Bespoke crosswalk.** The mapping from FHAP outputs to the 0–1 scale has no published
  authority and is constructed for this tool; it must therefore be versioned, cited as
  tool-internal, and reviewed.
- **Double counting.** FHAP captures habitat condition, which can overlap with the
  productivity signal in `P_rel`. The §2 orthogonality convention (`Quality` = condition
  within a type; `P_rel` = between-type capacity) is what keeps the two from compounding, and
  any FHAP crosswalk must respect it.

**Recommendation (for M1 review).** Adopt categorical tiers as the v1.0 default and HSI as
the data-rich option; carry BC FHAP as optional, clearly caveated, and flag it as a candidate
for deferral to v1.1 if its crosswalk cannot be defended to the satisfaction of internal
review. This responds to the doubts raised about FHAP without discarding field data teams may
already have collected.

## 5. Severity multipliers

`Severity` (§2) is the **fraction of the reach's current productive capacity lost**, on
0–1, holding duration separate (§6). It answers "how much of the habitat's function is
removed," not "for how long." The capacity it applies to is the reach's *current,
Quality-adjusted* capacity (`Quality × P_rel`), not the habitat type's unimpaired potential —
in the metric (§2) `Severity` multiplies the already-`Quality`-weighted term, so a degraded
reach can only lose the function it still has, with no double-counting against `Quality`. The
three statutory categories of harm — alteration, disruption, destruction — map to severity as
follows; the **draft anchor values below are for M1 internal review**
(tracker tasks t10–t12) and will be finalized against worked examples.

| Category | Meaning | Draft severity | Basis |
| --- | --- | --- | --- |
| **Destruction** | Productive capacity of the habitat is eliminated | **1.0** | Definitional ceiling |
| **Alteration — major** | Persistent change removing most function (e.g. channel hardening, dewatering) | **0.80** | Tiered |
| **Alteration — moderate** | Persistent change removing some function (e.g. riparian loss, partial infill) | **0.50** | Tiered |
| **Alteration — minor** | Persistent change with limited functional loss | **0.20** | Tiered |
| **Disruption** | Interference with function, often without physical removal (e.g. passage barrier, sediment pulse, thermal change) | **context-specific** | See below |

**On the Alteration anchor values.** The major / moderate / minor anchors (0.80 / 0.50 / 0.20,
Destruction = 1.0) were set in the t17 review (superseding an earlier 0.66 / 0.33 / 0.10 draft and
the originally planned 0.25 / 0.50 / 0.75). The spacing is even (0.30 steps) with **moderate at the
true midpoint** and **major near, but short of, Destruction** — major alteration removes most but
not all productive capacity; full elimination is Destruction (1.0). They remain **conventions, not
measurements** (§9) and will be stress-tested against the M5 synthetic worked examples.

**Disruption is scored by its functional effect, not a fixed tier.** A passage barrier may
remove nearly all productive value of upstream habitat (severity near 1.0) while a short
sediment pulse may remove little; the severity is set to the fraction of capacity the
disruption removes *while it persists*, and the *duration* of that disruption is carried
entirely by `ServiceLossYears` (§6). This keeps a brief-but-total disruption distinct from a
permanent-but-partial alteration even when their severities are similar.

**Assignment via Pathways of Effects [A3].** The category and tier are not chosen freely:
the activity → stressor → effect chain of the Pathways of Effects framework determines which
stressors act on the reach and therefore which category and tier apply. The mapping from
Pathways-of-Effects effect classes to the rows above is itself a versioned table in the
coefficient library (§8), so two analysts assessing the same activity reach the same
severity by construction.

## 6. Duration accounting

`Duration` enters the metric as **`ServiceLossYears`** — the time integral of impairment, in
years (§2):

```
ServiceLossYears = ∫₀ᵀ impairment(t) dt
```

- **Permanent impact** (no recovery): `impairment(t) = 1` over the analysis horizon T, so
  `ServiceLossYears = T`. Two cases must be distinguished, because they do **not** share a
  horizon:
  - *In-perpetuity loss* — destruction, and non-recovering (residual) alteration, eliminate
    productive capacity that does not return when the work is gone. Its horizon is **not** the
    structure's design life; capping it there would systematically understate the most severe
    category. T is a **version-stamped analysis horizon with a 100-year default**
    (overridable per project where DFO specifies a horizon) — in-perpetuity in principle, made
    finite in practice by that horizon and, in the discounted companion (see "Discounting" below),
    by the discount rate.
  - *Design-life-bounded loss* — an impact that genuinely ends when a time-limited work is
    decommissioned and the reach is restored uses T = the project design life.
- **Temporary / recovering impact**: `impairment(t)` declines from 1 toward 0 as the habitat
  recovers; `ServiceLossYears` is the area under that curve — strictly less than T.

Three conventions govern the curve; all are **version-stamped library parameters** (§8) so
results are reproducible and the choice is auditable:

1. **Recovery-curve shape (v1.0 default: linear).** Linear return to baseline is the
   conservative, transparent default; an asymptotic (exponential) option is available where a
   recovery trajectory is supported by monitoring data.
2. **Recovery lag.** An optional lag before recovery begins (construction window, colonization
   delay), during which `impairment = 1`.
3. **Partial recovery.** Where the reach is not expected to return fully to baseline, the
   curve asymptotes to a residual impairment > 0, and the un-recovered fraction is treated as
   permanent.

**Discounting.** Habitat Equivalency Analysis as practiced in NRDA discounts future
service-years to present value. v1.0 **defaults to 0 % (undiscounted)** to avoid importing a
contested discount rate into a Canadian regulatory context; the discounting machinery is
present and exposed as a documented, version-stamped parameter so a rate can be applied if a
reviewer requires it. **What 0 % means must be stated plainly:** an undiscounted balance treats
a service-year delivered decades from now as worth exactly one delivered today, so the
*temporal shortfall* between immediate loss and slow-maturing gain (§7) is made **visible in the
time profile but not charged in the headline net number.** To keep that from hiding a real
deficit, the tool **always computes and reports a discounted companion figure** (default
sensitivity rate 3 %, the NRDA convention) alongside the 0 % result; only the reported *default*
is undiscounted. **Resolved (v0.3, t17): 0 % headline with a 3 % discounted companion**, as above.

## 7. Offset lift

Offset uplift uses the **same currency and the same equation** as the loss side (§2), with
the impairment terms read as gains:

```
Gain (m²·yr) = Σ_offset ( Area × Quality-uplift × P_rel × ServiceGainYears )
```

- **Quality-uplift** is a *counterfactual*: the reach condition expected **with** the offset
  minus the condition expected **without** it (not simply the post-offset condition). This
  prevents crediting baseline habitat that would have persisted anyway.
- **ServiceGainYears** integrates the uplift over time exactly as §6 integrates loss,
  including the **maturation lag** before a created or restored habitat reaches its target
  condition. Because loss often begins immediately while gains mature slowly, the time
  integrals make the resulting *temporal* shortfall explicit.
- **Offset ratios and adequacy.** The Offsetting Policy [A4] expects avoidance and mitigation
  to be applied first and frames equivalency and offset-ratio expectations; the tool reports
  the raw `Gain / Loss` ratio in m²·yr and leaves any policy multiplier (risk, uncertainty,
  time-lag premium) as an explicit, documented input rather than burying it in the metric.

**Why the loss equation carries `Severity` and the gain equation does not.** The two are
commensurable, not inconsistent. On the loss side, the per-area, per-year fraction of
reference-type capacity removed is `Quality × Severity`; on the gain side, the fraction added is
the counterfactual `Quality-uplift`. Both are dimensionless fractions of the *same* reference-type
capacity (carried by the shared `P_rel`), so `net_balance` subtracts like-for-like. `Severity`
does not so much vanish on the gain side as get **subsumed into `Quality-uplift`**: an offset's
"severity" is just how much condition it adds, which the uplift already measures directly. A
separate gain-side severity term would double-count it.

`net_balance(loss, gain)` then reports **Loss − Gain** in m²·yr: a negative net balance is a
residual harm, a non-negative balance is the no-net-loss / net-gain condition the Policy
[A1, A4] seeks.

## 8. Versioning

Cross-project comparability depends on every result being traceable to a frozen set of
conventions. The standardization contract:

- The coefficient library carries a **version stamp in every shipped object**; every workbook
  records the **library version-of-record** it used, in the Summary sheet.
- Library changes are made **only via `data-raw/` build scripts**; the `/data` objects are
  rebuilt and the **package version bumps**. Past project workbooks remain pinned to their
  version-of-record so historical results never silently shift.
- The version stamp must cover **everything that can move a number**, not just productivity
  values: the **normalization reference habitat** (`P_rel` = 1.0), the **severity multiplier
  table** (§5), the **Pathways-of-Effects → severity mapping**, the **quality-method
  crosswalks** (§4), the **recovery-curve defaults and discount rate** (§6), and the
  **reference absolute productivity scalar** used for the optional production readout (§2).
- Versioning follows semantic-version intent: a change that can alter a previously computed
  result is at least a minor bump and is recorded in `CHANGELOG.md` with the rationale.

## 9. Limitations and defensibility

Stated plainly so a reviewer sees the boundaries of the v1.0 tool:

- **Scope.** Freshwater lotic habitat only; a Pacific-freshwater / salmonid default
  coefficient set. Lentic, wetland, estuarine, and marine habitats, and broader regional
  coefficient sets, are deferred to v1.1 (per PLAN.md).
- **Relative, not absolute.** Absolute P/B values [B1, B2] are used only to derive *relative*
  weights `P_rel` (where systematic error partly cancels), not as calibrated production
  predictions. The optional production readout (g) is interpretive and is not the comparable
  currency.
- **Conventions, not measurements.** The severity tiers (§5), recovery-curve shape and
  discount rate (§6), and quality-method anchors (§4) are documented conventions chosen for
  transparency, not empirically estimated quantities. Their influence is meant to be *seen*,
  not hidden — hence the method-spread report (§4.2) and the M5 ±20 % coefficient sweep (§3).
- **Avoid false precision.** Because the inputs carry real uncertainty, results should be
  reported as ranges/intervals (propagated in M3, swept in M5), not as single precise point
  values. A defensible interval is the antidote to the qualitative-assessment failure that
  motivates the tool [B4].

**Validation and defensibility plan (addresses the synthetic-only-validation risk).** v1.0
validation is synthetic by design; to keep that from becoming a credibility gap, the
following are planned rather than deferred:

1. **Golden reference reach.** A small hand-computed example with expected outputs, committed
   as a regression fixture so every change to coefficients or formulas is checked against a
   known answer (seed for M3 tests and the M5 cases).
2. **Excel ≡ R parity harness.** An automated check that the workbook and the R engine return
   the same numbers from the same inputs, run on every library change (M4/M5), so the two UIs
   cannot silently diverge.
3. **Back-test against real authorizations.** Run a real (or realistically anonymized) past
   compensation case through the tool and compare the productivity-years result against the
   qualitative no-net-loss determination it actually received — closing the loop on the
   Harper & Quigley [B4] motivation by showing where the metric would have changed the verdict
   (M6 pilot).
4. **Early DFO engagement.** Float a one-page metric-defensibility memo (metric definition,
   coefficient provenance, the back-test) informally with a DFO contact **before** locking
   v1.0, so regulatory acceptance is tested at M6, not discovered at release.
