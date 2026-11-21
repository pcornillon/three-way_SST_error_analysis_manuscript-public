# Reproduce_manuscript_tables

An independent MATLAB cross-check of the Python pipeline that produced the manuscript's
numbers (D17). Nothing here changes a manuscript number; it exists so the reported
values can be confirmed by a second implementation.

## Functions this issue uses

All scripts live flat in `../Matlab/` (D22), not in this folder.

| Function | What it does |
|----------|--------------|
| `combine_matchups.m` | concatenates the ten per-year `matchups_yyyy.parquet` files, keeping rows where all three SST sources are present → `matchups_combined.parquet` |
| `filter_matchups.m` | applies the §6.2 filter cascade to the per-year files → `matchups_filtered.parquet` |
| `build_preclip_matchups.m` | the post-cascade, pre-clip table (cascade stages 1–4 plus the wind-dependent cool-skin correction in `conv_modis_sst_cs`); the iterative-3σ clip is deliberately left to the caller |
| `verify_amsre_regrid_method.m` | which `griddata` method produced `/Regrid_to_L2eqa/L2eqa_AMSR_E_SST`, by redoing the regridding on the AMSR-E lon/lat/SST stored in the same orbit file — answers Task #22 |
| `amsre_regrid_noise_split.m` | what that regridding costs: the independent per-sample AMSR-E noise, from the gradient-free part of `native_amsre_sst` − `l2eqa_amsre_sst`, and σ_AMSR-E solved on each column |
| `iterative_clip.m` | iterative *n*-σ outlier rejection to convergence — §6.4, generalised to any *n* |
| `three_way_sigma.m` | the triple-collocation decomposition itself: σ_A, σ_M, σ_B from the three pairwise variances |
| `region_season_three_way.m` | the 24 stratified three-way solutions behind Table 4; gained `'Select'` / `'ExtraVars'` / `'OutName'` on 2026-09-01 so a subset of the post-clip table can be run without touching the default path (verified unchanged: R6 JJA σ_AMSR-E = 0.6280, R5 JJA = 0.4473) |
| `replicate_table2.m` | rebuilds every computed column of Table 2 and prints it beside the published values |
| `pairwise_estimator_stats.m` | shape statistics — SD, 1.4826·MAD, MAD/SD, skewness, excess kurtosis — of the three *pairwise* differences A−M, A−B, M−B, on the pre-clip and post-clip tables; see `pairwise_estimator_stats.md` |
| `sigma_ratio_bootstrap.m` | sampling uncertainty on the Unclipped/Iterative-3σ σ ratios of Table 3 — paired bootstrap (iid and orbit-cluster) plus a Gaussian-null Monte Carlo giving the ratio the clip geometry alone would produce; see `estimator_ratio_diagnostics.md` |
| `outlier_attribution.m` | which of the three sources is the anomalous one at each matchup, from the pattern of robust *z*-scores across the three pairwise differences; category rates against local 3×3 MODIS heterogeneity, and 2°×2° maps → `outlier_attribution_maps.pdf` |
| `buoy_clip_gaussianity.m` | re-runs the iterative-3σ clip on the buoy-containing differences instead of on A−M, and tests whether the retained core is Gaussian against a measured Gaussian-through-the-same-clip benchmark → `buoy_clip_qq.pdf` |
| `build_cloudbin_matchups.m` | the §6.2 cascade with **stage 2 omitted**, carrying the 3×3 MODIS invalid-cell count as `n3x3_nan` (0–8); its `n3x3_nan == 0` stratum is exactly `build_preclip_matchups()` → `matchups_cloudbin.parquet` |
| `plot_sat_buoy_diff_scatter.m` | joint distribution of the two bias-removed satellite-minus-buoy differences, pooled and in nine panels by `n3x3_nan`, signed and absolute → `sat_buoy_diff_scatter.pdf`, `sat_buoy_absdiff_scatter.pdf`, `sat_buoy_diff_by_nan.pdf`, `sat_buoy_absdiff_by_nan.pdf` |
| `modis_3x3_range_hist.m` | distribution of max−min MODIS SST over the 3×3 L2eqa neighbourhood on the clipped table — a footprint-scale homogeneity index for the representativeness question; caches the range and equal-count decile edges for the binned three-way analysis → `modis_3x3_range_hist.pdf` |
| `patch_sampling_simulation.m` | Peter's point-versus-areal construction — 900 sub-pixel draws averaged into nine 10 km cells, buoy sampling one point, satellite the mean — run at each decile median against two bracketing models and a free quadrature fit → `patch_sampling_simulation.pdf` |
| `three_way_by_3x3_range.m` | three-way σ stratified by `dT3x3`, printed in the layout of Table 3's first four columns (source × All/Day/Night), on fixed physical edges and on equal-count deciles; also the A−B and M−B histograms per fixed bin also solves each decile as its own exclusive bin and plots σ against the decile's median `dT3x3`, with a least-squares line whose intercept is the extrapolated no-gradient σ_buoy → `three_way_by_3x3_range.md` (machine-generated), `diff_hists_by_3x3_range.pdf`, `sigma_vs_dT3x3_decile.pdf`, and fixed-width bins that cannot carry an aggregation artefact → `sigma_vs_dT3x3_fixedbins.pdf` |
| `region_season_low_dT3x3.m` | reruns the 6-region × 4-season stratification of Table 4 / Figure 10 on the most homogeneous `dT3x3` decile and prints it beside the full-table result, in σ and in the (σ(A−M), f_A) coordinates of §8 → `region_season_low_dT3x3.md`, `.csv`, `table_region_season_low_dT3x3.tex` (Table 4's column set), `fig_region_season_maps_low_dT3x3.pdf` (Figure 10's layout) |
| `region_season_dT3x3_subset.m` | the 24 stratified solutions on any `dT3x3` subset — `(0.155,'below')` is the most homogeneous decile, `(0.835,'atleast')` the least — cached under the name `plot_sigma_vs_latitude` reads |
| `plot_sigma_vs_latitude.m` | the 24 stratified σ as 12 lines — σ on the horizontal axis, orbit-position latitude on the vertical, instrument by symbol and line style, season by colour; a compact stand-in for Figure 10 and its `dT3x3` companion `'Panels','season'` instead gives four panels, one per season, three lines each, with colour reinforcing the instrument, stacked vertically by default (`'Orient','horizontal'` for a row) `'Connect','both'` keeps the within-panel lines and adds cross-panel threads, one line style per threaded stratum → `sigma_vs_season_R6thread.pdf`, `sigma_vs_season_R6thread_lowdT.pdf`; → `sigma_vs_latitude.pdf` (two panels), `sigma_vs_latitude_all.pdf`, `sigma_vs_latitude_lowdT.pdf`, `sigma_vs_latitude_by_season.pdf`, `sigma_vs_latitude_by_season_lowdT.pdf`; `'Connect','season'` drops the within-panel lines and instead threads pairs of strata across the four stacked panels as a zig-zag — R2–R4 solid and R5–R6 dotted by default — so one line carries both the seasonal march and the within-season contrast between the two strata → `sigma_vs_season_connected.pdf`, `sigma_vs_season_connected_lowdT.pdf` |

The call chain for Table 2 is
`build_preclip_matchups` → `iterative_clip` → `three_way_sigma` → `replicate_table2`.

## Conventions

- **Generated `.mat` / `.parquet` outputs do not live in the repo.** MATLAB caches go to
  `~/Dropbox/Data/MODIS_L2/three-way-analysis/`; the matchup parquet files to
  `~/Dropbox/Data/MODIS_L2/matchups_v2/`. `ISSUE_ANALYSES/**/*.mat` is `.gitignore`d.
- **Claude runs MATLAB directly** (`CLAUDE.md`, D31): `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "..."`. The plain `matlab` on `PATH` is an expired R2023a and R2025b needs the arm64 prefix; both parts are load-bearing. Long or interactive jobs are still Peter's.
- **Session records are not in this folder.** They are in the repo-root `SESSIONS/`, one
  `P##` per prompt, indexed a line at a time in the root `LOG.md`. Diagnostic *notes*
  belong here.
- All matchup and orbit times are **UTC**.
