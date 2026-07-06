# Remote-Sensing Habitat Classification — Implementation Plan

**Status:** **Proposal — M8, out of scope for v1.0.** This document specifies a new,
machine-learning-based method for deriving fish-habitat classifications from remote-sensing data.
It is a *feeder* for the existing engine, not a change to it: its output is the classified
habitat-unit polygon layer that `R/gis.R` already consumes (`hq_reaches_from_sf()` →
`hq_build_reaches()` → `calc_hadd()`). It also supplies a fourth, remotely-sensed quality-scoring
method alongside the three in `docs/methods.md` §4 (FHAP / categorical / HSI; see the proposed
`methods.md` §4.5 stub and tracker milestone **M8, t73–t79**). Nothing here ships in v1.0; the
categorical `type_base × condition` method remains the only implemented path.

> **Defensibility framing.** The whole point of `haddquantify` is a version-locked, DFO-auditable
> metric. Any remotely-sensed habitat map is therefore treated exactly like the coefficient library:
> version-stamped, graded (`sourced` / `calibrated` / `provisional`), and paired with an accuracy +
> uncertainty report. Because the M5 sensitivity analysis shows **coefficient uncertainty already
> drives ~80 % of the net-result swing** (`docs/sensitivity-report.md`), classification precision has
> *bounded* leverage on the final HU·yr number — remote sensing earns its place on **consistency,
> spatial coverage, repeatability, and change detection over time**, not on decimal-place accuracy.

---

## 1. Objective and prediction targets

Produce a **classified habitat-unit polygon layer** (`sf`, in a projected metric CRS — **EPSG:3005
BC Albers**, matching `R/gis.R`) that attributes each unit with the two keys the engine already
understands:

1. **`habitat_type`** ∈ the **12 locked lotic mesohabitat classes** in `hq_habitat_base`
   (`side_channel` 1.00 · `groundwater_channel` 0.90 · `scour_pool` 0.85 · `beaver_pond` 0.80 ·
   `plunge_pool` 0.75 · `spawning_gravels` 0.75 · `backwater` 0.70 · `dammed_pool` 0.60 · `run` 0.50 ·
   `glide` 0.50 · `riffle` 0.45 · `rapid_cascade` 0.35). The classifier **must emit these exact string
   labels** — `hq_quality_categorical()` hard-errors on any unknown type (`R/quality.R`).
2. **condition `tier`** ∈ {`High` 1.00, `Moderate` 0.65, `Low` 0.35, `Negligible` 0.10}.

Quality is then resolved by the existing engine as `quality = base_value × condition_value`. A
**continuous 0–1 condition** may also be emitted and fed straight into the `quality` column (both
`calc_hadd()` and `hq_build_reaches()` accept a raw `quality`), with the categorical tier retained as
the defensible reporting bin.

**Scale-matching is the ecological crux.** Match sensor ground-sample-distance (GSD) to habitat-unit
size. Instream mesohabitats in small BC streams (wetted width often < 10 m) are **sub-pixel for
Sentinel-2 (10 m)**. Therefore satellite optical handles the reach / riparian / planform / watershed
context and most *condition* proxies, while **UAV imagery and green (topo-bathymetric) LiDAR** are
required for instream mesohabitat *type*, substrate, and bathymetry. Some attributes (fine substrate,
embeddedness) remain field-derived or only RS-*assisted* — this is stated plainly rather than
over-claimed, because honest scope limits are themselves a defensibility requirement.

---

## 2. Remote-sensing sources and ecological justification

Tiered acquisition — each source justified by the habitat attribute it uniquely measures:

| Tier | Source | Habitat signal it earns its place on | Access |
| --- | --- | --- | --- |
| **T1 — free baseline** | **Sentinel-2 (MSI)** | water extent (NDWI/MNDWI), turbidity / chl-a (red-edge), riparian greenness & moisture | Copernicus (free) |
| | **Landsat 8/9 (OLI/TIRS)** | as above at 30 m **+ thermal** (stream temperature, cold-water refugia — a governing salmonid stressor); multi-decade change-detection archive | USGS (free) |
| | **ICESat-2** (polar orbit) | inland water-surface elevation / slope, sparse canopy height. *GEDI is unavailable — the AOI at ~53–54° N is beyond its ±51.6° orbit.* | NASA (free) |
| | **LidarBC** airborne topographic LiDAR | bare-earth **DTM**, **CHM** (riparian canopy structure), channel & floodplain morphology, bank height, roughness → the primary driver of mesohabitat **type** | Province (free where flown) |
| **T2 — targeted (priority reaches + impact/offset footprints)** | **UAV** RGB / multispectral / thermal + SfM | cm-scale meso/micro-habitat units, substrate visible in clear water, riparian species, shallow bathymetry, thermal refugia | Mobilize |
| | **Green (topo-bathymetric) LiDAR** | seamless above/below-water channel morphology, depth, submerged grain-size → the single richest instream source | Survey |
| | **Hyperspectral** (EnMAP / PRISMA / DESIS free; airborne) | chl-a, TSM / turbidity, CDOM, finer substrate / mineral discrimination | Free / campaign |

*PlanetScope (~3 m, ~daily) is useful for small side-channels and planform change but is
**commercial in BC** — the free Planet NICFI basemaps are tropics-only.*

**Recommended default stack:** free Sentinel-2 + Landsat + ICESat-2 + LidarBC for the reach-to-
watershed baseline, escalating to UAV + green LiDAR + TIR on the impact and offset footprints where
defensible instream mesohabitat, substrate, and temperature mapping is required.

---

## 3. Preprocessing workflow

Per data stream, numbered:

1. **Atmospheric correction** — Sentinel-2 L2A (surface reflectance) / Landsat Collection-2 L2;
   record the processing baseline / collection version. UAV: radiometric calibration against
   reflectance panels; sun-angle correction.
2. **Cloud & shadow masking** — s2cloudless / Scene-Classification for S-2; CFMask / `QA_PIXEL` for
   Landsat; composite only cloud-free observations.
3. **Geometric / orthorectification & co-registration** — co-register all layers to the LidarBC /
   orthophoto base; UAV SfM orthomosaic with ground-control points; **sub-pixel multi-date
   co-registration** (mandatory for change detection).
4. **Mosaicking & compositing** — seasonal / annual median composites; **select a late-summer
   low-flow, low-turbidity, leaf-on window** — critical in BC for instream visibility and for
   separating water from wet substrate.
5. **LiDAR processing** — point-cloud ground classification → DTM; DSM; **CHM = DSM − DTM**;
   hydro-flattening; green-LiDAR refraction / bathymetric correction (`lidR` / `whitebox`, or
   provincial DEM derivatives).
6. **Normalization / harmonization** — HLS-style BOA harmonization across S-2 / Landsat; topographic
   / BRDF correction; resample and stack to a common grid in **EPSG:3005**; z-score feature
   normalization for the classifier.
7. **Water & channel delineation** — derive the wetted channel and banks from MNDWI + LiDAR + the
   **BC Freshwater Atlas** stream network; define the instream vs riparian-buffer analysis masks.

*Implementation note.* Prefer a **datacube** (Google Earth Engine, or `gdalcubes` / `rstac` in R)
for the T1 baseline, and local `terra` / `stars` / `lidR` for the T2 targeted layers. Log every
processing version and asset-snapshot ID for provenance.

---

## 4. Feature engineering

- **Spectral indices** — NDVI, **NDWI** (McFeeters 1996), **MNDWI** (Xu 2006), NDMI, red-edge indices
  (NDRE / chlorophyll), and turbidity / TSM and chl-a band ratios → riparian condition + water
  quality.
- **Texture** — GLCM / Haralick metrics (contrast, entropy, homogeneity, correlation, ASM) on optical
  and CHM layers.
- **LiDAR structural** — CHM, DTM, slope / curvature, roughness, bank height, channel width and
  cross-section, **HAND** (height-above-nearest-drainage, for floodplain / lateral connectivity),
  bathymetry and submerged grain-size (green LiDAR) → mesohabitat **type**, bank stability,
  connectivity.
- **Hydraulic proxies** — depth (spectral OBRA / Legleiter, or LiDAR bathymetry) and velocity /
  turbulence descriptors (from slope + morphology) to separate riffle / run / pool / glide.
- **Thermal** — temperature and refugia (condition).
- **Temporal** — multi-date composites, phenology, inter-annual variability (condition + change).
- **Object-based segmentation (OBIA)** — segment first with **SNIC** (Earth-Engine-native) / SLIC /
  multiresolution, then classify **objects, not pixels**. This removes salt-and-pepper noise and
  yields *polygon* map units that align both with BC RISC / TEM polygon conventions **and** with the
  engine's polygon input. Use the library's natural four-group hierarchy — **fast-turbulent** (riffle,
  rapid/cascade), **fast-non-turbulent** (run, glide), **slow / pool** (scour, plunge, dammed,
  backwater), **off-channel** (side-channel, groundwater channel, beaver pond) — for a hierarchical
  classifier.

**Feature → target mapping.** Mesohabitat **type** ← LiDAR morphology + hydraulics + bathymetry.
Condition **tier** ← the seven observable attributes the field crosswalk already names
(`docs/quality-categorical-tiers.md` §3): riparian condition, instream cover, bank stability,
substrate, channel complexity, connectivity, flow / thermal — each with an RS proxy above. *The
per-attribute → tier aggregation rule is still an open project convention (lowest-governs / modal /
mean-to-anchor) — flag it, don't silently pick one.*

---

## 5. Classification approaches — comparison and recommendation

| Approach | Interpretability | Sample-efficiency | Native uncertainty | Reproducible / defensible | Verdict |
| --- | --- | --- | --- | --- | --- |
| **Random Forest** | High (variable importance) | High | Per-object class probabilities | High (open, seed-deterministic) | **Primary** |
| Gradient boosting (XGBoost) | Med–High | High | Yes | High | Primary alternative (imbalanced classes) |
| SVM | Low–Med | Good (small n) | Weak | Med | Fallback |
| Unsupervised (k-means / ISODATA) | — | — | — | — | Exploratory stratification only |
| OBIA (framework) | High | — | — | High | **Wrap the RF in it** |
| Deep learning (U-Net / semantic seg.) | Low | Low (data-hungry) | Harder | Lower | Complement only |
| Geospatial foundation models (Prithvi / Clay / SatMAE) | Low | High (pretrained) | Immature | Lower | Experimental / watch |

**Recommendation: OBIA + Random Forest** (gradient boosting as the alternative). The regulator-facing
rationale: **interpretability** (variable importance, partial dependence), **reproducibility**
(open-source, deterministic seed), **sample-efficiency** for the limited field-verified points typical
of habitat surveys, and **native per-object uncertainty** (class probabilities / vote margins). Deep
learning and foundation models are treated as *complements pending* rigorous, spatially-validated
accuracy — not the primary defensible classifier (Belgiu & Draguţ 2016; Ho et al. 2022).

**Two-stage design.** *Stage 1* classifies mesohabitat **type** (geomorphic + hydraulic features,
hierarchical RF over the four-group tree). *Stage 2* scores **condition** per attribute (RF /
regression) and aggregates to a tier, optionally emitting a continuous 0–1 condition. Training data:
field-verified FHAP / RISC reconnaissance surveys, UAV photo-interpretation, existing TEM / SEI
polygons, and expert labelling on OBIA objects; manage class imbalance; pretraining optional.

---

## 6. Accuracy assessment

1. **Sampling design** — a probability-based **stratified random** reference sample (strata = map
   classes), sized per **Olofsson et al. (2014)** good practice.
2. **Confusion matrix** → overall, **producer's**, and **user's** accuracy.
3. **Area-adjusted (bias-corrected) area estimates with confidence intervals** via the stratified
   estimator — report **area ± CI**, not raw pixel counts. This is the regulatory-grade number and it
   feeds the engine's `area_m2` with an explicit interval.
4. **Quantity vs allocation disagreement** (Pontius & Millones 2011) **instead of kappa**.
5. **Spatial block cross-validation** (`blockCV`; Roberts et al. 2017; Valavi et al. 2019; Ploton et
   al. 2020) — folds must exceed the spatial-autocorrelation range so accuracy is not inflated by
   train/test leakage.
6. **Error analysis** — per-class and spatial error patterns; confusion among ecologically similar
   classes (run ↔ glide, both 0.50; riffle ↔ rapid/cascade); condition-tier adjacency errors; and an
   **area-of-applicability / extrapolation mask** (Meyer & Pebesma 2021) flagging where the model is
   predicting outside its training envelope.
7. **Uncertainty products** — a per-object class probability, a condition-tier confidence interval,
   and a spatial uncertainty layer shipped *with* the map.

---

## 7. Integration with the engine

- **GIS (no engine change on the happy path).** The terminal deliverable is an `sf` habitat-unit
  polygon layer in EPSG:3005 with `{habitat_type, tier}` (and/or `quality`); `severity` and
  `impact_type` are attached at assessment time. It flows straight into `hq_reaches_from_sf()`
  (`R/gis.R`). A new module `R/rs_classify.R` writes this layer and **mirrors the CRS discipline of
  `R/gis.R`** (reject missing / geographic / mismatched CRS so areas are never computed in degrees).
- **A fourth selectable quality method (addresses t47).** Add `docs/methods.md` **§4.5
  "Remote-sensing classification"** and wire a method switch. Because the RS method emits
  `habitat_type` + `tier` exactly like the categorical method (§4.2), `hq_quality_categorical()`
  consumes it directly; an optional continuous-condition variant feeds `quality`. The method is
  recorded on every output, exactly like the existing three (methods.md §4.4).
- **"Dashboard."** The repo has **no Shiny or Quarto** today; the de-facto dashboard is the Excel
  workbook + base-R figures + a pandoc `.docx`. So: (a) *v1.0-aligned* — a base-R habitat-map figure
  (`Rscript docs/figures/make_habitat_map.R`) plus a **version-stamped block in the workbook
  Meta / Coefficients sheet** recording map / classifier version + accuracy; (b) *v1.1 (new scope,
  already on the backlog)* — an optional `leaflet` / `tmap` interactive map or a Shiny monitoring
  dashboard. This is flagged as new capability, not an extension of anything existing.
- **Change detection & long-term monitoring.** Leverage the temporal depth of remote sensing for the
  monitoring programme: a **baseline** classification at the *prediction* stage, then **periodic
  re-classification** (annual Sentinel-2 composites; repeat UAV / LiDAR at intervals) to track
  **realized severity**, **recovery** (feeds `recovery_yr` / `residual_severity`), and **offset
  maturation** (feeds `maturation_yr` / `persistence_yr`) — closing the loop on the *verification*
  lifecycle stage (`PLAN.md` §3). Methods: accuracy-aware post-classification comparison, change-vector
  analysis / spectral trend, **LiDAR DEM-of-Difference** for morphology and bank change, and riparian
  NDVI / CHM trend. Report every change *with* its uncertainty; do not over-read class flips inside the
  error band.

---

## 8. Reproducibility, metadata, uncertainty, and regulatory alignment

- **Reproducibility** — mirror the coefficient-library discipline exactly:
  `data-raw/build_habitat_classifier.R` rebuilds the model and map from staged inputs; every output
  carries a **`classifier_version`** attribute; ship an `inst/extdata/hq_classifier_manifest.csv`
  (classifier version, training-data provenance, feature list, hyperparameters, accuracy summary) plus
  a sources register; keep heavy RS / ML dependencies under **`Suggests`** or an isolated `data-raw`
  stage (never hard `Imports`); pin the environment via **renv**; keep primary imagery, LiDAR, and
  model artifacts in **`data-raw/` out of git** and **extend `.gitignore`** for
  `.las` / `.laz` / `.img` / `.jp2` / `.nc` / `.vrt` / `.rds` / `.onnx` (`.tif` is already covered);
  ensure everything survives the 5-way R-CMD-check CI matrix with `skip_if_not_installed()` guards.
- **Metadata** — FAIR plus **BC RISC / TEM** map-unit definition, attribute coding, and lineage
  metadata (ISO 19115): sensor sources, acquisition dates, processing baselines, CRS, GSD, classifier
  version, and a reference to the accuracy report.
- **Uncertainty** — grade every class `sourced` / `calibrated` / `provisional`; pair every map with the
  area-adjusted accuracy + spatial-CV report; and **propagate classification uncertainty into the
  engine by wiring it into the already-specified-but-unbuilt M3 range propagation (t36)** — a
  condition-tier confidence interval becomes a quality range becomes an HU·yr range — rather than a
  bolt-on Monte Carlo. Add a new `docs/methods.md` §9 limitation bullet and a `hq_sweep_*`-style
  sensitivity sweep for classification error. Always report it in the context that **coefficient
  uncertainty dominates (~80 %)**.
- **Regulatory alignment** — the metric stays **HU·yr + a 3 % DSAY companion over the 100-year
  horizon**. Statutory / policy anchors: *Fisheries Act* **s. 35** (HADD), in force 28 Aug 2019; DFO
  **Fish and Fish Habitat Protection Program** + **Policy Statement (2019)** [A1]; **Authorizations
  Regulations SOR/2019-286** [A2]; **Offsetting Policy** [A4] + the Interim Fish Habitat Banks policy
  (2021); **Pathways of Effects** [A3] for the severity term; and DFO **area-based / HEAT / HSI-WUA**
  metrics (CSAS) as cross-checks. Note explicitly: **DFO publishes no dedicated remote-sensing
  map-accuracy standard**, so defensibility rests on the combination of **Olofsson / Pontius good
  practice** (§6) and **BC RISC / TEM** map-unit standards. Carry the calibration caveat on any
  DFO-facing output (methods.md §9).

---

## 9. Tooling and architecture

**R-authoritative core + optional Earth-Engine front-end.** Core in R: `sf` / `terra` / `stars`
(raster), `lidR` / `whitebox` (LiDAR), `rstac` / `gdalcubes` (datacubes), `ranger` or `tidymodels`
(Random Forest), `exactextractr` (zonal statistics). An **optional Google Earth Engine** front-end
(via `rgee` / Python) handles cloud-scale T1 preprocessing and feature extraction — pin asset
snapshots for provenance. Heavy dependencies are quarantined to `Suggests` / a `data-raw` stage to
protect the lean 4-`Imports` ethos; classification, version-stamping, integration, and the engine stay
in R. Reconcile the `DESCRIPTION` floor (`R ≥ 4.1.0`) against the `renv` pin (R 4.6.0) deliberately.

**Proposed file layout:** `R/rs_classify.R` (+ helpers) · `data-raw/build_habitat_classifier.R` ·
`inst/extdata/hq_classifier_manifest.csv` · `docs/remote-sensing-habitat-classification-plan.md` (this
file) → `methods.md` §4.5 · `tests/testthat/test-rs-classify.R` (skip-guarded, synthetic fixtures).

---

## 10. Phased roadmap (pilot-first) — maps to tracker M8 (t73–t79)

| Phase | Tracker | Work | Deliverable |
| --- | --- | --- | --- |
| **0 — Scoping** | t73 | confirm AOI / watersheds & target classes; **data-availability matrix** (LidarBC tile coverage, UAV / green-LiDAR feasibility & budget); inventory existing FHAP / RISC / TEM training data; regulatory metadata requirements | scoping note + data-availability matrix |
| **1 — Data & preprocessing** | t74 | assemble the T1 datacube in EPSG:3005; run the §3 pipeline; water / channel mask; QA | analysis-ready datacube + provenance log |
| **2 — Features + OBIA** | t75 | compute the §4 features; SNIC / multiresolution segmentation | feature stack + object layer |
| **3 — Classification** | t76 | curate labels; two-stage RF (type → condition); per-object probabilities | classified `sf` layer v0.1 + model |
| **4 — Accuracy + uncertainty** | t77 | §6 in full | accuracy report (md → pandoc) + uncertainty products |
| **5 — Engine integration** | t78 | wire `sf` → `hq_reaches_from_sf()`; methods.md §4.5 + method switch (t47); version-stamp + manifest + sources; base-R map figure + workbook block; `.gitignore` + tests | end-to-end RS→HADD run on the pilot footprint; PR |
| **6 — Change detection + monitoring** *(v1.1)* | t79 | baseline + periodic re-classification; LiDAR DoD; offset / recovery tracking wired to the engine terms; optional `leaflet` / `tmap` or Shiny | monitoring cadence + change-detection SOP |

**Run Phases 0–5 on a single footprint** (the Blackwater Creek worked-example area) before
operationalizing — matching the M6 internal-pilot ethos.

---

## 11. Risks and mitigations

| Risk | Mitigation |
| --- | --- |
| Sub-pixel mesohabitat in small streams | UAV / green-LiDAR tier; field validation; honest scope limits |
| BC cloud / turbidity / high-flow windows | seasonal low-flow compositing; UAV on demand |
| No green-LiDAR / UAV budget | degrade gracefully to riparian + planform + coarse type; document reduced scope |
| Training-data scarcity | OBIA + RF sample-efficiency; reuse FHAP / RISC / TEM; active learning |
| Spatial autocorrelation inflating accuracy | mandatory spatial-block CV |
| GEE-cloud / heavy-dependency reproducibility | pin asset snapshots; quarantine deps; renv; CI |
| Classification error ≪ dominant coefficient uncertainty | set expectations; propagate via M3; sensitivity sweep |
| No DFO RS-accuracy standard | anchor to Olofsson / Pontius + BC RISC / TEM; area-adjusted + spatial-CV reporting |

---

## 12. References

Belgiu, M. & Draguţ, L. (2016) *Random forest in remote sensing: a review.* ISPRS J. Photogramm.
Remote Sens. 114:24–31 · Ho, L. et al. (2022) *Machine learning applied to river research.* Methods
Ecol. Evol. · McFeeters, S. (1996) NDWI · Xu, H. (2006) MNDWI · Olofsson, P. et al. (2014) *Good
practices for estimating area and assessing accuracy of land change.* Remote Sens. Environ. 148:42–57
· Pontius, R. & Millones, M. (2011) *Death to kappa.* Int. J. Remote Sens. 32:4407–4429 · Roberts, D.
et al. (2017) & Valavi, R. et al. (2019) blockCV · Ploton, P. et al. (2020) Nat. Commun. · Meyer, H. &
Pebesma, E. (2021) *Area of applicability.* Methods Ecol. Evol.

**Data portals:** LidarBC · GeoBC / WIMSI imagery · BC Freshwater Atlas · BC Data Catalogue ·
Copernicus Data Space · USGS EarthExplorer · NASA HLS. **DFO:** Fisheries Act s. 35 · Fish and Fish
Habitat Protection Program · Policy Statement (2019) · Offsetting Policy · HEAT (CSAS).

Full URLs are maintained in the M8 sources register (to be built with the classifier manifest,
Phase 5).

---

## Reproducibility

This document is hand-written Markdown; the Word render is a generated artifact kept out of git:

```sh
pandoc docs/remote-sensing-habitat-classification-plan.md \
  -o docs/remote-sensing-habitat-classification-plan.docx --resource-path=docs
```
