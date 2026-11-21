# `rss_sses_evaluation`

**Functions:**
- `ISSUE_ANALYSES/Matlab/rss_sses_vs_three_way.m` — the headline cascade (`pcmask1c`) in two arms,
  natural and nearest-neighbour, with RSS's SSES carried on every row; pooled and per-5°-cell
  `σ_AMSR-E` and SSES statistics
- `ISSUE_ANALYSES/Matlab/plot_rss_sses_vs_three_way.m` — the figures
- uses `matchup_source.m`, `three_way_sigma.m`, `grouped_three_way.m`, `one_per_satellite_cell.m`,
  `one_per_buoy_per_orbit.m` (rule `'id'`)

Peter, 2026-11-08 (session `63a191d1`, `satdat1`): evaluate RSS's per-pixel uncertainty estimate
against the three-way result. The SSES columns were added to the matchups in `MODIS_L2` Task #19
(`MODIS_L2/ISSUE_ANALYSES/rss_sses/README.md`, `MODIS_L2` D32). What RSS says the fields are:
`RSS_SSES_documentation.md` in this folder.

## Method

`rss_sses_vs_three_way.m` reads `/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask_sses/`
(every row and column of `PCC-matchups_natural_pcmask` plus six SSES columns). It applies the same
cascade as `lonfix_natural_vs_nearest_sigma.m`: D66 period, drifting and tropical-moored buoys, a
complete 3×3 MODIS neighbourhood, the diurnal-warming exclusion, Donlon cool-skin, one matchup per
satellite cell, then one per buoy per orbit by iQuam ID. It runs two arms:

- **natural:** `L2eqa_AMSR_E_SST` with `l2eqa_amsre_sses_sd_natural` / `_bias_natural`;
- **nearest:** `l2eqa_amsre_sst` from `matchups_v2`, row-aligned and checked on buoy time, L2eqa row
  and column. It uses `l2eqa_amsre_sses_sd_nearest` / `_bias_nearest`, and the SST is kept only
  where the nearest SSES is finite, i.e. where the nearest RSS sample has `proximity_confidence` 4.
  The SST and its error then describe the same sample.

Each arm gets its own pooled iterative-3σ clip on A−M. In 2011, `matchups_v2` also holds
November–December, after AMSR-E stopped. The SSES file's 9,345,437 rows are a prefix of
`matchups_v2`'s; this was checked, and the extra rows are dropped.

**The `σ_AMSR-E` limits** follow from the recovered variances alone, with no extra data. Since
`V_AM = σ_A² + σ_M²` and `V_AB = σ_A² + σ_B²`:

```
upper = sqrt(V_AB) = sd(A - B)          needs c_AB = c_MB = 0 only
lower = σ_A^2 / sqrt(V_AM)              either sign of c_AM, |r_AM| <= 1
```

Both are from `ISSUE_ANALYSES/sign_of_cAM/README.md` (`LOG.md` P751); the paper states them as
`eq:tc_upper` and `eq:tc_lower` (D90).

## Run, 2026-11-08 (`run_2026-11-08_rss_sses_vs_three_way.txt`, R2025b, `satdat1`)

`rss_sses_vs_three_way(); plot_rss_sses_vs_three_way();`

**Checks.** The natural arm reproduces the `pcmask1c` headline exactly: N 495,187; σ 0.3171 /
0.2699 / 0.2327 °C. Natural SSES is finite on exactly the rows where `L2eqa_AMSR_E_SST` is, in
every year (0 mismatches). The limits equal those in `sign_of_cAM` (0.2415, 0.3933).

| arm | N | `σ_AMSR-E` | lower | upper = sd(A−B) | SSES s.d. median | SSES s.d. rms | SSES s.d. ≤ upper | SSES s.d. ≤ `σ_AMSR-E` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| natural | 495,187 | 0.3171 | 0.2415 | 0.3933 | 0.580 | 0.640 | 9.0 % | 2.1 % |
| nearest | 494,099 | 0.3202 | 0.2446 | 0.3955 | 0.580 | 0.640 | 9.1 % | 2.6 % |

The SSES s.d. on the headline matchups ranges from 0.17 to 1.36 K.

**SSES bias.** The mean is +0.151 K and the s.d. across matchups 0.254 K (natural). Applying it
per matchup *raises* the recovered `σ_AMSR-E`: 0.3938 for A − bias and 0.4183 for A + bias,
against 0.3171 uncorrected (natural; nearest 0.3961 / 0.4208 / 0.3202). Whichever sign RSS
intended, the per-pixel bias adds variance to A−M and A−B rather than removing it.

**Per 5° cell** (N ≥ 200, as `fig:spatial_sigma`). Natural: 746 cells holding 441,021 matchups;
median cell `σ_AMSR-E` 0.292, median cell rms SSES s.d. 0.635; Pearson r 0.505, Spearman 0.490.
Nearest: 743 cells; 0.295, 0.635; r 0.499, Spearman 0.487.

## Figures (`figures/`, not in the manuscript)

| file | what |
|---|---|
| `sses_hist_sigmaA_bounds_<arm>.pdf` | **the main figure**: histogram of per-matchup SSES s.d., lines at the lower limit, `σ_AMSR-E`, and the upper limit |
| `sses_vs_sigmaA_scatter_<arm>.pdf` | per 5° cell: rms SSES s.d. against the cell's three-way `σ_AMSR-E`; 1:1 line |
| `sses_sigmaA_hist_<arm>.pdf` | densities of per-matchup SSES s.d., per-cell rms SSES s.d., and per-cell `σ_AMSR-E` (kept as secondary, P789) |
