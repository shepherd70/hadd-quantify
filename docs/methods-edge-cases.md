# Metric Edge-Case / Boundary Register

**Status:** Boundary-condition analysis of the HADD metric (M1 methods hardening → seeds M3 tests).
Each case works a boundary as an arithmetic example against the current `methods.md` definitions,
records the finding, and gives a disposition: **CONFIRM** (parsimony/model holds), **FIX**
(definitional gap patched in `methods.md`), or **TEST** (becomes an M3 unit-test scenario, t37–t43).
No coefficient *values* are explored here — that is the M5 sensitivity sweep (t61–t63); this register
tests whether the metric **composes correctly** at its edges.

Metric under test: `HU·yr = Σ_reach (Area × Quality × Severity × Duration)`, with `Quality =
type_base × condition` (absolute cross-type, D1), the 100-year in-perpetuity horizon (D4), and 0 %
headline + 3 % companion discounting (D5).

Common figures below: `Area = 1000 m²`, `Quality = 0.60` unless stated.

---

## Case 1 — Discount × horizon consistency (in-perpetuity loss) → **FIX + insight**

**Boundary.** An in-perpetuity destruction. Annual loss `H = Area × Quality × Severity =
1000 × 0.60 × 1.0 = 600 HU/yr`. How is it reported under the two required figures?

| Figure | Basis | Value |
|---|---|---|
| 0 % headline | `H × 100` (horizon) | **60,000 HU·yr** |
| 3 % over the **same 100-yr** horizon | `H × (1 − 1.03⁻¹⁰⁰)/0.03 = 600 × 31.60` | **18,959 DSAY** |
| 3 % to **true perpetuity** | `H / 0.03 = 600 × 33.33` | **20,000 DSAY** |

**Finding.** The 3 % companion's horizon was **unspecified** in §6. Same-horizon (18,959) vs
perpetuity (20,000) differ ~5 %. More importantly: at 3 %, the 100-yr horizon already captures
`31.60 / 33.33 = 94.8 %` of the perpetuity value — so truncating at 100 yr costs almost nothing but
buys full consistency (the **only** difference between the 0 % and 3 % figures is then the rate, not
the rate *and* the horizon).

**Insight (surface, don't fix).** The 0 % headline for in-perpetuity loss is **horizon-fragile** — it
is linear in the horizon (200 yr would double it to 120,000), while the 3 % figure is horizon-stable
beyond ~100 yr. For in-perpetuity impacts the discounted figure is the more robust number; the 0 %
headline must be read with its horizon stated.

**Disposition — FIX.** §6 now specifies the 3 % companion uses the **same** 100-yr horizon as the
headline (not perpetuity), and flags the 0 % horizon-sensitivity. Both loss and gain use one shared
horizon and rate so the net balance never mixes bases (see Case 5).

---

## Case 2 — Alteration vs Disruption label invariance (flow diversion) → **FIX (17× swing)**

**Boundary.** A water extraction reduces wetted area for 10 years. It sits exactly on the
Alteration/Disruption line (`severity-mapping.md` row 6: *"Disruption (Alteration if permanent
diversion)"*). Two analysts label it differently:

| Analyst | Label | Severity | Duration | HU·yr = 1000 × 0.60 × S × D |
|---|---|---|---|---|
| A | Disruption | 0.30 | 10 yr (abstraction) | **1,800** |
| B | Alteration – moderate, permanent | 0.50 | 100 yr (in-perpetuity) | **30,000** |

**Finding.** The **same physical impact** swings **~17×** on the label alone. The category was being
allowed to set *both* severity and duration — but severity (how much function is lost) and duration
(how long) are already independent terms in the metric. Letting the label move both re-introduces
exactly the analyst-to-analyst latitude the tool exists to remove.

**Disposition — FIX.** §5 now states that **severity is assigned by magnitude** (the fraction of
function lost, justified against the PoE crosswalk) **independent of the Alteration/Disruption label**,
and **duration is always set by actual persistence** (design life / in-perpetuity horizon / recovery
curve), never by the category name. The Alteration/Disruption distinction guides the severity *range*
and the recovery treatment, but carries **no independent numerical weight**. Re-running the case with
magnitude-driven severity (~0.35, the fraction of flow-dependent function lost) and persistence-driven
duration (10 yr while abstraction runs) gives one answer regardless of label: `1000 × 0.60 × 0.35 ×
10 = 2,100 HU·yr`.

---

## Case 3 — Partial recovery: temporary + permanent in one impact → **FIX + TEST (t40)**

**Boundary.** Riparian clearing impairs a reach at severity 0.50, recovering **linearly over 20 yr**
but asymptoting at a **permanent 0.10 residual** (never fully recovers). This impact is
*simultaneously* temporary and in-perpetuity. Decompose `severity(t)`:

- Permanent floor: `0.10` held over the 100-yr horizon → `0.10 × 100 = 10.0` severity·yr.
- Recovering component above the floor: `0.40 → 0` over 20 yr, evaluated at **annual time steps**
  (the tool's convention — see Validation notes) → `Σ₁²⁰ 0.40(1 − t/20) = 3.8` severity·yr (the
  continuous triangle `0.5 × 0.40 × 20 = 4.0` is the idealisation it approximates).
- **ServiceLossYears = Σ severity(t) = 13.8** severity·yr.
- `HU·yr = 1000 × 0.60 × 13.8 = 8,280 HU·yr` (0 % headline); at 3 % discrete-annual → **3,766 DSAY**.

**Finding.** The scalar `Severity × Duration` form is only a **special case**; the load-bearing form
is the annual-step service sum `Area × Quality × Σ_t severity(t)`. A partial-recovery impact
**cannot** be captured by a single `(Severity, Duration)` pair — it is a recovering component **plus**
a permanent residual carried to the horizon. The 3 % companion discounts each year's service loss,
`Σ_t severity(t)(1 + r)^{−t}`, weighting near-term impairment more.

**Disposition — FIX + TEST.** §6 recovery bullet now states the general integral form and the
partial-recovery (residual-to-horizon) decomposition explicitly. The engine (t30/t36) must implement
the discounted integral, and t40 gains a **partial-recovery** variant (not just full recovery).

---

## Case 4 — Type-changing offset under the folded Quality (D1) → **CONFIRM (validates parsimony)**

**Boundary.** An offset converts a plain run into off-channel rearing habitat — it changes the habitat
**type**, not just condition. Under D1, `Quality = type_base × condition`.

| State | type_base | condition | Quality |
|---|---|---|---|
| Baseline (run, good condition) | 0.50 | 0.80 | 0.40 |
| Post-offset (side-channel, establishing) | 1.00 | 0.70 | 0.70 |

`ΔQuality = 0.70 − 0.40 = +0.30` — a single, correctly-signed uplift that captures **both** the type
upgrade and the condition change. **No separate type-change term is needed.**

**The failure mode this exposes.** Had `Quality` been scored **within-type** (condition only, the
naive categorical reading), baseline would read 0.80 (good run) and post 0.70 (establishing
side-channel), giving `ΔQuality = −0.10` — the model would say a habitat-*improving* offset made
things **worse**. So the D1 absolute cross-type scale (`type_base × condition`) is not merely the
parsimonious choice; it is the **minimal structure that keeps type-changing offsets correct.** A
freshly-dug channel that starts in poor condition correctly credits ~0 immediate uplift, with the
§6/§7 maturation curve ramping the gain as condition matures — no extra term required.

**Disposition — CONFIRM.** Parsimony holds and is *validated*: folding `P_rel` into `Quality` (not a
5th term) is the right call, and this case becomes the t42 (offset-only) test, including the
within-type wrong-sign trap as a guard.

---

## Case 5 — Offset degenerate corners: realization, maturation, discount → **TEST (t42/t43) + audit MIN-1**

**Boundary.** Offset uplift `ΔQ = 0.50`, `Area = 1400 m²`, persistence `D = 45 yr`, maturation lag
`L = 5 yr`, realization factor `S`.

- **Realization S → 0** (offset fails): gain `= 1400 × 0.50 × 0 × 45 = 0`. Correct — no credit, no
  division, no negative. **CONFIRM.**
- **S = 1, undiscounted:** `1400 × 0.50 × 1.0 × 45 = 31,500 HU·yr` (matches §7).
- **S = 1, 3 % discounted, gain accrues years 6–50** (5-yr maturation lag), discrete-annual:
  `1400 × 0.50 × Σ₆⁵⁰ (1.03)⁻ᵗ = 700 × 21.15 ≈ 14,805 DSAY` — **under half** the undiscounted figure,
  because the gain is both delayed and stretched. (The continuous approximation gives 14,877, a 0.5 %
  difference — see Validation notes on the discounting convention.)

**Finding.** A delayed offset can **pass undiscounted and fail discounted**. If a loss is immediate
(undiscounted ≈ discounted) but its offset is delayed, the offset ratio must be quoted on a **like
basis** — otherwise the tool over-credits delayed gains. This is the mechanism behind audit **MIN-1**
("loss recovered" could exceed 100 % and duplicated the offset ratio): the net balance and the ratio
must be computed **both-0 % or both-3 %**, reported as a pair, and "loss recovered" capped at 100 %.

**Disposition — TEST.** t43 (net-positive balance) gains a delayed-offset case that flips sign between
the 0 % and 3 % bases; the MIN-1 workbook fix is confirmed as required.

---

## Validation notes (independent stats-review pass)

An independent statistical review (fisheries / environmental) reproduced the arithmetic and confirmed
the five dispositions, and refined four conventions:

1. **Discounting convention — discrete annual, end-of-year (HEA / NRDA standard).** Service is
   evaluated at annual time steps and discounted as `Σ_t service(t) (1 + r)^{−t}`, r = 3 %, applied
   consistently across all cases. (Earlier drafts mixed a continuous `∫ e^{−rt} dt` approximation into
   Cases 3 and 5; the difference is < 1 %, but a regulatory tool needs one stated convention.)
   `methods.md` §6 states it.
2. **Linear recovery is non-conservative.** The v1.0 linear-recovery default credits recovery earlier
   than a typical lag-then-recover trajectory, so it can *under*-estimate service loss. Acceptable as
   a stated v1.0 simplification, but the M5 sweep (t61–t63) must include recovery-shape sensitivity
   and DFO-facing output should flag the bias direction.
3. **D1 elevated the habitat-type base-value table to critical path.** Folding type value into
   `Quality` is correct (Case 4), but it makes the still-uncited `type_base` table load-bearing for
   *offset* correctness, not just loss magnitude — raising its MAJ-2 sourcing priority in M2 (t18)
   above the other multipliers.
4. **Offset realization factor is a point estimate.** Delivery uncertainty (realization) and time
   preference (discounting) are distinct adjustments; the realization factor should be carried as a
   **range** and propagated (t36), not a single multiplier, so offset-delivery risk shows up in the
   reported uncertainty.

## Summary of dispositions

| Case | Boundary | Outcome | Action |
|---|---|---|---|
| 1 | Discount × horizon | Definitional gap | **FIX** §6 (same horizon both figures) + flag 0 % horizon-fragility |
| 2 | Alteration/Disruption label | 17× label swing | **FIX** §5 (severity by magnitude, duration by persistence, label carries no weight) |
| 3 | Partial recovery | Scalar form insufficient | **FIX** §6 (integral form, residual-to-horizon, discount inside integral) + **TEST** t40 |
| 4 | Type-changing offset | Parsimony validated | **CONFIRM** D1; guard against within-type wrong-sign → **TEST** t42 |
| 5 | Offset discount corners | Basis-mismatch risk | **TEST** t43 (0 %↔3 % sign flip); confirms audit MIN-1 fix |

**Net:** two real definitional gaps caught before M2 locked the conventions (Cases 1, 2); one engine
design constraint made explicit before M3 coded it (Case 3); the D1 parsimony decision independently
validated (Case 4); and three concrete M3 test scenarios seeded (Cases 3, 4, 5). Coefficient-value
boundaries remain deferred to the M5 sweep.
