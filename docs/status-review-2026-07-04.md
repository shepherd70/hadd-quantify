# Project Status Review — HADD Quantification Tool

**Status:** Point-in-time snapshot, 2026-07-04 (branch `project-status-review`). The task
tracker (`docs/hadd-tracker-state.json`, `docs/HADD_Build_Tracker.html`) remains the
task-level source of truth; this note records what the tracker does not — the milestone
rollup at a glance and the cross-cutting methodological risks that should resolve **before
the M2 coefficient library locks** and projects become pinned to a version-of-record.

## 1. Snapshot

M1 (Methods & Scoping) is effectively complete — the Methods Document is at v0.3, internally
consistent, with the metric-units question resolved (methods §2) and BC FHAP demoted to an
optional, caveated crosswalk (methods §4.3). M2 (Coefficient Library) is well-scaffolded but
**not built**: every coefficient value is still `TBD — [source]`, and there is no `data-raw/`,
`/data`, or source material in the repo yet. Progress is ~**18 / 72 tasks (~25 %)**, all of it
in the methods layer.

| Milestone | Complete | State |
|---|---|---|
| M1 — Methods & scoping | 16 / 17 | Methods v0.3 signed off (t17). Only **t12** (disruption severity) open. |
| M2 — Coefficient library | 1 / 11 | Categorical tiers (t22) locked. Candidate list + provenance schema seeded in M1 (t08/t09). Numeric extraction (t18/t19), HSI curves (t23), FHAP grid (t21), and library lock (t26–t29) not started. |
| M3 — R engine | 1 / 16 | Package scaffolded (t20); `calc_hadd()`, `calc_offset_lift()`, `net_balance()` are `stop()` stubs. |
| M4 — Excel workbook | 0 / 9 | Not started. |
| M5 — Validation & sensitivity | 0 / 11 | Not started. |
| M6 — Documentation & pilot | 0 / 5 | Not started. |
| M7 — Release & versioning | 0 / 3 | Not started. |

## 2. Critical path and blockers

- **Numeric extraction (t18/t19) is blocked on source material.** No `data-raw/`, `/data`, or
  source PDFs exist in the repo. The coefficient table cannot be built until the source
  literature (Randall 2002 [B2], Randall & Minns 2000 [B1], and the habitat-suitability
  sources) is in hand.
- **A hidden dependency reorders M2.** Per the v0.3 `P_rel` pivot (§3.1 below),
  `coefficient-candidates.md` §7(1) directs `P_rel` to "reuse the HSI suitability curves (t23)
  as the shared input." That makes **t23 (HSI suitability curves) upstream of t18 (`P_rel`
  extraction)** — the reverse of the nominal task order. M2 should be sequenced t23 → t18.

## 3. Open risks to resolve before M2 locks

Design-level questions, not task items. Both are cheap to settle now in a methods pass, need
no source PDFs, and become expensive to unwind after the library is version-locked.

### 3.1 The `P_rel` pivot weakens the orthogonality firewall

The v0.3 decision (methods §3; `coefficient-candidates.md` §3) redefined `P_rel` from a
P/B-productivity derivation to a **relative habitat-suitability/capacity surrogate**, drawn from
"the same suitability science as the HSI quality method." That is a defensible response to the
missing Pacific-lotic biomass-density data, but it collapses two terms onto one source:

- `P_rel` (between-type capacity) and `Quality`-via-HSI (within-type condition) now both derive
  from habitat suitability.
- The metric's no-double-counting guarantee rests entirely on the **between-type vs. within-type
  axis distinction** (methods §2). That distinction is currently **asserted, not mechanized** —
  no specified procedure guarantees a suitability attribute used to set a type's `P_rel` is not
  also used to score a reach's `Quality`.

**Action:** before locking, specify the firewall operationally — e.g., an explicit partition of
suitability attributes into between-type (fixed per habitat type → `P_rel`) vs. within-type
(varies per reach → `Quality`), with a rule that no attribute feeds both. Document it in methods
§2/§3 and enforce it in the library build.

### 3.2 "Productivity-years" may no longer name the metric accurately

With `P_rel` sourced from suitability rather than P/B, the productivity literature [B1, B2, B3]
is demoted to a conceptual backstop, cross-check, and optional production readout — it no longer
sets the core weight. The currency is therefore, strictly, **suitability-weighted area-years**,
not productivity-weighted. This is a presentation/defensibility risk, not a math error: a DFO
reviewer — or a skeptical colleague — can reasonably ask why a "productivity" metric's weight is
a suitability index.

**Action:** decide deliberately between (a) **defending the name** — argue habitat suitability
is an accepted surrogate for relative productive capacity, citing Minns et al. 2011 [B3] on
where habitat-based surrogates hold — or (b) **reframing the currency label**. Either is
defensible; leaving it undecided is the risk.

## 4. Recommended next step

**Close out M1 by resolving t12** (disruption severity) — the one cleanly-unblocked item: a
convention call, straw-manned in `severity-mapping.md` with four open questions (disruption
ranges, full-barrier-from-GIS, multi-stressor combination, pathway coverage), needing no
external sources. Settling it gives M1 a clean 17 / 17 sign-off.

The two §3 risks should be settled in the same methods pass, since both feed the M2 library
lock and neither needs the source PDFs.
