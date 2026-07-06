# Remote-Sensing Habitat Classification — Phase 0 Scoping Note

**Status:** **Draft for review (M8 · t73).** This is the Phase 0 deliverable named in
`docs/remote-sensing-habitat-classification-plan.md` §10 — the scoping note plus data-availability
matrix that must close before Phase 1 (data acquisition) begins. Cells marked **`[CONFIRM]`** need
input from the project team; everything else is settled from the plan, the locked coefficient
library, and the M8 web research. Nothing here commits spend or acquires data — it fixes scope and
surfaces the go/no-go decisions.

**Scope reminder:** M8 is post-v1.0. This note does not change the engine or the v1.0 deliverables;
it prepares an optional, remotely-sensed feeder for the existing `hq_reaches_from_sf()` → `calc_hadd()`
path.

---

## 1. Purpose & exit criteria

Phase 0 answers five questions and produces one table. Phase 1 does not start until each row of the
**decision register (§8)** is closed.

1. **Where** — the area of interest and the reaches in scope (§2).
2. **What** — the target class scheme the classifier must predict (§3).
3. **With what data** — the data-availability matrix (§4) and the acquisition-tier decision (§5).
4. **Trained on what** — the field-data inventory for labels and accuracy (§6).
5. **To what standard** — the regulatory / metadata requirements the output must satisfy (§7).

---

## 2. Area of interest (AOI)

| Item | Value |
| --- | --- |
| Regional context | Central-interior BC, Nechako Plateau, ~53–54° N — the Blackwater / West Road River watershed (salmonid-bearing freshwater lotic). |
| Impacted reaches | **`[CONFIRM]`** — list the watercourses / reach IDs in the project's HADD impact footprint (from the project GIS / EA). These are the priority T2 (high-resolution) sites. |
| Offset reaches | **`[CONFIRM]`** — offset / restoration sites to be monitored for uplift and maturation. |
| Analysis extent | Impact + offset footprints buffered to include the contributing riparian corridor and the local stream network (BC Freshwater Atlas). **`[CONFIRM]`** buffer width. |
| Working CRS | **EPSG:3005 (BC Albers, metres)** — matches `R/gis.R` and provincial data; all layers reproject to this. |
| First pilot footprint | The **Blackwater Creek worked-example** reach (per the plan's pilot-first approach) before any operational rollout. |

---

## 3. Target class scheme

The classifier predicts the two keys the engine already consumes (`hq_quality_categorical()` →
`quality = base × condition`). Both come straight from the locked v1.0 library — **no new class
vocabulary is invented.**

**Axis A — mesohabitat type** (12 locked classes; the classifier must emit these exact labels):

| Group | Classes (base value) |
| --- | --- |
| Fast-turbulent | `riffle` (0.45), `rapid_cascade` (0.35) |
| Fast-non-turbulent | `run` (0.50), `glide` (0.50) |
| Slow / pool | `scour_pool` (0.85), `plunge_pool` (0.75), `dammed_pool` (0.60), `backwater` (0.70) |
| Off-channel | `side_channel` (1.00), `groundwater_channel` (0.90 *·provisional*), `beaver_pond` (0.80), `spawning_gravels` (0.75 *·provisional*) |

**Axis B — condition tier:** `High` 1.00 · `Moderate` 0.65 · `Low` 0.35 · `Negligible` 0.10.

**Scoping decisions:**
- **Class subset `[CONFIRM]`** — small headwater streams will realistically contain a subset (e.g.
  riffle/run/glide/pool/side-channel). Map the full 12 or a project-relevant subset? A subset with a
  documented "not-observed" list is more defensible than forcing rare classes.
- **Provisional classes** — `groundwater_channel` and `spawning_gravels` carry no published value
  basis. If present in the AOI they inherit the library's provisional caveat; flag any reach mapped to
  them for field confirmation.
- **Target species context** — the v1.0 salmonid default set (Chinook, Coho, Steelhead/Rainbow,
  Sockeye, Chum, Pink, Coastal cutthroat, Bull trout, Dolly Varden, Mountain whitefish) frames which
  attributes (depth, velocity, substrate, cover, temperature) matter most for the condition axis.

---

## 4. Data-availability matrix

Free/open sources are confirmed available; the **coverage and currency of LidarBC and any T2
acquisition are the load-bearing `[CONFIRM]` cells.**

| Source | Tier | Measures | Resolution / revisit | Availability over AOI | Cost | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Sentinel-2 (L2A) | T1 | water extent, turbidity, chl-a, riparian | 10–20 m / ~5 d | Global — **available** | Free | ✅ Ready |
| Landsat 8/9 (L2 + thermal) | T1 | as above + surface temperature; long archive | 30 m / 15 m thermal | Global — **available** | Free | ✅ Ready |
| ICESat-2 (ATL13) | T1 | water-surface elevation/slope | ~25 m footprints, sparse | Polar orbit — **available** | Free | ✅ Ready |
| BC Freshwater Atlas | T1 | authoritative stream network / watersheds | 1:20 000 | Province-wide — **available** | Free | ✅ Ready |
| LidarBC (airborne topo-LiDAR) | T1 | DTM, CHM, channel/floodplain morphology | sub-metre | **`[CONFIRM]` tile coverage for the AOI** | Free where flown | ⚠️ Check |
| BC orthophoto / TEM-SEI | T1 | context, existing ecosystem polygons | varies | **`[CONFIRM]` currency / coverage** | Free | ⚠️ Check |
| PlanetScope | T1+ | small side-channels, ~daily change | ~3 m / daily | Available — **commercial in BC** (NICFI is tropics-only) | \$ | ⚪ Optional |
| UAV (RGB/multispec/thermal + SfM) | T2 | mesohabitat units, substrate, refugia, micro-bathymetry | cm / on-demand | Acquisition — **`[CONFIRM]` feasibility** | \$\$ | ⚪ Decision (§5) |
| Green (topo-bathymetric) LiDAR | T2 | seamless channel morphology, depth, grain-size | sub-metre | Acquisition — **`[CONFIRM]` vendor/budget** | \$\$\$ | ⚪ Decision (§5) |
| Hyperspectral (EnMAP/PRISMA/DESIS) | T2 | chl-a, TSM/CDOM, fine substrate | ~30 m spaceborne | Tasking / archive — **`[CONFIRM]`** | Free–\$\$ | ⚪ Optional |

> **Immediate Phase-0 action:** query the [LidarBC portal](https://lidar.gov.bc.ca/) for tile
> coverage over the confirmed AOI. LidarBC coverage vs a gap is the single biggest branch point — it
> decides whether channel-morphology (and therefore mesohabitat *type*) is available from free data or
> must come from paid T2 acquisition.

---

## 5. Acquisition-tier decision (the Phase-0 go/no-go)

What can be *defensibly* mapped depends on which tier is funded. This is the key budget decision.

| Option | Data | What it can defensibly map | What it cannot | Indicative effort |
| --- | --- | --- | --- | --- |
| **T1 only** | Free satellite + LidarBC (if present) | Riparian condition, water extent/turbidity/temperature, **channel planform & morphology where LidarBC exists**, coarse type on larger channels; change detection | Instream mesohabitat *type* in small streams (sub-pixel), substrate, embeddedness, bathymetry | Low — desktop only |
| **T1 + targeted T2** | + UAV (and/or green LiDAR) on impact/offset footprints | The above **plus** instream mesohabitat type, substrate-in-clear-water, micro-bathymetry, thermal refugia on the priority reaches | Fine substrate under turbid/deep water (still partly field) | Med–High — field mobilization |

**Recommendation:** **T1 + targeted T2 on the impact and offset footprints only.** T1 alone cannot
resolve instream mesohabitat type in the small BC streams likely dominating the AOI (sub-pixel for
Sentinel-2), which is half the engine's quality signal. Reserving T2 for the footprints (not the whole
watershed) keeps mobilization proportionate to where the HADD numbers are actually computed.
**`[CONFIRM]` budget/appetite for one UAV (± green-LiDAR) campaign.** If T2 is unfunded, the pipeline
degrades gracefully to riparian + planform + coarse-type with the scope limit stated up front.

---

## 6. Training-data & reference inventory

OBIA + Random Forest is sample-efficient, but it still needs field-verified labels for training **and**
an independent probability sample for accuracy (§7). Inventory what exists before assuming new survey
effort.

| Source | Use | Present? |
| --- | --- | --- |
| Existing FHAP / RISC reconnaissance surveys of AOI reaches | Type + condition labels | **`[CONFIRM]`** |
| Prior habitat mapping / EA baseline for the project | Labels + validation | **`[CONFIRM]`** |
| Provincial TEM / SEI polygons | Riparian/context labels | **`[CONFIRM]`** |
| UAV photo-interpretation (if T2 flown) | Dense object labels | Contingent on §5 |
| New targeted field verification | Fill class/condition gaps | Plan if inventory is thin |

**Rule of thumb `[CONFIRM]` with the team:** aim for a workable minimum of labelled objects per class
for training, **plus a separate stratified reference sample** sized per Olofsson et al. (2014) for the
accuracy assessment — the two must not overlap. If a class is too rare to sample, document it as
map-but-do-not-report or fold it into its group.

---

## 7. Regulatory & metadata requirements

The classified layer must arrive "audit-ready." No new standard is invented — it inherits the
project's existing discipline.

- **Map-unit & attribute standards** — conform to **BC RISC / TEM** map-unit definition and attribute
  coding so the polygons read as standard provincial habitat mapping.
- **Lineage metadata (ISO 19115)** — record sensor sources, acquisition dates, processing baselines,
  CRS (EPSG:3005), GSD, the `classifier_version`, and a pointer to the accuracy report on every layer.
- **Accuracy reporting** — area-adjusted estimates with confidence intervals (Olofsson 2014),
  quantity/allocation disagreement (Pontius & Millones 2011), and spatial-block cross-validation. **DFO
  publishes no dedicated remote-sensing map-accuracy standard**, so this good-practice combination *is*
  the defensibility basis — state it explicitly.
- **Provenance grading** — grade classes `sourced` / `calibrated` / `provisional` and carry the
  calibration caveat on any DFO-facing output, exactly like the coefficient library.
- **Version-of-record** — the map, model, and training set are version-stamped and rebuildable
  (`data-raw/build_habitat_classifier.R`), so a submitted project pins to a fixed classifier version.

---

## 8. Decision register (Phase 0 → Phase 1 gate)

| # | Decision | Owner | Status |
| --- | --- | --- | --- |
| D0-1 | AOI reaches (impact + offset) confirmed and delivered as footprint GIS | Project team | `[OPEN]` |
| D0-2 | Class subset to map (full 12 vs project subset) agreed | Analyst + team | `[OPEN]` |
| D0-3 | LidarBC coverage over AOI checked (present / gap) | Analyst | `[OPEN]` |
| D0-4 | Acquisition tier funded (T1 only vs T1 + targeted T2) — §5 | Project team | `[OPEN]` |
| D0-5 | Existing FHAP/RISC/TEM training data inventoried & obtained | Analyst + team | `[OPEN]` |
| D0-6 | Reference-sample design & label budget agreed | Analyst | `[OPEN]` |
| D0-7 | Metadata/accuracy standard (§7) confirmed with the DFO-submission lead | Project lead | `[OPEN]` |

When all rows are `[CLOSED]`, mark **t73 complete** and open Phase 1 (t74).

---

## 9. Risks surfaced in scoping

| Risk | Trigger | Phase-0 response |
| --- | --- | --- |
| LidarBC gap over AOI | D0-3 = gap | Fund green-LiDAR (T2) or accept reduced type mapping; record in scope |
| No T2 budget | D0-4 = T1 only | Degrade to riparian + planform + coarse type; state the limit up front |
| Thin training data | D0-5 sparse | Budget targeted field verification; lean on OBIA + RF sample-efficiency |
| Rare classes unsampleable | D0-2 / D0-6 | Fold into group or map-but-do-not-report |
| Over-claiming precision | any | Anchor on the plan's humility note — coefficient uncertainty already ~80 % of the result swing |

---

## 10. Inputs needed from the project team

To finalize this note and open Phase 1, please provide:

1. **AOI footprint GIS** — impacted and offset reaches (D0-1).
2. **Acquisition-tier decision** — budget for a targeted UAV (± green-LiDAR) campaign, or T1-only (D0-4).
3. **Existing field data** — any FHAP / RISC / TEM surveys or EA baseline habitat mapping for the AOI (D0-5).
4. **Class-scope preference** — map all 12 mesohabitat types or a documented subset (D0-2).

Once these land, I can close the decision register, fill the `[CONFIRM]` cells, and cut the Phase 1
data-assembly plan.

---

## Reproducibility

Hand-written Markdown; the Word render is a generated, git-ignored artifact:

```sh
pandoc docs/remote-sensing-phase0-scoping.md \
  -o docs/remote-sensing-phase0-scoping.docx --resource-path=docs
```
