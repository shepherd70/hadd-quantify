# Categorical Quality Tiers — v1.0 Default Quality Crosswalk (M2 seed)

**Status:** Draft seed for M2 (tracker **t22**, feeds **t18/t26**). The categorical-tier method is
the **proposed v1.0 default** quality-scoring method (`methods.md` §4.2). **Anchor values below are
the current `main` values, provisional pending the t17 sign-off** — an alternative anchor set is on
the table (see §5). Recovered and reconciled from the closed PR #5 M1→M2 scoping work.

Method definitions refer to `docs/methods.md`; citations to `docs/literature-review.md`.

## 1. Purpose and place in the metric

`methods.md` §4 fixes **Quality** as a single, method-independent quantity: the habitat suitability
of a reach on 0–1, read as the fraction of reference-condition habitat value the reach retains
(1.0 = reference condition for the reach). It is the value weight applied to area to form a habitat
unit (HU = Area × Quality; §2). The categorical-tier method is one of three interchangeable
crosswalks onto that scale (§4.2) and the **proposed v1.0 default** — the most transparent and least
data-hungry. The explicit anchor points *are* the entire crosswalk: there is no hidden model between
a tier and its 0–1 value.

> **Note (pending t17 — metric structure).** This doc is written for `main`'s 4-term metric, where
> `Quality` carries the full habitat-value weight. The closed PR #5 proposed a 5-term variant that
> split a between-type productivity weight (`P_rel`) from a within-type `Quality`; under that model
> the tier meaning would narrow to "within-type condition only." The tier **structure** below is
> unchanged either way; only the interpretation note and the anchor values would shift. Resolve per
> the `methods.md` §10 open-decisions register before M2 locks.

## 2. The tiers (current `main` anchors — provisional)

| Tier | Anchor (0–1) | Condition meaning (fraction of reference-condition value retained) |
|---|---|---|
| **High** | **1.00** | At or near reference condition for the habitat type; full function |
| **Moderate** | **0.65** | Functional but measurably degraded; some key attributes impaired |
| **Low** | **0.35** | Substantially degraded; most key attributes impaired |
| **Negligible** | **0.10** | Severely degraded; minimal residual function |

These are `main`'s current §4.2 values. They are **provisional v1.0 placeholders not yet traceable to
a published DFO/CSAS or agency source** (audit finding MAJ-2) and are pending both the t17 anchor
decision (§5) and the M2/M5 sensitivity check.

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

1. **Anchor values — OPEN (t17 decision).** Two candidate sets:
   - **`main` (current):** 1.00 / 0.65 / 0.35 / 0.10 — even-ish spacing, non-trivial Negligible floor.
   - **PR #5 proposal:** 1.0 / 0.50 / 0.20 / 0.05 — aligned numerically with the PR #5 severity
     Alteration tiers (moderate 0.50, low/minor 0.20) and a deliberate near-zero **0.05** floor
     (severely degraded habitat counts for ~nothing; destroying already-dead habitat contributes
     ~0 loss) without a hard `0` that could mask residual function.

   Either way, Quality (condition retained) and Severity (function removed) stay conceptually
   distinct even where the numbers align. Decision belongs in the `methods.md` §10 register.
2. **Attribute set + citation** — anchor the §3 attributes to a published lotic habitat-condition
   protocol (BC RISC / USFWS HSI lineage), and decide how (if at all) this relates to the optional
   FHAP method (t21, carried as not-load-bearing per the §4.1 caveats).
3. **Aggregation rule** — pick the default (a / b / c, §3) and whether assessor override is allowed.
4. **Number of tiers** — 4 vs. a finer/coarser scale; 4 balances transparency against resolution.
