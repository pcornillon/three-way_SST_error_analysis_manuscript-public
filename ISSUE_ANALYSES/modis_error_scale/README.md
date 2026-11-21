# `modis_error_scale`

**Functions used:** `ISSUE_ANALYSES/Matlab/modis_scale_sigma.m` (calls `matchup_source`,
`read_matchup_table`, `three_way_sigma`).

**Question.** §4 argues that the MODIS error is mostly atmospheric and so correlated between
pixels: averaging 1 km MODIS into L2eqa cells and over the AMSR-E footprint should reduce it much
less than 1/√n. Peter (P32): use our own buoy − 1 km MODIS values rather than literature numbers.

**Design.** Headline matchups (`pcmask`, post-clip filtered table, 2,484,311 rows with all three
MODIS values). Cool-skin correction as in the appendix script. No re-clip.

**Result** (2026-10-22, R2025b, `cornillon-laptop`; log `run_2026-10-22_2146.txt`). Median 55 valid 1 km pixels per
L2eqa cell (10th–90th percentile 10–99).

| MODIS | SD(M−B) °C | robust SD(M−B) °C | three-way σ_A | σ_M | σ_B |
|---|---:|---:|---:|---:|---:|
| 1 km pixel nearest buoy | 0.378 | 0.316 | 0.360 | 0.340 | 0.166 |
| L2eqa cell average | 0.351 | 0.296 | 0.351 | 0.300 | 0.183 |
| convolved | 0.355 | 0.311 | 0.321 | 0.269 | 0.232 |

σ_M falls 0.340 → 0.300 → 0.269 °C; for uncorrelated pixel errors 55 pixels would give ≈ 0.05.

**Caveat.** Each representation also changes the scale mismatch with the point buoy, and the
three-way inversion spreads that mismatch variance over all three σ (σ_B rises 0.166 → 0.232 as
MODIS is averaged). So the σ_M differences are not purely MODIS error; the gap from 1/√n is far
larger than this effect could explain.

## Unfiltered SD of MODIS minus buoy (P33, used in §4)

Peter: the three-way 1 km σ needs too much explaining; use SD(MODIS − buoy) on the matchups of
the selected buoy types with no other filtering. Rows: `pcmask` matchup files, D66 period,
platform types 2 and 3, finite buoy, 1 km and L2eqa MODIS; no cascade, no cool-skin correction,
no clip. Log `run_2026-10-22_2217_unfiltered.txt`.

- N 11,071,986; 1 km pixels per L2eqa cell: median 21 (10th–90th percentile 1–81).
- 1 km − buoy: mean −0.308, SD 0.533, robust SD 0.408 °C.
- L2eqa − buoy: mean −0.297, SD 0.518, robust SD 0.386 °C.
