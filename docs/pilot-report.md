# Internal Pilot — Report and Lessons Learned

**Status:** Complete (tracker **t68**, **t69**). M6 internal pilot: the full documented workflow run
end to end by an operator following `docs/user-guide.md` verbatim, with every snag recorded.

Regenerate the Word copy with:

```sh
pandoc docs/pilot-report.md -o docs/pilot-report.docx --resource-path=docs
```

---

## 1. Scope and honesty statement

The pilot ran against **`SYN-HADD-001` ("Blackwater Creek")**, the synthetic acceptance fixture in
`inst/extdata/synthetic_project/`. It is shaped like a real project — eight reaches spanning all four
impact types, four offsets with delivery risk, WKT spatial layers in EPSG:3005 — but it is **not a
real project and contains no field data.**

This matters for what the pilot can and cannot claim:

| The pilot demonstrates | The pilot does **not** demonstrate |
|---|---|
| The workflow runs end to end as documented | That the coefficients predict real habitat outcomes |
| The outputs are internally consistent and reproducible | That the tool has been field-validated |
| The documentation is sufficient to operate the tool unaided | That real project data loads without new surprises |
| Excel ≡ R parity holds on a realistic-shaped input | Anything about real GIS data quality |

`methods.md` §9 records "synthetic-only validation at v1.0" as a limitation. **This pilot does not
retire that limitation** — it is a usability and integration pilot, not a validation one. A pilot on
real project data remains open, and should be run before the tool is used on a live submission.

## 2. What was run

Following `docs/user-guide.md` §3–§7 in order:

1. Loaded the WKT layers, intersected footprint × habitat units, derived reaches
   (`hq_reaches_from_sf()`).
2. Loaded the calculator-ready tables, stamped the quality method of record.
3. Ran `calc_hadd()`, `calc_offset_lift()`, `net_balance()`.
4. Computed the coefficient envelope (`hq_calc_interval()`).
5. Wrote the workbook with the Uncertainty sheet and a project-id provenance row.
6. Verified the workbook (`hq_verify_workbook()`).
7. Ran all four sensitivity sweeps.
8. Opened the review console (`hq_launch_ui(open = FALSE)`).

Every step completed. Both the GIS path and the tabular path produced the same reach set, and every
headline figure matched the fixture's committed oracles (`expected_balance.csv`,
`expected_interval_balance.csv`) to within 1e-6.

## 3. Headline result

| Basis | Total loss | Total gain | Net | Offset ratio | No net loss? | Robust? |
|---|--:|--:|--:|--:|:--:|:--:|
| 0 % headline (HU·yr) | 86,351.57 | 67,956.25 | **−18,395.32** | 0.787 | FALSE | FALSE |
| 3 % discounted (DSAY) | 29,550.15 | 29,557.34 | **+7.20** | 1.0002 | TRUE | FALSE |

Workbook verification: `ok = TRUE`, `max_diff = 3.64e-11` across all four checks (balance,
results_loss, results_gain, meta) — floating-point noise against a 1e-6 tolerance.

The interval: 0 % net spans −46,764 to +13,018 HU·yr; 3 % net spans −12,870 to +14,563 DSAY.
`no_net_loss_robust = FALSE` on both bases. `hq_sweep_coefficients()` puts the break-even offset
delivery factor at **0.9998** on the 3 % basis — offsets must land at 99.98 % of nominal for the
balance to hold.

**Interpretation.** The project is in net deficit of 18,395 HU·yr on the headline basis. The
discounted basis is nominally balanced by 7.2 DSAY out of 29,550 — a margin of 0.02 %, three orders
of magnitude inside the coefficient uncertainty. Reporting this as no-net-loss would not survive
review. This is the reading the tool's own flags produce without operator judgement, which is the
point.

## 4. Findings

Five issues surfaced. Three were fixed in this milestone; two are logged as v1.1 backlog.

### F1 — Every workbook stamped "provisional v1.0" onto a DFO deliverable *(blocker — fixed)*

The `Meta` sheet's `provenance` cell was a string literal written before the M2 lock. After t26
locked and graded the library, the cell went on asserting `provisional v1.0` directly beneath a
`coefficient_library_version` cell reading `1.1.0-calibrated` — **the same sheet contradicting itself
on the artifact that travels with a submission.** No test read the cell, so nothing caught it.

Fixed: `.hq_provenance_caveat()` now counts `provenance_grade` across the shipped objects and states
what is actually true — *locked & graded — 4 sourced / 18 calibrated / 2 provisional*. Counting
rather than restating means it cannot drift from the library again. Regression test added.

> **Lesson.** A caveat written as a constant is a claim that stops being checked. Any statement about
> the data should be *computed from* the data, or it will outlive its truth. This is the same failure
> mode as F2 and F4 below — three instances in one repo.

### F2 — The sensitivity sweep silently under-reported method spread *(blocker — fixed)*

`hq_sweep_quality_method()` filtered its candidate methods down to those whose input columns were
present, and returned without saying so. On the pilot's categorical-only table that produced:

```
          method net_hu_yr net_dsay delta_from_base
1    categorical -18395.32 7.197733               0
2 remote_sensing -18395.32 7.197733               0
```

Two rows, zero spread — which reads as *"the quality-method choice does not affect this project."*
What it actually means is that FHAP and HSI were **never scored at all** (no `fhap_rating`, no `si_*`
columns), and that `remote_sensing` simply passed the existing `quality` column through, so it is
guaranteed to duplicate the base row. A sensitivity sweep that under-reports spread is a
defensibility risk in exactly the setting this tool is built for.

Fixed: the function now warns, naming each skipped method and the columns it needed, and records them
in `attr(out, "skipped")`. The user guide §9.2 carries the same caveat.

### F3 — Degenerate uncertainty is silent for non-categorical methods *(documented — no code change)*

Only `categorical` has library-derived quality ranges (the D3 anchors). A FHAP, HSI, or
remote-sensing table with no explicit `quality_low`/`quality_high` and no `activity` column produces
a **fully collapsed** envelope:

```
  total_loss_low total_loss_base total_loss_high
1          30000           30000           30000
```

The engine flags this correctly — `degenerate_uncertainty = TRUE` — but nothing forces the operator
to look, and a zero-width interval otherwise renders as a perfectly certain assessment.

Judged documentation-not-code for v1.0: the flag exists and is correct, and promoting it to a warning
risks noise on the legitimate case where a project genuinely has only point estimates. The user guide
§4 and §9.1 now show the failure and the fix (supply `activity` or explicit bounds). **v1.1 candidate:
have `hq_write_workbook()` refuse to write an Uncertainty sheet from a degenerate interval, or label
it as such on the sheet.**

### F4 — Generated `.docx` deliverables drift from their Markdown sources *(fixed)*

`docs/sensitivity-report.docx` was five weeks older than `docs/sensitivity-report.md` and predated
the July remediation that corrected the report's central conclusion. `docs/*.docx` is gitignored, so
the drift is invisible to `git status` — the stale binary just sits in the working tree looking
current.

Regenerated as part of this milestone, and every Markdown deliverable now carries its own `pandoc`
regeneration command in its header. **v1.1 candidate:** a `make docs` target or a pre-release check
that rebuilds all `.docx` from source, so the release cut cannot ship a stale binary.

### F5 — Two build-tracker copies, one of which silently discarded all state *(fixed)*

`HADD_Build_Tracker.html` existed at both the repo root and in `docs/`. The `docs/` copy is canonical.
The root copy was an earlier iteration keyed by numeric task ids against a different 72-task list with
no M8 milestone — and because its loader guards on `if (state[id] !== undefined)`, every `"t01"`-style
key in `docs/hadd-tracker-state.json` was skipped without error. Opening it showed 1/72 complete.

Nothing caught this because there is no Chromium-family browser in the environment to render either
file. Root copy deleted.

> **Lesson.** An artifact nobody can open is an artifact nobody can verify. The tracker is the
> project's own status source of truth and it had been wrong-by-construction for an unknown period.

## 5. Usability notes (non-blocking)

- **The two-path input design works.** The GIS and tabular paths produced identical reach sets with
  no reconciliation step, which is what makes the tabular fallback trustworthy.
- **`hq_verify_workbook()`'s per-sheet `checks` breakdown is the right granularity** — a single `ok`
  would not have told an operator *which* sheet drifted.
- **The `quality_method` stamp is easy to forget** on a hand-built table. It is not fatal for
  categorical inputs (the engine infers it), which is precisely why the habit doesn't form before it
  matters for FHAP/HSI. Worth a louder mention in training.
- **The fixture is an excellent teaching case** and is now used as such in both the user guide and the
  vignette: its two reporting bases disagree, so it forces the operator to confront the 0 %/3 %
  question rather than reading one number.
- **`hq_launch_ui(open = FALSE)` is the right escape hatch** for headless environments; the browser
  gap did not block the pilot.

## 6. Conclusion

The tool is operable end to end from its documentation by someone who did not build it, and its
outputs are reproducible and internally consistent. Two blockers were found and fixed; both were
**stale assertions rather than arithmetic errors** — the engine's numbers were right throughout, but
the artifacts describing them had drifted out of truth. Given that this tool's entire value
proposition is defensibility, a workbook that mislabels its own coefficient provenance is as
damaging as a miscalculation.

The pattern behind F1, F2 and F4 is worth carrying into M7: **claims stated as constants stop being
checked.** The fixes that stick are the ones that compute the claim from the thing it describes.

M6 is complete. The remaining validation gap — a pilot on real project data — is unchanged and
belongs to v1.1.
