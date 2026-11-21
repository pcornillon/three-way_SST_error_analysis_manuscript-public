# Figure 8 (`fig:spatial_sigma`) with Tsamalis's 500- and 200-triplet limits

**Functions and scripts this issue uses**

- `ISSUE_ANALYSES/Matlab/plot_spatial_sigma.m` — run with `'MinN'` and `'Cell'` set as below.
  Changed 2026-10-30 (P4): the square marker size now scales with the cell area,
  `14*(Cell/2)^2`, so 3° and 4° cells tile without gaps; at the default 2° it is 14, as before.

## What was run (2026-10-30 EDT, MATLAB R2025b, by Claude)

```
plot_spatial_sigma('Generation','pcmask5','MinN',500,'OutDir','ISSUE_ANALYSES/spatial_sigma_min500')
plot_spatial_sigma('Generation','pcmask5','MinN',100,'OutDir',<scratchpad>)   % control
```

`pcmask5` is the headline generation (D75, D76) that drew the manuscript's Figure 8. The
`MinN` 100 control reproduces the counts in
`masked_five_region_headline/run_2026-10-19_pcmask5.txt` exactly. Console output is in
`run_2026-10-31.txt`; the test figure is `spatial_sigma.pdf`, a test only — nothing is
installed in `LATEX/figures/`.

## Result

| Minimum N | Cells shown (of 7818 occupied) | Matchups in them (of 2,484,326) | Median cell σ A / M / B (°C) | Cells with NaN σ A / M / B |
|---:|---:|---:|---|---|
| 100 (manuscript) | 5452 | 2,377,155 | 0.299 / 0.232 / 0.209 | 2 / 197 / 137 |
| 200 | 3833 | 2,142,460 | 0.288 / 0.234 / 0.206 | 1 / 75 / 51 |
| 500 | 1409 | 1,372,576 | 0.278 / 0.246 / 0.195 | 0 / 5 / 4 |

At 500 the map is no longer global. What survives is the subtropical North and South
Atlantic, the equatorial Pacific (the moored array), the north-west Pacific near 20–35°N,
and scattered cells elsewhere. The high-latitude bands south of about 40°S and north of
about 45°N, where the manuscript text places the largest `σ_AMSR-E`, are almost entirely
gone, and so is most of the tropical Indian Ocean.

**200 (added 2026-10-30 EDT, P3)** — `spatial_sigma_min200.pdf`, console output in
`run_2026-10-31_min200.txt`; same call with `'MinN',200`. 200 is the sample size below
which Tsamalis finds the random uncertainty underestimated on average. The large-scale
pattern of the 100 map survives: thinner but continuous high-latitude `σ_AMSR-E`
maxima in both hemispheres, the tropical-Atlantic `σ_MODIS` maximum, the coastal and
high-latitude buoy maxima, and part of the Indian Ocean.

**3° and 4° grids at 200 (added 2026-10-30 EDT, P4)** — `spatial_sigma_3deg_min200.pdf`,
`spatial_sigma_4deg_min200.pdf`; console output in `run_2026-10-31_3deg_4deg_min200.txt`.
`plot_spatial_sigma('Generation','pcmask5','MinN',200,'Cell',c)` for c = 3, 4.

| Grid | Cells shown (of occupied) | Matchups in them (of 2,484,326) | Median cell σ A / M / B (°C) | Cells with NaN σ A / M / B |
|---|---:|---:|---|---|
| 2°, N ≥ 100 (manuscript) | 5452 of 7818 | 2,377,155 | 0.299 / 0.232 / 0.209 | 2 / 197 / 137 |
| 3°, N ≥ 200 | 2596 of 3680 | 2,393,041 | 0.304 / 0.231 / 0.216 | 0 / 42 / 24 |
| 4°, N ≥ 200 | 1720 of 2152 | 2,453,119 | 0.311 / 0.231 / 0.218 | 0 / 28 / 11 |

Both cover essentially the same ocean as the manuscript's 2°/100 map and show the same
features (judged by eye): high-latitude `σ_AMSR-E` maxima in both hemispheres, the
tropical-Atlantic `σ_MODIS` maximum, and the Gulf Stream, Brazil–Malvinas and Agulhas
buoy maxima. At 4° the cells centred at ±58° are cut by the ±60° latitude limits.

**Installed (2026-10-30 EDT, P5)** — Peter chose the 3°, N ≥ 200 map for Figure 8, with a
thin continental outline. `plot_spatial_sigma.m` defaults are now `'Cell'` 3, `'MinN'` 200
and `'Coast'` true, so `plot_spatial_sigma('Generation','pcmask5')` reproduces
`LATEX/figures/spatial_sigma.pdf`; console output in
`run_2026-10-31_installed_3deg_min200_coast.txt` (counts identical to the 3° test above).

**Flagged cells and the Hovmöller (2026-10-30 EDT, P6)** — Figures 8 and 9 both now mark
cells/bins with 200 ≤ N < 500 by a black triangle in the upper-right corner (`'Flag'`,
default 500, in both scripts). `plot_hovmoller.m` defaults changed from 2° bands and a
minimum of 10 to 3° and 200, matching Figure 8. `plot_spatial_sigma.m` now draws exact
cell patches (2% overlap, to hide anti-aliasing seams) instead of scatter squares; a
first attempt with `'EdgeColor','flat'` exported a PDF with no cell colours at all.
Console output: `run_2026-10-31_installed_flagged.txt`.

| Figure | Shown (N ≥ 200) | Flagged (N < 500) | Matchups shown (of 2,484,326) |
|---|---:|---:|---:|
| 8, 3° cells | 2596 | 1024 | 2,393,041 |
| 9, 3° × month bins | 3370 of 4841 occupied | 1379 | 2,352,429 |

`plot_spatial_sigma('Generation','pcmask5')` and `plot_hovmoller('Generation','pcmask5')`
reproduce the installed `LATEX/figures/spatial_sigma.pdf` and `hovmoller.pdf`.

## Follow-ups (2026-10-30 EDT, P7)

Functions: `spatial_cell_followups.m` (new), `plot_hovmoller.m` (new `'MonthBin'` option,
default 1). Console output: `run_2026-10-31_followups.txt`.

```
plot_hovmoller('Generation','pcmask5','MonthBin',2,'OutDir',<scratch>)   % -> hovmoller_2month_test.pdf
spatial_cell_followups()                                                 % pcmask5, 3 deg, 24 cells, 1000 draws
```

**2-month Hovmöller (test, not installed).** 2012 of 2452 occupied bins shown, holding
2,442,682 matchups; 452 flagged (N < 500). Monthly: 3370 of 4841 shown, 2,352,429 matchups,
1379 flagged.

**Bootstrap of single 3° cells** (sampling uncertainty only; median over 24 cells, range in
brackets, °C):

| Cells with N near | bootstrap SD, A / M / B | 95 % half-width, A / M / B |
|---|---|---|
| 200 (200–207) | 0.022 / 0.027 / 0.025 (max 0.053 / 0.055 / 0.039) | 0.043 / 0.050 / 0.049 (max 0.099 / 0.106 / 0.078) |
| 500 (496–504) | 0.013 / 0.017 / 0.016 | 0.025 / 0.033 / 0.033 |
| 2000 (1942–2058) | 0.006 / 0.007 / 0.008 | 0.013 / 0.014 / 0.015 |

In 5 of the 24 cells near 200, one σ (MODIS in four, buoy in one) is zero or negative-variance
in more than half of the resamples. All five cells hold 201–205 matchups.

**Latitude profile** (10° bands): the median `ΔT_3x3` is largest at 40–50° in both
hemispheres (0.430 °C S, 0.425 °C N), against 0.290–0.335 °C between 20°S and 20°N. `σ_buoy`
peaks in the same bands (0.334, 0.357 °C, against 0.128–0.185 °C). Both are lower again at
50–60°. This is the opposite of the 1 km 9×9 block spread in `modis_sigma_vs_wind/`, which is
smallest in the poleward bands. The two measure different scales: below ~9 km, and ~30 km.

**Installed (P8, 2026-10-30 EDT):** the 2-month Hovmöller is Figure 9; `plot_hovmoller.m`
now defaults to `'MonthBin'` 2, so `plot_hovmoller('Generation','pcmask5')` reproduces it.

## Flagging by bootstrap half-width instead of N (P9, 2026-10-30 EDT)

Function: `cell_halfwidths.m` (new). Every displayed cell of Figures 8 and 9 (`pcmask5`, 3°, 2-month,
N ≥ 200) resampled 1000 times. Output: `run_2026-10-31_cell_halfwidths.txt`. "Undefined" = more than
2.5 % of draws with a negative variance; those count as flagged under every rule.

Figure 8, cells flagged per panel (AMSR-E / MODIS / buoy):

| Rule | AMSR-E | MODIS | buoy |
|---|---:|---:|---:|
| N < 500 (installed) | 1024 | 992 | 1005 |
| half-width / σ > 10 % | 482 | 1384 | 1596 |
| half-width / σ > 20 % | 19 | 482 | 395 |
| half-width > 0.03 °C | 694 | 1010 | 958 |
| half-width > 0.05 °C | 42 | 275 | 177 |

Of 2596 / 2554 / 2572 cells with a σ. Figure 9 behaves the same way (in the run file).

Median relative half-width is already 8–9 % for MODIS and the buoy in cells with N ≥ 500. The relative
rule flags low-σ cells (buoy: median σ 0.187 flagged vs 0.255 not). The absolute rule flags high-σ
sparse cells (AMSR-E: median σ 0.442, median N 229).

## Installed: flag on half-width > 0.05 °C (P11, 2026-10-30 EDT)

Peter chose 0.05 °C (half a colour-bar division). New `group_bootstrap_halfwidth.m`;
`plot_spatial_sigma.m` and `plot_hovmoller.m` replace `'Flag'` (N) by `'FlagHW'` (default 0.05) and
`'NBoot'` (1000). Defaults reproduce the installed Figures 8 and 9. Output:
`run_2026-10-31_installed_hwflag.txt`. Flagged: Fig. 8 A 42, M 275, B 177 (identical to
`cell_halfwidths`); Fig. 9 A 26, M 200, B 112. Fig. 9 differs slightly from `cell_halfwidths`
because the random stream differs.

Location of the Fig. 8 flags (appended to `run_2026-10-31_cell_halfwidths.txt`):
- poleward of 40°: 74 % / 74 % / 51 % of flagged cells, against 26 % of all shown cells.
- coastal (a coastline vertex in the cell or a neighbour): 38 % / 24 % / 37 %, against 26 %.

## 2026-11-01 (P12): red triangles, grey land; where the flags sit; Figure 11 seasons

Log: `run_2026-11-01_red_triangles.txt`. Figures 8 and 9 redrawn from `pcmask5`
(`plot_spatial_sigma('Generation','pcmask5')`, `plot_hovmoller('Generation','pcmask5')`)
and installed in `LATEX/figures/`. Triangles are red with legs one cell side (`'FlagSize'`
1, half the cell's area; were black, legs 0.45); Figure 8 land is light grey
(`landareas.shp`, drawn over the cells) with a dark-grey coastline. Flag counts unchanged:
Figure 8 42 / 275 / 177, Figure 9 26 / 200 / 112.

Share of flagged Figure 8 cells poleward of 30° (and of all shown cells): AMSR-E 81 % (44 %),
MODIS 92 % (43 %), buoy 58 % (45 %). Poleward of 40°: 74 % (26 %), 74 % (25 %), 51 % (26 %).

Band × season σ from the same table (DJF and JJA only; local winter minus local summer, °C):
σ_AMSR-E is larger in local winter in every drawn band except 0–5°N (−0.010); the separation
is 0.095–0.188 north of 30°N but 0.020–0.055 in the south, where it is largest at 25–35°S.
σ_MODIS: local winter smaller in every band from 5°N to 80°N (−0.013 to −0.127; −0.030 at
30–35°N, −0.016 at 60–70°N); in the south, winter larger at 40–60°S (+0.036, +0.090) and
smaller at 40°S–0° (−0.004 to −0.067).

## 2026-11-02 (P13): seasonal hemispheric contrast; triangles 0.7; Figure 9 as 2 × 2

Log: `run_2026-11-02_season_wind.txt` (pcmask5 filtered table, the 4 seasons × the latitude
bands of Figure 11, strata with N ≥ 2000). Spread of σ over the four seasons: σ_AMSR-E
0.095–0.188 °C poleward of 30°N, ≤ 0.055 °C in every southern band; σ_MODIS 0.10–0.11 at
10–25°N, ≤ 0.052 between 50°S and 15°S, 0.090 at 60–50°S. Mean AMSR-E wind, local winter minus
summer: +2.0 to +3.4 m/s in every band poleward of 30°N, +0.5 to +1.6 m/s at 30–60°S. Mean buoy
SST, winter minus summer: −4.1 to −8.4 °C at 30–60°N, −2.1 to −4.4 °C at 30–60°S. These numbers
are the evidence for the hemispheric-contrast hypothesis in the §7 Figure 11 paragraph.

Figures 8 and 9 redrawn with `'FlagSize'` 0.7 (now the default) and Figure 9 as a 2 × 2 layout;
flag counts unchanged.

## 2026-11-02 (P14): test — latitude profiles beside the Hovmöller rows

`hovmoller_zonal_test.pdf`, from
`plot_hovmoller('Generation','pcmask5','Zonal',<three-way-analysis>/pcmask/zonal_sigma_var.mat)`.
Hovmöller panels stacked 4 × 1; to the right of each σ row, that instrument's band profiles
from Figure 9 (all / day / night) and Figure 10 (by season), on the same latitude axis and
the same 0.1–0.6 °C range as the colour scale; legends in the space beside the N row. The
profiles are the cached ones the paper's Figures 9 and 10 were drawn from (2026-10-27,
`pcmask`, whose band × season σ match the `pcmask5` values recomputed in P12). Not in the
manuscript.

P15 revision of the same test: figure 25 % taller, each pair of profiles in its own tight
sub-layout so the two touch, profile ticks 0.2–0.5 so no labels collide at the shared edge,
all fonts 14 pt, legends in the space beside the N row.

## 2026-11-02 (P16): combined figure installed as fig:hovmoller

`LATEX/figures/hovmoller_profiles.pdf`, from
`plot_hovmoller('Generation','pcmask5','Zonal',<three-way-analysis>/pcmask/zonal_sigma_var.mat)`
(written as `hovmoller_zonal.pdf`, renamed on install). Hovmöller 5/9 of the width, profile
pair 4/9 with a visible gap between its two panels. It replaces the Hovmöller figure and the two
latitude-band figures (`fig:zonal_sigma`, `fig:zonal_sigma_season`); §7 now describes the map and
this figure together, one paragraph per instrument plus the seasonal paragraph.

## One floor for the profiles too (2026-11-02, `LOG.md` P649, D81)

`zonal_sigma_by_season('pcmask', <this folder>, 200, [-70 -60 -50 -40:5:40 50 60 70 80], 'var', 200, 1000)`
rewrote `pcmask/zonal_sigma_var.mat` (the 2,000 version is kept in the session scratchpad, not
the repo); every σ present in both is identical. Then `plot_hovmoller` as above (Figure 8) and
`plot_zonal_sigma_scatter('var', LATEX/figures/sigma_scatter_pair.pdf, 200, 'pcmask')`.
Log `run_2026-11-02_profiles_minN200.txt`. 91 strata (was 88; adds 70°S–60°S DJF 1,451, MAM
1,978, SON 217; JJA < 200). Over the 91: σ ranges unchanged; r(σ_B, σ_A) 0.72, r(σ_B, σ_M)
−0.57, r(σ_A, σ_M) −0.78, r(sd(A−M), σ_A) 0.85, r(sd(A−B), σ_A) 0.96, r(sd(M−B), σ_M) 0.30,
r(f_A, |lat|) 0.83. 70°S–60°S SON ±2 SD: 0.044 / 0.049 / 0.035 °C (A / M / B).

## Panel letters (2026-11-02, `LOG.md` P652)

`plot_spatial_sigma` titles now (a)–(c); `plot_hovmoller` with `'Zonal'` letters row by row —
(a) AMSR-E Hovmöller, (b) all/day/night, (c) by season; (d)–(f) MODIS; (g)–(i) buoy; (j) N.
Redrawn into `p652/` with the same calls as above and copied to `LATEX/figures/`; σ unchanged.
