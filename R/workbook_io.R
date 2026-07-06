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
#' @return `path`, invisibly.
#' @export
hq_write_workbook <- function(reaches, offsets = NULL, path, conventions = hq_conventions) {
  loss <- calc_hadd(reaches, conventions)
  gain <- if (!is.null(offsets)) calc_offset_lift(offsets, conventions) else NULL
  gain_for_bal <- if (!is.null(gain)) gain else tibble::tibble(gain_hu_yr = 0, gain_dsay = 0)
  balance <- net_balance(loss, gain_for_bal)
  ver <- attr(conventions, "library_version")
  if (is.null(ver)) ver <- "unversioned"

  wb <- openxlsx::createWorkbook()

  openxlsx::addWorksheet(wb, "Meta")
  openxlsx::writeData(wb, "Meta", data.frame(
    field = c("tool", "metric", "coefficient_library_version", "provenance"),
    value = c("haddquantify", "habitat-unit-years (HU.yr); 3% companion in DSAYs",
              ver, "provisional v1.0 - see docs/coefficient-sourcing-proposal.md")))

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
    `Severity tiers` = as.data.frame(hq_severity_tiers),
    `Habitat-type base values` = as.data.frame(hq_habitat_base)))

  openxlsx::addWorksheet(wb, "Results")
  .write_blocks(wb, "Results", c(
    list(`Per-reach loss` = as.data.frame(loss)),
    if (!is.null(gain)) list(`Per-offset gain` = as.data.frame(gain)) else NULL))

  openxlsx::addWorksheet(wb, "Balance")
  openxlsx::writeData(wb, "Balance", as.data.frame(balance))   # clean table at A1 (machine-readable)

  openxlsx::saveWorkbook(wb, path, overwrite = TRUE)
  invisible(path)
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
