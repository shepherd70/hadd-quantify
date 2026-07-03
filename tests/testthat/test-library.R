# M2 coefficient library — presence, version stamp, provenance (t26/t22/t18)

test_that("library objects are present and version-stamped", {
  for (obj in list(hq_conventions, hq_quality_tiers, hq_habitat_base,
                   hq_severity_tiers, hq_severity_crosswalk)) {
    expect_s3_class(obj, "tbl_df")
    expect_equal(attr(obj, "library_version"), "0.1.0-provisional")
  }
})

test_that("every coefficient is marked provisional-uncited (MAJ-2)", {
  expect_true(all(hq_quality_tiers$provenance_status == "provisional-uncited"))
  expect_true(all(hq_habitat_base$provenance_status == "provisional-uncited"))
  expect_true(all(hq_severity_tiers$provenance_status == "provisional-uncited"))
})

test_that("ratified anchors match the signed-off methods (D2/D3)", {
  expect_equal(hq_quality_tiers$condition_value, c(1.00, 0.65, 0.35, 0.10))
  alt <- hq_severity_tiers[hq_severity_tiers$category == "Alteration", ]
  expect_equal(alt$severity, c(0.75, 0.50, 0.25))
  expect_equal(hq_severity_tiers$severity[hq_severity_tiers$label == "destruction"], 1.00)
})

test_that("habitat base values are on [0,1] with a single reference type = 1.0 (D1)", {
  expect_true(all(hq_habitat_base$base_value >= 0 & hq_habitat_base$base_value <= 1))
  expect_equal(sum(hq_habitat_base$reference), 1L)
  expect_equal(hq_habitat_base$base_value[hq_habitat_base$reference], 1.0)
})
