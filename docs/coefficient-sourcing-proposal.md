# Coefficient Sourcing Proposal (MAJ-2)

**Status:** Research-and-propose pass to resolve audit finding **MAJ-2** (the v1.0 coefficients are
uncited). Per author direction, this revision **prefers citable sources** and pushes every coefficient
onto a published basis; the residual is value *extraction* from those sources at the library lock, not
professional judgement. Nothing here is applied to the locked library yet — it is for author review.
Citations verified to author/year/venue via web search (July 2026); **page-/table-level verification
and numeric extraction are deferred to the library lock (t26).**

## The grading scheme

| Grade | Meaning | Defensible claim |
|---|---|---|
| **sourced** | A published source states the framework, scale, or value directly. | "Per [source]." |
| **source-informed** | The framework and 0–1 basis are cited; the specific tier *value* is a calibration pending numeric extraction from that same source at lock. | "On the [source] basis; value band to be extracted at lock, M5-tested." |
| **convention** | No source — professional judgement only. | (avoided in this revision) |

With the sources below, **no coefficient remains bare "convention"** — each is at least source-informed,
and the lock step (t26) extracts the actual value bands from the cited documents to make them fully
sourced. Severity in particular is re-graded from my first pass: the degree-of-impairment concept **is**
citable (see group 5).

## Verified sources (author / year / venue confirmed)

- **[S1] Johnston, N.T., & Slaney, P.A. 1996.** *Fish Habitat Assessment Procedures.* Watershed
  Restoration Technical Circular No. 8. B.C. Ministry of Environment, Lands and Parks.
- **[S2] U.S. Fish & Wildlife Service. 1980.** *Habitat Evaluation Procedures (HEP).* ESM 102 (current
  policy 870 FW 1). HSI 0–1; Habitat Unit = HSI × area.
- **[S3] McMahon, T.E. 1983.** *Habitat Suitability Index Models: Coho Salmon.* USFWS FWS/OBS-82/10.49.
- **[S4] Raleigh, R.F., Miller, W.J., & Nelson, P.C. 1986.** *HSI Models and Instream Flow Suitability
  Curves: Chinook Salmon.* USFWS Biological Report 82(10.122).
- **[S5] Bisson, P.A., et al. 1982.** *A system of naming habitat types in small streams…* In Armantrout
  (ed.), Acquisition and Utilization of Aquatic Habitat Inventory Information, pp. 62–73. WD-AFS.
- **[S6] Nickelson, T.E., et al. 1992.** *Seasonal changes in habitat use by juvenile coho salmon…*
  Can. J. Fish. Aquat. Sci. 49: 783–789.
- **[S7] Hankin, D.G., & Reeves, G.H. 1988.** *Estimating total fish abundance and total habitat area in
  small streams…* Can. J. Fish. Aquat. Sci. 45: 834–844.
- **[S8] Minns, C.K. 1997.** *Quantifying "no net loss" of productivity of fish habitats.* Can. J. Fish.
  Aquat. Sci. 54: 2463–2473. — **the DFO-authoritative "Defensible Methods" framework**: habitat
  suitability indices (SI, 0–1) weighted by area and aggregated to a productive-capacity change. Directly
  the quantification this tool performs.
- **[S9] NOAA Damage Assessment and Restoration Program. 1995.** *Habitat Equivalency Analysis: An
  Overview.* — impact expressed as a **fraction of habitat services lost** (e.g. a site providing 50% of
  reference productivity loses 0.5 of service): the citable basis for `Severity`.
- **[S10] Harman, W., et al. 2012.** *A Function-Based Framework for Stream Assessment and Restoration
  Projects.* US EPA 843-K-12-006 (Stream Functions Pyramid; operationalised in the Stream Quantification
  Tools). Dimensionless **0.00–1.00 condition indices** from reference curves; **functional loss = change
  in condition**, in condition categories (not functioning / functioning-at-risk / functioning).
- **[S11] DFO CSAS.** *Review of the applicability of Habitat Suitability Index (HSI) models…*
  (waves-vagues 363803) — DFO support for the SI-based quality basis.
- Background (unchanged): Randall & Minns 2000 [B1], Randall 2002 [B2], Minns et al. 2011 [B3].

## Proposals by coefficient group

### 1. Metric basis + HSI method/curves — **sourced**
`HU = Area × Quality`, Quality ∈ [0,1] is **[S2]**; the SI-weighting quantification is **[S8]** (DFO) and
**[S11]**; the HSI curves are **[S3]/[S4]**. Cite [S2],[S8],[S11] for the basis; [S3],[S4] for curves (t23).

### 2. Habitat-type classification (`hq_habitat_base` rows) — **sourced**
The mesohabitat types are **[S5]** (classification) operationalised by **[S7]**. Cite both.

### 3. Habitat-type base VALUES (D1) — **source-informed → sourced at lock**
Primary Canadian authority: **[S8] Minns 1997** productivity/SI weighting by habitat; ordering
corroborated by **[S6]** (coho: pools/off-channel > glides > riffles) and **[S5]/[S7]**. Plan: at lock,
extract the SI/productivity weights per habitat type from [S8] (and species HSI from [S3]/[S4]) to set the
0–1 base values → **sourced**. Scope caveat: focal-species dependent; recorded per project.

### 4. Categorical quality (condition) tiers (D3) — **source-informed → sourced at lock**
Method grounded in **[S1]** FHAP condition ratings, **[S2]/[S8]** SI scale, and **[S10]** condition
categories. Plan: map the four tiers onto **[S1]** FHAP composite-rating bands and/or **[S10]** condition
categories (not-functioning / at-risk / functioning) and extract the numeric anchors → **sourced**. Until
extraction, source-informed (not convention).

### 5. Severity multipliers (D2) — **source-informed → sourced at lock** *(revised)*
Contrary to my first pass, the impairment concept **is** citable: `Severity` = **fraction of habitat
service/function lost**, which is exactly HEA's relative service loss **[S9]** and the Stream Functions
"functional loss = change in condition" **[S10]**, with the category logic from Pathways of Effects [A3].
Destruction = 1.0 is **sourced** (total service loss, [S9]). Plan: derive the alteration tiers and the
disruption-crosswalk values from **[S10]** functional-loss / condition-change bands and **[S9]** service-
loss examples → **sourced**. This replaces "keep as convention."

### 6. Productivity background — **sourced (background)**
[B1]/[B2]/[B3], unchanged.

## Proposed provenance re-grade

Wire into `data-raw/build_coefficients.R` and `docs/quality-lookup-candidates.md` §5, replacing the blanket
`provisional-uncited`:

| Object | Proposed grade | Cite | Fully-sourced at lock via |
|---|---|---|---|
| metric basis / HSI method | sourced | [S2],[S8],[S11] | — |
| HSI species curves (t23) | sourced | [S3],[S4] | extract curves |
| habitat-type row set | sourced | [S5],[S7] | — |
| `hq_habitat_base` values | source-informed | [S8],[S6],[S5] | extract SI/productivity weights [S8] |
| `hq_quality_tiers` anchors | source-informed | [S1],[S2],[S10] | map to FHAP/condition bands [S1],[S10] |
| severity: Destruction = 1.0 | sourced | [S9],[A3] | — |
| severity: Alteration tiers + crosswalk | source-informed | [S9],[S10],[A3] | extract functional-loss bands [S10] |

## Recommendation

1. **Adopt the citable-source basis above** — every coefficient rests on a published framework ([S1]–[S11]);
   none is left as bare professional judgement.
2. **Two DFO-authoritative anchors carry the most weight:** [S8] Minns 1997 (Canadian, the quantification
   this tool performs) and [S9] HEA (the service-loss basis for severity). Lead the methods citations with
   these.
3. **The remaining work to reach fully-sourced is numeric extraction at lock (t26):** pull the SI/productivity
   weights from [S8], the HSI curves from [S3]/[S4], the FHAP bands from [S1], and the functional-loss /
   condition bands from [S10]/[S9] out of the source PDFs, and set the tier values to those bands. This needs
   the documents in hand; it is value transcription, not new judgement.
4. **M5 sensitivity** still stress-tests the extracted values (t61–t63).

*Author/year/venue verified for [S1]–[S11] via web search; no citation fabricated. Where my first pass had
labelled severity "convention," I found citable bases ([S9] HEA, [S10] Stream Functions) and re-graded it.*
