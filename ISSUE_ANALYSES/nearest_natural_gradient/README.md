# `nearest_natural_gradient`

**Functions used:** `ISSUE_ANALYSES/Matlab/gradient_binned_natural_vs_nearest.m` (calls
`matchup_source`, `three_way_sigma`).

**Question** (Task #50). The manuscript's AMSR-E is natural-neighbour interpolated onto the
L2eqa grid, so its σ is that of *regridded* L2 AMSR-E. Nearest-neighbour regridding keeps the
native L2 values but puts them a few km from the L2eqa cell where convolved MODIS is evaluated.
Nearest gives a higher σ_AMSR-E (`../nearest_vs_natural_lonfix/`, +0.87 % unmasked). Two
explanations predict the same sign:

- **averaging** — natural-neighbour interpolation averages AMSR-E errors; independent of the
  local gradient, because interpolating a linear field is exact;
- **mismatch** — the offset between native pixel and L2eqa cell adds `|∇T| × offset` of
  variance; grows with the local gradient.

So: three-way σ for both arms in bins of local gradient magnitude.

**Design.** Proximity-masked headline rows (`PCC-matchups_natural_pcmask/`, D66 period),
cascade stages 1–4 and cool-skin as in §6.2. AMSR-E natural (`L2eqa_AMSR_E_SST`, pcmask) vs
nearest (`l2eqa_amsre_sst`, `matchups_v2`, row alignment checked every year), on the common
rows. `|∇T|` from the L2eqa MODIS 3×3 neighbourhood (centred differences over 20 km, °C/km) —
the tables carry no AMSR-E gradient. Five quantile bins. Iterative-3σ clip on each arm's own
A−M within each bin; unclipped also reported.

**Result** (2026-10-21, R2025b, `cornillon-laptop`; log `run_2026-10-21_2027.txt`; output
`~/Dropbox/Data/MODIS_L2/three-way-analysis/pcmask/gradient_binned_natural_vs_nearest.mat`).

| `|∇T|` bin (°C/km) | median | N | σ_A natural | σ_A nearest | Δσ_A | sd(nearest − natural) |
|---|---:|---:|---:|---:|---:|---:|
| all | | 2,508,403 | 0.3198 | 0.3233 | +1.09 % | 0.0395 |
| 0–0.0055 | 0.0036 | 501,466 | 0.3118 | 0.3155 | +1.18 % | 0.0346 |
| 0.0055–0.0090 | 0.0072 | 501,661 | 0.3123 | 0.3153 | +0.95 % | 0.0353 |
| 0.0090–0.0137 | 0.0111 | 501,707 | 0.3142 | 0.3173 | +0.98 % | 0.0371 |
| 0.0137–0.0218 | 0.0170 | 501,873 | 0.3190 | 0.3220 | +0.96 % | 0.0382 |
| > 0.0218 | 0.0310 | 501,696 | 0.3382 | 0.3428 | +1.37 % | 0.0500 |

σ_MODIS and σ_buoy differ between the arms by at most 0.0014 °C in any bin. Per year, Δσ_A
ranges +0.42 to +1.43 % in the lower four bins and +0.69 to +2.00 % in the top bin; the top
bin exceeds the mean of the lower four in 8 of 10 years.

**Reading.** About +1 % of the difference is flat across the lower four-fifths of the gradient
range, which is the averaging signature; an extra ≈ +0.4 % appears only in the steepest fifth,
which is where a mismatch term would show. Averaging dominates; mismatch is a small addition
at fronts.

**Caveats.** The gradient is MODIS's, at 20 km, and includes L2eqa MODIS noise, so the lower
bins are probably sorted partly by noise rather than by true gradient; the top bin is the
one most likely to be genuine structure. The pixel-to-cell offset is unmeasured
(`matchups_v2` has no native lat/lon), so the mismatch term cannot be scaled. The natural arm
here is on the common rows (2,508,403 before clipping), not the headline's own rows, so
σ_A 0.3198 is not the printed 0.321.

## Masked headline, natural vs nearest (for §5.2 and Table 3)

`lonfix_natural_vs_nearest_sigma([],[],'pcmask')` — the `nearest_vs_natural_lonfix` script
with a generation argument; on `pcmask` the nearest value is also dropped where
`l2eqa_amsre_proximity_mask` ≠ 1. Log `run_pcmask_natural_vs_nearest_2026-10-21_2039.txt`;
output `~/Dropbox/Data/MODIS_L2/three-way-analysis/pcmask/natural_vs_nearest_sigma_pcmask.mat`.

- **Check:** natural, own rows: 0.3206 / 0.2685 / 0.2323 °C, N 2,484,326 — the printed headline.
- **Nearest, own rows** (Table 3 column): 0.3233 / 0.2689 / 0.2316 °C, N 2,472,320.
- **Common rows:** σ_A 0.3198 → 0.3233, +1.09 % (0.0035 °C); per year +0.82 to +1.38 %;
  σ_M and σ_B change by at most 0.0010 °C in any year.
