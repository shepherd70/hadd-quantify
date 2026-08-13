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
    field = c("tool", "tool_version", "metric", "coefficient_library_version",
              "horizon_years", "headline_rate", "discount_rate", "provenance"),
    value = c("haddquantify", .hq_tool_version(),
              "habitat-unit-years (HU.yr); 3% companion in DSAYs", ver,
              hq_convention("horizon_years", conventions),
              hq_convention("headline_rate", conventions),
              hq_convention("discount_rate", conventions),
              .hq_provenance_caveat()),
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

.hq_tool_version <- function() {
  desc <- utils::packageDescription("haddquantify", fields = "Version")
  if (length(desc) == 1L && !is.na(desc)) as.character(desc) else "unknown"
}

# Meta-sheet provenance caveat, counted from the shipped library rather than
# stated as a constant. Before t26 this cell read "provisional v1.0", which
# survived the lock and shipped on every workbook contradicting the
# coefficient_library_version cell directly above it. Counting the grades keeps
# the DFO-facing claim true as the library moves (methods.md §9).
.hq_provenance_caveat <- function() {
  objs <- list(hq_quality_tiers, hq_fhap_tiers, hq_habitat_base, hq_severity_tiers)
  grades <- unlist(lapply(objs, function(o) {
    if ("provenance_grade" %in% names(o)) as.character(o$provenance_grade) else character()
  }))
  n <- function(g) sum(grades == g)
  sprintf(paste0("locked & graded - %d sourced / %d calibrated / %d provisional. ",
                 "Scales, endpoints and orderings are sourced; intermediate values are ",
                 "calibrations bracketed by the M5 sweeps. See ",
                 "docs/coefficient-sourcing-proposal.md and methods.md 9."),
          n("sourced"), n("calibrated"), n("provisional"))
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
  meta <- .hq_read_meta(path, sheets)
  quality_method <- .hq_meta_value(meta, "quality_method")
  if (!is.null(quality_method)) attr(reaches, "quality_method") <- quality_method
  offsets <- if ("Offsets" %in% sheets) {
    x <- tibble::as_tibble(suppressWarnings(openxlsx::read.xlsx(path, sheet = "Offsets")))
    if (nrow(x) == 0 || ncol(x) == 0) NULL else x
  } else NULL
  list(reaches = reaches, offsets = offsets)
}

.hq_read_meta <- function(path, sheets = openxlsx::getSheetNames(path)) {
  if (!"Meta" %in% sheets) return(NULL)
  meta <- openxlsx::read.xlsx(path, sheet = "Meta")
  if (!all(c("field", "value") %in% names(meta))) return(NULL)
  data.frame(field = as.character(meta$field), value = as.character(meta$value),
             stringsAsFactors = FALSE)
}

.hq_meta_value <- function(meta, field) {
  if (is.null(meta)) return(NULL)
  idx <- match(field, meta$field)
  if (is.na(idx)) NULL else meta$value[idx]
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
  gain <- if (!is.null(inp$offsets)) calc_offset_lift(inp$offsets, conventions) else NULL
  gain_for_bal <- if (!is.null(gain)) gain else tibble::tibble(gain_hu_yr = 0, gain_dsay = 0)
  recomputed <- net_balance(loss, gain_for_bal)
  stored <- tibble::as_tibble(openxlsx::read.xlsx(path, sheet = "Balance"))

  sheets <- openxlsx::getSheetNames(path)
  meta <- .hq_read_meta(path, sheets)
  loss_stored <- .hq_read_results_block(path, start_row = 2L, n = nrow(loss))
  gain_stored <- if (!is.null(gain)) {
    .hq_read_results_block(path, start_row = nrow(loss) + 5L, n = nrow(gain))
  } else NULL

  checks <- list(
    balance = .hq_compare_frames(recomputed, stored, names(recomputed), tol),
    results_loss = .hq_compare_frames(as.data.frame(loss), loss_stored, names(loss), tol),
    meta = .hq_verify_meta(meta, conventions, attr(inp$reaches, "quality_method"))
  )
  if (!is.null(gain)) {
    checks$results_gain <- .hq_compare_frames(as.data.frame(gain), gain_stored, names(gain), tol)
  }
  ok <- all(vapply(checks, function(x) isTRUE(x$ok), logical(1)))
  diffs <- vapply(checks, function(x) x$max_diff, numeric(1))
  list(ok = ok, max_diff = max(diffs), recomputed = recomputed, stored = stored,
       checks = checks)
}

.hq_read_results_block <- function(path, start_row, n) {
  if (n == 0) return(data.frame())
  rows <- seq.int(start_row, start_row + n)
  tibble::as_tibble(openxlsx::read.xlsx(path, sheet = "Results", rows = rows))
}

.hq_compare_frames <- function(recomputed, stored, cols, tol) {
  if (is.null(stored) || nrow(stored) != nrow(recomputed) ||
      !all(cols %in% names(stored))) {
    return(list(ok = FALSE, max_diff = Inf,
                message = "stored table has wrong shape or missing columns"))
  }
  max_diff <- 0
  ok <- TRUE
  for (cc in cols) {
    rv <- recomputed[[cc]]
    sv <- stored[[cc]]
    if (is.numeric(rv)) {
      sv_num <- suppressWarnings(as.numeric(sv))
      diff <- abs(rv - sv_num)
      bad <- !is.finite(sv_num) | diff > tol
      local_max <- if (all(is.na(diff))) Inf else max(diff, na.rm = TRUE)
      max_diff <- max(max_diff, local_max)
      if (any(bad)) ok <- FALSE
    } else if (is.logical(rv)) {
      if (is.logical(sv)) {
        sv_log <- sv
      } else {
        sv_log <- tolower(as.character(sv)) %in% "true"
      }
      if (!identical(as.logical(rv), as.logical(sv_log))) ok <- FALSE
    } else {
      if (!identical(as.character(rv), as.character(sv))) ok <- FALSE
    }
  }
  list(ok = ok, max_diff = max_diff, message = if (ok) "ok" else "values differ")
}

.hq_verify_meta <- function(meta, conventions, quality_method) {
  if (is.null(meta)) return(list(ok = FALSE, max_diff = Inf, message = "missing Meta sheet"))
  required <- c("tool", "tool_version", "coefficient_library_version",
                "horizon_years", "headline_rate", "discount_rate")
  missing <- setdiff(required, meta$field)
  if (length(missing)) {
    return(list(ok = FALSE, max_diff = Inf,
                message = paste("Meta missing:", paste(missing, collapse = ", "))))
  }
  ver <- attr(conventions, "library_version")
  if (is.null(ver)) ver <- "unversioned"
  expected <- c(
    tool = "haddquantify",
    coefficient_library_version = ver,
    horizon_years = hq_convention("horizon_years", conventions),
    headline_rate = hq_convention("headline_rate", conventions),
    discount_rate = hq_convention("discount_rate", conventions)
  )
  ok <- all(vapply(names(expected), function(field) {
    identical(as.character(.hq_meta_value(meta, field)), as.character(expected[[field]]))
  }, logical(1)))
  if (!is.null(quality_method)) {
    ok <- ok && identical(as.character(.hq_meta_value(meta, "quality_method")),
                          as.character(quality_method))
  }
  list(ok = ok, max_diff = if (ok) 0 else Inf,
       message = if (ok) "ok" else "Meta values differ")
}
