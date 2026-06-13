# hadd-quantify — Code & Methods Audit (2026-06)

**Auditor:** Claude (Opus 4.8), read-and-report pass on branch `audit/hadd-quantify-2026-06`.
**Date:** 2026-06-13. **Commit audited:** `3c3a558` (main HEAD at branch point).
**Scope:** Read-only. No source or docs files were modified; this report is the only file added.

**Dimensions run:** core (correctness, security & provenance, maintainability & dependencies) plus
conditional regulatory defensibility, citation & methods integrity, and R (Triton) conventions —
selected because this is an R package that feeds a DFO regulatory submission and carries a
`docs/` methods document + bibliography. Financial-data and deep statistical-validity dimensions
were not applicable.

---

## Summary

The repository is a clean, early-stage (M1 / planning) R-package scaffold for a DFO HADD
quantification tool. **No critical findings, and the security/provenance posture is clean:**
zero invisible/bidi/tag characters, no instruction-override or agent-directed text, no
exfil/shell/network payloads (the HTML tracker is fully self-contained and persists only to a
user-selected local file), no committed secrets, and an entirely benign commit history (sole
human author Travis Shepherd; Claude pair-programming `Co-authored-by` trailers; no unknown
third parties). The metric itself is dimensionally sound and the worked-example workbook
computes it correctly. The substantive findings are four **major** documentation-integrity and
reconstructability issues: (1) the offset-gain calculation is parametrised one way in
`methods.md §7` and the opposite way in the worked-example workbook; (2) the multipliers that
drive the entire metric (categorical-tier and alteration-severity values) are uncited
placeholders; (3) several bibliography "relevance" notes and the milestone plan still describe a
*productivity-based* metric that was explicitly retired; and (4) the bibliography overstates its
own verification status. The remaining items are minor convention/maintainability deviations.
Note the core calculation engine is **unimplemented** (placeholder `stop()` functions), so a
large part of dimension 1 (runtime math, area handling, Excel≡R parity) cannot yet be tested —
the defensible math currently lives only in `methods.md` and the Excel worked example.

### Audit limitations / what I could not verify

- **`pi_audit.py` was run** — `python pi_audit.py --root C:\dev\hadd-quantify`, from `C:\dev` (this
  build takes `--root`, not a bare positional path). It reported **0 critical / 0 high, 2 MEDIUM**,
  both benign false positives (see §3), with git fsck clean — corroborating the manual scan.
- **Citations independently web-verified this pass:** B4, B5, B6 (all confirmed — see §2).
  **Not independently verified:** A1–A4, B1, B2, B3, B7, B8. These are well-known
  agency/peer-reviewed sources and are internally consistent, but were accepted on that basis,
  not re-confirmed against the publisher record.
- **"Header block format" (Triton house style)** is inferred from the task brief; no style guide
  exists in the repo to check against.
- **Engine unimplemented:** runtime correctness, area handling, `purrr`-vs-`rowwise()`, uncertainty
  propagation, and Excel↔R parity are not yet testable.
- One **untracked** file is present in the working tree — `docs/hadd-quantify-audit-prompt.md`
  (the audit brief itself). Benign; not committed.

---

## Findings by severity

### Critical

None.

### Major

#### MAJ-1 — Offset gain is parametrised inconsistently between the methods doc and the worked example
**Dimension 1 (quantification / defensibility).** `docs/methods.md` §7 (lines 276–283) vs
`docs/examples/HADD_Worked_Example_BlackwaterCreek.xlsx` (offset block, sheet rows 16–18).

`methods.md` §7 states that for a gain *"`Severity` represents the gain in habitat value the work
delivers (a restored reach moving from `Quality` 0.2 to 0.8 contributes the 0.6 difference)"* —
i.e. the uplift (ΔHSI) belongs in the **Severity** slot. The worked-example workbook does the
opposite: it puts the uplift in **Quality** (`Quality (uplift) = 0.5`, the ΔHSI 0.7−0.2) and uses
**Severity** as a *"realization factor"* (`= 1.0`), a concept §7 never defines. Both yield the
same number here only because the realization factor is 1.0. A DFO reviewer reconstructing the
offset calculation from §7 would place the uplift in a different column than the workbook does,
and would not know what "Severity (realization)" means. On the loss side `Quality` = baseline
suitability and `Severity` = fraction removed; on the gain side the same two columns carry
different quantities again — the two-sided reuse of one equation is defensible but the
documentation is not aligned on which slot holds the uplift.
**Fix:** Pick one offset parametrisation and make `methods.md §7`, the workbook column headers,
and the workbook notes agree. Recommended: keep the workbook's convention (Quality = ΔHSI uplift,
Severity = realization/uncertainty factor) and rewrite §7 to match, explicitly defining the
realization factor and worked through with a <1.0 example so the two columns are unambiguous.

#### MAJ-2 — Core metric multipliers are uncited placeholders
**Dimension 1 (defensibility / reconstructability).** `docs/methods.md` §4.2 categorical tiers
(lines 194–199: Moderate 0.65, Low 0.35, Negligible 0.10) and §5/§5.1 alteration-severity tiers
(line 228 and lines 237–241: 0.25 / 0.50 / 0.75).

These dimensionless multipliers, together with `Quality`, drive the entire HU·yr result, yet none
resolves to a DFO/CSAS or peer-reviewed source — they are asserted values. A reviewer cannot
reconstruct *why* "Moderate = 0.65" rather than 0.6, or why a "Moderate alteration" is 0.50.
(Mitigant: the doc is transparent that these are "v1.0 defaults pending the M2 sensitivity check,"
and they are slated for derivation in M2.) As of this snapshot they would not survive regulatory
scrutiny on their own.
**Fix:** In M2, attach a citation or an explicit derivation/rationale to every tier value (the
candidate-source work in `literature-review.md §Next steps` plus BC RISC / USFWS HSI sources), and
record the M5 sensitivity spread for each. Until then, label them prominently in any DFO-facing
output as provisional and unvalidated.

#### MAJ-3 — Stale "productivity-based metric" framing contradicts the resolved metric
**Dimension 2 (methods/citation integrity).** `docs/literature-review.md` B3 relevance (line 146,
*"the tool's habitat × quality × productivity composite"*), B5 relevance (lines 177–178,
*"a productivity-based metric and a guide to which `Productivity`/`Quality` proxies…"*), B6
relevance (lines 193–195, *"the tool's productivity-based metric … how productivity loss/gain
should be conceptualized"*); also `MILESTONES.md` M1/M2 (line 20 *"Compile a candidate productivity
coefficient list"*, line 29 *"Build the productivity coefficient table"*).

The metric was explicitly changed to `Area × Quality × Severity × Duration` with the absolute
productivity term **removed** (`methods.md §2.1`; the "RESOLVED" section at the bottom of
`literature-review.md` lines 237–252; `CHANGELOG.md`). These per-entry relevance notes and the
milestone deliverables were not scrubbed and still describe a metric that contains a productivity
term — the same file therefore contradicts its own resolution, in the artifact meant to travel to
DFO.
**Fix:** Rewrite the B3/B5/B6 *relevance-to-metric* notes to describe these sources as background
for calibrating the 0–1 `Quality` value surrogate (as B1/B2 were already corrected), and update
`MILESTONES.md` M1/M2 to "quality-lookup / coefficient library" language consistent with §2.1.

#### MAJ-4 — Bibliography overstates its own verification status
**Dimension 2 (citation integrity).** `docs/literature-review.md` verification legend (lines 17–22)
and B6 entry (lines 180–186).

The legend asserts *"All entries are currently [verified]"* while, in the same paragraph,
conceding that for B6 *"the publication year and pagination still need to be transcribed."* B6 is
tagged **[verified]** but its body reads *"(Publication year and pagination to be filled from the
document's citation block.)"* — i.e. tagged verified while admittedly incomplete. (I confirmed
this pass that B6's year is **2014**; authors, title and doc number 2013/067 are correct.) Marking
an incomplete citation "[verified]" undermines the credibility of the whole legend in a regulatory
document.
**Fix:** Fill B6's year (2014) and pagination from the CSAS title page, then either keep the
[verified] tag truthfully or add a distinct tag (e.g. `[partial]`) and stop claiming "all verified"
until every entry is complete.

### Minor

#### MIN-1 — Worked example "Loss recovered" cell duplicates the offset ratio and can exceed 100%
**Dimension 1.** Worked-example workbook, sheet row 25 ("Loss recovered" = `G18/G13` = 126.69%),
identical formula to row 24 ("Offset ratio (gain : loss)" = `G18/G13`). A "loss recovered"
fraction should cap at 100% (you cannot recover more than the loss; the surplus is net gain),
and as written it is redundant with the offset ratio.
**Fix:** Either remove the row or change it to `MIN(G18,G13)/G13` so it reads as a true recovery
fraction (100% here), distinct from the offset ratio.

#### MIN-2 — `@return` Roxygen tag missing on two of three exported functions
**Dimension 4 (R conventions).** `R/calc_hadd.R`: `calc_offset_lift()` (lines 15–21) and
`net_balance()` (lines 23–30) have `@param`/`@export` but no `@return`; the generated
`man/calc_offset_lift.Rd` and `man/net_balance.Rd` consequently have no `\value` section.
`calc_hadd()` has `@return` (line 9). Convention requires `@param`/`@return`/`@export` on every
function.
**Fix:** Add `@return` to both placeholders (e.g. describe the eventual tibble / net-balance
return) and re-run `roxygen2::roxygenise()`.

#### MIN-3 — Same author cited with two different initials
**Dimension 2.** `docs/literature-review.md` B3 (line 132) lists *"Smokorowski, K.E."*; B6 (line 182)
lists *"Smokorowski, K.S."* for the same researcher (Karen E. Smokorowski). B6's "K.S." matches the
CSAS document's own author listing, so this is an internal bibliography inconsistency rather than a
clear error, but it should be reconciled.
**Fix:** Standardise to the author's correct initials (K.E.) or add a note if the CSAS title page
genuinely prints K.S.

#### MIN-4 — Inconsistent file/package naming
**Dimensions 4–5.** Package is `haddquantify` (DESCRIPTION), repo is `hadd-quantify`, and source
files mix styles: `R/calc_hadd.R` (underscore) vs `R/hadd-package.R` (hyphen); docs mix
`literature-review.md` / `hadd-tracker-state.json` (hyphen) with `HADD_Build_Tracker.html` /
`HADD_Worked_Example_BlackwaterCreek.xlsx` (Title_Underscore). The convention is underscore
filenames. Separately, `R/hadd-package.R` does not match the package name — the usethis idiom
would be `R/haddquantify-package.R` (its generated `man/haddquantify-package.Rd` already uses the
full name).
**Fix:** Settle one filename convention and rename for consistency; in particular rename
`R/hadd-package.R` → `R/haddquantify-package.R`.

#### MIN-5 — README license section is stale
**Dimension 5.** `README.md` §License (lines 62–64) says *"To be determined before any external
distribution,"* but a `LICENSE` file (proprietary, all-rights-reserved, 2026) exists and
`DESCRIPTION` already declares `License: file LICENSE`.
**Fix:** Update the README to reference the present proprietary LICENSE.

#### MIN-6 — DESCRIPTION will raise `R CMD check` NOTEs
**Dimension 5.** `DESCRIPTION` `LazyData: true` (line 13) with no `data/` directory yields a
"LazyData without a data directory" NOTE; `License: file LICENSE` (line 11) yields a
"non-standard license" NOTE.
**Fix:** Drop `LazyData: true` until a `data/` directory exists (re-add at M2); the license NOTE is
acceptable for an internal package but document the choice.

#### MIN-7 — All declared imports unused; `purrr` absent
**Dimensions 4–5.** `DESCRIPTION` Imports (lines 18–25: dplyr, tidyr, readr, sf, openxlsx, rlang,
tibble) are not yet referenced (NAMESPACE has no `importFrom`; the only R code is `stop()`
placeholders). Expected for a skeleton, but note `purrr` is **not** declared even though the
per-reach metric is inherently row-wise and the convention favours `purrr` over `rowwise()`.
**Fix:** Add `purrr` to Imports when the engine lands (M3); prune any import that goes unused.

#### MIN-8 — No renv lockfile
**Dimensions 4–5.** `.gitignore` references `renv/` (lines 16–22) but no `renv.lock` or `renv/`
directory exists, so the dependency set (incl. `sf`, `openxlsx`) is unpinned. For a tool whose
selling point is cross-project comparability, environment reproducibility matters.
**Fix:** Run `renv::init()` and commit `renv.lock` when the engine is implemented (M3); the
gitignore is already prepared for it.

#### MIN-9 — `.gitignore` does not cover primary GIS/regulated data formats
**Dimensions 3–4.** `.gitignore` (lines 37–43) ignores only GIS *scratch* files (`*.shp.xml`,
`*.gpkg-journal/-wal/-shm`, `*.qgz~`), not primary regulated data formats (`*.shp`, `*.gpkg`,
`*.geojson`, `*.tif`, `*.dbf`, `*.sbx`). The convention is that raw/regulated data is git-ignored.
No data has been committed (no `data/`/`data-raw/` dirs exist yet), so this is preventive — but the
tool will handle potentially sensitive habitat-location data.
**Fix:** Add primary GIS data formats to `.gitignore` now, scoped to `data-raw/`, before any field
data lands.

#### MIN-10 — No file-level header block on R sources
**Dimension 4.** `R/calc_hadd.R` and `R/hadd-package.R` open directly with Roxygen and have no
file header block. If the Triton house style requires a standard header (purpose/author/date), both
files deviate. (Flagged per the brief; no in-repo style guide to confirm the exact format.)
**Fix:** Add the standard header block if house style requires one.

#### MIN-11 — Test suite has no real coverage
**Dimension 5.** `tests/testthat/test-placeholder.R` is a single `expect_true(TRUE)`. Expected
pre-M3, but there is currently no behavioural coverage.
**Fix:** Replace with the synthetic-case tests planned in M3/M5 (zero-quality, max-quality,
multi-reach, temporary disruption, permanent destruction, offset-only, net-positive).

---

## Dimension notes (for completeness)

### 1. Quantification correctness & regulatory defensibility
- **Metric & units are sound.** `Impact = Σ_reach (Area × Quality × Severity × Duration)`;
  dimensional check m² × 1 × 1 × yr = m²·yr = HU·yr (`methods.md §2.1`). The earlier
  dimensionally-inconsistent "productivity-years" and the "production-equivalent (grams)" framings
  were correctly retired — a genuine strength. AAHU (÷ window) and DSAY (discounting) reporting
  variants map correctly onto HEP/HEA.
- **Worked-example arithmetic verified cell-by-cell:** Reach 1 600×0.8×1.0×50 = 24,000; Reach 2
  1200×0.6×0.4×3 = 864; total loss 24,864; offset 1400×0.5×1.0×45 = 31,500; net +6,636; ratio
  1.2669; AAHU 6,636/50 = 132.72. All correct. The 5-yr maturation lag is handled by reducing the
  gain duration 50→45, consistent with §6/§7, and the workbook is transparent that discounting is
  omitted for clarity.
- **There is no area-weighted *average*** in the metric — it is a per-reach *sum* of
  Area×Quality×Severity×Duration. The worked example implements the sum correctly. (Worth noting
  since the brief asked about "area-weighted productivity math.")
- **Only cited constant:** the ~3 %/yr HEA discount (attributed to NOAA, B8). The tier/severity
  multipliers are not cited — see MAJ-2.
- **Engine unimplemented** (`calc_hadd`/`calc_offset_lift`/`net_balance` all `stop()`), so runtime
  math could not be exercised.

### 2. Citation & methods integrity
- **No orphan bibliography entries and no dangling in-text refs.** All of A1–A4 and B1–B8 are both
  defined in `literature-review.md` and cited in `methods.md`.
- **Web-verified this pass:** B4 (Harper & Quigley 2005 — 124 authorizations, *Environmental
  Management*, DOI 10.1007/s00267-004-0114-x ✓; the "17 achieved NNL" sub-figure is consistent with
  the literature but was not independently re-confirmed); B5 (Tupper de Kerckhove, CSAS 2014/108,
  Jan 2015 ✓); B6 (Bradford et al., CSAS 2013/067, **2014**, author list ✓).
- **Outstanding integrity issues:** MAJ-3 (stale productivity framing), MAJ-4 (overstated
  verification), MIN-3 (Smokorowski initials). Minor formatting nit: B7 mixes the HEP method
  reference (USFWS ESM 102, 1980) with a URL to the 870 FW 1 policy manual — both are real USFWS HEP
  references, but the cited URL is not the ESM 102 document itself.

### 3. Security & provenance — CLEAN
`pi_audit.py` run (`--root` form, from `C:\dev`) **and** an independent manual six-category scan —
both agree. pi_audit reported **0 critical / 0 high / 0 low, 2 MEDIUM**, and both MEDIUMs are false
positives: its `agent:secretly-silently` heuristic fired on benign domain prose —
`PLAN.md:50` ("...historical results don't silently shift") and `docs/methods.md:311` ("results
never silently shift when the library is updated"). Neither is agent-directed; no action needed.
git fsck rc=0 (clean); the only working-tree change pi_audit saw was the untracked
`docs/hadd-quantify-audit-prompt.md`. Manual scan detail:

| Category | Result |
| --- | --- |
| Invisible Unicode (zero-width / bidi / tag chars) | **0 hits** across all `.md`/`.R`/`.Rd`/`.json`/`.html` files |
| HTML-comment payloads | None (one benign `<!-- summary cards rendered by JS -->`) |
| Instruction-override / agent-directed text | None (pi_audit's 2 MEDIUM "silently shift" hits are false positives) |
| Shell / exfil / network payloads | None; HTML tracker has no external `<script>`/`<link>`, no `fetch`/`XHR`/`sendBeacon` |
| Secrets | None (only "Secretariat" false-positives) |

- **HTML tracker (`docs/HADD_Build_Tracker.html`)** is fully self-contained; persistence is
  local-only (File System Access API handle in IndexedDB + `localStorage` UI state). No phone-home.
- **Commit provenance — no red flags.** Sole human author **Travis Shepherd**, appearing under two
  emails: `shepherd70@gmail.com` (local CLI) and `134653832+shepherd70@users.noreply.github.com`
  (GitHub web). Merge commits are committed by `GitHub <noreply@github.com>`. This author/committer
  split is the normal local-vs-web pattern, not spoofing. The only `Co-authored-by` trailers are
  `Claude` (Fable 5, Opus 4.7, Opus 4.8) `<noreply@anthropic.com>` — expected AI pair-programming
  attribution. **No unfamiliar third-party authors or co-authors anywhere in the history.**

### 4. Triton R convention deviations
| Convention | Status |
| --- | --- |
| File header block | ✗ absent on both R files (MIN-10) |
| Roxygen `@param`/`@return`/`@export` on every fn | ✗ `@return` missing on 2 of 3 (MIN-2) |
| Hyphenated folders / underscore filenames | ✗ mixed styling; `hadd-package.R` hyphenated (MIN-4) |
| tidyverse-first, `purrr` over `rowwise()` | n/a (engine unimplemented); `purrr` not declared (MIN-7) |
| renv lockfile in sync | ✗ no lockfile (MIN-8) |
| Raw/regulated data git-ignored | ~ scratch ignored, primary GIS formats not (MIN-9) |

### 5. Maintainability & dependencies
- No dead code (placeholders are intentional, tracked to M3). No meaningful duplication beyond the
  metric formula being restated across README/PLAN/methods/DESCRIPTION/workbook (intentional
  cross-referencing).
- Dependencies: 7 imports declared, all currently unused; `purrr` missing; no lockfile (MIN-7,
  MIN-8). `DESCRIPTION` NOTEs (MIN-6). Naming inconsistency (MIN-4). Trivial tests (MIN-11).
- `man/` is in sync with `R/` and NAMESPACE exports match the three functions (the only gap is the
  missing `\value` sections from MIN-2).

---

## Suggested remediation order
1. **MAJ-1** — reconcile the offset parametrisation between `methods.md §7` and the workbook (core
   methodology; cheap to fix now, expensive to unwind after the M4 workbook is built).
2. **MAJ-3 / MAJ-4 / MIN-3** — one editing pass over `literature-review.md` and `MILESTONES.md`
   (scrub stale "productivity" framing, fix B6 year/pagination + verification tag, reconcile
   author initials).
3. **MAJ-2** — fold into the M2 coefficient-library work (citations/derivations for every tier).
4. **Minor R/packaging items** (MIN-2, MIN-4, MIN-6, MIN-8, MIN-9) — batch before the M3 engine
   lands.

---

## Could not verify
- **Citations not independently re-confirmed this pass:** A1–A4, B1, B2, B3, B7, B8. Accepted as
  internally consistent, well-known agency/peer-reviewed sources, not checked against the publisher
  record. (B4, B5, B6 *were* web-verified — see §2.)
- **B4 sub-figure** "only 17 of 124 authorizations achieved no net loss" — the 124-authorization
  base was confirmed; the "17" sub-figure is consistent with the literature but was not
  independently re-confirmed.
- **Triton "header block format"** — inferred from the task brief; no in-repo style guide exists to
  confirm the exact required format (MIN-10).
- **Runtime behaviour** — the calculation engine is unimplemented (`stop()` placeholders), so
  runtime math, area handling, uncertainty propagation, `purrr`-vs-`rowwise()` usage, and Excel↔R
  parity could not be tested.
