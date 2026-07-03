# Categorical Quality Tiers — v1.0 Default Quality Crosswalk (M2 seed)

**Status:** Draft seed for M2 (tracker **t22**, feeds **t18/t26**). The categorical-tier method is
the **v1.0 default** quality-scoring method (`methods.md` §4.2). **Condition anchors below are
ratified as the v1.0 provisional defaults (D3, §10 of methods.md)**; they remain uncited (audit
MAJ-2) pending M2 citation and the M5 sensitivity sweep, where the tighter 1.0 / 0.50 / 0.20 / 0.05
set is a documented variant. Recovered and reconciled from the closed PR #5 M1→M2 scoping work.

Method definitions refer to `docs/methods.md`; citations to `docs/literature-review.md`.

## 1. Purpose and place in the metric

`methods.md` §4 fixes **Quality** as a single, method-independent quantity: the habitat suitability
of a reach on 0–1, read as the fraction of reference-condition habitat value the reach retains
(1.0 = reference condition for the reach). It is the value weight applied to area to form a habitat
unit (HU = Area × Quality; §2). The categorical-tier method is one of three interchangeable
crosswalks onto that scale (§4.2) and the **proposed v1.0 default** — the most transparent and least
data-hungry. The explicit anchor points *are* the entire crosswalk: there is no hidden model between
a tier and its 0–1 value.

> **Note (D1 resolved — metric structure).** `methods.md` §10 resolved D1 in favour of the **4-term**
> metric with `Quality` as an **absolute cross-type value** (no separate `P_rel` term). The tier
> below is therefore a **condition** multiplier that combines with the reach's **habitat-type base
> value** to yield `Quality = type_base × condition` — so a High-condition marginal habitat type
> scores below a High-condition prime type. The type base-value table is an M2 build target
> (`quality-lookup-candidates.md`); this doc specifies the condition axis.

## 2. The condition tiers (v1.0 provisional defaults — D3)

These are **condition** multipliers, applied as `Quality = type_base × condition` (§1 note):

| Tier | Condition multiplier | Condition meaning (fraction of the habitat type's attainable value retained) |
|---|---|---|
| **High** | **1.00** | At or near reference condition for the habitat type; full function |
| **Moderate** | **0.65** | Functional but measurably degraded; some key attributes impaired |
| **Low** | **0.35** | Substantially degraded; most key attributes impaired |
| **Negligible** | **0.10** | Severely degraded; minimal residual function |

These are `main`'s §4.2 values, **ratified as the v1.0 provisional defaults (D3, methods.md §10).**
They remain **uncited** (audit MAJ-2), pending M2 citation and the M5 sensitivity check, where the
tighter 1.0 / 0.50 / 0.20 / 0.05 alternative (steeper decline, near-zero 0.05 floor) is a documented
variant.

## 3. Assignment criteria (how an assessor picks a tier)

A tier is assigned from observable habitat attributes scored against the reach's habitat-type
reference. The crosswalk's defensibility rests on these criteria being explicit and consistently
applied. Candidate attribute set (lotic; to be finalized **and cited** in M2):

| Attribute | High | Moderate | Low | Negligible |
|---|---|---|---|---|
| Riparian condition (shade, integrity) | Intact, native, continuous | Partial / patchy | Sparse / degraded | Absent / armoured |
| Instream cover (LWD, undercut, boulder) | Abundant, complex | Moderate | Sparse | None |
| Bank stability / erosion | Stable | Locally eroding | Widely eroding | Failed / hardened |
| Substrate condition (embeddedness, fines) | Clean, low embeddedness | Some fines | High embeddedness | Smothered / armoured |
| Channel form / complexity | Natural, diverse | Slightly simplified | Simplified | Straightened / uniform |
| Connectivity (lateral, longitudinal) | Unimpeded | Minor constraints | Constrained | Disconnected |
| Flow / thermal regime | Natural | Slightly altered | Altered | Severely altered |

**Aggregation rule (draft).** How attribute scores combine into one tier is itself a convention to
fix and version. Options: (a) lowest-attribute-governs (precautionary); (b) modal tier; (c) mean
mapped to the nearest anchor. Proposal: **document a default rule and let the assessor override with
recorded justification** (per the method-recording requirement, §4.4). Pick the default in M2.

## 4. Recording, comparability, versioning

- The method, the tier assigned per reach, **and the crosswalk version** are recorded on the workbook
  Summary sheet (`methods.md` §4.4), so the choice travels with the submission and is auditable.
- Re-scoring under the other methods (HSI; optional FHAP) feeds the **method-spread report** (§4.4):
  a small spread is evidence the tier choice is robust; a large spread flags reaches that warrant
  justification.
- This crosswalk (anchors + criteria + aggregation rule) is a **version-stamped library object**
  (`methods.md` §8); any change that can move a Quality value bumps the library version.

## 5. Open questions (resolve before M2 locks)

1. **Condition anchors — RESOLVED (D3):** 1.00 / 0.65 / 0.35 / 0.10 ratified as the v1.0 provisional
   default; the 1.0 / 0.50 / 0.20 / 0.05 set is an M5 sensitivity variant. Still uncited (MAJ-2) —
   attach a source in M2.
2. **Habitat-type base-value table — OPEN (M2).** D1 requires `Quality = type_base × condition`, so
   the categorical method needs a documented 0–1 base value per lotic mesohabitat type (§2.3 of
   `quality-lookup-candidates.md`). Derive and cite in M2 (t18); a reference type is fixed at 1.0.
3. **Attribute set + citation** — anchor the §3 attributes to a published lotic habitat-condition
   protocol (BC RISC / USFWS HSI lineage), and decide how (if at all) this relates to the optional
   FHAP method (t21, carried as not-load-bearing per the §4.1 caveats).
4. **Aggregation rule** — pick the default (a / b / c, §3) and whether assessor override is allowed.
5. **Number of tiers** — 4 vs. a finer/coarser scale; 4 balances transparency against resolution.
