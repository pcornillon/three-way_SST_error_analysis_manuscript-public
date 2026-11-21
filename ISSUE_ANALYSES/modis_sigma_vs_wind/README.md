# `modis_sigma_vs_wind` — why does `σ_MODIS` fall with wind speed?

**Functions:** `ISSUE_ANALYSES/Matlab/modis_sigma_vs_wind.m` (this issue);
`plot_wind_matched_day_night.m` (Figure 6, which raised it); `plot_sdMB_wind_spread.m` (the wind × 3×3-spread grid, P849).

Run, 2026-10-29 (Task #57, `LOG.md` P614), MATLAB R2025b:

```
modis_sigma_vs_wind()        % 'Generation','pcmask5', floor 6 m/s, wind edges [6 8 10 12 14 20]
```

Outputs here: `sigma_vs_wind_by_band.pdf`, `sigma_wind_homogeneity_grid.pdf`. The `.mat` results
and the cached 1 km block sd are in `~/Dropbox/Data/MODIS_L2/three-way-analysis/pcmask/`.

## Question

Figure 6b (60°S–10°S, both branches floored at 6 m/s) shows `σ_MODIS` falling from 0.227 to
0.158 °C at night as AMSR-E wind rises. Peter asked (P128) whether this comes from:

- **latitude**, because high winds occur at high latitudes. The test is to repeat the analysis
  in 10° latitude bands;
- **homogeneity**, because mixing at high wind might smooth the SST field. The test is to plot
  1 km SST spread against wind, then compute `σ_MODIS` on a wind × homogeneity grid.

Homogeneity is measured as the standard deviation of the 81 pixels of the 9×9 block of 1 km
MODIS SST around each matchup (`regridded_sst_9x9`). Only complete blocks are used. This
measure includes pixel noise as well as structure smaller than 9 km. The block is joined from
the per-year raw files on (orbit, L2eqa row and column, buoy time, buoy SST, 1 km centre SST).
Day and night are pooled, and cells with fewer than 500 matchups are left empty. **No error
bars were computed for this analysis.**

## Results

Sample sizes:
- 1,721,421 filtered matchups have wind ≥ 6 m/s.
- 531,025 of these (31 %) have a complete 9×9 block. Only these enter the homogeneity results.

**Latitude does not explain the fall.**
- Within most 10° bands, `σ_MODIS` still falls with wind:

  | band | `σ_MODIS` at 6–8 m/s | `σ_MODIS` at highest bin |
  |---|---|---|
  | 30–40°S | 0.212 | 0.124 (14–20 m/s) |
  | 0–10°S | 0.274 | 0.206 (10–12 m/s) |
  | 40–50°N | 0.262 | 0.165 (12–14 m/s) |

- 0–10°N and 50–60°S are roughly flat.
- `σ_AMSR-E` rises with wind in every band.
- The highest-wind cells hold only 1–5k matchups.

**Homogeneity does not explain it either.**
- The median 1 km block sd hardly changes with wind within a band. In most bands it falls by
  3–10 % between 6–8 m/s and the highest bin, for example 0.115 → 0.111 °C at 30–40°S.
- At fixed wind, `σ_MODIS` does rise with 1 km heterogeneity: at 6–8 m/s it is 0.219 °C in the
  most homogeneous quintile and 0.273 °C in the least.
- But within every homogeneity quintile `σ_MODIS` still falls with wind, for example
  0.219 → 0.134 °C in the most homogeneous quintile.

## What this leaves

The horizontal 1 km spread is not the vertical skin–bulk effect of mixing. That hypothesis
concerns variability in the difference between skin and buoy-depth temperature, which a
horizontal homogeneity measure does not test. Two candidates remain open:
- that vertical effect;
- a wind-dependent `c_AM`.

They can be told apart by the observable pair differences: whether `sd(M−B)` itself falls with
wind, or whether only the inversion's split of `Var(A−M)` changes. That test has not been run.

## 20° bands, night only, and the pair test — Task #58 (P129, 2026-10-29)

Peter asked for the curves redone with 20° latitude bands, at night only, with each band named
at the end of its curve. He also asked for the pair standard deviations against wind in the
same bands.

```
modis_sigma_vs_wind('BandEdges',-60:20:60,'Branch','night')
modis_sigma_vs_wind('BandEdges',-60:20:60,'Branch','all')
```

Outputs: `sigma_vs_wind_by_band_20deg_{night,all}.pdf`,
`pair_sd_vs_wind_by_band_20deg_{night,all}.pdf` and
`sigma_wind_homogeneity_grid_20deg_{night,all}.pdf`.

Sample sizes at night:
- 770,210 matchups have wind ≥ 6 m/s.
- 198,289 of these have a complete 9×9 block.

As before, there are no error bars, and the last bin of each curve holds only 1–9k matchups.

Night, from the 6–8 m/s bin to the highest bin with ≥ 500 matchups:

| band | `σ_AMSR-E` | `σ_MODIS` | 1 km sd | `sd(A−M)` | `sd(A−B)` | `sd(M−B)` |
|---|---|---|---|---|---|---|
| 60–40°S | 0.423 → 0.469 | 0.172 → 0.162 | 0.101 → 0.088 | 0.457 → 0.496 | 0.537 → 0.533 | 0.373 → 0.300 |
| 40–20°S | 0.320 → 0.477 | 0.220 → 0.127 | 0.123 → 0.118 | 0.388 → 0.493 | 0.404 → 0.555 | 0.330 → 0.312 |
| 20°S–0 | 0.267 → 0.308 | 0.270 → 0.228 | 0.118 → 0.112 | 0.380 → 0.383 | 0.300 → 0.363 | 0.303 → 0.299 |
| 0–20°N | 0.270 → 0.298 | 0.310 → 0.287 | 0.118 → 0.112 | 0.411 → 0.414 | 0.310 → 0.354 | 0.345 → 0.345 |
| 20–40°N | 0.303 → 0.508 | 0.276 → 0.231 | 0.127 → 0.113 | 0.410 → 0.558 | 0.394 → 0.603 | 0.373 → 0.399 |
| 40–60°N | 0.419 → 0.511 | 0.265 → 0.161 | 0.115 → 0.097 | 0.496 → 0.536 | 0.540 → 0.577 | 0.431 → 0.313 |

The highest bin is 14–20 m/s in all bands except 20°S–0 and 0–20°N, where it is 10–12 m/s.

**Reading.**
- `σ_AMSR-E` rises in every band.
- `σ_MODIS` falls in five of six bands and is nearly flat at 60–40°S.
- The 1 km spread falls in every band. The fall is 13–16 % in the two poleward bands and
  4–11 % elsewhere.
- The observable `sd(M−B)` falls clearly only in the two poleward bands, 60–40°S and 40–60°N.
  These are also the bands where the 1 km spread falls most.
- In the four bands between 40°S and 40°N, `sd(M−B)` is flat or rises, yet the recovered
  `σ_MODIS` falls. There the fall comes from the inversion and not from MODIS–buoy agreement:

  ```
  σ_MODIS^2 = ½ (V_AM + V_MB − V_AB)
  ```

  With `V_MB` flat, `σ_MODIS` falls because `V_AB` grows faster with wind than `V_AM`.
- In the model,

  ```
  V_AB − V_AM = σ_buoy^2 + σ_δ^2 − σ_MODIS^2 + 2 c_AM
  ```

  so a growing gap at a fixed `V_MB` means that one of these grows with wind:
  - a positive `c_AM`;
  - the buoy-side variance `σ_buoy^2 + σ_δ^2`.

  This is the case Peter's question (P128) raised, and three observing systems cannot say which.
- Night alone and day + night agree to within about 0.02 °C in every well-populated cell. The
  exceptions are a few cells of 1–2k matchups, for example 40–60°N at 14–20 m/s: 0.161 °C at
  night against 0.068 °C pooled.


## `sd(M−B)` on a wind × 3×3-spread grid (P849, 2026-11-10)

Peter asked for `sd(M−B)` binned by AMSR-E wind speed (1 m/s) and by the spread of the 3×3 L2eqa
MODIS SST (0.025 °C), over the whole headline dataset, day and night pooled.

```
plot_sdMB_wind_spread()
```

Output: `sdMB_wind_spread.pdf`; console output in `run_2026-11-10_sdMB_wind_spread.txt`.
Generation `pcmask1c`, 495,187 matchups; 206 of 480 bins have N ≥ 200 and hold 475,434 of them.
Spread is the SD of the nine cell SSTs, as in `plot_sigma_vs_3x3_spread`.

`sd(M−B)` in five spread rows, by wind bin (from a second, unsaved run of the same function):

| spread (°C) | 1–2 | 3–4 | 5–6 | 7–8 | 9–10 | 11–12 | 13–14 m/s |
|---|---|---|---|---|---|---|---|
| 0.025–0.050 | 0.288 | 0.292 | 0.273 | 0.273 | 0.274 | 0.262 | 0.291 |
| 0.075–0.100 | 0.323 | 0.308 | 0.297 | 0.304 | 0.299 | 0.293 | 0.268 |
| 0.125–0.150 | 0.348 | 0.344 | 0.329 | 0.333 | 0.335 | 0.327 | 0.305 |
| 0.175–0.200 | 0.372 | 0.376 | 0.366 | 0.366 | 0.365 | 0.347 | — |
| 0.275–0.300 | 0.455 | 0.435 | 0.446 | 0.447 | 0.461 | 0.415 | — |

**Reading.**
- `sd(M−B)` is set mainly by the spread: about 0.27 °C at the smallest spreads, rising to above
  0.45 °C at 0.3 °C.
- At fixed spread it falls weakly with wind, by about 0.02–0.05 °C between 1–2 and 13–14 m/s,
  with scatter.
- Pooled over spread, the median spread barely changes with wind (0.11–0.13 °C), so the global
  fall of `sd(M−B)` with wind (0.375 at 0–1 m/s to 0.306 at 17–18 m/s) does not come from
  smoother 3×3 neighbourhoods at high wind.
- All latitudes are pooled. The 20° bands of Task #58 showed the fall only poleward of 40°;
  this grid does not separate latitude.

## Does `σ_buoy` rise with wind because of the platform mix? (P857, 2026-11-10)

`ISSUE_ANALYSES/Matlab/buoy_sigma_wind_by_platform.m`, `pcmask1c`, night only, run by Claude in R2025b.

| wind (m/s) | all: N | moored fraction | all: `σ_buoy` | drifters: N | `σ_AMSR-E` | `σ_MODIS` | `σ_buoy` | median 3×3 spread |
|---|---|---|---|---|---|---|---|---|
| 0–2 | 20,007 | 0.09 | 0.244 | 18,132 | 0.315 | 0.280 | 0.252 | 0.123 |
| 2–4 | 45,601 | 0.08 | 0.231 | 41,795 | 0.289 | 0.286 | 0.240 | 0.129 |
| 4–6 | 78,288 | 0.11 | 0.222 | 69,875 | 0.277 | 0.279 | 0.233 | 0.129 |
| 6–8 | 83,581 | 0.13 | 0.221 | 73,125 | 0.306 | 0.265 | 0.234 | 0.127 |
| 8–10 | 50,505 | 0.09 | 0.238 | 46,199 | 0.335 | 0.245 | 0.246 | 0.125 |
| 10–12 | 14,076 | 0.02 | 0.280 | 13,785 | 0.384 | 0.221 | 0.282 | 0.131 |
| 12–14 | 3,478 | 0.00 | 0.303 | 3,476 | 0.435 | 0.192 | 0.303 | 0.134 |
| 14–20 | 1,901 | 0.00 | 0.283 | 1,901 | 0.481 | 0.166 | 0.283 | 0.133 |

**Reading.** Moored buoys disappear above 10 m/s, but drifters alone show the same rise of
`σ_buoy` (0.234 → 0.303 °C, 6–8 → 12–14 m/s) and the same fall of `σ_MODIS`, at an unchanged
median 3×3 spread (0.125–0.134 °C). Neither the platform mix nor 30 km representativeness
explains the rise.
