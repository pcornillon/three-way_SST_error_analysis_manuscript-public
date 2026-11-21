# `cloud_fraction_1km`

**Is the invalid fraction of 1 km MODIS pixels around a matchup a better measure of nearby
cloud than the count of invalid 10 km cells in the 3×3?** Task #61, opened 2026-11-04
(session `466d9cfa`, P14; `LOG.md` P681). Peter: "the probability of a cloud contaminated
pixel being mis-classified as clear increases as the fraction of cloud cover in a region
increases."

## Functions this issue uses

- `cloud_fraction_3x3.m` — rebuilds the cloudbin rows (cascade without stage 2) for a
  generation, with `f1km` = 1 − (valid 1 km pixels in the nine 3×3 cells, from
  `l2eqa_modis_num_3x3`) / (1 km pixels in those cells); solves the three-way σ in `f1km`
  bins, clip within each bin. Saves `cloud_fraction_3x3.mat` to the generation's
  Dropbox cache folder.
- uses `get_MODIS_elements_for_L2eqa_grid.m` from `MODIS_L2/Functions/build_and_fix_orbits_Functions/`
  (path added at the call, not copied).
- `cloud_fraction_cuts.m` — cuts on `f1km` on the headline cascade; observed sd by `f1km` (P683).
- `cloud_measure_compare.m` — observed sd and three-way σ by `f1km`, centre-cell `fc` and
  `fminvalid` (P685).
- `footprint_cloud_fraction.m` — footprint-weighted `ffp` and `fnanfp` from the orbit files (P686).
- `footprint_cloud_compare.m` — sd and three-way σ by `ffp`, `fnanfp` and the NaN count;
  cuts; equal-N screens overall and within zones.
- `iterative_clip.m`, `three_way_sigma.m` — shared helpers.

## Run 2026-11-04, generation `pcmask`

```
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); addpath('~/Git_Repos/MODIS_L2/Functions/build_and_fix_orbits_Functions'); R = cloud_fraction_3x3();"
```

Log: `run_2026-11-04_cloud_fraction_3x3.txt`. 6,122,354 cloudbin rows, all ten years.

**Denominator.** In `regrid_MODIS_orbits.m` an L2eqa cell is a fixed block of the
bow-tie-regridded 1 km array, 11 scan lines × the along-scan pixels of its column, so the
block size depends only on the column. The value computed from one orbit (2005-03-01,
orbit 015025) was exceeded by stored counts in some columns, so the block size used is the
largest count stored in each column: it equals 11 × an integer width in 162 of the 163
columns with data (33 at the swath edge to 110 at nadir). The 3×3 is flattened row-major.
"Invalid" is everything not counted as a good retrieval: cloud, and also glint, land and
quality rejection.

**Results.**

- The 0-NaN bin (all nine cells valid) spans the whole range of `f1km`: 10th/50th/90th
  percentiles 0 / 0.35 / 0.76.
- In the 0-NaN rows σ_MODIS rises with `f1km`, from ≈ 0.245 °C (f < 0.1) to 0.277
  (0.7–0.8), 0.286 (0.8–0.9) and 0.339 °C (f > 0.9, N 33,827).
- At fixed `f1km` the NaN count adds little: for f 0.8–0.9, σ_MODIS is 0.286, 0.281,
  0.281, 0.282, 0.287, 0.304, 0.305 °C for counts 0–6.
- σ_AMSR-E and σ_buoy *fall* with `f1km` in the 0-NaN rows (0.360 → 0.300, 0.247 → 0.204)
  — not a cloud effect on those sensors, so the f bins also sort by geography/regime.
- 0-NaN rows, f ≤ 0.01 vs f > 0.2, σ_MODIS: 70°S–40°S 0.132 vs 0.218; 40°S–20°S 0.192 vs
  0.214; 20°S–20°N 0.288 vs 0.288; 20°N–40°N 0.272 vs 0.281; 40°N–80°N 0.245 vs 0.274;
  DJF 0.221 vs 0.253; MAM 0.257 vs 0.268; JJA 0.269 vs 0.286; SON 0.238 vs 0.268.

Not yet done: the footprint-weighted fraction (AMSR-E kernel instead of the 3×3);
sd(M − B) by `f1km`, which needs no partition.

## Cuts on f1km, and observed sd (P683, run 2026-11-04)

`cloud_fraction_cuts.m` (`run_2026-11-04_cloud_fraction_cuts.txt`; it also reran
`cloud_fraction_3x3.m` to cache the rows). The `with3x3`, `Inf` row reproduces the headline:
N 2,484,326, σ 0.321 / 0.269 / 0.232 °C.

```
screen     f1km max      N      σ_AMSR-E  σ_MODIS  σ_buoy   % tropics (20S-20N)
with 3x3   none       2,484,326  0.321    0.269    0.232    40.3
with 3x3   0.9        2,451,100  0.321    0.267    0.232    40.1
with 3x3   0.7        2,117,700  0.324    0.263    0.236    38.3
with 3x3   0.5        1,624,500  0.332    0.258    0.242    35.5
f1km only  0.7        2,575,600  0.326    0.263    0.237    36.9
f1km only  0.5        1,733,100  0.332    0.258    0.242    35.0
```

(N rounded to the 5 significant figures MATLAB printed.)

Observed sd(M − B), all-valid rows, by f1km: 0.354 (f < 0.05), 0.350 (0.1–0.2), 0.342
(0.4–0.5), 0.339 (0.6–0.7), 0.352 (0.8–0.9), 0.403 (> 0.9). Flat or falling until f > 0.8,
in every latitude zone. sd(A − B) falls with f1km, 0.436 → 0.363, which is what moves the
three-way σ_MODIS up in the earlier table: **below f ≈ 0.8 the σ_MODIS rise with f1km is the
partition, not the MODIS − buoy differences.**

By NaN count (`run_2026-11-04_sd_by_nancount.txt`), sd(M − B) rises monotonically, 0.355,
0.360, 0.371, 0.384, 0.395, 0.408, 0.418, 0.439, 0.458 for counts 0–8; Figure 6's σ_MODIS rise
is visible in the observed differences.

## Day and night separately (P684, run 2026-11-04)

`run_2026-11-04_sd_by_f1km_daynight.txt` (inline `-batch` command over the cached rows,
all-valid rows, clip within bin). Night, f1km < 0.05 → 0.5–0.6 → 0.8–0.9 → > 0.9:
sd(A − M) 0.422, 0.395, 0.414, 0.479; sd(A − B) 0.427, 0.364, 0.353, 0.372; sd(M − B) 0.355,
0.336, 0.351, 0.424. Day is the same shape. Not diurnal warming. All three pairwise sd,
including A − M, which has no buoy in it, are larger in the clearest scenes than at mid f1km.

Peter's reading (P684): if σ_buoy is constant, sd(M − B) and sd(A − B) track σ_MODIS and
σ_AMSR-E directly. With σ_buoy fixed at 0.23 °C, night: σ_MODIS ≈ 0.270, 0.245, 0.265, 0.356;
σ_AMSR-E ≈ 0.360, 0.282, 0.268, 0.292 (computed by hand from the sd above). σ_A² + σ_M² then
exceeds sd(A − M)² by 0.024 °C² in the clearest bin and falls short of it by 0.016 °C² at
0.5–0.6, i.e. the AMSR-E/MODIS error covariance would have to change sign across the bins.

## Centre cell alone, and the least-filled cell (P685, run 2026-11-04)

`cloud_measure_compare.m` (`run_2026-11-04_cloud_measure_compare.txt`), all-valid rows.

**Footprint kernel weight** (`footprint_on_10x10_km_grid.mat`, 13 × 9 cells of 10 km, the
kernel of the convolution): centre cell 0.028, 3×3 0.228, 5×5 0.516, 7×7 0.771; 24 cells
hold half the weight and 64 hold 90 %.

**sd(M − B) by the centre cell's invalid fraction `fc`** (all rows): 0.354 (fc < 0.01),
0.350 (0.1–0.2), 0.344 (0.4–0.5), 0.345 (0.7–0.8), 0.351 (0.9–1, N 204,270). Flat: a centre
cell ≥ 90 % invalid gives no more MODIS − buoy scatter than a clear one. Night the same.

**By `fminvalid`** (valid fraction of the least-filled of the nine cells): sd(M − B) 0.350
(< 0.05), 0.341 (0.1–0.2), 0.363 (0.7–0.8), 0.348 (0.99–1). No signal.

Within the all-valid rows no 1 km measure on the 3×3 or the centre cell predicts the
MODIS − buoy scatter below f1km ≈ 0.8. The 3×3 covers 23 % of the kernel weight and the
centre cell 3 %.

## Footprint-weighted fraction (P686)

`footprint_cloud_fraction.m`: for each cloudbin matchup in a visited orbit,
`ffp` = kernel-weighted invalid 1 km fraction over the AMSR-E footprint (13 × 9 L2eqa cells),
and `fnanfp` = kernel-weighted share of cells with no valid pixel. `L2eqa_MODIS_num_SST` read
from `/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/YYYY/MM/<orbit_name>`; the stored 3×3 counts
equal the file's on all 5 matchups checked. Kernel orientation as `convolve_points_explicit`
(`MODIS_L2`), centred on the L2eqa cell instead of an AMSR-E sample.

**Timing test** (`run_2026-11-04_footprint_timing.txt`, 20 orbits, 2,747 matchups): recomputing
convolved MODIS SST the same way reproduces the stored `l2eqa_conv_modis_sst` to a median
0.016 °C (90 % within 0.055 °C, correlation 1.0000; the residual is the half-cell centring).
Serial 4.8 s per orbit; with 4 workers 1.7 s per orbit wall (80 orbits). 46,006 orbits hold
cloudbin matchups.

**Run:** 2026-11-03 23:22 EST, 8 workers, 9 h budget, random orbit order (seed 1);
`run_2026-11-04_footprint_9h.txt`; results in the Dropbox cache folder,
`footprint_cloud_fraction.mat`, rewritten every 80 orbits. Finished 08:24 EST: 29,440 of the
46,006 orbits (64 %), 3,928,435 matchups, 1.09 s per orbit wall; `ffp` NaN in 1,598 rows and
`fnanfp` in 2,984 (footprint off the swath), dropped below.

**Analysis** (`footprint_cloud_compare.m`, `run_2026-11-04_footprint_compare.txt`; clip within
each bin except where pooled is said):

- **`ffp` behaves like `f1km`.** In the all-valid rows (1.60 M) sd(M − B) falls from 0.359 °C
  (`ffp` < 0.1) to 0.337 (0.5–0.7), then rises to 0.373 (0.8–0.9, 87 k) and 0.483 (> 0.9, 14 k).
  sd(A − B) falls with `ffp` from 0.450 to 0.365. Cuts on `ffp` under the 3×3 screen leave
  sd(M − B) at 0.351–0.356 and move σ_MODIS down only by moving σ_buoy up (0.268 / 0.232 →
  0.249 / 0.255 at `ffp` ≤ 0.3).
- **`fnanfp` grades the all-valid rows.** sd(M − B): 0.358 (`fnanfp` = 0, 241 k), 0.337
  (0–0.05, 574 k), 0.342, 0.363 (0.1–0.2), 0.383 (0.2–0.3), 0.391, 0.394 (0.4–0.5). Over all
  rows it runs 0.336 → 0.540, a wider range than the NaN count's 0.354 → 0.460.
- **Equal-N test.** Keeping as many rows as the 3×3 screen (1.62 M) but ranked by `fnanfp`
  lowers all three pairwise sd: sd(A − M) 0.418 → 0.408, sd(A − B) 0.395 → 0.387, sd(M − B)
  0.354 → 0.347; σ 0.320 / 0.268 / 0.232 → 0.313 / 0.262 / 0.227. Ranked by `ffp`, sd(M − B)
  0.352 but sd(A − B) rises (0.402). The tropical share rises 40.4 % → 43.4 % under `fnanfp`.
- **Within zones** (equal N per zone): sd(M − B) 0.332 → 0.320 (|lat| < 20), 0.359 → 0.355
  (20–40), 0.391 → 0.390 (≥ 40); day 0.354 → 0.346, night 0.353 → 0.346. The gain survives
  the regional mix and is largest in the tropics.
- **3×3 screen + `fnanfp` ≤ 0.1** (pooled clip): N 1.10 M, sd(M − B) 0.345, σ 0.314 / 0.259 / 0.227.
- **`ffp` tercile within each NaN count:** the top tercile has sd(M − B) 0.02–0.06 above the
  other two; the lower two are alike.

Reading: the share of footprint cells with no valid pixel is a modestly better screen than the
3×3 count (about 0.007 °C in sd(M − B) at equal N); the 1 km fraction is not.

**Outcome (D84, P687):** the 3×3 screen is kept; the footprint result is one paragraph at the end
of §6.4; the remaining orbits are not run.

## Cohesion (Task #62, P687)

Peter: test the reading that extensive cloud matters more than scattered cloud through the
cohesion of the 1 km pattern. `footprint_cloud_fraction('Cohesion', true, …)` reads
`regridded_sst` (1354 × 40271, the bow-tie-regridded 1 km field from which
`L2eqa_MODIS_num_SST` is built; full read 2.15 s) and, over the 1 km pixels of the footprint
cells, each weighted by its cell's kernel weight, computes `f1fp`, `cohP` (share of
along-scan and along-track neighbour pairs of the same type), `kappa` = (`cohP` − (1 − 2f(1 − f))) /
(2f(1 − f)) and `numchk` (cells whose recomputed count equals the stored one). The first test
found the share unmounted (VPN down); rerun after reconnecting.

`cohP` is the C of Cayula and Cornillon (1992, Eqs 19–23, first neighbours to the right and below
only), with each pair weighted by the footprint weight; `Ccld` and `Cclr` are their C1 and C2
with cloud and clear as the two populations (added P688).

**Column boundaries.** The across-scan pixel range of each L2eqa column, recomputed with
`get_MODIS_elements_for_L2eqa_grid` from the orbit's own equator scan, differs by one pixel at
96 of 232 column boundaries from the ranges the regrid used (orbit 016365: 95.4 % of cells
matched the stored count; mismatched cells off by about 6 pixels, i.e. one 11-pixel scan
column). `regrid_MODIS_orbits.m` holds the ranges in globals, so they presumably come from a
different scan or orbit (not checked). `fit_boundaries` now shifts each boundary by −1, 0 or +1
per orbit to match the stored counts; after it every footprint cell of all 2,747 test matchups
matches (P689).

**Timing test** (`run_2026-11-04_cohesion_timing.txt`, the same 20 orbits and 2,747 matchups as
the footprint timing; 2,700 with finite cohesion): 6.5 s per orbit serial. The 1 km fraction
recomputed from `regridded_sst` matches `ffp` to a median 0.007 (`ffp` divides by the column's
largest count, `f1fp` by its actual pixel count). Percentiles 10/50/90: unweighted `Cu` 0.916 /
0.951 / 0.980, `C1u` (cloud) 0.910 / 0.964 / 0.988, `C2u` (clear) 0.721 / 0.876 / 0.966;
weighted `cohP` 0.912 / 0.950 / 0.984. corr(`Cu`, `cohP`) 0.937. Peter (P689): use the
unweighted coefficients. **Dropped** before the full run (Peter, P692).
