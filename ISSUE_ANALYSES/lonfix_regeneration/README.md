# `lonfix_regeneration`

Task #38 under D63: regenerate every number, table and figure in the manuscript in MATLAB,
from the natural-neighbour, longitude-fixed matchups in
`~/Data/three-way/PCC-matchups_natural_lonfix/` (local copy on `cornillon-laptop`).

This file holds step 1, the **inventory**: each item the built manuscript reports, the
MATLAB script that can produce it, and the gaps. Inventory made 2026-10-08 (session
`8c9efa46`, P19) from the `.tex` sources with comments stripped, `LATEX/main.aux`, and a
read of all 62 scripts in `ISSUE_ANALYSES/Matlab/` and the 3 in `ISSUE_ANALYSES/Python/`.
**Nothing has been run yet.**

## Functions this issue uses

Adapted so far (each takes `'Generation','lonfix'`; the default stays `'v2'` until Task #38
switches it. The option was first called `'Source'` and was renamed on 2026-10-08, because
`region_season_three_way.m` already has a `'Source'` option meaning cache vs matchups):

- `matchup_source.m` — where each generation lives, its AMSR-E column, and the derived-table paths
- `read_matchup_year.m` — reads one per-year parquet, leaving out the 81-element 1 km blocks
- `filter_matchups.m` — the cascade and 3σ clip; prints the Table 1 counts
- `build_preclip_matchups.m` — cascade stages 1–4 with cool-skin, no clip
- `build_cloudbin_matchups.m` — the cascade without stage 2, with the 3×3 invalid count
- `alias_amsre_column.m`, `read_matchup_table.m` — expose `L2eqa_AMSR_E_SST` as
  `l2eqa_amsre_sst` **in memory only**, so the downstream scripts run unchanged
- `matchup_orbit_position_map.m` (and its annual / seasonal wrappers, which forward the
  option), `region_season_three_way.m`, `wind_matched_day_night.m`,
  `plot_wind_matched_day_night.m`, `replicate_table2.m`, `modis_3x3_range_hist.m`
- `define_sigma_regions.m` — takes the R4–R6 boundary line from
  `sigma_regions_fixed_line.mat` when its `DataDir` holds one (D64)
- `run_lonfix_tables.m` — the step-3 driver: Tables 2, 3, 4 and the ΔT_3x3 statistics
- `run_lonfix_seasons_and_figures.m` — the partial-year check and Figures 7, 11, 12
- `season_trim_check.m` — Tables 3 and 4 on the record trimmed to whole seasons
- `run_lonfix_missing_figures.m` — the six figures that had no script, each a new
  `plot_*` function: `plot_residual_distribution.m`, `plot_iter_sigma_sweep.m`,
  `plot_wind_speed_bias.m`, `plot_cloud_proximity.m`, `plot_spatial_sigma.m`,
  `plot_hovmoller.m`; with the helpers `grouped_three_way.m` (three-way σ per map cell or
  month × latitude bin, by `accumarray`) and `save_figure.m` (vector export with the axes
  toolbars hidden)

The `.mat` caches for `_lonfix` go to the `lonfix/` subfolder of the Dropbox
`three-way-analysis` folder, under the same file names as the v2 caches; the v2 caches
are not touched.

The derived `_lonfix` tables are written to `~/Data/three-way/lonfix_derived/` as
`matchups_{filtered,preclip,cloudbin}_lonfix.parquet`. They keep the source's own AMSR-E
column name, `L2eqa_AMSR_E_SST`.

The remaining scripts under "Have" in the inventory below are added here as each one is
pointed at the `_lonfix` files.

## Two facts that shape everything below

1. **Every script that reads matchup data reads `matchups_v2`**, either hard-coded or as
   the default of a `'File'` option, and takes AMSR-E from `l2eqa_amsre_sst`, the
   nearest-neighbour field (D56). No script mentions `lonfix`.
2. **The `_lonfix` files have no `l2eqa_amsre_sst` column.** Their AMSR-E field is
   `L2eqa_AMSR_E_SST` (checked with `parquetinfo` on `matchups_2005.parquet`, R2025b). So
   an unadapted script fails on the `_lonfix` files; it cannot silently use the old field.

One header contradicts D56: `amsre_regrid_noise_split.m` calls `l2eqa_amsre_sst` the
natural-neighbour value. D56 (verified against the orbit files) says nearest, and so do
every other header that mentions it. The header is stale and nothing below depends on it.

## The dependency chain

Almost everything flows from two derived tables, so they are rebuilt first:

```
_lonfix per-year parquets
  ├─ filter_matchups        → filtered table (cascade + 3σ clip)  → Table 1 counts
  ├─ build_preclip_matchups → preclip table (stages 1–4, cool-skin) → Table 3, Fig 5, ΔT_3x3 numbers
  └─ build_cloudbin_matchups → cloudbin table (no stage 2, n3x3_nan) → Fig 8, lenient-screen test
filtered table
  └─ matchup_orbit_position_map (+ annual / seasonal wrappers) → orbit-position .mat caches
        → define_sigma_regions → region_season_three_way → Table 2, Table 4, Figs 4, 11, 12
```

## Inventory — the four tables

Numbers are from `LATEX/main.aux` after the last build.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 22%;">
<col style="width: 33%;">
<col style="width: 13%;">
<col style="width: 32%;">
</colgroup>
<thead>
<tr>
<th align="left">Table</th>
<th align="left">Script</th>
<th align="left">State</th>
<th align="left">Notes</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>1 · filter cascade (<code style="background:transparent; padding:0; border:none; border-radius:0;">tab:filter_cascade</code>)</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">filter_matchups.m</code> prints every stage count</td>
<td>Have</td>
<td>Also gives "13 iterations" and "2.3 %" of §6.4 if the clip reports its iteration count — unchecked</td>
</tr>
<tr style="background:transparent;">
<td>2 · the six strata (<code style="background:transparent; padding:0; border:none; border-radius:0;">tab:strata</code>)</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">define_sigma_regions.m</code> on the orbit-position caches</td>
<td>Have</td>
<td>N and σ(A−B) per region recomputed. The §6.7 spread numbers (0.051 vs 0.108 °C; R3 0.371–0.783) have no script found</td>
</tr>
<tr style="background:transparent;">
<td>3 · three estimators (<code style="background:transparent; padding:0; border:none; border-radius:0;">tab:three_way_summary</code>)</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">replicate_table2.m</code> — All / Day / Night / Unclipped / MAD</td>
<td>Have</td>
<td>Gentemann column is literature, unchanged</td>
</tr>
<tr style="background:transparent;">
<td>4 · region × season (<code style="background:transparent; padding:0; border:none; border-radius:0;">tab:region_season</code>)</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">region_season_three_way.m</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">'Bootstrap'</code> for the <i>s</i> column</td>
<td>Have</td>
<td>Also gives the whole-grid 0.3737 / 0.2701 / 0.2429 of §7.4</td>
</tr>
</tbody>
</table>

## Inventory — the twelve rendered figures

`three_way_summary.pdf` is inside `\iffalse` and is left out.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 26%;">
<col style="width: 33%;">
<col style="width: 13%;">
<col style="width: 28%;">
</colgroup>
<thead>
<tr>
<th align="left">Figure</th>
<th align="left">Script</th>
<th align="left">State</th>
<th align="left">Notes</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>1 · <code style="background:transparent; padding:0; border:none; border-radius:0;">residual_distribution</code></td>
<td>none</td>
<td><b>Gap</b></td>
<td>Histogram, log view, Q–Q of A−M on the preclip table. Kurtosis ≈ 17, skew ≈ 1 and the ×4.5 tail excess may come from <code style="background:transparent; padding:0; border:none; border-radius:0;">pairwise_estimator_stats.m</code> — unchecked</td>
</tr>
<tr style="background:transparent;">
<td>2 · <code style="background:transparent; padding:0; border:none; border-radius:0;">iter_sigma_sweep</code></td>
<td>none</td>
<td><b>Gap</b></td>
<td>A loop over <code style="background:transparent; padding:0; border:none; border-radius:0;">iterative_clip.m</code> thresholds 1.5–4.0</td>
</tr>
<tr style="background:transparent;">
<td>3 · <code style="background:transparent; padding:0; border:none; border-radius:0;">correlated_error_simulation</code></td>
<td>none (Python-made)</td>
<td>No rerun</td>
<td>Synthetic, inputs 0.40 / 0.30 / 0.25 °C; no data enters it. The 8 / 14 / 18 % follow from the algebra</td>
</tr>
<tr style="background:transparent;">
<td>4 · <code style="background:transparent; padding:0; border:none; border-radius:0;">orbit_sigma_pair</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">plot_orbit_sigma_pair.m</code> (<code style="background:transparent; padding:0; border:none; border-radius:0;">'Format','pdf'</code>)</td>
<td>Have</td>
<td>Not auto-copied into <code style="background:transparent; padding:0; border:none; border-radius:0;">LATEX/figures/</code></td>
</tr>
<tr style="background:transparent;">
<td>5 · <code style="background:transparent; padding:0; border:none; border-radius:0;">modis_3x3_range</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">modis_3x3_range_hist.m</code></td>
<td>Have</td>
<td>Writes a different file name. The §6.8 statistics (median, quartiles, deciles, 284,903, 9.85 %, max 10.285) should come from the same run — unchecked</td>
</tr>
<tr style="background:transparent;">
<td>6 · <code style="background:transparent; padding:0; border:none; border-radius:0;">wind_speed</code></td>
<td>none</td>
<td><b>Gap</b></td>
<td>Mean sat−buoy bias vs wind, day/night, ±1 sd bands</td>
</tr>
<tr style="background:transparent;">
<td>7 · <code style="background:transparent; padding:0; border:none; border-radius:0;">wind_matched_day_night</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">plot_wind_matched_day_night.m</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">wind_matched_day_night.m</code></td>
<td>Have</td>
<td>Also the §7.2 numbers: 0.351–0.536, 53 %, 0.032–0.113, the R6-excluded excesses, 80 %, 17 %, 2.2 m/s, bin N</td>
</tr>
<tr style="background:transparent;">
<td>8 · <code style="background:transparent; padding:0; border:none; border-radius:0;">cloud_proximity</code></td>
<td>data from <code style="background:transparent; padding:0; border:none; border-radius:0;">build_cloudbin_matchups.m</code>; no plotting script</td>
<td><b>Partial</b></td>
<td>Carries the abstract's 0.29 → 0.38 °C and the buoy 0.16 → 0.28 °C</td>
</tr>
<tr style="background:transparent;">
<td>9 · <code style="background:transparent; padding:0; border:none; border-radius:0;">spatial_sigma</code></td>
<td>none</td>
<td><b>Gap</b></td>
<td>2°×2° maps, cells with ≥ 100 matchups</td>
</tr>
<tr style="background:transparent;">
<td>10 · <code style="background:transparent; padding:0; border:none; border-radius:0;">hovmoller</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">hovmoller_without_R6.m</code> computes the fields, writes only a <code style="background:transparent; padding:0; border:none; border-radius:0;">.mat</code></td>
<td><b>Partial</b></td>
<td>Needs a plotting step. The "step in early 2005" text meets Task #32's 2006–2008 coverage question</td>
</tr>
<tr style="background:transparent;">
<td>11 · <code style="background:transparent; padding:0; border:none; border-radius:0;">sigma_region_season_maps</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">plot_region_season_sigma_maps.m</code> via <code style="background:transparent; padding:0; border:none; border-radius:0;">export_appendix_figures.m</code></td>
<td>Have</td>
<td>Installs into <code style="background:transparent; padding:0; border:none; border-radius:0;">LATEX/figures/</code></td>
</tr>
<tr style="background:transparent;">
<td>12 · <code style="background:transparent; padding:0; border:none; border-radius:0;">sigma_scatter_pair</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">plot_sigma_appendix_pair.m</code> via <code style="background:transparent; padding:0; border:none; border-radius:0;">export_appendix_figures.m</code></td>
<td>Have</td>
<td>Also the §8 <i>f</i><sub>A</sub> values and the σ(A−M) range</td>
</tr>
</tbody>
</table>

## Inventory — numbers in the text with no script

Everything not listed here either comes from a table or figure above or is arithmetic
on them (the abstract, §2, §9, the §8 region ranges, the day–night 0.06 °C).

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 14%;">
<col style="width: 46%;">
<col style="width: 40%;">
</colgroup>
<thead>
<tr>
<th align="left">Where</th>
<th align="left">Number</th>
<th align="left">What it needs</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>§5</td>
<td>ships and coastal moorings 1.0–2.2 °C vs drifters and tropical moorings 0.4–0.6 °C pairwise sd</td>
<td>pairwise sd by platform type, before the platform filter</td>
</tr>
<tr style="background:transparent;">
<td>§6.1</td>
<td>≈ 1.003 matchups per buoy observation; 0.3 % matched to more than one orbit</td>
<td>a count of unique buoy observations</td>
</tr>
<tr style="background:transparent;">
<td>§7.1</td>
<td>bootstrap 95 % CI width ≲ 0.002 °C (B = 1000)</td>
<td>headline bootstrap; <code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_by_3x3_range.m</code> has the machinery</td>
</tr>
<tr style="background:transparent;">
<td>§7.1</td>
<td>the bounds: <i>c</i> ≤ 0.059, σ<sub>A</sub> ≤ 0.45, σ<sub>M</sub> ≤ 0.36, <i>r</i><sub>AM</sub> ≤ 0.36; with a 0.15 °C buoy 0.037 / 0.42 / 0.33 / 0.26; σ(A−B) = 0.446, σ(M−B) = 0.363</td>
<td>arithmetic on Table 3 plus the two pairwise sd</td>
</tr>
<tr style="background:transparent;">
<td>§7.3</td>
<td>lenient screen (NaN ≤ 4): N 5.21×10⁶; σ 0.383 / 0.282 / 0.246</td>
<td>one three-way on the cloudbin table</td>
</tr>
<tr style="background:transparent;">
<td>§6.7</td>
<td>within-region spread 0.051 vs 0.108 °C; R3 0.371–0.783 °C</td>
<td>from the orbit-position caches</td>
</tr>
</tbody>
</table>

## Not in the build

`12_appendix_region_season.tex` is commented out of `main.tex`. Its numbers duplicate
Tables 2 and 4, plus correlation statistics (<i>r</i> = −0.85 and others) from the scatter
scripts. It includes `figures/sigma_regions_map`, which is not in `LATEX/figures/`.

## Step 2 — the derived tables (run 2026-10-08, R2025b, `cornillon-laptop`)

Command, from the repo root:

```
addpath('ISSUE_ANALYSES/Matlab'); filter_matchups('Generation','lonfix');
build_preclip_matchups('Generation','lonfix','Rebuild',true);
build_cloudbin_matchups('Generation','lonfix','Rebuild',true);
```

About 9 minutes in all. The filter cascade against the manuscript's Table 1:

| Stage | `_lonfix` | `matchups_v2` (Table 1) |
|---|---:|---:|
| All raw matchups | 77,980,509 | 77,980,509 |
| Platform type | 45,472,832 | 45,472,832 |
| 3×3 all-valid MODIS | 5,684,548 | 5,684,548 |
| Missing SST and wind | 4,085,322 | 3,899,026 |
| Diurnal warming | 3,077,252 | 2,959,813 |
| Iterative 3σ clip | 3,011,919 (11 iterations) | 2,892,670 (13 iterations) |

The cloudbin table has 7,571,958 rows; its zero-invalid stratum holds 3,077,252, equal to
the preclip table, as it must.

**The whole difference enters at the missing-value stage, and it comes from the wind
column, not the AMSR-E SST.** `stage3_nan_breakdown.m`, after stages 1–2, all years:

| Column NaN | `matchups_v2` | `_lonfix` |
|---|---:|---:|
| AMSR-E SST | 1,359,013 | 1,554,261 |
| convolved MODIS | 1,138,429 | 1,138,429 |
| AMSR-E wind | 1,694,902 | 1,510,758 |
| buoy | 0 | 0 |
| rows passing | 3,899,026 | 4,085,322 |

The natural-neighbour SST is missing more often (+195,248), but the refreshed wind is
missing less often (−184,144), and the net is 186,296 more rows passing. The gain is in
every year (2.9–6.0 %). Why the refreshed wind field is valid where the old one was not is
**not diagnosed**; it bears on Task #32.

## Step 3 — the tables (run 2026-10-08, R2025b, `cornillon-laptop`)

Command, from the repo root: `addpath('ISSUE_ANALYSES/Matlab'); run_lonfix_tables`. About
2 minutes. In each pair below the first value is `_lonfix` and the value in parentheses is
the manuscript's (`matchups_v2`). **Nothing in the manuscript has been changed.**

**Table 3 (`tab:three_way_summary`), °C.** Clip converges in 11 iterations (manuscript: 13).

| | All | Day | Night | Unclipped | MAD |
|---|---|---|---|---|---|
| N | 3,011,919 (2,892,670) | 1,235,524 (1,162,690) | 1,776,395 (1,729,980) | 3,077,252 (2,959,813) | 3,077,252 (2,959,813) |
| AMSR-E | 0.370 (0.374) | 0.403 (0.407) | 0.344 (0.349) | 0.444 (0.471) | 0.361 (0.363) |
| MODIS | 0.270 (0.270) | 0.260 (0.260) | 0.277 (0.278) | 0.312 (0.312) | 0.267 (0.269) |
| Buoy | 0.243 (0.243) | 0.248 (0.249) | 0.236 (0.236) | 0.235 (0.235) | 0.174 (0.169) |

The largest change is the unclipped AMSR-E value, 0.471 → 0.444: the natural-neighbour
field has a lighter tail.

**Table 2 (`tab:strata`).** The boundary line is identical to v2 (checked, D64). **The
published table mixes two year sets**: its σ(A−B) column matches `define_sigma_regions.m`'s
default pool of 2003–2010 (the saved v2 definition gives 0.508, 0.351, 0.508, 0.377, 0.524,
0.593), while its N column is the all-years sum of Table 4. On `_lonfix`:

| Region | N, all years (= Table 4 sum) | σ(A−B), 2003–2010 | σ(A−B), 2002–2011 | published N / σ(A−B) |
|---|---:|---:|---:|---|
| R1 | 318,819 | 0.503 | 0.505 | 304,655 / 0.508 |
| R2 | 1,044,612 | 0.348 | 0.349 | 1,019,540 / 0.351 |
| R3 | 691,480 | 0.506 | 0.506 | 674,341 / 0.508 |
| R4 | 629,304 | 0.372 | 0.374 | 590,339 / 0.377 |
| R5 | 126,719 | 0.520 | 0.523 | 117,739 / 0.524 |
| R6 | 200,985 | 0.586 | 0.591 | 186,056 / 0.593 |

**Table 4 (`tab:region_season`).** All 24 strata in
`~/Dropbox/Data/MODIS_L2/three-way-analysis/lonfix/region_season_three_way.csv`, bootstrap
B = 500. Every matchup is assigned to a region. Ranges across the 24 strata: σ_AMSR-E
0.291–0.623 (0.296–0.628), σ_MODIS 0.142–0.312 (0.147–0.313), σ_buoy 0.180–0.322
(0.179–0.323). R6 JJA is still the largest, 0.623 (0.628), against R5 JJA 0.442 (0.447).
Smallest stratum: R5 JJA, 25,081 (23,795).

**ΔT_3x3 (§6.8, Figure 5).** Post-clip N 3,011,919. Median 0.350 (0.355), quartiles 0.230
and 0.550 (same), mean 0.446 (0.447), 99th percentile 1.765 (1.775), max 11.225 (10.285).
Decile edges 0.155, 0.205, 0.250, 0.300, 0.350, 0.415, 0.495, 0.615, 0.830 (0.155, 0.205,
0.250, 0.300, 0.355, 0.415, 0.500, 0.615, 0.835). The lowest-decile count (below 0.155) was
not printed by this run. Figure at `figures/modis_3x3_range_hist.pdf`.

## Why `_lonfix` keeps more rows: the wind column (diagnosed 2026-10-08)

`wind_gen_compare.m` (one year) and `wind_change_all_years.m`. Rows in the two generations
align one-to-one, with identical keys in the same order (checked 2005 and 2008).

- **Both generations' wind is the same natural-neighbour regrid** of RSS `wind_speed`
  (`L2eqa_AMSR_E_wind_speed` in the orbit `.nc4`); the old one is that field before the
  longitude fix, the new one after it. Over all ten years the wind changed in 173,338 rows,
  went NaN → value in 1,560,681 and value → NaN in 8,688. These equal, row count for row
  count, the refresh log in `MODIS_L2`'s `STATUS.md` (checked), so the whole wind
  difference is the longitude fix and nothing else.
- In `matchups_v2` the SST was nearest-neighbour but the wind was natural-neighbour and
  damaged by the longitude defect, so about 45,000 rows a year had a valid SST and a NaN
  wind and failed on wind alone. In `_lonfix` wind is never NaN where the SST is valid
  (2005 and 2008); the binding column is now the SST.
- The recovered rows are not at the swath edge (no filtered rows in across-track columns
  0–19 or 212–231 in either generation), not mostly high-latitude (about 5 % poleward of
  50°), and 90–94 % lie in orbits whose wind-NaN fraction fell by more than 0.2 — the
  orbit-level signature of the longitude defect. Their AMSR-E SST is valid in 98–99 % of
  cases and their wind values are ordinary (mean 6.2–6.4 m/s).
- Where both generations have wind it is bit-identical in 99.6 % of rows (sd of the
  difference 0.012 m/s).
- **Not explained:** the recovered rows are skewed to the southern hemisphere (69 % vs 52 %)
  and to daytime (77–80 % vs 54–55 %). Not attributed row by row to the branch mismatch, as
  the pre-fix orbit files are on the share, not on this laptop.

**Conclusion:** the larger N is a legitimate consequence of the longitude fix, not a defect.

## Step 4 — figures (from 2026-10-08)

- **Figure 4, `orbit_sigma_pair`:** `plot_orbit_sigma_pair('DataDir', <lonfix cache dir>,
  'Format','pdf','OutDir','ISSUE_ANALYSES/lonfix_regeneration/figures')`. Compared by eye with
  the published panel at the same colour scale: the same structure in both panels, the
  same six outlines, the R6 maximum in the same place. Pooled sd(M−B) 0.363, sd(A−B) 0.443
  (the published §7.1 gives 0.363 and 0.446).
- **Partial years (D65).** `run_lonfix_seasons_and_figures.m`. From the data, DJF and MAM
  each span 27 months and JJA and SON 29: JJA includes July and August 2002 and SON includes
  September and October 2011 as well as Sep–Nov 2002. 2002 and 2011 supply 12.2 % (DJF),
  14.4 % (MAM), 16.0 % (JJA) and 9.9 % (SON) of each season's matchups. Table 4 recomputed on
  2003–2010 differs from the all-years table by at most 0.0051 (σ_AMSR-E), 0.0081 (σ_MODIS,
  R1 JJA) and 0.0067 °C (σ_buoy). Some of these exceed the within-stratum bootstrap sd
  (0.0006–0.0037), so the year composition is a real effect, but it is 10–50 times smaller
  than the differences between strata. **The §6.7 text says the record "has no partial
  season at either end"; the data show partial JJA 2002 (Jul, Aug) and SON 2011 (Sep, Oct).**
- **Figure 7, `wind_matched_day_night`:** same shape as the published figure. §7.2 numbers
  on `_lonfix` (published in parentheses): night σ_AMSR-E 0.345–0.522 (0.351–0.536), a rise of
  51 % (53 %); day minus night 0.049–0.113 (0.032–0.113); with R6 removed the gap falls from
  +0.068 to +0.015 (+0.066 to +0.014) at 6–8 m/s, +0.080 to +0.008 (+0.080 to +0.010) at 8–10,
  +0.113 to +0.023 (+0.113 to +0.025) at 10–12, and changes sign in the two sparse bins (same);
  R6's share of the gap 78 %, 90 %, 80 % in the three well-populated bins ("roughly 80 %");
  bin N 4,343–218,246 (4,093–200,837). Not printed by this run: the "17 % of matchups" and
  the "2.2 m/s" mean wind difference.
- **Figure 11, `sigma_region_season_maps`:** indistinguishable by eye from the published one
  at the same [0.1, 0.6] °C scale; one AMSR-E stratum (R6 JJA) saturates, as before.
- **Figure 12, `sigma_scatter_pair`:** the same picture. Pearson r = −0.855, Spearman
  ρ = −0.850 (published −0.849 / −0.838 in the figure; −0.85 / −0.84 in the appendix);
  panel (b) r = +0.749 (+0.746), ρ = +0.755. Region-mean AMSR-E share f_A: R1 0.80, R2 0.50,
  R3 0.71, R4 0.55, R5 0.83, R6 0.89 (§8: 0.80, 0.51, 0.71, 0.56, 0.84, 0.89). **Defect:**
  the new PDF shows MATLAB's axes toolbar in panel (a); it must be re-exported without it
  before it replaces the published file.
- **Whole seasons only (P24, 2026-10-08).** `season_trim_check.m` keeps Sep 2002 – Aug 2011
  (SON 2002 through JJA 2011), which gives 27 months, nine of each, for every season. It drops
  Jul–Aug 2002 and Sep–Oct 2011: 62,821 matchups, 2.1 %. The trimmed set is a subset of the
  clipped table; the 3σ clip was not re-run on it. Table 4, full record minus trimmed: DJF and
  MAM identical; at most 0.0042 (σ_AMSR-E, R6 SON), 0.0038 (σ_MODIS, R5 JJA) and 0.0018 °C
  (σ_buoy, R6 JJA), which is the size of the within-stratum bootstrap sd (0.0006–0.0037). Table 3
  (All): 0.3704 / 0.2698 / 0.2430 full against 0.3703 / 0.2697 / 0.2428 trimmed. Trimming
  balances the months within each season but not the years: the per-year count after cascade
  stage 4 still runs from 63,989 (2002) to 462,103 (2010), so every pooled σ remains weighted toward the
  later years either way.
- **The six figures that had no script (P24).** `run_lonfix_missing_figures.m`, outputs in
  `figures/`. Each new script was also run on v2 where that tests it against the published
  figure.
  - **Figure 1, `residual_distribution`.** On v2 the script reproduces the published figure's
    numbers exactly: N 2,959,813, mean 0.027, sd 0.565, excess kurtosis 17.3, skewness 1.08,
    4.49 times the Gaussian count beyond ±3 sd. On `_lonfix`: N 3,077,252, mean 0.020, sd
    0.543, **excess kurtosis 12.3, skewness 0.75**, 37,213 beyond ±3 sd against 8,308 expected
    (×4.48), Q-Q R² 0.897 (0.878 on v2; the published legend says 0.9066 — its Q-Q sampling is
    not known). The §6.4 text's "kurtosis is approximately 17" and "skewness is approximately
    1" therefore change; "a factor of approximately 4.5" does not.
  - **Figure 2, `iter_sigma_sweep`.** At 3.0 the sweep reproduces the filtered table (11
    iterations, N 3,011,919, 0.3704 / 0.2698 / 0.2430). Same shape as published. Below 1.8 the
    clip runs away (74–343 iterations, N 143–3,623 survivors) and σ_AMSR-E has a negative
    variance (NaN, not drawn); the published figure draws points there.
  - **Figure 8, `cloud_proximity`.** Clip applied within each bin (bin 0 then equals the
    headline exactly). σ_MODIS 0.270, 0.278, 0.289, 0.297, 0.308, 0.321, 0.334, 0.355, 0.373
    for 0–8 invalid cells; σ_AMSR-E 0.370→0.419 (peak at 6); σ_buoy 0.243→0.279. **The script
    does not reproduce the published figure on v2 either**: v2 per-bin gives σ_MODIS
    0.270→0.373 and σ_AMSR-E 0.374→0.417, and a single pooled clip gives 0.276→0.354 and
    0.382→0.402, against the published 0.287→0.379 and 0.400→0.423. How the published values
    were computed is not known. Published bin 0 (0.287) also disagrees with the headline
    σ_MODIS (0.270) for the same 0-invalid matchups. The text's "≈ 0.29 → ≈ 0.38 °C" would
    become ≈ 0.27 → ≈ 0.37 °C. **The cloudbin tables also hold a tenth bin**, n3x3_nan = 9
    (the 3×3 centre cell invalid though the convolved MODIS value is valid): 533,758 rows in
    v2 and 566,792 in `_lonfix`, with σ_MODIS 0.427. The published figure, `CLAUDE.md` and
    `build_cloudbin_matchups.m` all describe 0–8 only.
  - **Figure 9, `spatial_sigma`.** 2° cells, N ≥ 100: 6,119 cells holding 2,918,958 of the
    3,011,919 matchups. Median cell σ 0.358 / 0.234 / 0.219. Same geography as published.
    Cells with a negative variance are left blank (A 1, M 297, B 149); the published maps
    appear to draw those as σ = 0 (many dark Southern Ocean MODIS cells) — not verified.
  - **Figure 10, `hovmoller`.** Monthly × 2° latitude, Jul 2002 – Oct 2011; 7,476 occupied
    bins, 7,313 with N ≥ 10. The minimum N is this script's choice; the published one is not
    known. Same patterns as published, including the AMSR-E seasonal cycle at 20–40° S.
  - **Figure 6, `wind_speed`.** The published figure was drawn from the **filtered** table,
    after the diurnal-warming cut and the clip: on v2, `plot_wind_speed_bias` with
    `'Table','filtered'` reproduces its day points to two decimals (MODIS−buoy 0.446, 0.288,
    0.245, 0.129, 0.147, 0.087 °C in the 0–6 m/s bins; AMSR-E−buoy −0.218, −0.293, −0.111,
    −0.289, −0.143, −0.073). In that table the daytime bins below 6 m/s hold only 167–438
    matchups each (v2; 221–570 on `_lonfix`), the daytime matchups the cut leaves because
    they fall outside 10–16 local time. So the published figure does not show the warming
    the 6 m/s cut removes. On cascade stages 1–3 (`'Table','stages13'`, before the cut,
    `figures/wind_speed_stages13.pdf`) it does: the daytime bias at 0–1 m/s is +1.03
    (AMSR-E) and +1.01 °C (MODIS), on 17,790 matchups, falling to +0.08 and +0.05 at 5–6 m/s.
    `_lonfix`, filtered: day MODIS−buoy 0.374, 0.179, 0.193, 0.161, 0.133, 0.158 °C below
    6 m/s; same shape as published above 6 m/s.

## Step 5 — everything re-run on the D66 period (2026-10-08, `run_lonfix_all.m`)

Sep 2002 – Aug 2011. Cascade: raw 75,050,376; platform 44,014,350; 3×3 valid 5,490,449;
missing 4,001,742; diurnal 3,012,727; clip 2,948,911 (13 iterations). Table 3 (All):
0.370 / 0.270 / 0.243. Table 2 σ(A−B), R1–R6: 0.504, 0.349, 0.507, 0.373, 0.523, 0.590.
Figure 1 (`residual_distribution`): excess kurtosis 12.4, ×4.46 beyond ±3σ. All twelve
figures redrawn in `figures/`. Table 2's N first summed to 2,948,868, a few to 18 matchups per region short of
Table 4's region totals. **Cause (P31, `table2_table4_n_check.m`):** `define_sigma_regions.m`
counts only orbit-grid bins holding at least 10 matchups, while `region_season_three_way.m`
assigns every matchup inside a region's outline. The shortfall in each region equals, exactly,
the matchups in its bins with fewer than 10: R1 18 (3 bins), R2 2 (1), R3 11 (3), R6 12 (2),
R4 and R5 none. That the full record agreed is presumably because those 9 bins held 10 or
more matchups before the trim (not checked; the full-record caches were overwritten). Fixed by
the new `'IncludeSparse'` option, which `run_lonfix_tables.m` passes: Table 2 N is now R1
314,834, R2 1,025,701, R3 669,687, R4 615,905, R5 124,727, R6 198,057, total 2,948,911 (the
filtered N), equal to Table 4 in every region; σ(A−B) unchanged to three decimals (0.504,
0.349, 0.507, 0.373, 0.523, 0.590). Region shapes are unchanged.

## Why the published Figure 8 (`cloud_proximity`) is not reproduced

`cloud_proximity_hypotheses.m`, on v2 (the published figure's data), bins 0 and 8 under all
12 combinations of diurnal cut on/off × cool-skin on/off × clip within bin / pooled / none.
Published: bin 0 0.400 / 0.287 / 0.239, bin 8 0.423 / 0.379 / 0.279. No combination gives
bin 0: σ_AMSR-E ranges 0.370–0.382 when clipped (0.471–0.484 unclipped), never 0.400;
σ_MODIS reaches at most 0.281 clipped. Bin 8 σ_MODIS 0.373–0.381 is reproduced by several.
So the difference does not come from the cut, the cool-skin correction or the clip mode;
it lies in something else the Python pipeline did, which is not available here.

Also from that script, for the published Figure 6 (`wind_speed`): of the daytime matchups
below 6 m/s with a clear 3×3, the diurnal cut removes 939,213 and leaves 2,071, whose local
hour has median 9.2 and 5–95 % range 6.3–9.9 — early-morning matchups, outside the 10–16 h
window of the cut.

**Figure 8 (`cloud_proximity`) on the D66 period, within-bin clip (D67).** σ by 3×3 invalid
count 0–8 — σ_MODIS: 0.270, 0.278, 0.289, 0.297, 0.308, 0.321, 0.333, 0.354, 0.373;
σ_AMSR-E: 0.370, 0.377, 0.389, 0.404, 0.408, 0.412, 0.419, 0.417, 0.414; σ_buoy: 0.243,
0.240, 0.245, 0.253, 0.257, 0.263, 0.266, 0.272, 0.279. N after the clip: 2,948,911 at 0 down
to 275,481 at 8. Bin 9, not drawn: σ_MODIS 0.427, N 544,903.

## The unscripted text numbers (P31, `unscripted_text_numbers.m`)

Run on v2 (validation) and on `_lonfix` (D66 period). "Reproduced" means the v2 run gives
the published value.

| Where | Published | v2 run | `_lonfix` | Verdict |
|---|---|---|---|---|
| §6.1 matchups per buoy obs; share on >1 orbit | 1.003; 0.3 % | 1.0031; 0.27 % (filtered table) | 1.0048; 0.41 % | reproduced |
| §7.1 bootstrap 95 % CI width, B = 1000 | ≲ 0.002 °C | 0.0008–0.0010 | 0.0009–0.0010 | consistent |
| §7.1 bounds: c; σ_A; σ_M; r_AM | 0.059; 0.45; 0.36; 0.36 | 0.0590; 0.4457; 0.3633; 0.3643 | 0.0590; 0.4427; 0.3629; 0.3672 | reproduced |
| §7.1 bounds with a 0.15 °C buoy | 0.037; 0.42; 0.33; 0.26 | 0.0365; 0.4197; 0.3308; 0.2628 | 0.0365; 0.4165; 0.3304; 0.2651 | reproduced |
| §7.1 sd(A−B); sd(M−B) | 0.446; 0.363 | 0.4457; 0.3633 | 0.4427; 0.3629 | reproduced |
| §7.3 lenient NaN ≤ 4: N; σ | 5.21×10⁶; 0.383 / 0.282 / 0.246 | 5,207,795; 0.3829 / 0.2816 / 0.2459 | 5,338,202; 0.3798 / 0.2810 / 0.2458 | reproduced |
| §7.2 R6 share of 60° S–10° S matchups | 17 % | 17.1 % | 17.4 % | reproduced |
| §7.2 day − night mean wind, 60° S–10° S | ≈ 2.2 m/s | 2.20 | 2.18 | reproduced |
| §6.7 within-region spread; whole grid; R3 range | 0.051; 0.108; 0.371–0.783 | at ≥ 200 matchups per bin: 0.0512; 0.1071; 0.368–0.787 | at ≥ 200: 0.0518; 0.1079; 0.375–0.823 | close, not exact |
| §5 pairwise sd, ships + coastal vs drifters + tropical | 1.0–2.2 vs 0.4–0.6 °C | 0.61–1.44 vs 0.33–0.54 (unclipped) | 0.60–1.11 vs 0.32–0.52 | not reproduced |

- **§6.7.** With the 10-matchup minimum that defines the regions, v2 gives 0.0735 / 0.1196 /
  0.000–0.889: sparse bins dominate. The published numbers need a minimum of about 200
  matchups per bin, which the text does not state; at 200 the v2 values come within 0.003 of
  every published one. The exact pool or threshold used is not known.
- **§5.** By iQuam type (1 ship, 2 drifter, 3 tropical moored, 4 coastal moored, 5 Argo,
  7 high-resolution drifter), on the cascade without the platform filter, sd(A−B) / sd(M−B)
  on v2: ship 1.288 / 0.777, coastal 1.438 / 0.607, drifter 0.543 / 0.395, tropical 0.325 /
  0.354. The ordering the sentence argues from holds; its range does not, and how 1.0–2.2
  was computed is not known.
- The strict (NaN = 0) clip takes 14 iterations on v2 in this script, against the 13 stated in
  §6.4; on `_lonfix` (D66) it takes 13.
- **Cost of the 200-matchup minimum for §6.7 (P35, `_lonfix`, D66).** Of the 1,139 bins with
  ≥ 10 matchups, 104 have fewer than 200; they hold 8,899 matchups, 0.30 % of the total
  (R1 26 bins / 2,085, R3 54 / 5,331, R5 10 / 466, R6 14 / 1,017; none in R2 or R4). They sit in
  along-track rows 3–4, 24–37 and 57–59, the polar turn-arounds and the ends of the occupied
  grid. The threshold only affects this spread statistic, not the region shapes, N or any σ.
  Rationale for a minimum: the sampling sd of a per-bin sd is about σ/√(2(n−1)), ≈ 0.11 °C at
  n = 10 and ≈ 0.023 °C at n = 200 for σ ≈ 0.45 °C, so with a 10-matchup minimum the
  within-region spread is dominated by sampling noise in the sparse bins.
- **§5 pairwise sd on four nested bases (P35, `platform_sd_variants.m`, v2).** sd(A−B) /
  sd(M−B), no clip, in °C:

  | Type | raw | + wind present | + 3×3 valid | + diurnal cut |
  |---|---|---|---|---|
  | 1 ship | 1.337 / 0.863 | 1.293 / 0.858 | 1.373 / 0.839 | 1.288 / 0.777 |
  | 2 drifter | 0.571 / 0.459 | 0.558 / 0.461 | 0.565 / 0.414 | 0.543 / 0.397 |
  | 3 tropical moored | 0.404 / 0.462 | 0.391 / 0.459 | 0.394 / 0.397 | 0.325 / 0.355 |
  | 4 coastal moored | 1.493 / 0.759 | 1.427 / 0.751 | 1.529 / 0.652 | 1.438 / 0.608 |

  No base reaches 2.2 °C; the largest value anywhere is 1.53. "0.4–0.6" for drifters and
  tropical moorings matches the raw base. The source of "1.0–2.2" is not found. On `_lonfix`
  (+ diurnal cut) coastal sd(A−B) falls to 1.061 from 1.438 and ship to 1.110 from 1.288.


## Step 6 — the `.tex` update (2026-10-09, session `edc1aecf`, `cornillon-laptop`)

Every edit, old → new with its source, is in `tex_change_list.md`. The twelve figures were
installed in `LATEX/figures/` (list at the end of that file); Figure 6 (`wind_speed`) is the
before-cut version, and the new Figure 12 (`sd_pairwise_region_season_maps`, Task #18) is
`plot_region_season_sigma_maps(..., 'Quantity','pairwise')`.

Runs behind the numbers, all R2025b from the repo root, D66 period:

- `run_2026-10-09_text_numbers.txt` — `replicate_table2`, `unscripted_text_numbers`,
  `wind_matched_day_night`, `modis_3x3_range_hist`, all `'Generation','lonfix'`. Reproduces
  every value already recorded above (Table 3, the bounds, lenient screen, wind matching,
  1.0048 / 0.41 %), and gives the ΔT₃ₓ₃ statistics: median 0.350, mean 0.446, 99th
  percentile 1.765, max 11.225 °C, deciles 0.155 … 0.830.
- `run_2026-10-09_d45_d47.txt` — `outlier_attribution`, `buoy_clip_gaussianity`,
  `sigma_ratio_bootstrap` on v2 then `_lonfix` (the three now take `'Generation'`). The v2
  half reproduces D45–D47 exactly; the `_lonfix` half supplies the §7.1 *Robustness* numbers.
  These scripts write their caches to the v2 Dropbox folder whatever the generation, so the v2
  run was repeated afterwards to restore them.
- `ISSUE_ANALYSES/Matlab/extra_text_numbers_20261009.m` — R3's daytime share (0.404), the
  pre-clip A−M skewness 0.747 and excess kurtosis 12.40, the tail factor 4.46.
- Computed in the session from the cached `.mat` / `.csv` files (no new run): Table 4 rows
  and every range quoted from it (`region_season_three_way.csv`); the 24-stratum
  correlations of the Task #18 paragraph; ΔT₃ₓ₃ above 3 °C 0.16 % and 283,648 matchups
  below 0.155 °C (`modis_3x3_range.mat`); the D47 elasticities 4.55 / 3.70 / 1.96 on the
  post-clip table (arithmetic on the pairwise sd in the D45–D47 log, which reproduces D47's
  5.90 / 3.49 / 1.84 on the v2 symmetric-clip table).
