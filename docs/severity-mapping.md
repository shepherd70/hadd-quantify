# Pathways of Effects → Severity Mapping (M2 seed)

**Status:** Draft seed / straw-man for M2 (tracker **t12**, feeds **t24/t26**). Recovered and
reconciled from the closed PR #5 v0.2 internal-review pass. **All severity values below are draft
conventions for review — not measurements and not yet locked.** Alteration anchors use `main`'s
current §5.1 values (0.75 / 0.50 / 0.25); an alternative anchor set is pending the t17 sign-off
(see open question 1). This table is intended to become a version-stamped lookup in the coefficient
library (`methods.md` §8); until then it is a discussion artifact.

## Why this table exists

`methods.md` §5 sets `Severity` as the fraction of a reach's *current, Quality-adjusted* productive
capacity removed, and assigns it via the DFO **Pathways of Effects** (PoE) framework [A3] — the
activity → stressor → effect chain. The methods review identified **Disruption severity as the
least-standardized input** in the whole metric: scored per-reach "by its functional effect," it
reintroduces exactly the analyst-to-analyst variability the tool exists to remove. This crosswalk is
the mechanism §5 leans on to constrain that judgment: two analysts assessing the same activity should
land on the same category and severity *by table lookup*, not by independent opinion.

## How to read it

Each row maps a PoE activity/stressor → its dominant effect on lotic fish habitat → the §5 severity
**category**, a **draft severity** (point value for the fixed Alteration tiers; a **range** for
context-specific Disruption), and the **duration** term (`ServiceLossYears`, §6) that carries *how
long* the effect persists. Severity answers "how much function is removed"; duration is separate and
is **not** encoded here.

- Alteration tiers use the `main` §5.1 anchors: severe 0.75 / moderate 0.50 / minor 0.25.
- Disruption rows give a **default** plus a **range**; the analyst selects within the range against
  the documented criterion in the last column and records the justification.
- Destruction is the definitional ceiling, 1.0.

## Loss-side mapping (HADD)

| # | PoE activity / stressor | Dominant effect on habitat | §5 category | Draft severity | Duration (ServiceLossYears) | Selection criterion / rationale |
|---|---|---|---|---|---|---|
| 1 | Placement of material in water — infilling channel/bed | Physical elimination of substrate and wetted area | **Destruction** | **1.0** | Permanent (§6) | Definitional ceiling — productive capacity removed and non-recovering. |
| 2 | Placement of material — bank hardening / rip-rap / armouring | Loss of riparian–littoral function, habitat simplification | **Alteration — severe** | **0.75** | Permanent if permanent structure | Removes most but not all function; channel persists but is simplified. |
| 3 | Dredging / excavation in-channel | Removal of benthos and bedform; possible re-profiling | **Alteration — severe → Destruction** | **0.75–1.0** | Per permanence | Near-destruction where the channel is permanently re-profiled; severe where bed recovers. |
| 4 | Grading / riparian vegetation clearing (bank) | Loss of shade, allochthonous input, bank stability | **Alteration — moderate** | **0.50** | Until re-vegetation recovers (§6 recovery curve) | Partial functional loss, typically recoverable on a vegetation timescale. |
| 5 | Temporary access / minor clearing | Limited, localized functional loss | **Alteration — minor** | **0.25** | Temporary (recovery curve) | Small footprint, short persistence. |
| 6 | Change in flow / water extraction | Reduced wetted area, altered velocity/depth regime | **Disruption** (Alteration if permanent diversion) | **0.30 default (0.15–0.70)** | Abstraction period | Scale to fraction of habitat/flow lost while abstraction persists; permanent diversion escalates to Alteration. |
| 7 | Fish passage obstruction — **full barrier** | Upstream habitat made inaccessible to migrants | **Disruption** | **0.90 default (0.6–1.0)** | Barrier persistence | Approaches 1.0 of the *upstream* capacity for obligate migrants; lower for resident-dominated reaches. See open question 2. |
| 8 | Fish passage obstruction — **partial barrier / delay** | Reduced or delayed passage success | **Disruption** | **0.40 default (0.2–0.6)** | Barrier persistence | Set by species, timing window, and passage efficiency. |
| 9 | Suspended-sediment release (pulse) | Smothering, gill effects, transient avoidance | **Disruption** | **0.20 default (0.05–0.45)** | Pulse + settling window | Brief but real; scale to concentration × duration × sensitivity of life stage present. |
| 10 | Change in water temperature (shade loss / discharge) | Altered thermal suitability | **Disruption** (Alteration if permanent) | **0.30 default (0.1–0.55)** | Per persistence of thermal regime | Scale to departure from the thermal suitability optimum for the target species. |
| 11 | Contaminant / nutrient input (effluent) | Toxicity or eutrophication; suitability decline | **Disruption → Alteration** | **context (0.1–0.7)** | Per loading period | Highly substance- and dose-dependent; document the basis explicitly. |
| 12 | In-water noise / explosives | Mortality and short-term avoidance | **Disruption** (low for *habitat*) | **0.10 default (0.0–0.3)** | Event window | Primarily a death-of-fish pathway; habitat-capacity effect is small and brief. |

## Gain-side mapping (offset uplift)

Offsets use **Quality-uplift**, not Severity (`methods.md` §7), but the same PoE logic identifies
*which* function is restored and over what maturation lag the gain accrues (`ServiceGainYears`,
§6/§7).

| # | Offset action | Function restored | Uplift basis | Maturation lag |
|---|---|---|---|---|
| G1 | Riparian planting / re-vegetation | Shade, allochthonous input, bank stability | Counterfactual ΔQuality as canopy/roots mature | Years to decades (species-dependent) |
| G2 | Barrier removal / fish-passage reconnection | Access to upstream capacity | Mirror of rows 7–8: capacity reconnected | Near-immediate once passable |
| G3 | Channel / habitat creation or complexity (LWD, spawning gravels) | New or improved rearing/spawning capacity | ΔQuality (target vs. baseline suitability) | Years to establish target condition |

## Open questions for review (t17 → M2)

1. **Alteration anchors — OPEN (t17 decision).** `main` uses severe/moderate/minor = 0.75 / 0.50 /
   0.25 (used above); PR #5 proposed major/moderate/minor = 0.80 / 0.50 / 0.20 (even 0.30 spacing,
   "major" near-but-short-of destruction, aligned with the PR #5 quality tiers). Rows 2–5 change with
   this decision. Resolve in the `methods.md` §10 register.
2. **Full-barrier severity (row 7)** — should "fraction of *upstream* capacity" be computed from the
   GIS reach network automatically, rather than entered as a severity? That would move the barrier
   case from a judgment call to a measured quantity.
3. **Multiple co-occurring stressors** — how to combine severities when one activity triggers several
   pathways (e.g. dredging → sediment pulse **and** bedform removal). Additive, max, or
   capacity-share? Proposal: cap the combined severity at 1.0 and document the combination rule.
4. **Disruption ranges** — are the default/range values for rows 6–12 defensible, or should the
   ranges be tightened (less analyst latitude) or widened (honesty about uncertainty)? Stress-test in
   the M5 sensitivity sweep.
5. **Pathway coverage** — this seed covers the common freshwater-lotic works; confirm against the DFO
   PoE topic list [A3] that no in-scope pathway is missing before locking in M2.

*Citations [A3] etc. refer to `docs/literature-review.md`.*
