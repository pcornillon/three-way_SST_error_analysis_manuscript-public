# `subfootprint_skewness`

**Is small-scale-minus-large-scale SST symmetric when pooled over all matchups?** Task #41,
opened 2026-10-01 (session `48e37de8`, P5). Peter's first-order test: the central 1 km
MODIS value minus AMSR-E, over all matchups, with the other scale pairs and an
instrument-only control beside it.

## Functions this issue uses

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 66%;">
</colgroup>
<thead>
<tr>
<th align="left">Function</th>
<th align="left">What it does here</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">subfootprint_skewness.m</code></td>
<td>six small-minus-large differences, all / day / night: moment, Bowley and 1/99-percentile skewness, tail counts, per-year stability, third-cumulant closure; writes <code style="background:transparent; padding:0; border:none; border-radius:0;">subfootprint_skewness.png</code> here and the result struct to the Dropbox cache folder</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">subfootprint_skewness_9x9.m</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">'cache'</code> counts NaN pixels among the 81 of <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_9x9</code> for each cached row, one year per call, row group by row group; <code style="background:transparent; padding:0; border:none; border-radius:0;">'analyse'</code> gives skewness by invalid-pixel bin and writes <code style="background:transparent; padding:0; border:none; border-radius:0;">skewness_by_invalid_pixels.png</code></td>
</tr>
</tbody>
</table>

## Run

```
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); subfootprint_skewness(2002:2011);"
```

Run 2026-10-01 on the ten per-year caches `three_way_src_v2_YYYY.mat` from
`three_way_comparison_multiyear.m`: cascade stages 1, 2 and 4, no clip, N = 2,944,769.
AMSR-E is the natural-neighbour field. Stage 4 removes daytime matchups with wind
< 6 m/s, so most diurnal warming is absent by construction.

## Result (2026-10-01, all ten years)

1/99-percentile skewness, all rows, with the third cumulant (°C³):

```
M1 - A             -0.163    -0.1669
M1 - MA            -0.165    -0.0152
M1 - M10           -0.158    -0.0067
B  - A             -0.126    -0.1150
B  - MA            +0.085    +0.0238
MA - A (control)   -0.154    -0.1304
B  - M1            +0.201    +0.0681      (added P6)
B  - M10           +0.159    +0.0482      (added P6)
```

B minus MODIS grows more warm-skewed as the MODIS scale shrinks (50 → 10 → 1 km:
+0.085, +0.159, +0.201), in every year.

Every difference is skewed, consistently in all ten years. The control, which has no
scale mismatch in principle, carries 78 % of the third cumulant of M1 − A, so the skew
in Peter's test is mostly instrument error, not sub-footprint structure. The pieces
that do contain a mismatch (M1 − MA, M1 − M10) are cold-skewed but cannot be separated
from residual 1 km cloud contamination with these columns. Full discussion in session
`48e37de8` P5.

## Day and night means removed separately (P8)

Removing each pair's day mean from day rows and night mean from night rows, then pooling,
changes the 1/99-percentile skewness by at most 0.012 (B − A: −0.126 → −0.114). The
day/night mean offset contributes almost nothing to the asymmetry.

## Skewness against invalid 1 km pixels in the 9×9 block (P8, run 2026-10-01)

`subfootprint_skewness_9x9.m`, all ten years, the same 2,944,769 rows; every year's rows
matched the cache and pixel 41 equalled `regridded_sst_center` in every row. Rows per
bin of invalid pixels (0, 1–4, 5–9, 10–19, 20–39, 40–81): 976,339 / 133,596 / 134,263 /
251,997 / 527,477 / 921,097. Figure `skewness_by_invalid_pixels.png`.

1/99-percentile skewness, clear block (0 invalid) → cloudiest bin (40–81):

```
                    all               day               night
M1 - MA         -0.067 → -0.245   -0.071 → -0.194   -0.072 → -0.268
M1 - M10        -0.046 → -0.180   -0.043 → -0.153   -0.050 → -0.190
B  - M1         +0.057 → +0.268   +0.138 → +0.235   +0.004 → +0.280
B  - M10        +0.037 → +0.240   +0.122 → +0.225   -0.022 → +0.246
B  - MA         +0.011 → +0.163   +0.069 → +0.186   -0.030 → +0.152
MA - A          -0.168 → -0.177   -0.184 → -0.206   -0.128 → -0.142
B  - A          -0.140 → -0.110   -0.155 → -0.150   -0.111 → -0.044
```

The 1 km MODIS cold tail grows monotonically with the number of invalid pixels nearby,
and at night in fully clear blocks B − M1 is symmetric (+0.004). The differences that
involve AMSR-E but not the 1 km pixel do not follow the cloud count at all.

## Fully clear 9×9 blocks only, day and night (P11)

`subfootprint_skewness_9x9('clearplots', 2002:2011)` → `subfootprint_skewness_clear9x9_day.png`
(N = 424,409) and `…_night.png` (N = 551,930), each stratum's mean removed. At night every
difference that does not involve AMSR-E is close to symmetric (|p1/p99| ≤ 0.072; B − M1
+0.004). By day B − M1 and B − M10 keep a warm tail (+0.138, +0.122). The AMSR-E pairs keep
their skew in both.

## Error bars (P12)

`skewness_by_invalid_pixels.png` first carried ±1.96 SE from a row-wise i.i.d. bootstrap
(200 replicates). That is a floor: the year-to-year SE (sd of the ten per-year values /
√10), printed beside it, is 0.82–5.41× the bootstrap SE over the 144 bin × difference ×
stratum cells, median 2.44×, interquartile 1.82–3.15×. **Since 2026-10-01 21:24 CEST the figure carries
the year-to-year bars only** (Peter); the bootstrap is off by default (`nBoot` = 0) and
the 200-replicate values survive only in session `48e37de8`'s transcript.

## Covariances bounding the scale terms (P15)

`subfootprint_covariances.m` — clear 9×9 blocks, day (N = 424,409) and night
(N = 551,930), ±1.96 × year-to-year SE. Cov(B,A) and Cov(B,MA) are 53.4 / 53.1 °C² by day
and 47.5 / 47.2 °C² by night: almost entirely the true-SST variance across matchups.
Their difference, zero in the model, is +0.35 ± 0.13 (day) and +0.32 ± 0.06 (night) °C²,
so the two estimates of Cov(`T_A`, `δ_{B,A}`) − `c_{A,M_A}` disagree in sign (day +0.23 and
−0.11; night +0.14 and −0.18): unusable, as in `DOCS/three_way_algebra.md` §2.5. From
differences only, Cov(B − M1, M1 − MA), a lower bound on `c_δ`, is −0.0106 ± 0.0009 (day)
and −0.0198 ± 0.0010 (night) °C².

Upper bound (P16): the §3.4 transfer σ̂_A²(M1) − σ̂_A²(MA) on the same clear rows, no
clip, is +0.0360 ± 0.0029 (day) and +0.0382 ± 0.0028 (night) °C². With
`c_{A,M_1}` = `c_{A,M_A}`, `c_δ` lies in [−0.011, +0.036] by day and [−0.020, +0.038] by
night (°C²). The 10 km transfer is +0.0279 ± 0.0019 and +0.0296 ± 0.0019.
