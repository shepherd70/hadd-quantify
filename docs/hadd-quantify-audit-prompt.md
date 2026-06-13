# hadd-quantify — Deep Audit Prompt

Findings-first audit prompt for the `hadd-quantify` repo. Run it in Claude Code
launched from the repo (or from `C:\dev`). The pass produces a report and changes
nothing until you've triaged it.

> Reuse note: bump the `2026-06` token in the branch name and report filename
> each time you run this.

## Prompt

Start a new branch `audit/hadd-quantify-2026-06` before anything else. This is a
read-and-report pass — do not modify any source or docs files.

Audit the hadd-quantify repo and write findings to
`docs/hadd-quantify-audit-2026-06.md`. Read the actual files before assessing —
don't infer from names.

Cover these dimensions, in priority order:

1. **Quantification correctness & regulatory defensibility** — trace every
   productivity/habitat figure and offsetting calculation. Check unit
   consistency, the area-weighted productivity math, and any hard-coded constant
   or coefficient — each should resolve to a cited DFO/CSAS source. Flag anything
   a reviewer couldn't reconstruct from the code or that wouldn't survive
   regulatory scrutiny.

2. **Citation & methods integrity (docs/)** — verify in-text CSAS/DFO citations
   resolve to bibliography entries and vice versa (no orphans, no dangling refs).
   Check that each claim matches what its cited source actually says, and that
   citation formatting is internally consistent. Flag any citation you can't
   verify rather than assuming it's correct.

3. **Security & provenance** — run `pi_audit.py` (the six-category injection
   auditor) against this repo instead of hand-scanning. From `C:\dev`:
   `python pi_audit.py C:\dev\hadd-quantify` — scoping it to the repo path keeps
   its CSV/JSON report files out of the tree. It covers instruction-override,
   agent-directed text, shell/exfil payloads, invisible Unicode (zero-width /
   bidi / tag chars), HTML-comment payloads, and a secrets check, and bumps
   severity on agent-instruction files (CLAUDE.md, .cursorrules, etc.). Triage
   its hits: separate genuinely injected content from benign self-references —
   this audit report, any docs about injection, the auditor itself. Then do the
   one thing pi_audit doesn't: check commit provenance — author/committer email
   splits and any unfamiliar Co-authored-by trailer in the history.

4. **Triton R convention deviations** — flag (don't fix) departures from: header
   block format; Roxygen2 `@param`/`@return`/`@export` on every function;
   hyphenated folders / underscore filenames; tidyverse-first with `purrr` in
   place of `rowwise()`; renv lockfile in sync; raw/regulated data git-ignored.

5. **Maintainability & dependencies** — duplication, dead code, unclear naming,
   unpinned/unused/outdated packages.

For each finding: file + line reference, severity (critical/major/minor),
one-line description, concrete fix. Group by severity, lead with a one-paragraph
summary. Findings only — change nothing. Flag anything you couldn't verify.

If you save the report, commit it on the audit branch with a conventional-commits
message (e.g. `docs: add hadd-quantify code & methods audit (2026-06)`).

## Notes

- **Version-safe invocation.** The bare positional form (`python pi_audit.py <root>`)
  works regardless of which build of the auditor is deployed. If your version has
  `--min-severity high` / `--json <path>`, you can add them; the positional form
  still runs clean on the `--fail-on` / `--fsck-all` build too. Running it from
  `C:\dev` pointed at the repo subdir keeps `pi_audit_findings.csv/.json` from
  landing inside the tree on a change-nothing pass.
- **Triage is load-bearing here.** pi_audit flags *candidates*. This repo trips
  its false positives by nature — the audit report itself contains injection
  phrases, and methods docs discussing data manipulation can match the
  agent-directed patterns. Separate real hits from self-references.
- **Provenance stays manual.** pi_audit scans file *content*, not git history, so
  the author/committer-split and `Co-authored-by` check (the artifacts from the
  injection incident on this repo) has to remain a separate step.
- **Where to keep this file.** It contains injection phrases by design, so if it
  sits under `C:\dev`, pi_audit will flag it as a candidate. Either keep it
  outside the scanned tree or git-ignore it to avoid the recurring false positive.
