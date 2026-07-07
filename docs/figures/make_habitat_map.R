# Habitat-map figure for the M8 remote-sensing classification (t78, plan 7).
#
# Base R + sf graphics only (no ggplot2 / no added package dependency), matching
# docs/figures/make_sensitivity_figures.R. Renders the RS-classified synthetic AOI:
# habitat-unit polygons filled by predicted mesohabitat type, the impact footprint
# outlined, and the predicted condition tier labelled per unit.
#
# The classified layer is SYNTHETIC (data-raw/build_habitat_classifier.R, a prototype
# on n=24 surrogate surveys); the figure is illustrative, not a fielded map.
#
# Run:  Rscript docs/figures/make_habitat_map.R
# Out:  docs/figures/fig-habitat-map.png

suppressWarnings(suppressMessages({
  pkgload::load_all(".", quiet = TRUE)
  library(sf)
}))

DIR <- file.path("data-raw", "m8-testdata")
gpkg <- file.path(DIR, "aoi_classified.gpkg")
if (!file.exists(gpkg)) {
  message("classified AOI not found -- building the classifier first ...")
  invisible(capture.output(source("data-raw/build_habitat_classifier.R")))
}
classified <- sf::st_read(gpkg, quiet = TRUE)
td <- readRDS(file.path(DIR, "m8_testdata.rds"))
ver <- read.csv("inst/extdata/hq_classifier_manifest.csv")$classifier_version[1]

out_dir <- "docs/figures"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Okabe-Ito colourblind-safe palette keyed to the mesohabitat types present.
ok <- c("#0072B2", "#D55E00", "#E69F00", "#56B4E9", "#009E73", "#CC79A7",
        "#F0E442", "#999999")
types <- sort(unique(classified$habitat_type))
pal <- setNames(ok[seq_along(types)], types)

png(file.path(out_dir, "fig-habitat-map.png"), width = 1600, height = 470, res = 150)
op <- par(mar = c(3.8, 1.0, 3.2, 0.5), xaxs = "i", yaxs = "i")

bb <- sf::st_bbox(classified)
plot(sf::st_geometry(classified), col = pal[classified$habitat_type],
     border = "grey30", lwd = 1, reset = FALSE,
     xlim = c(bb["xmin"] - 8, bb["xmax"] + 8),
     ylim = c(bb["ymin"] - 6, bb["ymax"] + 6))
# impact footprint outline (where the HADD is assessed)
plot(sf::st_geometry(td$footprint), border = "#D55E00", lwd = 2.5, lty = 2,
     add = TRUE)
# predicted condition tier at each unit centroid
cc <- suppressWarnings(sf::st_coordinates(sf::st_centroid(sf::st_geometry(classified))))
text(cc[, 1], cc[, 2], labels = classified$tier, cex = 0.6, font = 2, col = "grey10")

title(main = "Synthetic AOI - RS-classified habitat units (illustrative prototype)",
      cex.main = 1.0)
mtext(sprintf("fill = predicted mesohabitat type | bold label = predicted condition tier | dashed = impact footprint  (classifier %s)", ver),
      side = 3, line = 0.1, cex = 0.7, col = "grey30")
legend(x = bb["xmin"] - 8, y = bb["ymin"] - 8, legend = types, fill = pal[types],
       border = "grey30", bty = "n", cex = 0.72, horiz = TRUE, xpd = NA,
       text.width = NA)

par(op)
dev.off()
cat(sprintf("Wrote %s/fig-habitat-map.png (classifier %s, synthetic)\n", out_dir, ver))
