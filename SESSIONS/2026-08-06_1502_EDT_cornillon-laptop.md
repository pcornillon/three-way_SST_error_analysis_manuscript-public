# Session 2026-08-06 15:02 EDT — cornillon-laptop
<!-- session: ea6b7287-572c-4ba0-a504-6ded4f08e3cb -->

Lane: `ISSUE_ANALYSES/geo_temporal_sigma_analysis/`, `ISSUE_ANALYSES/Python/`.

## P1 · 2026-08-06 15:02 EDT · Histograms of the 24 region×season σ triples

Read `ISSUE_ANALYSES/geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md` and
plotted three simple histograms — σ_AMSR-E, σ_MODIS, σ_buoy — from the 24-row
region × season table in §2. Shape only; no numbers changed anywhere.

## P2 · 2026-08-06 15:12 EDT · N-weighted version of the same three histograms

Extended `plot_region_season_sigma_histograms.py` to emit both figures from one run:
the unweighted one and `sigma_region_season_histograms_weighted.png`, weighted by each
stratum's matchup count, with a weighted median in each panel title. Added a guard that
the 24 stratum N sum to 2,892,670 — it passes, so the strata do tile the filtered set.
Weighting collapses the σ_MODIS and σ_buoy bimodality onto the tropical mode
(σ_M 0.287, σ_B 0.190) and leaves σ_AMSR-E right-skewed with a mode at 0.30.

## P3 · 2026-08-06 15:31 EDT · Region × season σ as filled orbit-position maps

Wrote `ISSUE_ANALYSES/Matlab/plot_region_season_sigma_maps.m`: three figures (AMSR-E,
MODIS, buoy) × four season panels, each of the six regions filled as a solid block
coloured by its three-way σ, on the orbit-position grid of `sigma_regions_map.png`.
Reads the cached `region_season_three_way.mat` (T and R together), rebuilding either if
absent. Colour scale shared across a figure's four panels; per-instrument by default,
`'CommonScale',true` for one scale across all three, `'CLim'` to override.

Equator-at-nadir lines are interpolated from `R(1).grid.nadirLat` zero crossings, not
assumed: **row 15.01** (ascending / day) and **row 46.19** (descending / night).

`checkcode` clean. Ran it headless under MATLAB R2025b (R2023a's licence has expired) —
it wrote the three PNGs into the issue folder. σ ranges / colour scales as printed:
AMSR-E 0.295–0.628 → [0.29 0.63], MODIS 0.147–0.313 → [0.14 0.32], buoy 0.178–0.323 →
[0.17 0.33]. Issue `README.md` updated with both new scripts.

## P4 · 2026-08-06 15:52 EDT · σ_A vs σ_M scatter; maps rebuilt as 2×2 quads in one figure

Two things.

**Revised `plot_region_season_sigma_maps.m`.** Seasons now 2×2 per instrument, and all
three quads fit comfortably in one figure — `sigma_region_season_maps_all.png`, twelve
panels, one colorbar per quad beneath it, latitude labels once on the far left. New
options `'Combined'` (default true; false restores the three per-instrument files) and
`'Tile'` ('quad' default, 'row' for the old 1×4). Inner tile spacing is 'compact' not
'tight': at 'tight' the season blocks merged and the x-tick labels collided across the
seam.

**New `plot_region_season_sigma_scatter.m`** — the 24 (σ_AMSR-E, σ_MODIS) pairs, colour
by region, marker by season, least-squares line. Measured: **Pearson r = −0.849
(p = 1.6 × 10⁻⁷), Spearman ρ = −0.838, slope −0.51**. That quantifies observation 1 of
`RESULTS_region_season_sigma.md`, but the function header records the caveat: σ_A² and
σ_M² differ only in the sign of V_AB − V_MB, so the estimator generates anti-correlation
on its own and the number is not by itself evidence of a physical trade-off.

Both `checkcode` clean; both run under MATLAB R2025b. Issue `README.md` updated.

## P5 · 2026-08-06 16:20 EDT · Fixed 0.2–0.7 scale, region-mean lines, appendix notes

**Maps.** `'CLim'` now defaults to `[0.2 0.7]` — one scale for all twelve panels, one
colorbar spanning the figure instead of three per-quad bars. Two things had to be fixed
to get there: a colorbar taken from a panel belongs to that panel's *nested* layout and
sat under one quad only, so the shared bar hangs on its own invisible full-width axes
with `tlo.OuterPosition` shrunk to make room. The function now prints, per instrument,
how many strata saturate.

**Measured cost of 0.2–0.7:** 16 of the 72 values fall below 0.2 — σ_MODIS in R1 SON,
R5 DJF/MAM/SON, R6 all four; σ_buoy in all four R2 and all four R4 strata. Nothing
exceeds 0.7 (max is 0.628), so 0.63–0.70 of the bar is unused. `'CLim',[0.14 0.65]`
would be common *and* lossless. Flagged to Peter as ASK 1.

**Scatter.** Six horizontal lines at each region's annual-mean σ_MODIS, in the region
colour, labelled: R1 0.205, R2 0.293, R3 0.262, R4 0.289, R5 0.194, R6 0.176 °C. New
options `'RegionMeans'` and `'Annual'` ('mean' default | 'weighted' | 'none'); the two
means differ by ≤ 0.007 °C. Recorded in the header that neither is the σ that pooling
the region's whole year would give — σ does not average.

**`NOTES_for_appendix.md`** written in the issue folder for the concurrent appendix
session: Peter's four interpretations, each checked against the table. The AMSR-E
seasonal claim holds in all four high-latitude regions; the MODIS one holds in R3 and
R6, is within noise in R1 (0.006 °C) and is **reversed in R5**. R6's σ_AMSR-E spread is
0.202 °C, largest of any region (next R3 at 0.111). Also raised: the described
reference-SST term is SST × T₁₁, where NLSST normally multiplies by (T₁₁ − T₁₂).

Both scripts `checkcode` clean, both run under R2025b. STATUS.md deliberately NOT
touched — a concurrent session owns the manuscript lane and STATUS.md is the one file
rewritten wholesale.

## P6 · 2026-08-06 16:45 EDT · CLim default 0.1–0.7; mechanism corrected; STATUS lanes split

**ASK 1.** `'CLim'` was already a name/value option; only the default changed, 0.2–0.7 →
**[0.1 0.7]**. Verified: the saturation counter now reports zero for all three
instruments (min over all 72 values is 0.1468).

**ASK 2 — Peter corrected the mechanism.** The MR2019 SST values are the 2019R values
(the "1 km" MR2019 fields being regridded averages of several 2019R values), and the σ
here are built from **10 × 10 km averages**, which suppresses uncorrelated detector
noise. So the reference-SST term is not amplifying instrument noise. What it plausibly
amplifies is **atmospheric corruption of the brightness-temperature difference**, which
is spatially coherent over scales large compared with 10 km and survives the averaging.
Consequence: the same atmosphere corrupts the AMSR-E retrieval, so the two satellite
errors may be correlated. `NOTES_for_appendix.md` rewritten accordingly.

**Two results derived while writing that up, both verified numerically:**

1. **σ_A² + σ_M² = Var(A−M) exactly** — the buoy terms cancel when the two three-way
   solutions are added. Checked on the 24 strata: max discrepancy 8.6 × 10⁻¹⁶ °C².
   Measured consequences: σ_A² spread 0.307 against V_AM spread 0.248, with
   corr(σ_A², V_AM) = +0.965, so σ_M² absorbs the residual and corr(σ_A², σ_M²) =
   −0.791. **Most of the r = −0.849 on the scatter is this identity, not a finding.**
2. **Correlated satellite error moves both σ the same way.** With cov(A,M) = c > 0 the
   solution returns σ_A² − c, σ_M² − c and σ_B² + c. So the atmospheric mechanism, if
   real, works *against* the observed anti-correlation rather than producing it — and it
   is D13's reason for the lower/upper bound language.

**ASK 3 — STATUS.md lanes split, approved.** Done as targeted edits, not a rewrite, to
avoid clobbering the concurrent session: `## Active thread — shared state`,
`## Active thread — prose`, `## Active thread — analysis`. Lane names taken from D12,
which had already anticipated the split; the `### A note on lanes` section at the foot
was updated to record that it went live. The prose section points the appendix session
at `NOTES_for_appendix.md`.

## P6b · 2026-08-06 17:05 EDT · Per-region N/bias/σ annotations; iso-sd(A−M) scatter variant

**Annotations.** Every region of every panel now carries N, a bias and its σ, black or
white by the relative luminance of that region's fill colour under the current colormap
and clim. Bottom-right of the region, except R4, which sits just above the ascending
Equator line at row 15.01, as Peter asked. New options `'Annotate'` (default true) and
`'AnnotFontSize'` ([] auto-sizes: 6 combined, 8 single).

Three-way analysis gives no absolute bias, so b is quoted against the buoy for the
satellites and against the satellite mean for the buoy — AMSR-E mean(A−B), MODIS
mean(M−B), buoy mean(B − (A+M)/2). Recorded in the function header.

Layout fixes the annotations forced: combined figure height 700 → 900 (the blocks are
~3.8 along-track rows tall and needed the room), R3's block lifted 2.2 rows off its
bottom edge because R4's block sits just above the Equator immediately below it, and a
0.4-row inset elsewhere so R5/R6's σ line is no longer clipped by the axis and R2's N
line clears the descending Equator line.

**`'IsoVAM'`** (default false) added to the scatter — arcs of constant sd(A−M), written
to `sigma_scatter_sigA_vs_sigM_isoVAM.png`. It exists to make the identity visible:
σ_A² + σ_M² = Var(A−M), so every stratum lies on the circle of radius sd(A−M) through
it. Also pinned the scatter's axis limits to the data, since the arcs and the fit line
both extend past the points and on auto limits dragged the view to the origin.

## P7 · 2026-08-06 17:35 EDT · One-row annotation for R1–R4; the de-constrained scatter

**Annotations.** R1–R4 now carry `N  μ  σ` on a single right-justified row; R5 and R6
keep the three-line stack, as asked. Relabelled b → μ throughout for consistency. With
one row the R3/R4 collision disappears, so R3's 2.2-row lift was reverted to the
standard 0.4 inset and the figure came back from 900 px to 780.

**Peter's question, answered.** Not "must be negatively correlated" unconditionally —
what is forced is σ_A² + σ_M² = Var(A−M). For a *fixed* Var(A−M) the two are perfectly
anti-correlated; across strata Var(A−M) also varies, so the sign is not guaranteed. It
comes out negative here because Var(A−M) varies less than σ_A² does (spreads 0.248 vs
0.307, corr(σ_A², V_AM) = +0.965), leaving σ_M² as the residual.

**His proposed fix — vertical distance from the 0.4 contour — does not work as posed.**
For sd(A−M) = 0.40 the reference σ_M = sqrt(0.16 − σ_A²) is imaginary once σ_A > 0.40,
which is **13 of the 24 strata** (max σ_A = 0.628). Any fixed reference contour also has
to be chosen arbitrarily.

**The equivalent that does work**, built as `'Decompose',true` →
`sigma_scatter_sdAMr_vs_shareA.png`: plot the two independent numbers the pair actually
carries — sd(A−M) = sqrt(σ_A²+σ_M²) on x, and the AMSR-E share σ_A²/(σ_A²+σ_M²) on y.
Nothing about those axes is forced. Measured: **r = +0.746 (p = 2.8 × 10⁻⁵)**; sd(A−M)
spans 0.410–0.645, share spans 0.496–0.948, and the six regions separate almost cleanly
on the share axis (R2 0.51, R4 0.56, R3 0.71, R1 0.80, R5 0.84, R6 0.89) with season
scattering each only slightly. `NOTES_for_appendix.md` updated: that ordering, not
r = −0.849, is the claim the appendix can defend.

All figures re-run; both scripts `checkcode` clean.

## P8 · 2026-08-06 17:55 EDT · The appendix scatter settled: de-constrained beside iso-V_AM

Peter's ruling on ASK 1: the de-constrained scatter is the figure, with the iso-sd(A−M)
one beside it, "since to really understand the de-constrained one you need the isoVAM
one". Built as one two-panel figure rather than two files to place —
`sigma_appendix_pair.png`, from the new `plot_sigma_appendix_pair.m`.

To avoid a second implementation of the colour/marker coding, the region-mean lines and
the statistics, `plot_region_season_sigma_scatter` gained `'Axes'` (draw into a caller's
tile; suppresses saving), `'Legend'` (off on panel b, where it would repeat) and
`'Compact'` (two-line title). The standalone PNGs still build unchanged.

Region annual-mean AMSR-E share of Var(A−M), printed by the run: R1 0.802, R2 0.510,
R3 0.710, R4 0.561, R5 0.836, R6 0.888.

`NOTES_for_appendix.md` and STATUS.md's prose lane both updated to name
`sigma_appendix_pair.png` as the settled figure and to say plainly: do not quote
r = −0.849 as a result; quote the share ordering. All three scripts `checkcode` clean.
