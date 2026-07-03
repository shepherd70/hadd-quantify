#' Intersect an impact footprint with habitat-unit polygons
#'
#' GIS preprocessing (M3, t33/t34): clips habitat-unit polygons to the impact
#' footprint and attributes the impacted area (m2) to each unit, carrying the
#' unit attributes through. Requires a **projected** (metric) CRS — geographic
#' coordinates are rejected so areas are never computed in degrees.
#'
#' @param footprint An `sf` object of the impact footprint (one or more polygons;
#'   they are unioned before intersection).
#' @param habitat_units An `sf` object of habitat-unit polygons with the
#'   attributes to carry through (e.g. `habitat_type`, `tier`/`quality`,
#'   `severity`, `impact_type`).
#' @param min_area_m2 Drop intersection slivers below this area (default 1 m2).
#' @return An `sf` object, one row per intersected habitat unit, with an added
#'   `area_m2` column (impacted area) and the carried-through unit attributes.
#' @export
hq_intersect_footprint <- function(footprint, habitat_units, min_area_m2 = 1) {
  if (!inherits(footprint, "sf") && !inherits(footprint, "sfc")) {
    stop("footprint must be an sf/sfc object", call. = FALSE)
  }
  if (!inherits(habitat_units, "sf")) {
    stop("habitat_units must be an sf object", call. = FALSE)
  }
  if (is.na(sf::st_crs(habitat_units))) {
    stop("habitat_units has no CRS; set a projected (metric) CRS", call. = FALSE)
  }
  if (isTRUE(sf::st_is_longlat(habitat_units))) {
    stop("habitat_units is in geographic coordinates; project to a metric CRS first",
         call. = FALSE)
  }
  if (sf::st_crs(footprint) != sf::st_crs(habitat_units)) {
    stop("footprint and habitat_units are in different CRSes; reproject to match",
         call. = FALSE)
  }

  fp <- sf::st_union(sf::st_geometry(footprint))
  sf::st_agr(habitat_units) <- "constant"     # attributes constant over each unit
  xi <- suppressWarnings(sf::st_intersection(habitat_units, fp))

  if (nrow(xi) == 0) {
    xi$area_m2 <- numeric(0)
    return(xi)
  }

  xi <- sf::st_make_valid(xi)
  area <- units::set_units(sf::st_area(xi), "m^2")   # normalise to m2 regardless of CRS unit
  xi$area_m2 <- as.numeric(area)
  xi <- xi[xi$area_m2 >= min_area_m2, , drop = FALSE]
  xi
}

#' Assemble an engine-ready reaches table from intersected units
#'
#' GIS preprocessing (M3, t35): carries attributes through to the columns
#' [calc_hadd()] expects and computes `quality` when a `tier` + `habitat_type`
#' are present (via [hq_quality_categorical()]). Geometry is dropped.
#'
#' @param x An `sf` or data frame with (at least) `area_m2`, `severity`,
#'   `impact_type`, and either `quality` or (`tier` and `habitat_type`).
#' @return A tibble of reaches ready for [calc_hadd()].
#' @export
hq_build_reaches <- function(x) {
  if (inherits(x, "sf")) {
    if (is.null(x$area_m2)) {
      x$area_m2 <- as.numeric(units::set_units(sf::st_area(x), "m^2"))
    }
    x <- sf::st_drop_geometry(x)
  }
  x <- as.data.frame(x, stringsAsFactors = FALSE)

  if (is.null(x$quality)) {
    if (!is.null(x$tier) && !is.null(x$habitat_type)) {
      x$quality <- hq_quality_categorical(x$tier, x$habitat_type)
    } else {
      stop("provide a `quality` column, or `tier` + `habitat_type` to derive it",
           call. = FALSE)
    }
  }

  req <- c("area_m2", "quality", "severity", "impact_type")
  miss <- setdiff(req, names(x))
  if (length(miss)) stop("reaches missing column(s): ", paste(miss, collapse = ", "), call. = FALSE)

  tibble::as_tibble(x)
}

#' Build reaches directly from footprint + habitat-unit polygons
#'
#' Convenience wrapper: [hq_intersect_footprint()] then [hq_build_reaches()].
#'
#' @inheritParams hq_intersect_footprint
#' @return A tibble of reaches ready for [calc_hadd()].
#' @export
hq_reaches_from_sf <- function(footprint, habitat_units, min_area_m2 = 1) {
  hq_build_reaches(hq_intersect_footprint(footprint, habitat_units, min_area_m2))
}
