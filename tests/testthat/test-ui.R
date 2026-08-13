test_that("packaged static UI is discoverable", {
  p <- hq_ui_path()
  expect_true(file.exists(p))
  html <- readLines(p, warn = FALSE)
  expect_true(any(grepl("HADD Review Console", html, fixed = TRUE)))
  expect_true(any(grepl("defaultReaches", html, fixed = TRUE)))
  expect_true(any(grepl("calcLoss", html, fixed = TRUE)))
  expect_identical(hq_launch_ui(open = FALSE), invisible(p))
})
