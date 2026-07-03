# Coefficient Sourcing Proposal (MAJ-2)

**Status:** Research-and-propose pass to resolve audit finding **MAJ-2** (the v1.0 coefficients are
uncited). This document proposes citations for the ratified provisional defaults and, importantly,
is **honest about what a source can and cannot support.** Nothing here is applied to the locked
library yet — it is for author review. Citations verified to author/year/venue via web search
(July 2026); **page-/table-level verification is deferred to the library lock (t26).**

## The honesty scheme (three provenance grades)

The core problem MAJ-2 names is that a dimensionless multiplier like "Moderate = 0.65" reads as if a
document says so, when no document does. To avoid trading one overclaim for another, each coefficient
is graded:

| Grade | Meaning | Defensible claim |
|---|---|---|
| **sourced** | A published source states the framework, scale, or relationship directly. | "Per [source]." |
| **source-informed** | The *ordering / structure* is grounded in cited literature; the specific 0–1 value is a documented calibration. | "Calibrated on the ordering in [source]; value is a v1.0 convention, M5-tested." |
| **convention** | Professional-judgement value with no numeric source; only the *category logic* is referenced. | "Documented convention informed by [framework]; not a published value." |

The goal is that every number is either **sourced** or explicitly labelled **source-informed** /
**convention** — never presented as sourced when it is not.

## Verified sources (author / year / venue confirmed)

- **[S1] Johnston, N.T., & Slaney, P.A. 1996.** *Fish Habitat Assessment Procedures.* Watershed
  Restoration Technical Circular No. 8. B.C. Ministry of Environment, Lands and Parks. — the FHAP
  method and its habitat-condition ratings.
- **[S2] U.S. Fish & Wildlife Service. 1980.** *Habitat Evaluation Procedures (HEP).* ESM 102 (current
  policy 870 FW 1). — HSI on 0–1 (1.0 optimum, 0.0 unsuitable); Habitat Unit = HSI × area; AAHUs.
- **[S3] McMahon, T.E. 1983.** *Habitat Suitability Index Models: Coho Salmon.* USFWS FWS/OBS-82/10.49.
- **[S4] Raleigh, R.F., Miller, W.J., & Nelson, P.C. 1986.** *Habitat Suitability Index Models and
  Instream Flow Suitability Curves: Chinook Salmon.* USFWS Biological Report 82(10.122).
- **[S5] Bisson, P.A., et al. 1982.** *A system of naming habitat types in small streams, with
  examples of habitat utilization by salmonids during low streamflow.* In Armantrout, N.B. (ed.),
  Acquisition and Utilization of Aquatic Habitat Inventory Information, pp. 62–73. Western Division,
  American Fisheries Society.
- **[S6] Nickelson, T.E., Rodgers, J.D., Johnson, S.L., & Solazzi, M.F. 1992.** *Seasonal changes in
  habitat use by juvenile coho salmon (Oncorhynchus kisutch) in Oregon coastal streams.* Canadian
  Journal of Fisheries and Aquatic Sciences 49: 783–789.
- **[S7] Hankin, D.G., & Reeves, G.H. 1988.** *Estimating total fish abundance and total habitat area
  in small streams based on visual estimation methods.* Canadian Journal of Fisheries and Aquatic
  Sciences 45: 834–844.
- Plus the existing bibliography: DFO Offsetting Policy [A4], Pathways of Effects [A3], Minns et al.
  2011 [B3], Randall & Minns 2000 [B1], Randall 2002 [B2].

## Proposals by coefficient group

### 1. HSI method and the HU = area × quality basis — **sourced**
The whole metric form (HU = Area × Quality; Quality ∈ [0,1]) is **[S2]** verbatim; the composite-HSI
scoring method (§4.3) and its species curves are **[S3]** (coho), **[S4]** (chinook), and the
82(10.x) series for other species. **Proposal:** cite [S2] for the metric basis and [S3]/[S4] for the
HSI curves (t23). Grade: **sourced** (method + scale). The specific curve values ship from the models
themselves when t23 is built.

### 2. Habitat-type classification (the `hq_habitat_base` row set) — **sourced**
The lotic mesohabitat types (riffle / run / glide / pool classes / off-channel) are the standard
classification of **[S5]** (levels 1–3), operationalised for abundance by **[S7]**. **Proposal:** cite
[S5] as the row-set definition and [S7] as the survey framework. Grade: **sourced** (the *types*).

### 3. Habitat-type base VALUES (D1, `hq_habitat_base`) — **source-informed**
This is the table I placeholder-filled, and the most important to ground. The **ordering** — off-channel
and pools > glides/runs > riffles/cascades for juvenile rearing — is directly supported by **[S6]**
(coho most abundant in pools > glides/riffles in summer; backwater pools for spring fry;
alcoves/beaver ponds/off-channel highest in winter; off-channel has the greatest smolt-production
potential) and the type-use evidence in [S7]/[S5]. **Proposal:** keep the provisional values but
re-grade them **source-informed** and cite [S6]/[S5]/[S7] for the ordering. The specific 0–1 numbers
remain a v1.0 calibration to be stress-tested in M5 (t61–t63). *Note the scope caveat:* [S6] is coho
in Oregon coastal streams — defensible for the BC/Pacific salmonid v1.0 envelope, but base values for
a different focal species (e.g. a riffle-oriented species) would reorder, so the table is **focal-species
dependent** and that must be recorded per project.

### 4. Categorical quality (condition) tiers (D3, `hq_quality_tiers`) — **source-informed → convention**
The **method** (rate condition against the habitat type's reference, map to 0–1) is grounded in **[S1]**
FHAP condition ratings and the [S2] HSI scale. The specific anchors **1.00 / 0.65 / 0.35 / 0.10** are a
**convention** — no source states them. **Proposal:** cite [S1]/[S2] for the *method*, label the anchor
values **convention (M5-tested)**, and — a concrete improvement — derive them in M2 by mapping the
four tiers onto FHAP composite-rating bands from [S1] so they become **source-informed** rather than
asserted. Until then: convention.

### 5. Severity multipliers (D2, `hq_severity_tiers` + crosswalk) — **convention (no numeric source)**
Honest finding: the DFO Offsetting Policy [A4] and Pathways of Effects [A3] define the
alteration/disruption/destruction *categories* and the counterbalance logic, but **neither provides a
numeric severity multiplier.** No source states "severe alteration = 0.75." **Proposal:** keep
Destruction = 1.0 as **sourced** (definitional — total loss, [A3] logic), and label the alteration
tiers 0.75 / 0.50 / 0.25 and the disruption crosswalk ranges explicitly **convention** — professional-
judgement values informed by [A3], to be validated by the M5 sensitivity sweep, and flagged as such in
any DFO-facing output. This is the one group that should *not* claim a citation; overclaiming here is
exactly what MAJ-2 warns against.

### 6. Productivity background (already cited) — **sourced (background)**
Under the 4-term model these are background, not load-bearing: Randall & Minns 2000 [B1], Randall 2002
[B2], Minns et al. 2011 [B3]. No change.

## Proposed provenance re-grade

Replace the blanket `provenance_status = "provisional-uncited"` with the graded scheme, wiring the
citations above into `data-raw/build_coefficients.R` and `docs/quality-lookup-candidates.md` §5:

| Object | Current | Proposed grade | Cite |
|---|---|---|---|
| metric basis / HSI method | provisional-uncited | sourced | [S2], [S3], [S4] |
| habitat-type row set | provisional-uncited | sourced | [S5], [S7] |
| `hq_habitat_base` values | provisional-uncited | source-informed | [S6], [S5], [S7] |
| `hq_quality_tiers` anchors | provisional-uncited | convention → source-informed (M2, map to [S1] bands) | [S1], [S2] |
| `hq_severity_tiers` (Destruction) | provisional-uncited | sourced | [A3] |
| `hq_severity_tiers` (Alteration) + crosswalk | provisional-uncited | convention | [A3], [A4] |

## Recommendation

1. **Adopt** the [S1]–[S7] citations at the grades above (mostly method/ordering, honestly graded).
2. **Do not** manufacture citations for the severity multipliers — keep them **convention**, validated
   by M5. This is the defensible position for a regulator.
3. **One concrete M2 task this unlocks:** derive the categorical quality anchors from [S1] FHAP
   composite-rating bands (turns group 4 from convention into source-informed).
4. **Before locking v1.0 (t26):** page-/table-level verification of [S1]–[S7], and extraction of the
   actual [S3]/[S4] HSI curves (t23) and any FHAP grid values (t21) from the source PDFs.

*I verified author / year / venue for [S1]–[S7] via web search; I did not fabricate any citation, and
where no source supports a value (severity) I have said so rather than attach one.*
