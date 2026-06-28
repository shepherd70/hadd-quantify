# Candidate Productivity Coefficients (M1 → M2 seed)

**Status:** Draft seed for M2 (tracker **t08** candidate list, **t09** provenance). Created in
M1 scoping, alongside `docs/severity-mapping.md`. **No coefficient values are entered yet** — this
artifact enumerates the species × habitat × life-stage combinations in scope, identifies the
source for each, sets the normalization plan, and flags the gaps that must close before the
library can be built. Every value cell reads `TBD — [source]` by design; **do not treat any
number here as sourced.** Numeric extraction and the locked table are M2 (t18/t19/t26).

Citations [B1]–[B6] refer to `docs/literature-review.md`.

## 1. What this list is for

Per `methods.md` §2–§3, productivity enters the metric not as an absolute rate but as a
**dimensionless relative weight `P_rel`** (reference habitat = 1.0), obtained by normalizing
absolute production-to-biomass (P/B) productivity to a reference habitat. This list is the bridge
from the P/B literature [B1, B2] to that `P_rel` column: it names the habitat types that will
carry `P_rel`, the species and life-stages whose production defines each type's value, and the
source that supplies each number. Two tables result:

- the **candidate coefficient matrix** (§4) — which `P_rel` rows we need and where each comes from;
- the **provenance table** (§6, task t09) — the citation / method / region trail per source.

## 2. Scope (v1.0)

- **Habitat:** Pacific freshwater **lotic** (streams and rivers). Lentic, wetland, estuarine, and
  marine habitats, and non-Pacific regional sets, are deferred to v1.1 (per `PLAN.md`).
- **Guild:** salmonid-default. The v1.0 default set is the principal BC/Pacific salmonids;
  non-salmonid lotic species (e.g. sculpins, dace, suckers, lamprey) are acknowledged but deferred.

### 2.1 Default species set

| Common name | Scientific name | Form | Primary lotic life-stages | Note for lotic weighting |
|---|---|---|---|---|
| Chinook salmon | *Oncorhynchus tshawytscha* | Anadromous | Spawn, incubate, fry/juvenile rear | Stream-type (yearling) rears in-stream; ocean-type rears months |
| Coho salmon | *Oncorhynchus kisutch* | Anadromous | Spawn, incubate, **extended rear (~1 yr+)** | Strong pool / off-channel rearing — a key driver of lotic `P_rel` |
| Steelhead / Rainbow trout | *Oncorhynchus mykiss* | Anadromous / resident | Spawn, incubate, **rear 1–3 yr** | Extended in-stream rearing across mesohabitats |
| Sockeye salmon | *Oncorhynchus nerka* | Anadromous | Spawn, incubate, brief fry migration | Rears in nursery **lakes** (lentic) — lotic use is mainly spawn/incubate |
| Chum salmon | *Oncorhynchus keta* | Anadromous | Spawn, incubate | Fry emigrate near-immediately — weights spawning/incubation habitat |
| Pink salmon | *Oncorhynchus gorbuscha* | Anadromous | Spawn, incubate | As chum: minimal freshwater rearing |
| Coastal cutthroat trout | *Oncorhynchus clarkii clarkii* | Resident / fluvial | Year-round | Resident lotic use across stages |
| Bull trout | *Salvelinus confluentus* | Resident / fluvial | Year-round | Cold-water; rearing + holding |
| Dolly Varden | *Salvelinus malma* | Resident / anadromous | Year-round | Rearing + holding |
| Mountain whitefish | *Prosopium williamsoni* | Resident | Year-round | Non-salmon salmonid; broad lotic use |

**Implication for weighting.** Rearing-intensive species (coho, steelhead, stream-type chinook,
and the resident chars/trout) are what make a *rearing* habitat type productive; the
spawn-and-leave species (pink, chum, and lotic sockeye) weight *spawning/incubation* habitat. The
`P_rel` of a habitat type therefore depends on which species/life-stages use it — captured in §4.

### 2.2 Life stages (freshwater lotic)

Spawning · egg incubation (intragravel) · alevin → emergence · fry · juvenile rearing (parr; 0+/1+)
· smolt out-migration · adult holding / migration. P/B is a population/annual production:biomass
ratio; **life stage enters the weighting through which habitat type each stage occupies and the
production attributable there**, not as a separate multiplier.

### 2.3 Habitat types (mesohabitat units → the `P_rel` rows)

The `P_rel` rows are habitat *types*. Candidate set, from the standard lotic mesohabitat hierarchy
(the specific published classification to adopt **and cite** is an open question, §7):

- **Fast-turbulent:** riffle, rapid, cascade
- **Fast-non-turbulent:** run, glide
- **Slow / pool:** scour pool, plunge pool, dammed pool, backwater
- **Off-channel:** side-channel, groundwater-fed channel, beaver pond / complex

One type is designated the **normalization reference** (`P_rel = 1.0`) in M2; `methods.md` §3 notes
the between-type ratios — and every comparative result — are invariant to which is chosen.
Candidate reference: a productive juvenile-rearing unit (low-gradient side-channel or pool–riffle
rearing). **TBD — M2.**

## 3. How a `P_rel` is derived (normalization plan)

**Decision (v0.3, t17):** `P_rel` is derived as a **relative habitat-suitability/capacity weight
between habitat types**, not from absolute biomass density. This is viable because the metric needs
only *relative* between-type weights, and it sidesteps the missing-biomass-density gap (§7).

```
P_rel(type) = capacity(type, at reference condition) / capacity(reference type)
```

where `capacity(type)` is the type's intrinsic productive suitability/capacity at reference
condition — drawn from the same suitability science as the HSI quality method (`methods.md` §4),
expressed *between types*. **Orthogonality with Quality must be preserved** (`methods.md` §2):
`P_rel` is the *type's* capacity at reference condition (between-type); Quality is *this reach's*
condition relative to its type's reference (within-type). The two use related suitability inputs
but are computed on different axes and must not double-count.

The Habitat Productivity Index of Randall & Minns (2000) [B1], `HPI = Σ_species (B × P/B)`, remains
the **conceptual backstop and cross-check**: where biomass-density `B` data exist for a habitat
type, the suitability-based `P_rel` can be checked against an HPI-derived ratio. Randall (2002) [B2]
P/B and the [B1] framing also back the optional production readout (`methods.md` §2). Each input is
stored with its uncertainty and propagated per `methods.md` §3 (M3 helpers).

## 4. Candidate coefficient matrix (values TBD — M2)

One row per habitat type; columns name the inputs and their sources. **All `P/B`, `B`, and `P_rel`
cells are placeholders to be populated in M2 (t18)** — nothing below is a sourced value. **Per the
v0.3 decision (§3), `P_rel` is set from relative habitat suitability/capacity; the `P/B` and `B`
columns below are retained as the HPI cross-check inputs, not the primary `P_rel` basis.**

| Habitat type | Primary species/life-stage use | `P/B` basis | abs `P/B` | `B` basis | Ref? | `P_rel` | Uncertainty basis | Citation |
|---|---|---|---|---|---|---|---|---|
| Riffle | Fry, parr rearing; invertebrate production | [B2] allometric | TBD | TBD §7 | — | TBD | range from [B2] method | [B1][B2] |
| Rapid / cascade | Limited rearing; passage | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Run | Parr rearing, holding | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Glide | Rearing, transition | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Scour pool | Coho/steelhead rearing, holding | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Plunge pool | Rearing, holding | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Dammed pool | Rearing | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Backwater | Fry rearing, refuge | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Side-channel | Coho rearing, spawning (candidate **reference**) | [B2] | TBD | TBD §7 | **cand.** | **1.0?** | range | [B1][B2] |
| Groundwater-fed channel | Spawning, thermal refuge, rearing | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Beaver pond / complex | Coho rearing | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |
| Spawning gravels (riffle/pool-tail) | Spawning, incubation (all species) | [B2] | TBD | TBD §7 | — | TBD | range | [B1][B2] |

## 5. Sourcing notes (decisions to confirm)

- **Eastern vs. Pacific — do not transplant [B1] species values.** Randall & Minns (2000) [B1]
  derived species-specific `P/B` for **79 eastern-Canada** freshwater species. The tool's scope is
  **Pacific**. Use [B1] for the HPI *framework and method*; do **not** carry its eastern species'
  `P/B` onto Pacific salmonids without explicit justification.
- **[B2] is the workhorse for Pacific salmonid `P/B`.** Randall (2002) [B2] is an allometric
  `P/B`-from-size method for **salmonids**, region-general — the defensible route to Pacific
  salmonid `P/B` from size-at-life-stage.
- **CSAS framework support [B5, B6].** Bradford et al. (CSAS 2013/067) [B6] and Tupper de Kerckhove
  (CSAS 2014/108) [B5] frame which productivity indicators DFO accepts — use to sanity-check
  defensibility, **not** as `P/B` value sources.

## 6. Provenance table (t09) — schema + seed

Schema for the per-coefficient provenance trail (one row per source-to-coefficient link in the
locked library):

| Source | Full citation | Supplies | Table/fig/page | Method | Region | Year | Native units | Uncertainty basis | Status |
|---|---|---|---|---|---|---|---|---|---|
| [B1] | Randall & Minns 2000, CJFAS 57(8):1657–1667 | HPI framework; eastern `P/B` (method only) | TBD | Allometry (weight-at-maturity, life expectancy); HPI = Σ B×P/B | Eastern Canada | 2000 | yr⁻¹ (P/B) | TBD | primary |
| [B2] | Randall 2002, Ecol. Freshw. Fish 11(3):196–202 | Salmonid `P/B` from size | TBD | Allometry from fish size | General (salmonid) | 2002 | yr⁻¹ (P/B) | TBD | primary |
| [B3] | Minns et al. 2011, CJFAS 68(12):2204–2227 | Estimator-choice defensibility | n/a | Review | Canada | 2011 | — | — | supporting |
| [B5] | Tupper de Kerckhove 2015, CSAS 2014/108 | Indicator defensibility (DFO) | n/a | CSAS review | National | 2015 | — | — | supporting |
| [B6] | Bradford et al., CSAS 2013/067 | Productivity-assessment framework (DFO) | TBD | CSAS framework | Pacific | TBD | — | — | supporting |

Table/page cells stay `TBD` until M2 numeric extraction; [B6] year/pagination still pending per
`literature-review.md`.

## 7. Gaps & open questions (resolve before M2 locks the library)

1. **Biomass density `B` — RESOLVED (v0.3, t17).** Chose option (b): `P_rel` is derived as a
   relative habitat-suitability/capacity surrogate (§3), so absolute `B` is no longer required; the
   HPI `Σ(B × P/B)` is retained only as a cross-check where `B` data exist. **Carry-through:** keep
   `P_rel` strictly between-type to preserve orthogonality with Quality, and reuse the HSI
   suitability curves (t23) as the shared input.
2. **Habitat classification + citation** — which published mesohabitat classification to adopt and
   cite as the `P_rel` row set (the §2.3 list is a working set, not yet anchored to a source).
3. **Focal species vs. community** — weight `P_rel` by a single per-reach focal salmonid (simplest,
   defensible) or a community sum (HPI as written in [B1])? Interacts with how Quality/HSI is scored.
4. **Life-stage periodicity** — production is annual; if a stage uses a habitat only seasonally,
   does the weight pro-rate by occupancy, or is annual `P/B` sufficient?
5. **Reference-habitat choice** — which type is fixed at `P_rel = 1.0` (interpretation only, per
   §3, but should be a well-characterized, data-rich type).
6. **Marine-derived nutrients** — salmon carcasses subsidize lotic productivity; in scope for
   `P_rel`, or explicitly excluded as a v1.0 simplification?
