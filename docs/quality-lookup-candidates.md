# Candidate Quality-Scoring Lookups & Provenance (M1 → M2 seed)

**Status:** Draft seed for M2 (tracker **t08** candidate list, **t09** provenance; feeds
**t18/t21/t23/t26**). **No lookup values are entered yet** — this artifact enumerates the habitat
types, species, and life-stages in scope for the three `Quality` methods, identifies the source for
each, and flags the gaps that must close before the library can be built. Numeric extraction and the
locked tables are M2. Recovered and reconciled from the closed PR #5 scoping work.

Citations [B1]–[B6] refer to `docs/literature-review.md`.

## 1. What this list is for

`methods.md` §4 defines **Quality** (0–1 habitat suitability) via three interchangeable methods:
BC FHAP (§4.1), categorical tiers (§4.2, the proposed v1.0 default — see
`docs/quality-categorical-tiers.md`), and composite HSI (§4.3). This list is the source inventory for
those lookups: it names the habitat types and species/life-stages the HSI and FHAP methods must
cover, and the citation trail per source (the t09 provenance table, §5).

> **Note (D1 resolved — metric structure).** `methods.md` §10 resolved D1 in favour of the **4-term**
> metric with `Quality` as an **absolute cross-type value** — no separate `P_rel` term. The between-type
> productivity weight the closed PR #5 proposed is **out of scope**; the [B1]/[B2] P/B literature is
> retained as **background only**. D1 does, however, require the categorical and FHAP methods to carry
> a **habitat-type base value** (`Quality = type_base × condition`), so this list adds that base-value
> table as an M2 build target (§3). Under the HSI method the type value is already captured by the
> species-specific suitability curve, so no separate base-value applies there.

## 2. Scope (v1.0)

- **Habitat:** Pacific freshwater **lotic** (streams and rivers). Lentic, wetland, estuarine, and
  marine habitats, and non-Pacific regional sets, are deferred to v1.1 (per `PLAN.md`).
- **Guild:** salmonid-default. The v1.0 default set is the principal BC/Pacific salmonids;
  non-salmonid lotic species (e.g. sculpins, dace, suckers, lamprey) are acknowledged but deferred.

### 2.1 Default species set (for HSI suitability curves, §4.3)

| Common name | Scientific name | Form | Primary lotic life-stages |
|---|---|---|---|
| Chinook salmon | *Oncorhynchus tshawytscha* | Anadromous | Spawn, incubate, fry/juvenile rear |
| Coho salmon | *Oncorhynchus kisutch* | Anadromous | Spawn, incubate, extended rear (~1 yr+) |
| Steelhead / Rainbow trout | *Oncorhynchus mykiss* | Anadromous / resident | Spawn, incubate, rear 1–3 yr |
| Sockeye salmon | *Oncorhynchus nerka* | Anadromous | Spawn, incubate, brief fry migration |
| Chum salmon | *Oncorhynchus keta* | Anadromous | Spawn, incubate |
| Pink salmon | *Oncorhynchus gorbuscha* | Anadromous | Spawn, incubate |
| Coastal cutthroat trout | *Oncorhynchus clarkii clarkii* | Resident / fluvial | Year-round |
| Bull trout | *Salvelinus confluentus* | Resident / fluvial | Year-round (cold-water; rearing + holding) |
| Dolly Varden | *Salvelinus malma* | Resident / anadromous | Year-round (rearing + holding) |
| Mountain whitefish | *Prosopium williamsoni* | Resident | Year-round (broad lotic use) |

### 2.2 Life stages (freshwater lotic)

Spawning · egg incubation (intragravel) · alevin → emergence · fry · juvenile rearing (parr; 0+/1+)
· smolt out-migration · adult holding / migration. For the HSI method, each governing life-stage
contributes a suitability-index curve per governing variable (depth, velocity, substrate, cover,
temperature); the composite (geometric mean) is `Quality` (§4.3).

### 2.3 Habitat types (lotic mesohabitat units)

Candidate set, from the standard lotic mesohabitat hierarchy (the specific published classification
to adopt **and cite** is an open question, §6):

- **Fast-turbulent:** riffle, rapid, cascade
- **Fast-non-turbulent:** run, glide
- **Slow / pool:** scour pool, plunge pool, dammed pool, backwater
- **Off-channel:** side-channel, groundwater-fed channel, beaver pond / complex

These are the units an assessor scores condition against (categorical tiers / FHAP) or parameterizes
suitability curves for (HSI).

## 3. Method-by-method lookup needs (M2 build targets)

| Method | Lookup to build | Source lineage | Tracker |
|---|---|---|---|
| **Habitat-type base value** (D1) | 0–1 base value per lotic mesohabitat type (§2.3), reference type = 1.0; multiplies the condition score for the categorical and FHAP methods | habitat-suitability / capacity science; cross-check vs. HPI where B data exist | t18, t23 |
| Categorical tiers (default) | Condition anchors + attribute criteria + aggregation rule (× habitat-type base value) | `quality-categorical-tiers.md`; BC RISC / USFWS HSI lineage | t22, t18 |
| BC FHAP | FHAP composite-rating → [0,1] condition crosswalk (× habitat-type base value) | BC RIC/RISC Fish Habitat Assessment Procedure | t21 |
| Composite HSI | Per-variable SI curves by species × life-stage × governing variable (type value already captured) | USFWS HEP/HSI models [B7]; species-specific BC/Pacific curves | t23 |

## 4. Sourcing notes (decisions to confirm)

- **BC FHAP is carried as not-load-bearing at v1.0** (per `methods.md` §4.1 caveats): it is offered
  for projects with field surveys but the categorical-tier default governs unless FHAP data exist.
- **HSI curves must be Pacific/BC-appropriate.** Prefer published BC/Pacific salmonid SI curves; do
  not transplant non-regional curves without documented justification.
- **CSAS framework support [B5, B6].** Bradford et al. (CSAS 2013/067) [B6] and Tupper de Kerckhove
  (CSAS 2014/108) [B5] frame which habitat/productivity indicators DFO accepts — use to sanity-check
  defensibility of the chosen suitability inputs, **not** as direct value sources.

## 5. Provenance table (t09) — schema + seed

> **Locked into the library (t26).** Every coefficient object carries `provenance_grade`
> (*sourced* / *calibrated* / *provisional*) and a `source` citation resolving to `hq_coefficient_sources`
> (built by `data-raw/build_coefficients.R`); see `docs/coefficient-sourcing-proposal.md` for the
> grades and the [S1]–[S11] citations. The lock research found the sources fix the 0–1 scales,
> endpoints and orderings but not the intermediate values, so those are graded *calibrated* (not
> extracted); `groundwater_channel` and `spawning_gravels` are flagged *provisional*.

Schema for the per-lookup provenance trail (one row per source-to-lookup link in the locked library):

| Source | Full citation | Supplies | Table/fig/page | Method | Region | Year | Native units | Uncertainty basis | Status |
|---|---|---|---|---|---|---|---|---|---|
| [B7] | USFWS HEP / HSI models (ESM 102/103) | HSI suitability-curve framework; HU = area × HSI | TBD | Habitat Evaluation Procedures | US (national) | 1980–81 | dimensionless SI | TBD | primary |
| [B3] | Minns et al. 2011, CJFAS 68(12):2204–2227 | Estimator-choice defensibility; habitat-value surrogate support | n/a | Review | Canada | 2011 | — | — | supporting |
| [B5] | Tupper de Kerckhove 2015, CSAS 2014/108 | Indicator defensibility (DFO) | n/a | CSAS review | National | 2015 | — | — | supporting |
| [B6] | Bradford et al., CSAS 2013/067 (2014) | Productivity/indicator assessment framework (DFO) | TBD | CSAS framework | Pacific | 2014 | — | — | supporting |
| [B1] | Randall & Minns 2000, CJFAS 57(8):1657–1667 | Background: productive-capacity framing (only load-bearing under the §10 P_rel option) | TBD | Allometry / HPI | Eastern Canada | 2000 | yr⁻¹ (P/B) | TBD | background |
| [B2] | Randall 2002, Ecol. Freshw. Fish 11(3):196–202 | Background: salmonid P/B from size (only load-bearing under the §10 P_rel option) | TBD | Allometry from fish size | General (salmonid) | 2002 | yr⁻¹ (P/B) | TBD | background |

Table/page cells stay `TBD` until M2 numeric extraction.

## 6. Gaps & open questions (resolve before M2 locks the library)

1. **Metric structure — RESOLVED (D1, `methods.md` §10):** 4-term model, `Quality` absolute
   cross-type, no `P_rel` term; [B1]/[B2] are background only. **Consequence:** build the
   habitat-type base-value table (§3) and cite its suitability/capacity source in M2.
2. **Habitat classification + citation** — which published mesohabitat classification to adopt and
   cite as the habitat-type row set (the §2.3 list is a working set, not yet anchored to a source);
   this is also the row set for the D1 base-value table.
3. **HSI curve sourcing** — identify the specific published BC/Pacific SI curves per species ×
   life-stage × governing variable; where curves are missing, decide on a documented default.
4. **Focal species vs. community** — score `Quality`/HSI against a single per-reach focal salmonid
   (simplest, defensible) or a community composite?
5. **FHAP crosswalk** — confirm the FHAP composite-rating → [0,1] mapping and whether FHAP is retained
   at v1.0 or deferred.
