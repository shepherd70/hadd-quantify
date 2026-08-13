test_that("packaged static UI is discoverable", {
  p <- hq_ui_path()
  expect_true(file.exists(p))
  html <- readLines(p, warn = FALSE)
  expect_true(any(grepl("HADD Review Console", html, fixed = TRUE)))
  expect_true(any(grepl("defaultReaches", html, fixed = TRUE)))
  expect_true(any(grepl("calcLoss", html, fixed = TRUE)))
  expect_identical(hq_launch_ui(open = FALSE), invisible(p))
})

# The UI reimplements the metric in JavaScript so it can be opened from disk with
# no R installed. That is a second implementation of the engine, and nothing stops
# it drifting from R/service.R. The tests below run the page's own arithmetic under
# node and require it to agree with calc_hadd()/calc_offset_lift() on the shipped
# fixture, so a change to one side that is not mirrored in the other fails here.

# Slice the pure computational region out of the page: the script self-bootstraps
# (it calls render() and binds DOM handlers at load), so the whole block cannot be
# evaluated headlessly. Everything from HORIZON to the end of makeBalance() is
# DOM-free -- el() is defined there but never called.
.ui_extract_js <- function(html) {
  start <- grep("const HORIZON", html, fixed = TRUE)
  mb <- grep("function makeBalance", html, fixed = TRUE)
  if (length(start) != 1L || length(mb) != 1L) {
    stop("UI script markers moved; update .ui_extract_js()", call. = FALSE)
  }
  close_at <- which(html == "    }" & seq_along(html) > mb)
  if (!length(close_at)) {
    stop("could not find the end of makeBalance(); update .ui_extract_js()",
         call. = FALSE)
  }
  html[start:close_at[1]]
}

# console.log() sends bare numbers through util.inspect(), which wraps them in
# ANSI colour codes when node believes stdout is a terminal. Drivers below emit
# strings to avoid it; this strips any that survive so a node version change
# cannot break the comparison in a confusing way.
.ui_strip_ansi <- function(x) gsub("\033\\[[0-9;]*m", "", x)

test_that("the UI's JavaScript engine agrees with the R engine", {
  node <- Sys.which("node")
  skip_if(!nzchar(node), "node not available")

  html <- readLines(hq_ui_path(), warn = FALSE)
  js <- .ui_extract_js(html)

  # Emit CSV rather than JSON so the suite gains no parser dependency.
  driver <- c(
    'const loss = calcLoss(defaultReaches);',
    'const gain = calcGain(defaultOffsets);',
    'console.log("id,kind,hu_yr,dsay");',
    'loss.forEach(r => console.log([r.reach_id, "loss", r.hu_yr, r.dsay].join(",")));',
    'gain.forEach(o => console.log([o.offset_id, "gain", o.gain_hu_yr, o.gain_dsay].join(",")));'
  )

  script <- tempfile(fileext = ".js")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(js, driver), script)

  out <- suppressWarnings(system2(node, shQuote(script), stdout = TRUE, stderr = TRUE))
  status <- attr(out, "status")
  if (!is.null(status) && status != 0) {
    fail(paste0("node failed to evaluate the UI script:\n", paste(out, collapse = "\n")))
  }
  js_rows <- utils::read.csv(text = paste(.ui_strip_ansi(out), collapse = "\n"),
                             stringsAsFactors = FALSE)

  root <- system.file("extdata", "synthetic_project", package = "haddquantify")
  skip_if(!nzchar(root), "synthetic project fixture not installed")
  reaches <- utils::read.csv(file.path(root, "impact_reaches.csv"), na.strings = "")
  offsets <- utils::read.csv(file.path(root, "offsets.csv"), na.strings = "")

  r_loss <- calc_hadd(reaches)
  r_gain <- calc_offset_lift(offsets)

  js_loss <- js_rows[js_rows$kind == "loss", ]
  js_gain <- js_rows[js_rows$kind == "gain", ]

  # The page embeds its own copy of the fixture; if that copy goes stale the row
  # sets diverge before any arithmetic is compared.
  expect_identical(js_loss$id, as.character(reaches$reach_id))
  expect_identical(js_gain$id, as.character(offsets$offset_id))

  # Per-row, not just totals: offsetting errors would cancel in a total.
  expect_equal(js_loss$hu_yr, r_loss$hu_yr, tolerance = 1e-8)
  expect_equal(js_loss$dsay, r_loss$dsay, tolerance = 1e-8)
  expect_equal(js_gain$hu_yr, r_gain$gain_hu_yr, tolerance = 1e-8)
  expect_equal(js_gain$dsay, r_gain$gain_dsay, tolerance = 1e-8)

  expect_equal(sum(js_loss$hu_yr), attr(r_loss, "total_hu_yr"), tolerance = 1e-8)
  expect_equal(sum(js_gain$hu_yr), attr(r_gain, "total_hu_yr"), tolerance = 1e-8)
})

test_that("the UI carries the annual-bucket service integration", {
  # Guards the specific behaviour the July remediation changed: a sub-annual
  # duration must be credited as a fraction of a year, not rounded up to one.
  # If the JS reverts to end-of-year sampling this reach jumps to a full year.
  node <- Sys.which("node")
  skip_if(!nzchar(node), "node not available")

  js <- .ui_extract_js(readLines(hq_ui_path(), warn = FALSE))
  driver <- 'console.log(String(serviceYears(1, "temporary", 0.25, 0, null, 0, 0)));'
  script <- tempfile(fileext = ".js")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(js, driver), script)

  js_service <- as.numeric(.ui_strip_ansi(system2(node, shQuote(script), stdout = TRUE)))
  expect_equal(js_service, 0.25, tolerance = 1e-12)
  expect_equal(js_service,
               hq_service_years(severity = 1, impact_type = "temporary",
                                duration_yr = 0.25, rate = 0),
               tolerance = 1e-12)
})
