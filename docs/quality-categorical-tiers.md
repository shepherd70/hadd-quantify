# Categorical Quality Tiers — v1.0 Default Quality Crosswalk (M2 seed)

**Status:** Draft seed for M2 (tracker **t22**). The categorical-tier method is the **proposed
v1.0 default** quality-scoring method (`methods.md` §4.1). Created in M1→M2 scoping alongside
`severity-mapping.md` and `coefficient-candidates.md`. **Anchor values are draft, pending t17
review** — the same draft status as the severity tiers (§5).

Method definitions refer to `docs/methods.md`; citations to `docs/literature-review.md`.

## 1. Purpose & place in the metric

`methods.md` §4 fixes **Quality** as a single, method-independent quantity: the *condition of a
reach relative to the attainable potential of its habitat type, on 0–1*, read as the expected
fraction of reference-condition productivity the reach retains. The categorical-tier method is one
of three crosswalks onto that scale (§4.1) and the **proposed v1.0 default** — the most transparent
and least data-hungry. Per §4.1, "the explicit anchor points *are* the entire crosswalk," so this
document **is** the method: there is no hidden model between a tier and its 0–1 value.

Quality is orthogonal to `P_rel` (methods §2): `P_rel` carries between-type productive capacity;
Quality (this method) carries within-type condition. Assessors always score condition relative to
the *same* habitat type's potential — a near-pristine riffle and a near-pristine pool both score
Quality = High, even though their `P_rel` differ.

## 2. The tiers (draft anchors)

| Tier | Anchor (0–1) | Condition meaning (fraction of reference-type productivity retained) |
|---|---|---|
| **High** | **1.0** | At or near reference condition for the habitat type; full function |
| **Moderate** | **0.50** | Functional but measurably degraded; some key attributes impaired |
| **Low** | **0.20** | Substantially degraded; most key attributes impaired |
| **Negligible** | **0.05** | Severely degraded; minimal residual function (near-zero floor) |

**Set in the t17 review.** The anchors are aligned with the new severity Alteration tiers (moderate
0.50, low 0.20; §5) by choice, with High fixed at 1.0. **Negligible = 0.05** is a deliberate
near-zero floor: severely degraded habitat counts for almost nothing — so destroying already-dead
habitat contributes ~0 loss — without a hard `0` that could mask residual function. Quality and
Severity stay conceptually distinct (condition *retained* vs. function *removed*) even where the
numbers align.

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
mapped to the nearest anchor. Proposal: **document a default rule and let the assessor override
with recorded justification** (per the method-recording requirement, §4.2). TBD — t17 / M2.

## 4. Recording, comparability, versioning

- The method, the tier assigned per reach, **and the crosswalk version** are recorded on the
  workbook Summary sheet (methods §4.2), so the choice travels with the submission and is auditable.
- Re-scoring under the other methods (HSI; optional FHAP) feeds the **method-spread report**
  (§4.2): a small spread is evidence the tier choice is robust; a large spread flags reaches that
  warrant justification.
- This crosswalk (anchors + criteria + aggregation rule) is a **version-stamped library object**
  (methods §8); any change that can move a Quality value bumps the version.

## 5. Open questions (resolve before M2 locks)

1. **Anchor values — RESOLVED (v0.3, t17):** 1.0 / 0.50 / 0.20 / 0.05, aligned with the severity
   tiers by choice; to be stress-tested against the M5 worked examples.
2. **Negligible floor — RESOLVED (v0.3, t17):** near-zero floor of 0.05 (not a hard 0).
3. **Attribute set + citation** — anchor the §3 attributes to a published lotic habitat-condition
   protocol, and decide how (if at all) this relates to the optional FHAP method (carried as
   not-load-bearing per the §4.3 caveats).
4. **Aggregation rule** — pick the default (a / b / c, §3) and whether assessor override is allowed.
5. **Number of tiers** — 4 vs. a finer/coarser scale; 4 balances transparency against resolution.
