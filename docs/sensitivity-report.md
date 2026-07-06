# Defensibility & Sensitivity Report (M5)

**Status:** First version (tracker **t64**). Reports the sensitivity of the HADD metric to the
provisional v1.0 coefficients, computed by the M5 sweep engine (`R/sensitivity.R`) over the synthetic
validation cases (`hq_example_cases()`, t54–t59). All figures are **net HU·yr, 0% headline**, and are
reproducible via `hq_sweep_coefficients()` / `hq_sweep_quality()` / `hq_sweep_severity()`.
*(Figures/plots and a Word render are the remaining t64 follow-up.)*

## Method

Three sweeps quantify how far a result moves under the acknowledged coefficient uncertainty (audit
MAJ-2 — the multipliers are provisional):

| Sweep | What it varies | Tracker |
|---|---|---|
| **Coefficients ±20%** | scales reach `severity` and `quality` by 0.8 / 1.0 / 1.2 (clamped to [0,1]) | t61 |
| **Quality anchors (D3)** | ratified 1.00/0.65/0.35/0.10 vs. variant 1.0/0.50/0.20/0.05 | t62 |
| **Severity anchors (D2)** | ratified 0.75/0.50/0.25 vs. variant 0.80/0.50/0.20 | t63 |

Each is run on identical inputs so the spread is attributable only to the coefficient choice. Every
case also passes an **Excel ≡ R** parity check (t60) and validates to a hand-calculated total (t54–t59).

## Results (net HU·yr, 0% headline)

| Case | Base | Coeff −20% / +20% | Quality D3 variant | Severity D2 variant |
|---|--:|--:|--:|--:|
| Small alteration | −1,625 | −1,040 / −2,340 | −1,250 | −1,625 |
| Large destruction | −500,000 | −320,000 / −500,000\* | −500,000 | −500,000 |
| Multi-reach mixed | −10,880 | −6,963 / −15,667 | −7,355 | −11,209 |
| Net-positive (loss+offset) | +26,000 | +62,000 / +26,000\* | +26,000 | +26,000 |

\* clamps at 1.0 — destruction (severity 1.0) and reference habitat in High condition (quality 1.0)
cannot scale higher, so the +20% direction is bounded.

## Findings

1. **Coefficient uncertainty is the dominant driver.** A ±20% perturbation swings the net result by up
   to ~80% (small-alteration and multi-reach cases). This is the quantitative case for prioritising the
   M2 library lock (t26): the *values*, not the metric structure, carry most of the uncertainty.
2. **Total-loss cases are the most defensible.** Destruction (severity = 1.0) and reference-condition
   habitat (quality = 1.0) sit at the top of their scales, so they are insensitive to the anchor choice
   and only move *downward* under coefficient uncertainty. Confidence is highest exactly where the
   impact is most severe.
3. **The quality-anchor choice (D3) matters for partial alteration.** On the multi-reach case the
   variant anchors move the net from −10,880 to −7,355 (~32%) — because the steeper 0.50/0.20/0.05
   scale discounts Moderate/Low reaches harder. Where a project is dominated by mid-condition habitat,
   the D3 choice is material and should be reported.
4. **The severity-anchor choice (D2) is minor.** 0.75/0.50/0.25 vs. 0.80/0.50/0.20 moves the multi-reach
   net by only ~3% (−10,880 vs −11,209). The alteration-tier spacing is a low-stakes calibration.
5. **The net-positive conclusion is robust.** The offset case stays net-positive across the full ±20%
   coefficient range and both anchor variants (surplus +26,000 to +62,000 HU·yr) — the no-net-loss
   finding does not hinge on the provisional values.

## What this means for v1.0

- Report the **quality-anchor (D3) variant** alongside the headline for any assessment dominated by
  partial-alteration / mid-condition reaches; it is the one anchor choice that can move a result
  materially.
- The M2 lock (t26) should prioritise the coefficients the metric is most sensitive to — the
  quality condition anchors and the habitat-type base values — over the severity tiers.
- Continue to carry the provisional caveat (methods.md §9) until the M2 sourcing extraction closes it.

## Reproducibility

```r
cases <- hq_example_cases()
hq_sweep_coefficients(cases$multi_reach_mixed$reaches)   # t61
hq_sweep_quality(cases$multi_reach_mixed$reaches)        # t62
hq_sweep_severity(cases$multi_reach_mixed$reaches)       # t63
```
