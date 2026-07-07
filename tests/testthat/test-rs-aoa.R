# Area of applicability / extrapolation mask (M8 Phase 4, t77; Meyer & Pebesma 2021).
# Pure feature-space geometry -- no imagery or fitted model required.

train <- rbind(
  c(ndvi = 0.10, chm = 1.00),
  c(ndvi = 0.15, chm = 1.20),
  c(ndvi = 0.20, chm = 0.90),
  c(ndvi = 0.12, chm = 1.10),
  c(ndvi = 0.18, chm = 1.05),
  c(ndvi = 0.14, chm = 0.95))

test_that("points inside the training cloud are in the AOA; far points are flagged", {
  newdata <- rbind(
    same   = c(ndvi = 0.15, chm = 1.20),   # equals a training point -> DI 0
    inside = c(ndvi = 0.16, chm = 1.00),   # central to the cloud
    far    = c(ndvi = 0.90, chm = 8.00))   # wildly outside the training envelope
  a <- hq_rs_aoa(train, newdata)
  expect_equal(unname(a$aoa), c(TRUE, TRUE, FALSE))
  expect_equal(a$di[["same"]], 0)
  expect_gt(a$di[["far"]], a$threshold)
  expect_length(a$di_train, nrow(train))
  expect_gt(a$threshold, 0)
})

test_that("AOA is invariant to the overall scale of variable weights", {
  newdata <- rbind(c(ndvi = 0.16, chm = 1.0), c(ndvi = 0.9, chm = 8.0))
  a1 <- hq_rs_aoa(train, newdata, weights = c(ndvi = 1,  chm = 1))
  a2 <- hq_rs_aoa(train, newdata, weights = c(ndvi = 10, chm = 10))
  expect_equal(a1$di, a2$di)
  expect_equal(a1$aoa, a2$aoa)
})

test_that("relative weights change the dissimilarity index", {
  newdata <- rbind(c(ndvi = 0.16, chm = 3.0))   # off mainly on the chm axis
  a_eq     <- hq_rs_aoa(train, newdata)
  a_lowchm <- hq_rs_aoa(train, newdata, weights = c(ndvi = 1, chm = 0.01))
  expect_lt(a_lowchm$di[1], a_eq$di[1])          # down-weighting chm lowers its dissimilarity
})

test_that("hq_rs_aoa validates inputs and drops zero-variance predictors", {
  expect_error(hq_rs_aoa(train, cbind(train, extra = 1)), "same predictor columns")
  expect_error(hq_rs_aoa(train[1, , drop = FALSE], train), "two training")
  tconst <- cbind(train, flat = 5)
  nconst <- cbind(rbind(c(ndvi = 0.15, chm = 1.20)), flat = 5)
  expect_warning(hq_rs_aoa(tconst, nconst), "zero-variance")
})
