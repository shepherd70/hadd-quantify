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
.hq_net <- function(reaches, offsets, conventions) {
  loss <- calc_hadd(reaches, conventions)
  gain <- if (!is.null(offsets)) calc_offset_lift(offsets, conventions) else
    tibble::tibble(gain_hu_yr = 0, gain_dsay = 0)
  nb <- net_balance(loss, gain)
  c(net_hu_yr = nb$net[1], net_dsay = nb$net[2])
}

#' Sensitivity sweep — scale the loss coefficients by ±pct
#'
#' M5 sweep (t61): multiplies the reach `severity` (and, by default, `quality`)
#' by `1 - pct`, `1`, and `1 + pct` (clamped to `[0, 1]`) and reports the resulting
#' net balance, showing how far the result moves under coefficient uncertainty.
#'
#' @param reaches Reaches table for [calc_hadd()].
#' @param offsets Optional offsets table.
#' @param pct Fractional perturbation (default 0.20).
#' @param cols Reach columns to scale (default `severity` and `quality`).
#' @param conventions Versioned conventions (defaults to [hq_conventions]).
#' @return A tibble: `scenario` (low/base/high), `factor`, `net_hu_yr`, `net_dsay`.
#' @export
hq_sweep_coefficients <- function(reaches, offsets = NULL, pct = 0.20,
                                  cols = c("severity", "quality"),
                                  conventions = hq_conventions) {
  stopifnot(pct >= 0, pct < 1, all(cols %in% names(reaches)))
  one <- function(f, name) {
    r <- reaches
    for (cc in cols) r[[cc]] <- pmin(1, pmax(0, r[[cc]] * f))
    n <- .hq_net(r, offsets, conventions)
    tibble::tibble(scenario = name, factor = f,
                   net_hu_yr = n[["net_hu_yr"]], net_dsay = n[["net_dsay"]])
  }
  rbind(one(1 - pct, "low"), one(1, "base"), one(1 + pct, "high"))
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
