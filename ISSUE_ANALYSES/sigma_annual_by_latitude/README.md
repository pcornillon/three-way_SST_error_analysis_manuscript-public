# `sigma_annual_by_latitude`

**Functions:** `ISSUE_ANALYSES/Matlab/plot_sigma_annual_by_latitude.m` (uses `matchup_source`,
`read_matchup_table`, `grouped_three_way`); also `plot_fA_vs_sigmaAM.m`, `plot_varAM_by_latitude.m`,
`plot_varAM_coupling.m`, `plot_fA_coupling_strata.m` (uses `cluster_bootstrap_sigma`,
`iterative_clip`, `plot_zonal_sigma_scatter`).

**Question (Peter, 2026-11-09, `LOG.md` P822):** does the three-way σ of each instrument change
over the record, band by band? One figure per instrument: annual σ in 10° latitude bands from
60°S to 60°N, the bands stacked, and the least-squares slope of each band against latitude.

## Run (2026-11-09)

`plot_sigma_annual_by_latitude()`, generation `pcmask1c` post-clip (495,187 matchups; 483,654 fall
in the 12 bands × 9 years), run by Claude in MATLAB R2025b; log
`run_2026-11-09_sigma_annual_by_latitude.txt` (re-run with `'Save',false`, same numbers).

- Years run August to July, Aug 2002 – Jul 2011 (9 full years). The record ends in October 2011,
  so the Aug–Oct 2011 stub is left out, as are the July 2002 matchups. Every band × year has
  N ≥ 496.
- 60°S–60°N in 10° steps is 12 bands, not 10.
- Each line is the band's departure from its own mean plus a fixed offset per band, so the bands
  are equally spaced and line up with the slope panel; the band mean is printed beside each line.
- Slopes are per decade with ±2 standard errors, the nine annual values treated as independent.
  With 36 slopes, one or two beyond 2 SE are expected by chance.

Slopes (°C per decade, ±2 SE), from the log:

| Band | AMSR-E | MODIS | buoy |
|---|---|---|---|
| 55°S | −0.001 ± 0.031 | 0.008 ± 0.039 | −0.029 ± 0.042 |
| 45°S | 0.010 ± 0.031 | 0.003 ± 0.061 | −0.024 ± 0.066 |
| 35°S | −0.018 ± 0.017 | 0.026 ± 0.021 | −0.065 ± 0.045 |
| 25°S | −0.002 ± 0.017 | 0.002 ± 0.022 | −0.021 ± 0.038 |
| 15°S | 0.002 ± 0.025 | −0.021 ± 0.021 | −0.057 ± 0.031 |
| 5°S | 0.015 ± 0.025 | −0.017 ± 0.028 | −0.017 ± 0.036 |
| 5°N | 0.003 ± 0.021 | −0.012 ± 0.036 | −0.029 ± 0.035 |
| 15°N | 0.012 ± 0.024 | −0.005 ± 0.036 | −0.041 ± 0.033 |
| 25°N | 0.004 ± 0.019 | −0.005 ± 0.022 | −0.051 ± 0.060 |
| 35°N | −0.019 ± 0.018 | 0.010 ± 0.020 | −0.012 ± 0.045 |
| 45°N | −0.003 ± 0.033 | 0.018 ± 0.025 | 0.109 ± 0.079 |
| 55°N | 0.041 ± 0.039 | 0.029 ± 0.071 | 0.024 ± 0.053 |

- AMSR-E and MODIS: no band changes by more than about 0.04 °C per decade, and the slopes scatter
  about zero.
- Buoy: 10 of 12 slopes are negative, between −0.01 and −0.07 °C per decade; three (35°S, 15°S,
  15°N) are beyond 2 SE. 45°N is the exception, +0.11 ± 0.08. Not investigated; the counts per
  band grow over the record (log), so a changing buoy population is one candidate, untested.

## Why does `σ_buoy` fall? (2026-11-09, `LOG.md` P823)

`buoy_sigma_trend_diagnostics()` — same bins and data; run by Claude in MATLAB R2025b; log
`run_2026-11-09_buoy_sigma_trend_diagnostics.txt`, figure `buoy_sigma_trend_diagnostics.png`.
Two hypotheses (Peter):

- **Change in the mix of buoy types: rejected.** Poleward of 20° moored buoys are absent (0.6 % at
  25°N), and the trends there (e.g. 35°S −0.065, 25°N −0.051 °C/decade) are entirely drifting
  buoys. In the four tropical bands the drifter-only slopes are as negative as, or more negative
  than, the all-buoy ones (5°S −0.045 vs −0.017; 5°N −0.038 vs −0.029). The moored fraction rises in
  15°S, 15°N and 25°N, which would *lower* `σ_buoy`, but drifters alone show the same decline there.
- **A less variable ocean where the buoys are: rejected for the declines.** The mean 3×3 spread
  has no trend in any band with a negative `σ_buoy` trend (all within ±0.03 °C/decade and within
  2 SE of zero, e.g. 15°S −0.000, 15°N +0.001, 35°S −0.009). The one band where the spread rises,
  45°N (+0.063 ± 0.027), is the one band where `σ_buoy` rises (+0.109 ± 0.079): consistent there.
- **Pooled 60°S–60°N there is no significant trend:** −0.009 ± 0.021 °C/decade all buoys,
  −0.013 ± 0.022 drifting, −0.015 ± 0.017 spread-standardised (three-way per spread decile, the ten
  buoy variances averaged with equal weight). The within-band declines are offset in the pooled
  series because matchups shift over the record toward the higher-`σ_buoy` bands (25°N and 35°S
  grow 2–3×; table in the P822 log) — not tested beyond that observation.
- **Untested candidates** for the within-band decline: an improving drifter fleet or iQuam quality
  control over 2002–2011, or a drift in `c_AM` (which moves `σ_buoy` in the opposite direction to
  the satellite estimates).

## Eq. 10 coordinates for one band, two years (2026-11-09, `LOG.md` P826)

`plot_fA_vs_sigmaAM()` — band 40°S–30°S, Aug 2006–Jul 2007 and Aug 2010–Jul 2011, three-way per
calendar month (N 271–1,126) and per year, ±1 SD over 200 orbit-bootstrap resamples; run by Claude
in MATLAB R2025b; log `run_2026-11-09_fA_vs_sigmaAM.txt`, figure `fA_vs_sigmaAM_-40_-30.png`.

- Years: `σ(A−M)` 0.429 → 0.411 °C, `f_A` 0.742 → 0.721; so `σ_AMSR-E` 0.370 → 0.349 and
  `σ_MODIS` 0.218 → 0.217 (computed from the two coordinates). The fall of `σ_AMSR-E` between these
  years is a fall of the observed total with MODIS unchanged.
- Months: bootstrap SD about ±0.03–0.05 in `f_A` and ±0.01–0.015 °C in `σ(A−M)`; the month-to-month
  scatter is of that order. In 2006–07 `f_A` is 0.76–0.88 in May–Nov and 0.64–0.73 in Dec–Apr; in
  2010–11 that seasonal split is not clear.

## One year; and the DJF latitude profile in Eq. 10 coordinates (2026-11-09, `LOG.md` P827)

`plot_fA_vs_sigmaAM` rewritten with two modes; log `run_2026-11-09_fA_vs_sigmaAM_oneyear_DJF.txt`.
The P826 two-year figure `fA_vs_sigmaAM_-40_-30.png` is superseded (Peter: "didn't work so well").

- `'Mode','months'`: 40°S–30°S, Aug 2006–Jul 2007 only → `fA_vs_sigmaAM_-40_-30_year5.png`.
- `'Mode','bands'`: DJF, all years, the bands of Figure 8's seasonal profiles (edges 70, 60, 50°S,
  5° to 40°N, then 50, 60, 70, 80°N; N ≥ 200) — the blue lines of Figure 8c and 8f — on
  `pcmask1c` post-clip, recomputed here rather than read from the figure's cache →
  `fA_vs_sigmaAM_DJF_bands.png`. 23 bands, N 228–10,150; bootstrap SD of `f_A` 0.007–0.039.

DJF profile, from the log: `f_A` 0.37–0.47 from 17.5°S to 7.5°N, about 0.61 at 22.5–27.5°S and
22.5°N, 0.76–0.94 at and poleward of 37.5°. `σ(A−M)` is smallest in the subtropics (0.353 at 22.5°S) and
rises toward the equator (0.450 at 2.5°N) and poleward (0.553 at 65°N). From the tropics to the
subtropics `σ_MODIS` falls (0.29–0.36 → 0.22–0.25) with `σ_AMSR-E` near 0.27; poleward of 30°
`σ_AMSR-E` rises (0.32 → 0.52) with `σ_MODIS` near 0.13–0.25. Both legs cross the circles, i.e.
change the observed total; neither runs along one.

## `Var(A−M)` against latitude, DJF (2026-11-09, `LOG.md` P828)

`plot_varAM_by_latitude()` (calls `plot_fA_vs_sigmaAM('Mode','bands')`; same bands and data);
log `run_2026-11-09_varAM_by_latitude_DJF.txt`, figure `varAM_by_latitude_DJF.png`, with
`σ²_AMSR-E` and `σ²_MODIS`, which sum to it (Eq. 10). `Var(A−M)`: minimum 0.124 °C² at 22.5°S and
0.138–0.139 at 17.5–22.5°N; a local peak of 0.203 at 2.5°N carried by `σ²_MODIS` (0.128); 0.19–0.22
poleward of 37.5°S and rising to 0.29–0.31 poleward of 55°N, carried by `σ²_AMSR-E`.

## The coupling in Figures 3, 5, 6 and 10; §7.4 rewritten (2026-11-09, `LOG.md` P829)

- `plot_varAM_coupling()` → `varAM_coupling_figs3_5_6.png`, log `run_2026-11-09_varAM_coupling.txt`:
  `V_AM`, `σ²_AMSR-E`, `σ²_MODIS` on the data of Fig. 3 (preclip, clip 1.5–4σ; below 1.8σ the clip
  collapses to < 1,500 matchups), Fig. 5 (post-clip, wind bins, night from 0, day from 6 m/s, N ≥ 500)
  and Fig. 6 (cloudbin, per-bin 3σ clip). Clip: all three rise together, split about 58/42. Wind
  (night): `σ²_AMSR-E` +0.156 and `σ²_MODIS` −0.054 °C² from 4–6 to 14–20 m/s, so about a third
  (0.35) of the AMSR-E rise is matched by the MODIS fall. NaN count: `V_AM` +0.085, carried mostly
  by `σ²_MODIS` (+0.067); `σ²_AMSR-E` +0.018 to 6 NaNs, then down.
- Share of the across-strata variance of `σ²_AMSR-E` offset by `σ²_MODIS`, `−cov(σ²_A, σ²_M)/var(σ²_A)`:
  0.37 over Figure 10's 90 band × season strata (MATLAB, log `run_2026-11-09_sigma_scatter_fA.txt`);
  0.28 over the 23 DJF bands; 0.38 over the night wind bins; negative (both rise) over the NaN bins.
- Figure 10 is now panel (b) only: `plot_zonal_sigma_scatter('var', …, 200, 'pcmask1c', 1000, 'b')`
  → `LATEX/figures/sigma_scatter_fA.pdf` (ranges and r reproduce the text: `f_A` 0.28–0.94, r = 0.82).

## Figures 5, 6 and 10 in Eq. 10 coordinates (2026-11-10, `LOG.md` P832)

`plot_fA_coupling_strata()`, generation `pcmask1c`, 200 whole-orbit bootstrap resamples, run by Claude
in MATLAB R2025b; numbers below read from its printed output.

- `fA_vs_sigmaAM_wind_nan.png`: `f_A` against `σ(A−M)`, like Figure 10.
  - Wind (same bins as P829): above 4–6 m/s both coordinates rise together, night `σ(A−M)`
    0.396 → 0.509 °C and `f_A` 0.48 → 0.89; day follows night at slightly larger `σ(A−M)`. The
    0–2 m/s night bin sits back at 0.425 °C, `f_A` 0.54.
  - NaN count 0 → 8: `σ(A−M)` 0.416 → 0.508 °C while `f_A` falls 0.58 → 0.46, so the extra
    `A−M` variance near cloud is carried by MODIS. Bootstrap SDs: `σ(A−M)` ≤ 0.008 °C, `f_A` ≤ 0.023.
- `varAM_by_latitude_season.png`: `V_AM`, `σ²_AMSR-E`, `σ²_MODIS` against band-centre latitude for
  Figure 10's 90 strata, with band means over seasons. `V_AM` is lowest in the subtropics
  (0.134 °C² at 22.5°S) and highest poleward of 40° (0.215–0.237); poleward `σ²_AMSR-E` follows it
  while `σ²_MODIS` falls to 0.02–0.05; near the equator `σ²_MODIS` peaks (0.112 at 2.5°N) and
  exceeds `σ²_AMSR-E`. Coupling share over the 90 strata 0.37 (as P829).
- `σ(A−M)` across the 90 strata: 0.353–0.553 °C, r = 0.70 with |band-centre latitude|, r = 0.57 with
  `f_A`; band means 0.365–0.431 °C equatorward of 30°, 0.463–0.485 °C poleward of 40°; 25 % of its
  variance is between seasons within a band (75 % between bands). `f_A`: 15 % within band (P831).

## Midline plots: common and mirrored parts (2026-11-10, `LOG.md` P835)

`plot_varAM_midline()` → `varAM_midline_lat_wind_nan.png`, generation `pcmask1c`, run by Claude in
MATLAB R2025b. Uses `σ²_A = V_AM/2 + (V_AB − V_MB)/2` and `σ²_M = V_AM/2 − (V_AB − V_MB)/2`: the two
satellite variances are mirror images about `V_AM/2`. By `eq:tc_bias`, `c_AM` cancels from the mirrored
part and lies wholly in the common part (P834). Panels: latitude (Figure 10 strata, band mean over
seasons), wind (Fig. 5 data), invalid-cell count (Fig. 6 data). Changes split, °C², read from the run:

| change                  | Δσ²_A   | Δσ²_M   | common ΔV_AM/2 | mirrored |
|-------------------------|--------:|--------:|---------------:|---------:|
| latitude 22.5°S → 65°S  | +0.127  | −0.027  | +0.051         | +0.077   |
| latitude 22.5°S → 2.5°N | −0.011  | +0.063  | +0.026         | −0.037   |
| wind (night) 5 → 17 m/s | +0.156  | −0.054  | +0.051         | +0.105   |
| invalid cells 0 → 8     | +0.018  | +0.067  | +0.043         | −0.025   |

## Into the paper (2026-11-10, `LOG.md` P836)

§7.4 cut to one paragraph plus the "Three quantities" paragraph. The detail is now Appendix C,
`sec:app_coupling`, in `LATEX/sections/16_appendix_coupling.tex`. Its figure,
`LATEX/figures/varAM_midline.pdf`, comes from `plot_varAM_midline('Paper', true)` and has the panels
in Peter's order: invalid cells, wind, latitude. Figure 10 (`fig:sigma_scatter`) is out of the
build. The appendix describes the wind change as the decomposition does: about two-thirds of the
AMSR-E rise is mirrored. The "about a third" in the old §7.4 was the regression share
`−cov/var`, a different measure.
