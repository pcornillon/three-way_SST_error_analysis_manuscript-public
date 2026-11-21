# orbit_position_dependence

Across-track (scan-position) and along-track structure in the three SST differences
(A−M, A−B, M−B). The question this issue opened with: while stepping through
`extract_highvar_cutouts` cases, the statistics of A−M over a 35×35 window around a
matchup were consistently much smaller than the same statistics over a whole orbit —
which suggested the difference depends on **where in the orbit** the matchup sits.

## Functions this issue uses

All scripts live flat in `../Matlab/` (D22), not in this folder.

| Function | What it does |
|----------|--------------|
| `orbit_diff_position_map.m` | the original probe: mean A−M over all pixels of 100 random 2004 orbits (full fields, pre-clip). Found the across-track bias gradient, strongest on the ascending pass |
| `matchup_orbit_position_map.m` | the same map built from the **filtered matchups** rather than full orbits — this is the generator the datasets drive (D18); `orbit_diff_position_map` is explicitly *not* |
| `annual_orbit_position_datasets.m` | one binned orbit-position dataset per year (2003–2010) |
| `seasonal_orbit_position_datasets.m` | four datasets — DJF, MAM, JJA, SON — each pooling that season over the whole record. **Season definition inherits D20 and is not yet confirmed** |
| `plot_annual_std_maps.m` | per-bin σ maps by year, one 3×3 plot per pair |
| `plot_seasonal_std_maps.m` | per-bin σ maps, one four-season quad plot per pair |
| `plot_annual_AB_maps.m` | side-by-side per-year maps of an A−B statistic, all panels on one colour range |
| `plot_grouped_AB_maps.m` | the same with years pooled per group — the per-bin sums are additive across years, so grouping beats down the noise |
| `set_map_range.m` | puts the panels of Figures 1 and 3 on a common colour scale instead of the per-panel percentile default |
| `across_track_bias_sigma.m` | Task #6 finished on the lonfix data (2026-10-09): pooled σ, the 6.2 profile and even/odd split all / day / night, σ after removing the across-track bias several ways, and the year / season stability of the profile. Writes `across_track_bias_profiles.pdf/.png` here and `across_track_bias_sigma.mat` to the Dropbox `lonfix/` cache folder |
| `across_track_sigma_profiles.m` | diagnostic companion to the bias figure (2026-10-09): three-way σ and pairwise sd(A−B), sd(M−B) per 8-px across-track column bin, all / day / night and per study year, raw (not latitude-adjusted). Writes `across_track_sigma_profiles.pdf/.png` here and `across_track_sigma_profiles.mat` to the Dropbox `lonfix/` cache folder |
| `across_track_instrument_profiles.m` | (2026-10-11) latitude-adjusted bias and three-way σ by across-track column, one column per instrument, with **L2eqa (unconvolved) MODIS**, cool-skin corrected; and the same per instrument split across the six regions R1–R6. Rows: bias, sd(M−B), three-way σ (sd row added 2026-10-11 11:26 EDT). `'Modis','1km'` uses the 1 km `regridded_sst_center` instead (D58). Writes `across_track_instrument_profiles_l2eqa` / `_1km` and `across_track_regions_{amsre,modis,buoy}` / `…_1km` (.pdf/.png) here and `across_track_instrument_profiles[_1km].mat` to the Dropbox `lonfix/` cache folder |
| `l2eqa_vs_1km_modis.m` | (2026-10-11) per column bin: sd(1 km − L2eqa MODIS), σ_MODIS for each, and for one raw year the rms spread of the 81 pixels in each 1 km 9×9 block — how much the 10 km average can remove. Prints only; run log `run_2026-10-11_l2eqa_vs_1km.txt` |
| `region_nadir_1km_modis.m` | (2026-10-11) near nadir (l2eqa_col 96–135), per region R1–R6: sd(1 km M − B) and the rms σ of the 1 km pixels in the 9×9 block around the buoy, against mean buoy SST. Joins the raw per-year 9×9 blocks to the filtered rows. Writes `region_nadir_1km_modis.pdf/.png`; run log `run_2026-10-11_region_nadir_1km.txt` |
| `appendix_region_sigma_profiles.m` | (2026-10-11) appendix candidate: three-way σ vs across-track, 3 rows × 6 regions, convolved MODIS (solid) and L2eqa MODIS (dashed); checks swath side and the complete-9×9 subset. Writes `appendix_region_sigma_profiles` and `…_complete9x9` (.pdf/.png); run log `run_2026-10-11_appendix_region_sigma.txt` |

## Figures in this folder

`Figure1.png` (across-track biases), `Figure3.png` (across-track σ),
`across_track_bias_profiles.pdf` / `.png` (Task #6 on lonfix: the A−B and M−B across-track bias profiles, all / day / night and per study year),
`across_track_sigma_profiles.pdf` / `.png` (its σ companion, 2026-10-09),
`sigmas_2003.png`–`sigmas_2010.png` (per-year σ maps), and
`seasonal_std_AB_regions.png`.

## Caveats that carry

- **The maps have orbit-position axes, not lat/lon.** A "region" drawn on one of these
  is a scan-position × along-track box, not a geographic region.
- **No orbit sub-sampling** (D19) — rejected because it would only discard data.
- **Do not call any seasonal result "winter"** until D20 is settled: DJF here is a
  month-of-year composite pooling Dec with Jan–Feb of the *same* calendar year.

## Conventions

- **Generated `.mat` outputs do not live in the repo** — they go to
  `~/Dropbox/Data/MODIS_L2/three-way-analysis/`, and `ISSUE_ANALYSES/**/*.mat` is
  `.gitignore`d.
- **Claude runs MATLAB directly** (`CLAUDE.md`, D31): `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "..."`. The plain `matlab` on `PATH` is an expired R2023a and R2025b needs the arm64 prefix; both parts are load-bearing. Long or interactive jobs are still Peter's.
- **Session records are in the repo-root `SESSIONS/`**, not here; see
  `SESSIONS/2026-07-23_1615_EDT.md`, which is where D18–D20 were promoted from.

## Task #6 completed on the lonfix data — 2026-10-09 20:41 EDT

**Dataset.** `~/Data/three-way/lonfix_derived/matchups_filtered_lonfix.parquet`, the
natural-neighbour longitude-fixed matchups after the full cascade and the iterative 3σ
clip. The D66 study period (Sep 2002 – Aug 2011) is already applied when the table is
built (`read_matchup_year.m` keeps `matchup_source('lonfix').period`); the run reports
dates 2002-09 to 2011-08. Every number below is from one run of

```
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); across_track_bias_sigma('Bootstrap',200);"
```

Day / night is the `is_day` flag, the same one Table 3's Day and Night columns use (the
older `matchup_orbit_position_map` split on `l2eqa_local_hour` instead). Profile machinery
is copied from `matchup_orbit_position_map.m`: 8-px across-track bins, 64-px along-track
bins, the latitude-adjusted across-track term of the two-way fit `d_ij ~ a_i + s_j`,
columns with ≥ 500 matchups, even/odd about pixel 115.5, count-weighted.

### Pooled — reproduces the headline

N = 2,948,911. σ_AMSR-E 0.3702, σ_MODIS 0.2696, σ_buoy 0.2429 °C. Bootstrap (B = 200,
`rng(1)`) 95 % CI widths: 0.0009 / 0.0010 / 0.0010 °C.

### 6.2 redone, with the day/night split (step a)

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 16%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
</colgroup>
<thead>
<tr><th align="left">subset (N)</th><th align="right">Var(b) A−B</th><th align="right">odd A−B</th><th align="right">Var(b) M−B</th><th align="right">odd M−B</th><th align="right">Var(b) A−M</th><th align="right">odd A−M</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>all (2,948,911)</td><td align="right">0.00090</td><td align="right">93 %</td><td align="right">0.00019</td><td align="right">2 %</td><td align="right">0.00122</td><td align="right">73 %</td></tr>
<tr style="background:transparent;"><td>day (1,209,518)</td><td align="right">0.00565</td><td align="right">90 %</td><td align="right">0.00029</td><td align="right">9 %</td><td align="right">0.00565</td><td align="right">82 %</td></tr>
<tr style="background:transparent;"><td>night (1,739,393)</td><td align="right">0.00014</td><td align="right">66 %</td><td align="right">0.00018</td><td align="right">9 %</td><td align="right">0.00047</td><td align="right">23 %</td></tr>
</tbody>
</table>

Var(b) in °C². The v2 result stands on the new data (v2: A−B 92 % odd, Var(b) 0.00085;
M−B 97 % even, Var(b) 0.00018). **The AMSR-E odd signature is a daytime phenomenon**:
Var(b) of A−B is 40 times larger by day than by night, and at night A−B's across-track
structure is smaller than MODIS's. MODIS's even (path-length) profile is the same size
day and night.

### Step 3 — σ with the across-track bias removed (step b)

Each variant subtracts a per-matchup systematic term from every pairwise difference;
all are linear, so the three corrected differences are those of a corrected triple
(A − b_AB, M − b_MB, B). Δ is against the pooled row.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
</colgroup>
<thead>
<tr><th align="left">variant</th><th align="right">σ_A</th><th align="right">σ_M</th><th align="right">σ_B</th><th align="right">Δσ_A</th><th align="right">Δσ_M</th><th align="right">Δσ_B</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>pooled</td><td align="right">0.3702</td><td align="right">0.2696</td><td align="right">0.2429</td><td align="right">—</td><td align="right">—</td><td align="right">—</td></tr>
<tr style="background:transparent;"><td>raw mean per L2eqa pixel column</td><td align="right">0.3688</td><td align="right">0.2690</td><td align="right">0.2430</td><td align="right">−0.0013</td><td align="right">−0.0006</td><td align="right">+0.0001</td></tr>
<tr style="background:transparent;"><td>latitude-adjusted profile, one for the record</td><td align="right">0.3689</td><td align="right">0.2691</td><td align="right">0.2430</td><td align="right">−0.0012</td><td align="right">−0.0005</td><td align="right">+0.0002</td></tr>
<tr style="background:transparent;"><td>raw mean per AMSR-E native scan column</td><td align="right">0.3688</td><td align="right">0.2693</td><td align="right">0.2427</td><td align="right">−0.0013</td><td align="right">−0.0004</td><td align="right">−0.0001</td></tr>
<tr style="background:transparent;"><td><i>control:</i> day and night mean only, no across-track term</td><td align="right">0.3695</td><td align="right">0.2702</td><td align="right">0.2412</td><td align="right">−0.0007</td><td align="right">+0.0006</td><td align="right">−0.0016</td></tr>
<tr style="background:transparent;"><td>raw mean per column × day/night</td><td align="right">0.3662</td><td align="right">0.2696</td><td align="right">0.2411</td><td align="right">−0.0040</td><td align="right">+0.0000</td><td align="right">−0.0017</td></tr>
<tr style="background:transparent;"><td>latitude-adjusted profile, separate day and night</td><td align="right">0.3664</td><td align="right">0.2698</td><td align="right">0.2412</td><td align="right">−0.0038</td><td align="right">+0.0002</td><td align="right">−0.0017</td></tr>
<tr style="background:transparent;"><td><i>upper bound:</i> mean per 8 × 64 orbit-position cell (removes latitude geophysics too)</td><td align="right">0.3564</td><td align="right">0.2650</td><td align="right">0.2400</td><td align="right">−0.0138</td><td align="right">−0.0046</td><td align="right">−0.0029</td></tr>
</tbody>
</table>

The day/night variants carry the day−night mean offset, which is not across-track
structure; the control row isolates it. **Net of that offset, a separate day and night
across-track profile lowers σ_AMSR-E by 0.0031 °C (0.3695 → 0.3664), σ_MODIS by 0.0004
and σ_buoy by 0.0000.** Within each branch, with its own profile: day σ_AMSR-E 0.4027 →
0.3961 (−0.0067), night 0.3445 → 0.3442 (−0.0003); σ_MODIS and σ_buoy change by ≤ 0.0005
on either branch.

### Step 4 — stability across years and seasons (step c)

Study years run Sep–Aug (SY2003 = Sep 2002 – Aug 2003; nine of them). r is the
count-weighted correlation of the stratum's latitude-adjusted profile with the
whole-record profile (day/night strata: with the record's day or night profile).
Δσ_A own = σ_AMSR-E change in that stratum when its own profile is removed.

- **A−B, per study year:** r with the record profile 0.931–0.982 (median 0.969);
  year-to-year r over all 36 pairs 0.836–0.968 (median 0.927); odd fraction 83–97 %.
  Var(b) 0.00072–0.00159 °C² (median 0.00094), largest in SY2004–SY2006 and lower from
  SY2008 on. Δσ_A own −0.0009 to −0.0026 °C.
- **M−B, per study year:** r with the record 0.636–0.951 (median 0.911); year-to-year
  0.241–0.883 (median 0.757). Var(b) 0.00018–0.00051 (median 0.00023); SY2003 is the
  outlier (0.00051, 60 % odd, r 0.636); every other year is 2–21 % odd. The lower r is
  what a profile with sd(b) ≈ 0.014 °C looks like with sampling noise on it.
- **Seasons, both branches pooled:** Var(b) A−B DJF 0.00039, MAM 0.00116, JJA 0.00207,
  SON 0.00071; r 0.88–0.99. Δσ_A own −0.0005 (DJF) to −0.0029 (JJA).
- **Season × branch**, where the AMSR-E effect lives: Var(b) A−B by day DJF 0.00168,
  MAM 0.00773, JJA 0.01362, SON 0.00434, against 0.00012–0.00022 at night in every
  season. Δσ_A own by day −0.0019 (DJF), −0.0091 (MAM), −0.0166 (JJA), −0.0047 (SON); at
  night −0.0003 to −0.0004. Removing the record's single day profile instead of the
  season's own gives −0.0087 (MAM) and −0.0136 (JJA) but +0.0001 in DJF, where the
  record profile is too large for that season's weaker one.

So the **shape** is stable (A−B r ≥ 0.84 between any two years) while its **size**
varies: Var(b) by a factor of about two between years (0.00072–0.00159) and about eight
between daytime seasons (0.00168–0.01362). A single correction profile for the record would be adequate for the pooled σ
and inadequate for season-by-branch strata.

### Verdict

Across-track systematic bias does **not** materially affect the reported global σ.
Removing it lowers σ_AMSR-E by 0.0012 °C with one profile for the record, or 0.0031 °C
allowing separate day and night profiles (net of the day−night mean offset); σ_MODIS by
≤ 0.0005 °C; σ_buoy not at all. That is one to three and a half times the bootstrap CI
width (0.0009 °C), so formally detectable, but a third or less of the ~0.01 °C that §7.1
gives as the scale above which differences between strata are significant, and it rounds
away at the two decimals the headline is quoted to. It **is** material on the daytime
branch: σ_AMSR-E falls by 0.007 °C over all daytime matchups and by 0.017 °C over JJA
daytime matchups.

**Caveat on direction.** The paper reports the satellite σ as lower bounds (D13, the
correlated-error argument). The across-track bias pushes σ_AMSR-E the other way: it is
a systematic term booked as random, so the reported σ_AMSR-E overstates the random part
by the amounts above. The two effects are of different size — §6.6's simulation puts the
low bias at ≈ 8 % for r_AM = 0.2, i.e. ≈ 0.03 °C on 0.37 (arithmetic on the manuscript's
figure, not a run here), against 0.001–0.003 °C globally for this term — so the lower-bound
framing survives, but the text should not say the across-track term "is covered by" it.

The upper-bound row (−0.014 °C) removes every orbit-position-cell mean, which includes
latitude-dependent geophysical bias; it is not an across-track estimate and is listed
only to bound any orbit-position systematic.

### Figure

`across_track_bias_profiles.pdf` — A−B and M−B latitude-adjusted across-track profiles
for all matchups (black), day (orange), night (blue) and each study year (grey). Each
curve carries its own subset's mean offset, so day and night are displaced vertically
by the day−night bias as well as differing in shape.

## Across-track σ profiles — 2026-10-09 21:55 EDT

Diagnostic companion to `across_track_bias_profiles`. Same table (filtered `_lonfix`, D66
period, N = 2,948,911 finite triples, dates 2002-09 to 2011-08), same 8-px column bins,
same colours (all black, day orange, night blue, study years grey). Every number below
is from one run of

```
arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); across_track_sigma_profiles();"
```

Panels: three-way σ_AMSR-E, σ_MODIS, σ_buoy (the `three_way_sigma` inversion of the
three pairwise sample variances in each bin, no further clip); sd(A−B) and sd(M−B),
which involve no inversion; and the count per bin. A bin is drawn only with ≥ 500
matchups in that subset (21 bins pass in every subset, including each study year).
**Raw per-column values, not latitude-adjusted**: the bias figure's two-way additive fit
has no clean equivalent for a variance, so each column's σ carries the latitude mix that
column samples.

Pooled (all matchups) σ 0.3702 / 0.2696 / 0.2429 °C; pooled sd(A−B) 0.4427, sd(M−B)
0.3629 °C. Range over the 21 bins, all matchups: σ_AMSR-E 0.337–0.413, σ_MODIS
0.235–0.365, σ_buoy 0.233–0.267, sd(A−B) 0.422–0.483, sd(M−B) 0.335–0.447.

Count-weighted mean on the x > nadir side minus the x < nadir side (°C):

| subset | σ_AMSR-E | σ_MODIS | σ_buoy | sd(A−B) | sd(M−B) |
|---|---:|---:|---:|---:|---:|
| all | +0.0287 | +0.0015 | +0.0071 | +0.0280 | +0.0063 |
| day | +0.0497 | +0.0040 | +0.0074 | +0.0463 | +0.0085 |
| night | +0.0033 | +0.0042 | +0.0008 | +0.0032 | +0.0038 |

**Reading.** σ_AMSR-E has the same day-only one-sided structure as the A−B bias: by day
it rises from about 0.36–0.38 on the negative side to a peak of 0.473 near +30 px, the
same place as the daytime A−B bias peak; at night it is flat (0.332–0.355). Because the
per-column σ is not de-biased within the column, part of that peak may be the bias
itself varying (with season, latitude, year) inside the column, booked as spread — the
figure cannot separate the two. σ_MODIS is symmetric and U-shaped (≈ 0.24 at nadir, up
to 0.365 at the edges), day and night alike — the even, path-length shape of the M−B
bias, but much larger in σ than in bias. σ_buoy varies little (0.233–0.267) and its
edge rise is what the inversion hands to the buoy from the pair variances.


## Per-instrument across-track bias and σ, L2eqa MODIS, by region — 2026-10-11 11:07 EDT

Run log: `run_2026-10-11_instrument_profiles_l2eqa.txt` (rerun 11:26 EDT with the sd(M−B) row; the numbers are unchanged). Same filtered lonfix matchups
(N = 2,948,911); MODIS is `l2eqa_modis_sst` at the matchup pixel instead of the convolved
`conv_modis_sst_cs`, cool-skin corrected with the same Donlon formula. The matchup set is
the one selected with convolved MODIS (the 3σ clip was on convolved A−M).

- **Bias row.** A buoy's error cannot depend on scan position, so the across-track shape
  of A−B is AMSR-E's and of M−B is MODIS's, each up to a constant (profiles are shown with
  zero count-weighted mean). There is no buoy-only bias; the buoy column shows A−M.
- **Pooled σ change with unconvolved MODIS:** σ_AMSR-E 0.3980, σ_MODIS 0.3002,
  σ_buoy 0.1939 °C, against 0.370 / 0.270 / 0.243 with convolved MODIS. L2eqa − convolved
  MODIS: mean +0.008 °C, sd 0.190 °C.
- **AMSR-E's daytime hump on the positive side is R6** (A−B range 0.39 °C there; σ_AMSR-E
  peaks ≈ 0.57 °C), with a weaker monotonic tilt in R4. Night regions R1, R2 are nearly flat.
- **MODIS (L2eqa):** a W-shaped M−B bias of ±0.03 °C and a U-shaped σ in every region.
- In single-branch regions the day or night curve equals the "all" curve and is hidden
  under it. R5 and R6 each cover only half the swath by definition.

## sd(M−B) row added; 1 km MODIS version — 2026-10-11 11:26 EDT

Every figure in the section above now has a middle row, sd(M−B) per column bin (raw, no
inversion); in the 3 × 3 figure that row is the same panel in all three columns. A
matching set uses the 1 km `regridded_sst_center` (D58) as M, cool-skin corrected, no
distance cut: `across_track_instrument_profiles_1km`, `across_track_regions_*_1km`, run
log `run_2026-10-11_instrument_profiles_1km.txt`. N = 2,948,890 (21 rows lack the 1 km
value); buoy-to-pixel distance median 0.60 km, p90 3.30 km.

| M | σ_AMSR-E | σ_MODIS | σ_buoy | sd(M−B) |
|---|---|---|---|---|
| L2eqa | 0.3980 | 0.3002 | 0.1939 | 0.3574 |
| 1 km | 0.4059 | 0.3399 | 0.1767 | 0.3831 |

All pooled, °C. The across-track shapes are the same with either M: the R6 AMSR-E hump,
the W-shaped M−B bias and the U-shaped sd(M−B) and σ_MODIS. The 1 km value lifts the U by
about 0.03–0.04 °C without changing its shape.

## Bias-removed sd and σ (dotted black) — 2026-10-11 11:34 EDT

The sd and σ rows of all eight figures carry a dotted black line: the "all" curve after
subtracting each matchup's two-way fitted bias a(x) + s(row) from each pairwise
difference, fitted within the subset (all matchups, or the region). a(x) alone is
constant within a column and changes nothing there; what lowers the curve is s(row), the
along-track (latitude / branch) term that varies inside a column. The fit is linear, so
A−M = (A−B) − (M−B) still holds and the inversion stays valid. Pooled values, °C,
raw → bias removed (from the run logs):

| M | σ_AMSR-E | σ_MODIS | σ_buoy | sd(M−B) |
|---|---|---|---|---|
| L2eqa | 0.3980 → 0.3909 | 0.3002 → 0.2959 | 0.1939 → 0.1925 | 0.3574 → 0.3530 |
| 1 km | 0.4059 → 0.3990 | 0.3399 → 0.3360 | 0.1767 → 0.1752 | 0.3831 → 0.3789 |

Largest regional drop: σ_AMSR-E in R6, 0.5476 → 0.5258 (L2eqa). The across-track shapes
are unchanged.

## Why L2eqa σ_MODIS is only ~0.04 °C below 1 km — 2026-10-11 11:55 EDT

`l2eqa_vs_1km_modis.m`, run log `run_2026-10-11_l2eqa_vs_1km.txt`. Near nadir (|x| ≤ 16 px):
σ_MODIS 0.305–0.309 at 1 km against 0.262–0.265 at L2eqa; the variance difference
corresponds to 0.15–0.16 °C, and sd(1 km − L2eqa) is 0.18–0.19 °C. In 2005's raw rows the rms spread of
the 81 pixels in a complete 9×9 block is 0.17–0.21 °C near nadir — pixel noise *plus* real
<9 km structure, so an upper bound on what averaging can remove. Averaging removes the
pixel-independent part (~0.16 °C) and nothing else; the remaining ~0.26 °C (≈ 73 % of
the 1 km error variance) is shared by every pixel in a 10 km cell and is untouched by
averaging. The removed part is about the same across the swath (0.15–0.18 °C) because even
the ~12 pixels of an edge cell average out ~92 % of white-noise variance. The U shape is
therefore in the correlated part.

## Near-nadir 1 km sd(M−B) and in-block σ by region — 2026-10-11 19:52 EDT

`region_nadir_1km_modis.m`; 867,533 near-nadir matchups, 867,085 joined to a 9×9 block,
565,284 blocks with ≥ 41 of 81 valid pixels, 270,272 complete. The 9×9 block is centred on
the buoy's 1 km pixel; it stands in for the L2eqa cell, whose membership is not stored.

| Region | mean SST | sd(M1−B) | rms block σ (≥41 valid) | (complete) |
|---|---|---|---|---|
| R1 | 14.66 | 0.299 | 0.158 | 0.152 |
| R2 | 26.42 | 0.369 | 0.159 | 0.147 |
| R3 | 19.22 | 0.367 | 0.162 | 0.154 |
| R4 | 26.46 | 0.345 | 0.133 | 0.125 |
| R5 | 14.15 | 0.294 | 0.141 | 0.134 |
| R6 | 16.52 | 0.300 | 0.144 | 0.138 |

sd(M1−B) is higher in the warm regions and R3; the in-block σ is 0.13–0.16 in every region
and does not follow SST (R1 and R2 have equal in-block σ but differ by 0.07 in sd(M1−B)).

## Appendix candidate: σ by region, convolved and L2eqa MODIS — 2026-10-11 20:40 EDT

`appendix_region_sigma_profiles.m`. σ_MODIS is U-shaped in every region for both the convolved
(~50 km) and the L2eqa (10 km) MODIS; convolved runs ~0.02–0.04 °C below L2eqa. Restricted to
matchups whose 9×9 1 km block is complete (983,631, 33.4 %), the U is unchanged and the
convolved and L2eqa curves become nearly identical — the U is not sub-cell cloud, and the
convolved/L2eqa gap in the full set comes from partly cloudy cells.

**Swath side.** On 22,381 daytime (ascending, northbound) orbits within 30° of the equator,
longitude decreases with `l2eqa_col` in 97.1 % (median −0.099°/px). Higher `l2eqa_col` — the
"positive" side of every across-track figure here, and region R6 — is therefore **west, the
left-hand side of the northbound track**. The manuscript's "right half-swath" for R6 refers to
the grid's image layout, not to the direction of flight.

### Appendix candidate, revised 2026-10-12

Peter's P13 (session log `2026-10-09_2020_EDT_cornillon-laptop.md`): the y axis is fixed at 0–0.6 °C in every panel, and a third MODIS curve (the 1 km pixel nearest the buoy, three-way with AMSR-E and buoy) is drawn dash-dot. 21 matchups with a non-finite 1 km value are dropped from all three curves (N 2,948,890). The largest per-bin σ is 0.576 °C (σ_AMSR-E), so nothing is clipped. Run log: `run_2026-10-12_appendix_region_sigma_1km.txt`. The complete-9×9 version stays a diagnostic; the paper does not threshold on it.
