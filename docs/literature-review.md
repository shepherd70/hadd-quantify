# Annotated Bibliography — HADD Quantification Tool

**Status:** Living document, started M1 (Weeks 1–3). Feeds the Methods Document v0.1
(`docs/methods.md`) and the candidate coefficient list (tracker tasks t08/t09).

This is the evidence base for the tool's standardization rationale. Sources are grouped
into (A) regulatory and policy context — the framework the metric must satisfy for DFO
submissions — and (B) the scientific and methodological basis for the metric: the
habitat-services accounting frameworks (HEP / HEA) that define the habitat-unit-year unit,
and the fish-habitat productive-capacity science that supports habitat suitability as a
defensible value surrogate.

## Verification legend

Each entry is tagged with how thoroughly its citation has been confirmed:

- **[verified]** — full citation confirmed against the publisher record or official source.

All entries are currently [verified]. The two CSAS documents (B5, B6) were confirmed from
their DFO publication pages / title pages; for B6 the publication year and pagination still
need to be transcribed from the document's own citation block. The HEP and HEA entries
(B7, B8) were confirmed against the USFWS and NOAA official program sources.

All URLs were reachable as of 2026-05-28 (B7, B8 added 2026-05-31).

---

## A. Regulatory & policy context

### A1. Fish and Fish Habitat Protection Policy Statement (2019) — [verified]

> Fisheries and Oceans Canada. 2019. *Fish and Fish Habitat Protection Policy Statement.*
> Effective 28 August 2019. Ottawa: DFO.
> https://www.dfo-mpo.gc.ca/pnw-ppe/policy-politique-eng.html

The Minister-approved policy explaining how DFO implements the fish and fish habitat
protection provisions of the modernized *Fisheries Act* (Bill C-68, Royal Assent
21 June 2019; provisions in force 28 August 2019). Applies to proponents whose works,
undertakings, or activities (WUAs) may cause the death of fish (other than by fishing)
or the harmful alteration, disruption, or destruction (HADD) of fish habitat. Explicitly
"for information purposes only" — the Act and Regulations prevail in any conflict.
Reviewed at least every five years.

**Relevance to metric.** Defines the regulatory object the tool quantifies (HADD) and
the avoid → mitigate → offset hierarchy the net-balance ledger operationalizes. The
prediction/offset/verification lifecycle the tool spans maps onto this policy's
implementation expectations.

### A2. Authorizations Concerning Fish and Fish Habitat Protection Regulations — [verified]

> *Authorizations Concerning Fish and Fish Habitat Protection Regulations*, SOR/2019-286.
> Registered 8 August 2019. Canada Gazette, Part II, Vol. 153, No. 17.
> https://laws-lois.justice.gc.ca/eng/regulations/SOR-2019-286/
> Gazette: https://gazette.gc.ca/rp-pr/p2/2019/2019-08-21/html/sor-dors286-eng.html

Sets out the information and documentation a proponent must submit to obtain a
*Fisheries Act* authorization for works/activities resulting in the death of fish and
the HADD of fish habitat, plus the scheme for amending, suspending, or cancelling
authorizations. Replaced SOR/2013-191 (Applications for Authorization under
Paragraph 35(2)(b)).

**Relevance to metric.** Defines the submission artifact the workbook must support and
the information set a DFO-ready summary sheet should carry. The offset-requirement
provisions are what the tool's gain/loss balance feeds.

### A3. Pathways of Effects (PoE) framework — [verified]

> Fisheries and Oceans Canada. *Pathways of Effects.* Ottawa: DFO.
> https://www.dfo-mpo.gc.ca/pnw-ppe/pathways-sequences/index-eng.html

PoE diagrams link classes of in/near-water activities to the stressors they cause and,
in turn, to ultimate effects on fish and fish habitat. Each pathway (activity → stressor
→ effect) is a point at which mitigation can be applied. DFO maintains topic-specific
pathways (e.g., grading, placement of material/structures, fish passage).

**Relevance to metric.** The PoE activity → stressor → effect logic is the natural basis
for the tool's `Severity` rubric: it characterizes *which* effect a given activity
produces and *how* it maps to alteration vs. disruption vs. destruction.

### A4. Policy for Applying Measures to Offset Harmful Impacts to Fish and Fish Habitat — [verified]

> Fisheries and Oceans Canada. 2019. *Policy for Applying Measures to Offset Harmful
> Impacts to Fish and Fish Habitat.* (Offsetting Policy.) December 2019. Ottawa: DFO.
> https://www.dfo-mpo.gc.ca/pnw-ppe/documents/reviews-revues/policies-politiques/offsetting-policy-politiques-mesures-compensation-eng.pdf

Updates DFO's offsetting policy to align with the modernized *Fisheries Act*. Built on
the avoid → mitigate → offset hierarchy: proponents must demonstrate avoidance and
mitigation have been fully applied before offsetting residual harm. Defines the three
measures and notes monitoring/reporting may be conditions of authorization.

**Relevance to metric.** This is the policy basis for the tool's offset (gain) side and
the net-balance ledger. Equivalency and offset-ratio expectations here directly shape
how `calc_offset_lift()` and `net_balance()` should behave and report.

---

## B. Scientific basis — productivity-based habitat accounting

### B1. Randall & Minns (2000) — production per unit biomass / Habitat Productivity Index — [verified]

> Randall, R.G., and Minns, C.K. 2000. Use of fish production per unit biomass ratios for
> measuring the productive capacity of fish habitats. *Canadian Journal of Fisheries and
> Aquatic Sciences* 57(8): 1657–1667. DOI: 10.1139/f00-103.

Proposes the Habitat Productivity Index, HPI = Σ (B × P/B) over species in a habitat,
where B is average seasonal biomass and P/B is the production-to-biomass ratio (per
year). Derives species-specific P/B ratios for 79 freshwater fish species of eastern
Canada via allometry with weight-at-maturity and life expectancy.

**Relevance to metric (background).** Informed an earlier absolute-production framing of the
metric. Under the adopted **habitat-unit-year** metric (methods.md §2 and the resolution
below), P/B does not appear as a multiplied term; it is retained as background for
interpreting the relative ecological value of habitat types when calibrating the `Quality`
suitability lookups.

### B2. Randall (2002) — allometric P/B ratios for salmonids — [verified]

> Randall, R.G. 2002. Using allometry with fish size to estimate production to biomass
> (P/B) ratios of salmonid populations. *Ecology of Freshwater Fish* 11(3): 196–202.
> DOI: 10.1034/j.1600-0633.2002.00012.x.

Method for estimating P/B from fish size for salmonid populations — directly supports
deriving productivity coefficients for the lotic, salmonid-relevant habitats in the
tool's scope.

**Relevance to metric (background).** A defensible method for P/B values. Like [B1], it is
background under the habitat-unit-year metric — useful for calibrating the relative value of
salmonid habitat types in the `Quality` lookups, not a term in the equation.

### B3. Minns et al. (2011) — direct and indirect estimates of productive capacity — [verified]

> Minns, C.K., Randall, R.G., Smokorowski, K.E., Clarke, K.D., Vélez-Espino, A.,
> Gregory, R.S., Courtenay, S., and LeBlanc, P. 2011. Direct and indirect estimates of
> the productive capacity of fish habitat under Canada's Policy for the Management of
> Fish Habitat: where have we been, where are we now, and where are we going?
> *Canadian Journal of Fisheries and Aquatic Sciences* 68(12): 2204–2227.
> DOI: 10.1139/f2011-130.

Reviews the concept of productive capacity (PC) — central to Canadian fish-habitat
policy since 1986 — and critically surveys approaches to estimating it, grouped by focus
(habitat, individual, population, community–ecosystem). Discusses where habitat-based
surrogates are defensible and where they break down.

**Relevance to metric.** The authoritative methodological survey for choosing among
habitat-, individual-, and population-level productivity estimators. Directly informs the
defensibility argument for the tool's habitat × quality × productivity composite and the
choice of quality-scoring methods.

### B4. Harper & Quigley (2005) — no net loss / compensation effectiveness — [verified]

> Harper, D.J., and Quigley, J.T. 2005. No net loss of fish habitat: a review and
> analysis of habitat compensation in Canada. *Environmental Management* 36(3): 343–355.
> DOI: 10.1007/s00267-004-0114-x.

Reviews 124 habitat-compensation authorizations. Finds that although total compensation
area exceeded impacted area, only 17 authorizations could demonstrably show no net loss,
largely because of inadequate monitoring and qualitative (non-quantitative) assessment.

**Relevance to metric.** Empirical motivation for the whole tool: a *quantitative*,
*standardized*, *version-locked* metric is the response to the qualitative-assessment and
comparability failures this paper documents. Useful framing for the Methods Document's
problem statement and the sensitivity/defensibility report (M5).

### B5. Tupper de Kerckhove (2015) — promising indicators of fisheries productivity — [verified]

> Tupper de Kerckhove, D. 2015. Promising Indicators of Fisheries Productivity for the
> Fisheries Protection Program Assessment Framework. DFO Canadian Science Advisory
> Secretariat (CSAS) Research Document 2014/108. vi + 69 p.
> https://www.dfo-mpo.gc.ca/csas-sccs/publications/resdocs-docrech/2014/2014_108-eng.html

CSAS research document (published January 2015) evaluating candidate indicator metrics
that link changes in habitat and population components to commercial, recreational, or
Aboriginal (CRA) fisheries productivity, in support of the Fisheries Protection Program
assessment framework.

**Relevance to metric.** DFO's own evaluation of which indicators credibly track fisheries
productivity — direct regulator-side support for a productivity-based metric and a guide to
which `Productivity`/`Quality` proxies are defensible.

### B6. Bradford et al. — framework for assessing fisheries productivity (CSAS) — [verified]

> Bradford, M.J., Randall, R.G., Smokorowski, K.S., Keatley, B.E., and Clarke, K.D.
> A framework for assessing fisheries productivity for the Fisheries Protection Program.
> DFO Canadian Science Advisory Secretariat (CSAS) Research Document 2013/067, Pacific
> Region. (Publication year and pagination to be filled from the document's citation block.)
> https://www.dfo-mpo.gc.ca/csas-sccs/publications/resdocs-docrech/2013/2013_067-eng.html

The DFO CSAS framework establishing how to assess fisheries productivity for the (then)
Fisheries Protection Program — the "Bradford et al. productivity framing" called out in the
project plan. It is the conceptual companion to Tupper de Kerckhove (2015) [B5], which
evaluates candidate indicators within this framework.

**Relevance to metric.** DFO's own framework for what "assessing fisheries productivity"
means under the Act — the most direct regulator-side support for the tool's
productivity-based metric and for how productivity loss/gain should be conceptualized
against an impact gradient (relevant to both the `Quality` value surrogate and the
`Severity` rubric).

### B7. U.S. Fish & Wildlife Service — Habitat Evaluation Procedures (HEP) — [verified]

> U.S. Fish and Wildlife Service. 1980. *Habitat Evaluation Procedures (HEP).* Ecological
> Services Manual 102 (ESM 102). Division of Ecological Services, USFWS, Washington, DC.
> Program reference: USFWS Manual 870 FW 1.
> https://www.fws.gov/policy-library/870fw1

Defines the **habitat unit (HU) = Habitat Suitability Index (0–1) × area** and the
**Average Annual Habitat Unit (AAHU)** — HUs accumulated across the analysis years and
annualized over the period of analysis. The standard agency method for expressing habitat
gains and losses as area weighted by suitability and integrated over time.

**Relevance to metric.** The **primary basis for the tool's habitat-unit-year (HU·yr)
metric.** `Area × Quality` is the HEP habitat unit; integrating over `Duration` gives HU·yr;
annualizing gives AAHUs. The HEP precedent that a suitability index is a defensible proxy for
habitat value justifies using `Quality` as the value weight.

### B8. NOAA — Habitat Equivalency Analysis (HEA) — [verified]

> National Oceanic and Atmospheric Administration, Damage Assessment and Restoration Program.
> 2006. *Habitat Equivalency Analysis: An Overview.* (Revised; orig. 1995.) NOAA, Silver
> Spring, MD. https://darrp.noaa.gov/economics/habitat-equivalency-analysis
>
> Supporting peer-reviewed reference: Dunford, R.W., Ginn, T.C., and Desvousges, W.H. 2004.
> The use of habitat equivalency analysis in natural resource damage assessments.
> *Ecological Economics* 48(1): 49–70. DOI: 10.1016/j.ecolecon.2003.07.011.

HEA scales injury and compensatory restoration in **discounted service-acre-years (DSAYs)** —
area × a 0–1 service level × time, with future service discounted (NOAA convention ~3 %/yr).
The established regulatory method for equating habitat losses with offset gains.

**Relevance to metric.** Direct basis for the tool's **offset (gain) side and net-balance
ledger** (methods.md §7): gains and losses are expressed in the same area-×-value-×-time
currency, and HEA's discounting convention is what the tool applies so that delayed offset
gains are not over-credited relative to immediate losses.

---

## Metric unit — RESOLVED (habitat-unit-years)

An early `Area × Quality × Productivity × Severity × Duration` formulation carried a
`Productivity` rate (g·m⁻²·yr⁻¹, per B1/B2); multiplying a per-year rate by `Duration`
cancels the time dimension, so "productivity-years" was a misnomer and the product was really
cumulative grams of production. A subsequent interim resolution named the output
**production-equivalent (grams)** on that P/B basis.

**Current resolution (Methods Document §2.1):** the metric is **habitat-unit-years (HU·yr)**
on the HEP/HEA basis [B7, B8]. The absolute productivity rate is removed from the equation,
which becomes `Area × Quality × Severity × Duration`, where `Quality` is a dimensionless
0–1 habitat-suitability score (methods.md §4) and `Area × Quality` is the HEP habitat unit.
Both earlier labels ("productivity-years", "production-equivalent / grams") are retired. The
P/B literature (B1, B2) is demoted to background — calibrating the relative value of habitat
types in the `Quality` lookups — rather than a term in the equation. Reporting variants:
HU·yr (cumulative), AAHUs (annualized, HEP), DSAYs (discounted, HEA).

## Next steps

- Confirm author lists / document numbers for B5 and B6 against the DFO CSAS portal.
- Begin the quality-scoring lookups (t08/t09) — FHAP grid, categorical tiers, and composite
  HSI suitability curves — seeded from HEP/HSI suitability sources [B7] and BC RISC, scoped
  to Pacific freshwater lotic / salmonid defaults (M2). The P/B literature (B1, B2) is
  retained as background for calibrating relative habitat value, not as a coefficient term.
