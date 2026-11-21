# one_per_satellite_cell

**Functions used:** `one_per_satellite_cell.m` (new), `matchup_source.m` ('pcmask1'),
`filter_matchups.m`, `build_preclip_matchups.m`, `build_cloudbin_matchups.m`,
`cluster_bootstrap_sigma.m`, `check_cascade_reorder.m`, `run_pcmask1_figures.m`, `pcmask1_text_numbers.m`,
`pcmask1_season_means.m` (new), `lonfix_natural_vs_nearest_sigma.m` (one-per-cell option),
`unscripted_text_numbers.m`, `modis_scale_sigma.m`, `buoy_clip_gaussianity.m`,
`sigma_buoy_sources.m`, `stratum_bootstrap_bounds.m` — all in `ISSUE_ANALYSES/Matlab/`; and
`ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`.

Task #64, D85 (2026-11-04). The headline table keeps one matchup per satellite cell, the buoy
report nearest in time. Background and the bootstrap side: `../bootstrap_by_orbit/EXPLAINER.md`.

## Build (2026-11-04)

`filter_matchups('Generation','pcmask1')`, `build_preclip_matchups('Generation','pcmask1','Rebuild',true)`,
`build_cloudbin_matchups('Generation','pcmask1','Rebuild',true)` → `~/Data/three-way/pcmask1_derived/`.
Log `run_2026-11-04_build.txt`. Region caches copied from `three-way-analysis/pcmask5/`.

Cascade (`pcmask1`): raw 75,050,376 → platform 44,014,350 → 3×3 valid 5,490,449 → missing
3,279,605 → diurnal 2,521,372 → one per satellite cell 716,948 → iterative 3σ 706,326 (8
iterations). Preclip 716,948; cloudbin 6,122,354 → 1,736,476, whose 0-NaN stratum (716,948)
equals preclip.

## Figs. 7–9 redrawn (2026-11-04, no red triangles)

`figures/` (log `run_2026-11-04_figs7-9.txt`); not installed in the manuscript.

- `spatial_sigma.pdf`, 3°: 1,178 cells with N ≥ 200 hold only 509,587 of 706,326 matchups (72 %);
  the Southern Ocean, Indian Ocean and much of the North Pacific drop out.
- `map_5deg/spatial_sigma.pdf`, 5°: 911 cells, 666,635 matchups (94 %); the patterns of the old
  3° map survive.
- `hovmoller_zonal.pdf` (3° × 2 months, profiles with orbit-bootstrap ±2 SD): 1,403 bins with
  N ≥ 200, 623,567 matchups.
- `sigma_sst_wind_map_amsre_modis_buoy.pdf` (2 °C × 2 m/s, odd SST edges): 114 bins, 703,448 matchups.
- `hov_3month/hovmoller_zonal.pdf`: 3-month bins aligned with the seasons (new `plot_hovmoller`
  option `'StartMonth'`, 9 = SON 2002 first): 1,081 bins with N ≥ 200, 659,103 matchups (93 %),
  against 1,403 bins and 623,567 (88 %) for 2-month bins. Log `run_2026-11-04_hov3month.txt`.
- `hov_3month_5deg/hovmoller_zonal.pdf`: 5° latitude × 3-month (seasonal) bins; profiles unchanged
  (5°/10° bands). 757 bins with N ≥ 200, 686,228 matchups (97 %). Log `run_2026-11-04_hov3month_5deg.txt`.

## Every figure and number regenerated (2026-11-04, `LOG.md` P716)

Peter: Hovmöller 5° latitude × 3 months, map 5° cells, then redo every number in the paper on
one row per satellite cell and revise the text. No red triangles; synthetic error bars of
`fig:correlated_sim` not inflated.

**Runs** (all `'pcmask1'`, R2025b):

| Log | What |
|---|---|
| `run_2026-11-04_all_figures.txt` | `run_pcmask1_figures` steps 1–11: Tables 3–4, every data figure (step 12 failed on a missing folder) |
| `run_2026-11-04_appendix.txt` | step 12 rerun: `latband_sigma_across_track` |
| `run_2026-11-04_text_numbers.txt` | `pcmask1_text_numbers`: global σ, bounds, orbit vs matchup bootstrap, residual stats, 4σ, cool skin, band and cell counts, Fig. 9 cells, pooled SST classes |
| `run_2026-11-04_other_numbers.txt` | `unscripted_text_numbers`, `modis_scale_sigma`, `buoy_clip_gaussianity`, `sigma_buoy_sources`, `stratum_bootstrap_bounds(500)` |
| `run_2026-11-04_natural_vs_nearest.txt` | Table 3 "Nearest" column and the §4.2 nearest-sample percentages |
| `run_2026-11-04_correlated_sim.txt` | `correlated_error_simulation_fig.py`, N 706,326 and 361 |
| `run_2026-11-04_season_means.txt`, `run_2026-11-04_buoy_uniform_tenth.txt` | two small checks for single sentences |

Figures in `figures/_raw/`, installed in `LATEX/figures/` under their manuscript names.
`buoy_clip_gaussianity` and `sigma_buoy_sources` overwrite committed figures in other issue
folders as a side effect; those were restored with `git checkout`.

**Main changes in the text** (every edit tagged `%P716`, old wording kept in the comment):

- N: 2,484,326 → 706,326 (day 284,810, night 421,516); cascade table gains the row "One
  matchup per satellite cell", 716,948; the step is described in §5.1.
- σ (A / M / B): 0.321 / 0.269 / 0.232 → 0.320 / 0.268 / 0.239. Bracket unchanged at two
  decimals ([0.32, 0.40], [0.27, 0.36]); `c_max` 0.054 → 0.057, `r_max` 0.38 → 0.40;
  σ(A−B), σ(M−B) 0.396, 0.355 → 0.399, 0.359.
- Orbit vs matchup bootstrap factor 2.3–3 → ≈ 1.5 (global), ≈ 1.3 (5° cells). Global 95 %
  interval 0.002–0.003 °C.
- Residual: kurtosis ≈ 14 → ≈ 17, skewness 0.15 → 0.07; clip 8 iterations; 4σ removes 0.38 %.
- `fig:correlated_sim` crossover for the smallest stratum (now 361, the daytime 70°S–60°S
  band): `r_AM` ≳ 0.15 → ≳ 0.25 (bars from independent synthetic samples, not inflated).
- Sample-size paragraph rewritten: the daytime 70°S–60°S band (361) and three band–season
  strata now fall below 500; 418 of 911 map cells, 190 of 757 Hovmöller bins, 21 of 114
  SST × wind bins below 500.
- Map 3° → 5°; Hovmöller 3° × 2 months → 5° × 3 months; red-triangle sentences and caption
  clauses removed.
- Latitude-band, seasonal, day–night, SST × wind, buoy-source and night-time AATSR-table
  numbers re-derived; strata 91 → 90 (70°S–60°S SON now below 200).
- σ_buoy ≈ 0.23 → ≈ 0.24 in abstract, discussion and conclusions; clipping on the buoy
  differences gives 0.198–0.207 (was 0.194–0.202).

## Cascade reordered (2026-11-05, D86, `LOG.md` P720)

Missing data now comes before the 3×3 screen. `check_cascade_reorder.m` (new) reruns
`filter_matchups` and `build_preclip_matchups` on `pcmask1` and compares with copies of the old
tables. Log `run_2026-11-05_cascade_reorder.txt`.

- Cascade: raw 75,050,376 → platform 44,014,350 → missing SST 7,534,587 → missing wind 7,534,587
  (removes none) → 3×3 valid 3,279,605 → diurnal 2,521,372 → one per satellite cell 716,948 →
  iterative 3σ 706,326 (8 iterations).
- Filtered and preclip tables identical to the old build in all 51 columns and row order; σ
  (A / M / B) all 0.3197 / 0.2680 / 0.2391, day 0.3310 / 0.2640 / 0.2376, night 0.3120 / 0.2702 /
  0.2396 °C; unclipped 0.3403 / 0.3181 / 0.2319 °C.
