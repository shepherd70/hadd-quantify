# M2 coefficient library — presence, version stamp, provenance (t26/t22/t18)

test_that("library objects are present and version-stamped", {
  for (obj in list(hq_conventions, hq_quality_tiers, hq_habitat_base,
                   hq_severity_tiers, hq_severity_crosswalk)) {
    expect_s3_class(obj, "tbl_df")
    expect_equal(attr(obj, "library_version"), "0.1.0-provisional")
  }
})

test_that("every coefficient is graded and cited (MAJ-2)", {
  for (obj in list(hq_quality_tiers, hq_habitat_base, hq_severity_tiers, hq_severity_crosswalk)) {
    expect_true(all(obj$provenance_grade %in% c("sourced", "source-informed")))
    expect_true(all(nzchar(obj$source)))
  }
  # every cited source id resolves to the source register
  ids <- unique(unlist(strsplit(
    paste(c(hq_quality_tiers$source, hq_habitat_base$source, hq_severity_tiers$source),
          collapse = ";"), ";")))
  expect_true(all(ids %in% hq_coefficient_sources$source_id))
  # Destruction is fully sourced (definitional total loss)
  expect_equal(hq_severity_tiers$provenance_grade[hq_severity_tiers$label == "destruction"],
               "sourced")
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
