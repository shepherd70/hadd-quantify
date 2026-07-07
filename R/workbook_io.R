# Design (author decision): R is the AUTHORITATIVE calculator. The workbook is a
# *verified view* of the engine's results, not a parallel calculator - Excel == R is
# enforced by hq_verify_workbook(), not by live in-cell formulas. One engine, one
# source of truth (DFO-defensibility). Live-formula Excel independence is out of scope
# for v1.

#' Write a DFO-ready HADD workbook
#'
#' M4 R-to-Excel handoff (t45/t46/t49/t50/t53): runs the engine and writes a
#' version-stamped workbook with the inputs, the (read-only) coefficient library
#' used, the per-reach/per-offset results, and the net-balance ledger on both the
#' 0% and 3% bases.
#'
#' @param reaches Reaches table for [calc_hadd()].
#' @param offsets Optional offsets table for [calc_offset_lift()].
#' @param path Output `.xlsx` path.
#' @param conventions Versioned library conventions (defaults to [hq_conventions]).
#' @param provenance Optional extra Meta rows recording how the inputs were produced
#'   (e.g. `quality_method`, `classifier_version`, `map_version`, accuracy). A named
#'   character vector (`c(field = "value")`) or a data frame with `field` + `value`
#'   columns; appended to the version-stamped Meta sheet.
#' @param interval Optional coefficient-uncertainty envelope to record on an added
#'   `Uncertainty` sheet: an [hq_calc_interval()] result, or `TRUE` to compute it from
#'   `reaches`/`offsets`. The point `Balance` sheet is unchanged (so
#'   [hq_verify_workbook()] still applies).
#' @param quality_method Optional name of the quality-scoring method of record
#'   (`categorical` / `fhap` / `hsi` / `remote_sensing`; see [hq_resolve_quality()]).
#'   Defaults to `attr(reaches, "quality_method")`. When set it is recorded on the Meta
#'   sheet and a read-only **Quality Scoring** sheet documents how each reach's `quality`
#'   was derived (methods.md §4.4).
#' @return `path`, invisibly.
#' @export
hq_write_workbook <- function(reaches, offsets = NULL, path, conventions = hq_conventions,
                              provenance = NULL, interval = NULL,
                              quality_method = attr(reaches, "quality_method")) {
  loss <- calc_hadd(reaches, conventions)
  gain <- if (!is.null(offsets)) calc_offset_lift(offsets, conventions) else NULL
  gain_for_bal <- if (!is.null(gain)) gain else tibble::tibble(gain_hu_yr = 0, gain_dsay = 0)
  balance <- net_balance(loss, gain_for_bal)
  ver <- attr(conventions, "library_version")
  if (is.null(ver)) ver <- "unversioned"

  iv <- if (isTRUE(interval)) hq_calc_interval(reaches, offsets, conventions)
        else if (inherits(interval, "hq_interval")) interval else NULL

  wb <- openxlsx::createWorkbook()

  meta <- data.frame(
    field = c("tool", "metric", "coefficient_library_version", "provenance"),
    value = c("haddquantify", "habitat-unit-years (HU.yr); 3% companion in DSAYs",
              ver, "provisional v1.0 - see docs/coefficient-sourcing-proposal.md"),
    stringsAsFactors = FALSE)
  if (!is.null(quality_method)) {
    meta <- rbind(meta, data.frame(field = "quality_method", value = as.character(quality_method)))
  }
  if (!is.null(provenance)) meta <- rbind(meta, .hq_provenance_df(provenance))
  openxlsx::addWorksheet(wb, "Meta")
  openxlsx::writeData(wb, "Meta", meta)

  openxlsx::addWorksheet(wb, "Reaches")
  openxlsx::writeData(wb, "Reaches", as.data.frame(reaches))
  if (!is.null(offsets)) {
    openxlsx::addWorksheet(wb, "Offsets")
    openxlsx::writeData(wb, "Offsets", as.data.frame(offsets))
  }

  openxlsx::addWorksheet(wb, "Coefficients")
  .write_blocks(wb, "Coefficients", list(
    `Library version` = data.frame(coefficient_library_version = ver),
    `Quality condition tiers` = as.data.frame(hq_quality_tiers),
    `FHAP condition crosswalk` = as.data.frame(hq_fhap_tiers),
    `Severity tiers` = as.data.frame(hq_severity_tiers),
    `Habitat-type base values` = as.data.frame(hq_habitat_base)))

  if (!is.null(quality_method)) {
    openxlsx::addWorksheet(wb, "Quality Scoring")
    .write_blocks(wb, "Quality Scoring",
                  stats::setNames(list(.hq_quality_scoring_df(reaches, quality_method)),
                                  sprintf(paste0("Quality method of record: %s - Quality resolved in R ",
                                                 "(hq_resolve_quality); held constant across the project ",
                                                 "(methods.md 4). This sheet documents the derivation."),
                                          quality_method)))
  }

  openxlsx::addWorksheet(wb, "Results")
  .write_blocks(wb, "Results", c(
    list(`Per-reach loss` = as.data.frame(loss)),
    if (!is.null(gain)) list(`Per-offset gain` = as.data.frame(gain)) else NULL))

  openxlsx::addWorksheet(wb, "Balance")
  openxlsx::writeData(wb, "Balance", as.data.frame(balance))   # clean table at A1 (machine-readable)

  if (!is.null(iv)) {
    openxlsx::addWorksheet(wb, "Uncertainty")
    .write_blocks(wb, "Uncertainty", list(
      `Coefficient-uncertainty envelope (not a probabilistic CI) - see methods.md 9 / hq_calc_interval` =
        as.data.frame(iv$balance)))
  }

  openxlsx::saveWorkbook(wb, path, overwrite = TRUE)
  invisible(path)
}

# Per-reach quality-derivation table for the Quality Scoring sheet: reach id + the
# method's input columns that are present + the resolved quality.
.hq_quality_scoring_df <- function(reaches, method) {
  reaches <- as.data.frame(reaches, stringsAsFactors = FALSE)
  n <- nrow(reaches)
  rid <- if ("reach_id" %in% names(reaches)) reaches$reach_id else paste0("reach_", seq_len(n))
  in_cols <- switch(method,
    categorical    = c("tier", "habitat_type"),
    fhap           = c("fhap_rating", "habitat_type"),
    hsi            = grep("^si_", names(reaches), value = TRUE),
    remote_sensing = c("habitat_type", "tier", "class_prob"),
    character(0))
  in_cols <- intersect(in_cols, names(reaches))
  out <- data.frame(reach_id = rid, stringsAsFactors = FALSE)
  if (length(in_cols)) out <- cbind(out, reaches[, in_cols, drop = FALSE])
  out$quality <- if (!is.null(reaches$quality)) reaches$quality else NA_real_
  out
}

# Normalise a provenance argument (named vector or field/value data frame) to a
# two-column field/value data frame for the Meta sheet.
.hq_provenance_df <- function(p) {
  if (is.data.frame(p)) {
    if (!all(c("field", "value") %in% names(p))) {
      stop("provenance data frame needs `field` and `value` columns", call. = FALSE)
    }
    data.frame(field = as.character(p$field), value = as.character(p$value),
               stringsAsFactors = FALSE)
  } else if (!is.null(names(p)) && all(nzchar(names(p)))) {
    data.frame(field = names(p), value = as.character(unname(p)), stringsAsFactors = FALSE)
  } else {
    stop("provenance must be a named vector or a field/value data frame", call. = FALSE)
  }
}

# Write named data.frame blocks stacked down a sheet, each under a label row.
.write_blocks <- function(wb, sheet, blocks) {
  r <- 1L
  for (nm in names(blocks)) {
    openxlsx::writeData(wb, sheet, nm, startRow = r, startCol = 1)
    r <- r + 1L
    df <- blocks[[nm]]
    openxlsx::writeData(wb, sheet, df, startRow = r, startCol = 1)
    r <- r + nrow(df) + 2L
  }
  invisible(NULL)
}

#' Read the input tables back from a HADD workbook
#'
#' M4 Excel-to-R (t51): reads the `Reaches` (and `Offsets`) sheets into tibbles.
#'
#' @param path A workbook written by [hq_write_workbook()].
#' @return A list with `reaches` and (possibly `NULL`) `offsets` tibbles.
#' @export
hq_read_inputs <- function(path) {
  sheets <- openxlsx::getSheetNames(path)
  if (!"Reaches" %in% sheets) stop("workbook has no 'Reaches' sheet", call. = FALSE)
  reaches <- tibble::as_tibble(openxlsx::read.xlsx(path, sheet = "Reaches"))
  offsets <- if ("Offsets" %in% sheets) tibble::as_tibble(openxlsx::read.xlsx(path, sheet = "Offsets")) else NULL
  list(reaches = reaches, offsets = offsets)
}

#' Verify a workbook: Excel results equal a fresh R recompute
#'
#' M4 parity check (t51/t60): re-reads the inputs, recomputes the balance with the
#' engine, and compares it to the balance stored in the workbook. Catches any
#' manual edit that broke the numbers.
#'
#' @param path A workbook written by [hq_write_workbook()].
#' @param conventions Versioned library conventions (defaults to [hq_conventions]).
#' @param tol Absolute tolerance for the comparison.
#' @return A list: `ok` (logical), `max_diff`, `recomputed`, `stored`.
#' @export
hq_verify_workbook <- function(path, conventions = hq_conventions, tol = 1e-6) {
  inp <- hq_read_inputs(path)
  loss <- calc_hadd(inp$reaches, conventions)
  gain <- if (!is.null(inp$offsets)) calc_offset_lift(inp$offsets, conventions) else
    tibble::tibble(gain_hu_yr = 0, gain_dsay = 0)
  recomputed <- net_balance(loss, gain)
  stored <- tibble::as_tibble(openxlsx::read.xlsx(path, sheet = "Balance"))
  cols <- c("total_loss", "total_gain", "net")
  if (nrow(stored) != nrow(recomputed) || !all(cols %in% names(stored))) {
    return(list(ok = FALSE, max_diff = Inf, recomputed = recomputed, stored = stored))
  }
  diffs <- abs(as.matrix(recomputed[cols]) - as.matrix(stored[cols]))
  list(ok = all(diffs <= tol), max_diff = max(diffs), recomputed = recomputed, stored = stored)
}
