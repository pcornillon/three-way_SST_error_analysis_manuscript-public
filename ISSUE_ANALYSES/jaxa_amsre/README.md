# `jaxa_amsre`

Task #60: every data figure in the manuscript again with JAXA's AMSR-E SST in place of
RSS's, method unchanged. The JAXA processing (flags, regrid to L2eqa, matchup columns) is
`MODIS_L2` Task #17; its notes are in `MODIS_L2/ISSUE_ANALYSES/jaxa_amsre/README.md`.

## Functions this issue uses

- `build_jaxa_matchups.m` — one year of the `'jaxa'` generation (below)
- `matchup_source.m` — generations `'jaxa'` and `'pcmask5check'`
- `run_jaxa_figures.m` — the driver: the JAXA matchups, the derived tables, the 12 figures
- `plot_jaxa_rss_residual_scatter.m` — JAXA − buoy against RSS − buoy, matchup by matchup
- the headline chain, unchanged in method: `filter_matchups.m`, `build_preclip_matchups.m`,
  `build_cloudbin_matchups.m`, `run_lonfix_tables.m` (with `modis_3x3_range_hist.m`),
  `plot_residual_distribution.m`, `plot_iter_sigma_sweep.m`, `plot_wind_speed_bias.m`,
  `plot_wind_matched_day_night.m`, `plot_cloud_proximity.m`, `plot_spatial_sigma.m`,
  `plot_hovmoller.m`, `zonal_sigma_by_season.m`, `plot_zonal_sigma_scatter.m` (now takes a
  generation, default `'pcmask'` as before), `appendix_region_sigma_profiles.m`

## The `'jaxa'` generation

`build_jaxa_matchups.m` reads `PCC-matchups_natural_pcmask_jaxa/` (the headline rows plus
`MODIS_L2`'s JAXA columns) and writes `~/Data/three-way/PCC-matchups_natural_jaxa/` on
`satdat1`, with

- `L2eqa_AMSR_E_SST` ← `l2eqa_jaxa_sst_natural`: JAXA SST where JAXA's
  `proximity_confidence` is 12 or 13 (`MODIS_L2` D29), regridded at JAXA's own positions
  (`MODIS_L2` D30);
- `native_amsre_sst` ← `native_jaxa_sst` (no figure reads it);
- `l2eqa_amsre_wind_speed` ← the `_lonfix` wind: **RSS wind without RSS's proximity mask**
  (Peter, 2026-10-31, `MODIS_L2` session `090f3062` P4). Under the mask it is NaN wherever
  RSS's SST was masked, which would have dropped every JAXA matchup RSS rejects. To be
  revisited if the JAXA figures, Fig. 6 above all, look different.

The RSS values stay beside them as `rss_L2eqa_AMSR_E_SST`, `rss_native_amsre_sst` and
`rss_l2eqa_amsre_wind_speed_masked`; the two 81-element 1 km columns are left out. The
`_lonfix` and pcmask rows are checked to be the same rows in the same order (keys, and the
wind identical wherever the masked wind is finite).

Test, July 2002 (the `MODIS_L2` step-3 test file, R2025b, `satdat1`): 253,401 rows; JAXA SST
equal to `l2eqa_jaxa_sst_natural`; the other 51 columns identical; wind finite on 106,970
rows instead of 67,074; JAXA SST finite on 81,746, of which 75,312 have an RSS wind — the
other 6,434 are dropped at stage 3, where RSS has no wind even unmasked.

## The figure calls, and the reproduction check

Each figure is drawn by the call that made the installed version, with `'jaxa'` for
`'pcmask5'`/`'pcmask'`; `run_jaxa_figures.m` lists them. They were traced on 2026-10-31
from run logs, READMEs and session logs: seven are confirmed there, five were reconstructed
because the session logs truncate the `matlab -batch` line. Fig. 3
(`correlated_error_simulation`) is synthetic and is not redrawn.

To show the calls are right, `run_jaxa_figures([], 'pcmask5check')` drew all 12 from the
RSS headline matchups (read from the `MODIS_L2` share, own derived tables and caches) on
`satdat1`, R2025b, 2026-10-31 (`run_2026-10-31_pcmask5check.txt`, 77 min). The headline
reproduces (N 2,484,326; σ 0.321 / 0.269 / 0.232), and **every one of the 12 PDFs, rendered
at 150 dpi, differs from the one in `LATEX/figures/` in 0 pixels** (a different pair of
figures of the same size differs in 14,438, so the comparison sees differences). The check
PDFs are in `figures_pcmask5check/`, not committed.

## JAXA figures

`run_jaxa_figures` on 2026-11-01, `satdat1`, R2025b (`run_2026-11-01_jaxa.txt`, about 89 min of
steps, none failed). The 12 PDFs are in `figures/` under the manuscript's file names;
`figures/rss_vs_jaxa/` holds each as a PNG with the RSS check figure on the left and JAXA on
the right (110 dpi).

**Cascade and headline** (D66 period; RSS = `pcmask5check`, identical to the paper):

| | RSS | JAXA |
|---|---:|---:|
| after missing SST/wind (stage 3) | 3,279,605 | 3,445,600 |
| after the diurnal cut | 2,521,372 | 2,598,959 |
| after the iterative 3σ clip | 2,484,326 (9 iterations) | 2,562,153 (8 iterations) |
| `σ_AMSR-E` | 0.321 | 0.326 |
| `σ_MODIS` | 0.269 | 0.276 |
| `σ_buoy` | 0.232 | 0.229 |

Stages 1–2 are the same rows; the difference starts where the AMSR-E SST is required.

**Fig. 6 (σ against wind, both branches floored at 6 m/s): the same shape.** `σ_AMSR-E`
rises 0.307 → 0.492 (day) and 0.313 → 0.504 (night) from the 6–8 to the 14–20 m/s bin (RSS
0.312 → 0.478 and 0.307 → 0.484); `σ_MODIS` falls 0.285 → 0.182 by day, 0.275 → 0.180 at
night (RSS 0.276 → 0.172, 0.266 → 0.176). The day − night `σ_AMSR-E` gap is −0.012 to
+0.026 °C (RSS −0.006 to +0.008); the largest, +0.026 at 12–14 m/s, is the one place the
branches separate visibly.

**Where JAXA differs** (band values from `zonal_sigma_var.mat` of each generation, all
seasons):

- **12.5°S–27.5°N: `σ_AMSR-E` is 0.015–0.028 °C higher** (0.282–0.309 against
  0.261–0.292).
- **The tropical day/night order is reversed.** From 17.5°S to 22.5°N RSS has day at or
  above night by 0.000–0.030; JAXA has night above day by 0.004–0.032 in every one of
  those nine bands.
- **17.5–37.5°S: JAXA lower** by 0.007–0.018.
- **High latitudes: JAXA higher** — 65°S 0.543 against 0.471, 55°S 0.472 against 0.420,
  75°N 0.477 against 0.413.
- **`σ_MODIS` is higher by up to 0.029 in 21 of the 23 bands** (lower at 55°S and 2.5°N);
  the three-way partition moves with the AMSR-E input.
- **Fig. 5 (mean AMSR-E − buoy against wind, before the diurnal cut): a clear difference.**
  RSS is near zero to −0.2 °C above 10 m/s; JAXA is about +0.1 between 6 and 15 m/s and
  rises steeply above 16 m/s, to about +1 °C at 18–19 m/s and more beyond (read from the
  figure). At night below 4 m/s JAXA is about +0.1 to +0.2 where RSS is about −0.1.
- **Fig. A1, 15°S–15°N:** JAXA `σ_AMSR-E` rises toward the negative across-track edge, to about 0.33 at the outermost bin, where RSS is flat at about 0.27 (read from the
  figure).
- **Figs. 8 and 9:** more cells are filled at high latitudes (Southern Ocean, 60–80°N), and
  `σ_AMSR-E` is visibly higher in the Brazil–Malvinas confluence and the northern North
  Atlantic. Not quantified.
- **Unchanged in character:** Figs. 1, 2, 4, 7 (the cloud-edge rise of `σ_MODIS`, 0.276 to
  about 0.38 at 8 invalid cells; RSS 0.269 to 0.37) and 12 — Fig. 10's
  shape is the same, with the band differences above.

Not done: no numbers in the text were recomputed for JAXA beyond those printed by the
figure scripts, and the JAXA − RSS drift over the mission (`MODIS_L2` Task #17 README) is
not related to these results.

## JAXA − buoy against RSS − buoy

`plot_jaxa_rss_residual_scatter.m` (Peter, 2026-11-01, `MODIS_L2` session `090f3062` P5;
`run_2026-11-01_residual_scatter.txt`): the `'jaxa'` pre-clip table (stages 1–4, no 3σ clip)
where RSS's masked SST is also finite, as a 2-D histogram in 0.02 °C bins;
`figures/jaxa_vs_rss_minus_buoy.pdf` and `.png`. 119 points (0.005%) fall outside ±3 °C.

| | N | RSS − buoy | JAXA − buoy | r | JAXA − RSS | SD | 1.4826·MAD |
|---|---:|---:|---:|---:|---:|---:|---:|
| all | 2,378,981 | −0.031 ± 0.406 | +0.052 ± 0.401 | 0.637 | +0.084 | 0.343 | 0.320 |
| day | 940,236 | −0.017 ± 0.419 | +0.070 ± 0.402 | 0.628 | +0.087 | 0.354 | 0.327 |
| night | 1,438,745 | −0.041 ± 0.397 | +0.040 ± 0.399 | 0.644 | +0.081 | 0.336 | 0.316 |

The least-squares line (JAXA − buoy on RSS − buoy, dotted on the figure; Peter, P6 of the
same session) has slope 0.629 and intercept +0.072 °C. A slope below 1 is what ordinary
least squares gives whenever the x variable has its own scatter: with the two SDs nearly
equal, the slope is close to r (0.637). It does not show that the two residuals agree
better at large errors. The fit with the roles swapped has slope 1.550 (as dy/dx), and the
major axis of the cloud, which treats both axes alike, has slope 0.981.

**JAXA SST against RSS SST** (Peter, P7 of the same session; same rows, the same two lines;
`plot_jaxa_rss_residual_scatter([], [], [], 'sst')`, `run_2026-11-01_sst_scatter.txt`):
`figures/jaxa_vs_rss_sst.pdf` and `.png`, −2 to 32 °C in 0.1 °C bins, 56 points outside.
RSS 22.681 ± 6.542 °C, JAXA 22.765 ± 6.531 °C, r 0.999; least squares JAXA = 0.997 × RSS
+ 0.153 °C (RSS on JAXA 1.000 as dy/dx, major axis 0.998). The SST range (SD 6.5 °C) is so
much wider than the JAXA − RSS scatter (0.34 °C) that the dilution seen in the residual
plot all but disappears here.

## With JAXA's own wind (`'jaxawind'`)

Peter, 2026-11-01 (P642): the figures again with JAXA's wind in place of RSS's. The wind is
JAXA's own AMSR-E retrieval, whole m/s, regridded like the JAXA SST (`MODIS_L2` Task #18,
D31). `build_jaxa_matchups(yr, 'Wind', 'jaxa')` writes `PCC-matchups_natural_jaxawind/` with
`l2eqa_amsre_wind_speed` ← `l2eqa_jaxa_wind_natural` (the unmasked RSS wind kept as
`rss_l2eqa_amsre_wind_speed`); generation `'jaxawind'`; `run_jaxa_figures([], 'jaxawind')`
draws into `figures_jaxawind/`. Test (20 orbits of 2003): every row with JAXA SST has a JAXA
wind, so stage 3 no longer drops JAXA rows for want of an RSS wind.
