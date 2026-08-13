# Range-based uncertainty propagation (M3; t36). The v1.0 coefficient library grades
# every value sourced / calibrated / provisional and the severity crosswalk carries a
# documented [severity_low, severity_high] range (t25); the categorical quality anchors
# carry a documented D3 base-vs-variant range (methods.md 4.2/10). Until now the engine
# consumed point values only. This module propagates those documented ranges to INTERVAL
# outputs on hu_yr / DSAY / net balance.
#
# Method (deterministic, not Monte Carlo -- per the M8 plan 8 steer). The per-reach metric
# hu_yr = area * quality * service_years(severity, ...) is monotonically increasing in both
# `quality` and peak `severity` (service_years is monotone in peak severity for every impact
# type in R/service.R). The total is a sum of independent per-reach terms, so the total
# interval is obtained at the coefficient-box CORNERS: evaluate the existing, tested point
# engine at the low corner and the high corner. Net balance combines the two INDEPENDENT
# uncertainties (loss coefficients vs offset coefficients) in the conservative direction:
#   net_low = gain_low - loss_high   -> "is no-net-loss robust to the documented range?"
#
# This is an uncertainty *envelope / bound*, NOT a probabilistic confidence interval; it
# reports the span the documented coefficient ranges imply. It reuses calc_hadd() /
# calc_offset_lift() / net_balance() unchanged, so the base column reproduces the point
# result exactly.

#' Documented severity range for an activity (crosswalk lookup)
#'
#' Resolves the `severity_default` / `severity_low` / `severity_high` a Pathways-of-Effects
#' activity carries in the versioned [hq_severity_crosswalk] (t25). The range is the
#' sanctioned severity uncertainty for that activity, used by [hq_calc_interval()].
#'
#' @param activity Character activity label(s) matching `hq_severity_crosswalk$activity`,
#'   or numeric crosswalk `id`(s).
#' @param crosswalk Severity crosswalk (defaults to the shipped [hq_severity_crosswalk]).
#' @return A data frame with `default`, `low`, `high` (one row per `activity`).
#' @export
#' @examples
#' hq_severity_range("flow / water extraction")   # 0.30 [0.15, 0.70]
hq_severity_range <- function(activity, crosswalk = hq_severity_crosswalk) {
  idx <- if (is.numeric(activity)) match(activity, crosswalk$id) else
    match(activity, crosswalk$activity)
  if (anyNA(idx)) {
    stop("unknown activity: ", paste(unique(activity[is.na(idx)]), collapse = ", "),
         call. = FALSE)
  }
  data.frame(default = crosswalk$severity_default[idx],
             low = crosswalk$severity_low[idx],
             high = crosswalk$severity_high[idx],
             row.names = NULL)
}

#' Documented quality range from the D3 condition anchors
#'
#' Resolves `Quality = type_base x condition` at both the ratified D3 anchors and the
#' documented D3 variant (methods.md 4.2/10), giving the sanctioned quality range for a
#' `tier` x `habitat_type` pair. `base` uses the locked anchors; `low`/`high` bracket the
#' locked and variant anchors (equal at `High`, where both anchors are 1.0). Used by
#' [hq_calc_interval()].
#'
#' @param tier Condition tier (one of [hq_quality_tiers]`$tier`).
#' @param habitat_type Habitat type (one of [hq_habitat_base]`$habitat_type`).
#' @param base Habitat-type base-value table (defaults to [hq_habitat_base]).
#' @param tiers Condition-tier table for the locked anchors (defaults to [hq_quality_tiers]).
#' @param variant Named condition anchors for the documented D3 variant.
#' @return A data frame with `base`, `low`, `high` quality (one row per input).
#' @export
#' @examples
#' hq_quality_range("Moderate", "run")   # base 0.325, low 0.25, high 0.325
hq_quality_range <- function(tier, habitat_type,
                             base = hq_habitat_base, tiers = hq_quality_tiers,
                             variant = c(High = 1.0, Moderate = 0.50,
                                         Low = 0.20, Negligible = 0.05)) {
  bi <- match(habitat_type, base$habitat_type)
  ci <- match(tier, tiers$tier)
  if (anyNA(bi)) stop("unknown habitat_type: ",
                      paste(unique(habitat_type[is.na(bi)]), collapse = ", "), call. = FALSE)
  if (anyNA(ci)) stop("unknown tier: ",
                      paste(unique(tier[is.na(ci)]), collapse = ", "), call. = FALSE)
  bv <- base$base_value[bi]
  base_cond <- tiers$condition_value[ci]
  var_cond <- unname(variant[tier])
  var_cond[is.na(var_cond)] <- base_cond[is.na(var_cond)]   # unknown-in-variant -> degenerate
  data.frame(base = bv * base_cond,
             low = bv * pmin(base_cond, var_cond),
             high = bv * pmax(base_cond, var_cond),
             row.names = NULL)
}

# Column or an all-NA vector of the right length (internal).
.hq_col_or_na <- function(df, nm) {
  if (nm %in% names(df)) as.numeric(df[[nm]]) else rep(NA_real_, nrow(df))
}

# Resolve a base/low/high triple for one coefficient across a table, from (in priority
# order) explicit *_low/*_high columns, then a library resolver on `key` rows, then the
# point value. Returns list(base, low, high), each expanded so base is always contained.
.hq_resolve_bounds <- function(df, base_col, low_col, high_col, resolver = NULL) {
  base_v <- as.numeric(df[[base_col]])
  lo <- .hq_col_or_na(df, low_col)
  hi <- .hq_col_or_na(df, high_col)
  if (!is.null(resolver) && (anyNA(lo) || anyNA(hi))) {
    rng <- resolver()                              # data frame with low/high, or NULL
    if (!is.null(rng)) {
      lo[is.na(lo)] <- rng$low[is.na(lo)]
      hi[is.na(hi)] <- rng$high[is.na(hi)]
    }
  }
  lo[is.na(lo)] <- base_v[is.na(lo)]               # degenerate where still unknown
  hi[is.na(hi)] <- base_v[is.na(hi)]
  # interval = [min, max] of {low, high, base} -> base always inside, robust to swapped bounds
  list(base = base_v, low = pmin(lo, hi, base_v), high = pmax(lo, hi, base_v))
}

# Per-key library resolver over a subset of rows (activity/quality), NA-safe: returns a
# full-length low/high frame, resolving only the rows for which `keys_ok` is TRUE.
.hq_row_resolver <- function(n, ok, fn) {
  if (!any(ok)) return(NULL)
  res <- fn(which(ok))
  low <- rep(NA_real_, n); high <- rep(NA_real_, n)
  low[ok] <- res$low; high[ok] <- res$high
  data.frame(low = low, high = high)
}

#' Propagate documented coefficient ranges to interval outputs
#'
#' Range-based uncertainty propagation (M3; t36). Evaluates the point engine
#' ([calc_hadd()] / [calc_offset_lift()] / [net_balance()]) at the low and high corners of
#' the documented coefficient ranges and assembles an interval ledger. Because the metric
#' is monotone in `quality` and `severity`, the corners give the exact output span; this is
#' a coefficient-uncertainty **envelope**, not a probabilistic confidence interval.
#'
#' Ranges are resolved per reach in priority order: explicit `severity_low`/`severity_high`
#' and `quality_low`/`quality_high` columns; else the library — `severity` from the
#' [hq_severity_crosswalk] via an `activity` column ([hq_severity_range()]). Quality
#' library ranges are method-aware: D3 categorical ranges are used only when the reaches
#' carry `quality_method = "categorical"` (or an unstamped legacy categorical table with
#' `tier` + `habitat_type`). FHAP, HSI, and remote-sensing inputs use explicit
#' `quality_low`/`quality_high` when present, otherwise a degenerate range. Offsets
#' resolve `realization_low`/`high` and
#' `delta_quality_low`/`high` from explicit columns only. Every bound is clamped to `[0, 1]`
#' (and `severity_low` to the reach's `residual_severity`, since peak severity cannot drop
#' below its own residual), but user-supplied base point inputs are left for the point
#' engine to validate.
#'
#' Net balance combines the independent loss and offset uncertainties conservatively:
#' `net_low = total_gain_low - total_loss_high`, so `no_net_loss_robust` is `TRUE` only when
#' no-net-loss holds across the whole documented range.
#'
#' @param reaches Reaches for [calc_hadd()] (optionally with `*_low`/`*_high`, `activity`,
#'   `tier`, `habitat_type`).
#' @param offsets Optional offsets for [calc_offset_lift()] (optionally with
#'   `realization_low`/`high`, `delta_quality_low`/`high`).
#' @param conventions Versioned conventions (defaults to [hq_conventions]).
#' @return An `hq_interval` list with `loss` (per-reach `hu_yr_*` / `dsay_*`), `gain` (per
#'   offset, or `NULL`), and `balance`: a two-row (0% / 3%) ledger with `total_loss_*`,
#'   `total_gain_*`, `net_*` (low/base/high), `offset_ratio_*`, `no_net_loss_base`, and
#'   `no_net_loss_robust`.
#' @seealso [hq_severity_range()], [hq_quality_range()], [net_balance()]
#' @export
hq_calc_interval <- function(reaches, offsets = NULL, conventions = hq_conventions) {
  quality_method <- attr(reaches, "quality_method", exact = TRUE)
  reaches <- as.data.frame(reaches, stringsAsFactors = FALSE)
  req <- c("area_m2", "quality", "severity", "impact_type")
  miss <- setdiff(req, names(reaches))
  if (length(miss)) stop("reaches missing column(s): ", paste(miss, collapse = ", "), call. = FALSE)
  n <- nrow(reaches)
  resid <- if ("residual_severity" %in% names(reaches))
    ifelse(is.na(reaches$residual_severity), 0, reaches$residual_severity) else rep(0, n)

  # severity range: explicit columns -> crosswalk(activity) -> point
  sev_res <- if ("activity" %in% names(reaches)) function() {
    .hq_row_resolver(n, !is.na(reaches$activity),
                     function(ix) hq_severity_range(reaches$activity[ix]))
  } else NULL
  sev <- .hq_resolve_bounds(reaches, "severity", "severity_low", "severity_high", sev_res)

  if (is.null(quality_method) && all(c("tier", "habitat_type") %in% names(reaches))) {
    quality_method <- "categorical"
  }

  # quality range: explicit columns -> method-appropriate resolver -> point
  q_res <- if (identical(quality_method, "categorical") &&
               all(c("tier", "habitat_type") %in% names(reaches))) function() {
    ok <- !is.na(reaches$tier) & !is.na(reaches$habitat_type)
    .hq_row_resolver(n, ok, function(ix) hq_quality_range(reaches$tier[ix], reaches$habitat_type[ix]))
  } else NULL
  qua <- .hq_resolve_bounds(reaches, "quality", "quality_low", "quality_high", q_res)

  # clamp derived bounds: severity_low >= residual, all non-base bounds in [0, 1]
  clamp <- function(v, lo = 0) pmin(pmax(v, lo), 1)
  sev$low <- clamp(sev$low, resid); sev$high <- clamp(sev$high, resid)
  qua$low <- clamp(qua$low); qua$high <- clamp(qua$high)

  mk <- function(sv, qv) { r <- reaches; r$severity <- sv; r$quality <- qv; r }
  lo <- calc_hadd(mk(sev$low, qua$low), conventions)
  bs <- calc_hadd(mk(sev$base, qua$base), conventions)
  hi <- calc_hadd(mk(sev$high, qua$high), conventions)

  loss <- tibble::tibble(
    reach_id = bs$reach_id,
    hu_yr_low = lo$hu_yr, hu_yr_base = bs$hu_yr, hu_yr_high = hi$hu_yr,
    dsay_low = lo$dsay, dsay_base = bs$dsay, dsay_high = hi$dsay)
  L <- list(hu = c(low = attr(lo, "total_hu_yr"), base = attr(bs, "total_hu_yr"), high = attr(hi, "total_hu_yr")),
            ds = c(low = attr(lo, "total_dsay"),  base = attr(bs, "total_dsay"),  high = attr(hi, "total_dsay")))

  gain <- NULL
  G <- list(hu = c(low = 0, base = 0, high = 0), ds = c(low = 0, base = 0, high = 0))
  if (!is.null(offsets)) {
    offsets <- as.data.frame(offsets, stringsAsFactors = FALSE)
    rlz <- .hq_resolve_bounds(offsets, "realization", "realization_low", "realization_high")
    dq  <- .hq_resolve_bounds(offsets, "delta_quality", "delta_quality_low", "delta_quality_high")
    rlz$low <- clamp(rlz$low); rlz$high <- clamp(rlz$high)
    dq$low <- clamp(dq$low); dq$high <- clamp(dq$high)
    mko <- function(rv, qv) { o <- offsets; o$realization <- rv; o$delta_quality <- qv; o }
    glo <- calc_offset_lift(mko(rlz$low, dq$low), conventions)
    gbs <- calc_offset_lift(mko(rlz$base, dq$base), conventions)
    ghi <- calc_offset_lift(mko(rlz$high, dq$high), conventions)
    gain <- tibble::tibble(
      offset_id = gbs$offset_id,
      gain_hu_yr_low = glo$gain_hu_yr, gain_hu_yr_base = gbs$gain_hu_yr, gain_hu_yr_high = ghi$gain_hu_yr,
      gain_dsay_low = glo$gain_dsay, gain_dsay_base = gbs$gain_dsay, gain_dsay_high = ghi$gain_dsay)
    G <- list(hu = c(low = attr(glo, "total_hu_yr"), base = attr(gbs, "total_hu_yr"), high = attr(ghi, "total_hu_yr")),
              ds = c(low = attr(glo, "total_dsay"),  base = attr(gbs, "total_dsay"),  high = attr(ghi, "total_dsay")))
  }

  # conservative net: net_low = gain_low - loss_high; net_high = gain_high - loss_low
  row <- function(basis, Lv, Gv) {
    ratio <- function(g, l) if (l > 0) g / l else NA_real_
    degenerate <- function(v) {
      isTRUE(all.equal(unname(v["low"]), unname(v["base"]))) &&
        isTRUE(all.equal(unname(v["high"]), unname(v["base"])))
    }
    tibble::tibble(
      basis = basis,
      total_loss_low = Lv["low"], total_loss_base = Lv["base"], total_loss_high = Lv["high"],
      total_gain_low = Gv["low"], total_gain_base = Gv["base"], total_gain_high = Gv["high"],
      net_low = Gv["low"] - Lv["high"], net_base = Gv["base"] - Lv["base"], net_high = Gv["high"] - Lv["low"],
      offset_ratio_low = ratio(Gv["low"], Lv["high"]),
      offset_ratio_base = ratio(Gv["base"], Lv["base"]),
      offset_ratio_high = ratio(Gv["high"], Lv["low"]),
      no_net_loss_base = (Gv["base"] - Lv["base"]) >= 0,
      no_net_loss_robust = (Gv["low"] - Lv["high"]) >= 0,
      degenerate_uncertainty = degenerate(Lv) && degenerate(Gv))
  }
  balance <- rbind(row("0% headline (HU.yr)", L$hu, G$hu),
                   row("3% discounted (DSAY)", L$ds, G$ds))
  balance[] <- lapply(balance, function(x) { names(x) <- NULL; x })

  structure(list(loss = loss, gain = gain, balance = balance),
            class = c("hq_interval", "list"))
}

#' Print a compact interval ledger
#'
#' @param x An `hq_interval` from [hq_calc_interval()].
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @export
print.hq_interval <- function(x, ...) {
  b <- x$balance
  cat("<hq_interval> coefficient-uncertainty envelope (not a probabilistic CI)\n")
  for (i in seq_len(nrow(b))) {
    cat(sprintf("  %-22s loss %s  gain %s  net %s  [%s]\n",
                b$basis[i],
                sprintf("%.0f..%.0f", b$total_loss_low[i], b$total_loss_high[i]),
                sprintf("%.0f..%.0f", b$total_gain_low[i], b$total_gain_high[i]),
                sprintf("%+.0f..%+.0f", b$net_low[i], b$net_high[i]),
                if (b$degenerate_uncertainty[i] && b$no_net_loss_base[i]) {
                  "no-net-loss base-only (degenerate range)"
                } else if (b$no_net_loss_robust[i]) {
                  "no-net-loss ROBUST"
                } else if (b$no_net_loss_base[i]) {
                  "no-net-loss base-only (NOT robust)"
                } else {
                  "net loss"
                }))
  }
  invisible(x)
}
