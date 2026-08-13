#' Locate the packaged HADD review UI
#'
#' @return Absolute path to the static HTML review console shipped with the
#'   package.
#' @export
hq_ui_path <- function() {
  path <- system.file("app", "hadd-ui.html", package = "haddquantify",
                      mustWork = FALSE)
  if (!nzchar(path)) {
    candidate <- file.path("inst", "app", "hadd-ui.html")
    if (file.exists(candidate)) {
      path <- normalizePath(candidate, winslash = "/", mustWork = TRUE)
    }
  }
  if (!nzchar(path) || !file.exists(path)) {
    stop("packaged HADD review UI was not found", call. = FALSE)
  }
  path
}

#' Launch the packaged HADD review UI
#'
#' Opens the static HTML review console in a browser. The UI ships with the
#' synthetic acceptance fixture embedded and can also import reach and offset
#' CSV files.
#'
#' @param open Logical; if `TRUE`, open the UI with [utils::browseURL()]. Use
#'   `FALSE` to return the path without launching a browser.
#' @return Invisibly, the absolute path to the UI HTML file.
#' @export
hq_launch_ui <- function(open = interactive()) {
  path <- hq_ui_path()
  if (isTRUE(open)) utils::browseURL(path)
  invisible(path)
}
