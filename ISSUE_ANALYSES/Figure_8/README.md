# Figure 8 (`cloud_proximity`) — why Arup's published values differ from ours

**Functions and scripts this issue uses**

- `ISSUE_ANALYSES/Python/fig8_clip_variants.py` — rebuilds Arup's Figure 8 population
  from the v2 per-year parquets with his code, checks it against
  `matchups_cloudbin.parquet`, and solves bins 0–8 under six clip variants.
- `ISSUE_ANALYSES/Matlab/plot_cloud_proximity.m` — new non-default option
  `'ClipMode','onepass'` reproducing Arup's method (defaults unchanged).
- `ISSUE_ANALYSES/Matlab/cloud_proximity_hypotheses.m` — the earlier 12-combination test
  (its "pooled" clip is iterative).
- `ISSUE_ANALYSES/Matlab/cloud_proximity_gaussianity.m` — MAD/SD, skewness and excess
  kurtosis of A−M, A−B, M−B in each bin 0–8 after the per-bin and the pooled clip
  (diagnostic, 2026-10-09).
- Arup's notebooks, as received and **not modified**: `3wayAnalysis_clean.ipynb` (cell 11)
  and `fig05_cloud_proximity.ipynb` (cell 5).

Run 2026-10-09 (EDT) on cornillon-laptop. Python 3.9.13 in a scratch venv (pandas 2.3.3,
pyarrow 21.0.0, numpy 2.0.2); MATLAB R2025b.

## Result

**The published Figure 8 is reproduced exactly.** A copy of `fig05_cloud_proximity.ipynb`,
pointed at the ten v2 per-year files, run with `jupyter nbconvert --execute`, gives
(`arup_fig05_rerun_v2.csv`):

| bin | N | σ_AMSR-E | σ_MODIS | σ_buoy |
|---|---|---|---|---|
| 0 | 2,930,879 | 0.4001 | 0.2866 | 0.2392 |
| 8 | 265,186 | 0.4229 | 0.3795 | 0.2790 |

against published 0.400 / 0.287 / 0.239 and 0.423 / 0.379 / 0.279. The notebook's stored
outputs show the same numbers.

`3wayAnalysis_clean.ipynb` was **not** executed: it reads every column of all 78 M rows
into memory. Its cell 11 is line-for-line the same computation as the cell that was run
(the differences are two print statements, a CSV write, and the figure path).

Two repoints were needed. `MATCHUP_DIR` points at Arup's volume; and its glob
`matchups_*.parquet` also picks up our four derived tables in
`~/Dropbox/Data/MODIS_L2/matchups_v2/` and then fails. The run used a scratch folder of
symlinks to the ten yearly files only. No intermediate files are needed.

## Where Arup's pipeline departs from ours

**Only in the clip.** Everything else is the same:

- **Population — identical.** Platform types 2, 3; drop NaN buoy, AMSR-E, convolved MODIS,
  wind; cool skin ΔT = −0.14 − 0.30·exp(−U/3.7); diurnal cut 10–16 h local with U < 6 m/s;
  no 3×3 screen. 7,220,584 rows. Row for row identical to `matchups_cloudbin.parquet`
  (same A, cool-skin M and NaN count; checked by `fig8_clip_variants.py`).
- **Bins — identical**, including bin 9 (533,758 rows on v2).
- **Estimator — identical** apart from population variance (ddof 0) against MATLAB's N−1,
  which makes no difference at four decimals.
- **The clip — different.** Arup applies **one pass** of |A−M − mean| < 3·sd, with mean
  and sd taken over **all 7.22 M rows, bins 0–9 pooled** (mean 0.0857, sd 0.5977, cut
  ±1.793 °C). He does not iterate. Our `perbin` clip iterates to convergence within each
  bin. Our `pooled` clip iterates over all bins (11 iterations, final cut ±1.491 °C).

Effect of each choice, v2, from `fig8_clip_variants.py` (`fig8_clip_variants_v2.csv`):

| clip variant | bin 0 N | bin 0 A / M / B | bin 8 A / M / B |
|---|---|---|---|
| one pass, pooled 0–9 (**Arup**) | 2,930,879 | 0.4001 / 0.2866 / 0.2392 | 0.4229 / 0.3795 / 0.2790 |
| one pass, pooled 0–8 | 2,929,224 | 0.3986 / 0.2856 / 0.2393 | 0.4210 / 0.3769 / 0.2795 |
| one pass, per bin | 2,923,945 | 0.3943 / 0.2825 / 0.2400 | 0.4327 / 0.3928 / 0.2769 |
| iterative, pooled 0–9 (MATLAB `pooled`) | 2,907,609 | 0.3823 / 0.2761 / 0.2418 | 0.4017 / 0.3538 / 0.2819 |
| iterative, pooled 0–8 | 2,905,005 | 0.3807 / 0.2750 / 0.2420 | 0.3992 / 0.3519 / 0.2823 |
| iterative, per bin (MATLAB `perbin`, D67) | 2,892,670 | 0.3737 / 0.2701 / 0.2429 | 0.4172 / 0.3730 / 0.2802 |

Including bin 9 in the pooled clip matters little: 0.0015 °C on σ_AMSR-E at bin 0. Most
of the gap is one pass against iterating: σ_AMSR-E at bin 0 is 0.400 with one pass and
0.382 iterated, on the same pooled population. The rest is pooled against per bin, which
gives 0.374.

## Which is right

The manuscript describes the iterative method, and Arup's code does not use it.

- §7.3 and the Figure 8 caption both say "the iterative 3σ clip".
- §7.3 says the headline σ "correspond to the NaN count = 0 bin". Only the iterative
  per-bin clip makes that true: 0.374 / 0.270 / 0.243 on 2,892,670 matchups, against the
  published 0.400 / 0.287 / 0.239.
- §6.4 rejects the single-pass trim in so many words: "A single-pass 3σ trim therefore
  leaves a residual heavy-tailed contribution to the variance."

On the paper's own stated method, the published values are wrong and D67's per-bin
iterative clip is right.

Pooled against per bin, both iterated, is a judgment call about the science. A pooled clip
applies one physical threshold to every bin. A per-bin clip adapts the threshold to each
bin's spread, and can remove cloud-edge tails that are part of the signal. The two give
σ_MODIS at bin 8 of 0.354 (pooled) and 0.373 (per bin). D67 chose per bin, which is what
makes bin 0 equal the headline.

## The `'onepass'` option (MATLAB)

`plot_cloud_proximity('Generation', G, 'ClipMode', 'onepass', 'OutDir', ...)`. It is not
part of the default `'both'`, and it writes `cloud_proximity_onepass.pdf`, so it never
overwrites the manuscript figure.

- **v2:** gives the same N and σ as Arup's notebook in every bin 0–8 at four decimals
  (`onepass_v2.csv`).
- **`_lonfix`, D66 period** (`onepass_lonfix.csv`, `cloud_proximity_onepass.pdf`): σ_MODIS
  0.285, 0.293, 0.302, 0.309, 0.320, 0.331, 0.341, 0.358, 0.376 for bins 0–8. σ_AMSR-E
  0.394 → 0.418. σ_buoy 0.239 → 0.278. Bin 0 N is 2,985,490 and bin 8 N is 276,065.
  For comparison, the D67 per-bin clip on the same data gives σ_MODIS 0.270 → 0.373
  (`lonfix_regeneration/README.md`).

## Gaussianity of each bin under the two clips — 2026-10-09 21:55 EDT

Diagnostic, not a manuscript figure. `_lonfix` cloudbin table, D66 period, 7,425,541 rows.
Every number below is from one run of

```
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); cloud_proximity_gaussianity();"
```

Figure: `cloud_proximity_gaussianity_lonfix.pdf` / `.png`. MAD/SD is
1.4826 × median|d − median(d)| / SD (the D47 test). Per-bin clip = iterative 3σ on A−M
within each bin (D67); pooled = once on bins 0–9 together.

**Benchmark, re-measured.** Gaussian errors with the bin-0 per-bin σ (0.3702 / 0.2696 /
0.2429 °C), N = 3,000,000, through the same A−M clip (keeps 0.9969): MAD/SD of A−M
1.0122, of A−B 1.0041, of M−B 1.0006. A−B and M−B are clipped only through their
correlation with A−M, so their benchmark sits nearer 1.

| clip | bin | N | A−M MAD/SD | skew | ex.kurt | A−B MAD/SD | skew | ex.kurt | M−B MAD/SD | skew | ex.kurt |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| per bin | 0 | 2,948,911 | 0.9534 | +0.120 | +0.123 | 0.8707 | +0.229 | +1.410 | 0.8678 | −0.070 | +1.956 |
| per bin | 1 | 814,594 | 0.9512 | +0.165 | +0.118 | 0.8791 | +0.177 | +1.301 | 0.8623 | −0.229 | +2.143 |
| per bin | 2 | 600,592 | 0.9562 | +0.176 | +0.103 | 0.8862 | +0.151 | +1.238 | 0.8533 | −0.324 | +2.273 |
| per bin | 3 | 531,534 | 0.9527 | +0.155 | +0.100 | 0.8870 | +0.172 | +1.087 | 0.8564 | −0.319 | +2.214 |
| per bin | 4 | 443,624 | 0.9595 | +0.176 | +0.092 | 0.8914 | +0.128 | +1.097 | 0.8560 | −0.391 | +2.281 |
| per bin | 5 | 395,574 | 0.9534 | +0.170 | +0.099 | 0.8958 | +0.140 | +1.163 | 0.8486 | −0.343 | +2.459 |
| per bin | 6 | 366,093 | 0.9545 | +0.182 | +0.115 | 0.8814 | +0.158 | +1.122 | 0.8506 | −0.390 | +2.167 |
| per bin | 7 | 352,024 | 0.9595 | +0.187 | +0.107 | 0.8937 | +0.164 | +1.105 | 0.8515 | −0.387 | +2.055 |
| per bin | 8 | 275,478 | 0.9563 | +0.197 | +0.094 | 0.8755 | +0.179 | +1.242 | 0.8448 | −0.383 | +2.101 |
| pooled | 0 | 2,964,490 | 0.9376 | +0.189 | +0.302 | 0.8743 | +0.276 | +1.536 | 0.8613 | −0.127 | +2.087 |
| pooled | 1 | 817,429 | 0.9412 | +0.185 | +0.224 | 0.8712 | +0.185 | +1.378 | 0.8579 | −0.259 | +2.241 |
| pooled | 2 | 601,256 | 0.9533 | +0.167 | +0.137 | 0.8837 | +0.143 | +1.251 | 0.8525 | −0.325 | +2.283 |
| pooled | 3 | 530,807 | 0.9560 | +0.129 | +0.068 | 0.8892 | +0.157 | +1.069 | 0.8586 | −0.299 | +2.177 |
| pooled | 4 | 442,118 | 0.9676 | +0.130 | +0.015 | 0.8973 | +0.100 | +1.050 | 0.8616 | −0.343 | +2.162 |
| pooled | 5 | 393,555 | 0.9649 | +0.109 | −0.013 | 0.8904 | +0.096 | +1.080 | 0.8553 | −0.296 | +2.322 |
| pooled | 6 | 363,040 | 0.9745 | +0.100 | −0.058 | 0.8963 | +0.111 | +1.019 | 0.8602 | −0.310 | +1.979 |
| pooled | 7 | 348,355 | 0.9832 | +0.088 | −0.092 | 0.8973 | +0.099 | +0.921 | 0.8644 | −0.291 | +1.842 |
| pooled | 8 | 271,892 | 0.9854 | +0.082 | −0.147 | 0.8957 | +0.118 | +1.079 | 0.8635 | −0.259 | +1.762 |

**Reading.** Every bin, under either clip, is heavier-tailed than a clipped Gaussian:
all 54 MAD/SD values are below 1, against benchmarks of 1.0006–1.0122. The buoy pairs
are far from Gaussian (MAD/SD 0.845–0.897, excess kurtosis +0.92 to +2.46) and barely
change with clip or bin, as expected since the clip is on A−M only. A−M is the pair the
clip choice moves: per bin it is flat at 0.951–0.960 across bins 0–8; pooled it rises
from 0.938 (bin 0) to 0.985 (bin 8), so the pooled clip leaves the clear bins less
Gaussian and the cloud-edge bins more Gaussian than the per-bin clip. That is the pooled
threshold being looser than a clear bin's own and tighter than a cloud-edge bin's own.
Neither clip makes any bin Gaussian.
