# AMSR-E, MODIS and in-situ SST matchups, July 2002 – October 2011

Matchup tables behind

> Mazumder, A., P. Cornillon, B. Boussidi, G. Puggioni and C. Gentemann, *A Level-2 three-way error analysis of AMSR-E, MODIS, and
> in-situ sea surface temperature observations over the full AMSR-E record*, Remote Sensing,
> [[CITE: volume, article number, year, DOI of the paper]].

Please cite the paper and this data set (doi:10.5281/zenodo.24208338, which resolves to the latest version) if you use the tables.

Contact: Peter Cornillon (pcornillon@uri.edu), Arup Mazumder (arup.mazumder@uri.edu), Graduate
School of Oceanography, University of Rhode Island.
Licence: CC BY 4.0.

## In one line

To get the 495,187 matchups the paper's three-way analysis uses, keep the rows with
`cascade_stage == 8`. `example_headline.py` and `example_headline.m` do this and reproduce the
paper's estimates.

## What is here

| File | Contents |
|---|---|
| `matchups_2002.parquet` … `matchups_2011.parquet` | one table per calendar year, one row per buoy–AMSR-E–MODIS matchup, 63 columns |
| `columns.csv` | every column: type, units, meaning |
| `example_headline.py`, `example_headline.m` | read the tables, select the paper's matchups, solve the three-way system |
| `README.md` | this file |

| Year | Rows |
|---|---:|
| 2002 (July–December) | 1,606,530 |
| 2003 | 4,037,739 |
| 2004 | 4,707,858 |
| 2005 | 6,712,793 |
| 2006 | 8,200,749 |
| 2007 | 8,659,236 |
| 2008 | 10,469,430 |
| 2009 | 11,159,314 |
| 2010 | 12,272,871 |
| 2011 (January–October) | 9,345,437 |
| **Total** | **77,171,957** |

The paper analyses the nine complete years September 2002 – August 2011, 75,050,376 matchups (the
first row of its Table 1). The tables also hold the four months either side, July–August 2002 and
September–October 2011, which add 2,121,581 matchups and bring the total to 77,171,957.

The tables are Apache Parquet, about 16 GB in all. They read directly with `pandas.read_parquet`
(with `pyarrow` installed) in Python, `parquetread` in MATLAB, and `arrow::read_parquet` in R.
Reading only the columns you need (`columns=` / `SelectedVariableNames`) is much faster, because
the two 9×9 blocks make up most of each file.

## What a matchup is

Each row pairs one in-situ SST report with the satellite observations of one *Aqua* overpass:

- **In situ**: an iQuam v2.10 report of quality level 5, within 25 km and 3 h of the satellite
  observation. All platform types are included; the paper uses drifting buoys (`buoy_platform_type`
  2) and tropical moored buoys (3).
- **The 10 km grid (L2eqa)**: the URI MODIS orbit files provide, besides the 1 km fields, a grid of
  10 km × 10 km cells laid on each MODIS swath, with one axis along the nadir track. Each cell holds
  the average of the good 1 km MODIS pixels inside it. The grid follows the swath, so position
  across and along the swath is kept and no two overpasses are combined. A matchup is attached to
  a cell whose centre lies within 25 km of the in-situ report (median 4 km).
- **MODIS**: from the URI MR2019 Level-2 product, a reprocessing of NASA's R2019 MODIS *Aqua* SST
  with revised cloud and quality flags. Three versions are given: the 10 km cell average
  (`l2eqa_modis_sst`), the 10 km field convolved with the AMSR-E footprint
  (`l2eqa_conv_modis_sst`, the one the paper analyses), and two 9×9 blocks of 1 km pixels.
- **AMSR-E**: the Remote Sensing Systems (RSS) v7 SST, interpolated to the cell centre by
  natural-neighbour interpolation (`L2eqa_AMSR_E_SST`), with the RSS wind speed.

All times are UTC and all temperatures °C.

## The filter cascade: `cascade_stage`

The tables hold every matchup, not only the ones the paper uses. `cascade_stage` records the last
stage of the paper's filter cascade (Table 1 of the paper) that each matchup survived, so the set
remaining after any stage can be selected without repeating the filtering: `cascade_stage >= k`
gives the matchups that survived stage *k*.

| `cascade_stage` *k* | Stage | Survivors, Sep 2002 – Aug 2011 (the paper's Table 1) | Survivors, all ten tables | Rows with code *k* (Sep 2002 – Aug 2011) |
|---:|---|---:|---:|---:|
| 1 | all matchups | 75,050,376 | 77,171,957 | 31,036,026 |
| 2 | platform-type filter: drifting (2) and tropical moored (3) buoys kept | 44,014,350 | 45,076,005 | 36,479,763 |
| 3 | missing-data filter: buoy, AMSR-E and convolved MODIS SST and AMSR-E wind all present | 7,534,587 | 7,678,554 | 4,254,982 |
| 4 | 3×3 screen: all nine 10 km cells around the matchup hold a good MODIS pixel | 3,279,605 | 3,346,915 | 758,233 |
| 5 | diurnal-warming filter: not (local hour 10–16 and AMSR-E wind below 6 m/s) | 2,521,372 | 2,574,551 | 1,804,424 |
| 6 | one matchup per satellite cell: the in-situ report nearest in time (ties: nearest in distance) | 716,948 | 732,162 | 214,229 |
| 7 | one matchup per buoy per orbit: per `buoy_id` and orbit, the report nearest in time | 502,719 | 513,598 | 7,532 |
| 8 | iterative 3σ clip of AMSR-E minus cool-skin-corrected MODIS: **the paper's matchups** | 495,187 | 505,891 | 495,187 |

The survivor columns count the rows with a code of *k* or more (for all ten tables, of
`cascade_stage % 10`); the last column counts the rows that survived stage *k* and were removed by
stage *k* + 1, and sums to 75,050,376.

**Matchups outside September 2002 – August 2011.** The paper analyses the nine complete years
September 2002 – August 2011. The tables also hold July–August 2002 and September–October 2011.
Those 2,121,581 matchups went through the same filters, as a set of their own, and carry the code
plus 10 (11–18; 10,704 have code 18). The clip used for them is the final one of the paper's set
(mean −0.0267 °C, standard deviation 0.4164 °C of AMSR-E minus corrected MODIS), not a clip of their
own. To use the whole record in the tables, July 2002 – October 2011, take `cascade_stage % 10 == 8` (505,891 matchups).

## Natural- or nearest-neighbour AMSR-E

The paper's AMSR-E field, `L2eqa_AMSR_E_SST`, is interpolated to the 10 km cell centre by natural
neighbour, which slightly smooths it. `L2eqa_AMSR_E_SST_nearest` holds instead the unaltered RSS
sample nearest the cell centre, masked the same way, and `cascade_stage_nearest` is the filter
cascade run with it. Using it in place of the natural-neighbour field (select
`cascade_stage_nearest == 8`) gives the paper's "Nearest" estimates: N = 494,099,
`σ̂` = 0.320, 0.270 and 0.232 °C for AMSR-E, MODIS and the buoys.

## The cloud-edge matchups: `in_cloudbin`

The paper's figure of σ against nearby cloud uses a different set from the 495,187: the filter cascade
run without the 3×3 screen (stage 4), so that matchups next to cloud are kept (the matched cell itself
must still hold a convolved MODIS value), and without the 3σ clip; the one-per-satellite-cell selection
(stage 6) is made over all of them, and the one-per-buoy-per-orbit selection (stage 7) within each
class of `n3x3_nan`, the number of invalid cells in the 3×3 neighbourhood. `in_cloudbin` marks these 1,413,471
matchups (all within September 2002 – August 2011); group them by `n3x3_nan` to reproduce the figure.

## Version history

- **1.1** (December 2026): seven columns added, so that every table, figure and number of the paper can
  be built from the tables alone: `conv_modis_sst_cs`, `n3x3_nan`, `in_cloudbin`, and four AMSR-E
  atmospheric columns, `l2eqa_amsre_water_vapor`, `l2eqa_amsre_cloud_liquid_water`,
  `l2eqa_amsre_vapor_correction` and `l2eqa_amsre_vapor_correction_nearest`. No existing column or
  row changed; the results of version 1.0 are reproduced exactly.
- **1.0** (November 2026): first release, 56 columns.

## Things to know before using the tables

- **Cool skin.** MODIS gives a skin temperature, AMSR-E a sub-skin one. The paper puts MODIS on the
  sub-skin scale by subtracting ΔT = −0.14 − 0.30 exp(−W/3.7) °C, with W the AMSR-E wind speed in
  m/s (Donlon et al. 2002): `M = l2eqa_conv_modis_sst − ΔT`. `conv_modis_sst_cs` holds the corrected
  value, computed this way for every row; `l2eqa_conv_modis_sst` is the uncorrected one.
- **The AMSR-E vapour correction is not used by the paper.** `l2eqa_amsre_vapor_correction` (and
  `…_nearest`) is the low-vapour correction of Gentemann (2014, Eqs. 2–3), to be added to
  `L2eqa_AMSR_E_SST` (or `…_nearest`) by a user who wants it; the paper's estimates use the RSS v7 SST
  without it. The vapour, cloud-water and correction columns are NaN where AMSR-E has no value at the
  cell (about 36 million rows).
- **Masked AMSR-E values.** `L2eqa_AMSR_E_SST` and `l2eqa_amsre_wind_speed` are NaN unless every RSS
  sample used in the interpolation has proximity confidence 4 (good); `l2eqa_amsre_proximity_mask`
  is 1 where that holds. Rows were kept regardless, so require a finite value.
- **Longitudes.** `l2eqa_lon`, `l2eqa_lon_c1` and `l2eqa_lon_c3` are not wrapped into
  [−180°, 180°); values below −180° occur. Wrap them before computing distances.
- **The 3×3 neighbourhood** (`l2eqa_modis_3x3`, `_std_3x3`, `_num_3x3`) is stored column-major
  with the across-track index varying fastest; element 5 (1-based) is the matched cell. A cell with
  a pixel count of 0 is fully cloud-flagged. A cell counts as valid if any one of its 1 km pixels is
  good, so cells passing the 3×3 screen are not necessarily cloud-free.
- **The 9×9 blocks of 1 km SST** are centred on the good 1 km pixel nearest the in-situ report, not
  on the report itself; the search reaches 50 km. `regridded_dist_km` and `SST_In_dist_km` give the
  distance from the report to the centre pixel; select on them to get blocks on the report. They
  are stored column-major; element 41 (1-based) is the centre. Where no good pixel was found the
  block is NaN.
- **Indices** (`l2eqa_row`, `l2eqa_col`, `native_row`, …) are 0-based. `native_row` and `native_col`
  index the AMSR-E swath grid, not the MODIS swath.
- **Day and night.** `is_day` is local solar hour in [6, 18). On *Aqua* this separates the
  ascending (day) from the descending (night) passes.
- **iQuam quality.** Only quality-level-5 reports were matched, so there is no quality column.

## Reproducing the paper's estimates

`example_headline.py` (Python, pandas + pyarrow) and `example_headline.m` (MATLAB) select
`cascade_stage == 8`, apply the cool-skin correction and solve the three-way system under the
assumption of uncorrelated errors. Both print

```
N = 495187
sigma AMSR-E 0.317, MODIS 0.270, buoy 0.233 degC
bounds AMSR-E [0.241, 0.393], MODIS [0.175, 0.356], buoy [0, 0.310] degC
```

The bounds hold whatever the correlation between the AMSR-E and MODIS errors (see the paper,
Section 6.2). The buoy value and its
bound include the mismatch between a point measurement and the AMSR-E footprint.

## Sources

- AMSR-E: Remote Sensing Systems, AMSR-E v7 Level-2 ocean products.
- MODIS: URI MR2019 Level-2 SST (Cornillon et al., [[CITE: improved_MODIS_SST reference]]),
  derived from NASA OBPG MODIS *Aqua* R2019.
- In situ: NOAA/NESDIS/STAR iQuam v2.10 (Xu and Ignatov 2014),
  https://www.star.nesdis.noaa.gov/pub/sod/sst/iquam/v2.10/.
