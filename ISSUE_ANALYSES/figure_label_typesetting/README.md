# `figure_label_typesetting`

**Functions used:** `ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`; the text of
each figure PDF was read with a PDFKit (Swift) one-liner, `PDFDocument.string`.

**Question** (Peter, 2026-10-26). The correlated-error figure (`fig:correlated_sim`, Fig. 3)
shows `r_AM` with a literal underscore instead of a subscript. Check every figure for the same
kind of error.

**Check.** Text extracted from all 15 PDFs in `LATEX/figures/` and searched for `_`, `^` and
plain-text stand-ins for symbols (`sigma`, `degC`). MATLAB's σ comes out of the extraction as
`<` (Symbol font) and × as `#`; those are correctly typeset.

| Figure | In the build? | Problem |
|---|---|---|
| `correlated_error_simulation.pdf` | yes, Fig. 3 | `r_AM` ×3; `sigma` ×10 and `degC` written out |
| `three_way_summary.pdf` | no (`\iffalse`) | `n_boot`; `sigma`, `degC` written out — left alone |
| the other 13 | | none found |

**Fix** (2026-10-26). `correlated_error_simulation.pdf` redrawn by
`correlated_error_simulation_fig.py`, which is cell 16 of Arup's
`ISSUE_ANALYSES/Figure_8/3wayAnalysis_clean.ipynb` copied unchanged (seed 42, N = 200,000,
true σ 0.40/0.30/0.25, r_AM 0:0.05:1) with only the labels changed to `$r_{AM}$`, `$\sigma$`
and °C. Run with system Python 3, numpy 1.21.5, matplotlib 3.5.2. The curves match the
original figure point for point by eye; printed values: r_AM 0.2 → 0.3686 / 0.2571 / 0.2937,
r_AM 1.0 → 0.2005 / 0 / 0.4284.

**Right panel dropped** (2026-10-26, Peter, `LOG.md` P554). The per-cent-bias panel was the
left panel divided by the true values, so the figure is now the left panel alone (legend moved
to the lower left, suptitle dropped), included at `0.6\textwidth`. Caption and the §6.1
"right panel of" reference updated. Same seed and printed values as above.

## Fig. 3 sampling error bars (2026-10-27, `LOG.md` P569)

`python3 ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py LATEX/figures/correlated_error_simulation.pdf`
(log `run_2026-10-27_correlated_sim_errorbars.txt`, 3 min 46 s). At each `r_AM`, ±2 SD of the
recovered σ over independent Gaussian samples from the same model: N = 2,484,326 (100
replicates) gives SD ≈ 0.0002 °C; N = 1,269, the smallest drawn latitude-band stratum (2,000
replicates), gives SD ≈ 0.008–0.011 °C (σ_MODIS up to 0.026 near its collapse at `r_AM` ≈ 0.75).
The N = 1,269 value agrees with the real-data bootstrap of that stratum (SD ≤ 0.011,
`geo_vs_orbit_strata/run_2026-10-27_bootstrap.txt`). The plotted points are unchanged.

## σ̂ labels (2026-11-12, `LOG.md` P889, D93)

`run_hat_label_figures.m` redraws, on `pcmask1c` with the calls that made the installed figures, the
nine figures that show three-way σ: `iter_sigma_sweep`, `wind_matched_day_night`, `cloud_proximity`,
`spatial_sigma`, `hovmoller_profiles` (written as `hovmoller_zonal.pdf`), `sigma_sst_wind_map`
(written as `sigma_sst_wind_map_amsre_modis_buoy.pdf`), `sigma_vs_3x3_spread`,
`latband_sigma_across_track`, and the Python `correlated_error_simulation`. Only labels changed:
σ̂ is the Unicode σ + combining circumflex, which renders in the figure font (the LaTeX
interpreter would have changed the font). Numbers checked against the runs behind the installed
figures (iterative-clip, cloud-proximity and Figure A1 tables identical). Output `hat_2026-11-12/`;
run logs `run_2026-11-12_hat_labels.txt`, `run_2026-11-12_hat_correlated_sim.txt`.

## Differences in K, water temperature in °C (2026-11-22, `LOG.md` P1118, D101)

**Functions used:** `ISSUE_ANALYSES/Matlab/run_kelvin_label_figures.m` (the σ̂ driver above plus
`plot_residual_distribution` and `plot_wind_speed_bias`), `ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`.

Every label giving a σ, a difference or a bin width changed from °C to K in the plotting functions;
the "Buoy SST (°C)" axis of `sigma_sst_wind_map` stays, being a water temperature. All 11 data
figures in the build redrawn on `pcmask1c` into `kelvin_2026-11-22/` and copied into `LATEX/figures/`
under their installed names (`hovmoller_zonal.pdf` → `hovmoller_profiles.pdf`,
`sigma_sst_wind_map_amsre_modis_buoy.pdf` → `sigma_sst_wind_map.pdf`, `wind_speed_stages13.pdf` →
`wind_speed.pdf`). Run logs `run_2026-11-22_kelvin_labels.txt` (13 min in all, 4 of them the
wind-speed figure) and `run_2026-11-22_kelvin_correlated_sim.txt`.

**Numbers unchanged:** the printed output of the eight figures redrawn on 2026-11-12 is identical to
`run_2026-11-12_hat_labels.txt`, and the correlated-error run identical to
`run_2026-11-12_hat_correlated_sim.txt`. The residual statistics (mean −0.0157, sd 0.4650; clipped
−0.0267, 0.4164) and the wind-bin standard errors match the values recorded for the installed figures
(`wind_speed_error_bars/README.md`).
