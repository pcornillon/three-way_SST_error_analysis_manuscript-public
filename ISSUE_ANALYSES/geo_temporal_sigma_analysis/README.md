# geo_temporal_sigma_analysis

Diagnostic issue folder for the **geographic and temporal analysis of the three-way SST
error σ** (σ_AMSR-E, σ_MODIS, σ_buoy, and the pairwise-difference statistics).

## Functions this issue uses

All scripts live flat in `../Matlab/` or `../Python/` (D22), not in this folder.

| Function | What it does |
|----------|--------------|
| `Matlab/define_sigma_regions.m` | the six σ-homogeneous regions — masks, pixel ranges, latitude band, day/night branch — plus the outlined σ map |
| `Matlab/region_season_three_way.m` | the 24 region × season σ triples, either from the cached seasonal per-bin accumulators (exact, seconds) or by re-reading `matchups_filtered.parquet` (independent check; bootstrap CIs, MAD, per-region clip, subset export). The two paths agree to 3 × 10⁻¹⁵ °C |
| `Matlab/plot_region_season_sigma_maps.m` | the 24 region × season values drawn where they come from, each region a solid block of colour, Equator-at-nadir in magenta. **`'Quantity','threeway'` (default)** — three rows, buoy / MODIS / AMSR-E. **`'Quantity','pairwise'`** — two rows, sd(M−B) over sd(A−B), which invert nothing (Task #18). **`'Layout','stacked'` (default)** stacks rows over four season columns; `'Layout','quads'` gives the older 2×2 quads |
| `Matlab/plot_region_season_sigma_scatter.m` | the 24 strata as points in (σ_AMSR-E, σ_MODIS), colour = region, marker = season, with Pearson/Spearman correlation; `'IsoVAM'` adds contours of constant sd(A−M) and `'Decompose'` switches to the de-constrained axes |
| `Matlab/plot_sigma_appendix_pair.m` | those last two as one two-panel figure — **the scatter the appendix uses** |
| `Python/plot_region_season_sigma_histograms.py` | the same 24 σ triples as three histograms, unweighted and matchup-count-weighted — distribution shape only |

## Conventions (same as the other `ISSUE_ANALYSES/<issue>/` folders)

- **Scripts** live flat in `../Matlab/`, never in this folder (D22). This README is the
  link back to them.
- **Notes** — `*.md` files in this folder (e.g. this README, and analysis notes as they are
  written).
- **Session log** — **not** in this folder. Since the 2026-07-31 migration, session logs
  live in the repo-root `SESSIONS/` directory as
  `<YYYY-MM-DD>_<HHMM>_<TZ>_<host>.md`, one `P##` entry per prompt, plus a line per
  prompt in the root `LOG.md`. See `SESSIONS/2026-07-23_1615_EDT.md` for the format.
  Diagnostic *notes* still belong here; only the per-session record moved.
- **Generated `.mat` outputs** do **not** live in the repo — they go in
  `~/Dropbox/Data/MODIS_L2/three-way-analysis/`, and `ISSUE_ANALYSES/**/*.mat` is
  `.gitignore`d. Default any script's output `.mat` into that folder via
  `fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis')`.
- Changes here **do not alter any manuscript number** unless Peter explicitly asks.

## Scope

How the three-way σ (and the A−M / A−B / M−B statistics) vary with **position** and over
**time** (seasonal / interannual), building on the manuscript's spatial σ maps (§7, Fig. 6)
and zonal-mean Hovmöller (§7, Fig. 7) and on the orbit-position datasets in
`../orbit_position_dependence/`.

## Work so far

**Task #12 — σ in six σ-homogeneous regions × four seasons** (2026-07-29).
Partition the orbit-position grid into six regions that are internally homogeneous in
σ(AMSR-E − buoy), cut the filtered matchups into 6 × 4 = 24 region × season subsets, and
compute σ_AMSR-E / σ_MODIS / σ_buoy for each.

- `../Matlab/define_sigma_regions.m` — the six regions (masks, pixel ranges, latitude band,
  day/night branch) + the outlined σ map.
- `../Matlab/region_season_three_way.m` — the 24 σ triples, either from the cached seasonal
  per-bin accumulators (exact, seconds) or by re-reading `matchups_filtered.parquet`
  (independent check; supports bootstrap CIs, MAD, per-region clip, and writing the 24
  subsets out). The two paths agree to 3 × 10⁻¹⁵ °C.
- **Results: `RESULTS_region_season_sigma.md`** — includes the important caveat that the
  map these regions were drawn on has **orbit-position axes, not lat/lon**, so the regions
  are latitude-band × day/night-branch × scan-position boxes with no longitude constraint.
- Figure: `sigma_regions_map.png`. Outputs (`sigma_regions_c8_r64.mat`,
  `region_season_three_way.{mat,csv}`, `region_season_matchups_c8_r64.mat`) in the Dropbox
  folder above.

**Ways of looking at the 24 numbers** (2026-08-06). Two presentations of the same
section-2 table, neither of which changes any value in it:

- `sigma_region_season_histograms.png` and `..._weighted.png` — distribution shape only,
  from `../Python/plot_region_season_sigma_histograms.py`. Unweighted, all three σ are
  bimodal; weighted by matchup count, only σ_AMSR-E keeps a shape (unimodal,
  right-skewed).
- `sigma_region_season_maps_all.png` — the σ values painted onto the orbit-position grid
  the regions were cut from, from `../Matlab/plot_region_season_sigma_maps.m`.
  `'Combined',false` splits it into three figures
  (`sigma_region_season_map_{AMSRE,MODIS,buoy}.png`). The two magenta lines are the
  Equator at nadir, interpolated from `nadirLat` at along-track rows **15.01**
  (ascending / day) and **46.19** (descending / night).

  **Layout changed 2026-08-07 (Peter, Task #17).** The default is now
  `'Layout','stacked'`: **three rows — buoy, MODIS, AMSR-E — of four season panels
  each**, seasons spaced apart. Two reasons, both his: it is portrait and so fits a
  page better than the old landscape form, and reading down a column shows how nearly
  continuous R1–R4 are, which makes the flatness of the tropics and the seasonal swing
  at higher latitude legible at a glance. The previous arrangement — three 2×2 quads
  side by side, AMSR-E first — is `'Layout','quads'` and now writes
  `sigma_region_season_maps_quads.png` so the two do not overwrite each other.
  `'Tile','row'` still gives the 1×4 form for the quads and single-instrument figures.

  **`'BranchLabels'` (new, default true)** writes **day** and **night** rotated up the
  right-hand edge of the last season panel of each instrument — the SON column in the
  stacked layout — **each centred on its magenta Equator line**, day on the ascending
  crossing and night on the descending one. It labels the
  *branch*, not solar elevation: the lower half of the along-track axis is the
  ascending pass and the upper half the descending one, day and night respectively for
  Aqua's ~13:30 ascending node. Which side of the terminator an individual matchup
  falls on still varies with latitude and season, and at high latitude the naming
  breaks down; Peter's call (2026-08-07) is that the simplification earns its place.
  The magenta Equator lines mark where each label is exactly right.

  **`'Quantity','pairwise'` (new 2026-08-07, Task #18)** draws two rows instead of
  three — sd(MODIS − buoy) over sd(AMSR-E − buoy) — from the `sdAB` / `sdMB` columns,
  writing `sd_pairwise_region_season_maps_all.png`. It exists because the three-way σ
  are *inverted*, not measured, and `σ_A² + σ_M² ≡ Var(A−M)` forces whatever the
  difference variance does not account for onto the buoy. Measured across the 24 strata:
  **corr(σ_buoy, σ_AMSR-E) = +0.785**, and σ_buoy's seasonal spread is 0.029–0.050 °C in
  the high-latitude regions against 0.011–0.013 °C in the tropics — the buoy looks
  seasonally worse exactly where AMSR-E does, which drifting buoys have no obvious
  mechanism for. **Read the pairwise rows carefully though:**
  `sd(X − buoy)² = σ_X² + σ_buoy²`, so the buoy term is added rather than removed.
  sd(A−B) tracks σ_AMSR-E at +0.982 (AMSR-E dominates its sum); sd(M−B) tracks σ_MODIS
  at only +0.272 — so the bottom row reads close to AMSR-E and the top row as
  MODIS-plus-buoy. Default `CLim` there is `[0.3 0.7]`, which saturates nothing.

  **The default colour range is now `[0.1 0.6]` °C, not `[0.1 0.7]`** (Peter,
  2026-08-07). It clips exactly one of the 72 values — R6 in JJA, σ_AMSR-E = 0.628 —
  and renders the other 23 strata far more clearly, MODIS and the buoys especially.
  `'CLim',[0.1 0.7]` restores the non-saturating scale; `'CLim',[]` with
  `'CommonScale',true` gives one auto scale over all three. **The function prints the
  saturation count per instrument on every call** — check that line before reading a
  flat block of colour.
**`NOTES_for_appendix.md`** collects Peter's reading of the scatter — the reference-SST
mechanism for σ_MODIS, the unexplained tropical σ_AMSR-E minimum, the seasonal
high-latitude reversal and the R6 spring–summer bulge — each checked against the table,
with the caveats the appendix has to carry. **Read it before drafting the appendix.**

- `sigma_scatter_sigA_vs_sigM.png` — the 24 strata as points in (σ_AMSR-E, σ_MODIS),
  from `../Matlab/plot_region_season_sigma_scatter.m`. Pearson **r = −0.849**
  (p = 1.6 × 10⁻⁷), Spearman **ρ = −0.838**, least-squares slope **−0.51**. Read with
  care: the three-way estimator itself produces anti-correlation, since σ_A² and σ_M²
  differ only in the sign of V_AB − V_MB, so any error in that difference moves the two
  σ in opposite directions. The plot quantifies the pattern; it does not attribute it.
