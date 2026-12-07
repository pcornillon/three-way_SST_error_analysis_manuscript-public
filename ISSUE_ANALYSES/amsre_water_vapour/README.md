# `amsre_water_vapour`

**Functions:** `ISSUE_ANALYSES/Matlab/extract_amsre_vapor.m` (uses `matchup_source`); Task #79's
`amsre_buoy_by_vapor_clw.m`, `plot_sigma_by_vapor_clw.m`, `plot_sigma_by_vapor_lat.m`, `plot_sigma_vapor_lat_image.m`, `plot_sigma_wind_vapor_lat.m`, `modis_buoy_by_vapor_clw.m`, `clw_unrounded.m`.

**Question (Brahim's review, Peter 2026-11-21, `LOG.md` P1107, Task #75):** is the Gentemann (2014)
low-vapour correction of AMSR-E v7 SST applied? Does the three-way σ differ between dry and moist
atmospheres?

## Is the correction applied? (D99)

- **RSS:** no indication that it is. Read on 2026-11-21: remss.com `/missions/amsr/`,
  `/measurements/sea-surface-temperature`, `/support/faq/`, `/support/publications/` and the
  journal-publications list. None mentions a v7.2 change or a vapour correction to AMSR-E SST; the
  SST page lists AMSR-E as "V7". NSIDC, to which RSS points for the AMSR-E data description, was not read.
- **Gentemann (2014), p. 2593** (read from the PDF on images.remss.com): "we examined the AMSR-E v7
  processing software and found a small software coding error. A posthoc SST correction used to
  reduce an SST dependence on water vapor was not applied correctly." Her replacement, with vapour
  the RSS v7 columnar water vapour in mm:

  ```
  SST_v7a = SST_v7 + (0.7/64) (8 - vapor)^2                                   10 <= vapor < 12 mm   (2)
  SST_v7a = SST_v7 + (0.7/64) (8 - vapor)^2 - (1.15/10^1.52) (10 - vapor)^1.52      vapor < 10 mm   (3)
  ```

  "It is recommended that all AMSR-E v7 users apply this correction prior to performing any
  analysis." Vapour below 12 mm was 10.5 % of her collocations, and she reports the correction has
  "only a small impact on the overall errors".
- **This project:** not applied; no vapour field is in the matchup files.

## What is computed (Peter, 2026-11-22, `LOG.md` P1108; D100)

Four columns go into every per-year file of the generation-pcmask source (as `buoy_id`,
`cascade_stage` and the nearest-neighbour SST did), the originals kept in `pre_vapor/`:

| Column | Units | What it is |
|---|---|---|
| `l2eqa_amsre_water_vapor` | mm | stored `L2eqa_AMSR_E_water_vapor` at the matchup cell |
| `l2eqa_amsre_cloud_liquid_water` | mm | stored `L2eqa_AMSR_E_cloud_liquid_water` at the cell |
| `l2eqa_amsre_vapor_correction` | °C | Eqs. 2–3 on the native AMSR-E samples, then natural-neighbour regridded to the cell; **add** to `L2eqa_AMSR_E_SST` |
| `l2eqa_amsre_vapor_correction_nearest` | °C | the correction of the native sample nearest the cell; **add** to `L2eqa_AMSR_E_SST_nearest` |

The correction is regridded rather than computed from the regridded vapour because it is
nonlinear in vapour (and discontinuous at 12 mm, as published: +0.175 °C just below, 0 at and above).
The regrid repeats `MODIS_L2` `fix_amsre_lon_and_regrid.m` (Task #14, step 3) on the stored,
longitude-fixed `AMSR_E_lon`/`lat`, but is evaluated only at the matchup cells. The orbit `.nc4`
files are not written to.

Functions: `extract_amsre_vapor.m` (per year, parallel over orbits, writes the sidecar
`amsre_vapor_<yyyy>.parquet` in `matchup_source('pcmask1c').outDir`), `gentemann_vapor_correction.m`,
`add_vapor_to_matchups.m` (merges the sidecars, verifies every original column, moves the original to
`pre_vapor/`).

**Checks built in.** The same interpolant re-creates the stored `L2eqa_AMSR_E_SST` and
`L2eqa_AMSR_E_water_vapor` at the matchup cells; a year is refused if either differs by more than half
a storage step (0.0025 °C, 0.15 mm; scale factors 0.005 and 0.3). The nearest-sample SST is compared
with `L2eqa_AMSR_E_SST_nearest` and the agreement reported (not a refusal test; that column predates
the longitude fix).

**Tests, 2026-11-22, laptop, share over SMB, 2005** (run by Claude, R2025b):

- 10 orbits serial: 5.3 s per orbit; 3,423 cells compared, max difference SST 0.0025 °C, vapour
  0.15 mm (half a step each); correction non-zero in 13.8 % of rows, range −0.440 to +0.149 °C;
  nearest check 96.4 % of 2,370 comparable rows.
- 20 orbits, 4 workers: 2.66 s per orbit wall; same checks (7,163 cells; nearest 96.3 %).
- Earlier (2026-11-21) vapour-only version: 2.98 s per orbit.

Not timed on `satdat1`.

## Run on satdat1 (2026-11-23, session `b8c3a886`, R2025b maci64, 10 workers)

**Gate (D99).** The RSS L2P files carry no sign of the Gentemann correction:
`20050101-amsre-remss-l2p-l2b_v07_r14167.dat-v01.nc` has `product_version = "v7"`,
`creation_date = "2012-02-27"`, `history = "none"`, `comment = "none"`, and no attribute or variable
text naming "v7a", a vapour correction or Gentemann; the first files of 2002, 2008 and 2011 are also
"v7", created 2012-02-09, 2012-02-10 and 2012-03-06, before Gentemann (2014).

**Extraction.** The run was split with `cornillon-laptop`: `satdat1` did 2002–2005 and, after the
laptop lost the share during 2009, reran 2008–2009; the laptop did 2006–2007 and 2010–2011 (its numbers
are its own section). Matchups read from the share,
`/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/`; logs
`run_2026-11-23_extract_amsre_vapor_satdat1.txt` (2002–2005) and `run_vapor_0809.txt` (2008–2009).

| Year | Rows | Orbits | Failed | Max ΔSST (°C) | Max Δvapour (mm) | Correction ≠ 0 | Range (°C) | Nearest check | s/orbit | Run |
|---|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| 2002 | 1,606,530 | 2,309 | 0 | 0.0025 | 0.15 | 10.5 % | −0.448 to 0.150 | 95.05 % | 2.21 | 84.9 min |
| 2003 | 4,037,739 | 5,023 | 0 | 0.0025 | 0.15 | 13.8 % | −0.448 to 0.150 | 94.63 % | 2.21 | 185.3 min |
| 2004 | 4,707,858 | 5,149 | 0 | 0.0025 | 0.15 | 13.2 % | −0.449 to 0.150 | 94.85 % | 2.21 | 189.6 min |
| 2005 | 6,712,793 | 5,145 | 0 | 0.0025 | 0.15 | 11.6 % | −0.448 to 0.150 | 95.29 % | 2.22 | 190.8 min |
| 2008 | 10,469,430 | 5,197 | 0 | 0.0025 | 0.15 | 17.3 % | −0.448 to 0.150 | 92.57 % | 2.23 | 193.4 min |
| 2009 | 11,159,314 | 5,185 | 0 | 0.0025 | 0.15 | 14.6 % | −0.450 to 0.150 | 93.08 % | 2.15 | 186.0 min |

"Correction ≠ 0" is the share of all rows (rows without AMSR-E SST have a NaN correction). The
maxima equal the half-storage-step limits in every year, so none was refused. Timing: a second
10-worker job beside the first raised combined throughput by at most 15 % (4.14 s/orbit concurrent
against 2.38 alone, 2008, 40 orbits), consistent with reads from the share being the limit (not measured).

**Merge.** `add_vapor_to_matchups('Dir',<share folder>,'CodeDir',<share folder>/amsre_vapor_sidecars)`,
2026-11-23 19:07–20:28 UTC (`run_2026-11-23_add_vapor_to_matchups_satdat1.txt`): all ten years
"verified (56 original columns identical) and replaced", 1.7–12.9 min per year. Afterwards every file
has 60 columns, the four new ones included, and the row count of its `pre_vapor/` original
(`verify_2026-11-23_add_vapor_satdat1.txt`). The ten sidecars and the hand-off record are in
`amsre_vapor_sidecars/` on the share, whose `README.md` ends `PROCESSING FINISHED 2026-11-23 20:28 UTC`.

## Run on cornillon-laptop (2026-11-23, session `bd26b9f1`, R2025b maca64, 11 workers)

**Extraction.** 2006, 2007, 2010 and 2011, from the laptop's local matchup copies; log
`~/Data/three-way/pcmask1c_derived/run_vapor_laptop.txt`. The first pass (02:35–07:49 UTC) ran
2011, 2010, 2009, 2008, 2007, 2006 in that order. It lost the share partway through 2009 (2,287 of 5,185
orbits failed with HDF and "unknown file format" errors), and every orbit of 2008, 2007 and 2006 then
failed; 2008–2009 were redone on `satdat1` (previous section), and 2006 and 2007 were rerun on the
laptop (12:50–15:09 and 15:09–17:24 UTC). The table uses those reruns.

| Year | Rows | Orbits | Failed | Max ΔSST (°C) | Max Δvapour (mm) | Correction ≠ 0 | Range (°C) | Nearest check | s/orbit | Run |
|---|---:|---:|---:|---:|---:|---:|---|---:|---:|---:|
| 2006 | 8,200,749 | 5,140 | 0 | 0.0025 | 0.15 | 12.5 % | −0.446 to 0.150 | 95.18 % | 1.62 | 138.7 min |
| 2007 | 8,659,236 | 5,140 | 0 | 0.0025 | 0.15 | 15.0 % | −0.450 to 0.150 | 94.13 % | 1.57 | 134.6 min |
| 2010 | 12,272,871 | 5,075 | 0 | 0.0025 | 0.15 | 14.4 % | −0.449 to 0.150 | 93.41 % | 1.52 | 129.0 min |
| 2011 | 9,345,437 | 4,023 | 226 | 0.0025 | 0.15 | 12.2 % | −0.449 to 0.150 | 94.02 % | 1.46 | 97.8 min |

**2011's 226 failed orbits are 2011-10-05 to 2011-10-20 UTC**, after the AMSR-E record ends;
every one fails with "no AMSR-E". They hold 551,503 rows, and in the merged file every one of them has
a NaN correction and a NaN `L2eqa_AMSR_E_SST` (checked 2026-11-23). The log's own percentage, 13.0 %,
is of the 8,793,934 rows on the processed orbits; the table's 12.2 % is of all rows, as for the
other years. The laptop's s/orbit is lower than `satdat1`'s because it read local copies, not the share.

**Refresh (2026-11-23 23:21–23:30 UTC).** The ten merged files were copied from the share into
`~/Data/three-way/PCC-matchups_natural_pcmask/`, each verified byte-identical with `cmp` (2002 in the
previous session, 2003–2011 in this one); the originals are in that folder's `pre_vapor/`. `parquetinfo`
confirms all ten have 60 columns (56 before), the four new ones included, and the row count of their
`pre_vapor/` original.

## Size of the correction (2026-11-23, `LOG.md` P1149)

`plot_vapor_correction_hist.m` → `vapor_correction_hist.pdf` (log-scale counts, 0.005 K bins), from the
ten refreshed local matchup files. The correction is **added** to `L2eqa_AMSR_E_SST`.

| Set | N | Non-zero | Mean (K) | Mean of non-zero (K) | sd (K) | Range (K) | \|c\| > 0.1 K |
|---|---:|---:|---:|---:|---:|---|---:|
| headline (`cascade_stage` 8, uncorrected SST) | 495,187 | 9.9 % | −0.0055 | −0.056 | 0.047 | −0.436 to 0.150 | 4.8 % |
| every row with an AMSR-E SST | 20,210,945 | 28.3 % | −0.0254 | −0.090 | 0.091 | −0.448 to 0.150 | 15.4 % |

Headline-set percentiles (0.1, 1, 5, 50, 95, 99, 99.9 %): −0.372, −0.261, −0.024, 0, 0, 0.107, 0.147 K.
Every row with an AMSR-E SST has a correction, in the natural and the nearest column alike (0 NaN of
20,210,945 and of 19,607,539), so applying it loses no matchup. The correction is also non-NaN on
20,972,139 rows whose AMSR-E SST is masked; those are left out above.

The maximum, 0.150 K, is below the formula's 0.175 K just under 12 mm because vapour is stored in
0.3 mm steps: the largest stored value below 12 mm is 11.7 mm, where Eq. 2 gives 0.150 K. The comb in
the histogram is presumably the same quantization (not checked).

**Where it acts — headline set, by 10° latitude band of the buoy:**

| Band | N | Non-zero | Mean (K) | Median vapour (mm) |
|---|---:|---:|---:|---:|
| 70–60°S | 594 | 98.1 % | −0.166 | 6.9 |
| 60–50°S | 10,707 | 91.4 % | −0.114 | 7.8 |
| 50–40°S | 24,145 | 56.2 % | −0.026 | 11.4 |
| 40–30°S | 45,498 | 11.0 % | +0.004 | 18.9 |
| 30°S–30°N | 336,075 | 0.0–2.1 % | ≤ 0.0011 | 24.3–41.1 |
| 30–40°N | 49,823 | 7.2 % | 0.0000 | 26.1 |
| 40–50°N | 16,981 | 34.7 % | −0.021 | 15.3 |
| 50–60°N | 5,882 | 62.8 % | −0.048 | 10.5 |
| 60–70°N | 3,247 | 70.3 % | −0.073 | 9.6 |

In short, the correction cools AMSR-E SST poleward of about 40°, by around 0.1 K on average south
of 50°S, and leaves the tropics and subtropics untouched. The headline set has a third of the non-zero
share of the full set (9.9 % against 28.3 %). The cascade's effect on that share has not been broken
down. How much any σ changes is unmeasured; that is Task #78.

## Still to do

- ~~The extraction and merge on `satdat1`~~ — done 2026-11-23 (above).
- ~~Refresh the laptop copies of the matchup files from the share~~ — done 2026-11-23 (above).
- Rerun the cascade, clip and three-way with `L2eqa_AMSR_E_SST + l2eqa_amsre_vapor_correction`.
- σ by vapour within buoy-SST bins (Brahim's question).

## Task #79: AMSR-E − buoy and the three-way σ against vapour and cloud water (2026-11-29)

Functions: `amsre_buoy_by_vapor_clw.m`, `plot_sigma_by_vapor_clw.m`, `plot_sigma_by_vapor_lat.m`, `plot_sigma_vapor_lat_image.m`, `plot_sigma_wind_vapor_lat.m`. Current version (`pcmask1c`), uncorrected
AMSR-E SST.

**AMSR-E − buoy, every row with an AMSR-E and a buoy SST** (20,210,945, all cascade stages;
`run_2026-11-29_amsre_buoy_by_vapor_clw.txt`, `amsre_buoy_by_vapor.pdf`). Ten vapour groups, 1.85–2.08 M rows
each (ties at the 0.3 mm step): mean A−B +0.210 K at 0.6–6.9 mm, +0.065 at 7.2–9.6, −0.050 at 9.9–12.3, and
−0.003 to +0.005 K in the seven groups above 12.6 mm; sd falls from 0.63 to 0.41 K. The headline set's
driest class was only +0.09 K (`../vapor_corrected_regeneration/`), so most of the warm low-vapour bias is in
matchups the cascade removes.

**Cloud liquid water** (`clw_histogram.pdf`). Stored in 0.01 mm steps: 37 values, −0.05 to 0.31 mm, on all but
35,817 of the AMSR-E rows (1,800 headline). Half the headline set is at exactly 0 or 0.01 mm; almost none above
0.1 mm. Negative values are common (11 % of all rows, 22 % of the headline set). Mean A−B per value runs from
about +0.03 K near 0.01 mm to about −0.05 K at 0.2–0.3 mm.

**Where the values come from.** Both are the `L2eqa_AMSR_E_water_vapor` and `L2eqa_AMSR_E_cloud_liquid_water`
fields of the URI orbit files: natural-neighbour regridded from the native AMSR-E samples by `MODIS_L2` Task #14,
then stored with a scale factor (vapour 0.3 mm, from the method check above; cloud water 0.01 mm, inferred from
the values — the attribute was not read). Not RSS's own values, and not nearest-neighbour.

**Three-way σ by vapour, headline set** (`run_2026-11-29_sigma_by_vapor.txt`, `sigma_by_vapor.pdf`). The source
files' `cascade_stage` 8 rows reproduce the headline σ exactly (0.317 / 0.270 / 0.233 K). Ten groups of
46,927–52,077 matchups; bootstrap SDs (whole orbits) ≤ 0.0024 K:

| Vapour (mm) | σ AMSR-E | σ MODIS | σ buoy |
|---|---:|---:|---:|
| 1.5–12.0 | 0.423 | 0.206 | 0.322 |
| 12.3–17.1 | 0.377 | 0.203 | 0.311 |
| 17.4–21.3 | 0.338 | 0.219 | 0.269 |
| 21.6–25.2 | 0.313 | 0.227 | 0.231 |
| 25.5–28.8 | 0.300 | 0.235 | 0.203 |
| 29.1–32.1 | 0.292 | 0.251 | 0.190 |
| 32.4–35.4 | 0.285 | 0.276 | 0.187 |
| 35.7–39.6 | 0.277 | 0.301 | 0.182 |
| 39.9–45.0 | 0.269 | 0.328 | 0.184 |
| 45.3–70.5 | 0.263 | 0.349 | 0.193 |

Vapour follows SST and latitude closely, so these curves are not yet separable from the latitude and SST
dependence already in the paper (the reason #75 item 2 asked for vapour within buoy-SST bins).

**Three-way σ by vapour within latitude bands** (Peter, 2026-11-29, `LOG.md` P1163; `plot_sigma_by_vapor_lat.m`,
`run_2026-11-29_sigma_by_vapor_lat.txt`, `sigma_by_vapor_lat.pdf`). The ten vapour groups above, each split into
eight 15° bands from 60°S to 60°N (centres −52.5 … 52.5°; Peter wrote "10 degree", but his first centre, his
7.5°N band and his eight lines need 15°). 6,078 headline matchups lie outside ±60° and are left out; cells with
fewer than 200 matchups are not solved; no bootstrap. Panel (a) moves each band's three curves by one constant,
σ_buoy of the 0–15°N band minus σ_buoy of the band (each over the whole band): 0 at 7.5°N, +0.025 K at −7.5°,
−0.05 to −0.15 K elsewhere. Panel (b) is unmoved.

Within every band the trends of the pooled curves survive (unmoved values, driest to wettest solved group):

| Band centre | σ AMSR-E | σ MODIS | σ buoy |
|---|---|---|---|
| −37.5° | 0.412 → 0.314 | 0.171 → 0.278 | 0.330 → 0.276 |
| −22.5° | 0.351 → 0.263 | 0.173 → 0.323 | 0.252 → 0.202 |
| 7.5° | 0.297 → 0.260 | 0.294 → 0.357 | 0.139 → 0.176 |
| 22.5° | 0.348 → 0.265 | 0.292 → 0.334 (dips to 0.240) | 0.324 → 0.235 |
| 37.5° | 0.442 → 0.306 | 0.234 → 0.316 | 0.420 → 0.280 |

So σ_AMSR-E falls and σ_MODIS rises with vapour at fixed latitude, not only across latitudes; the AMSR-E fall
is smallest in the tropics. Within a 15° band vapour still varies with SST and season, so this does not yet
separate vapour from SST.

**Hemispheres pooled** (Peter, 2026-11-29, `LOG.md` P1164; `plot_sigma_by_vapor_lat('Fold',true)`,
`run_2026-11-29_sigma_by_vapor_lat_folded.txt`, `sigma_by_vapor_lat_folded.pdf`). The same, with 0–15°, 15–30°,
30–45° and 45–60° N and S pooled: four curves per instrument, solid, dashed, dotted, dash-dot from the equator
out; panel (a) moves each band to the 0–15° band's σ_buoy (shifts 0, −0.078, −0.158, −0.150 K). Unmoved, driest to
wettest solved group: σ_AMSR-E 0.329 → 0.255 (0–15°), 0.350 → 0.265, 0.424 → 0.305, 0.428 → 0.383 (45–60°, to
27 mm); σ_MODIS 0.225 → 0.352 (0–15°, from 23 mm; its 14.7 mm point, 0.368, rests on 322 matchups), 0.250 → 0.335
with a dip to 0.215, 0.200 → 0.318, 0.192 → 0.266; σ_buoy rises in 0–15° (0.118 → 0.167 from 23 mm) and falls
at 30–45° (0.365 → 0.281).

**Images on a vapour × latitude grid** (P1164; `plot_sigma_vapor_lat_image.m`,
`run_2026-11-29_sigma_vapor_lat_image.txt`, `sigma_vapor_lat_image.pdf`). 3 mm × 5° cells from 60°S to 60°N, σ
where N ≥ 200 (268 cells, 482,503 matchups), one colour scale 0.1–0.5 K for all three, count per cell in panel
(d). Over the solved cells σ_AMSR-E runs 0.222–0.475 K, σ_MODIS 0.063–0.425, σ_buoy 0.089–0.589 (the extremes
saturate the scale). No bootstrap: cells near N = 200 are noisy.

**σ against wind, vapour and latitude, one figure** (Peter, 2026-11-30, `LOG.md` P1170;
`plot_sigma_wind_vapor_lat.m`, `run_2026-11-30_sigma_wind_vapor_lat.txt`, `sigma_wind_vapor_lat.pdf`). Headline
set; (a) ten equal-count groups of AMSR-E wind (counts 40,846–59,340, ties at the 0.2 m/s step), (b) the ten
vapour groups above, (c) 5° bands from 60°S to 60°N (2,506–36,719 matchups; 6,078 outside ±60°); bootstrap SDs
(whole orbits) ≤ 0.002 K in (a) and (b), ≤ 0.009 K in (c).

- Wind: σ_AMSR-E 0.305 at 2.4 m/s, lowest 0.272 at 4.2, then rising to 0.393 at 10.6 m/s; σ_MODIS falls from
  0.292 to 0.227; σ_buoy 0.216–0.242, then 0.280 in the windiest group.
- Latitude: σ_AMSR-E 0.26–0.27 K from 15°S to 25°N, 0.41–0.43 K poleward of 40°; σ_MODIS lowest at 40–45°S
  (0.171) and highest at 0–5°N (0.331); σ_buoy 0.130 at 5–10°S, with peaks at 40–45°S (0.357) and 40–45°N (0.395).
- North and south pooled (P1171; `plot_sigma_wind_vapor_lat('FoldLat',true)`, `sigma_wind_vapor_lat_folded.pdf`,
  `run_2026-11-30_sigma_wind_vapor_lat_folded.txt`; matchups pooled, not σ averaged): σ_AMSR-E 0.265–0.274 K
  equatorward of 20°, rising to 0.417–0.425 K poleward of 40°; σ_MODIS 0.307 K at 0–5° falling to 0.206–0.218 K
  poleward of 40°; σ_buoy 0.145 K at 0–10°, peaking at 0.373 K at 40–45°, then 0.265 K at 55–60°.

**Three-way σ by cloud water, one group per stored value** (Peter, P1163; `plot_sigma_by_vapor_clw('Var','clw',
'PerValue',true)`, `run_2026-11-29_sigma_by_clw.txt`, `sigma_by_clw_per_value.pdf`, lower panel the count per
value). 493,387 headline matchups have cloud water; 18 values from −0.04 to 0.13 mm have at least 100 and are
solved (bootstrap SDs ≤ 0.002 K from −0.02 to 0.03 mm, 0.02–0.04 K above 0.10 mm):

| Cloud water (mm) | N | σ AMSR-E | σ MODIS | σ buoy |
|---|---:|---:|---:|---:|
| −0.03 | 6,950 | 0.352 | 0.334 | 0.276 |
| −0.01 | 73,112 | 0.351 | 0.265 | 0.259 |
| 0.00 | 122,282 | 0.330 | 0.254 | 0.243 |
| 0.01 | 122,918 | 0.308 | 0.247 | 0.222 |
| 0.02 | 78,075 | 0.292 | 0.251 | 0.200 |
| 0.04 | 13,956 | 0.281 | 0.258 | 0.183 |
| 0.06 | 2,616 | 0.271 | 0.278 | 0.188 |
| 0.10 | 349 | 0.252 | 0.298 | 0.227 |

σ_AMSR-E falls steadily as cloud water rises; σ_MODIS is lowest at 0–0.02 mm and rises on both sides; σ_buoy is
lowest at 0.04 mm. Negative cloud water (no cloud, retrieval noise) has the largest σ_AMSR-E and σ_buoy. Not
tested: how far this is again latitude (cloud water and vapour are both low at high latitude).

**MODIS − buoy by vapour and cloud water** (2026-12-02, `modis_buoy_by_vapor_clw.m`,
`run_2026-12-02_modis_buoy_by_vapor_clw.txt`, `modis_buoy_by_vapor_clw.pdf`). Every row of the ten files with a
cool-skin-corrected convolved MODIS SST (`conv_modis_sst_cs`) and a buoy SST, all cascade stages: 9,290,447
rows, every one of which also has an AMSR-E SST; mean M−B −0.048 K, sd 0.513 K. A−B (20,210,945 rows) is drawn
beside it; the vapour edges are A−B's ten equal-count groups, so the M−B groups are unequal (0.39–1.42 M rows).

- **Vapour.** Mean M−B is −0.03 to +0.03 K up to 27.9 mm, then −0.10 to −0.12 K above 28 mm; its sd is
  0.47–0.52 K up to 33.9 mm and 0.54–0.56 K above. A−B is the reverse: warm and noisy when dry (+0.21 K, sd
  0.63 K below 6.9 mm), flat and quieter when moist (sd 0.41 K above 42 mm).
- **Cloud water** (values with N ≥ 1000). Mean M−B falls from about +0.1 K at −0.04 to −0.03 mm, through
  +0.016 K at 0 and −0.030 at 0.01, to −0.14 K at 0.03 mm, then stays at −0.17 to −0.21 K from 0.04 to 0.21 mm;
  its sd rises from 0.47 K at 0.01–0.03 mm to 0.65–0.78 K above 0.09 mm. Over the same values mean A−B moves only
  from +0.03 to −0.05 K, with sd 0.50–0.58 K throughout. A cold MODIS − buoy with rising AMSR-E cloud water is
  what residual cloud contamination of the MODIS retrieval would give; not tested further.

**The cloud-water rounding test, 2002** (`clw_unrounded.m`). The native `AMSR_E_cloud_liquid_water` in the
URI orbit files is itself stored in 0.01 mm steps (scale_factor 0.01, add_offset 1.22, read from the header of
`AQUA_MODIS_orbit_001744_20020901T002004_L2_SST-URI_24-2.nc4`), and the RSS orbit `.mat` files hold only SST.
So the test removes the second rounding, at the 10 km cell, not the first. Test on the first 20 orbits of 2002
(7,753 cells): the unrounded value rounded to 0.01 mm equals the stored one in 100 % of cells, and unrounded −
stored has sd 0.0028 mm, max 0.0050 mm — the method reproduces the stored field. **Not run on the full year:**
69 s/orbit over the VPN, while the #80 copy shared the link.

*Full year, `satdat1`, 2026-12-03* (session `b8c3a886`, 10 workers, matchups read from the share's
`PCC-matchups_natural_pcmask/matchups_2002.parquet`; `run_2026-12-03_clw_unrounded_2002_satdat1.txt`):
2,309 orbits in 41.2 min (1.07 s/orbit), 0 failed; over 879,716 cells the unrounded value rounded to 0.01 mm
equals the stored one in 100 % (max difference 2.2e−16 mm), and unrounded − stored has mean 0.0000, sd 0.0028,
max 0.0050 mm. Sidecar `clw_unrounded_2002.parquet` in `~/Data/three-way/pcmask1c_derived/` on `satdat1`.

*Three-way σ, stored against unrounded* (`clw_rounding_sigma_2002.m`, same A, M, B and orbit bootstrap as
`plot_sigma_by_vapor_clw`, 200 resamples; `run_2026-12-03_clw_rounding_sigma_2002_satdat1.txt`,
`clw_rounding_sigma_2002.pdf`). 11,009 headline rows in 2002, 10,975 with cloud water (whole year: 0.309 /
0.268 / 0.233 K). Groups of fewer than 100 are not solved.

- **Same 0.01 mm bins:** not one of the 10,975 rows changes bin, so σ per bin is identical to the stored
  values', digit for digit. That follows from the method check: every unrounded value lies within 0.005 mm of
  its stored value, and the per-value bins are 0.01 mm wide, centred on the stored values.
- **Ten equal-count groups of the unrounded values** (1,097–1,098 each) against the stored values' groups:

| Stored value (mm) | N | σ A | σ M | σ buoy | | Unrounded group (mm) | Median | σ A | σ M | σ buoy |
|---|---:|---:|---:|---:|---|---|---:|---:|---:|---:|
| −0.03 | 176 | 0.347 | 0.339 | 0.227 | | −0.047 to −0.013 | −0.018 | 0.348 | 0.275 | 0.260 |
| −0.02 | 620 | 0.341 | 0.272 | 0.278 | | −0.013 to −0.007 | −0.009 | 0.344 | 0.264 | 0.249 |
| −0.01 | 1,692 | 0.343 | 0.255 | 0.248 | | −0.007 to −0.002 | −0.004 | 0.342 | 0.246 | 0.250 |
| 0.00 | 2,738 | 0.319 | 0.244 | 0.244 | | −0.002 to 0.002 | 0.000 | 0.313 | 0.235 | 0.243 |
| 0.01 | 2,644 | 0.299 | 0.266 | 0.225 | | 0.002 to 0.006 | 0.004 | 0.307 | 0.254 | 0.243 |
| 0.02 | 1,731 | 0.286 | 0.268 | 0.196 | | 0.006 to 0.010 | 0.008 | 0.307 | 0.272 | 0.235 |
| 0.03 | 773 | 0.274 | 0.234 | 0.209 | | 0.010 to 0.014 | 0.012 | 0.285 | 0.261 | 0.215 |
| 0.04 | 291 | 0.268 | 0.282 | 0.182 | | 0.014 to 0.019 | 0.017 | 0.298 | 0.265 | 0.199 |
| 0.05 | 129 | 0.284 | 0.217 | 0.209 | | 0.019 to 0.027 | 0.022 | 0.278 | 0.261 | 0.195 |
| | | | | | | 0.027 to 0.170 | 0.035 | 0.272 | 0.247 | 0.203 |

  Bootstrap SDs: 0.006–0.026 K for the stored groups (largest at the ends), 0.008–0.015 K for the unrounded.
  Where the two overlap at similar medians they differ by at most about 0.01 K, comparable to those SDs (the
  groups share rows, so they are not independent): σ_AMSR-E falls from about 0.345 K below zero to 0.27–0.28 K
  above 0.02 mm, σ_buoy from about 0.25 to 0.20 K, and σ_MODIS shows no trend (0.235–0.275 K in the unrounded
  groups; the stored values' end groups, 0.339 K at −0.03 and 0.217 K at 0.05 mm, have SDs of 0.023–0.028 K).
  Equal-count groups give a smoother curve and resolve 0–0.02 mm into six groups, but it is the same curve.

**Result:** in 2002 the 0.01 mm storage of the L2eqa cloud water does not change the three-way σ by cloud
water; the per-value grouping of the stored field (above) is not an artefact of the rounding. The first
rounding, of the native samples in the orbit files, cannot be removed this way and was not tested. One year
only: 2002 holds 11,009 of the headline matchups.
