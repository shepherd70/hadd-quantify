# M5 sensitivity sweeps (t61 coefficients ±20%, t62 quality anchors, t63 severity anchors)

cases <- hq_example_cases()

test_that("severity resolver maps tiers to the library values", {
  expect_equal(hq_severity_value(c("destruction", "severe", "moderate", "minor")),
               c(1.00, 0.75, 0.50, 0.25))
  expect_error(hq_severity_value("context"))   # NA in library -> undefined
  expect_error(hq_severity_value("bogus"))
})

test_that("coefficient sweep brackets the base and is monotone (t61)", {
  sw <- hq_sweep_coefficients(cases$small_alteration$reaches, pct = 0.20)
  expect_equal(nrow(sw), 3)
  expect_equal(sw$scenario, c("low", "base", "high"))
  base_net <- sw$net_hu_yr[sw$scenario == "base"]
  expect_equal(base_net, -(500 * (0.50 * 0.65) * 0.50 * 20))   # -1,625
  # a bigger loss (scaling up) => more negative net; smaller => less negative
  expect_lt(sw$net_hu_yr[sw$scenario == "high"], base_net)
  expect_gt(sw$net_hu_yr[sw$scenario == "low"],  base_net)
})

test_that("coefficient sweep clamps at 1.0 (no impossible quality/severity)", {
  # large_destruction is already quality=1, severity=1; scaling up must clamp, not exceed
  sw <- hq_sweep_coefficients(cases$large_destruction$reaches, pct = 0.20)
  expect_equal(sw$net_hu_yr[sw$scenario == "high"], sw$net_hu_yr[sw$scenario == "base"])
})

test_that("quality-anchor sweep shows the D3-variant spread (t62)", {
  sw <- hq_sweep_quality(cases$small_alteration$reaches)
  expect_equal(nrow(sw), 2)
  # run/Moderate: base 0.50 x 0.65 = 0.325; variant 0.50 x 0.50 = 0.25 -> smaller loss
  base_net <- sw$net_hu_yr[grepl("base", sw$variant)]
  var_net  <- sw$net_hu_yr[grepl("variant", sw$variant)]
  expect_equal(base_net, -(500 * 0.325 * 0.50 * 20))   # -1,625
  expect_equal(var_net,  -(500 * 0.250 * 0.50 * 20))   # -1,250
  expect_gt(var_net, base_net)   # variant anchors -> less loss for a Moderate reach
})

test_that("severity-anchor sweep shows the D2-variant spread (t63)", {
  sw <- hq_sweep_severity(cases$multi_reach_mixed$reaches)
  expect_equal(nrow(sw), 2)
  base_net <- sw$net_hu_yr[grepl("base", sw$variant)]
  var_net  <- sw$net_hu_yr[grepl("variant", sw$variant)]
  # base severe 0.75 / minor 0.25 ; variant severe 0.80 / minor 0.20 -> net differs
  expect_false(isTRUE(all.equal(base_net, var_net)))
  # variant: minor 0.25->0.20 (less), severe 0.75->0.80 (more); severe reach dominates -> more loss
  expect_lt(var_net, base_net)
})

test_that("sweeps accept an offset case (net_positive) without error", {
  cs <- cases$net_positive
  expect_s3_class(hq_sweep_coefficients(cs$reaches, cs$offsets), "tbl_df")
  expect_s3_class(hq_sweep_severity(cs$reaches, cs$offsets), "tbl_df")
})
