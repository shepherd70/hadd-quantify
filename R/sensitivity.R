#' Resolve a severity value from its tier label
#'
#' Looks up an alteration/destruction tier label in the versioned
#' [hq_severity_tiers] table (destruction / severe / moderate / minor).
#'
#' @param label Character vector of severity tier labels.
#' @param tiers Severity-tier table (defaults to [hq_severity_tiers]).
#' @return Numeric severity in (0, 1].
#' @export
hq_severity_value <- function(label, tiers = hq_severity_tiers) {
  v <- tiers$severity[match(label, tiers$label)]
  if (anyNA(v)) {
    stop("unknown/undefined severity tier: ", paste(label[is.na(v)], collapse = ", "), call. = FALSE)
  }
  v
}

# Net balance (0% and 3%) for a reaches (+ optional offsets) set.
.hq_balance <- function(reaches, offsets, conventions) {
  loss <- calc_hadd(reaches, conventions)
  gain <- if (!is.null(offsets)) calc_offset_lift(offsets, conventions) else
    tibble::tibble(gain_hu_yr = 0, gain_dsay = 0)
  net_balance(loss, gain)
}

.hq_net <- function(reaches, offsets, conventions) {
  nb <- .hq_balance(reaches, offsets, conventions)
  c(net_hu_yr = nb$net[1], net_dsay = nb$net[2])
}

.hq_scale_cols <- function(df, cols, factor) {
  out <- df
  for (cc in cols) out[[cc]] <- pmin(1, pmax(0, out[[cc]] * factor))
  out
}

.hq_break_even_offset_factor <- function(reaches, offsets, conventions) {
  if (is.null(offsets)) return(c(hu = NA_real_, dsay = NA_real_))
  nb <- .hq_balance(reaches, offsets, conventions)
  c(hu = if (nb$total_gain[1] > 0) nb$total_loss[1] / nb$total_gain[1] else Inf,
    dsay = if (nb$total_gain[2] > 0) nb$total_loss[2] / nb$total_gain[2] else Inf)
}

#' Sensitivity sweep — scale loss and offset coefficients by ±pct
#'
#' M5 sweep (t61): multiplies the reach `severity` (and, by default, `quality`)
#' by `1 - pct`, `1`, and `1 + pct` (clamped to `[0, 1]`) and reports the resulting
#' net balance, showing how far the result moves under coefficient uncertainty.
#' When offsets are supplied, the sweep also evaluates offset-under-delivery and a
#' conservative adverse scenario with higher losses and lower offset gains.
#'
#' @param reaches Reaches table for [calc_hadd()].
#' @param offsets Optional offsets table.
#' @param pct Fractional perturbation (default 0.20).
#' @param cols Reach columns to scale (default `severity` and `quality`).
#' @param offset_cols Offset columns to scale when offsets are supplied (default
#'   `delta_quality` and `realization`).
#' @param conventions Versioned conventions (defaults to [hq_conventions]).
#' @return A tibble with scenario factors, net balance, and the base offset delivery
#'   factor needed to break even.
#' @export
hq_sweep_coefficients <- function(reaches, offsets = NULL, pct = 0.20,
                                  cols = c("severity", "quality"),
                                  offset_cols = c("delta_quality", "realization"),
                                  conventions = hq_conventions) {
  stopifnot(pct >= 0, pct < 1, all(cols %in% names(reaches)))
  if (!is.null(offsets)) stopifnot(all(offset_cols %in% names(offsets)))
  be <- .hq_break_even_offset_factor(reaches, offsets, conventions)
  one <- function(reach_factor, offset_factor, name) {
    r <- .hq_scale_cols(reaches, cols, reach_factor)
    o <- if (!is.null(offsets)) .hq_scale_cols(offsets, offset_cols, offset_factor) else NULL
    n <- .hq_net(r, o, conventions)
    tibble::tibble(scenario = name, factor = reach_factor,
                   reach_factor = reach_factor, offset_factor = offset_factor,
                   net_hu_yr = n[["net_hu_yr"]], net_dsay = n[["net_dsay"]],
                   break_even_offset_factor_hu_yr = be[["hu"]],
                   break_even_offset_factor_dsay = be[["dsay"]])
  }
  out <- rbind(one(1 - pct, 1, "low"),
               one(1, 1, "base"),
               one(1 + pct, 1, "high"))
  if (!is.null(offsets)) {
    out <- rbind(out,
                 one(1, 1 - pct, "offset_low"),
                 one(1 + pct, 1 - pct, "adverse"))
  }
  out
}

#' Sensitivity sweep — compare quality-scoring methods
#'
#' Resolves a common reaches table under each quality method whose required input
#' columns are present, then reports the net balance and its difference from the base
#' method.
#'
#' Methods whose input columns are absent **cannot** be evaluated and are skipped. Because
#' a sweep that quietly drops methods reads as "the method choice does not matter here"
#' when it actually means "we only scored one method", the skipped methods are warned
#' about and recorded in the `skipped` attribute of the result. A reported spread is only
#' a spread across the methods listed in `method`.
#'
#' @param reaches Reaches table carrying one or more quality-method input sets.
#' @param offsets Optional offsets table.
#' @param methods Candidate methods to try.
#' @param base_method Method used as the delta reference. Defaults to the
#'   `quality_method` attribute, otherwise the first resolvable method.
#' @param conventions Versioned conventions (defaults to [hq_conventions]).
#' @return A tibble with `method`, `net_hu_yr`, `net_dsay`, and deltas from base, plus a
#'   `skipped` attribute naming the methods that could not be resolved.
#' @export
hq_sweep_quality_method <- function(reaches, offsets = NULL,
                                    methods = c("categorical", "fhap", "hsi",
                                                "remote_sensing"),
                                    base_method = attr(reaches, "quality_method"),
                                    conventions = hq_conventions) {
  can_resolve <- function(method) {
    cols <- names(reaches)
    switch(method,
      categorical = all(c("tier", "habitat_type") %in% cols),
      fhap = all(c("fhap_rating", "habitat_type") %in% cols),
      hsi = any(grepl("^si_", cols)),
      remote_sensing = "quality" %in% cols || all(c("tier", "habitat_type") %in% cols),
      FALSE)
  }
  resolvable <- vapply(methods, can_resolve, logical(1))
  skipped <- methods[!resolvable]
  methods <- methods[resolvable]
  if (!length(methods)) {
    stop("no supplied quality method can be resolved from the reaches columns",
         call. = FALSE)
  }
  # Never let an omission read as agreement: a two-row table showing zero spread
  # means something very different if fhap and hsi were never scored at all.
  if (length(skipped)) {
    needs <- c(categorical = "tier + habitat_type", fhap = "fhap_rating + habitat_type",
               hsi = "si_* columns", remote_sensing = "quality")
    warning("quality-method sweep skipped ", paste(skipped, collapse = ", "),
            " (missing input columns: ",
            paste(sprintf("%s needs %s", skipped, needs[skipped]), collapse = "; "),
            "). The reported spread covers only: ", paste(methods, collapse = ", "), ".",
            call. = FALSE)
  }
  rows <- lapply(methods, function(method) {
    r <- hq_resolve_quality(reaches, method)
    n <- .hq_net(r, offsets, conventions)
    tibble::tibble(method = method,
                   net_hu_yr = n[["net_hu_yr"]], net_dsay = n[["net_dsay"]])
  })
  out <- do.call(rbind, rows)
  if (is.null(base_method) || !base_method %in% out$method) base_method <- out$method[1]
  base_hu <- out$net_hu_yr[out$method == base_method][1]
  base_ds <- out$net_dsay[out$method == base_method][1]
  out$delta_from_base <- out$net_hu_yr - base_hu
  out$delta_dsay_from_base <- out$net_dsay - base_ds
  attr(out, "skipped") <- skipped
  out
}

#' Sensitivity sweep — swap the categorical quality anchors (D3)
#'
#' M5 sweep (t62): re-resolves `quality` from the reach `tier` + `habitat_type`
#' under the ratified D3 anchors vs. the documented D3 variant, on identical
#' inputs, to quantify the spread attributable to the quality-anchor choice.
#'
#' @param reaches Reaches with `tier` and `habitat_type` columns.
#' @param offsets Optional offsets table.
#' @param conventions Versioned conventions (defaults to [hq_conventions]).
#' @return A tibble: `variant`, `net_hu_yr`, `net_dsay`.
#' @export
hq_sweep_quality <- function(reaches, offsets = NULL, conventions = hq_conventions) {
  stopifnot(all(c("tier", "habitat_type") %in% names(reaches)))
  base    <- c(High = 1.00, Moderate = 0.65, Low = 0.35, Negligible = 0.10)
  variant <- c(High = 1.00, Moderate = 0.50, Low = 0.20, Negligible = 0.05)
  one <- function(tiers, name) {
    r <- reaches
    bv <- hq_habitat_base$base_value[match(r$habitat_type, hq_habitat_base$habitat_type)]
    r$quality <- bv * unname(tiers[r$tier])
    n <- .hq_net(r, offsets, conventions)
    tibble::tibble(variant = name, net_hu_yr = n[["net_hu_yr"]], net_dsay = n[["net_dsay"]])
  }
  rbind(one(base, "D3 base 1.00/0.65/0.35/0.10"),
        one(variant, "D3 variant 1.0/0.50/0.20/0.05"))
}

#' Sensitivity sweep — swap the alteration-severity anchors (D2)
#'
#' M5 sweep (t63): re-resolves `severity` from the reach `severity_tier` under
#' the ratified D2 anchors vs. the documented D2 variant. Rows whose
#' `severity_tier` is not an alteration/destruction tier (e.g. context-specific
#' disruption) keep their supplied `severity`.
#'
#' @param reaches Reaches with a `severity_tier` column.
#' @param offsets Optional offsets table.
#' @param conventions Versioned conventions (defaults to [hq_conventions]).
#' @return A tibble: `variant`, `net_hu_yr`, `net_dsay`.
#' @export
hq_sweep_severity <- function(reaches, offsets = NULL, conventions = hq_conventions) {
  stopifnot("severity_tier" %in% names(reaches))
  base    <- c(destruction = 1.00, severe = 0.75, moderate = 0.50, minor = 0.25)
  variant <- c(destruction = 1.00, severe = 0.80, moderate = 0.50, minor = 0.20)
  one <- function(map, name) {
    r <- reaches
    idx <- match(r$severity_tier, names(map))
    r$severity <- ifelse(is.na(idx), r$severity, unname(map[idx]))
    n <- .hq_net(r, offsets, conventions)
    tibble::tibble(variant = name, net_hu_yr = n[["net_hu_yr"]], net_dsay = n[["net_dsay"]])
  }
  rbind(one(base, "D2 base 0.75/0.50/0.25"),
        one(variant, "D2 variant 0.80/0.50/0.20"))
}
