# `selfcontained_matchups`

## Functions this issue uses

- `selfcontained_sidecars.m` — computes the three columns and replays the cloudbin selection
- `add_selfcontained_to_matchups.m` — writes them into the source files, verified, original kept

Task #80 (Peter, 2026-11-29, `LOG.md` P1157–P1162): make the ten source files of the current version
(`pcmask1c`, `~/Data/three-way/PCC-matchups_natural_pcmask/matchups_yyyy.parquet`) self-contained, so that
every table, figure and number can be built from them alone.

## The three new columns

| Column | Type | What it is |
|---|---|---|
| `conv_modis_sst_cs` | double, °C | `l2eqa_conv_modis_sst + 0.14 + 0.30·exp(−wind/3.7)`, the cool-skin correction (Donlon 2002) as the builders apply it; every row |
| `n3x3_nan` | uint8 | invalid cells in `l2eqa_modis_3x3`, 0–9 over all rows (0–8 in the cloudbin table, whose stage 3 requires a valid centre); 255 would mean the 3×3 is not nine values — no row has it |
| `in_cloudbin` | logical | the row is in the cloudbin table behind the cloud-edge figure (`fig:cloud_proximity`): the cascade without the 3×3 screen, one per satellite cell, then one per buoy per orbit within each `n3x3_nan` stratum |

With `cascade_stage` (8 = headline) this means: headline set = `cascade_stage == 8`; pre-clip table =
`cascade_stage` 7 or 8; cloud-edge table = `in_cloudbin`.

## Run (2026-11-30 UTC, `cornillon-laptop`, R2025b, by Claude)

- `run_2026-11-30_sidecars.txt`: the replayed cloudbin selection equals the cached `pcmask1c` cloudbin table
  row for row — 1,413,471 rows, keys, A, M, B and `n3x3_nan` (check 1); `conv_modis_sst_cs` on the 495,187
  `cascade_stage` 8 rows equals the cached filtered table (check 2). Sidecars `selfcontained_<yyyy>.parquet`
  in `~/Data/three-way/pcmask1c_derived/`.
- `run_2026-11-30_merge_laptop.txt`: all ten years written to `.new`, read back, the 60 original columns
  identical, then replaced; originals in the folder's `pre_selfcontained/`. The files now have 63 columns.

## Share copy (2026-12-02, `cornillon-laptop`, by Claude)

The share's ten 60-column files were moved to `/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/pre_selfcontained/`
and the ten 63-column laptop files copied in their place, each `cmp`-identical to the laptop file
(`~/Data/three-way/pcmask1c_derived/copy_share_selfcontained_2026-12-02.txt`). 2011 failed the first time, when
the share dropped mid-copy, and was redone at 01:39–01:48 UTC on 2026-12-03 over the partial file. Over the VPN
the copy ran at about 0.6–1.2 MB/s.
