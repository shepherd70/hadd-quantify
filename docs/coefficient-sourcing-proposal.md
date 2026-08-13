# Coefficient Sourcing Proposal (MAJ-2)

**Status:** **RESOLVED — v1.0 coefficients locked (`1.0.0-calibrated`, t26); library now `1.1.0-calibrated`
(adds the FHAP crosswalk §4b, t21 — no v1.0 value changed).** This resolves audit finding
**MAJ-2** (the v1.0 coefficients were uncited). The lock research (July 2026) read the cited sources
directly and established a load-bearing finding: **the published sources fix the 0–1 scales, the
endpoints, and the habitat ordering — but not the specific intermediate values.** No source contains a
copyable per-tier or per-habitat value table (Minns 1997 defines the *area × suitability* method, not a
weight table; FHAP is categorical Poor/Fair/Good with no numbers; HEA/SQT give the 0–1 loss scale with a
single worked mid-anchor at 0.50). So the coefficients are graded honestly (below), one ordering error was
corrected (`riffle`), and the values are carried as documented calibrations bracketed by the M5 sensitivity
sweeps — not presented as extracted published numbers.

## The grading scheme

| Grade | Meaning | Defensible claim |
|---|---|---|
| **sourced** | A published source states the scale, endpoint, or ordering directly. | "Per [source]." |
| **calibrated** | The 0–1 scale/ordering is cited; the exact value is a defensible calibration on it (no published number exists) and is bracketed by the M5 sensitivity sweeps. | "On the [source] 0–1 basis; value calibrated, M5-tested." |
| **provisional** | Value not yet tied to a source (placeholder pending a citation). | (flagged; see below) |

The lock research replaced the earlier "source-informed → extract at lock" plan with this honest scheme:
the extraction is largely **not achievable**, because the numbers are not published. Two habitat values
with no basis in the cited sources are flagged **provisional** (`groundwater_channel`, `spawning_gravels`);
everything else is either **sourced** (scales / endpoints / orderings) or **calibrated** (the intermediate
values). No coefficient is bare professional judgement.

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

### 3. Habitat-type base VALUES (D1) — **ordering sourced; values calibrated** *(lock outcome)*
The relative ordering is **sourced**: [S6] Nickelson 1992 gives seasonal rearing densities by mesohabitat
and a prime/fair/poor ranking (off-channel/pool > glide/run > riffle > rapid/cascade); [S5] fixes the type
set. [S8] Minns 1997, however, defines the *area × suitability(0–1)* **method** — not a per-habitat weight
table (confirmed against the corroborating DFO CSAS framework, waves-vagues 363803) — so the exact 0–1
magnitudes remain a **calibration** on the Nickelson ordering. **Correction applied:** `riffle` 0.70 → 0.45;
Nickelson ranks riffle the lowest rearing type except rapids (glide/run > riffle), so the old value
inverted the sourced ordering. **Flagged provisional:** `groundwater_channel` (no S5/S6/S8 basis — needs a
thermal-refugia citation) and `spawning_gravels` (spawning value is a different life-history axis, eggs/m²,
carried on the rearing scale as a v1.0 simplification).

### 4. Categorical quality (condition) tiers (D3) — **scale + High sourced; lower tiers calibrated** *(lock outcome)*
The 0–1 scale and **High = 1.0** are **sourced** (HEP [S2]: HSI 1.0 = optimum, HU = HSI × area). FHAP [S1]
turns out to be purely categorical (Poor/Fair/Good, no numbers) and the SQT [S10] condition edges are
0.30 / 0.70 — so the specific anchors **0.65 / 0.35 / 0.10 are a calibration** on the HEP scale mapped to
the FHAP tiers, not extracted values. They sit sensibly against the SQT bands (Moderate ≈ at-risk, Low near
the at-risk floor, Negligible in not-functioning) and are M5-bracketed.

### 4b. FHAP condition crosswalk (§4.1) — **Good sourced; Fair / Poor calibrated** *(v1.1, t21)*
`hq_fhap_tiers` maps the FHAP categorical composite rating (Good / Fair / Poor) onto the same 0–1
condition scale. FHAP [S1] is purely categorical with **no published numbers**, so — exactly as for the
categorical tiers — the mapping is graded, not extracted. **Good = 1.0 is sourced** (the HEP optimum
[S2]; the FHAP "functioning" top class), the same anchor as categorical `High`. **Fair = 0.50 and
Poor = 0.15 are calibrated** as the **centres of the SQT condition bands** [S10] (at-risk 0.30–0.70 →
0.50; not-functioning 0.00–0.30 → 0.15). This puts the three FHAP classes one-per-SQT-band and keeps
FHAP reconcilable with the categorical tiers (Good = High = 1.0; Fair mid at-risk; Poor mid
not-functioning). No v1.0 value changed; the library minor-versions to `1.1.0-calibrated`.

### 5. Severity multipliers (D2) — **endpoints + 0.50 sourced; 0.75 / 0.25 calibrated** *(lock outcome)*
`Severity` = **fraction of habitat service/function lost** — HEA's relative service loss [S9] and the Stream
Functions "functional loss = change in condition" [S10], with category logic from Pathways of Effects [A3].
**Sourced:** Destruction = 1.0 (HEA `loss = 1 − services remaining` endpoint; SQT Tier 6 "removal of all
aquatic functions") and **moderate = 0.50** (HEA's worked injury value, and the centre of the SQT at-risk
band 0.30–0.69). **Calibrated:** severe 0.75 and minor 0.25 — read as retained condition (0.25 / 0.75) they
fall one-per-category in the SQT bands; the empirical category edges are 0.30 / 0.70, so these are
representative points within a supported range, not published values.

### 6. Productivity background — **sourced (background)**
[B1]/[B2]/[B3], unchanged.

## Provenance grades as locked (t26)

As built by `data-raw/build_coefficients.R` (mirrored in `inst/extdata/*.csv`):

| Object | Grade (locked) | Cite | Note |
|---|---|---|---|
| metric basis / HSI method | sourced | [S2],[S8],[S11] | HU = HSI × area |
| habitat-type row set (type vocabulary) | sourced | [S5],[S7] | Bisson classification |
| habitat ordering | sourced | [S6],[S5],[S8] | Nickelson rearing densities + prime/fair/poor |
| `hq_habitat_base` magnitudes | calibrated | [S8],[S6],[S5] | riffle corrected 0.70 → 0.45 |
| `groundwater_channel`, `spawning_gravels` | provisional | [S6] / [S5],[S6] | no value basis / different axis |
| `hq_quality_tiers` High = 1.0 | sourced | [S2] | HEP optimum |
| `hq_quality_tiers` Mod / Low / Neg | calibrated | [S1],[S2],[S10] | HEP scale × FHAP tiers |
| `hq_fhap_tiers` Good = 1.0 | sourced | [S1],[S2] | HEP optimum; FHAP top class (v1.1) |
| `hq_fhap_tiers` Fair / Poor | calibrated | [S1],[S2],[S10] | SQT band centres (v1.1) |
| severity Destruction = 1.0, moderate = 0.50 | sourced | [S9],[S10],[A3] | HEA endpoint + worked value |
| severity severe / minor + crosswalk | calibrated | [S9],[S10],[A3] | SQT-band representative points |

## Lock outcome (t26)

1. **Locked as `1.0.0-calibrated`.** Every coefficient rests on a published framework ([S1]–[S11]); the
   scales, endpoints and orderings are sourced and the intermediate values are documented calibrations on
   them. This is more defensible than the earlier "extract at lock" plan, which the research showed is not
   achievable — the specific numbers are not published.
2. **Two DFO-authoritative anchors lead the citations:** [S8] Minns 1997 (the quantification this tool
   performs) and [S9] HEA (the service-loss basis for severity).
3. **One correction applied:** `riffle` 0.70 → 0.45, to match the sourced Nickelson ordering
   (glide/run > riffle). Two values flagged **provisional** (`groundwater_channel`, `spawning_gravels`).
4. **Uncertainty is quantified, not hidden:** the M5 sensitivity sweeps (t61–t63) bracket the calibrated
   values; the report finds coefficient uncertainty dominates (~80% swing) and offset under-delivery can
   flip a nominal no-net-loss result.
5. **v1.1 targets:** a thermal-refugia citation for `groundwater_channel`; a proper spawning axis for
   `spawning_gravels`; and — if the paywalled Minns 1997 numeric table or a formal expert-elicitation pass
   ever materialises — promotion of the habitat magnitudes from calibrated toward sourced.

*Sources [S1]–[S11] verified and read directly (July 2026); no citation or number fabricated. Where a source
fixes only a scale or ordering, the value is graded `calibrated`, not presented as extracted.*
