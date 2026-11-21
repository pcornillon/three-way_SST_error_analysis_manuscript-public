# one_per_buoy_per_orbit

**Functions used:** `one_per_buoy_per_orbit.m` (new), `matchup_source.m` ('pcmask1b',
`onePerBuoy`), `filter_matchups.m`, `build_preclip_matchups.m`, `build_cloudbin_matchups.m`,
`run_pcmask1_figures.m` (generation argument), `pcmask1_text_numbers.m`, `pcmask1_season_means.m`,
`lonfix_natural_vs_nearest_sigma.m`, `unscripted_text_numbers.m`, `modis_scale_sigma.m`,
`buoy_clip_gaussianity.m`, `sigma_buoy_sources.m`, `stratum_bootstrap_bounds.m`,
`plot_wind_speed_bias.m`, `cluster_bootstrap_sigma.m` — all in `ISSUE_ANALYSES/Matlab/`; and
`ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`, `ISSUE_ANALYSES/Python/tex_tagged_edit.py`.

Task #65, D87 (opened 2026-11-05, `LOG.md` P725). After one matchup per satellite cell (D85), a
drifter can still give several matchups in adjacent cells of one pass, because its hourly reports
cross a cell boundary within the ±3 h window. Those matchups share most of the AMSR-E footprint and
the buoy's own error, so they are not independent. The new filter keeps one matchup per buoy per
orbit, the report nearest the overpass. Evidence and the test numbers:
`../bootstrap_by_orbit/README.md` (sections of 2026-11-05) and
`../bootstrap_by_orbit/run_2026-11-05_buoy_repeats.txt`.

## What is already in place (2026-11-05, `cornillon-laptop`)

- `one_per_buoy_per_orbit.m`. Link rule: same `buoy_platform_type`, report times ≥ 0.1 h apart,
  buoy positions within 1 m/s × Δt + 2 km; connected components; keep the smallest
  |`time_diff_hours`| (ties: smallest `distance_km`). Tested here: `pcmask1` pre-clip 716,948 →
  532,641 rows (202,981 linked pairs); `pcmask1` filtered 706,326 → 525,043, the same as the test
  script.
- Generation `'pcmask1b'` in `matchup_source.m`: same source files as `pcmask`, `onePerCell` and
  `onePerBuoy` both true, five regions, output `~/Data/three-way/pcmask1b_derived/`, caches
  `~/Dropbox/Data/MODIS_L2/three-way-analysis/pcmask1b/` (region caches `sigma_regions_c8_r64.mat`
  and `sigma_regions_fixed_line.mat` copied there from `pcmask5/`, as was done for `pcmask1`).
- The filter is called right after every `one_per_satellite_cell` call: `filter_matchups`,
  `build_preclip_matchups`, `build_cloudbin_matchups`, `plot_wind_speed_bias`,
  `unscripted_text_numbers` (per platform type), `lonfix_natural_vs_nearest_sigma` (`keep_one`).
  Only the first two have been run.
- `run_pcmask1_figures(steps, gen)`: with `'pcmask1b'` it writes to `figures/_raw/` in this folder.
- `tex_tagged_edit.py FILE EDITS.json TAG`: the P716 edit helper. Each old string must occur once
  in the live text of one line; the old wording is appended as `%TAG, was: …`.

## To do (Task #65), in this order

Run from the repo root with
`arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); …"`;
logs `run_<date>_*.txt` in this folder.

1. **Inputs.** `~/Data/three-way/PCC-matchups_natural_pcmask/matchups_2002…2011.parquet` must
   exist (14 GB, local disk, not Dropbox). If they are missing, stop and tell Peter.
2. **Build:** `filter_matchups('Generation','pcmask1b')`,
   `build_preclip_matchups('Generation','pcmask1b','Rebuild',true)`,
   `build_cloudbin_matchups('Generation','pcmask1b','Rebuild',true)`. Check the cloudbin table's
   0-NaN stratum equals the pre-clip table, as it did for `pcmask1`. Expect about 532,641 pre-clip;
   the clipped count is new.
3. **Figures and tables:** `run_pcmask1_figures([], 'pcmask1b')`. Install in `LATEX/figures/`
   under the manuscript names: `wind_speed_stages13` → `wind_speed`, `hovmoller_zonal` →
   `hovmoller_profiles`, `sigma_sst_wind_map_amsre_modis_buoy` → `sigma_sst_wind_map`,
   `appendix/latband_sigma_across_track` → `latband_sigma_across_track`; the rest
   (`residual_distribution`, `iter_sigma_sweep`, `wind_matched_day_night`, `cloud_proximity`,
   `spatial_sigma`, `sigma_scatter_pair`) keep their names. Binning stays as P716: map 5°,
   Hovmöller 5° × 3 months, Fig. 9 2 °C (odd edges) × 2 m/s, no red triangles.
4. **Numbers:** `pcmask1_text_numbers('pcmask1b')`; then, each in its own `-batch`,
   `unscripted_text_numbers('Generation','pcmask1b')`, `modis_scale_sigma('pcmask1b')`,
   `buoy_clip_gaussianity('Generation','pcmask1b')`, `sigma_buoy_sources('Generation','pcmask1b')`,
   `stratum_bootstrap_bounds(500,'pcmask1b')`; `lonfix_natural_vs_nearest_sigma([],[],'pcmask1b')`
   (Table 3 "Nearest" column and the §4.2 percentages); `pcmask1_season_means('pcmask1b')`.
   **`buoy_clip_gaussianity` and `sigma_buoy_sources` overwrite committed figures in other issue
   folders** (`Reproduce_manuscript_tables/buoy_clip_qq.pdf`,
   `amsre_sigma_sst_vs_wind/sigma_buoy_sources.pdf`): restore both with `git checkout` afterwards.
5. **`fig:correlated_sim`:** set `N_FULL, N_SMALL` in `correlated_error_simulation_fig.py` to the
   new clipped total and the new smallest latitude band × day/night stratum (printed by
   `pcmask1_text_numbers`); run it to `LATEX/figures/correlated_error_simulation.pdf`; re-derive the
   crossover `r_AM` (the shift exceeds ±2 SD of the smallest stratum for all three σ; it was ≳ 0.25).
   Bars stay uninflated.
6. **Manuscript:** `git pull`, `./overleaf.sh pull`, then revise every number from Introduction to
   the appendices, tag `%P<n> (D87, one matchup per buoy per orbit)` using `tex_tagged_edit.py`.
   The places that changed in P716 are the map: grep `%P716` in `LATEX/sections/*.tex`. Also:
   the cascade table gains a row "One matchup per buoy per orbit" after "One matchup per satellite
   cell"; §5.1 "Matchup construction" gets one or two sentences describing the step (draft, Peter
   reviews); the bootstrap paragraph in "Correlated-error sensitivity simulation" (orbit/matchup
   factor, re-measured); the sample-size paragraph. Wording that changes a claim is an ask, not
   an edit.
7. **Check:** build the PDF (from `LATEX/`: pdflatex, bibtex, pdflatex ×2), no undefined
   references; grep for any surviving 706,326 / 716,948 in live text.
8. **Record:** this README (run table and change list, as in `../one_per_satellite_cell/README.md`),
   D87 "Where" if files changed, `TASKS.md` #65, `STATUS.md` shared-state paragraph, `LOG.md`,
   the session log. Commit only the paths touched, push, `./overleaf.sh push`.
9. **Report to Peter:** the change list; the claims whose substance moved (asks); a reread list by
   section heading and searchable quote, Introduction through Results, as in `LOG.md` P719.

## Done (2026-11-05, `cornillon-laptop`, `LOG.md` P727)

`satdat1` asked for a login, so Peter had it run here (P727). Every step above was carried out.

**Runs** (all `'pcmask1b'`, R2025b):

| Log | What |
|---|---|
| `run_2026-11-05_build.txt` | `filter_matchups`, `build_preclip_matchups`; `build_cloudbin_matchups` failed (slim table lacked the buoy columns) |
| `run_2026-11-05_build_cloudbin.txt` | cloudbin rebuilt, buoy filter applied within each `n3x3_nan` stratum; 0-NaN stratum = pre-clip table row for row (532,641) |
| `run_2026-11-05_build_filtered.txt` | `filter_matchups` rerun after the cascade print fix |
| `run_2026-11-05_all_figures.txt` | `run_pcmask1_figures([], 'pcmask1b')`: Tables 3–4, every data figure |
| `run_2026-11-05_text_numbers.txt` | `pcmask1_text_numbers`: global σ, bounds, bootstraps, residual stats, 4σ, cool skin, counts |
| `run_2026-11-05_other_numbers.txt` | `unscripted_text_numbers`, `modis_scale_sigma`, `buoy_clip_gaussianity`, `sigma_buoy_sources`, `stratum_bootstrap_bounds(500)` |
| `run_2026-11-05_natural_vs_nearest.txt`, `…_summary.txt` | Table 3 "Nearest" column, §4.2 percentages |
| `run_2026-11-05_precision.txt` | platform SDs to four decimals |
| `run_2026-11-05_correlated_sim.txt` | `correlated_error_simulation_fig.py`, N 524,662 and 239 |
| `run_2026-11-05_season_means.txt`, `run_2026-11-05_buoy_uniform_tenth.txt` | two single-sentence checks (season means: MATLAB crashed on exit after the output was complete) |

Figures in `figures/_raw/`, installed in `LATEX/figures/` under their manuscript names.
`buoy_clip_qq.pdf` and `sigma_buoy_sources.pdf` in other issue folders were restored with `git checkout`.

**Change list** (tag `%P727 (D87, one matchup per buoy per orbit)`):

- Cascade: one per cell 716,948 → one per buoy 532,641 (25.7 % removed) → clip 524,662 (1.5 %),
  8 iterations; the table gains the row "One matchup per buoy per orbit".
- Headline σ 0.318 / 0.271 / 0.235 °C (was 0.320 / 0.268 / 0.239); bounds `r_AM` ≤ 0.39, c 0.055;
  upper bounds 0.40 / 0.36 unchanged.
- Residual: kurtosis 17 → 12, skewness 0.07 → 0.25, tail factor 3.5 → 3.6; 4σ alternative re-measured.
- Orbit/matchup bootstrap factor 1.5 / 1.3 → 1.2 / 1.1; correlated-error crossover `r_AM` ≳ 0.25 → 0.30.
- Sample sizes: both 70°S–60°S day/night branches below 500 (239, 368); five band–season strata
  below 500; map 418 of 769, Hovmöller 216 of 696, SST × wind 24 of 109.
- Results §7: Table 3, day/night, wind bins, Fig. 9 description, bands and seasons, strata scatter;
  the 60°N–70°N exception to the local-winter `σ_MODIS` sentence no longer exists.
- Discussion: night-time AATSR comparison table, mean latitude 0.9°N, wind-matched day–night gap
  −0.010 to +0.006, buoy values 0.235, uniform tenth, buoy-clip range.
- Abstract and Conclusions: 5.25×10⁵ triples; stratum ranges; Conclusions kurtosis ≈ 14 → ≈ 12.
- §5.1: new sentences describing the buoy step (draft for Peter).

**Not changed:** the region × season stratified results (Results "The stratified three-way
solutions", Appendix region-season table) — not regenerated in P716 either; they stay on their
earlier generation.
