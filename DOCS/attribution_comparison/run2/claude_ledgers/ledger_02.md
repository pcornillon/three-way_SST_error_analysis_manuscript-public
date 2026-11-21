# Ledger 02 — reader group 02 (batches 06–10)

## Files read (first and last `## ` heading, copied exactly)

- `batch_06/2026-08-29_1230_EDT_cornillon-laptop_part1of3.md`
  - first: `## P1 · 2026-08-29 12:29 EDT · Three diagnostics on the Table 3 estimator ratios`
  - last: `## P21 · 2026-09-02 12:20 EDT · Commit the backfilled session log`
- `batch_07/2026-08-29_1230_EDT_cornillon-laptop_part2of3.md`
  - first: `## P22 · 2026-09-02 12:29 EDT · Shouldn't I get two panels, "All" and "dT<0.155" side-by-sid`
  - last: `## P46 · 2026-09-04 23:42 EDT · Six answers; hold off on running`
- `batch_07/2026-08-29_1230_EDT_cornillon-laptop_part3of3.md`
  - first: `## P47 · 2026-09-05 00:12 EDT · int16 confirmed, and what the nc4 edits are`
  - last: `## P49 · 2026-09-05 00:33 EDT · Commit and push both repos`
- `batch_08/2026-09-08_1015_CEST_cornillon-laptop.md`
  - first: `## P1 · 2026-09-08 10:15 CEST · Where the previous session left off`
  - last: `## P14 · 2026-09-09 08:41 CEST · Kill the run; commit and hand over`
- `batch_09/2026-09-09_0249_EDT_satdat1_part1of2.md`
  - first: `## P1 · 2026-09-09 02:49 EDT · The January 2003 test, redone on satdat1`
  - last: `## ⚙ Background event · 2026-09-10 16:00 EDT · buee42gzr toolu_01CbZxLV1PiiskJ3ToBPJuTG /private/tmp/claude`
- `batch_10/2026-09-09_0249_EDT_satdat1_part2of2.md`
  - first: `## P11 · 2026-09-11 08:55 EDT · Still three jobs? and how long is a year?`
  - last: `## P17 · 2026-09-26 08:19 EDT · Carry the asks to STATUS.md and close out`

"In current ms?" was checked against `current_manuscript.tex` with `\iffalse … \fi` blocks and `%` comments removed; "in baseline?" against `manuscript_2026-07-20.tex`. Prompt numbers are the `## P##` headings of each log (the 0829_1230 log's headings run one ahead of the LOG.md P-numbers its own text cites; I used the headings). In "a d r", NA means the work was not in these batches.

## Ledger

| name (≤12 words) | first appearance | proposer | in current ms? | in baseline? | class | idea_c | work_c | a d r | prompts | evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| A−M clip acts on sensors only; buoy insensitive to clip | 0829_1230-P1 | assistant (from Peter's ratio question) | yes (§5 iter-clip: "contains no buoy term") | no | i | 60 | 85 | c NA NA | 0829_1230-P1 | Peter read the clip as AMSR-E-only; assistant's odd-one-out attribution showed otherwise (D45): "the iterative-3σ clip is a *satellite* clip, not an AMSR-E clip" (0829_1230 P1). |
| Whole-orbit (cluster) bootstrap for sampling uncertainty | 0829_1230-P1 | assistant (in these batches; P27 calls pseudo-replication "already on the open list") | yes (§5.6, "redraw whole orbits") | no (iid bootstrap) | i | 50 | 90 | c NA NA | 0829_1230-P1, 0829_1230-P28 | Peter asked for a significance test; assistant chose orbit clusters unasked: "An iid bootstrap understates that width by 2.5×, so I report the cluster one" (0829_1230 P1). Origin may predate these batches. |
| 3×3 SST heterogeneity strata: σ_buoy rises steeply, σ_AMSR-E flat, σ_MODIS rises | 0829_1230-P4 | Peter | yes (§6 representativeness; App. B, fig:app_spread; now SD of nine cells, not range) | no (only qualitative claim) | i | 15 | 85 | c NA NA | 0829_1230-P4–P5, 0829_1230-P7, 0829_1230-P14, 0829_1230-P24, 0829_1230-P26–P28, 0829_1230-P35 | Peter asked for binning on max−min; assistant added the AMSR-E-as-control reading: "AMSR-E is the control, and it says the trend is not a general artefact of stratifying on a MODIS-derived quantity" (0829_1230 P5). |
| Buoy instrument error ≈ σ_buoy in most uniform decile, upper bound | 0829_1230-P4 | Peter (aim); assistant (bound and caveats) | yes (§6 "likely closer to the 0.16 °C … with the caveat") | no | i | 35 | 85 | c NA NA | 0829_1230-P4–P5, 0829_1230-P26–P28, 0829_1230-P33 | Peter wanted to cut the point-versus-area term; assistant said 10 km cells leave sub-cell mismatch and listed c_AM as a caveat (P27): "dT₃ₓ₃ is a lower bound on the point-versus-area mismatch, not a measure of it" (0829_1230 P4). |
| σ_buoy largest at western-boundary-current fronts | 0829_1230-P1 | Peter (gradient hypothesis); assistant located the fronts | yes (§6 spatial, "downstream of the separation of the major western boundary currents") | partly ("coastal and high-latitude bins") | p | 10 | 80 | c NA NA | 0829_1230-P1 | Assistant confirmed Peter's gradient hypothesis and placed it, a localisation he had not specified: "The hotspots are without exception western-boundary-current fronts" (0829_1230 P1). Not clear whether the manuscript sentence comes from this or from later maps. |
| MODIS error tied to aerosol/dust (tropical Atlantic, Arabian) | 0829_1230-P1 | baseline (humans) | yes (§6, §7 Saharan and Arabian dust) | yes (tropical Atlantic, Saharan dust) | none | 0 | 0 | - - - | 0829_1230-P1 | Assistant raised it as an aside and Peter did not follow it up (ASK 2): "the MODIS-odd hotspots are the Arabian Sea (28.1 % at 21°N 63°E) and the 13–19°N tropical Atlantic dust corridor — aerosol, not gradient" (0829_1230 P1). |
| Representativeness variance lands in σ_buoy alone | 0829_1230-P3 | baseline (humans) | yes (§6 representativeness; App. B Table) | yes | p | 0 | 20 | c NA NA | 0829_1230-P3, 0829_1230-P7 | Baseline idea; assistant gave the algebra when Peter was surprised that σ_AMSR-E did not move: "A buoy-only error is invisible to both satellite σ by construction" (0829_1230 P7). |
| Natural-neighbour, not nearest, AMSR-E on L2eqa; trade-off ~1 % | 0829_1230-P37 | Peter (question; spotted the nearest field) | yes (§3.2 trade-off paragraph; Table nearest column; data tables) | no | i | 30 | 75 | b NA NA | 0829_1230-P37–P41, 0829_1230-P43, 0829_1230-P45, 0908_1015-P1, 0908_1015-P8–P9, 0909_0249-P1–P2, 0909_0249-P16 | Peter found the matchups used the nearest field after the assistant had wrongly reversed itself (P41): "we appear to have used the "nearest" version of the regridding of AMSR-E" (0829_1230 P43). The assistant contributed the gradient-versus-smoothing trade-off. |
| Matchup tables carry 9×9 1 km MODIS blocks, cell SD/count | 0829_1230-P45 | Peter | yes (§4.1 table contents; Data availability) | no | p | 0 | 85 | c - - | 0829_1230-P45–P49, 0908_1015-P10–P14, 0909_0249-P1–P8, 0909_0249-P10–P15 | Peter specified the blocks (P45), distance (0908_1015 P12) and SD/count (0909_0249 P6); assistant coded and tested them: "include the 9x9  pixel (the ~1km pixels) region centered on that good pixel just found" (0829_1230 P45). |
| σ plotted against latitude, by season and instrument | 0829_1230-P8 | Peter | yes, inferred (fig:hovmoller latitude-band profiles) | no | p | 0 | 80 | c - - | 0829_1230-P8–P19, 0829_1230-P22, 0829_1230-P24 | Peter proposed the layout and its later refinements; assistant drew the figures and picked the styles: "make a plot where the horizonatal axis is sigma and the vertical axis is latitude of Fig. 10" (0829_1230 P8). |
| AMSR-E swath asymmetry is not a representativeness artefact | 0829_1230-P6 | Peter (hypothesis) | no (orbit-position strata out of build) | no | i | 30 | 85 | c NA NA | 0829_1230-P6–P7, 0829_1230-P24 | Peter predicted survival; assistant's bootstrap corrected its own "unchanged" claim and added the top decile (D50, D51): "What separates it from σ_buoy is **coherence, not size**" (0829_1230 P7). |
| σ_buoy linear in ΔT3x3; intercept 0.10–0.13 °C | 0829_1230-P26 | assistant (fit added unasked) | no (§6.8 out of build) | no | i | 50 | 90 | c - - | 0829_1230-P26, 0829_1230-P28–P29, 0829_1230-P31–P32 | Peter asked only for the plot and then disputed the linearity (P28): "Added the least-squares fit unasked — you asked only for the plot, but the intercept is the number the plot exists to produce" (0829_1230 P26). |
| Equal-count-decile aggregation bias (Jensen) explains convexity | 0829_1230-P29 | Peter (mechanism); assistant (sign, measurement) | no | no | i | 45 | 85 | c - - | 0829_1230-P28–P32 | Peter named the median-plotting mechanism but had the sign wrong; assistant corrected it (D53): "It biases the point *up*, not down — and it is the whole explanation" (0829_1230 P29). |
| Patch-sampling prediction of representativeness slope; linear-not-quadrature puzzle | 0829_1230-P33 | Peter (question); assistant (d₂ model, rejected quadrature) | no | no | i | 35 | 90 | c - - | 0829_1230-P33–P35 | Peter posed the sampling question; assistant derived the expected range, tested quadrature and ruled out an inversion artefact (D54): "the slope is representativeness and the intercept is not" (0829_1230 P33). |
| MODIS L2eqa SST quantised at 0.005 °C; histogram aliasing | 0829_1230-P4 | assistant | no (only in out-of-build §6.8) | no | i | 100 | 100 | c c c | 0829_1230-P4, 0829_1230-P14, 0829_1230-P30–P31 | Found unprompted while histogramming (D48): "It was aliasing: MODIS L2eqa SST is quantized at exactly 0.005 °C" (0829_1230 P4). |
| Buoy-difference core is Gaussian; buoy-aware clip lowers σ_buoy | 0829_1230-P1 | Peter (asked to clip buoy) | no | no | i | 40 | 90 | c - - | 0829_1230-P1 | Peter asked for a buoy 3σ clip; assistant reframed it to the differences (D47): "σ_buoy is 0.243 **only because the clip never looked at the buoy**" (0829_1230 P1). |
| MODIS cold bias grows with 3×3 NaN count | 0829_1230-P3 | assistant | no | no | i | 100 | 100 | c - - | 0829_1230-P3 | Unrequested finding from Peter's scatter request: "The **MODIS bias** walks from −0.015 to −0.166 °C across the bins while the AMSR-E bias sits at zero throughout" (0829_1230 P3). |
| Natural field emptier: ~16 % of AMSR-E matchups lost | 0909_0249-P1 | assistant (found); Peter (told it not to investigate) | NA (count not checked) | no | p | 0 | 100 | c - - | 0909_0249-P1–P2, 0909_0249-P16 | Measured during the rebuild test; Peter: "It may be OK… Don't investigate" (0909_0249 P2). Its later diagnosis (D57) is outside these batches. |

## What I could not read or judge (under 150 words)

I read every entry of the six files. Many responses in batches 09 and 10 appear twice, as an annotated copy and a raw copy. Neither the manuscript passages drafted later nor their wording are in these batches, so drafting and revision are mostly NA. My least certain rows:

- **Whole-orbit bootstrap.** P27 implies it was raised before these batches.
- **Western-boundary fronts** and **σ against latitude**. Each link to the current text is inferred.
- **Buoy instrument error.** The current figures, 0.16 °C for drifting buoys and the SD-based spread, come from later sessions, so the assistant's share of the interpretation is a judgement.
- **Natural-neighbour row.** The 1.1 % figure and the nearest-sample column were computed later.
- **Last row.** I did not check whether the manuscript reports the matchup counts that bear on the coverage loss.
