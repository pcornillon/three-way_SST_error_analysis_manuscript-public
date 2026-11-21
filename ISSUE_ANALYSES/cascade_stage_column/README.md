# Cascade-stage column in the matchup tables (Task #72)

**Functions:** `ISSUE_ANALYSES/Matlab/cascade_stage_codes.m`, `ISSUE_ANALYSES/Matlab/add_cascade_stage_to_matchups.m`;
they call `matchup_source`, `one_per_satellite_cell` and `one_per_buoy_per_orbit`.

Peter, 2026-11-12 (`LOG.md` P911–P912): the value of the matchup dataset is the filtering, but
the published tables are the full set, so give every row a code saying how far through the
cascade of Table 1 (`tab:filter_cascade`) it got.

## Codes

| code | the row was… |
|---:|---|
| 1 | removed by the platform-type filter |
| 2 | removed by the missing-data filter (SSTs and AMSR-E wind speed) |
| 3 | removed by the 3×3 all-valid MODIS screen |
| 4 | removed by the diurnal-warming filter |
| 5 | removed by one matchup per satellite cell |
| 6 | removed by one matchup per buoy per orbit |
| 7 | removed by the iterative 3σ clip |
| 8 | kept: the headline set |
| 11–18 | the same, for rows outside September 2002 – August 2011 |

Rows outside the analysis period (July–August 2002, September–October 2011) go through the same
filters as a set of their own. The one-per selections are made within each set; the
out-of-period clip uses the final limits of the headline clip (mean −0.026664, SD 0.416432 °C of
A − M_cs, rows kept where |A − M_cs − mean| < 3 SD), not a clip of its own.

## Result (run 2026-11-12, MATLAB R2025b; log in the session scratchpad)

`cascade_stage_codes()` — counts per code:

| code | rows | code | rows |
|---:|---:|---:|---:|
| 1 | 31,036,026 | 11 | 1,059,926 |
| 2 | 36,479,763 | 12 | 917,688 |
| 3 | 4,254,982 | 13 | 76,657 |
| 4 | 758,233 | 14 | 14,131 |
| 5 | 1,804,424 | 15 | 37,965 |
| 6 | 214,229 | 16 | 4,335 |
| 7 | 7,532 | 17 | 175 |
| 8 | 495,187 | 18 | 10,704 |

Checks: the cascade implied by codes 1–8 reproduces every row of Table 1 exactly (75,050,376 →
44,014,350 → 7,534,587 → 3,279,605 → 2,521,372 → 716,948 → 502,719 → 495,187), and the code-8 rows
are exactly the rows of `matchups_filtered_pcmask1c.parquet` (key: orbit, cell, buoy time, buoy SST).
Outside the period: 2,121,581 → 1,061,655 → 143,967 → 67,310 → 53,179 → 15,214 → 10,879 → 10,704.

The codes are in `~/Data/three-way/pcmask1c_derived/cascade_stage_<yyyy>.parquet` (row, cascade_stage)
and, after `add_cascade_stage_to_matchups()`, as the column `cascade_stage` (uint8) of every
`~/Data/three-way/PCC-matchups_natural_pcmask/matchups_<yyyy>.parquet`; the files as they were are
in that folder's `pre_cascade_stage/`.

Copied to `/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/` on 2026-11-12 (file sizes equal to the
local copies, byte for byte; contents not checksummed); the share's previous files are in its `pre_cascade_stage/`.

## The nearest-neighbour columns (Task #74)

Functions: `nearest_amsre_sidecars.m`, `cascade_stage_codes.m` (`'Nearest', true`),
`add_nearest_to_matchups.m`.

`L2eqa_AMSR_E_SST_nearest` (double) and `cascade_stage_nearest` (uint8) are in every
`~/Data/three-way/PCC-matchups_natural_pcmask/matchups_<yyyy>.parquet`, each file read back and
its original columns compared before replacement; the files as they were are in that folder's
`pre_nearest/`. Code 8 of `cascade_stage_nearest` gives Table 2's Nearest column: N 494,099,
σ̂ 0.3202 / 0.2704 / 0.2322 °C.

Copied to `/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/` on 2026-11-13 (file sizes equal
to the local copies for all ten years; contents not checksummed); the share's previous files are in
its `pre_nearest/`.
