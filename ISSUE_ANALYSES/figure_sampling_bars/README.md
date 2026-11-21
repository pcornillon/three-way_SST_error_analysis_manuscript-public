# Sampling error bars on the binned figures — `three-way_SST_error_analysis_manuscript`

**Functions:** `ISSUE_ANALYSES/Matlab/plot_iter_sigma_sweep.m`, `plot_cloud_proximity.m`,
`plot_zonal_sigma_scatter.m`, `appendix_region_sigma_profiles.m`, `cluster_bootstrap_sigma.m`

Peter, `LOG.md` P787 (2026-11-08): the figures that showed estimates with no uncertainty get
±1 whole-orbit bootstrap SD bars, sampling only. The caveat is Section 5.5: a shift common to all
bins (correlated errors, the clip, the error model) cancels when bins are compared, and only a
between-bin variation of `r_AM` would not, which three sources cannot measure.

| Label | Script option | Resamples |
|---|---|--:|
| `fig:iter_clip` | `'Bootstrap'` (on the retained set; the clip is not redone per resample) | 200 |
| `fig:cloud_proximity` | `'Bootstrap'`, per-bin clip mode | 200 |
| `fig:sigma_scatter` | 5th argument `nBoot`; SDs of σ_A, σ_M, σ(A−M), `f_A` from the same resamples | 1000 |
| `fig:app_region_sigma_profiles` | `'Bootstrap'`, all three MODIS fields | 200 |

Run: `run_2026-11-08_figures.txt` (generation `pcmask1c`); figures in `figures/`, copied to
`LATEX/figures/`. From the run log:

- clip sweep: bootstrap SD ≤ 0.0006 °C for thresholds ≥ 1.8σ; the degenerate 1.5–1.7σ levels
  (N = 42–1491) reach 0.021 °C for σ_buoy.
- cloud proximity: 0.0005–0.0021 °C.
- 90 strata (run log: "90 band x season strata with >= 200 matchups"): median / max SD σ_A 0.0043 / 0.0233, σ_M 0.0049 / 0.0596, σ(A−M) 0.0043 / 0.0235,
  `f_A` 0.012 / 0.042.
- The 3σ row reproduces the headline 0.3171 / 0.2699 / 0.2327 °C.

**2026-11-12 (`LOG.md` P882):** `fig:app_region_sigma_profiles` redrawn in colour (convolved blue,
L2eqa orange, 1 km green; Okabe–Ito), line styles kept. Same call, generation `pcmask1c`, 200
resamples; run `run_2026-11-12_figA1_colour.txt`, pooled values identical to the 2026-11-08 run.
Output `figures/color_2026-11-12/`, copied to `LATEX/figures/`.
