# User Guide — HADD Quantification Tool

**Status:** v1.0 (tracker **t65**). Companion to `docs/methods.md` (the *why*) — this document is
the *how*. It walks one assessment end to end, from GIS or tabular inputs to the DFO-ready workbook,
and then explains how to read what comes out.

Regenerate the Word copy with:

```sh
pandoc docs/user-guide.md -o docs/user-guide.docx --resource-path=docs
```

> **On screenshots.** `MILESTONES.md` specifies a screenshot-led guide. The build environment has no
> Chromium-family browser and no LibreOffice, so Excel and review-UI screenshots cannot be produced
> here. Every figure in this guide is therefore a **real console transcript or workbook table**,
> reproduced verbatim from the shipped synthetic fixture — which is more useful for verification
> anyway, since you can re-run each block and compare. Where a screenshot would have shown a sheet,
> the sheet's contents are printed instead. Add screenshots on a workstation with Excel if the
> distributed guide needs them.

---

## Contents

1. [Before you start](#1-before-you-start)
2. [The five-minute version](#2-the-five-minute-version)
3. [Preparing inputs](#3-preparing-inputs)
4. [Choosing a quality-scoring method](#4-choosing-a-quality-scoring-method)
5. [Running the engine](#5-running-the-engine)
6. [Producing the workbook](#6-producing-the-workbook)
7. [Verifying the workbook](#7-verifying-the-workbook)
8. [Interpreting the output](#8-interpreting-the-output)
9. [Uncertainty and the sensitivity sweeps](#9-uncertainty-and-the-sensitivity-sweeps)
10. [Version of record](#10-version-of-record)
11. [Troubleshooting](#11-troubleshooting)

---

## 1. Before you start

```r
# from the repo root
pkgload::load_all(".")        # development
# or, once installed:
library(haddquantify)
```

R ≥ 4.1. `sf` is required for the GIS path; `openxlsx` for the workbook. Both are hard dependencies.

Everything below is reproducible against the shipped synthetic project:

```r
root <- system.file("extdata", "synthetic_project", package = "haddquantify")
# in a dev checkout: root <- "inst/extdata/synthetic_project"
rd <- function(f) read.csv(file.path(root, f), na.strings = "")
```

> **The fixture is synthetic.** `SYN-HADD-001` ("Blackwater Creek") is shaped like a real project but
> is not one. Use it to learn the workflow and to smoke-test an install — never as an ecological
> reference.

---

## 2. The five-minute version

```r
reaches <- rd("impact_reaches.csv")
offsets <- rd("offsets.csv")
attr(reaches, "quality_method") <- "categorical"

loss <- calc_hadd(reaches)
gain <- calc_offset_lift(offsets)
net_balance(loss, gain)

hq_write_workbook(reaches, offsets, path = "project.xlsx", interval = TRUE)
hq_verify_workbook("project.xlsx")$ok
```

That is the whole tool. The rest of this guide explains each step and, more importantly, how to read
the result.

---

## 3. Preparing inputs

The engine consumes two tables: **reaches** (the loss side) and **offsets** (the gain side). You can
build the reaches table from GIS or enter it directly.

### 3.1 The GIS path (preferred)

Supply an impact footprint and habitat-unit polygons, both in a **projected** CRS (the fixture uses
BC Albers, EPSG:3005). Geographic CRSs are rejected — areas must be in metres.

```r
units_sf <- sf::st_as_sf(rd("habitat_units_wkt.csv"),    wkt = "wkt", crs = 3005)
fp_sf    <- sf::st_as_sf(rd("impact_footprint_wkt.csv"), wkt = "wkt", crs = 3005)

derived <- hq_reaches_from_sf(fp_sf, units_sf)
```

`hq_reaches_from_sf()` is a convenience wrapper over two steps you can also run separately:

| Function | Does |
|---|---|
| `hq_intersect_footprint(footprint, habitat_units, min_area_m2 = 1)` | Clips habitat units to the footprint, computes `area_m2` per intersection, carries unit attributes through, drops slivers below `min_area_m2` |
| `hq_build_reaches(x)` | Drops geometry and resolves `quality` from the unit attributes |

Guard rails worth knowing: a geographic CRS is an error; invalid geometries are repaired with a
warning; **overlapping habitat units are rejected outright** rather than silently double-counted.

Result for the fixture — note `quality` has been resolved from `habitat_type` × `tier`:

```
  unit_id     habitat_type     tier area_m2 severity impact_type duration_yr residual_severity recovery_yr quality
1    HU01     side_channel     High     720     1.00   permanent          NA               0.0          NA  1.0000
2    HU02           riffle Moderate     720     0.75 design_life        2.50               0.0          NA  0.2925
3    HU03              run Moderate    1200     0.25   temporary        0.25               0.0          NA  0.3250
4    HU04            glide      Low     960     0.25 design_life       12.00               0.0          NA  0.1750
5    HU05       scour_pool     High     840     0.60  recovering          NA               0.1          15  0.8500
6    HU06        backwater      Low     550     0.30   temporary        0.75               0.0          NA  0.2450
7    HU07 spawning_gravels Moderate     320     0.80  recovering          NA               0.2           8  0.4875
8    HU08    rapid_cascade     High     410     0.40 design_life        1.50               0.0          NA  0.3500
```

### 3.2 The tabular path

Skip GIS entirely and provide the table directly. Required columns:

| Column | Meaning |
|---|---|
| `area_m2` | Impacted area, m² |
| `quality` | 0–1 habitat value (or supply the method's input columns and let `hq_resolve_quality()` derive it) |
| `severity` | 0–1 multiplier |
| `impact_type` | `permanent` / `design_life` / `temporary` / `recovering` |

Conditionally required and optional:

| Column | When |
|---|---|
| `duration_yr` | Required for `design_life` and `temporary` |
| `recovery_yr`, `residual_severity` | `recovering` reaches — recovery period and the severity floor that persists after it |
| `reach_id` | Recommended — labels every error message and output row |
| `activity` | Enables severity ranges from `hq_severity_crosswalk` in `hq_calc_interval()` |
| `severity_low`/`_high`, `quality_low`/`_high` | Explicit uncertainty bounds, overriding library-derived ones |

### 3.3 The offsets table

| Column | Meaning |
|---|---|
| `area_m2` | Offset area, m² |
| `delta_quality` | Uplift in quality, 0–1 — the *change*, not the end state |
| `realization` | 0–1 probability/extent the uplift is actually delivered |
| `maturation_yr` | Lag before the uplift is fully expressed |
| `persistence_yr` | Service life of the offset |
| `delta_quality_low`/`_high`, `realization_low`/`_high` | Delivery-risk bounds for `hq_calc_interval()` |

`maturation_yr` and `persistence_yr` are the parameters that make delayed offsets fail at 3 % while
passing at 0 %. Fill them honestly — see §8.2.

---

## 4. Choosing a quality-scoring method

`methods.md` §4 supports four methods. **Pick one per project and hold it constant** — cross-project
comparison is only valid within a method.

| Method | Input columns | Function |
|---|---|---|
| `categorical` | `tier` (High/Moderate/Low/Negligible) + `habitat_type` | `hq_quality_categorical()` |
| `fhap` | `fhap_rating` (Good/Fair/Poor) + `habitat_type` | `hq_quality_fhap()` |
| `hsi` | `si_*` columns | `hq_quality_hsi()` (geometric mean) |
| `remote_sensing` | upstream classified `quality` | `hq_reaches_from_rs()` |

```r
reaches <- hq_resolve_quality(reaches, method = "categorical")
```

This resolves the `quality` column and stamps a `quality_method` attribute that the workbook writer
and the interval engine both read. If you build the table by hand, set it yourself:

```r
attr(reaches, "quality_method") <- "categorical"
```

**Do not skip this**, and be aware of what it does *not* buy you. Only the `categorical` method has
library-derived quality ranges (the D3 base-vs-variant anchors). If the attribute is missing,
`hq_calc_interval()` will still infer `categorical` from the presence of `tier` + `habitat_type`, so
a categorical table is safe either way.

**FHAP, HSI and remote-sensing tables are not.** They have no library range, so unless you supply
`quality_low` / `quality_high` explicitly — or an `activity` column, which gets a severity range from
`hq_severity_crosswalk` — the envelope collapses:

```r
r <- data.frame(reach_id = "R1", area_m2 = 1000, quality = 0.6, severity = 0.5,
                impact_type = "permanent", fhap_rating = "Fair", habitat_type = "riffle")
hq_calc_interval(r)$balance[, c("total_loss_low", "total_loss_base", "total_loss_high")]
#>   total_loss_low total_loss_base total_loss_high
#> 1          30000           30000           30000      <- no uncertainty computed

r$activity <- "dredging / excavation"
hq_calc_interval(r)$balance[, c("total_loss_low", "total_loss_base", "total_loss_high")]
#> 1          30000           30000           60000      <- severity range from the crosswalk
```

A degenerate envelope reads as a perfectly certain assessment. **Always check
`degenerate_uncertainty`** before reporting an interval, and treat `TRUE` as "uncertainty was never
computed", not "there is none".

> `hq_quality_hsi()` returns the **geometric mean** of the per-variable SIs, so a single limiting
> factor at `SI = 0` zeroes the composite — this is the HEP convention and is intentional. The tool
> ships **no species curves**; supply your own published BC/Pacific breakpoints to `hq_si_curve()`.

---

## 5. Running the engine

```r
loss <- calc_hadd(reaches)
gain <- calc_offset_lift(offsets)
```

`calc_hadd()` returns one row per reach plus `total_hu_yr` / `total_dsay` attributes:

```
# A tibble: 8 × 9
  reach_id area_m2 quality severity impact_type service_yr service_yr_disc   hu_yr    dsay
1 R01          720   1         1    permanent     100              31.6
2 R02          720   0.292     0.75 design_life     1.88            1.78
3 R03         1200   0.325     0.25 temporary       0.0625          0.0607
4 R04          960   0.175     0.25 design_life     3               2.49
5 R05          840   0.85      0.6  recovering     13.8             6.36
6 R06          550   0.245     0.3  temporary       0.225           0.218
7 R07          320   0.488     0.8  recovering     22.4             8.51
8 R08          410   0.35      0.4  design_life     0.6             0.577

total_hu_yr: 86351.57   total_dsay: 29550.15
```

`service_yr` is where the duration conventions land: a `permanent` reach draws the full 100-year
horizon (D4); `temporary` reaches credit partial years proportionally (R03's 0.25 yr × 0.25 severity
= 0.0625); `recovering` reaches integrate a declining severity path down to `residual_severity` over
`recovery_yr`, then hold the residual to the horizon. `service_yr_disc` is the same integral at 3 %.

`calc_offset_lift()` mirrors it on the gain side:

```
# A tibble: 4 × 6
  offset_id       area_m2 delta_quality realization gain_hu_yr gain_dsay
1 OS1-sidechannel    1800          0.45        0.75      30375    13483.
2 OS2-riparian       2400          0.25        0.85      30600    11142.
3 OS3-gravel          700          0.35        0.65       3981.    2614.
4 OS4-flow           1000          0.5         0.4        3000     2318.
```

Then combine:

```r
net_balance(loss, gain)
```

```
                basis total_loss total_gain           net offset_ratio loss_recovered no_net_loss
1 0% headline (HU.yr)   86351.57   67956.25 -18395.318750    0.7869718      0.7869718       FALSE
2 3% discounted (DSAY)  29550.15   29557.34      7.197733    1.0002436      1.0000000        TRUE
```

Read §8 before drawing any conclusion from that table — this example is deliberately a trap.

---

## 6. Producing the workbook

```r
hq_write_workbook(
  reaches, offsets,
  path        = "project.xlsx",
  interval    = TRUE,                              # adds the Uncertainty sheet
  provenance  = c(project_id = "SYN-HADD-001")     # extra Meta rows
)
```

Eight sheets:

| Sheet | Contents |
|---|---|
| `Meta` | Tool version, coefficient library version, horizon, both rates, provenance caveat, quality method |
| `Reaches` / `Offsets` | Your inputs, as supplied |
| `Coefficients` | Read-only mirror of the library actually used — quality tiers, FHAP crosswalk, severity tiers, habitat base values |
| `Quality Scoring` | How each reach's `quality` was derived under the method of record |
| `Results` | Per-reach loss and per-offset gain |
| `Balance` | The machine-readable ledger at `A1` — the sheet `hq_verify_workbook()` re-checks |
| `Uncertainty` | The interval envelope, when `interval = TRUE` |

The `Meta` sheet for the fixture:

```
                        field                                                          value
1                        tool                                                   haddquantify
2                tool_version                                                     0.0.0.9001
3                      metric              habitat-unit-years (HU.yr); 3% companion in DSAYs
4 coefficient_library_version                                               1.1.0-calibrated
5               horizon_years                                                            100
6               headline_rate                                                              0
7               discount_rate                                                           0.03
8                  provenance   locked & graded - 4 sourced / 18 calibrated / 2 provisional…
9              quality_method                                                    categorical
10                 project_id                                                   SYN-HADD-001
```

> **Design note.** R is the authoritative calculator. The workbook is a *verified view* of the
> engine's results, not a parallel calculator — there are no live formulas recomputing the metric in
> Excel. Equivalence is enforced by `hq_verify_workbook()` (§7), not by in-cell arithmetic. One
> engine, one source of truth. **Editing result cells in Excel does not change the answer — it breaks
> verification**, which is the intended behaviour.

---

## 7. Verifying the workbook

Before anything leaves your desk:

```r
v <- hq_verify_workbook("project.xlsx")
v$ok         # TRUE
v$max_diff   # 3.64e-11
```

This re-reads the workbook's own inputs, re-runs the engine, and compares against the stored results.
`v$checks` breaks it down per sheet:

```
$checks
  balance      : ok = TRUE,  max_diff = 3.64e-11
  results_loss : ok = TRUE,  max_diff = 3.64e-11
  results_gain : ok = TRUE,  max_diff = 2.36e-11
  meta         : ok = TRUE,  max_diff = 0
```

`max_diff` at 1e-11 is floating-point noise. Default tolerance is `1e-6`. **`ok = FALSE` means the
workbook and the engine disagree** — someone edited a result cell, or the library version moved under
the file. Do not submit it; regenerate.

The `meta` check is the one that catches version drift: it confirms the workbook's recorded horizon,
rates and library version still match the library you are running.

There is also a static review console for eyeballing a run:

```r
hq_launch_ui()                  # opens in a browser
hq_launch_ui(open = FALSE)      # just returns the path
```

---

## 8. Interpreting the output

This is the section to read twice.

### 8.1 The two bases are not alternatives

Every result is reported on both:

- **0 % headline (HU·yr)** — undiscounted habitat-unit-years. The legible physical quantity.
- **3 % discounted (DSAY)** — discounted service-acre-years, the HEA/NRDA convention. Prices in *when*
  loss and gain occur.

Report **both**. Neither is "the answer". They exist as a pair because a delayed offset looks
generous undiscounted and thin once timing is priced in.

### 8.2 A worked trap

The fixture's ledger:

| Basis | Total loss | Total gain | Net | Offset ratio | No net loss? |
|---|--:|--:|--:|--:|:--:|
| 0 % headline (HU·yr) | 86,351.57 | 67,956.25 | **−18,395.32** | 0.787 | **FALSE** |
| 3 % discounted (DSAY) | 29,550.15 | 29,557.34 | **+7.20** | 1.0002 | **TRUE** |

The two bases disagree, and the "pass" is worth exactly **7.2 DSAY out of 29,550** — an offset ratio
of 1.0002. A 0.03 % perturbation anywhere flips it.

Reporting this project as achieving no-net-loss would be indefensible. The correct reading:

> The project is in **net deficit of 18,395 HU·yr** on the headline basis. The discounted basis is
> nominally balanced, but by a margin (0.02 %) far below the coefficient uncertainty, and it is
> therefore not evidence of no-net-loss.

The general rule: **when the two bases disagree, the conclusion is the pessimistic one plus an
explanation**, never the basis that happens to pass. And a `no_net_loss = TRUE` with an offset ratio
that rounds to 1.00 is a coin-flip wearing a lab coat — check §9 before believing it.

### 8.3 Column meanings

| Column | Meaning |
|---|---|
| `total_loss` / `total_gain` | Summed HU·yr (0 % row) or DSAY (3 % row) |
| `net` | `gain − loss`. Negative is a deficit |
| `offset_ratio` | `gain / loss`. ≥ 1 means offsets nominally cover the loss |
| `loss_recovered` | Same, **capped at 100 %** (audit MIN-1) — over-delivery on one reach cannot paper over a deficit elsewhere |
| `no_net_loss` | `net ≥ 0`, on that row's basis only |

---

## 9. Uncertainty and the sensitivity sweeps

### 9.1 The per-project envelope

```r
iv <- hq_calc_interval(reaches, offsets)
iv
```

```
<hq_interval> coefficient-uncertainty envelope (not a probabilistic CI)
  0% headline (HU.yr)    loss 84533..86676  gain 39913..97551  net -46764..+13018  [net loss]
  3% discounted (DSAY)   loss 28363..29855  gain 16984..42925  net -12870..+14563  [no-net-loss base-only (NOT robust)]
```

Bounds come from the documented coefficient ranges: the severity crosswalk's `[low, high]` band (via
an `activity` column), the D3 quality anchors' base-vs-variant span, and any explicit `*_low` /
`*_high` columns you supply. The net is combined **conservatively** —
`net_low = gain_low − loss_high` — so the envelope is not optimistic anywhere.

The two flags that matter:

| Flag | Means |
|---|---|
| `no_net_loss_base` | Holds at the point estimate |
| `no_net_loss_robust` | Holds across the **entire** documented range |
| `degenerate_uncertainty` | The range collapsed to a point — **no uncertainty was actually computed** (see §4) |

**Only `no_net_loss_robust = TRUE` supports describing a result as robust.** The fixture is
`base-only (NOT robust)` on the 3 % basis, which is the machine-readable form of the §8.2 warning.

> This is a **coefficient-uncertainty envelope, not a confidence interval.** It is the span of
> results across documented coefficient ranges — it carries no sampling distribution and no
> probability statement. Do not call it a CI in a submission.

### 9.2 Programme-level sweeps

`R/sensitivity.R` answers "how much does the *choice* of coefficient move this?":

```r
hq_sweep_coefficients(reaches, offsets)   # ±20 % on severity and quality
hq_sweep_quality(reaches, offsets)        # D3 anchors: ratified vs variant
hq_sweep_severity(reaches, offsets)       # D2 anchors: ratified vs variant
hq_sweep_quality_method(reaches, offsets) # categorical vs fhap vs hsi on identical inputs
```

`hq_sweep_coefficients()` also reports `break_even_offset_factor_*` — how far offset delivery can
fall before no-net-loss fails. A useful number to put in front of a proponent. On the fixture it is
**0.9998** on the 3 % basis: offsets must be delivered at 99.98 % of nominal for the balance to hold.

> **`hq_sweep_quality_method()` can only score methods whose input columns you supplied.** A table
> carrying only `tier` + `habitat_type` cannot be scored under FHAP or HSI, so the sweep skips them,
> warns, and records them in `attr(sw, "skipped")`. A zero spread across two rows is not evidence
> that the method choice doesn't matter — check what was actually scored before concluding anything.
> To get a real method spread, supply `fhap_rating` and `si_*` columns alongside the categorical ones.

Established findings (`docs/sensitivity-report.md`): coefficient uncertainty dominates, swinging
partial-impact results ~80 %; the D3 quality anchor moves mid-condition-dominated cases up to 33 %;
the D2 severity anchor moves ~3 %; and total-loss cases are the most defensible because severity and
quality are both already at their 1.0 ceilings.

---

## 10. Version of record

Comparability across projects rests entirely on this. Every workbook records, on the `Meta` sheet:

| Field | Why it matters |
|---|---|
| `tool_version` | Package version. **Results moved between versions** — 0.0.0.9001 changed published figures relative to 0.0.0.9000 |
| `coefficient_library_version` | Currently `1.1.0-calibrated`. Two assessments are comparable by construction only if this matches |
| `quality_method` | Comparison is valid only within a method (§4) |
| `horizon_years`, `headline_rate`, `discount_rate` | The D4/D5 conventions in force |
| `provenance` | The grading of the library used |

Rules:

- **Never edit a past workbook to match a new library.** Past submissions stay pinned to their
  version of record; that is the point.
- **Re-running an old project on a new library is a new assessment**, and the delta must be explained.
- If `hq_verify_workbook()`'s `meta` check fails, the file and your library have diverged. Regenerate
  from the recorded version rather than overwriting the stamp.

---

## 11. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `reaches missing column(s): …` | Required column absent | See §3.2 |
| Error naming a geographic CRS | Lat/long input | Reproject to a projected CRS (BC: EPSG:3005) |
| Error about overlapping habitat units | Units overlap — would double-count area | Dissolve or clip before intersecting |
| Geometry-repair warning | Invalid input geometry was fixed | Inspect the source layer; the repair is reported, not silent |
| `duration_yr` required | `design_life` / `temporary` reach without a duration | Supply it, or use `permanent` |
| `hq_verify_workbook()$ok` is `FALSE` | Result cells edited, or library moved | Regenerate; never hand-patch |
| `degenerate_uncertainty = TRUE` | No range resolved — quality method unstamped, or no `activity` / `*_low` / `*_high` columns | Set `quality_method` (§4); add `activity` or explicit bounds |
| Every interval bound equals the point | Same as above | Same as above |
| `Packages suggested but not available: 'knitr', 'rmarkdown'` during `R CMD check` | Suggests not installed locally | Install them; CI installs Suggests via `needs: check` |

---

## See also

| Document | Covers |
|---|---|
| `docs/methods.md` | The standardization rationale — the artifact that travels to DFO |
| `docs/methods-edge-cases.md` | Worked edge cases, incl. the 0 %/3 % divergence |
| `docs/sensitivity-report.md` | M5 defensibility and sensitivity findings |
| `docs/pilot-report.md` | Internal pilot run and lessons learned |
| `inst/extdata/synthetic_project/README.md` | The fixture's file and column map |
| `vignettes/worked-example.Rmd` | The same workflow as runnable, checked code |
