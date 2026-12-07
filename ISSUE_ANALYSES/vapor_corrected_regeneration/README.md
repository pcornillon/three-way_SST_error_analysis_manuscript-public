# `vapor_corrected_regeneration`

## Functions this issue uses

- `build_vapor_matchups.m` — writes the source files of generation `'pcmask1v'`
- `matchup_source.m` — generation `'pcmask1v'`
- the headline chain, unchanged in method: `filter_matchups.m`, `build_preclip_matchups.m`,
  `build_cloudbin_matchups.m`, `run_lonfix_tables.m`; figure and number scripts as listed in the run
  table below

Task #78 (Peter, 2026-11-22, `LOG.md` P1110; started 2026-11-23, P1152): every number and data figure of
the manuscript again, with the Gentemann (2014) low-vapour correction added to the AMSR-E SST (D99,
D100; the correction itself is in `../amsre_water_vapour/`). The `pcmask1c` outputs stay as they are,
as the "old" column.

## The `'pcmask1v'` generation

`build_vapor_matchups.m` reads the ten `pcmask1c` source files (`PCC-matchups_natural_pcmask/`) and
writes `~/Data/three-way/PCC-matchups_natural_pcmask_vapor/`: the same rows in the same order, with

- `L2eqa_AMSR_E_SST` ← `L2eqa_AMSR_E_SST + l2eqa_amsre_vapor_correction`;
- `L2eqa_AMSR_E_SST_nearest` ← `L2eqa_AMSR_E_SST_nearest + l2eqa_amsre_vapor_correction_nearest`;
- the uncorrected values kept as `L2eqa_AMSR_E_SST_uncorrected` and `L2eqa_AMSR_E_SST_nearest_uncorrected`;
- `cascade_stage` and `cascade_stage_nearest` renamed `…_pcmask1c`, because they record the old cascade;
- the two 81-element 1 km columns left out (every generation from `pcmask` on drops them on read);
- `native_amsre_sst` left uncorrected (no figure or number reads it in a three-way solution).

`matchup_source('pcmask1v')` is `pcmask1c` with that folder, outputs in
`~/Data/three-way/pcmask1v_derived/`, caches in the Dropbox `three-way-analysis/pcmask1v/`. A separate
source folder, as for the JAXA generation (#60), means no downstream script changes.

Built 2026-11-23, laptop, R2025b (`run_2026-11-24_build_vapor_matchups.txt`): every year read back
identical; the SST changed in 20.6 % (2002) to 34.4 % (2008) of the rows that have one.

## Run log

All on `cornillon-laptop`, R2025b, by Claude. Log names carry the UTC date.

| Log | What |
|---|---|
| `run_2026-11-24_build_vapor_matchups.txt` | the ten source files |
| `run_2026-11-24_build_filtered.txt`, `…_preclip.txt`, `…_cloudbin.txt` | the three derived tables, in parallel |
| `run_2026-11-24_cloudbin_check.txt` | cloudbin 0-NaN stratum = pre-clip table row for row, AMSR-E SST included (502,719) |
| `run_2026-11-24_tables.txt` | `run_lonfix_tables('pcmask1v', figures/_raw)` |

## Old against new

| | `pcmask1c` | `pcmask1v` |
|---|---:|---:|
| one per satellite cell | 716,948 | 716,948 |
| one per buoy per orbit | 502,719 | 502,719 |
| after the iterative 3σ clip | 495,187 (9 iterations) | 495,009 (9 iterations) |
| cloudbin table | 1,413,471 | 1,413,471 |

Headline three-way (`run_2026-11-24_tables.txt`, Table 3; old from `../buoy_id_iquam/run_2026-11-05_all_figures.txt`):

| σ (K) | `pcmask1c` | `pcmask1v` |
|---|---:|---:|
| AMSR-E, all / day / night | 0.317 / 0.328 / 0.309 | 0.319 / 0.329 / 0.311 |
| MODIS, all / day / night | 0.270 / 0.266 / 0.272 | 0.271 / 0.267 / 0.273 |
| buoy, all / day / night | 0.233 / 0.232 / 0.233 | 0.232 / 0.231 / 0.232 |
| unclipped A / M / B | 0.337 / 0.320 / 0.225 | 0.340 / 0.321 / 0.224 |

Region × season (Table 4): the tropical regions R2 and R4 change by less than 0.0005 K; in the high-latitude
regions R1, R3 and R5, `σ_AMSR-E` rises in 10 of their 12 cells, by up to +0.010 K (R1 SON 0.398 → 0.408),
`σ_MODIS` by up to +0.006 K, and `σ_buoy` falls by up to 0.005 K. Five-region map: R1–R5 sd(A−B)
0.491 / 0.327 / 0.464 / 0.345 / 0.509.

## The correction makes AMSR-E agree less well, below 9 mm (2026-11-24, `LOG.md` P1152)

`vapor_correction_effect.m` (`run_2026-11-24_correction_effect.txt`): on the `pcmask1v` post-clip table,
A−B and A−M with the uncorrected and the corrected AMSR-E SST.

| Vapour (mm) | N | Mean correction (K) | Mean A−B, before → after (K) | Mean A−M, before → after (K) |
|---|---:|---:|---|---|
| 0–6 | 5,424 | −0.308 | +0.090 → −0.218 | −0.020 → −0.328 |
| 6–8 | 11,662 | −0.173 | −0.007 → −0.180 | −0.084 → −0.258 |
| 8–9 | 6,277 | −0.069 | −0.049 → −0.118 | −0.126 → −0.195 |
| 9–10 | 8,836 | +0.008 | −0.081 → −0.073 | −0.164 → −0.156 |
| 10–11 | 7,058 | +0.069 | −0.106 → −0.037 | −0.196 → −0.127 |
| 11–12 | 7,319 | +0.117 | −0.132 → −0.014 | −0.226 → −0.108 |
| ≥ 12 | 448,433 | 0 | −0.029 → −0.029 | −0.014 → −0.014 |

Between 10 and 12 mm (Eq. 2) the correction removes most of a cold AMSR-E bias, against buoys and MODIS
alike. Below 9 mm (Eq. 3) it creates one: uncorrected AMSR-E is within 0.1 K of the buoys there, and
corrected it is 0.12–0.22 K cold. The standard deviations within each vapour class barely move (the
correction is nearly constant within a class), so the rise in `σ_AMSR-E` comes from the
correction's spread across classes within a region, not from noise added within a class.
Over the 48,767 corrected matchups the mean A−B goes from −0.052 to −0.106 K.

Not established: whether Eq. 3 is transcribed correctly (D99 took it from the rendered page), and
whether the RSS v7 files used here differ from those Gentemann (2014) corrected. The D99 gate found
no sign of the correction in the file metadata.

**Stopped here.** The figures, text numbers and manuscript edits of #78 wait on Peter's decision.

**Eq. 3 checked (2026-11-24, `LOG.md` P1153).** Peter's screenshot of Gentemann (2014) Eqs. 2–3 matches
`gentemann_vapor_correction.m` term for term: `(0.7/64)(8 − V)²` for 10 ≤ V < 12 mm, and that minus
`(1.15/10^1.52)(10 − V)^1.52` for V < 10 mm. The transcription is not the cause.

**Is it the surface-to-depth temperature difference? (Peter, P1153.)** Two tests say no
(`vapor_correction_effect([],'daynight')`, `run_2026-11-24_correction_effect_daynight.txt`):

| Vapour (mm) | Night A−B, before → after (K) | Night A−M, before → after (K) | Day A−B, before → after (K) |
|---|---|---|---|
| 0–6 | +0.048 → −0.260 | −0.060 → −0.368 | +0.152 → −0.155 |
| 6–8 | −0.018 → −0.192 | −0.087 → −0.260 | +0.010 → −0.164 |
| 8–9 | −0.052 → −0.121 | −0.124 → −0.193 | −0.045 → −0.114 |
| 10–11 | −0.112 → −0.043 | −0.194 → −0.125 | −0.097 → −0.028 |
| 11–12 | −0.133 → −0.016 | −0.217 → −0.100 | −0.129 → −0.012 |

- At night, with no diurnal warming to separate the surface from the buoy's depth, the overcorrection
  below 9 mm is as large as in the daytime or larger.
- Against convolved MODIS, cool-skin-corrected and so a near-surface measurement like AMSR-E, the
  correction moves AMSR-E away by the same amounts. A difference between the surface and the buoy's depth
  cannot act on A−M.

The day branch at 0–6 mm is 0.10 K warmer than the night branch before correction, which may be daytime
warming; it does not change the conclusion.

## What remains, if #78 goes on (inventory, 2026-11-24)

Compiled by a sub-agent from `main.tex`, `git log` and the run logs; marked *(inferred)* where it said so.

- **Figures, 11 rendered**, all last made by `run_kelvin_label_figures.m` (D101, commit b1c84a1), which
  hard-codes `'pcmask1c'`: `wind_speed`, `residual_distribution`, `iter_sigma_sweep`,
  `wind_matched_day_night`, `cloud_proximity`, `spatial_sigma`, `hovmoller_profiles`, `sigma_sst_wind_map`,
  `sigma_vs_3x3_spread`, `latband_sigma_across_track`, plus `correlated_error_simulation` (Python, synthetic;
  `N_FULL, N_SMALL = 495_187, 232` on line 44 set by hand). The Hovmöller needs `zonal_sigma_var.mat`
  first: step 7 of `run_pcmask1_figures.m` *(inferred)*.
- **Numbers:** as step 2 of `../buoy_id_iquam/README.md` "Full run" (`unscripted_text_numbers`,
  `modis_scale_sigma`, `buoy_clip_gaussianity`, `sigma_buoy_sources`, `lonfix_natural_vs_nearest_sigma`,
  `pcmask1_season_means`, `pcmask1_text_numbers`, `stratum_bootstrap_bounds(500, g)`), plus
  `sign_free_bounds_numbers(g)`, `plot_sigma_annual_by_latitude` and `buoy_sigma_trend_diagnostics`
  (`%P1107`), `platform_sd_by_type`, `platform_stage_counts`.
- **No script found** for §7.3 "0.08 against 0.16 K … 0.16 against 0.44 K" (an inline `-batch` call,
  `../area_mismatch_terms/README.md` section 13), nor the exact source of the `%P875` day–night ranges.
- **Overwrite tracked files:** `buoy_clip_gaussianity`, `sigma_buoy_sources`, `plot_sigma_annual_by_latitude`,
  `buoy_sigma_trend_diagnostics` (restore with `git checkout` or pass `OutDir`).
