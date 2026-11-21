# `modis_subcell_screening`

## Functions this issue uses

- `ISSUE_ANALYSES/Matlab/extract_modis_subcell_fields.m` — per-year extract from
  `PCC-matchups_natural/matchups_<yyyy>.parquet`; caches to
  `~/Dropbox/Data/MODIS_L2/three-way-analysis/modis_subcell/modis_subcell_<yyyy>.mat`
- `ISSUE_ANALYSES/Matlab/plot_modis_clearfrac_std.m` — pools the caches, derives the
  per-column pixel maximum and the clear fraction, draws the figures below

## The question (Task #39)

Can the L2eqa sub-cell fields `l2eqa_modis_num_3x3` (1 km pixels contributing to each
cell) and `l2eqa_modis_std_3x3` (their within-cell standard deviation) improve the
MODIS screen? First step: sd(MODIS − buoy) as a function of the 3×3 block's clear
fraction and of the central cell's within-cell std.

## Run 2026-09-27, `cornillon-laptop`, R2025b

```
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); for y=2002:2011, extract_modis_subcell_fields(y); end"
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); R=plot_modis_clearfrac_std();"
```

### Definitions used

- **`Nmax(col)`** — the largest `L2eqa_MODIS_num_SST` observed at across-track column
  `col` (0–231), over all nine cells of every matchup, all rows, all ten years.
- **Clear fraction** — `sum(num_3x3) / sum(Nmax)` over the nine cells, each at its own
  column (`l2eqa_col−1, col, col+1`).
- **Central std** — element 5 of `l2eqa_modis_std_3x3`, used only where the central cell
  holds ≥ 2 pixels. With one pixel the file stores 0, which is not a measured spread.
- **Sample** — the §6.2 cascade **without** stage 2 (the 3×3 all-valid screen) and
  **without** requiring AMSR-E SST: platform types 2 and 3; buoy, convolved MODIS and
  AMSR-E wind present; the diurnal-warming exclusion. MODIS is the cool-skin-corrected
  convolved value, the `M` of the analysis. No iterative clip.

### Results

**`Nmax` is a step function of scan position, in multiples of 11:** 22 at both swath
edges, 110 over roughly columns 95–135 (`nmax_by_column.png`). Adjacent columns
alternate between neighbouring steps (22/33, 99/110, …) wherever the native-pixel
boundaries straddle a cell edge. The empirical maximum is robust: in 2002 the 99.9th
percentile equalled the maximum in all twelve columns checked (every 20th). Why the unit is 11 rather than
the 10 native rows per L2eqa row of `MODIS_L2` D21 is **not established**.

**Sample:** 7,326,016 rows pass; 2,478,493 (34 %) have a central cell with fewer than 2
pixels and are excluded from the image, leaving **4,847,523**. In 2002, 28 % of kept
rows had **zero** pixels in the central cell yet a valid convolved MODIS value. No
matchup at column 0 or 231 survived the cascade. Clear-fraction percentiles
10/25/50/75/90: 0.09 / 0.21 / 0.43 / 0.75 / 0.98. Pooled sd(M − B) 0.405 °C, robust sd
(1.4826 MAD) 0.325 °C.

**`sd_modis_buoy_clearfrac_vs_std.png`** — 0.05 clear-fraction × 0.025 °C std bins;
bins with fewer than 100 matchups grey; std ≥ 0.575 °C collected in the top row; both
σ panels on a common 0.25–0.75 °C scale (22 unclipped and 16 robust bins exceed it and
saturate).

- **Central std is the stronger predictor.** In the fully clear column (fraction
  0.95–1), sd rises from 0.33 °C at std 0.05 °C to 0.45 at 0.20, 0.54 at 0.30 and
  ≈ 0.76 above 0.55; the robust sd from 0.27 to 0.43, 0.55 and 0.77.
- **Clear fraction matters only when it is low.** At std 0.10–0.125 °C, sd falls from
  0.47 °C at fraction < 0.05 to ≈ 0.37 by 0.2 and ≈ 0.34–0.35 above 0.5; the robust sd
  flattens at 0.28–0.29 from about 0.15.
- **The std dependence is steepest where the block is fully clear.** There, high
  sub-cell spread cannot be mostly cloud edge, so it is probably real SST structure
  (fronts, eddies) that a point buoy and a footprint average see differently. A
  MODIS−buoy difference cannot tell the two apart; a three-way solution on the same grid
  would, by showing whether the rise goes to `σ_MODIS` or `σ_buoy`. **Not yet done.**

### Central-cell clear fraction (2026-09-27, `'Fraction','centre'`)

`sd_modis_buoy_clearfrac_vs_std_centre.png` — the same image with the clear fraction
taken from the central cell alone, `num_3x3(5) / Nmax(l2eqa_col)`. Same rows (4,847,523).
Clear-fraction percentiles 10/25/50/75/90: 0.05 / 0.14 / 0.46 / 0.95 / 1.00.

- **In the fully clear row the two versions agree.** At fraction 0.95–1, sd is 0.34, 0.40,
  0.46, 0.49, 0.53 and 0.62 °C at std 0.10, 0.15, 0.20, 0.25, 0.30 and 0.35 °C, against
  0.35, 0.40, 0.45, 0.50, 0.54 and 0.63 for the block.
- **The low-fraction wing is weaker for the central cell.** At std 0.30–0.325 °C, the
  block version runs 0.59 °C at fraction < 0.05, falling to 0.43 by 0.15; the central-cell
  version runs 0.47 °C and falls only to 0.44–0.46. The excess at low coverage is carried by
  the **neighbourhood**, not by the central cell's own coverage.
- **Quantisation.** A central-cell fraction is k / Nmax with Nmax 22–110, and std needs
  k ≥ 2, so the lowest fraction bins are reachable only near nadir. The count panel's
  comb in the lowest std row is that lattice.

### Sign test and the stage-2-restricted sample (2026-09-27)

`bias_modis_buoy_clearfrac_vs_std.png` (`'Stat','bias'`): mean(M − B) and the quantile
asymmetry `(p50−p10) − (p90−p50)` on the block-fraction × central-std grid, same 4,847,523
rows. `*_allvalid.png` (`'AllValid',true`): the same maps restricted to matchups whose nine
cells all hold ≥ 1 pixel — exactly the manuscript's stage 2, since a cell's SST is NaN if
and only if its count is 0 or missing (2002: 0 exceptions in 14,458,770 cells). That
sample has **2,963,105** rows, against the manuscript's pre-clip 2,959,813 (AMSR-E is not
required here; the central cell needs ≥ 2 pixels).

- **The mean carries the cloud signature.** It is cold where coverage is low and colder
  still where the central std is high as well: at std 0.10–0.125 °C, −0.16 °C at block
  fraction < 0.05, ≈ 0 by 0.5, +0.09 at 0.95–1; at std 0.30–0.325 °C, −0.30, ≈ −0.14 by
  0.5, +0.13 at 0.95–1. The zero contour runs diagonally, from about (0.5, 0.1 °C) to
  (0.85, 0.5 °C). At low coverage, high within-cell std is therefore mostly cloud.
- **The fully clear row is warm by 0.09–0.17 °C at every std**, a step up from 0.02–0.08
  in the row below it. Not explained.
- **The quantile asymmetry is a weak test.** It is within ±0.1 °C wherever bins are well
  populated, positive (cold tail longer) by 0.05–0.18 °C only at fraction < 0.1, and noise
  above std 0.35 °C.
- **Stage 2 leaves most of the structure in place.** Within the manuscript's own sample
  the block fraction still spans 0.10 (1st percentile) to 1, with 10th percentile 0.26 and
  median 0.66. At std 0.10–0.125 °C, sd falls from 0.46 °C at fraction 0.05–0.10 to
  0.33–0.35 above 0.5 (robust sd 0.30 → 0.27–0.28), and the mean from −0.13 to ≈ 0,
  then +0.09 at 0.95–1. At std 0.30–0.325 °C the mean is −0.35 below fraction 0.05 and −0.26 to −0.28
  from 0.05 to 0.15. **So the block fraction carries information that stage 2 does not remove.**

### Three-way on the grid, and day versus night (2026-09-27)

`threeway_clearfrac_vs_std*.png` (`'Stat','threeway','FEdges',0:0.1:1,'SEdges',0:0.05:0.6,
'MinN',500`): three-way σ per bin, iterative 3σ clip on A−M **within each bin**, rows with
AMSR-E present. Full sample 4,798,628 triples; stage-2 sample 2,929,545. **No bin has a
negative variance** in either (one in the day subset). Pooled over the stage-2 sample the
clipped triplet is 0.370 / 0.269 / 0.243 °C, reproducing the natural-neighbour headline of
Task #38 (0.3697 / 0.2699 / 0.2428).

- **The decomposition separates cleanly.**
  - **Low coverage: the std-driven rise goes to `σ_MODIS`.** Coverage 0–0.1: `σ_MODIS`
    0.28 → 0.38 → 0.44 °C at std 0.05, 0.30, 0.40; `σ_buoy` flat at 0.24–0.28 up to std 0.45.
  - **Full coverage: it goes to `σ_buoy`.** Coverage 0.9–1: `σ_buoy` 0.22 → 0.30 → 0.45 →
    0.61 → 0.82 °C at std 0.05, 0.15, 0.30, 0.40, ≥ 0.55; `σ_MODIS` stays 0.23–0.28 up to
    std 0.35 and does not rise.
  - Cloud contamination at low coverage, geophysical point-versus-area mismatch at high
    coverage — the reading of P9, now measured rather than inferred.
- **The clear-sky `σ_MODIS`.** With coverage ≥ 0.4 and std 0.05–0.10 °C, `σ_MODIS` is
  0.20–0.23 °C (full and stage-2 samples alike), against 0.269 pooled over the stage-2
  sample and the ≈ 0.29 floor of Figure 8. No bootstrap interval yet; the corner is not
  yet fixed in advance.
- **`σ_MODIS` rises with std at every coverage below about 0.9**: at coverage 0.5–0.6,
  0.22 → 0.28 → 0.32 → 0.37 °C at std 0.05, 0.20, 0.30, 0.40.
- **`σ_AMSR-E` is high in the lowest std bins** (0.42–0.52 °C at std < 0.10, against
  mostly 0.33–0.36 at 0.10–0.30) and rises with coverage there. Not explained; a regional
  (cold-water) mix is one candidate. **Not checked.**

**Day versus night** (`'Subset'`, day = 06–18 local; day is a high-wind subsample):
1,978,735 day and 2,868,788 night rows in the sd/bias maps.

- **The cold bias at low coverage is stronger at night**, as expected if it is cloud the
  night mask (no visible channels) misses. At coverage < 0.05: mean(M−B) −0.18 night /
  −0.15 day at std 0.10 °C; −0.27 / −0.19 at 0.20; −0.34 / −0.22 at 0.30.
- **Three-way `σ_MODIS` at low coverage rises faster with std at night**: coverage 0–0.1,
  0.29 → 0.41 °C (std 0.05 → 0.30) at night against 0.28 → 0.33 by day.
- Pooled: day 0.423 / 0.274 / 0.251, night 0.348 / 0.283 / 0.240 °C (A / M / B), so the
  day–night difference in `σ_AMSR-E` survives here too.

### What `num` and `std` are computed from (read from the code, 2026-09-28)

`MODIS_L2/Functions/build_and_fix_orbits_Functions/regrid_MODIS_orbits.m`, lines ~444–456:
each L2eqa cell averages `new_sst(pixStart:pixEnd, iScanLine:iScanLine+10)`, i.e.

- **11 scan lines**, not 10. That is consistent with `Nmax` coming in multiples of 11
  (22 … 110) — the question left open above. Whether successive cells overlap by one scan
  line (`native_row = 10·l2eqa_row − 4` suggests a step of 10) has **not** been checked.
- **`new_sst` is the natural-neighbour-interpolated field** (`griddata(…, 'natural')`,
  lines 253 / 336 / 408), i.e. `regridded_sst`, not the raw `SST_In`. So
  `l2eqa_modis_std_3x3` is the spread of *interpolated* values, which is smoother than the
  spread of the raw pixels would be.
