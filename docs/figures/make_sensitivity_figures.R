# Generate the M5 defensibility & sensitivity report figures (tracker t64).
#
# Base R graphics only (no ggplot2 / no added package dependency) so the figures
# are reproducible from a bare checkout. Reads the same sweep engine and cases
# the report cites, so figures and prose stay in sync.
#
# Run:  Rscript docs/figures/make_sensitivity_figures.R
# Out:  docs/figures/fig-coefficient-tornado.png
#       docs/figures/fig-anchor-choice.png
#       docs/figures/fig-net-positive-robustness.png

suppressMessages(pkgload::load_all(".", quiet = TRUE))

out_dir <- "docs/figures"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

cases <- hq_example_cases()

# Okabe-Ito colourblind-safe palette
ok <- c(blue = "#0072B2", vermillion = "#D55E00", orange = "#E69F00",
        sky = "#56B4E9", green = "#009E73", grey = "#8C8C8C")

# Pretty case labels (display order handled per figure).
lab <- c(small_alteration = "Small alteration",
         temporary_disruption_recovery = "Temporary + recovery",
         multi_reach_mixed = "Multi-reach mixed",
         large_destruction = "Large destruction",
         net_positive = "Net-positive (loss + offset)")

pct <- function(scenario, base) (scenario - base) / abs(base) * 100

open_png <- function(file, w = 1700, h = 1050) {
  png(file.path(out_dir, file), width = w, height = h, res = 200)
}
caption <- function(txt) {
  mtext(txt, side = 1, line = 3.6, adj = 0, cex = 0.6, col = ok["grey"], font = 3)
}

# ---------------------------------------------------------------------------
# Figure 1 - Coefficient sensitivity tornado (+/-20% on severity & quality)
# ---------------------------------------------------------------------------
loss_cases <- c("large_destruction", "small_alteration",
                "multi_reach_mixed", "temporary_disruption_recovery")
tor <- t(sapply(loss_cases, function(nm) {
  s <- hq_sweep_coefficients(cases[[nm]]$reaches, cases[[nm]]$offsets)
  b <- s$net_hu_yr[s$scenario == "base"]
  c(low = pct(s$net_hu_yr[s$scenario == "low"],  b),   # -20% coeff -> smaller loss (>0)
    high = pct(s$net_hu_yr[s$scenario == "high"], b))  # +20% coeff -> larger loss  (<0)
}))
# order by peak-to-peak swing, smallest at top
swing <- tor[, "low"] - tor[, "high"]
ord <- order(swing)
tor <- tor[ord, , drop = FALSE]

open_png("fig-coefficient-tornado.png")
par(mar = c(5.2, 11.5, 4.2, 2.4), xaxs = "i", las = 1)
xmax <- ceiling(max(abs(tor)) / 10) * 10 + 5
plot(NA, xlim = c(-xmax, xmax), ylim = c(0.4, nrow(tor) + 0.6),
     axes = FALSE, xlab = "", ylab = "")
grid_at <- seq(-xmax + 5, xmax - 5, by = 10)
abline(v = grid_at, col = "grey92", lwd = 1)
abline(v = 0, col = "grey55", lwd = 1.4)
bh <- 0.34
for (i in seq_len(nrow(tor))) {
  y <- i
  # -20% coefficient scenario (loss reduced -> bar to the right)
  rect(0, y - bh, tor[i, "low"], y + bh, col = ok["blue"], border = NA)
  # +20% coefficient scenario (loss increased -> bar to the left)
  rect(tor[i, "high"], y - bh, 0, y + bh, col = ok["vermillion"], border = NA)
  # direct value labels
  if (abs(tor[i, "low"]) > 0.5)
    text(tor[i, "low"], y, sprintf("+%.0f%%", tor[i, "low"]),
         pos = 4, cex = 0.72, col = ok["blue"], font = 2, offset = 0.3)
  if (abs(tor[i, "high"]) > 0.5)
    text(tor[i, "high"], y, sprintf("%.0f%%", tor[i, "high"]),
         pos = 2, cex = 0.72, col = ok["vermillion"], font = 2, offset = 0.3)
}
axis(1, at = grid_at, labels = paste0(grid_at, "%"),
     cex.axis = 0.72, col = "grey55", col.axis = "grey30", tck = -0.02)
axis(2, at = seq_len(nrow(tor)), labels = lab[rownames(tor)],
     tick = FALSE, cex.axis = 0.9, line = -0.4)
title(main = "Coefficient uncertainty dominates the result",
      adj = 0, cex.main = 1.18, font.main = 2, line = 2.4)
mtext(expression(paste("Change in net HU·yr under a ±20% perturbation of severity and quality (base = 0)")),
      side = 3, adj = 0, cex = 0.8, col = "grey30", line = 0.9)
legend("bottomleft", inset = c(0.0, 0.02), bty = "n", cex = 0.72,
       fill = c(ok["blue"], ok["vermillion"]), border = NA,
       legend = c("Coefficients −20% (smaller loss)",
                  "Coefficients +20% (larger loss)"))
caption("Source: hq_sweep_coefficients() over hq_example_cases() (net HU·yr, 0% headline).")
dev.off()

# ---------------------------------------------------------------------------
# Figure 2 - Anchor-choice sensitivity (D3 quality vs D2 severity variant)
# ---------------------------------------------------------------------------
anchor_cases <- c("multi_reach_mixed", "small_alteration",
                  "large_destruction", "temporary_disruption_recovery")
anc <- t(sapply(anchor_cases, function(nm) {
  q <- hq_sweep_quality(cases[[nm]]$reaches, cases[[nm]]$offsets)
  s <- hq_sweep_severity(cases[[nm]]$reaches, cases[[nm]]$offsets)
  c(d3 = pct(q$net_hu_yr[2], q$net_hu_yr[1]),
    d2 = pct(s$net_hu_yr[2], s$net_hu_yr[1]))
}))
ord2 <- order(abs(anc[, "d3"]))          # smallest movement at top
anc <- anc[ord2, , drop = FALSE]

open_png("fig-anchor-choice.png")
par(mar = c(5.2, 11.5, 4.2, 2.4), las = 1)
xhi <- ceiling(max(anc) / 5) * 5 + 4                 # +ve side carries the D3 movement
xlo <- floor(min(min(anc), -5) / 5) * 5              # small -ve room for D2
plot(NA, xlim = c(xlo, xhi), ylim = c(0.4, nrow(anc) + 0.6),
     axes = FALSE, xlab = "", ylab = "")
abline(v = seq(xlo, floor(xhi/5)*5, by = 5), col = "grey92")
abline(v = 0, col = "grey55", lwd = 1.4)
gap <- 0.2; bh2 <- 0.17
for (i in seq_len(nrow(anc))) {
  yd3 <- i + gap; yd2 <- i - gap
  rect(0, yd3 - bh2, anc[i, "d3"], yd3 + bh2, col = ok["blue"], border = NA)
  rect(0, yd2 - bh2, anc[i, "d2"], yd2 + bh2, col = ok["orange"], border = NA)
  fmt <- function(v) if (v == 0) "0%" else sprintf("%+.0f%%", v)
  text(anc[i, "d3"], yd3, fmt(anc[i, "d3"]), pos = if (anc[i,"d3"] >= 0) 4 else 2,
       cex = 0.7, col = ok["blue"], font = 2, offset = 0.3)
  text(anc[i, "d2"], yd2, fmt(anc[i, "d2"]), pos = if (anc[i,"d2"] >= 0) 4 else 2,
       cex = 0.7, col = ok["orange"], font = 2, offset = 0.3)
}
xt <- seq(xlo, floor(xhi/5)*5, by = 5)
axis(1, at = xt, labels = paste0(xt, "%"), cex.axis = 0.72,
     col = "grey55", col.axis = "grey30", tck = -0.02)
axis(2, at = seq_len(nrow(anc)), labels = lab[rownames(anc)],
     tick = FALSE, cex.axis = 0.9, line = -0.4)
title(main = "The quality anchor moves results; the severity anchor barely does",
      adj = 0, cex.main = 1.12, font.main = 2, line = 2.4)
mtext("Change in net HU·yr from swapping to the documented variant anchor set",
      side = 3, adj = 0, cex = 0.8, col = "grey30", line = 0.9)
legend("bottomright", inset = c(0, 0.02), bty = "n", cex = 0.72,
       fill = c(ok["blue"], ok["orange"]), border = NA,
       legend = c("Quality anchors (D3): 1.0/0.50/0.20/0.05",
                  "Severity anchors (D2): 0.80/0.50/0.20"))
caption("Source: hq_sweep_quality() and hq_sweep_severity() over hq_example_cases().")
dev.off()

# ---------------------------------------------------------------------------
# Figure 3 - Net-positive case robustness with offset-side uncertainty
# ---------------------------------------------------------------------------
np <- cases$net_positive
sc <- hq_sweep_coefficients(np$reaches, np$offsets)
sq <- hq_sweep_quality(np$reaches, np$offsets)
ss <- hq_sweep_severity(np$reaches, np$offsets)
vals <- c(
  "Reach coeffs -20%" = sc$net_hu_yr[sc$scenario == "low"],
  "Base" = sc$net_hu_yr[sc$scenario == "base"],
  "Reach coeffs +20%" = sc$net_hu_yr[sc$scenario == "high"],
  "Offset delivery -20%" = sc$net_hu_yr[sc$scenario == "offset_low"],
  "Adverse: reach +20%, offset -20%" = sc$net_hu_yr[sc$scenario == "adverse"],
  "Quality D3 variant" = sq$net_hu_yr[2],
  "Severity D2 variant" = ss$net_hu_yr[2])
vals <- rev(vals)   # barplot draws bottom-up

open_png("fig-net-positive-robustness.png", h = 950)
par(mar = c(5.2, 12.5, 4.2, 3.0), las = 1)
lim <- range(vals)
xlim <- c(min(lim[1] * 1.20, -5000), max(lim[2] * 1.18, 5000))
cols <- ifelse(vals >= 0, ok["green"], ok["vermillion"])
bp <- barplot(vals, horiz = TRUE, col = cols, border = NA,
              xlim = xlim, axes = FALSE, names.arg = "")
abline(v = 0, col = ok["vermillion"], lwd = 1.8)
abline(v = pretty(xlim), col = "grey92")
barplot(vals, horiz = TRUE, col = cols, border = NA, add = TRUE,
        axes = FALSE, names.arg = "")
axis(1, at = pretty(xlim),
     labels = format(pretty(xlim), big.mark = ",", scientific = FALSE),
     cex.axis = 0.72, col = "grey55", col.axis = "grey30", tck = -0.02)
axis(2, at = bp, labels = names(vals), tick = FALSE, cex.axis = 0.86, line = -0.4)
text(vals, bp, labels = format(round(vals), big.mark = ","),
     pos = ifelse(vals >= 0, 4, 2), cex = 0.74, col = "grey20", font = 2, offset = 0.3)
title(main = "Offset under-delivery can erase a nominal surplus",
      adj = 0, cex.main = 1.18, font.main = 2, line = 2.4)
mtext("Net HU.yr for the loss + offset case under reach-side, offset-side, and adverse sweeps",
      side = 3, adj = 0, cex = 0.8, col = "grey30", line = 0.9)
mtext("no net loss (0)", side = 1, at = 0, line = -1.2, cex = 0.66,
      col = ok["vermillion"], font = 3, adj = -0.05)
caption("Source: hq_sweep_coefficients(), hq_sweep_quality(), and hq_sweep_severity() over the net-positive case.")
dev.off()

cat("Figures written to", out_dir, "\n")
