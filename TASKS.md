# TASKS.md — `three-way_SST_error_analysis_manuscript`

A first draft was completed; it is being revised for content and
presentation concerns. The tasks here are the work that came out of that.

The universal rules — `Status:` values, never reopening a task, never fabricating a
number — are in `~/.claude/CLAUDE.md` and are not repeated here. Project context is in
`CLAUDE.md`; methodology decisions are `D##` in `DECISIONS.md`.

**Governing principle:** propose structural changes for approval — never apply them
unasked. Only make the changes actually requested.

**Prerequisite for any analysis task:** read access to this repo and to
`~/Dropbox/Data/MODIS_L2/matchups_v2/`, which holds the per-year matchup parquet
files. Diagnostic work lives under `ISSUE_ANALYSES/<issue>/`; manuscript
edits live in `LATEX/sections/`. A diagnostic task records where its code and outputs live.

**Numbering note.** Tasks #1–#11 carry their original numbers, unchanged by the
2026-07-31 migration. The pre-migration file is `PRE_CONVERSION/TASKS.md`.

---

## Task #1 — Extract the matchup data from the matchup dataset

**Status:** done (2026-07-17) — `matchups_combined.parquet` (951 MB, 14,142,219 rows)
is present in `~/Dropbox/Data/MODIS_L2/matchups_v2/`.

Read each `matchups_yyyy.parquet` (2002–2011), keep every row where `buoy_sst`,
`l2eqa_amsre_sst` and `l2eqa_conv_modis_sst` are all non-NaN, and build one combined
parquet with all the original columns.

## Task #2 — Are the bootstrap σ uncertainties too small?

**Status:** todo — Peter, 2026-10-09: keep the bootstrap material for now; he may pull it
once he has read the complete manuscript. Earlier note: **this is the live agenda.** See `STATUS.md`'s active thread for
the five open questions staged for the discussion.

Read Section 6.5 (Bootstrap confidence intervals) and Section 7.1 (Global three-way
errors), with particular attention to the last paragraph before "Robustness across
estimators". Peter's concern: the uncertainties on the σ values that come out of the
bootstrap are implausibly small (≲ 0.002 °C). D12 is explicitly **under review** and
must not be treated as settled.

---

# Diagnostic tasks

> Exploratory cross-checks on the AMSR-E − MODIS difference structure, feeding Task #2.
> Code and outputs live under `ISSUE_ANALYSES/`.
> **None of these changes a manuscript number.**

## Task #3 — Skewed (>3σ) AMSR-E − MODIS difference case studies

**Status:** done (2026-07-22) — `SESSIONS/2026-07-21_1441_EDT.md`, P1 and P5.

Sample matchups from the heavy tails of the AMSR-E − convolved-MODIS difference and
pull the surrounding SST fields so the physical cause of each outlier can be
inspected. Fixed the interactive display (key-nav focus bug), added a black dot at the
matchup pixel, moved to a 4-panel view (AMSR-E, MODIS, difference, difference
histogram) and 65×65 cutouts.
Code: `skewed_AMSR-E_MODIS_differences/Matlab/extract_skewed_cutouts.m`.

## Task #4 — Well-matched but locally-variable cutouts

**Status:** done (2026-07-22) — `SESSIONS/2026-07-21_1441_EDT.md`, P3, P5, P6, P16.

The counterpart to #3: matchups where AMSR-E and MODIS agree well (|d − μ| < 0.1σ) yet
the convolved-MODIS field has high local variability (std of `modis_rss` in a 33×33
window > 0.5 °C). 65×65 cutouts, 4-panel display with a multi-row header.
Code: `skewed_AMSR-E_MODIS_differences/Matlab/extract_highvar_cutouts.m`.

## Task #5 — Orbit-position dependence of the AMSR-E − MODIS bias

**Status:** done (2026-07-22) — `SESSIONS/2026-07-21_1441_EDT.md`, P16, P21–P23.

Accumulate A − M (and |difference|) by pixel location over 100 random 2004 orbits, to
test whether the bias depends on where in the orbit a pixel sits. **Result:** a clear
cross-scan (across-track) bias gradient plus along-track/latitude structure, strongest
on the **ascending (day) pass, ~70°S–10°S**. Uses the dense full-orbit fields,
pre-clip, all pixels.
Code: `orbit_position_dependence/Matlab/orbit_diff_position_map.m`.

## Task #6 — Orbit-position dependence in the FILTERED matchup data

**Status:** done (2026-10-09) — finished on the `_lonfix` matchups, D66 period, by
`ISSUE_ANALYSES/Matlab/across_track_bias_sigma.m`; results in
`ISSUE_ANALYSES/orbit_position_dependence/README.md` ("Task #6 completed on the lonfix
data"); a passage added to §7.1 after the bootstrap paragraph. Superseded status: steps 6.1 and 6.2 done, 6.3 preview only,
day/night split and steps 3–4 outstanding. Context that used to live in
`HANDOFF.md` is now in `STATUS.md`'s active thread; the file itself is in
`PRE_CONVERSION/`.
Code: `orbit_position_dependence/Matlab/matchup_orbit_position_map.m`.
Log: `SESSIONS/2026-07-22_1619_EDT.md`, P1–P3.

Move the analysis from Task #5's full-orbit pre-clip fields onto the **fully filtered
matchup table**, because that is what actually drives the headline σ. Matchups are
sparse points, so this is a **binned** map (across-track column × along-track /
latitude), not a dense-field average.

**Why it matters.** With `σ_A² = ½(V_AM + V_AB − V_MB)`, a deterministic across-track
bias `b(x)` carried by one instrument inflates **only that instrument's** three-way σ,
by `Var(b)` over the sampled scan positions — the other two are unchanged. That is a
systematic error being reported as random, and it bears directly on Task #2.

- **6.1 binned map — done** (2026-07-22). N = 2,892,670 filtered matchups occupy
  columns 32–207 of the 232-px grid; AMSR-E's swath is narrower than the MODIS L2eqa
  grid.
- **6.2 attribution — done for instrument identification** (2026-07-22). Decomposing
  the latitude-adjusted across-track profile into components even and odd about nadir
  separates the two instruments almost completely: **A−B is 92% odd** (left–right
  antisymmetric, zero at nadir — an azimuthal/conical-scan signature, so **AMSR-E**),
  **M−B is 97% even** (symmetric in |scan angle| — path-length / view-zenith, so
  **MODIS**). Var(b): A−B 0.00085 °C², M−B 0.00018 °C². **Day/night split still to
  run.**
- **6.3 σ impact — preview only.** Those Var(b) imply σ_AMSR-E 0.37 → 0.3689
  (−0.0012 °C) and σ_MODIS 0.27 → 0.2697 (−0.0003 °C) — comparable to the quoted 95%
  bootstrap CI width (≲ 0.002 °C, §7.1), so it demonstrates Task #2's point while
  being an order-10⁻³ effect.
- **Remaining:** (3) reproduce the three-way σ pooled vs after removing the
  across-track-position mean; (4) seasonal/annual control across all years. Only then
  (5) propose a manuscript subsection — approval-gated.

## Task #7 — Revisit: >3σ outliers near AMSR-E NaN regions

**Status:** todo (deferred)

While scanning the >3σ A−M case studies in Task #3, a surprising number of outliers
sat near **NaN regions in AMSR-E** rather than, as expected, near clouds in MODIS.
Revisit with the pre-clip data and characterise it: proximity-to-AMSR-E-NaN vs
proximity-to-MODIS-cloud for the tail population. Bears on the heavy-tail
interpretation in §6.4 and on Task #2.

## Task #8 — Variance of AMSR-E and MODIS relative to in-situ SST

**Status:** blocked — on Peter's run to confirm the figure renders as intended. The
code is written and `checkcode`-clean. (Recorded as `doing` before the migration; it
is waiting on Peter, not interrupted mid-edit.)
Code: `orbit_position_dependence/Matlab/matchup_orbit_position_map.m` — new
`plot_figure3` plus `std_map` / `pooled_std` helpers, called at the end of
`plot_results`; and `Matlab/set_map_range.m`.
Log: `SESSIONS/2026-07-23_1615_EDT.md`, P1–P2.

Add a Figure 3 plotting the standard deviation of A−M, A−B, M−B and the matchup count
per bin — identical in presentation to Figure 1 — occupying the upper 75% of the
figure, with a line drawing of the whole-orbit σ versus scan-line position beneath.

- **Done (2026-07-23):** `tiledlayout(4,4)`; upper 75% = per-bin std(A−M), std(A−B),
  std(M−B) and count maps, same along-track-vertical / nadir-latitude presentation as
  Figure 1, sequential colour because std is a magnitude; lower 25% = the across-track
  σ profiles (`profSD*`) vs scan-line position. Reads from the cached running sums
  (`sum*`, `sumsq*`, `count`, `profSD*`), so **no rebuild** —
  `matchup_orbit_position_map('Plot', true)` now raises three figures.
- **Also (2026-07-23, P2):** `Matlab/set_map_range.m`, a standalone helper to set the
  colour range (`clim`) of the difference maps in Figures 1 and 3 after they are drawn.
  `set_map_range(W)` sets every map to centre ± W (the main use), `[LO HI]` an absolute
  common range, `{a,b,c}` per-panel A−M / A−B / M−B, `[]` resets; `'Kind'` selects
  Figure 1 (`mean`) or Figure 3 (`std`). Map axes are tagged at draw time; default
  appearance unchanged.

## Task #9 — Annual and seasonal orbit-position dataset generators

**Status:** blocked — on Peter's runs of the two generators, and on his confirmation of
**D19** (no orbit sub-sampling) and **D20** (DJF as a month-of-year composite rather
than the Dec+Jan/Feb winter). Both were flagged on 2026-07-23 and neither has been
answered. (Recorded as `doing` before the migration; it is waiting on Peter.)
Code, all in `orbit_position_dependence/Matlab/`:
`annual_orbit_position_datasets.m`, `seasonal_orbit_position_datasets.m`, plus
`'Months'` / `'Label'` options added to `matchup_orbit_position_map.m`.
Log: `SESSIONS/2026-07-23_1615_EDT.md`, P3.

Determine whether there are trends in the biases and standard deviations over the
years of the record, and whether there are seasonal differences. Two generators: one
producing the annual datasets behind Figures 1 and 3 for each year, one producing four
seasonal datasets.

- **Done (2026-07-23):** both generators written, both driving
  `matchup_orbit_position_map` (D18).
  - `annual_orbit_position_datasets.m` — loops years (default 2002:2011; pass
    2003:2010 for eight full years), one binned dataset per year →
    `..._all_<year>_c8_r64.mat`. Returns `A(k).year/.S`; prints per-year N,
    occupied bins and cache path.
  - `seasonal_orbit_position_datasets.m` — four datasets DJF/MAM/JJA/SON pooled over
    the record (or a `'Years'` subset) → `..._all_<SEASON>_c8_r64.mat`. Returns
    `A(k).season/.months/.S`.
  - `matchup_orbit_position_map.m` gained `'Months'` (filters the `month` column) and
    `'Label'` (clean cache tag). `checkcode` clean; argument forwarding smoke-tested
    against a nonexistent file, which raised the expected error. **Not run on real
    data** — Peter runs MATLAB.
- **Next, and deliberately not part of this task:** the actual trend and seasonal
  *comparison* over the generated datasets — biases and σ versus year, and the
  DJF/MAM/JJA/SON differences. That is Task #13 below.

## Task #10 — Per-year and grouped map plotting tools (A−M / A−B / M−B)

**Status:** done (2026-07-24) — `SESSIONS/2026-07-23_1615_EDT.md`, P5–P6. That log
runs from 2026-07-23 to 2026-07-29, so it carries #10 and #11 as well. Code in
`orbit_position_dependence/Matlab/`:
`plot_annual_AB_maps.m`, `plot_grouped_AB_maps.m`.

Side-by-side maps of a pairwise-difference statistic over the annual and pooled
orbit-position datasets from Task #9, for reading trends and noise structure.

- **`plot_annual_AB_maps(years, …)`** — one panel per year, shared colour range. Four
  views via `Stat` × `Anomaly`: σ, σ − entire-period, mean, mean − entire-period. The
  entire-period reference is the `_allyr_` pooled dataset (`'RefYears'` overrides).
  `'Pair'` defaults to `AB`, also accepts `AM` / `MB`.
- **`plot_grouped_AB_maps(groups, …)`** — `groups` is a cell of year vectors, one
  pooled panel each, combined by summing the additive per-bin `sum` / `sumsq` /
  `count`, which is the exact pooled statistic and beats down noise. `'Normalize'`
  **divides** by the entire-period σ (a ratio), where the annual script subtracts.
- Both verified headless against the real caches; `checkcode` clean.

## Task #11 — Standard-deviation map figures: colormap/range options, entire-period plots

**Status:** done (2026-07-29) — `SESSIONS/2026-07-23_1615_EDT.md`, P7–P8. Code in
`orbit_position_dependence/Matlab/`: `plot_seasonal_std_maps.m`,
`plot_annual_std_maps.m`.

Per-bin std maps of A−M, A−B, M−B by orbit position (seasonal quad, annual 3×3), read
directly from the seasonal and annual `.mat` caches.

- **`'Colormap'`** (default `jet`; a name or an N×3 array) applied to every figure,
  replacing a broken `colormap(jet)` line that recoloured only one subplot.
- **`'Range'`** per-pair colour limits `{[lo hi]_AM, [lo hi]_AB, [lo hi]_MB}` (empty →
  auto), applied to a pair's main figure and its entire-period plot.
- **Two-line subplot titles** with the pair difference bolded.
- **Entire-period plots:** seasonal adds three single-panel figures (all four seasons
  combined) plus an "ALL" pooled row; annual adds three single-panel pooled (2003–2010)
  σ figures.
- **Relocated 2026-07-29** from a repo-root `MATLAB_scripts/` folder into
  `orbit_position_dependence/Matlab/` via `git mv`, history preserved;
  `MATLAB_scripts/` removed.
- Verified headless (seasonal 6 figures, annual 7); `checkcode` clean.

## Task #12 — Three-way σ in six σ-homogeneous regions × four seasons

**Status:** done (2026-07-29). Code: `ISSUE_ANALYSES/Matlab/`
`define_sigma_regions.m`, `region_season_three_way.m`. Results:
`geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md`, `sigma_regions_map.png`.

Peter's spec: from the entire-period σ(A−B) panel of `plot_annual_std_maps` (`maps{9}`, k=2),
define six regions of similar σ, cut the filtered matchups into 6 regions × 4 seasons = 24
subsets, and get σ_AMSR-E / σ_MODIS / σ_buoy for each.

- **Correction carried in the results note:** that map's axes are **orbit position**
  (across-track bin × along-track bin), **not 2°×2° lat/lon**. So the regions are not lat/lon
  polygons: no longitude constraint at all (each spans −180…+180, verified), the vertical axis
  crosses each latitude twice (ascending rows 3–29 = day, descending 32–59 = night, verified
  against `l2eqa_local_hour`: R1/R2 0 % day, R4/R5/R6 100 %, R3 40 %), and the R5/R6 split is
  left/right **half-swath**. Regions are therefore defined as `l2eqa_col` × `l2eqa_row` ranges —
  the map's own selector — with latitude band and branch reported as consequences.
- Regions: R1 rows 52–59, R2 42–51, R3 20–41, R4 line(col)–19, R5/R6 rows 3–(line−1) split at
  across-track bin 14/15. The R4/R5/R6 boundary "dark blue line" is column-dependent (row 10 on
  the flanks, arching to 14 over the σ lump at col 19, row 8) and is detected as the highest row
  in 9–15 with σ(A−B) ≥ 0.405 °C. **Assumption:** the line row belongs to R4; R5/R6 start below
  it. The six regions tile the grid — all 2,892,670 filtered matchups land in exactly one.
- σ computed two ways: pooling the cached seasonal per-bin `sum`/`sumsq`/`count` (exact, seconds)
  and re-reading `matchups_filtered.parquet` + `three_way_sigma` (independent, supports bootstrap
  / MAD / per-region clip / writing the 24 subsets). **Agree to 3 × 10⁻¹⁵ °C**; the same machinery
  over the whole grid returns 0.3737 / 0.2701 / 0.2429 = the manuscript headline. No negative
  recovered variance in any stratum.
- Headline observation: **R5 vs R6** — same latitudes, season and local time, opposite half-swath —
  gives σ_AMSR-E 0.447 vs **0.628** in JJA with mean A−B flipping −0.174 → +0.255 °C. The Task #5/#6
  across-track asymmetry landing on a three-way σ. σ_MODIS is the stable member (0.147–0.313) and
  varies inversely to σ_AMSR-E; σ_AMSR-E and σ_buoy rise together at high latitude while σ_MODIS
  falls, which is also what correlated A/B errors would produce — untested either way.
- Verified headless in R2025b (R2023a's licence has expired); `checkcode` clean. Outputs
  (`sigma_regions_c8_r64.mat`, `region_season_three_way.{mat,csv}`,
  `region_season_matchups_c8_r64.mat`, 49 MB) in the Dropbox folder. Change no manuscript number.
- **Region overlay on `plot_seasonal_std_maps.m`** (2026-07-30). Every panel it draws — the four
  seasonal maps of each pair's quad *and* the three entire-period maps — now carries the six
  regions as thick black outlines, with each region annotated at its centre (black, at the panel
  title's font size, as asked) with `N`, the mean of the plotted difference, and the three-way
  σ triple for that region *in that panel's season*. All of it comes from the same per-bin
  accumulators the maps are drawn from, so nothing is re-read and the numbers match
  `region_season_three_way` exactly (verified). New options `'ShowRegions'` (default true),
  `'Regions'`, `'RegionLineWidth'`, `'SigmaShow'` (`'all'|'pair'|'none'`), `'LabelBackground'`;
  `ST.regionStats` returns the annotated table and it is printed. Two presentation changes were
  needed to make it legible: the labels are held to three short lines and the figures are
  enlarged ~25 % when the overlay is on (at title font size a wordier label buries the map —
  R5/R6 are only 7–11 along-track bins tall and sit side by side). The entire-period super-title
  was also split across lines; it was being clipped before. Sample: `seasonal_std_AB_regions.png`.
- **Overlay refinements** (2026-07-30, Peter's review of the first version): default `'Colormap'`
  changed `jet` → **`parula`** for this script (the annual script still defaults to `jet`); labels
  drop the white backdrop (`'LabelBackground'` now defaults **false**) and shrink by 2 pt
  (`'LabelFontDelta'`); and the outlines no longer trace unsampled cells. The new rule: sides
  follow the sampled column extent, **top and bottom run straight across** immediately beyond the
  outermost sampled along-track row (no crenellation from the sparse rows 3, 58–59), and the
  **interior polar gap is not traced** — the boundary steps in once to a single vertical line
  immediately left of the leftmost sampled cell in that band (`'GapFraction'` sets what counts as
  sparse). The stepped R4/R5/R6 σ boundary and the R5/R6 half-swath split are region geometry, not
  sampling artefacts, and are drawn unchanged.
- **Second review pass** (2026-07-30): default `'Range'` is now `{[0 1],[0 1],[0 1]}` — the muted
  colours are deliberate, so the black annotations read (pass `'Range',{}` for the old ClipPct
  auto scale); labels up 1 pt (`'LabelFontDelta'` −2 → −1); the magenta equator contour thinned
  1.4 → 0.75. The interior-gap indentation was **dropped**: each region is simply clipped to the
  bounding box of its sampled cells, so R3 shows no notch. Label placement is now the middle of
  the region's along-track extent (R3 centred, as asked), centred horizontally on the widest run
  of across-track bins deep enough to hold the label — which is what shifts R4's numbers left of
  the R6 lump arching into it.
- **Third review pass** (2026-07-30): annotation reduced to two lines, `N = <count>   μ = <mean>`
  (was `bias`, now μ, 2 decimals) over `σ = a/b/c`; the region NAME moved out of the stats block
  to the region's lower-left corner; and the R1–R3 statistics are centred in the left half of
  their region. New per-region presentation options, each a 1×6 cell array (empty entry → default)
  or a single value for all six: `'LabelFontSize'`, `'LabelColor'`, and `'LabelPlace'`
  (`'left'|'centre'|'right'|'auto'`, default `{'left','left','left','auto','auto','auto'}`).
  Tightened after review: one space less between `N` and `μ`, spaces around the slashes in the σ
  list, and the region name in the **lower-right** corner. Panel titles now read `Winter (DJF)`
  etc. (`'SeasonNames'`; the defaults are **northern**-hemisphere names while every panel pools
  both hemispheres — flagged in the code and to Peter). Added `'LabelNudge'`, a per-region
  `[dx dy]` offset in characters and text lines, defaulting to `[3 -1]` for R6 so its statistics
  clear the R5 divider in the 2×2 quads.
- Open: bootstrap CIs on the 24 triples (Task #2 — the CI still measures only sampling noise);
  Task #6.3 σ-impact test per region; a genuinely geographic (lat/lon) version of the partition.
- Committed on `origin/main` (Task #12 commits `5bf2459`, `8f58fc0`); merged into the migrated
  spine on 2026-07-31.

## Task #13 — The trend and seasonal comparison itself

**Status:** todo — blocked in practice on Task #9's datasets existing, which needs
Peter's runs.

Task #9 built the *generators*; this is the analysis they were for. Read trends across
the per-year datasets and differences across the four seasonal datasets — across-track
odd-amplitude and pooled σ versus year and versus season. Flagged as a candidate at
the end of the 2026-07-23 session and never numbered until the 2026-07-31 migration.

**Depends on D20 being settled** before any result is described as seasonal: as
things stand, DJF is a month-of-year composite, not meteorological winter.

## Task #14 - Correlated uncertainties

**Status:** doing (started 2026-08-06) — **all four experiments run**; the appendix is
the remaining deliverable, plus Peter's read of the new §7.1 paragraph (D21).
Code: `ISSUE_ANALYSES/Matlab/correlated_sigma_simulation.m` and
`plot_correlated_sigma_simulation.m`.
Notes: `ISSUE_ANALYSES/correlated_uncertainties/README.md`.
Figure: `ISSUE_ANALYSES/correlated_uncertainties/correlated_sigma_exp1_one_sigma_increasing.png`.
Cache: `~/Dropbox/Data/MODIS_L2/three-way-analysis/correlated_sigma_exp1_one_sigma_increasing.mat`.
Log: `SESSIONS/2026-08-06_1145_EDT_cornillon-laptop.md`, P1–P2.

**Experiment 1 result (2026-08-06).** Recovered σ tracks the input σ to ≤ 0.0006 °C at
every one of the 10 cases, as the uncorrelated-error algebra requires. The finding is
in the uncertainty: **the bootstrap standard deviation matches the empirical spread
over 500 independent realizations to within 0.95–1.05 across all 10 cases and all
three instruments.** In an idealized Gaussian world with independent matchups, the
bootstrap is honest — so the ≲ 0.002 °C intervals of §6.5 / §7.1 are not too small
*for what they measure*. Whatever is wrong in Task #2 has to come from an assumption
the simulation does not yet break: heavy tails (§6.4, kurtosis ≈ 17), correlated
satellite errors (Experiment 3), or correlation between matchups. Run time 122 s.

Investigate the impact of a correlation between the measurements of two of the three
instruments on the three-way estimate of their uncertainties, and write it up as an
appendix to the manuscript.

Run the experiments below, **stopping after each one** so Peter can approve the plot
before the next is built — the subsequent plots are similar, so an early correction is
cheap. All code is MATLAB, flat in `ISSUE_ANALYSES/Matlab/` (D22):
`correlated_sigma_simulation.m` builds the experiments,
`plot_correlated_sigma_simulation.m` draws them.

**Settled parameters** (2026-08-06). Instrument 1/2/3 = AMSR-E / MODIS / buoy.
σ_AMSR-E sweeps 0.30 → 0.63 °C, σ_MODIS sweeps 0.15 → 0.31 °C, σ_buoy is fixed at
0.18 °C. Every sweep is **10 points including both endpoints** (`linspace`), not
"steps of (b−a)/10". Each case draws 100,000 triples; the bootstrap uses B = 1000
resamples. These σ ranges are close to the measured spread across the 24 region ×
season strata of Task #12.

**The realization design** (added 2026-08-06, replacing one realization per case).
One realization per case yields a bootstrap error bar with nothing to check it
against, and with uncorrelated errors the three-way estimator is exactly unbiased for
any σ triple — so the point estimates in the r = 0 experiments are a foregone
conclusion and the error bars are the entire content. Each case therefore runs R = 500
independent realizations, of which the first 10 also get a full bootstrap. The figure
compares the **bootstrap CI width against the empirical scatter of the estimate across
realizations**: if the bootstrap is honest they coincide, and if it is not, the gap is
the result. That is what makes these experiments bear on Task #2.

### The four experiments

Renumbered twice on 2026-08-06. First to six, interleaving a sampled-true-SST variant
after each of the original three; then to **four**, once the sampled-T variants were
measured to be exact duplicates (see below) and Peter kept only one of them as the
demonstration.

| # | σ_AMSR-E | σ_MODIS | σ_buoy | r | true SST | was |
|---|---|---|---|---|---|---|
| 1 | 0.30 → 0.63 | fixed | 0.18 | 0 | Gaussian | old 1 |
| 2 | 0.30 → 0.63 | 0.15 → 0.31 | 0.18 | 0 | Gaussian | old 2 |
| 3 | 0.30 → 0.63 | 0.15 → 0.31 | 0.18 | 0 | **sampled** | new — the invariance demo |
| 4 | 0.42 | 0.33 | 0.18 | 0 → 1 | Gaussian | old 3 |

Experiment 3 must return exactly what Experiment 2 returns; that is its whole purpose.
`correlated_sigma_simulation(3)` sets `'TrueSST','buoy'` by default for this reason.

For each case, estimate all three σ by the three-way approach of the manuscript, get
their uncertainties by bootstrap, and plot the estimates as a line drawing with error
bars, saved as PNG for the manuscript. The per-experiment approval gate was dropped
once the figure format was approved at Experiment 1 (Peter, 2026-08-06).

**Experiment 4's fixed σ.** First run at the low ends (0.30 / 0.15), then re-run at
Peter's instruction with **0.42 / 0.33** — the values §7.1's buoy bound implies at a
nominal 0.15 °C drifter accuracy (D21). These are now the defaults for experiment 4
inside `correlated_sigma_simulation`, while experiment 1's fixed MODIS value stays at
the low end.

**Experiment 4's analytic trap.** The recovered MODIS variance is σ_M(σ_M − r σ_A), so
it turns **negative** for r > σ_M/σ_A and `three_way_sigma.m` returns NaN. The
simulation keeps the signed variance so those cases are reported rather than dropped.
At 0.42 / 0.33 that crossing sits at r = 0.79 rather than 0.50. Note also that the buoy
bound excludes r ≳ 0.36 on physical grounds, so most of the sweep is there for
completeness rather than realism.

### The true SST cancels — measured, 2026-08-06

**The sampled-true-SST experiments cannot differ from their Gaussian counterparts by
any amount** (which is why only one of the three was kept, as Experiment 3).
In the manuscript's additive model with unit sensitivities (Equation `tc_model`), the
true SST cancels *pointwise* from every pairwise difference — `A − M = e_A − e_M`, and
likewise for the other two — and the three-way inversion uses nothing but the variances
of those differences. The distribution of T is therefore irrelevant to every recovered
σ, every bootstrap interval and every realization spread.

Verified rather than asserted: with one fixed set of error draws (N = 100,000,
σ = 0.42 / 0.27 / 0.18) and three different true-SST fields — real buoy SSTs
(sd 6.70 °C, range −1.30 to 32.70), Gaussian (sd 4.99), and a constant field
(sd exactly 0) — `three_way_sigma` returns
σ = 0.421415679979 / 0.269336082671 / 0.181320052027 in all three cases, agreeing to
**5.6 × 10⁻¹⁷ °C**.

`correlated_sigma_simulation` gained a `'TrueSST'` option (`'gaussian'` | `'buoy'` |
a numeric pool) so that this invariance can be demonstrated in one figure. Making the
true SST *matter* requires either a T-dependent error, σ_i = σ_i(T), or an estimator
that solves for per-instrument sensitivities — neither of which is what the manuscript
does. **Open: which, if either, Peter wants.**

### Why T still cancels, even though Peter's correlation formula is right

Peter's identity (2026-08-06) is exact, and verified numerically to six decimals:

    Corr(SST_A, SST_M) = (Var(T) + Cov(e_A,e_M))
                         / sqrt((Var(T)+Var(e_A))(Var(T)+Var(e_M)))

It does **not** imply the experiments need T to vary, because it is about a
different estimator. The three-way solution never forms Corr(SST_A, SST_M); it forms
variances of *differences*, from which T is already gone. Where the formula bites is
the separate question of whether Cov(e_A,e_M) can be *measured* from the data — which
is Task #15, and where Var(T) is decisive rather than irrelevant. See
`ISSUE_ANALYSES/Matlab/binned_error_correlation.m` and the result recorded under
Task #15.

### The instrument / retrieval decomposition — proposed, not yet built

Peter's 2026-08-06 framing: each satellite error splits into an instrument part and a
retrieval part, σ_i² = σ_i,inst² + σ_i,retr², and **only the retrieval parts are
correlated** between AMSR-E and MODIS, because both are corrupted by the same
atmosphere. With correlation ρ_a between the two retrieval errors the inversion returns

    σ̂_A² = σ_A² − c,   σ̂_M² = σ_M² − c,   σ̂_B² = σ_B² + c,
    where c = ρ_a · σ_A,retr · σ_M,retr.

A single scalar c slides all three, down-down-up. Two consequences worth having:

- **Instrument noise dilutes the correlation.** The effective total-error correlation
  is r = c/(σ_A σ_M) = ρ_a·(σ_A,retr σ_M,retr)/(σ_A σ_M) < ρ_a. With Peter's numbers
  (σ_A,inst 0.30, σ_M,inst 0.175, totals capped at 0.53 and 0.30) even perfectly
  correlated retrieval errors give **r ≤ 0.67**. So sweeping r over 0 → 1, as
  Experiment 5 and §6.6 both do, spends half its range on physically unreachable
  values.
- **The buoy bounds the bias** (expanded 2026-08-06 after Peter asked what this meant).
  The three lines above say a single number c = Cov(e_A,e_M) deflates both satellite
  variances and **inflates the buoy variance by the same amount**. So the recovered
  σ̂_B is not just an estimate of the buoy — it is a *meter for c*. Rearranged,
  σ_B² = σ̂_B² − c, and the true buoy variance cannot be negative, so

      c ≤ σ̂_B² = 0.243² = 0.0590 °C².

  Any larger correlation would require a buoy with negative variance. Since the true
  satellite variances are σ̂² + c, that ceiling on c is a ceiling on how far the truth
  can exceed the reported values: **σ_AMSR-E ≤ 0.446 and σ_MODIS ≤ 0.363 °C**, and
  correspondingly **r ≤ 0.36** — all from the three published numbers, with no
  simulation. Put a real drifter accuracy in place of zero, say σ_B = 0.15 °C, and
  c = 0.0365, σ_AMSR-E = 0.420, σ_MODIS = 0.331, r = 0.26.

  This matters to the manuscript because §7.1 currently calls the satellite σ "lower
  bounds" with no companion upper bound. The above supplies one.

**Not yet implemented, pending Peter's decision** — it changes what Experiments 5 and 6
mean. Peter asked (2026-08-06) whether it can be done **without** the instrument term:
yes, and it needs no new code — setting σ_i,inst = 0 makes σ_i,retr = σ_i and ρ_a = r,
which is Experiment 5 exactly as specified. What is lost is the r ≤ 0.67 dilution cap;
the buoy bound above survives, because it does not depend on the decomposition at all.

### Peter's per-matchup σ sampling — a different mechanism

Also proposed 2026-08-06: draw a per-matchup σ_A, then set σ_M from the correlation
coefficient times the AMSR-E value plus a random remainder. That makes the **σ values**
correlated across matchups, not the **errors** within a matchup. Conditional on the σ,
the errors stay independent, so E[e_A e_M] = 0 and the three-way solution stays
**unbiased** — it simply recovers the RMS σ over the population. That generator
produces heteroscedasticity, which is what makes σ vary from stratum to stratum and is
the right way to reproduce the observed σ_MODIS-vs-σ_AMSR-E scatter; it produces no
correlated-error bias at all. The two mechanisms are separate and both may be wanted.

### Relationship to the existing manuscript text

Experiment 3 substantially duplicates §6.6 (`sec:methodology_correlated`), §7.6
(`sec:results_correlated`) and Figure 8, which already sweep r_AM from 0 to 1 over
2×10⁵ synthetic triples. Peter's ruling (2026-08-06): go with these plots, since the
body is going to be rearranged anyway. Bear in mind that correlated-error sensitivity
is **contribution 2 of the five** and that §2 and §7 deliberately mirror each other
(D15), so the rearrangement has to keep them in sync.

When all three plots are approved, write the appendix describing the results.

## Task #15 - Estimate the degree of correlation

**Status:** todo — the algebra is done and written up; **no code yet**, and the Monte
Carlo design is awaiting Peter's choice between the as-specified version and the
extended one.
Notes: `ISSUE_ANALYSES/correlated_uncertainties/NOTES_estimating_correlation.md`.
Log: `SESSIONS/2026-08-06_2129_EDT_cornillon-laptop.md`, P1.

**Assessment (2026-08-06), in the notes above.** Four findings, all algebra plus
arithmetic at the manuscript's headline σ, none of them measured against the data:

- The true SST already cancels *pointwise* from the pairwise differences, so
  `Cov(A−B, M−B) = c + σ_B²` exactly, with no binning. That is the three-way `σ̂_B²`.
  The obstruction is that `c` and `σ_B²` are perfectly confounded — a rank deficiency,
  which binning cannot repair.
- The *variance* equations do identify it: `c = Cov(X_A, X_M − X_B)`, with an iid
  sampling sd of 0.00143 °C² at N = 2,892,670, against `c ≤ σ̂_B² = 0.0590 °C²`.
- What defeats that is sensitivity mismatch amplified by `σ_T² = 44.89 °C²`: a slope
  difference of only 10⁻³ leaks 0.045 °C², larger than `c` itself.
- **Suppressing that leakage is what the binning is actually for** — inside a bin it
  scales with `Var(T|bin)`, not `σ_T²`. But binning on any of the three measurements
  leaves a floor equal to that instrument's own error variance
  (`Var(T|X_B) = 0.0589 °C²`), which returns `c + σ_B² = σ̂_B²` — nothing new. Bins must
  come from space–time locality.

**Open before any MATLAB:** how many matchups fall in a box small enough that
std(T) < 0.3 °C. If most boxes hold one matchup the approach is unavailable here
whatever a simulation says.

I had a discussion with ChatGPT about how to determine the correlation between two instruments, AMSR-E and MODIS in my case. Toward the end of the discussion I asked if this could be done by, well, here’s my question:
"If I have several million triplets, can I bin them into bins for which T varies by substantially less than the smallest sigma of the three instruments—var(T)~0–and estimate the correlations?

And, here's ChatGPT's response: 

<blockquote>
<p>The basic idea is: Make bins so small that within each bin, Var(T) << \sigma_i^2.</p>

<p>Then, approximately,</p>

<p>X_i \approx T_0 + \epsilon_i,</p>

<p>where T_0 is nearly constant within the bin. After subtracting the bin mean,</p>

<p>X_i - \bar X_i \approx \epsilon_i - \bar\epsilon_i.</p>

<p>Now the correlation between the demeaned measurements does approximate the error correlation.</p>

<p>The catch</p>

<p>The bins have to be defined by the unknown true SST, not by one of the measurements.</p>

<p>If you bin by MODIS SST, for example, you’ve selected on</p>

<p>T+\epsilon_M,</p>

<p>and that introduces selection bias (a form of regression dilution/collider bias). The residuals are no longer an unbiased sample of the errors.</p>

<p>If, however, you could bin using an essentially independent estimate of T—for example, a very accurate analysis field, or perhaps a high-quality average of many independent observations—then your idea becomes much more plausible.</p>

<p>I actually think your binning idea is worth exploring in your case because you have millions of collocations. The interesting question isn’t whether it works exactly—it won’t—but how small the within-bin SST variance must be before the estimated residual correlations converge to the true error correlations. That strikes me as something that could be answered with a Monte Carlo simulation, and I think it would be a very informative experiment. </p>
</blockquote>

Do you think that this makes sense (?) and, if so, please do the Monte Carlo suggested. Again, code in Matlab.

### The Monte Carlo, run 2026-08-06 — it makes sense, and it answers the question

Code: `ISSUE_ANALYSES/Matlab/binned_error_correlation.m`. Run against a synthetic
population built to reproduce the manuscript's headline σ exactly: true
σ_AMSR-E 0.420, σ_MODIS 0.331, σ_buoy 0.150, Cov(e_A,e_M) = 0.0365 °C²
(r = 0.263), which the three-way solution turns into **0.3743 / 0.2697 / 0.2435**
against the published 0.374 / 0.270 / 0.243. N = 2,000,000, true SST drawn from the
real buoy pool (Var(T) = 44.6 °C²).

**1. Peter's formula is exact.** Measured Corr(SST_A, SST_M) = 0.997621; the formula
predicts 0.997621.

**2. The raw correlation is useless for this.** The same population with
Cov(e_A,e_M) = 0 gives 0.996804. The *entire* error covariance moves the measured
correlation by **0.000817** — Var(T) ≈ 44.6 °C² swamps a covariance of ≤ 0.06 °C².

**3. The binned estimator behaves exactly as theory says.** With residual within-bin
SST variance v, the demeaned correlation is
`r̂(v) = (v + c)/√((v+σ_A²)(v+σ_M²))`, which → r as v → 0. Binning on the *true* SST:

| bin width (°C) | v (°C²) | r̂ | predicted | bias |
|---|---|---|---|---|
| 0.02 | 0.00000 | 0.2640 | 0.2629 | +0.001 |
| 0.10 | 0.00100 | 0.2693 | 0.2681 | +0.006 |
| 0.30 | 0.00860 | 0.3064 | 0.3054 | +0.044 |
| 1.00 | 0.08123 | 0.5318 | 0.5312 | +0.269 |
| 5.00 | 1.80351 | 0.9455 | 0.9455 | +0.683 |

So ChatGPT's question — how small must the within-bin SST variance be — has a closed
form: the additive bias is ≈ v/(σ_A σ_M), so a bias below 0.05 in r needs
**v < 0.0070 °C², i.e. an SST reference accurate to better than 0.083 °C.**

**4. And that is why binning on a measurement cannot work.** Binning on a measurement
sets v to *that measurement's own error variance* — verified: binning on the buoy gives
v = 0.0226 ≈ σ_B² = 0.0225; on MODIS, 0.1076 ≈ 0.1096; on AMSR-E, 0.1716 ≈ 0.1764. The
consequences differ in sign, which makes the failure worse than a simple offset:

| binned on | v (°C²) | r̂ | true r | bias |
|---|---|---|---|---|
| buoy | 0.0226 | 0.3657 | 0.263 | **+0.103** |
| MODIS | 0.1076 | 0.0305 | 0.263 | **−0.232** |
| AMSR-E | 0.1716 | 0.0323 | 0.263 | **−0.231** |

Binning on the buoy *inflates* r̂ by a floor of σ_B²/(σ_A σ_M) = 0.162; binning on
either satellite *collapses* r̂ toward zero, because the bin variable shares an error
term with one of the two series being correlated — so the analysis would report
"no correlation" when r = 0.26 is present. **Millions of collocations do not help;
this is a bias, not a variance.**

**Conclusion.** The binning idea is sound in principle and its accuracy requirement is
now quantified, but no source in this study meets it — the best available reference,
the buoy, is off by a factor of ~3 in the variance that matters. It needs a genuinely
independent SST estimate accurate to ≲ 0.08 °C, which points at the four-way
collocation already flagged as a lower-priority thread in `STATUS.md`.

**Open:** whether to reproduce this as an appendix figure, and whether the four-way
route is worth opening as a task.

## Housekeeping — generated `.mat` outputs moved to Dropbox (2026-07-23)

All generated `.mat` caches and outputs live in
`~/Dropbox/Data/MODIS_L2/three-way-analysis/`, not in the repo. The diagnostic scripts
default their output there via
`fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis')`, and
`ISSUE_ANALYSES/**/*.mat` is `.gitignore`d. Cache filenames such as
`..._all_<year>_c8_r64.mat` are unchanged — only the directory moved. New diagnostic
scripts follow the same convention; it is recorded in `CLAUDE.md`.

## Task #16 — Draft Appendix A: geographic and seasonal structure of the recovered σ

**Status:** done (2026-08-07) — drafted, wired into `main.tex`, builds clean at 26
pages with every cross-reference resolved.
Source: `ISSUE_ANALYSES/geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md`
(Task #12, §1 and §2) and `NOTES_for_appendix.md`.
File: `LATEX/sections/11_appendix_region_season.tex`.
Log: `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P2.

Four subsections: A.1 the six regions on the orbit-position grid (Figure A1, Table A1);
A.2 the 24 region × season solutions (Table A2, Figure A2); A.3 the σ_A² + σ_M² =
Var(A−M) identity and the de-constrained view (Figure A3); A.4 interpretation.

**No number anywhere in the body of the manuscript was changed.** Every value in the
appendix is transcribed from §2 of `RESULTS_region_season_sigma.md`; the derived
quantities (the AMSR-E share f_A, its per-region means, the r = +0.75 correlation, the
sd(A−M) and f_A spans) were recomputed here from that table and reproduce the notes
exactly. The identity was re-verified on the rounded published table and holds to
1 × 10⁻⁴ °C², consistent with rounding (8.6 × 10⁻¹⁶ at full precision).

**What the appendix deliberately does not claim.** r = −0.849 is presented as an
artefact of the estimator, not a result (§A.3); the AMSR-E-share ordering is the
quantitative statement. R3 is explicitly excluded from the reference-SST argument
(D22). The tropical σ_AMSR-E minimum and the R6 spring–summer bulge are stated as
unexplained, with no mechanism proposed.

**Vector figures: prepared, not produced.** `plot_sigma_appendix_pair.m` and
`plot_region_season_sigma_maps.m` gained a `'Format'` option ('png' default, 'pdf' for
vector via `exportgraphics(...,'ContentType','vector')`), and
`ISSUE_ANALYSES/Matlab/export_appendix_figures.m` renders all three and installs them
into `LATEX/figures/` under the figA names. **None of it has been run** — MATLAB's
license has expired on `cornillon-laptop` (License Manager Error −10, R2023a). The
appendix's `\includegraphics` calls carry no file extension, so the swap needs only:

    matlab -batch "addpath('`ISSUE_ANALYSES/Matlab`'); `export_appendix_figures`"
    cd LATEX && pdflatex main && bibtex main && pdflatex main && pdflatex main

**Found but deliberately not fixed:** a dangling `\ref{tab:matchup_counts}` in
`LATEX/sections/06_methodology.tex` — a pre-existing broken cross-reference rendering as
"??" on page 8 of the built PDF. It was repointed to `tab:filter_cascade` and then
**reverted**, on Peter's 2026-08-07 instruction to hold off on modifications outside the
appendix. `06_methodology.tex` is untouched; the "??" is still in the committed PDF.

**Open, for Peter, both held at his instruction:**

- the dangling `tab:matchup_counts` reference above — `tab:filter_cascade` is the only
  candidate table;
- whether §2 (contribution 2) and §8 (Limitations) should be brought into line with
  D21's two-sided bracket; both still say the satellite σ are lower bounds "throughout".

## Task #17 — Stacked layout for the region × season σ figure

**Status:** doing — Peter has run the stacked layout and confirmed it ("the figure is
perfect, it really highlights the AMSR-E issues"); `sigma_region_season_maps_all.png` at
1935 × 2479 px is that render. Outstanding: the tweak centring the day/night labels on
the Equator lines has not been rendered, and the three appendix edits below are still
held. Claude has never executed any of this — see the licence note.
Code: `ISSUE_ANALYSES/Matlab/plot_region_season_sigma_maps.m`.
Log: `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P6.

Peter, 2026-08-07: plot the figure as **three rows — buoy, MODIS, AMSR-E — of four
season panels each** (DJF, MAM, JJA, SON), with space between the seasonal plots. Make
it the default; keep the current arrangement as an option. His two reasons: it should
fit a page better, and reading down a column shows R1–R4 forming a nearly continuous
band, making the consistency of the tropics and the seasonal variation at higher
latitude obvious.

**What was built.** A new `'Layout'` option:

- `'stacked'` (**new default**) — `stacked_figure()`, an outer 3×1 tiled layout with a
  nested 1×4 per instrument. Rows run buoy → MODIS → AMSR-E. Season spacing is
  `'loose'` rather than `'compact'`; season names appear on the top row only,
  across-track ticks on the bottom row only, and every row keeps its own latitude axis.
  Portrait, 1000×1200 against the old landscape 1200×780.
- `'quads'` — the previous behaviour, unchanged, and still honouring `'Tile'`.

`quad()` gained a trailing `lay` struct (`nr`, `nc`, `spacing`, `titles`, `xrow`) that
defaults, via the new `tile_layout()`, to exactly what it did before, so the `'quads'`
and `'Combined',false` paths are untouched. `panel()` gained a `showTitle` argument.

**Filenames now differ by layout** so the two cannot overwrite each other: `'stacked'`
writes `sigma_region_season_maps_all` (the appendix's source), `'quads'` writes
`sigma_region_season_maps_quads`.

**Default `CLim` changed to `[0.1 0.6]`** (Peter, same prompt), from `[0.1 0.7]`. It
saturates exactly one of the 72 values — R6/JJA σ_AMSR-E = 0.628, verified by
recomputing over the section-2 table — and makes the other 23 strata far more legible.

**NOT RUN.** `matlab -batch` fails on this machine with License Manager Error −10, so
none of this has been executed and it should be treated as unverified until it is. The
figure-geometry choices in particular — the 1000×1200 size, the `'loose'` spacing, the
colorbar reserve `OuterPosition [0 0.075 1 0.925]` — are proportions picked by eye from
the working quads layout, not tuned against a rendered figure.

**Day/night labels added 2026-08-07**, after Peter confirmed the layout ("the figure is
perfect, it really highlights the AMSR-E issues"). New `'BranchLabels'` option, default
true: `day` and `night` rotated 90 degrees counter-clockwise up the right-hand edge of
the last season panel of each instrument, centred on the lower and upper halves of the
axes. Implemented as `branch_labels()`, keyed on `strcmp(season, opt.Seasons{end})` so
no function signature changed. It labels the orbit branch, not solar elevation — the
docstring says so explicitly, since the day/night correspondence weakens with latitude
and season.

**FOLLOW-ON once it renders.** Appendix A's Figure A2 caption and the sentence
introducing it in §A.2 both describe the old figure and will be wrong:

- the caption says "one $2\times 2$ array of season panels per instrument";
- it says the scale is "0.1--0.7\,$^{\circ}$C, which encloses all 72 values without
  saturation" — with `[0.1 0.6]` that becomes 71 of 72, and the exception should be
  named;
- §A.2's lead sentence says "one $2\times 2$ array of season panels for each
  instrument".

They are **deliberately left alone for now**, because the committed `figA2` PDF is
still the old layout and editing the caption first would make it describe a figure that
does not exist yet.

## Task #18 — Pairwise-difference version of the region × season figure

**Status:** done (2026-10-09) — run on `_lonfix` (D66); two export defects fixed in
`plot_region_season_sigma_maps.m` (toolbar printed over the JJA heading; colour-bar label
said "three-way σ"); installed as `LATEX/figures/sd_pairwise_region_season_maps.pdf`,
`fig:pairwise_region_season`, with a paragraph in §7.4. Peter may pull it. Superseded status: blocked — on Peter running it. Written, never executed (the licence note in
Task #17 applies unchanged).
Code: `ISSUE_ANALYSES/Matlab/plot_region_season_sigma_maps.m`, `'Quantity','pairwise'`.
Log: `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P9.

Peter, 2026-08-07: a plot like the stacked three-way figure but with **two rows,
sd(AMSR-E − buoy) and sd(MODIS − buoy)** — closer to the variability of the raw
AMSR-E and MODIS data, because the three-way σ all affect one another. His evidence
that they do: σ_buoy shows a seasonal variation, which "is not impossible but…".

Built as a `'Quantity'` option on the existing function rather than a new script — the
layout, panels, annotation, colorbar, Equator lines and branch labels are all identical,
and only the columns, headings, default `CLim` and filename differ. `'threeway'` is the
default and is unchanged; `'pairwise'` reads the `sdAB` / `sdMB` columns that
`region_season_three_way.m` already writes.

**Peter's suspicion is supported by the table.** Measured across the 24 strata:

| quantity | value |
|----------|------:|
| corr(σ_buoy, σ_AMSR-E) | **+0.785** |
| corr(σ_buoy, σ_MODIS) | −0.733 |
| corr(sd(A−B), σ_AMSR-E) | +0.982 |
| corr(sd(M−B), σ_MODIS) | +0.272 |

σ_buoy's within-region seasonal spread is 0.032 (R1), 0.050 (R3), 0.029 (R5) and 0.031
(R6) °C, against σ_AMSR-E's 0.063 / 0.111 / 0.025 / 0.202 in the same regions and only
0.011–0.013 for both in the tropical R2/R4 — i.e. the buoy looks seasonally worse
exactly where and when AMSR-E does. Drifting buoys have no obvious mechanism for that.
It is consistent with variance leaking onto the buoy through the inversion, which is
what `σ_A² + σ_M² ≡ Var(A−M)` forces.

**The pairwise figure is not a per-instrument σ either, and the docstring says so.**
`sd(X − buoy)² = σ_X² + σ_buoy²` — the buoy term is added rather than solved for.
Because σ_AMSR-E dominates its sum, sd(A−B) tracks σ_AMSR-E at +0.982; because σ_MODIS
and σ_buoy are comparable, sd(M−B) tracks σ_MODIS at only +0.272. Top row ≈ AMSR-E,
bottom row = MODIS-plus-buoy. **This is the honest reading and should not be
overstated** — "no inversion" is the virtue, not "isolated per instrument".

**Default `CLim` is `[0.3 0.7]` for pairwise**, set only when the caller did not name
one. It encloses all 48 values (0.328–0.696) with nothing saturating. sd(M−B) spans just
0.328–0.415, so its row looks nearly uniform on any shared scale — the result, not a
plotting fault.

**Open question this is meant to inform:** whether §A.4's treatment of the seasonal
high-latitude behaviour needs to distinguish "σ_AMSR-E varies seasonally" from
"σ_buoy varies seasonally", given that the second may be an artefact of the first.
Nothing in the manuscript has been changed.

## Task #19 — What makes R6 anomalous in JJA?

**Status:** doing — first measurements taken 2026-08-14, and they change the question.
Code: `ISSUE_ANALYSES/Python/day_night_swath_asymmetry.py`.

### Measured 2026-08-14, against Peter's reading

He argued the anomaly is southern, afternoon, austral winter, absent at night and on one
side only; ruled out diurnal warming and instrument heating; and asked whether sunlight
could be entering the field of view. The accumulators answer three parts of that.

**The night premise is wrong, and the correction matters.** σ(A−B) at 40–50°S is just as
high on the descending branch as on the ascending one — JJA night 0.589 / 0.594 (left /
right) against day 0.576 / 0.612; MAM night 0.598 / 0.585 against day 0.587 / 0.666. The
elevation at southern mid-latitudes is **day/night symmetric** and therefore not solar.
What is absent at night is not the elevation but the **asymmetry**.

**The left–right asymmetry is day-only, and that is the real anomaly.** Mean
right-minus-left over 30–55°S:

| season | σ, day | σ, night | bias, day | bias, night |
|--------|-------:|---------:|----------:|------------:|
| DJF | +0.022 | +0.013 | +0.203 | +0.047 |
| MAM | **+0.084** | +0.000 | +0.223 | +0.028 |
| JJA | +0.069 | +0.028 | +0.104 | +0.050 |
| SON | +0.041 | +0.002 | **+0.285** | +0.020 |

The **bias** asymmetry is the larger effect — 0.10–0.28 °C across the swath in daylight
against 0.02–0.05 °C at night, a factor of four to ten — and it is present in every
season, not just winter.

**This is why wind cannot be the explanation, and Peter is right to dismiss it.** Wind,
waves and SST gradients are isotropic with respect to which half of the swath a matchup
lands in. They can raise σ at a latitude; they cannot make the right half differ from the
left at the same latitude, season and local time. Only viewing geometry can. The same
argument disposes of sea state and of instrument thermal effects, as he suspected.

**The specular test is suggestive.** Across the 16 day-branch cells, the σ asymmetry
correlates with proximity to the sun-glint condition — solar zenith equal to AMSR-E's 55°
Earth-incidence angle — at **r = −0.70**: largest where |SZA − 55°| is 2–3° and smallest
where it is 27–30°. **Read that as a description, not a test:** the cells are adjacent
latitudes and seasons and are not independent, so no p-value is meaningful.

**One-third of R6's headline σ is not scatter at all.** Decomposing R6/JJA, the
between-bin variance of mean(A−B) — the across-track bias gradient being pooled into one
region — is **31%** of the pooled variance. So part of what makes R6 look noisy is a
systematic gradient inside it, consistent with Task #6.2's finding that A−B is 92% odd
about nadir.

### Two controls, 2026-08-14, both raised by Peter

**MODIS — the decisive one, and it confirms his thesis.** The same asymmetry on the MODIS
pair is near zero everywhere:

| season | mean(A−B) day | mean(A−B) night | mean(M−B) day | mean(M−B) night |
|--------|--------------:|----------------:|--------------:|----------------:|
| DJF | +0.208 | +0.050 | −0.009 | +0.010 |
| MAM | +0.241 | +0.033 | +0.019 | +0.008 |
| JJA | +0.124 | +0.050 | +0.001 | −0.023 |
| SON | +0.286 | +0.021 | −0.005 | −0.024 |

*(latitude-corrected; raw values differ by ≤0.02.)* MODIS never exceeds 0.024 °C and shows
no day/night structure. AMSR-E's daytime across-track bias asymmetry is **an order of
magnitude larger** and is day-specific. **AMSR-E is different from MODIS here, decisively.**

**Scan tilt — a real concern that turns out not to bite.** Peter noted the scan lines are
tilted relative to lines of constant latitude, so left and right are not at the same
latitude and a latitude gradient could masquerade as an asymmetry. Measured from `meanLat`
the offset is **≈1.3°**, right half further from the Equator. Two things save the
comparison: the offset has the **same sign on both branches**, so it cannot manufacture a
day/night difference, and removing it explicitly (using d σ/d lat from neighbouring rows)
changes every number by **< 0.02 °C**. Correction now applied and reported regardless.

**A correction to the previous entry.** "≈ 0 at night" was too strong for JJA, where the
σ asymmetry is +0.028 by day-standards not negligible. The **bias** is the cleaner
discriminator — day/night ratios of 4 to 14 — and JJA is its *weakest* season, not its
strongest.

### The confound this cannot resolve

On an ascending pass the two halves of the swath sit at different longitudes and hence at
different local solar times, so a left–right difference could be an afternoon warming
gradient rather than a glint geometry. Both are day-only, so the day/night contrast does
not separate them. The specular correlation bears on it — a local-time effect should scale
with dSST/dt rather than with the glint condition — but does not settle it.

### Closed 2026-08-14: the mechanism is not pursued further

Peter's call, asked and answered: **drop the glint-angle computation.** The reasons are on
the record rather than implied. The evidence for glint specifically was a *proxy* —
|SZA − 55°| — over 16 non-independent cells; an earlier version of the same test keyed on
the raw σ **failed outright**, the peak latitude not tracking the Sun; and even the full
per-matchup geometry could not separate glint from the local-solar-time gradient across the
swath, since both are day-only.

**What is kept is the phenomenon, which stands without a mechanism:** AMSR-E carries a
daytime across-track bias asymmetry of **0.12–0.29 °C** at southern mid-latitudes, present
in **every season**, absent at night (0.02–0.05 °C), and **absent from MODIS**
(≤ 0.024 °C, no day/night structure). That is an order-of-magnitude, day/night-gated,
instrument-specific result and it needs no mechanism to be worth reporting.

The manuscript's existing posture on the R6 bulge — "we have not identified it, and it is
large enough that it should not be regarded as understood" — is the right one here too,
and is a stronger sentence than a hedged glint claim would be. **Mechanism deferred to the
follow-up paper on error structure.**

### Superseded — the step that was not taken

**Decisive next step: compute the actual glint angle per matchup.** The parquet carries
`l2eqa_lat`, `l2eqa_lon`, the times and the scan position, so the solar azimuth and the
antenna look azimuth can both be formed and the angle between the specular direction and
the boresight computed directly. Then ask whether σ and bias rise as that angle falls.
That is a real test rather than a proxy, and it is runnable here now (D31).

### Superseded

**Status:** todo — designed, not built. Awaiting Peter's go-ahead on which check to run
first (see the two options below).
Observation and analysis: Peter, 2026-08-07, from the pairwise figure of Task #18.
Log: `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P10.

**Peter's observation.** In the pairwise figure, R6/JJA has a slightly *lower* sd(M−B)
than R4 and R5, and it is also the cell with by far the largest sd(A−B). He reads that
as a summer process on that side of the orbit affecting both instruments, possibly
diurnal warming, and proposes testing it by finding day and night matchups from the same
day that are close together, comparing their temperatures, and contrasting them with
similar pairs from regions that do not show the effect.

**The observation is correct, and it is sharper than stated.** From §2 of
`RESULTS_region_season_sigma.md`, JJA:

| region | sd(M−B) | sd(A−B) |
|--------|--------:|--------:|
| R4 | 0.3656 | 0.3956 |
| R5 | 0.3646 | 0.5411 |
| R6 | **0.3337** | **0.6958** |

But R6/JJA is not a *within-region* anomaly in sd(M−B) — it ranks 3rd of R6's four
seasons (DJF 0.3350, MAM 0.3506, JJA 0.3337, SON 0.3277). The real pattern is that
**R4 and R5 both peak in JJA and R6 does not**: sd(M−B) rises to its seasonal maximum in
JJA in R4 and R5, while R6's stays flat, spread 0.023 across all four seasons against
sd(A−B)'s 0.192 in the same region. So R6 lacks the ~0.03 °C summer rise its neighbours
show, while its AMSR-E term explodes.

**Three reasons to doubt diurnal warming**, all worth settling before investing in the
pairing analysis:

1. **JJA is austral *winter* in R6.** R6 spans 67°S–8°S and R5 66°S–24°S, so the
   season labels are boreal (D20: month-of-year composites). A JJA maximum there is a
   Southern Ocean winter maximum — high winds, rough seas — not a solar-heating one.
2. **The instrument sensitivities point the wrong way.** MODIS retrieves skin
   (~10 µm) and AMSR-E sub-skin (~mm), both above the buoy's 0.2–1 m. A near-surface
   warm layer inflates *both* satellite-minus-buoy differences, and if anything the
   shallower MODIS more. Observed: AMSR-E's term swings by 0.19 °C and MODIS's by 0.02.
   That is not the signature of a shared surface-thermal process.
3. **Low-wind daytime cases are already excluded.** The diurnal-warming filter (§6.2)
   drops daytime matchups with wind < 6 m/s, so R4/R5/R6 are a high-wind subsample
   already — the population diurnal warming would live in has largely been removed.

**A competing explanation already has support in this repo.** R5 and R6 are the same
latitudes at the same local times, split left/right at across-track bin 14/15 — so a
difference between them is scan geometry, not geophysics, and geophysics ought to affect
both halves alike. Task #6.2 measured exactly this: **A−B is 92% odd** about nadir (a
conical-scan azimuthal signature, AMSR-E) while **M−B is 97% even**. An AMSR-E
azimuth/scan-position effect that worsens in high winds fits every number above,
including MODIS's near-indifference.

**Two checks, cheapest first.** *(Superseded 2026-08-14: #19a is largely answered on
logical grounds — wind cannot produce a left–right asymmetry — and the live question is now
the glint-angle computation above.)*

- **#19a — wind speed.** Compare the AMSR-E RSS wind-speed distribution across
  R4/R5/R6 × season, and regress sd(A−B) per stratum on mean and high-percentile wind.
  Uses columns already in the matchup table; no pairing, no new data. Directly tests the
  Southern-Ocean-winter explanation and, if wind explains the JJA peak, largely settles
  it.
- **#19b — Peter's day/night pairing.** R4/R5/R6 are 100% day and R1/R2 are 100% night,
  and R1 (68°S–29°S) overlaps R5/R6 in latitude, so day/night pairs near the same place
  and date mean pairing an R5/R6 matchup with an R1 one. Match within a distance and
  same-day window, compare A−B, M−B and A−M within each pair, and repeat with pairs
  drawn from a region showing no effect as the control. **Caveat to design around:** the
  two branches differ in scan geometry as well as in solar illumination, so a naive
  day/night contrast confounds the two candidate mechanisms rather than separating them.

**Runnable now.** When this was written Claude could not run MATLAB and Python here has
no parquet reader, so both checks were blocked. That changed on 2026-08-09 (D31): the
invocation `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch` works, and
`region_season_three_way('Source','matchups', ...)` reads the parquet in about 35 s. Both
#19a and #19b can be run here as soon as they are written.

## Task #20 — Promote the geo-temporal stratification out of the appendix

**Status:** done (2026-10-09) — Peter confirmed the move. It had already been made in the
`.tex` (§6.7 stratification, Table 4 and its figure in §7.4, the A.4 mechanisms in §8,
the appendix commented out of `main.tex`); the §6.7 numbers were settled by D68 and are now
on `_lonfix`. Superseded status: doing — **the prose is drafted and the appendix is retired** (2026-08-07);
what remains is two placeholders that need MATLAB runs, and Peter's read.
Log: `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P11.

Peter, 2026-08-07: the 24 three-way σ values are central to the paper and should not sit
in an appendix. Restructure as:

- **New §6.7, "Geo-temporal stratification of the data"**, opening with a cleaned-up
  two-panel version of `orbit_position_dependence/Figure1.png` — σ(MODIS − buoy) and
  σ(AMSR-E − buoy) — showing the dramatic difference between the two instruments and
  the way the orbits are segmented. The section introduces the idea.
- **The 24-panel figure and the 24-row table move to the end of §7.4**
  (`sec:results_spatial`).
- **The table gains bootstrap estimates of the σ of the σs.**

### Done: the §6.7 figure

`ISSUE_ANALYSES/Matlab/plot_orbit_sigma_pair.m`. Two panels, MODIS first (Peter's order
from Task #18), one shared colour scale defaulting to [0.3 0.7], the six regions
outlined and labelled, near-nadir latitude axis, nadir and Equator overlays — the
presentation of Figures 1 and 3 so all three read as one family. It reads the same
cached running sums as Figure 3 (`matchups_filtered_orbitpos_all_allyr_c8_r64.mat`) and
recomputes nothing, so it cannot disagree with it.

**Note on which figure was named.** Peter said "Figure1.png", which is the *bias* figure
(mean A−M, A−B, M−B + count). The σ panels he described are Figure 3's content. The new
script takes **Figure 3's quantity in Figure 1's presentation**, which is what the
description asks for; flag if that reading is wrong.

**sd(A−M) is omitted deliberately** — it is the constrained pair, σ_A² + σ_M² ≡ Var(A−M),
so showing it beside the other two invites a comparison between quantities that are not
independent. `'Pairs'` overrides.

**Unrun** — `matlab -batch` fails here (Task #17).

### Not started, and why

The prose cannot be drafted responsibly until the questions below are answered, because
each changes what §6.7 has to set up and what §7.4 has to carry.

### Caveats that must travel with the move

Promoting these from appendix to body raises the evidential bar. Everything currently in
Appendix A.2/A.4 has to move too, not get lost in the move:

- the regions are **orbit-position boxes, not lat/lon polygons** — no longitude
  constraint at all;
- **R4, R5 and R6 are a high-wind daytime subsample** (the §6.2 diurnal-warming filter),
  so they are not like-for-like with the night regions;
- **R3 mixes both orbit branches** (40 % day), confounding latitude with sampling;
- the strata are **very unequally populated** (R2 1.02 M, R5 118 k);
- **D20 is unsettled.** Seasons are month-of-year composites, and the project rule is
  *do not call any seasonal result "winter"* until that is resolved. A seasonal result in
  the body, rather than in an appendix, makes settling D20 a prerequisite rather than a
  loose end.

### Interaction with Task #2 — flagged, not resolved

The requested bootstrap σ-of-σ column comes from the same row-wise bootstrap whose
credibility **Task #2 is open on**: §6.5/§7.1 currently report 95 % CIs of width
≲ 0.002 °C, which Peter has said he finds implausibly small, and D12 is marked *under
review*. Per-stratum N runs 23 795 to 263 946, so the per-stratum σ-of-σ will be small
too. Putting that column into a headline table settles, by implication, a question that
is deliberately still open.

### Answers, 2026-08-07

**Q1 — where A.3/A.4 go: §8, probably.** Peter's first thought is the Discussion, with
Results as the alternative; he had not yet read §8. **§8 already *is* the Discussion** —
`08_conclusion.tex` opens `\section{Discussion and Conclusions}` and holds four
paragraphs (L2–L3 divergence, where L2 earns its place, Limitations, Future work). So no
new section is needed, but A.4's four mechanisms would roughly double §8, which is
currently written as a tight summary. **Open sub-question: does §8 split into a §8
Discussion and a §9 Conclusions?** Not settled.

**Q2 — the bootstrap wording: his conclusion stands, his stated reason does not.** Peter
proposed saying the bootstrap estimates "appear to be way too small given the variability
we are seeing in the results, which is likely due to the correlation". **Task #14 already
measured that claim and it is false**: across all four experiments and every instrument
the bootstrap standard deviation matched the empirical spread over 500 independent
realizations to within 0.94–1.06, *including under strong correlated error*, and this
file records the conclusion that the ≲ 0.002 °C intervals "are not too small *for what
they measure*". Correlated errors produce a **bias**, not extra sampling variance, and no
resampling scheme can expose a bias — resampling a biased population reproduces the bias
every time.

**Three quantities must be kept apart** in the restructured text, and conflating any two
is the failure mode to avoid:

| | quantity | magnitude |
|---|----------|----------:|
| 1 | bootstrap sampling CI | ≲ 0.002 °C width |
| 2 | admissible range from unknown r_AM (D21) | σ_AMSR-E ∈ [0.37, 0.45] |
| 3 | real geo-temporal variation of σ | σ_AMSR-E 0.30–0.63 over the 24 strata |

Row 1 is small and *correctly* small at N = 2.89 M. Row 2 is the bound to report in lieu
of error bars — **agreed**, it serves far better. Row 3 is not uncertainty at all; it is
the quantity genuinely varying, which is exactly what the §6.7 / §7.4 promotion exists to
show. The wording to use is "sampling uncertainty is negligible at this N and is not the
limiting quantity; we therefore report the admissible range under correlated satellite
errors" — **not** "the bootstrap is too small". Row 2 must be labelled as the range
consistent with a non-negative buoy variance, so it is not read as a generic confidence
interval, and D21's live tension travels with it (the bracket assumes c ≥ 0 and an
uncorrelated buoy).

**Q2 revisited, 2026-08-07 — Peter is right that row 3 is not purely real variation.**
He objected that a significant part of the geo-temporal spread is probably the
correlation problem, citing the pairwise figure as showing that season-to-season changes
in sd(A−B) and sd(M−B) are correlated. Two separate claims, and they land differently.

**The mechanism first.** `c = Cov(ε^A, ε^M)` does **not** enter V_AB or V_MB at all:
`V_AB = σ_A² + σ_B²` and `V_MB = σ_M² + σ_B²`. The individual pairwise variances are
structurally blind to the AMSR-E/MODIS correlation, so it cannot be what makes them move
together. A shared seasonal signal there comes from the **σ_B² term they share**, or from
both satellites independently degrading in the same conditions.

**And the evidence is weak anyway.** Within-region seasonal correlation of sd(A−B) with
sd(M−B), n = 4 per region: R4 **+0.97**, R5 **+0.92**, R1 +0.45, R6 +0.31, R3 −0.40,
R2 **−0.87**. Pooling the within-region anomalies gives **+0.225** over 24 points. The
impression is strong in the two day-branch regions and reverses in R2/R3.

**But his underlying point stands, and my earlier framing was too clean.** Row 3 was
described as "the real geo-temporal variation of σ". It is not, quite: the per-stratum
three-way value is `σ̂_A² = σ_A² − c`, so if **c itself varies by region and season**, the
0.30–0.63 spread mixes real σ_A variation with variation in c. Row 3 should be labelled
**"geo-temporal variation of the *recovered* σ"**, with varying c named as a possible
contributor.

**Where his instinct connects exactly.** `Cov(A−B, M−B) = c + σ_B²` — Task #15's result —
and that quantity *is* `σ̂_B²`. So the seasonal swing in σ̂_buoy could be a swing in c
rather than in true buoy error, which is his hypothesis stated precisely.

**And it is not testable here.** Task #15 established that c and σ_B² are **perfectly
confounded** with three sources — a rank deficiency that binning cannot repair. So the
paper can carry this as a caveat but cannot quantify it; separating them needs the fourth
independent source already named in §9's Future work.

**Consequence for the requested table column.** If the σ-of-σ column is included it
should be labelled sampling-only and pointed at this argument, rather than presented as
the uncertainty on each stratum. Awaiting Peter.

### Open questions

1. **What happens to the rest of Appendix A?** The 24 values move to §7.4, but the
   appendix also holds A.1 (region definitions + Table A1), A.3 (the
   σ_A² + σ_M² ≡ Var(A−M) identity and the de-constrained scatter, Figure A3) and A.4
   (interpretation: the reference-SST mechanism, the unexplained tropical σ_AMSR-E
   minimum, the seasonal reversal, the R6 bulge). A.1 largely becomes §6.7. **A.3 and
   A.4 have no home in the new plan.** A.3 in particular is what stops a reader
   misreading the 24 values, so it needs to land somewhere before them.
2. **Bootstrap resamples and form** — B = 1000 as in §6.5, and the *standard deviation*
   of the bootstrap distribution rather than a percentile interval? And does the Task #2
   concern block this column or merely annotate it?
3. **Figure orientation** — the script puts the two panels side by side (landscape,
   860 × 760). Stacked would be portrait and match the Task #17 figure's shape.

## Task #21 — Is there an annual cycle in σ, and what is its phase?

**Status:** done (2026-08-07) — **closed without building, by agreement.** Peter: "I don't
see any reason to do a fit." Agreed: the fit was proposed only as the unbiased
alternative to selecting the grouping with the largest spread, and once that selection is
not being made either, its motivation goes with it. The seasonal pattern is legible in the
24 values directly, and Task #19's question — whether R6's JJA maximum is austral winter —
is answered by the latitude range, not by a phase estimate. Retained below as the record
of why the max-spread route was rejected.

**Original status:** todo — proposed, not built. Awaiting Peter; it is a *supporting* analysis,
not a blocker, since D26 settles the season definition on its own.
Log: `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P14.

Peter, 2026-08-07, asked how to decide what a season is: (1) what does the data say —
which consecutive three-month grouping shows the most spread — or (2) what does the
community use, testing NDJ / DJF / JFM and picking whichever is closer to the data.

**Approach (1) as posed should not be used.** Choosing the grouping that maximises the
spread is selecting on the outcome. There are twelve consecutive three-month windows;
the maximum of twelve statistics is biased upward, so the reported seasonal amplitude
would be inflated by the selection itself, and a referee is entitled to say so. The
sampling noise here is small (bootstrap ≲ 0.002 °C), so the bias would be modest — but
the objection is structural, not numerical, and it is avoidable at no cost.

**The unbiased version of the same question is a phase estimate.** Cut the strata by
**calendar month** rather than by season — 6 regions × 12 months = 72 strata, smallest
about 10 k matchups (R5), still ample — and fit an annual plus semiannual harmonic to
σ(month) in each region. That returns an **amplitude and a phase per region** directly,
uses every matchup, and requires no choice of grouping at all. The phase then *tells*
you which three-month window is centred on the extremum, instead of the window being
chosen to make the answer look large.

**And the likely outcome is that no single calendar grouping is right for all regions.**
R1, R5 and R6 are southern (68°S–8°S) and R3 is northern (25°N–79°N), so their annual
cycles are close to antiphase. If the fitted phases split by hemisphere, that is the
result, and it argues for reporting **local** season (flipping the southern regions) or
for keeping calendar seasons and never glossing "JJA" as "summer".

**Approach (2) mostly answers itself.** DJF / MAM / JJA / SON is the standard
meteorological grouping and is what a *Remote Sensing* readership will expect;
NDJ / JFM belong mainly to ENSO work, where overlapping three-month running means are
conventional. **Recorded as recollection, not as a literature survey** — no citation
count was checked, and Gentemann et al. (2014)'s own choice was not verified, the paper
not being in this repo.

**Recommendation.** Keep DJF/MAM/JJA/SON on community grounds — D26 shows the grouping
question is empty for these strata anyway — and run the monthly harmonic as a supporting
result that describes the annual cycle properly, rather than as a device for choosing the
grouping. It would also sharpen Task #19: a phase estimate for R6 says directly whether
its sd(A−B) maximum sits in austral winter.

**Cost:** a monthly variant of `region_season_three_way.m` plus a harmonic fit.

### Task #20 — drafting done 2026-08-07, and what is still open

**Written:**

- **§6.7 "Geo-temporal stratification of the data"** (`06_methodology.tex`,
  `sec:methodology_stratify`) — the orbit-position grid and what its axes are and are
  not; the two-panel figure; the six strata with their table; the season definition
  including the D26 finding that the two DJF groupings select identical data here; and
  the three properties that must be carried forward (unequal population, R4/R5/R6 a
  high-wind day subsample, R3 mixing branches).
- **§7.4 additions** (`07_results.tex`) — the 24-panel figure, the 24-row table, the
  instrument contrast, and the identity guarding the table (D27).
- **§8 additions** (`08_discussion.tex`) — reading the stratified values in the
  de-constrained coordinates with the scatter figure; the three-quantities paragraph
  distinguishing bootstrap precision, the correlated-error bracket, and the spread of the
  *recovered* σ; and the four mechanisms, with R3 excluded and two features left
  unexplained.
- **Appendix retired.** `main.tex` no longer `\input`s it; the file is kept unreferenced
  with a header recording where each part went, so the redistribution can be checked
  against the original before it is deleted.

Builds clean: 0 errors, **25 pages**, all cross-references resolved except the
pre-existing `tab:matchup_counts`.

**Placeholders — both need a MATLAB run:**

- ~~`[[FIG: two-panel sd(M−B) / sd(A−B) orbit-position map]]`~~ **DONE 2026-08-09.**
  Figure 3 is live: `LATEX/figures/fig09_orbit_sigma_pair.pdf`, generated by
  `ISSUE_ANALYSES/Python/plot_orbit_sigma_pair.py` (**D29** — MATLAB still cannot be run
  from this shell, so a Python twin reads the same v7.3 accumulator through h5py). Its
  pooled σ of 0.363 and 0.446 reproduce both `Figure3.png`'s annotations and the values
  implied by Table 2, from three independent directions. Blanking and colour range set by
  measurement, not by eye (**D30**).
- ~~`[[RESULT: bootstrap standard deviation of σ_AMSR-E]]`~~ **DONE 2026-08-09.** Run with
  `'Source','matchups','Bootstrap',500` (35 s) once MATLAB was working (**D31**).
  `boot_ci` was extended to return the standard deviation of the bootstrap distribution
  alongside the percentile CI, and three `sigX_sd` columns added. Values range
  **0.0006** °C (R2, N ≈ 250 k) to **0.0023** °C (R5/JJA, N ≈ 24 k) — two to three orders
  of magnitude below the 0.296–0.628 spread across strata, which is exactly the point the
  §8 three-quantities paragraph makes. Every σ in the run reproduced the manuscript table
  to all printed digits.

**All placeholders are now cleared, and every figure is vector.** `fig09` comes from the
MATLAB `plot_orbit_sigma_pair` (**D32**), `figA2` from a fresh
`plot_region_season_sigma_maps` run carrying the centred day/night labels and the
`[0.1 0.6]` scale, and `figA3` from `plot_sigma_appendix_pair`. Build clean, 26 pages.
`figA1_sigma_regions_map.pdf` was deleted, §6.7's figure having subsumed it.

**Superseded notes:**

- `figA1_sigma_regions_map.pdf` was **orphaned** — §6.7's pending figure outlines the
  regions itself, so the standalone region map is subsumed. Delete it once that figure
  exists.
- The figure files still carry their appendix names (`figA2_`, `figA3_`) although both are
  now body figures. Cosmetic; renaming was deliberately deferred while the figures are
  still being re-rendered.
- `figA2_sigma_region_season_maps.pdf` is Peter's 16:01 render — stacked layout with the
  day/night labels at 25 % / 75 %, i.e. **before** the tweak centring them on the Equator
  lines.

## Task #22 — Does regridding AMSR-E onto the L2eqa grid change its error statistics?

**Status:** done (2026-09-04) — but see the correction below; the first answer was wrong.

**CORRECTED 2026-09-04, by Peter.** The conclusion recorded below — that the analysis
uses the natural-neighbour field — is wrong. It verified the wrong field. The `.nc4`
does hold a natural-neighbour `L2eqa_AMSR_E_SST`, but the matchups take AMSR-E from
`amsreSST_on_modis` in the RSS `.mat`, which is **nearest neighbour**. Checked over all
780 matchups of orbit 003521: sd(parquet − `.mat`) = 0.0000 against 0.0756 °C for the
`.nc`. Recorded as **D56**, which supersedes the second amendment of D55.

**Answered 2026-09-04.** The decisive test turned out not to need a separate RSS swath
read: the group `/Regrid_to_L2eqa` in each URI orbit `.nc4` holds `AMSR_E_lon`,
`AMSR_E_lat` and `AMSR_E_SST` beside `L2eqaLon`, `L2eqaLat` and the stored
`L2eqa_AMSR_E_SST`, so the regridding can be redone on its own inputs.
`verify_amsre_regrid_method.m` does that: over six orbits spanning 2006,
`griddata(...,'natural')` reproduces the stored field to sd 0.0016 °C every time,
against 0.056–0.072 for `'nearest'` and 0.009–0.022 for `'linear'`. The method is
`'natural'`, as `regrid_AMSRE_to_L2eqa.m` says, and it is consistent with the rest of
the pipeline.

`amsre_regrid_noise_split.m` measures what it costs, using the `native_amsre_sst` column
the matchup table already carries: var(native − regridded) = 0.00475 + 0.00526·ΔT₃ₓ₃²,
so the independent per-sample AMSR-E noise is at most 0.049 °C, **1.7 %** of σ_AMSR-E's
variance, and solving the three-way system on each column gives σ_AMSR-E = 0.3760 raw
against 0.3737 regridded — the interpolation costs **0.6 %**. Recorded as D55.

**A wrong answer was reported first and is worth remembering.** Inferring the method
from `matchups_preclip.parquet` gave "nearest neighbour", on two facts that turned out
to mean nothing: the values sit on a 0.01 °C lattice (quantisation on write) and equal
`native_amsre_sst` for 53 % of rows (the interpolant evaluated at a cell close to a
sample). The archive should have been opened before the inference was reported.
Raised by Peter, 2026-08-09, as an objection a referee is likely to make: the analysis
does not use raw {\amsre} values but {\amsre} mapped onto the MODIS equal-area grid.

**The objection has two forms, with opposite consequences.** If the regridding *smooths*,
σ_AMSR-E is biased **low** — the same direction as the correlated-error bias, so the
paper's lower-bound framing already covers it. If it *adds interpolation noise*,
σ_AMSR-E is biased **high**, and that is the damaging case, because it would undercut
reporting the value as a lower bound. The answer therefore has to address the second
form specifically.

**Three arguments already available, none of which is in the manuscript:**

1. **AMSR-E is heavily oversampled, so a 10 km grid is nearly a no-op.** §5.2 states that
   the 6.9 GHz footprint is ≈ 75 × 43 km while adjacent observations are spaced 10 km
   along- and across-track. Neighbouring samples therefore share the large majority of
   their footprint, and the L2eqa cell size was chosen to match that 10 km spacing. The
   regridding maps a sample onto a cell of its own size; it is not an average over many
   independent looks, and there is no ensemble by which random error could be beaten down.
2. **Resolution is set by the footprint, not the grid.** At 75 × 43 km the footprint is
   four to seven times the cell dimension, so no 10 km gridding can smooth structure the
   product does not resolve in the first place.
3. **AMSR-E's own instrument signature survives the regridding — measured.** Task #6.2
   found A−B to be **92% odd** about nadir, an antisymmetric across-track pattern that is
   a conical-scan azimuthal signature, against M−B at **97% even**. A resampling artefact
   would not reproduce the scan geometry of the instrument being resampled. This is the
   strongest of the three because it is empirical rather than argumentative.

**The gap in §5.2, and the cheapest fix.** The text says the {\amsre} field is "regridded
to the L2eqa grid" and never says **how** — nearest neighbour, bilinear, area-weighted.
A referee raising this objection will want the method named, and naming it, together with
the oversampling argument above, defuses most of the objection for the cost of one or two
sentences. **This is the recommended first action** and it needs Peter, since the answer
lives in the URI swath archive's construction rather than in this repo.

**The decisive test, if one is wanted.** Recompute sd(A−B) from the *native* RSS swath
matched to the same buoys, and compare with the 0.446 °C obtained from the L2eqa field.
Equality settles it; a difference measures the effect directly. This needs the RSS orbit
archive (the SMB share noted in `CLAUDE.md`) and a re-run of the matchup construction
against the native field, so it is a substantial job rather than a quick check.

### Resolved 2026-08-09: no reconstruction needed, and the interpolation is identified

**The matchup parquet already carries both fields.** Reading the schema out of the
parquet footer directly (no pyarrow here, so the Thrift footer was parsed by hand):
`buoy_sst`, **`native_amsre_sst`**, **`l2eqa_amsre_sst`**, `conv_modis_sst_cs`,
`l2eqa_conv_modis_sst`, `native_row`, `native_col`, `l2eqa_row`, `l2eqa_col` are present
in `matchups_2003.parquet`, **and in `matchups_filtered.parquet` and
`matchups_preclip.parquet` as well**. Peter's recollection was right and the test is a
measurement rather than an argument. Nothing needs rebuilding.

**The interpolation, found in `~/Git_Repos/MODIS_L2`.** There are **two different**
AMSR-E → MODIS-grid remappings in that repository and they are not equivalent:

| Where | Method |
|-------|--------|
| `Functions/General_Functions/regrid_AMSRE_to_L2eqa.m`, line 128 | `griddata(..., 'natural')` — natural-neighbour (Sibson) interpolation over Voronoi regions. **Averages.** |
| `Main_Programs/convolve_MODIS/process_orbit.m`, local `remap_amsre_to_modis` | 2-D **nearest neighbour** via `knnsearch`. **Does not average at all.** |

`regrid_AMSRE_to_L2eqa.m` is the `'natural'` call Peter remembered, and it also regrids
the wind speed (line 130) that drives the cool-skin correction and the diurnal-warming
filter. But **the `AQUA_RSS_orbit_*.mat` files he named are written by
`process_orbit.m`** (`rss_output_filename.m` builds the name), and their
`amsreSST_on_modis` comes from the *nearest-neighbour* path.

**Which of the two produced the `l2eqa_amsre_sst` column is not determinable from this
repository**, because the matchup table is built by the external Python pipeline. §5.2
describes the L2eqa AMSR-E field as an archive product, which points at the `'natural'`
route, but that is inference, not verification. **Do not write a method into §5.2 without
checking which pipeline fed the matchups.**

**Why the `'natural'` case is defensible anyway, stated correctly.** Sibson interpolation
*is* a weighted mean over neighbours, so it does reduce uncorrelated error — an earlier
note in this file called the regridding "essentially a no-op", which was too strong.
What rescues it is that AMSR-E samples are spaced 10 km while the 6.9 GHz footprint is
≈ 75 × 43 km, so neighbouring samples share most of their footprint and their **errors are
strongly correlated**. Averaging correlated errors reduces variance far less than
averaging independent ones, and not at all in the perfectly-correlated limit.

**The test is written:** `ISSUE_ANALYSES/Matlab/compare_native_vs_l2eqa_amsre.m`. It
recomputes sd(A−B) and the full three-way solution from each AMSR-E field on identical
matchups. **Unrun**, but runnable here now (D31).

**Read the asymmetry, not the sign.** The two fields are not at the same place:
`native_amsre_sst` is the AMSR-E value at its own sample location, `l2eqa_amsre_sst` is
interpolated to the cell the buoy matched into. The l2eqa field is therefore *better
collocated* as well as possibly *smoothed*, and both push its spread down — so a lower
value is ambiguous between them. The informative outcome is the other one: if the l2eqa
spread is **not** lower, neither effect matters and the objection is answered outright.
The script says which case it found.

## Task #23 — Does the Tsamalis sample-size citation actually cover all our three-way analyses?

**Status:** done (2026-08-14) — thresholds verified from the paper itself and the
manuscript corrected. Peter supplied the PDF at
`~/Dropbox/TempForTransfer/tsamalis.pdf`; text extracted with `gs -sDEVICE=txtwrite`
(no `pdftotext` or `pdftoppm` on this machine).
Raised by Peter, 2026-08-14: "if we are going to cite Tsamalis et al, the reference has to
work for all of our 3-way analyses, which is why I asked the question."

### Where the claim is made

Two typeset sentences, both asserting the threshold is met without stating it:

- **§6.5**, `06_methodology.tex` — "sets out sample-size guidance … our matchup table is
  **well above the required threshold in every stratum reported**."
- **§7.1**, `07_results.tex` — "whose recommended sample-size requirements for stable
  variance recovery are **comfortably exceeded by our dataset**."

§6.5's is the load-bearing one, because "every stratum reported" is a claim about all the
stratified analyses, not about the global N.

### The smallest N in each stratified analysis

| analysis | stratification | smallest N |
|----------|----------------|-----------:|
| §7.1 global | none | 2,892,670 |
| §7.4 region × season | 6 × 4 | **23,795** (R5/JJA) |
| §7.3 cloud-edge | 3×3 invalid count, 9 bins | **not stated anywhere** |
| §7.5 Hovmöller | month × 2° zonal band | **no floor stated**; count is plotted, not thresholded |
| §7.4 Figure 6 | 2° × 2° cells | **100** — stated as the display floor, in both the text and the caption |

**Figure 6 is the exposure.** Its floor of 100 matchups per cell is three to four orders of
magnitude below the global N the claim was written for, and by construction cells sitting
at exactly that floor are in the figure.

### The thresholds — VERIFIED, quoted from the abstract

> "It is established that the ideal number is at least 500. Numbers below 200 on average
> would underestimate the true value of random uncertainties, while for numbers of about
> 100 or below numerical instabilities appear preventing the convergence to a solution
> with this issue becoming more acute as the number becomes smaller."

His introduction attributes the lineage: Scipal et al. (2008) used a minimum of 100 to
avoid numerical problems, and Zwieback et al. (2012) derived 500 triplets as the number
needed for 10 % relative uncertainty. The search summary quoted below was correct; it is
kept only as a record of what was and was not corroborated at the time.

### Manuscript corrected, 2026-08-14

- **§6.5** now states all three limits, notes that the global and 24-stratum estimates
  clear them (smallest stratum \num{23795}), and names Figure~\ref{fig:spatial_sigma} as
  the one analysis that approaches them.
- **§7.1** replaces "comfortably exceeded" with the specific comparison — three orders of
  magnitude globally, a factor of forty in the smallest stratum.
- **§7.4** gains the caveat at Figure 6: its sparsest cells sit at the instability limit,
  the map should be read for large-scale pattern rather than individual sparse cells, and
  those cells — concentrated at high latitude and near coasts — are likely to be
  *underestimates*. **Floor left at 100 per Peter's instruction.**

### Superseded — the pre-verification note

### The threshold itself — NOT VERIFIED

`[[CITE: Tsamalis 2022 (RSE 272, 112936) sample-number thresholds — needs confirming
against the paper]]`

A web search returns "at least 500 collocations ideal; below 200 on average underestimates
the true random uncertainties; about 100 or below produces numerical instabilities
preventing convergence". **Those numbers come from a search summariser and could not be
corroborated.** ScienceDirect returns 403, and Crossref, OpenAlex, Semantic Scholar and
the author's Zenodo deposit all carry no abstract. They are recorded here only so the
question can be settled quickly, and **must not be written into the manuscript until
someone reads the paper.**

**If they are right**, the consequences are specific: the 24 region × season strata pass
comfortably at 47× the 500 figure; but Figure 6's 100-matchup floor sits exactly at the
numerical-instability threshold, and every cell between 100 and 200 would be
*underestimating* σ — which is the direction that matters, since those maps are used to
argue where each instrument performs worst.

### What to do once the threshold is known

1. **Raise Figure 6's floor** to whatever Tsamalis supports, and say so in the caption.
   This costs sparse high-latitude and coastal cells, which are exactly the ones the
   §7.4 text currently comments on.
2. **State the floor for §7.3 and §7.5**, which currently give none.
3. **Narrow §6.5's claim** or make it checkable by naming the number. As written it
   asserts something about every stratum that has not been verified for the smallest of
   them.

## Task #24 — Tsamalis attributes AMSR-E's day/night σ difference to wind speed, not diurnal warming

**Status:** done (2026-10-09) — §7.1 already said our results do not support Tsamalis (the
wind-matched test of Task #26); Peter asked for that, and why. Added the reason: Tsamalis
equalises wind by a 10 m/s threshold on both branches, which also moves the night-time mean
latitude from ≈25°S to ≈40°S (his §6.1, Fig. 8b), so his test cannot separate wind from a
southern daytime effect; ours holds wind fixed within one latitude band and resolves swath
position. Superseded status: todo — flagged, not acted on. It changes a scientific attribution in §7.1, so
it is Peter's call.
Found 2026-08-14 while reading Tsamalis (2022) for Task #23.

**§7.1 currently says**, of the day/night split: "The day-night difference is largest for
{\amsre} ($\approx 0.06\,^{\circ}$C), whereas the corresponding differences for {\modis}
and the buoy are less than $0.02\,^{\circ}$C. This pattern is consistent with residual
diurnal-warming contamination not removed by the 6\,m\,s$^{-1}$ wind cut."

**Peter's own red comment sits directly above it**, saying he is not comfortable with that
argument: the day–night difference should not be larger for AMSR-E than MODIS, the sign is
wrong, and the AMSR-E difference is far larger than the small number of diurnal-warming
cases surviving a 6 m/s cut could produce.

**Tsamalis answers it.** From the abstract, verbatim:

> "This theoretical equation has been used to study the robustness of the differences in
> AMSR-E random uncertainties between day and night. **The differences are mainly due to
> wind speed dependence, manifested also as latitudinal dependence.** … The AATSR random
> uncertainty slightly decreases linearly with wind speed, while **AMSR-E increases by up
> to 50 % between low and high wind speeds.**"

Three things follow, and each matches something already measured in this repo:

1. **The diurnal-warming attribution in §7.1 is probably wrong**, and the published
   alternative — a wind-speed dependence in the AMSR-E retrieval — explains the sign, the
   magnitude and why it is AMSR-E-specific. It also explains why a 6 m/s cut does not
   remove it: the cut selects *high*-wind daytime cases, which is exactly where Tsamalis
   says AMSR-E is worst.
2. **The infrared/microwave contrast is his too**: AATSR's σ *decreases* slightly with
   wind while AMSR-E's *increases* by up to 50 %. That is the published version of what
   Task #19 measured — MODIS close to featureless across the orbit, AMSR-E strongly
   structured.
3. **It explains the day/night-*symmetric* part of the southern anomaly** (Task #19): the
   Southern Ocean is the windiest water on Earth, and elevated AMSR-E σ there is expected
   on his account. It does **not** explain the day-only left–right asymmetry, which
   remains geometric — wind cannot pick a side of the swath.

**Also worth carrying:** Tsamalis finds the random uncertainty depends on SST itself,
which "violates one of the assumptions behind TC", and suggests mitigating it by applying
triple collocation within intervals of SST. That is an independent argument for
stratifying, and it is close to what §6.7 already does — by orbit position rather than by
SST.

**Suggested edit, not made:** replace the diurnal-warming sentence with the wind-speed
attribution citing Tsamalis, which would also resolve Peter's red comment rather than
leaving it open.

## Task #25 — Figure 8's southern seasonal cycle: how much is R6, and is wind enough?

**Status:** done (2026-08-14) — measured.
Code: `ISSUE_ANALYSES/Matlab/hovmoller_without_R6.m`.

Peter, 2026-08-14: Figure 8's top panel shows σ_AMSR-E rising through southern winter as
far north as ~10°S, consistent with Figures 3 and 9. Tsamalis attributes such behaviour to
wind speed — acting, as Peter notes, through surface roughness and hence microwave
emissivity, which is the standard mechanism. His question: **would that panel keep its
seasonal shape if R6 were excluded?**

**σ_AMSR-E over 60°S–10°S, by month of year (°C).** R6 is 6.4 % of all matchups but
**17.1 %** of this band.

| subset | Jan | Apr | Jul | Oct | amplitude |
|--------|----:|----:|----:|----:|----------:|
| all | 0.362 | 0.415 | 0.463 | 0.392 | **0.107** |
| no R6 | 0.347 | 0.364 | 0.403 | 0.370 | **0.062** |
| night only | 0.337 | 0.352 | 0.379 | 0.358 | **0.050** |
| day only | 0.396 | 0.486 | 0.540 | 0.428 | **0.158** |
| day, no R6 | 0.373 | 0.395 | 0.443 | 0.386 | **0.096** |

### The direct answer

**No — but the cycle survives.** Dropping R6 cuts the amplitude from 0.107 to 0.062, a
**42 % reduction**, so the panel would look materially flatter. But the winter maximum
remains, in the same phase, and **it is still there at night (0.050), where R6 cannot
contribute at all** because R6 is wholly daytime. The seasonal cycle is not an R6 artefact.

### The part that supports Peter's doubt

**Wind is day/night symmetric, so a wind-only explanation predicts equal day and night
amplitudes. They are not equal:**

- day **0.158** against night **0.050** — a factor of **3.2**
- and with R6 removed, day **0.096** against night **0.050** — still a factor of **1.9**

So the daytime amplification is **not confined to R6**; R6 is its most extreme corner, not
its source. There is a daytime-specific seasonal excess across the whole southern band that
wind alone does not account for.

**The diurnal-warming filter works against this observation rather than producing it.** It
removes daytime matchups below 6 m/s, and low winds are commoner in austral summer, so the
summer daytime sample is biased toward higher winds — which would *raise* summer σ and
*compress* the day amplitude. The day amplitude is nevertheless the larger one.

### Where this leaves the three explanations

1. **A day/night-symmetric seasonal cycle, amplitude ≈ 0.050 °C** — consistent with
   Tsamalis's wind-speed dependence, and the part his result covers.
2. **A daytime-specific seasonal excess roughly doubling it, outside R6** — not explained
   by wind, since wind does not know whether the Sun is up.
3. **A left–right asymmetry within the daytime excess**, concentrated in R6 — not explained
   by wind either, since wind does not know which half of the swath a matchup falls in.

Sample sizes are ample throughout: the band holds \num{1073537} matchups, roughly 90 k per
month, far above the Tsamalis limits of Task #23.

## Task #26 — Is the day/night σ excess just a wind asymmetry?

**Status:** done (2026-08-14) — measured, and the answer is no.
Code: `ISSUE_ANALYSES/Matlab/wind_matched_day_night.m`.

Peter, 2026-08-14, pushing back on "wind is day/night symmetric": *are you sure there is
not a day–night asymmetry in wind speed? I thought that there was.* He is right, the claim
was too glib, and it was wrong in two ways at once — there is a real diurnal cycle in ocean
surface wind, and more importantly our two branches have different wind distributions **by
construction**, since the §6.2 diurnal-warming filter removes daytime matchups below
6 m/s and leaves night untouched.

### 1. The asymmetry is real in our data, and it is almost entirely our own filter

Mean AMSR-E wind speed over 60°S–10°S, m/s:

| | Jan | Apr | Jul | Oct |
|---|---:|---:|---:|---:|
| day, raw | 8.39 | 8.77 | 9.25 | 8.71 |
| night, raw | 6.09 | 6.51 | 7.38 | 6.66 |
| day, ≥6 | 8.39 | 8.77 | 9.25 | 8.71 |
| night, ≥6 | 8.29 | 8.59 | 9.17 | 8.68 |

The raw gap is **≈2.2 m/s**, which is large and would matter. But **45 % of night matchups
lie below 6 m/s against 0 % of day matchups** — the filter has removed the entire daytime
low-wind population. Applying the same floor to both branches closes the gap to
**0.05–0.10 m/s**. So the apparent diurnal wind asymmetry in this dataset is our own
selection, not geophysics.

### 2. The decisive test: hold wind fixed

σ_AMSR-E in wind bins, both branches floored at 6 m/s:

| wind (m/s) | N day | N night | σ day | σ night | day − night |
|-----------:|------:|--------:|------:|--------:|------------:|
| 6–8 | 200,837 | 161,791 | 0.417 | 0.351 | **+0.066** |
| 8–10 | 147,402 | 115,054 | 0.469 | 0.389 | **+0.080** |
| 10–12 | 64,745 | 47,056 | 0.535 | 0.421 | **+0.113** |
| 12–14 | 21,054 | 14,202 | 0.548 | 0.470 | **+0.078** |
| 14–20 | 10,572 | 7,874 | 0.568 | 0.536 | **+0.032** |

**At every matched wind speed the daytime σ is higher, by 0.032 to 0.113 °C.** Wind is held
fixed, so no wind-speed dependence of any shape can account for the difference. This is a
stronger statement than the amplitude comparison it replaces, which depended on the unknown
shape of σ(wind).

**Tsamalis is confirmed at the same time.** σ rises with wind on both branches — 0.417 to
0.568 by day (+36 %) and 0.351 to 0.536 at night (+53 %) — bracketing his "up to 50 %
between low and high wind speeds". Both things are true: wind matters, *and* something
day-specific sits on top of it.

### 3. And the seasonal amplitude survives the matching

With the same 6 m/s floor on both branches, the amplitude is **0.158** by day against
**0.054** at night — still a factor of 2.9. The filter is not producing it.

### What this replaces

The earlier argument — "wind is day/night symmetric, so equal amplitudes are predicted" —
was wrong on its premise and should not be used. The correct argument is the wind-matched
comparison above. **Conclusion unchanged, reasoning replaced.**

### CORRECTION 2026-08-14: most of the gap is R6, and the earlier claim was wrong

Peter asked how much of the day-minus-night gap in Figure 6 is R6. **Roughly 80 % in the
well-populated bins**, from `wind_matched_day_night.m` with the day series split on R6
membership:

| wind (m/s) | σ day | σ night | gap | σ day, no R6 | gap without R6 | R6 share |
|-----------:|------:|--------:|----:|-------------:|---------------:|---------:|
| 6–8 | 0.417 | 0.351 | +0.066 | 0.365 | **+0.014** | 79 % |
| 8–10 | 0.469 | 0.389 | +0.080 | 0.399 | **+0.010** | 88 % |
| 10–12 | 0.535 | 0.421 | +0.113 | 0.447 | **+0.025** | 78 % |
| 12–14 | 0.548 | 0.470 | +0.078 | 0.462 | **−0.008** | — |
| 14–20 | 0.568 | 0.536 | +0.032 | 0.498 | **−0.038** | — |

R6 holds only **17 %** of this band's matchups but carries ~80 % of the day/night gap, and
outside R6 the gap nearly vanishes and reverses sign in the two sparsest bins (n = 8924 and
4093 for the R6-excluded daytime series, so those two are the least well determined).

**This contradicts what Task #25 concluded** — that the daytime excess is "broader than R6"
— and the earlier reasoning was faulty in a way worth recording. Task #25 compared the
*seasonal amplitude* of a wind-floored daytime series against an **unfloored** night series,
so 45 % of the night sample lay below 6 m/s and the comparison was still contaminated by
exactly the wind confound Peter had warned about. Matching on wind removes it, and the
conclusion inverts. **The Task #25 amplitude comparison should not be cited.**

**What the corrected result means is stronger, not weaker.** The daytime penalty is
concentrated in one corner of the swath rather than spread across the daylit orbit — which
is what makes viewing geometry the plausible explanation and geophysics the implausible
one, since wind, sea state and upper-ocean thermal structure cannot distinguish the two
halves of a swath sampling the same water at the same local time.

### Now a manuscript figure (Peter, 2026-08-14)

`ISSUE_ANALYSES/Matlab/plot_wind_matched_day_night.m` → **Figure 6** in §7.2, the
wind-speed section, which is where it belongs because §7.2 already carries the
diurnal-warming argument this bears on. `LATEX/figures/fig06_wind_matched_day_night.pdf`.

Two paragraphs added to §7.2: one stating the wind dependence and citing Tsamalis for it,
one stating that the daytime values sit above the night-time values in **every** bin and
that holding wind fixed rules out any wind-speed dependence as the cause. Bootstrap error
bars (B = 200) are 0.0008–0.0046 °C, an order of magnitude below the 0.032–0.113 °C
separation, so the figure shows on its face that this is not sampling noise. The mechanism
is explicitly **not** identified there; it points forward to §7.4 and §8.

### Confounds considered

A MODIS-side error cannot do this: adding variance to $M$ raises $V_{AM}$ and $V_{MB}$
equally and leaves $\sigma_A^2 = \tfrac12(V_{AM}+V_{AB}-V_{MB})$ untouched, so a
day/night asymmetry in the cool-skin correction would not appear as a day/night asymmetry
in σ_AMSR-E. Both branches cover the same latitude band and all twelve months. What remains
different by day is the illumination and the scan geometry relative to the Sun.

## Task #27 — Split §2 into scientific and methodological contributions

**Status:** doing — §2 and §7's intro rewritten (2026-08-23); §8 and §9 not yet swept.

Peter, 2026-08-23: *the methodological contributions are really the minor contributions from
a scientific perspective. What is really important is the characterization of the AMSR-E
errors, especially the left-right difference in the error structure as well as the apparent
high latitude issues.* He asked for two subsections in §2, and for the footprint convolution
to be added as a contribution. Recorded as **D41**, which also retires **D15**.

### Done

- `LATEX/sections/02_contribution.tex` rewritten: **2.1 Scientific contributions** S1–S4 and
  **2.2 Methodological contributions** M1–M6. S3 (across-swath structure and the daytime
  left–right asymmetry) and S4 (latitude and season) are new claims; the footprint
  convolution is new as **M2**. Items carry `\label{con:...}` and are cited by `\ref`, so
  they render as "contribution S3" / "contribution M2" and cannot desynchronise.
- `LATEX/sections/07_results.tex` intro now cites the labels rather than bare numbers.
- Builds clean: 29 pages, 0 errors, 0 undefined references.

### Not done — the parts that need Peter's eye

1. **§8's "Where the L2 framework earns its place"** still says the cloud-edge result is
   *"the genuinely L2-specific contribution"* and that everything else is a *"supporting
   methodological choice"*. Under D41 the swath asymmetry has an equal claim to being
   L2-specific — arguably a stronger one, since a half-swath contrast is invisible at L3 by
   construction. That paragraph needs rewriting and it is an argument, not a copy-edit.
2. **§9 (Conclusions)** has not been read against the new S1–S4 list.
3. **§1's closing roadmap paragraph** says Section 2 "states the contributions explicitly";
   it does not mention that they now come in two kinds. One clause would fix it.
4. **The wording of S3 and S4 is a scientific judgment**, drafted from Table 4 and §8 and
   deliberately hedged to match §8's posture (characterization offered, mechanism not).
   Every number in them is quoted from `tab:region_season` or §8, none is new.

## Task #28 — Three diagnostics behind the Table 3 estimator ratios

Status: done (2026-08-29)

Peter's three checks on the ratios between Table 3's estimator columns, from the
2026-08-29 reading of `pairwise_estimator_stats.md`. Full write-up in
`ISSUE_ANALYSES/Reproduce_manuscript_tables/estimator_ratio_diagnostics.md`;
decisions D45–D47.

1. **Is the MODIS unclipped/clipped ratio of 1.156 different from 1?**
   `sigma_ratio_bootstrap.m`. Yes — 95 % orbit-cluster bootstrap CI [1.146,
   1.167], 30 bootstrap SD from 1. The more useful comparison is against a
   Gaussian null for the clip geometry, which gives 1.0154 for both satellites;
   the measured MODIS excess over that null is +0.140.
2. **What fraction of anomalous MODIS values are also anomalous AMSR-E values,
   and where are they?** `outlier_attribution.m`. 12.7 % against 3.0 % expected
   under independence (4.2× enrichment); of those, 93.6 % same-signed and 88.2 %
   with the two satellites agreeing — the buoy is the odd measurement out. B-odd
   rate rises 57-fold across deciles of local 3×3 MODIS SD; hotspots are
   western-boundary-current fronts. 9,329 co-anomalous matchups exported with
   lat/lon to `coanomalous_matchups.csv` in the Dropbox analysis folder; maps in
   `outlier_attribution_maps.pdf`.
3. **Apply the same clip to the buoy and test the core for Gaussianity.**
   `buoy_clip_gaussianity.m`. Clipped on M−B the buoy core has skewness −0.02
   and excess kurtosis +0.18, the cleanest of the three; σ_buoy falls from 0.243
   to 0.199–0.211 depending on which difference is clipped. Q–Q plots in
   `buoy_clip_qq.pdf`.

## Task #29 — Rewrite §7.1 *Robustness across estimators* from D45–D47

Status: doing (started 2026-10-09) — paragraph drafted in §7.1 from D45–D47 with every
number re-derived on `_lonfix` (the three scripts now take `'Generation'`); the old paragraph
is kept commented out beside it; waiting on Peter's read. Includes the D45 live-tension
sentence (buoy σ 13–18 % lower under a buoy-aware clip).

Peter's stated next step once #28 was done. The paragraph currently explains the
buoy spread by amplification "on arithmetic grounds alone" and says nothing about
what the clip selects on. The replacement is built from the mechanism of D45 (the
clip is a satellite clip), the scene attribution of D46, and the corrected
amplification statement of D47. Not started — the framing is Peter's call, and
the open question of whether to state that σ_buoy is 13–18 % lower under a
buoy-aware clip (D45 live tension) has to be settled first.

**2026-09-01 — the representativeness paragraph now has a quantitative ladder.**
`three_way_by_3x3_range.m` stratifies the headline table by `dT3x3`, the max−min
MODIS SST over the 3×3 L2eqa neighbourhood (30 km). σ_buoy falls from 0.243 to
**0.154** °C in the most homogeneous decile and rises to 0.435 in the least, while
σ_AMSR-E is nearly flat (0.379 → 0.391). That is the representativeness mechanism
measured directly, and it is a stronger statement than §7.1 currently makes.
Tables in `ISSUE_ANALYSES/Reproduce_manuscript_tables/three_way_by_3x3_range.md`;
clip convention recorded as D49.

## Task #30 — Redo the 24-stratum analysis on the most homogeneous dT3x3 decile

Status: done (2026-09-01)

Peter's question: the recent finding that σ_buoy is driven by the point-versus-areal
mismatch raises whether the odd AMSR-E swath behaviour of Table 4 / Figure 10 is the
same thing in disguise. Rerun the 24 strata on `dT3x3 < 0.155` °C and compare.

Answer: it is not. σ_AMSR-E region means move by at most 0.006 °C while σ_buoy falls
30–43 % in every region, and the R6−R5 JJA contrast strengthens from +0.181 to +0.203.
All 24 strata keep more than 2,400 matchups, above the 1,000 Peter hoped for. Recorded
as D50; write-up in `ISSUE_ANALYSES/Reproduce_manuscript_tables/region_season_low_dT3x3.md`.

`region_season_three_way.m` gained `'Select'`, `'ExtraVars'` and `'OutName'` to make
this possible; the default path was verified unchanged against the published values.

**2026-09-01, second pass (Peter's asks).** Bootstrap CIs added at B = 500; a
Table-4-format LaTeX companion emitted to `table_region_season_low_dT3x3.tex`; the
Figure-10 equivalent drawn to `fig_region_season_maps_low_dT3x3.pdf`; and
`modis_3x3_range_hist.m` now marks the decile boundaries rather than the quartiles,
with the lowest-decile edge drawn in red, since Peter wants that figure for an
appendix alongside the decile table. The CIs corrected the first reading — see the
amendment to D50.

## Task #31 — Write §6.8, the dT3x3 homogeneity stratification

Status: done (2026-09-02)

Peter's ask after the decile work of Tasks #28–#30: a methodology subsection describing
the max−min 3×3 MODIS stratification, showing the histogram with the decile boundaries.

Added to `LATEX/sections/06_methodology.tex` after §6.7, as
`\label{sec:methodology_dt3x3}`. Defines `dT3x3` as Equation (10); states that stage 2
of the cascade makes it defined on all \num{2892670} post-clip matchups without loss;
gives the 10 km cell size and hence the 30 km neighbourhood; states plainly that the
index is a lower bound on the point-versus-areal mismatch because each L2eqa cell is
already a 10 km average; reports the distribution and the 0.005 °C quantisation; lists
the nine decile boundaries; and records the clip-before-decile convention of D49.
Figure at `LATEX/figures/fig10_modis_3x3_range.pdf`, rendering as the manuscript's
Figure 5.

Verified: `main.pdf` builds to 31 pages with no undefined references or citations, and
`main.aux` shows §6.8, Equation (10) and Figure 5 resolving. **Not** visually inspected
on the typeset page — `pdftoppm` is not installed on this machine.

Not done: no results subsection reporting the stratified solutions, and §6.8 does not
yet mention the fixed physical edges (0.5, 1.0, 1.5, 2.0 °C) used for the Table-3-style
tables of Task #28.

---

## Task #32 — Validate the D56 natural-neighbour rebuild against the old parquets

Status: doing — all ten years compared **both ways** on 2026-09-26, per year (**D59**) and
pooled under the manuscript's single ten-year clip; results in
`ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.md`. **The rebuild
is validated across the record and the pooled numbers exist**: sigma_AMSR-E 0.3737 ->
0.3697 degC pooled (-1.07 %), sigma_MODIS and sigma_buoy unmoved at the fourth decimal,
shared inputs bit-identical in all ten years. The pooled old-file column reproduces the
published pipeline exactly — 2,959,813 pre-clip and **2,892,670** post-clip rows, the
headline N, at 0.3737 / 0.2701 / 0.2429. Still `doing` for `DOCS/three_way_comparisons.md`,
which is unregenerated, and for the undiagnosed coverage-gain step change below. See also
Task #33, which came out of this.

The rebuild (`DOCS/matchup_rebuild_spec.md`, code in the `MODIS_L2` repo) is
producing `PCC-matchups_natural/matchups_<yyyy>.parquet` on the `MODIS_L2_Orbits`
share, one year at a time. Each finished year is checked against its
`matchups_v2` predecessor before the rebuild is trusted: the three-way sigmas must
be close, and every cascade input other than AMSR-E must be carried through
unchanged.

`ISSUE_ANALYSES/Matlab/compare_natural_vs_nearest_sigma.m` does a year in one call;
the results live in `ISSUE_ANALYSES/natural_neighbour_rebuild/README.md`.

### 2002 — passed

Full numbers in the issue README. The headline, iterative-3σ and per-year:

- σ_AMSR-E 0.3669 → 0.3637 °C (−0.9 %), σ_MODIS 0.2814 → 0.2801, σ_buoy 0.2401 → 0.2404.
- sd(natural − nearest) = 0.0862 °C over 548,307 rows, mean −0.0000 — unbiased, and
  beside the 0.0756 °C measured at field level for orbit 003521 in D56.
- All 1,606,530 rows present in both, same order; every cascade input but AMSR-E
  bit-identical.
- Post-cascade N 61,674 → 61,342, a 0.55 % loss, all of it at stage 3.

### The coverage loss — diagnosed 2026-09-12, and it split in two

The natural-neighbour column is **NaN on 114,030 rows where the nearest-neighbour
column had a value**, against 4,590 the other way — a 16.5 % net loss of raw AMSR-E
coverage. Ten cases were diagnosed against the orbit files; full write-up in the issue
README. Two mechanisms, and only one of them is expected behaviour:

- **Insufficient good surrounding values — 8 of the 10 cases.** Natural-neighbour
  refuses to step over AMSR-E cells with no retrieval; nearest-neighbour steps over
  them to a good cell further away. Confirmed by re-running `griddata` with and without
  the NaN-SST samples: removing them recovers a value within 0.01–0.15 °C of the old
  one every time. Expected, and arguably the more honest of the two behaviours.
- **A longitude-convention defect — the other 2, and ~28 % of a 50-row sample.**
  See Task #33.

**The σ comparison is unaffected** — stage 2's 3×3 screen has already removed most of
the affected rows, the cascade loses 438 to the whole effect, and where the new field
has a value it is measurably closer to `native_amsre_sst` than the old field is
(sd 0.131 against 0.157 °C; 25 rows beyond 3 °C against 105).

### Remaining

- ~~**Not** re-running per year — Peter's call, 2026-09-12: the analysis will be done on
  all ten years at once when processing finishes.~~ **Superseded by D59, 2026-09-26:**
  "all ten years at once" was read as ten per-year comparisons, which is what was run.
- **The coverage gain has a step change between 2006 and 2008 and no mechanism** — rows
  where natural neighbour has a value and nearest neighbour does not go from 0.22–0.29 %
  of all rows in 2002–2006 to 1.69–1.88 % in 2008–2010. The *losses* stay a flat
  14.5–17.2 % of old coverage throughout, so this is not the Task #32 mechanism and not
  Task #33's defect. Post-cascade it flips the sampling effect's sign after 2007.
  **Undiagnosed and unmeasured.**
- ~~Once all ten exist, run the cascade across all years together so the clip matches
  the manuscript's, and produce the numbers that would actually replace the
  published σ.~~ **Done 2026-09-26** by
  `ISSUE_ANALYSES/Matlab/pooled_natural_vs_nearest_sigma.m`, 8.4 min: σ_AMSR-E 0.3737 →
  0.3697 °C on own rows (−1.07 %), 0.3718 → 0.3686 on common rows (−0.86 %), σ_MODIS
  0.2701 → 0.2699, σ_buoy 0.2429 → 0.2428, N 2,892,670 → 2,900,766. **Nothing in the
  manuscript has been changed on the strength of it**, and no bootstrap intervals have been
  computed for the new σ.
- Regenerate `DOCS/three_way_comparisons.md` at that point — it is the one-table summary
  of all six configurations and is currently 2002-only with a per-year clip.

---

## Task #33 — The AMSR-E regrid mixes two longitude conventions

Status: done (2026-09-30) — fixed in the `.nc4` archive as `MODIS_L2` Task #14, and the matchups refreshed into `PCC-matchups_natural_lonfix/` (D57's new generation). Earlier: blocked (deferred by D57) — measured and localized 2026-09-12. **D57: the rebuild
is not restarted for it.** The fix goes in later, the orbit regrid and matchups re-run,
and the result written to a **new parquet filename** so the two generations coexist. It
costs matchups and not σ (quantified below).

`regrid_AMSRE_to_L2eqa.m` (`MODIS_L2`, `Functions/General_Functions/`) ends in

```matlab
griddata(AMSR_E_lon_to_use, AMSR_E_lat_to_use, AMSR_E_SST_to_use, ...
         L2eqa_lonmodis_med(valid_indices), L2eqa_latmodis(valid_indices), 'natural')
```

**`AMSR_E_lon` and `L2eqaLon` are each stored continuously unwrapped, on independent
branches, and nothing reconciles them.** Measured from the orbit files: orbit 002993
has `AMSR_E_lon` in [−85.29, 363.74] against `L2eqaLon` in [−551.24, −1.77]; orbit
000884 has [−509.58, 0.00] against [−254.82, 101.47].

At one orbit-002993 matchup the L2eqa cell reports longitude −63.685 and the nearest
AMSR-E sample **in the same raw frame is 2,972 km away**; add 360° and it is 4.5 km
away, with 95 of 95 samples within 50 km carrying good SST. The query is thrown
outside the convex hull purely by the branch mismatch, and natural-neighbour returns
NaN. `griddata` knows nothing about longitude periodicity, so nothing catches it.

### Scope

- **14 of 2,309 orbits in 2002 lose 100 %** of their AMSR-E matchups. Every cell of
  orbit 000884's `L2eqa_AMSR_E_SST` is NaN — all 934,264.
- A 50-row sample puts **7 of 25 lost rows (28 %)** on this mechanism against 1 of 25
  kept rows. The binomial 95 % interval on 7/25 is roughly 12–49 %, so this is bounded
  as significant rather than pinned. On 2002 that is order 30,000 of the 114,030 lost
  rows — far more than the 2.9 % the 14 all-lost orbits account for.

### It costs coverage, not correctness

Checked, because a displaced query could in principle land inside the hull elsewhere
and return a value from the wrong part of the orbit. Against `native_amsre_sst` — a
direct index that cannot be displaced — over the 548,307 rows where both regriddings
return a value, the **new** field beats the old on every measure: sd of difference
0.1312 against 0.1566 °C, p99.9 1.24 against 1.59, rows beyond 3 °C 25 against 105,
and sd against the buoy 0.8037 against 0.8109. `max|new − old|` is 2.58 °C with 9 rows
above 2 °C — nothing resembling a value pulled from elsewhere in the orbit.

**One loose end:** 1 of the 25 kept rows also showed a branch mismatch, meaning a
stored value was produced with no AMSR-E sample within 100 km of the query in the
frame `griddata` used. One row cannot distinguish "rare" from "4 %". Not chased.

### Does fixing it change the σ, or only the matchup count? — only the count

Measured by `lost_rows_sigma_impact.m`. Two routes by which a fix could move the σ,
both bounded:

- **Rows restored.** Running the old cascade with the old *A*, dropping all 405
  post-cascade rows the new field loses moves σ_A by **−0.0016 °C**, σ_M by −0.0001,
  σ_B by −0.0004. That is the ceiling on the entire coverage effect; a longitude fix
  recovers only the branch-mismatch share, about a quarter, so ~0.0004 °C.
- **Values already wrong.** Post-cascade only 104 rows sit beyond 0.5 °C from
  `native_amsre_sst`, 21 beyond 1 °C, 3 beyond 2 °C, none beyond 3 °C, of 61,342.
  Excluding every one of them moves σ_A by **−0.0006 °C**.

Against the 0.0032 °C the rebuild itself moves σ_A, both are two orders of magnitude
down, and the manuscript reports σ to 0.01 °C — more than an order of magnitude above
the larger of the two. **No reported σ and no discussion changes; only N does, and N is
already changing because of the rebuild.** Recorded as **D57**.

### A finding that came out of it — the dropped rows had bad AMSR-E

Raw pairwise sd on the 405 rows the new field drops: A−B **1.9037 °C** against 0.5023
on the rows it keeps, while M−B is nearly unchanged (0.4526 against 0.3949). The fault
is specifically in *A*. **The natural-neighbour field is screening out bad AMSR-E, not
losing good AMSR-E** — these are the places where nearest-neighbour reached past missing
cells for a distant value and got a poor one. An argument for the rebuild independent of
the coverage question, and it means the −0.0016 above is pessimistic: a fix would add
back rows with *good* values, not the bad old ones.

### The fix, when it is worth doing

Bring both fields onto a common branch before the `griddata` call — unwrap
`AMSR_E_lon` about the median of `L2eqa_lonmodis_med`, or reduce both to −180…180 and
handle the dateline explicitly. **This is in the `MODIS_L2` repo, not this one**, and it
would mean re-running the orbit regrid and then the matchup rebuild.

---

## Task #34 — Three-way with the 1 km MODIS pixel nearest the buoy

Status: doing — test run on 2002 complete (2026-09-12) as **two separate analyses**, one
per 1 km field. **D58: the stratified work carries `regridded_sst_center` only**;
`SST_In_center` stays in the issue README as a 2002 reference point. Waits on the rest of
the rebuild.

Replace the footprint-convolved L2eqa MODIS with the single 1 km pixel nearest the buoy,
so *M* and *B* sit on nearly the same spatial scale. Full write-up in
`ISSUE_ANALYSES/one_km_modis_three_way/README.md`;
`ISSUE_ANALYSES/Matlab/three_way_1km_modis.m` runs one field or both.

### How close is the 1 km pixel? — `buoy_modis_separation_2002.pdf`

The claim that *M* and *B* share a scale is only as good as this, and the swath search
accepts anything within 50 km. **In the analysed population the pixel is essentially on
the buoy**, because stage 2's 3×3 screen indirectly forces it:

- `regridded_sst_center`: median **0.61 km**, p90 3.32, p99 6.49; 68.0 % within 1 km.
- `SST_In_center`: median **0.55 km**, p90 1.75, p99 4.63; 81.2 % within 1 km.

Over all available rows the medians are 7.26 and 5.24 km, so the cascade — not the
search — is what makes the scales match. The distance cut is therefore nearly a no-op
under the full cascade: ≤ 50 km to ≤ 10 km costs 7 matchups of 60,524.

### 2002, like for like, identical rows, ≤ 5 km, °C

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">M</th><th align="right">σ_A</th><th align="right">σ_M</th><th align="right">σ_B</th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved (~50 km)</td><td align="right">0.3646</td><td align="right">0.2781</td><td align="right">0.2406</td><td align="right">57,999</td></tr>
<tr style="background:transparent;"><td>regridded_sst_center (1 km)</td><td align="right">0.3934</td><td align="right">0.3410</td><td align="right">0.1821</td><td align="right">57,984</td></tr>
<tr style="background:transparent;"><td>convolved (~50 km)</td><td align="right">0.3635</td><td align="right">0.2786</td><td align="right">0.2402</td><td align="right">59,651</td></tr>
<tr style="background:transparent;"><td>SST_In_center (1 km)</td><td align="right">0.3945</td><td align="right">0.3691</td><td align="right">0.1838</td><td align="right">59,697</td></tr>
</tbody>
</table>

### The σ table is misleading on its own

From the triple-collocation identity, the pairwise sds move convolved → 1 km as:

- `regridded_sst_center`: A−M 0.4586 → 0.5206 (**+0.062**), A−B 0.4369 → 0.4335 (flat,
  as it must be), M−B 0.3678 → 0.3866 (**+0.019**).
- `SST_In_center`: A−M 0.4580 → 0.5402 (**+0.082**), A−B 0.4357 → 0.4353 (flat),
  M−B 0.3679 → 0.4123 (**+0.044**).

**Putting MODIS on the buoy's scale makes MODIS–buoy agreement slightly worse, not
better**, for both fields. The eye-catching σ_buoy drop to ~0.18 is the inversion
redistributing the extra A−M variance — σ_B = ½(V_AB + V_MB − V_AM), with V_AB flat and
V_MB up — **not evidence the buoys are better than the manuscript says.** The 1 km pixel
is 0.6 km from the buoy against a ~50 km footprint and still loses: it carries the full
1 km noise with none of the convolution's averaging.

### The two fields against each other

`SST_In_center` is the noisier *M* by 0.028 °C in σ_MODIS under the full cascade, and
much more without stage 2 — the opposite of what its quality mask would suggest. **The
separation does not explain it**: `SST_In` lands *closer* to the buoy (81.2 % against
68.0 % within 1 km) and is still noisier, so the difference is in the field or the mask,
not the geometry. Field and mask remain confounded; separating them needs `SST_In`
unmasked or `regridded_sst` masked, and neither is in the parquet.

**`regridded_sst_center` is the right primary for the manuscript** — it is the field the
convolved value is built from, so the two differ only in scale rather than provenance.

### The assumption this strains

With *M* at 1 km and *A* at ~50 km the two no longer estimate the same quantity;
sub-footprint variability is signal in *M* and absent from *A*, and triple collocation
books it as random error. That is what the +0.062 (or +0.082) in V_AM is. These σ are
not directly comparable to the manuscript's.

### Remaining

- Redo on all ten years with the manuscript's clip convention.
- Stratify **`regridded_sst_center` only** (D58) — above all σ_MODIS against the 3×3
  invalid-cell count, since the cloud-edge index is the paper's central result and 1 km
  is the scale at which it should be sharpest. Then day/night, latitude, season.
- The quality-mask confound is recorded, not to be resolved (D58) — it would need
  `SST_In` unmasked or `regridded_sst` masked, and neither is in the parquet.
- Bootstrap intervals; none of these numbers has one.
- Regenerate `DOCS/three_way_comparisons.md`, which carries all six configurations in one
  table and is currently 2002-only.

### Configuration 3 — the scale sequence, now over four years (2026-09-13)

`l2eqa_modis_sst`, the 10 km L2eqa cell average **without** the footprint convolution,
was not part of the original plan and turns out to matter. Redone over 2002, 2003, 2006
and 2009 on one shared row set of **N = 932,750**, with bootstrap intervals and under
three clip conventions.

**Solid:** 1 km is worse than 50 km against the buoy — positive in all four years under
all three clip conventions, +0.008 to +0.031 °C. **Going to 1 km makes the buoy
comparison worse.**

**Established for the full years, with one exception:** 10 km beats 50 km by −0.005 to
−0.013 °C in 2003, 2006 and 2009 under every convention. **2002 goes the other way**
(+0.0020 intersected, +0.0030 reference, −0.0049 own-clip) — it is the half year and much
the smallest sample, and it is the only year whose sign flips with the clip convention.

**Not established: where the optimum is.** Three scales only, so all that follows is that
the minimum lies between 1 and 50 km and that 10 km beats both ends. **The test that
would locate it uses data already in the parquet** — `l2eqa_modis_3x3` gives a ~30 km
average and `regridded_sst_9x9` a ~9 km one, which with the existing three make five
scales from 1 to 50 km. Not run.

**A minimum is the expected shape**, not a surprise: Var(M_L − B) = R(L) + N(L) + σ_B²
with representativeness R rising in L and noise N falling, so an interior minimum is
generic. Magnitudes are consistent — 1 km → 10 km removes 0.0101 °C², implying ~0.10 °C
of uncorrelated single-pixel MODIS noise; 10 km → 50 km adds 0.0035 °C², i.e. ~0.06 °C
net of SST structure.

**Two caveats.** The 10 km and 50 km values are centred on the matched L2eqa cell while
the 1 km value is centred on the buoy (median 0.60 km), so the sequence mixes scale with
centring — the centring favours 1 km, which loses anyway, so the scale effect is if
anything understated, but the buoy-to-cell distance was not read. And the quadrature
identity that held to 3 % on 2002 alone **fails at 35 % over four years** (σ_MODIS rises
0.2668 → 0.3087, i.e. 0.155 °C in quadrature, against 0.2100 measured directly by
configuration 6) — the scale term is not cleanly additive in variance. Do not lean on it.

This bears on how §7.1's representativeness argument is framed.

### The bootstrap intervals understate the uncertainty, and the years prove it

Added 2026-09-13 at Peter's request: B = 1000 row-wise resamples, percentile [2.5, 97.5],
shared resample indices across configurations so differences are testable. At N ≈ 10⁶ the
intervals come out **±0.0007 °C** on σ_AMSR-E. Meanwhile the **year-to-year spread** of
the same quantity is 0.3505–0.3630, and σ_MODIS 0.2612–0.2808 — **0.012 to 0.020 °C, an
order of magnitude wider.** That is direct evidence for the pseudo-replication concern in
Task #2 and D12, and until a block bootstrap exists the between-year spread is the more
honest error bar.

---

## Task #35 — Locate the MODIS scale optimum against the buoy

Status: todo — the three-scale result is in `DOCS/three_way_comparisons.md`, now over
**all ten years, N = 2,787,641**; the test that would locate the minimum has not been run.
Eight of ten years give 10 km < 50 km under the identical-N conventions and **all ten**
under the own-clip convention. 2002 and 2005 are the exceptions, and 2005's is a zero
(+0.0001 [−0.0006, +0.0008]) rather than a reversal. Pooled it has been stable as years
were added: −0.0051 at four, −0.0061 at seven, −0.0058 at ten.

sd(MODIS − buoy) is lower at ~10 km than at either ~50 km or 1 km in 2003, 2006 and 2009
under every clip convention. With only three scales that locates the optimum no better
than "between 1 and 50 km". **Two more scales are available from columns already in the
parquet and need no new processing:**

- `l2eqa_modis_3x3` — mean of the 3×3 of 10 km L2eqa cells, ≈ 30 km.
- `regridded_sst_9x9` — mean of the 9×9 of 1 km pixels, ≈ 9 km, and centred on the
  buoy rather than on the L2eqa cell, which also tests the centring confound below.

Five scales from 1 to 50 km would give the shape of the curve rather than three points
on it, and would separate R(L) from N(L) by fitting rather than by assertion.

### While doing it, settle two things the three-point version could not

- **The centring confound.** The 10 km and 50 km values are centred on the matched L2eqa
  cell; the 1 km value is centred on the buoy. `distance_km` — buoy to L2eqa cell — was
  never read, so the size of this is unknown. The 9×9 mean is buoy-centred at ~9 km and
  so isolates it against the 10 km cell.
- **2002.** It is the one year that reverses the 10 km result and the one whose sign
  flips with clip convention. Whether that is the half year, the small sample, or early
  AMSR-E is unexplained.

Then extend to the remaining six years once the rebuild finishes, and stratify — the
cloud-edge cut above all.

---

## Task #36 — Does an AMSR-E problem leak into σ_MODIS and σ_buoy?

Status: done (2026-09-14; rerun on all ten years 2026-09-15, 2,883,194 matchups — every
conclusion held). Write-up in
`ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md`; code in
`ISSUE_ANALYSES/Matlab/amsre_clean_regime_test.m`. Feeds Tasks #14 and #15.

Peter's proposal (2026-09-13): take the headline σ from the cleanest AMSR-E regime — low
latitude, night — because there "whatever is wrong with AMSR-E doesn't flow into the
other comparisons".

### The premise does not hold, and only one channel could carry it

An extra **uncorrelated** AMSR-E error of variance v raises V_AM and V_AB by v, leaves
V_MB alone, and lands entirely on σ_A — σ_M and σ_B do not move. The only route is
c = Cov(a, m), which gives σ̂_A² = σ_A² − c, σ̂_M² = σ_M² − c, σ̂_B² = σ_B² **+ c**.

### Δc between night and day is ≲0.002 °C² once wind is matched

Because σ̂_M² + σ̂_B² = V_MB exactly, the sum says nothing about c but the split does:
σ̂_M² − σ̂_B² = (σ_M² − σ_B²) − 2c. Differencing two sub-populations gives Δc without any
assumption about sensitivities.

**The stage-4 wind confound had to be removed first** — the cascade drops daytime
matchups with wind < 6 m/s and keeps every nighttime one, so a bare day/night contrast is
also high-wind against all-wind (night median wind 6.20 m/s, day 8.00, only 0.14 % of
surviving day rows below 6). Unmatched, Δc looks like a firm −0.007 °C² in three latitude
bands. **Wind-matched it collapses to +0.0003 to −0.0017**, and in the band where the
invariance assumption is best supported (0–15°, V_MB differing 2 % night to day) it is
**+0.00025 [−0.0005, +0.0010]** — indistinguishable from zero. That is the Task #26 trap
again, and it is worth remembering that it bites any day/night contrast in this dataset.

### The direct estimator is confirmed unusable — Task #15's prediction, now measured

`NOTES_estimating_correlation.md` §3 predicts eq. (2), ĉ = Cov(A,M) − Cov(A,B), is
defeated by sensitivity mismatch amplified by σ_T². It is. Its own free check —
Cov(A,B) and Cov(M,B) must agree — fails by **+0.2402 °C²** over the whole set against a
physical ceiling on c of σ̂_B² = 0.0588, i.e. **four times the entire range c may
occupy**, and the two ways of forming ĉ disagree in sign (−0.209 against +0.032). The
cleanest regime does not rescue it (+0.116 against a ceiling of 0.022). Var(B) = 44.97 °C²
is the σ_T² doing the amplifying.

**Whether c is large and constant is still open.** The differential estimator is blind to
it by construction; the direct one is defeated. The four-way collocation remains the route.

### The latitude pattern is physics, and it runs the wrong way for leakage

Wind-matched, σ_AMSR-E rises 0.290 → 0.497 from tropical night to high-latitude day while
σ_MODIS **falls** 0.294 → 0.207, corr = **−0.93**. Leakage through c would move both the
*same* way. Three independent mechanisms instead: AMSR-E loses SST sensitivity in cold
water and gains wind and cloud liquid error poleward; MODIS's infrared atmospheric
correction is hardest in the warm humid tropics and easiest in cold dry air; and σ_buoy,
which spans 0.147 to 0.316 and correlates +0.87 with sd(MODIS − buoy), is dominated by
representativeness rather than buoy instrument error.

### The consequence that has to be faced — it inverts the paper's ordering

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;"><col style="width: 16%;"><col style="width: 17%;">
<col style="width: 17%;"><col style="width: 16%;">
</colgroup>
<thead>
<tr><th align="left">population</th><th align="right">N</th><th align="right">σ_AMSR-E</th>
<th align="right">σ_MODIS</th><th align="right">σ_buoy</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>all matchups</td><td align="right">1,918,702</td><td align="right">0.3689</td><td align="right">0.2727</td><td align="right">0.2426</td></tr>
<tr style="background:transparent;"><td><strong>&lt; 15°, night</strong></td><td align="right">343,983</td><td align="right"><strong>0.2814</strong></td><td align="right"><strong>0.3188</strong></td><td align="right"><strong>0.1490</strong></td></tr>
</tbody>
</table>

Over all matchups σ_AMSR-E (0.369) **>** σ_MODIS (0.273). In the cleanest AMSR-E regime
σ_AMSR-E (0.281) **<** σ_MODIS (0.319). **The satellite ordering flips** — and that
ordering, with its inversion relative to L3, is the manuscript's central result. Low
latitude at night is the best regime for AMSR-E *and the worst for MODIS*; it is an
AMSR-E-favourable corner of a real latitude dependence, not a cleaner view of the same
quantities.

### Not done

- Δc in the **latitude** direction — the invariance assumption fails there, V_MB varying
  48 % across bands.
- Any bound on **constant** c beyond Task #14's σ̂_B² ≥ 0 ceiling.
- Stratifying on the cloud-edge index, where MODIS's own error structure lives.
- Matching on anything but wind; SST, water vapour and latitude still differ freely
  between the day and night samples within a band.

---

## Task #37 — What moving the headline σ to the cleanest AMSR-E regime would cost

Status: done (2026-09-15; S2 gap closed 2026-09-16) — laid out in
`DOCS/headline_sigma_options.md`. **Peter's decision, not taken.**

He asked to see the cost concretely. All ten years, configuration 2, manuscript cascade
and clip:

- **A, whole record:** σ_AMSR-E 0.3686, σ_MODIS 0.2697, σ_buoy 0.2423, N = 2,883,194.
- **B, < 15° night:** σ_AMSR-E 0.2838, σ_MODIS 0.3149, σ_buoy 0.1475, N = 505,798 (17.5 %).

### B's one real gain

Because c ≤ σ̂_buoy², B's much smaller σ̂_buoy tightens the whole §7 correlated-error
paragraph: c ≤ 0.0218 against 0.0587 °C², σ_AMSR-E ∈ [0.284, 0.320] against
[0.369, 0.441], σ_MODIS ∈ [0.315, 0.348] against [0.270, 0.363], and **r_AM ≤ 0.196
against 0.367**. The satellite σ go from being known to ~0.08 °C to ~0.03 °C. That is a
genuine improvement in what the data can be made to say, and it is the strongest argument
for B.

### B's cost — three of the four scientific contributions

- **S1 reverses.** Under B, σ_MODIS > σ_AMSR-E — Gentemann's L3 ordering. The inversion
  the paper opens with disappears, and B's numbers (0.284 / 0.315) sit close to
  Gentemann's own (0.28 / 0.38), inviting the reading that the L2/L3 difference was never
  about processing level.
- **S3 and S4 lose their domain.** R5/R6 are high-latitude and daytime; S4 is *about* the
  latitude dependence. Neither exists inside B.
- **S2 survives under B** — measured 2026-09-16, see below — and is in fact a cleaner
  demonstration there, but its floor and ceiling both move and its numerical tie to
  Gentemann's L3 value is lost.
- The 24-stratum table loses **fifteen of twenty-four strata**.
- §7's buoy paragraph reverses direction: σ_buoy 0.1475 is *below* Gentemann's 0.20, so
  the representativeness explanation for that gap has to be re-argued.

### A point worth adding to the paper either way

**The satellite ordering is exactly immune to c.** Since c enters both satellite
variances identically, σ_A² − σ_M² = σ̂_A² − σ̂_M² whatever c is: +0.0631 °C² under A,
−0.0186 under B. S1's ordering claim is therefore robust to the correlated-error
assumption in a way §7 does not currently say — and equally, B's reversal cannot be
argued away.

### The third option offered

Keep A as the headline and report B's tightened bracket as a **stratified** result in
§7's correlated-error paragraph — "in the most homogeneous regime the data bound
r_AM ≤ 0.20" — which keeps S1–S4 intact and turns the latitude dependence of the bracket
into a finding rather than a choice of sample.

### S2 was the open question, and it has now been measured — it survives

Run 2026-09-16 with `cloud_edge_by_regime.m`, on `matchups_cloudbin.parquet` (the cascade
without stage 2, carrying `n3x3_nan` 0–8 for the whole record). **The cloud-edge index is
not only intact inside the tropics-night regime, it is stronger there.**

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 28%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;"></colgroup>
<thead>
<tr><th align="left">regime</th><th align="right">σ_MODIS<br>floor (0 NaN)</th>
<th align="right">σ_MODIS<br>ceiling (8 NaN)</th><th align="right">rise</th><th align="right">monotonic</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>all matchups</td><td align="right">0.2701</td><td align="right">0.3730</td><td align="right">+0.1029</td><td align="right">8/8</td></tr>
<tr style="background:transparent;"><td><strong>tropics night</strong></td><td align="right"><strong>0.3054</strong></td><td align="right"><strong>0.4690</strong></td><td align="right"><strong>+0.1636</strong></td><td align="right">8/8</td></tr>
<tr style="background:transparent;"><td>everything else</td><td align="right">0.2616</td><td align="right">0.3595</td><td align="right">+0.0979</td><td align="right">8/8</td></tr>
</tbody>
</table>

**And it is a cleaner demonstration of S2's own claim there.** The index is supposed to be
MODIS-specific. Across the tropics-night bins σ_AMSR-E moves only +0.0086 (0.2833 →
0.2918) and σ_buoy +0.0102, while σ_MODIS rises +0.1636. In "everything else" the other
two move four times as much (+0.0396 and +0.0329). **In the tropics at night the index
isolates MODIS almost perfectly.**

The all-matchups row also reproduces the publication exactly: 0-NaN gives σ_AMSR-E 0.3737,
σ_MODIS 0.2701, σ_buoy 0.2429 on N = 2,892,670 — the headline and its matchup count.

**But the numerical coincidence that S2 trades on is lost.** §2 contribution 2 says the
ceiling "coincides numerically with the global L3 σ_MODIS of Gentemann (≈0.38)". In
tropics-night the ceiling is **0.469**, not 0.38, and the floor moves 0.270 → 0.305. So
under option B the index survives as a *result* but stops being an explanation for the
ordering inversion — which under B there is no longer an inversion to explain.

**Net effect on the option-B tally: S2 survives, S1, S3 and S4 do not.** One of four
rather than none of four, and the one that survives does so in better shape.

Note this test uses the **old, nearest-neighbour** AMSR-E, since `matchups_cloudbin`
is built on the old parquet. That is harmless for a statement about σ_MODIS, which the
nearest-to-natural change moves by under 0.001; it moves σ_AMSR-E by 0.003.

### Still unmeasured

Where the 15°/night boundary should fall — taken from the existing stratification, not
optimised; the seasonal structure that would be all that remained of the 24-stratum
table; and a cloudbin table built on the natural-neighbour parquet, which no current
question needs.

## Task #38 — Move the manuscript onto the natural-neighbour AMSR-E field

Status: doing (started 2026-10-08) — **2026-10-09: the `.tex` update is applied** across the
abstract, §2, §5, §6, §7, §8 and §9, and the twelve regenerated figures are installed in
`LATEX/figures/`; old → new list in `ISSUE_ANALYSES/lonfix_regeneration/tex_change_list.md`.
Open: Peter's read; Figure 8's pooled-vs-per-bin clip (D70). Earlier: D63: regenerate in MATLAB from
`PCC-matchups_natural_lonfix/`; the Python pipeline is not re-run. Step 1, the inventory of
every number, table and figure against the MATLAB scripts, is done (2026-10-08) and is in
`ISSUE_ANALYSES/lonfix_regeneration/README.md`: all 4 tables have scripts; of 12 rendered
figures 6 have scripts, 2 are partial, 3 have none and 1 (the synthetic correlated-error
figure) needs no rerun; 6 text numbers have no script. Every data script reads
`matchups_v2` and `l2eqa_amsre_sst`, which the `_lonfix` files do not carry.
Local copy (P16, 2026-10-07): `~/Data/three-way/PCC-matchups_natural_lonfix/` on
`cornillon-laptop` (outside Dropbox), copied from the share; scripts read it from there.

Replace every number and figure that depends on the AMSR-E value with its
natural-neighbour equivalent, and make the text say which field is used — D56 requires the
manuscript to name it. Follows from Task #32, which validated the rebuild.

What exists for the natural field now: only the pooled iterative-3σ triplet
(0.3697 / 0.2699 / 0.2428 °C) and its N (2,900,766), from
`pooled_natural_vs_nearest_sigma.m`. Everything else — Tables 2–4, the cascade counts, the
day/night split, the bootstrap intervals, the dT3x3 and cloud-edge stratifications, and
figures 1–8 — has to be regenerated first.

## Task #39 — sd(MODIS−buoy) against the 3×3 clear fraction and the central-cell std

Status: doing (started 2026-09-27)

Peter, 2026-09-27: find the maximum number of 1 km L2 pixels that can contribute to an
L2eqa cell, as a function of the cell's across-track (MODIS scan) position; from it, the
fraction of good 1 km pixels in each matchup's 3×3 L2eqa block; and draw sd(MODIS−buoy)
as an image over that fraction against the std of the 1 km values in the central cell.

The first step toward using `l2eqa_modis_std_3x3` and `l2eqa_modis_num_3x3` in the
screen (session `3c925aba`, P3–P4). Works on the natural-neighbour parquets in
`PCC-matchups_natural/`, which are the only ones carrying those fields. Issue folder
`ISSUE_ANALYSES/modis_subcell_screening/`.

## Task #40 — Rewrite `DOCS/three_way_algebra.md` with scale-explicit notation

Status: doing (started 2026-10-01) — rewrite delivered, awaiting Peter's review

Peter, 2026-10-01: the single *T* in A = T + a, M = T + m, B = T + b hides that each
source samples a different true SST — the AMSR-E footprint, not the buoy's point. Rewrite
every equation as `T̃_x = T_x + ε_x` (measured = true at x's own scale + error), with
x = A, `M_A` (MODIS convolved to the AMSR-E footprint), `M_10` (10 km L2eqa), `M_1`
(~1 km pixel) and B; `c_{…}` for covariances; a symbol for differences such as
`T_A − T_B`; and `T_A = T_{M_A}` in principle. Session `48e37de8`, P1.

## Task #41 — Is pooled small-scale-minus-large-scale SST symmetric?

Status: doing (started 2026-10-01) — first pass run; next step awaiting Peter

Peter, 2026-10-01: histogram the central 1 km MODIS value minus AMSR-E over all >2M
matchups as a first-order test of whether sub-footprint SST structure is skewed.
`ISSUE_ANALYSES/subfootprint_skewness/`, `subfootprint_skewness.m`. Session `48e37de8`, P5.

## Task #42 — Scope the 1 km MODIS error paper (D61)

Status: todo

Peter, 2026-10-01 (session `48e37de8`, P13): record the split of the 1 km work into a
second manuscript and decide where it lives. To do: settle the home (new repository vs
`MODIS_L2_Manuscript`); settle whether it reports R2019, R2019M or both masks; list what
must be closed before drafting (Task #38's natural-neighbour field, region/season control
of the cloud bins, grouped resampling for error bars, the daytime clear-block warm tail).

Settled 2026-10-01 (P14, D62): own repository, created when this paper is ready to
submit; analyses stay in `ISSUE_ANALYSES/` until then; `MODIS_L2_Manuscript` gets a small
R2019-vs-R2019M evaluation subset. Still open: which analyses form that subset, and how
to define an R2019 9×9 neighbourhood comparable to the regridded one given the bow-tie.

## Task #43 — Toy three-way simulation with three co-located sensors

Status: done (2026-10-07)

Peter, 2026-10-07 (session `8c9efa46`, P6): simulate the three-way inversion from
scratch to build intuition for `DOCS/three_way_algebra.md` §1.3 and the bounds on
`Var(δ_{B,A})` and `Cov(ε_A, ε_{M_A})`. Step 1: three sensors on one buoy (all mismatches
zero), independent Gaussian errors σ = 1.0 / 0.5 / 0.75 °C, T uniform on 0–30 °C,
N = 10⁶. Done in `ISSUE_ANALYSES/Matlab/three_way_toy_simulation.m`; recovers the σ to
within 0.001 °C. Next steps are Peter's to set (likely mismatch and error covariance).

Closed 2026-10-07 (P8): Peter declined the correlation and σ_A-only follow-ons; the
point the simulation was for is now written into `DOCS/three_way_algebra.md` §1.3.

## Task #44 — Put the σ̂ equations with mismatch and covariance terms into the manuscript

Status: doing

Peter, 2026-10-07 (session `8c9efa46`, P9): add the estimates of the three σ under
assumptions 1 and 2 of `DOCS/three_way_algebra.md` but not 5 — keeping
`Cov(ε_A, ε_{M_A})` and `Var(δ_{B,A})` — so the paper can start from the standard
three-way result and then treat the modifications from scale mismatch and correlation.
Open: methods or appendix. Claude's proposal (P9): equations in §6.3, which already
carries `c_{AM}` in `eq:pair_var` but has no mismatch term in `eq:tc_model`; term-by-term
derivation optional in an appendix; `eq:tc_bias` in §7.1 then cites §6.3.

P10 (2026-10-07): Peter chose the body, no appendix derivation, and LaTeX subscripts.
Drafted in `LATEX/sections/06_methodology.tex` §6.3: `δ_j` in `eq:tc_model`; two
assumptions stated; `eq:pair_var` with `c_AM` and `σ_δ²`; hats on `eq:tc_solution`;
`eq:tc_bias` moved from §7.1 with `σ_δ²` on the buoy line; old text commented out in
both files. Builds clean, no undefined references. Not edited, awaiting Peter: three
sentences that still assume `σ_δ²` = 0 — §7.1 "itself a measure of $c$" and "gives
$c = 0.037$", §7.1 "$\mathrm{Var}(A-B) = \sigma_{AMSR-E}^2 + \sigma_{buoy}^2$", and §8
"$c$ and $\sigma_B^2$ enter the solution only through their sum".

P11 (2026-10-07): Peter approved both. Edited §7.1 "A companion upper bound": the buoy
variance "bounds $c$ from above"; the 0.15 °C case now gives `c ≤ 0.037` and upper
limits on `σ_AMSR-E`, `σ_MODIS`, `r_AM`, equal only if `σ_δ²` = 0; the representativeness
sentence says `σ_δ²` lowers the limits further; `Var(A−B)` gains `+σ_δ²`. §7.1
"Representativeness contribution" now names `σ_δ²` in `eq:tc_bias`. §8 "What the
stratified values do and do not measure": `c`, `σ_B²` and `σ_δ²` enter only through
their sum. Builds clean. Goes `done` when Peter moves on.

## Task #45 — Shorten the manuscript

Status: doing (started 2026-10-09) — candidates marked, waiting on Peter's calls.

Peter, 2026-10-09 (P4): the paper is long — the manuscripts he has reviewed recently run
300–500 numbered lines, ours about 925 (body text only, counted from the line-numbered
PDF; captions, tables and display equations are not numbered). Mark superfluous text in
orange. Done by a `\superfluous{}` macro and a `superfluousblock` environment defined in
`LATEX/main.tex`, so all of it can be dropped or un-coloured in one place. Marked: 16
passages, about 1,650 of roughly 15,100 source words (≈ 11 %), the largest being §6.8
(the ΔT₃ₓ₃ stratification, which no result uses). That alone cannot reach 500 lines; the
structural cuts that could are listed in the session log for P4 and are Peter's to choose.
The §7.1 split (P4) is part of the same pass: §7.2 "Interpreting the headline values:
bounds and representativeness", `sec:results_bounds`.
2026-10-13 (session `1518_cornillon-laptop`, P15): §2 removed from the build
(`\input` commented out, file kept). S1–S4 summarised as a new paragraph in §9; M1–M6
folded into one sentence closing §1; the `con:` references in §7's opening removed; the
swath-side note moved to the `tab:strata` caption. 35 → 34 pages.

## Task #46 — Name the three MODIS representations consistently

Status: doing (started 2026-10-12) — pass applied 2026-10-12; Peter checking it in his read-through.

Peter, 2026-10-12 (session `1518_cornillon-laptop`, P7–P8): the text says "MODIS" for three
different fields, and a reader cannot tell which. Name them **1 km MODIS** (native MR2019
L2), **L2eqa MODIS** (10 km cell averages) and **convolved MODIS** (L2eqa convolved to the
AMSR-E footprint); define them once in §5.2 with unqualified `σ_MODIS` meaning convolved
MODIS; tag every non-convolved use; spell out in the abstract and §2, before the
definition. Return the list of changed sentences for Peter's read-through.
Applied 2026-10-12 (P8): definition paragraph at the end of §5.2; 32 sentence edits in
the abstract, §2, §4, §6, §7, §8, §9 and Appendix (region × season). Two corrections of
fact rode along: the L2eqa grid was called "MODIS-resolution" (abstract, §2 M1, §9) when
it is 10 km; and §6.2 said the 3×3 screen requires valid *convolved* MODIS cells, when
the `l2eqa_modis_3x3` column is `L2eqa_MODIS_SST`, unconvolved (`MODIS_L2`
`ISSUE_ANALYSES/matchup_index_convention/README.md`, §3).

## Task #47 — Attribute the manuscript's ideas to Peter and Claude

Status: doing (2026-11-22, LOG P1119: Peter's review of `RANKED.md` complete, 24 contributions marked i1–i23 and p1 in manuscript order, K13, K45, K78 rejected; left: the appendix's "How the shares were estimated" paragraph, and the procedure in `claude-config`. Restarted from scratch 2026-11-12, LOG P934–P935, D94 — stage-1 prompt in `DOCS/genai_attribution_prompt.md`; run-2 upload set built in `DOCS/attribution_comparison/run2/`; Peter runs ChatGPT stage 1; Claude's stage-1 list done, 80 ideas in `run2/claude_stage1.csv`; ChatGPT's stage-1 list done 2026-11-13, 91 ideas in `run2/chatgpt_stage1.csv`, read in the per-entry form and with a narrowed MERGE (no splits or evidence, LOG P961–P1009); common list done 2026-11-13, 85 ideas K01–K85 in `run2/common/common_list.csv`, built by a fresh agent (LOG P1014); run procedure for next time in `DOCS/genai_attribution_procedure.md`; stage 2 by a second read with the fixed list (LOG P1018); Claude's stage 2 done 2026-11-13, `run2/claude_stage2.csv` (38 i, 40 p, 6 E, 1 none); ChatGPT's stage 2 done 2026-11-14, `run2/chatgpt_stage2.csv` (37 i, 46 p, 2 E), with the definitions and ledger carried in each message once LibreChat dropped older messages (LOG P1035–P1075); comparison built 2026-11-14, `run2/COMPARISON.md` (classes agree 66 of 85, kappa 0.59; 19 class disagreements and 8 split gaps listed, LOG P1078); 2026-11-16 (LOG P1079): wording removed and the rest ranked by significance in `run2/RANKED.md`, with proposed calls on the 20 disputed ideas of significance 3 or more (`run2/adjudication/`); `run2/IDEAS.md` describes every idea K01–K85 (LOG P1080); 2026-11-16 (LOG P1081–P1082): significance-2 ideas dropped except K05 and K55, the rest kept or dropped by kind of contribution and re-scored by what it changed (`run2/rerank.csv`; 24 kept); K05 also gets a footnote in the main text (Peter, P1082), written with the marker rewrite; nine borderline drops sorted by Peter's would-have-seen-it test (LOG P1083: K02, K11, K27 restored; then the other 20 kind-c drops, LOG P1084: K13, K38, K42, K56 restored; then flags of minor importance dropped, LOG P1085: K02, K27, K38, K56; 27 kept); next: Peter decides whether originated ideas scored 3 are attributed, then reviews `RANKED.md`; after stage 2, a project-independent version of the procedure in `claude-config` (Peter, LOG P1015)). Was: blocked (on the end of the revisions — Peter, 2026-10-28: redo the attribution exercise then; the appendix's i-entries were renumbered i1–i12 by hand meanwhile, while `ai_appendix.py` and the two DOCS files keep the old i1–i14). Was: doing (started 2026-10-12) — table drafted in `DOCS/genai_contribution_attribution.md` (42 ideas: 17 h pre-log, 25 h-c, 0 c); generic prompt for the ChatGPT comparison in `DOCS/genai_attribution_prompt.md`. Idea and work splits both given (D71); work columns added 2026-10-12. Next: Peter runs the prompt in ChatGPT.

Added 2026-11-09 (LOG P813): the new appendix `sec:app_area_terms` (area-mismatch terms, the spread figure) needs an `\aic` entry in this exercise — Peter: "we will go through all of that when I have finally finished the paper".

Peter, 2026-10-12 (session `1518_cornillon-laptop`, P9–P10): list the manuscript's new
ideas and significant contributions; from `LOG.md` and `SESSIONS/`, mark each h, h-c or c
with an approximate human/Claude split. It will feed in-text acknowledgements and an
appendix explaining the method, with the repo made public so readers can check the logs —
offered as a model for journals' GenAI-disclosure requests. Contributions before the logs
began (2026-07-21) are accepted as unrecoverable. A generic version of the prompt follows,
to be run through ChatGPT for comparison.


## Task #48 — Rerun every manuscript number and figure on the proximity-masked AMSR-E matchups

Status: done (2026-10-19) — Peter's call (P3): the mask is adopted as the headline; the
work moves to Task #49. Opened 2026-10-19; analysis done 2026-10-19 (session `1357_cornillon-laptop`, P2): tables
in `ISSUE_ANALYSES/proximity_mask_rerun/difference_tables.md`, the thirteen `*_masked.pdf` in
its `figures/`. σ_AMSR-E 0.370 → 0.321 °C (z −112 to −311), σ_buoy 0.243 → 0.232, σ_MODIS
0.270 → 0.269; D74.

Peter, 2026-10-19 (session `1357_cornillon-laptop`, P1), carrying context from `MODIS_L2`
Tasks #15–#16 (D25, D26, D28): `MODIS_L2` now has an AMSR-E proximity mask (a L2eqa cell is
kept only if every AMSR-E sample in its natural-neighbour regrid has
`proximity_confidence` = 4) and a matchup generation built with it,
`/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/matchups_2002…2011.parquet` —
same 77,980,509 rows as `_lonfix`, AMSR-E SST and wind NaN where masked (29.7 % of L2eqa
AMSR-E SST values). Question: does the mask lower σ_AMSR-E significantly?

Work: inventory every number and figure in `LATEX/main.tex` and `LATEX/sections/*.tex`
with where it appears and what produced it; compute each three ways — (a) nearest
neighbour `matchups_v2`, (b) `PCC-matchups_natural_lonfix/`, (c)
`PCC-matchups_natural_pcmask/` — with the manuscript's method unchanged and N at every
cascade step; redo every figure on (c) as `*_masked.pdf` without overwriting; difference
tables (a, b, c, c − a, c − b, with N; sigmas first; bootstrap significance of the b → c
change in σ_AMSR-E) in a new `ISSUE_ANALYSES/` folder. Do not edit `LATEX/`; ask Peter how
to bring the results in.

Found on opening: the request's premise that Task #38 is still `todo` is out of date. #38's
`.tex` update was applied on 2026-10-09 (commit `9ec899a`), so the manuscript as printed
now **is** (b), not (a), and its figures come from the MATLAB scripts of D63
(`run_lonfix_all.m`), not from the external Python pipeline.

## Task #49 — Make the proximity-masked matchups the headline, with five regions (revises #48)

Status: blocked (on Peter: read-through of the applied text, attribution entries i2/i12, and whether §3.1 should describe the proximity mask) — `change_list.md`, Tables 2 and 4 and the 13 figures applied to `LATEX/` 2026-10-19 (session `1518_cornillon-laptop`, P35)
— opened 2026-10-19 (session `1357_cornillon-laptop`, P3); analysis done the same evening:
`ISSUE_ANALYSES/masked_five_region_headline/`.

Peter, 2026-10-19 (P3), answering #48: "RSS says that the masked values are suspect at best,
we should not be using them. It should go in as (i)" — the masked matchups replace the
headline, every number and figure changes. And: "define a new R5 region with the same
latitudinal range as the old R5 but that spans the entire swath width and regenerate stats
based on this region" — R5 and R6 merge into one full-swath southern daytime region (D76).
Also yes to #48's second ask: the manuscript lane fixes the stale §7.1 paragraph (σ_buoy MAD
0.169) and the across-track "0.003".

Work (analysis lane): a `'pcmask5'` generation — the masked matchups with the five-region
scheme; rerun the full chain; produce the manuscript-named figures and a change list (printed
value → new value, with the quote to search for) for the manuscript lane to apply, as Task #38
did. The text of `LATEX/` is the manuscript lane's.


## Task #50 — Natural- vs nearest-neighbour AMSR-E σ in bins of local SST gradient

Status: blocked (on Peter's read of the §5.2 reason sentence and whether the gradient result goes in) — opened 2026-10-21 (session `1556_cornillon-laptop`, P4)

Peter's concern: the manuscript's σ_AMSR-E is for natural-neighbour *regridded* L2 AMSR-E, not
L2 AMSR-E. Nearest-neighbour keeps native values but offsets them from the L2eqa cell of
convolved MODIS. Peter, P4: "repeat the 3-way analysis for nearest-neighbor regridding and,
separately, natural-neighbor regridding, matchups for a few bins of gradient magnitude".
Result in `ISSUE_ANALYSES/nearest_natural_gradient/`: Δσ_A ≈ +1 % flat over the lower four
gradient quintiles, +1.37 % in the steepest — averaging dominates, mismatch adds a little at
fronts. Peter's stated intent if adopted: one sentence plus a Table 3 column for whichever
field is not the focus.

Peter, P5: "Yes. Keep the natural-neighbor regridding as the headline." The uncertainties feed
the AI work on AMSR-E resolution, which uses L2eqa-regridded fields; §5.2 gets a sentence
saying so, where nearest is mentioned. Applied 2026-10-21: that sentence; the §5.2
nearest-vs-natural numbers updated to the masked headline (0.6–1.2 % / 0.9 % → 0.8–1.4 % /
1.1 %); a "Nearest" column in Table 3 (0.323 / 0.269 / 0.232, N 2,472,320).
P6 (2026-10-21): gradient clause added to §5.2; the reason sentence now names the swath geometry
(rectangular near nadir, increasingly rhombic towards the edges); "independent" dropped from §5
and §6 (D13). Still blocked on Peter's read of §5.2.

## Task #51 — Three-way σ without the cool-skin correction

Status: done (2026-10-23) — opened 2026-10-23 (session `1556_cornillon-laptop`, P45)

Peter, P45: "Run the 3-way analysis on the matchups after the filtering cascade but removing this
correction … Provide a table with the corrected and uncorrected sigmas." Result in
`ISSUE_ANALYSES/coolskin_effect/`: uncorrected σ_MODIS 0.2726 vs 0.2685 °C (+1.5 %), σ_AMSR-E and
σ_buoy unchanged to 0.0003 °C; the correction is chiefly a 0.2 °C mean shift. Not in the
manuscript.

## Task #52 — Report the cool-skin sensitivity in §5.2.3 (revises #51)

Status: done (2026-10-23) — opened 2026-10-23 (session `1556_cornillon-laptop`, P47)

Peter, P47: "add it but we need to say how it was calculated--the same way as the analysis
presented in Section x except without the correction." Three sentences at the end of §5.2.3
(Cool-skin correction): the method (three-way analysis of §5.3–5.4 on cascade stages 1–4, clip
on the uncorrected A − M), the mean shift (+0.20 °C; M − B mean −0.20 → 0.00 °C), and
σ_MODIS 0.269 → 0.273 °C with σ_AMSR-E, σ_buoy changed by < 0.001 °C — configuration (b) of
`ISSUE_ANALYSES/coolskin_effect/`.

## Task #53 — Replace the orbit-position stratification with latitude bands

Status: doing (applied to `LATEX/` 2026-10-26; awaiting Peter's read) — opened 2026-10-26 (session `1556_cornillon-laptop`, P71)

Peter, P69–P71: with the proximity mask applied, the five orbit-position regions reduce to
latitude band × day/night — defined geographically they reproduce Table 4 to ≤ 0.003 °C
(`ISSUE_ANALYSES/geo_vs_orbit_strata/`) — so drop the orbit-position approach and present
σ by latitude, with Fig. 9 (2° maps) kept. Steps: (1) Peter chooses the binning — 5°, 10°, or
finer near the Equator and broader poleward (the seasonal 5° profiles are noisy poleward of
50°, 1,000–8,000 matchups per band and season); (2) Claude drafts a section-by-section plan —
what goes (Fig. 4, Table 2, the "What the axes are" and "five strata" paragraphs, Table 4, the
region × season maps, Appendix A by region), what replaces it, the abstract sentence and the
§5.5 "20 region × season strata" clause, and the §8 `Var(A−M)` argument on Fig. 13, which
needs new strata — for Peter's approval before any manuscript edit; (3) apply. Day/night must
stay visible for AMSR-E (0.01–0.03 °C). Nothing in §5.6 or earlier is affected beyond the two
places named.

P72–P74 (2026-10-26): binning 5° within ±40°, 10° poleward (Peter: no grey band bars). Applied
(D77): §5.7 rewritten (bands, day/night, seasons; the orbit equivalence kept as an orange
sentence); §5.5 smallest stratum 1,269; §6.5 Figures `zonal_sigma` and `zonal_sigma_season`
with text, the `Var(A−M)` paragraph revised (σ(A−M) now rises with σ_AMSR-E, r = 0.83); §8
rewritten in band numbers, Fig. `sigma_scatter` out with a red [[FIG]] note; §9 and abstract
reworded; Appendix A regions defined in its own text, red [[FIG]] note. All removed material
is inside `\iffalse` or comments. 37 → 32 pages, clean build. Not touched: the AI-contribution
appendix entries p4, p5, p9, i12 (Task #47), which still describe the orbit figure and regions.

P75 (2026-10-26, Peter: "put in the figures and text you think appropriate"; Appendix A by
latitude): Fig. `sigma_scatter` redrawn on the 88 band × season strata
(`plot_zonal_sigma_scatter.m`) with a §8 paragraph (f_A 0.29–0.95, r = 0.81 with |latitude|);
Appendix A redrawn in five latitude bands, day and night pooled
(`appendix_region_sigma_profiles.m`, `'Strata','latitude'`); §6.5 across-track sentence and the
abstract now limit the nadir-to-edge rise of σ_MODIS to 40°S–40°N; r(σ(A−M), σ_AMSR-E) corrected
0.83 → 0.84. 33 pages, clean build. Remaining: the AI-appendix entries and the `CLAUDE.md` figure map.

## Task #54 — Address Peter's Overleaf comments of 2026-10-29

Status: done (2026-10-29) — opened 2026-10-29 (session `1556_cornillon-laptop`, P125)

Peter, P125: pull the Overleaf version, check his edits, and answer his red comments (eleven,
C1–C11) by reply or text change, with an md file of comment, text and response. Done in P125:
all but C7 — Figure 1 redrawn (`plot_residual_distribution.m`: clip mask, green removed
values, black Gaussian of the retained values); bootstrap of the headline σ and bounds
(`ISSUE_ANALYSES/bounds_sampling_error/`); two references added (Brown 1997, Murray 1998); the
§6.1/§6.2 text changes listed in `DOCS/overleaf_comments_2026-10-29.md`, which holds the
comment-by-comment record. C7 (remove the run-in headers throughout) waited on Peter.

P126: Peter said yes to C7, and every live `\paragraph` header was removed (kept as `%P126`
comments), with the header's content folded into the first sentence only where the paragraph
needed it. The Figure 1 Q–Q dots now sit in front of the red line. Peter also accepted the
softened §6.2 Gentemann claim; the matching third mechanism in §7's first paragraph was
brought into line with it.

## Task #55 — Remove unneeded semicolons throughout the manuscript

Status: done (2026-10-29) — opened 2026-10-29 (session `1556_cornillon-laptop`, P126)

Peter, P126: go through the manuscript and keep only the semicolons that are needed, listing
the changes from the abstract through §6.1 so he can check them. 88 replaced (60 in the first
half, listed in `DOCS/semicolons_2026-10-29.md`; 28 after it). Kept: semicolons separating
list items that contain commas, those inside parentheses, the keyword list, and those inside
`\superfluous{}` text. Not touched: the AI-use appendix (to be redone under Task #47) and the
MDPI back matter. A side fix in §4: `r_AM ≤ 0.27` (for a 0.15 °C buoy) became `r_AM ≤ 0.38`,
since the bound it cited was removed from §6.2 in P125.


## Task #56 — Add σ_MODIS against wind speed to the wind-matched figure

Status: done (2026-10-29) — opened 2026-10-29 (session `1556_cornillon-laptop`, P127)

Peter, P127: add `σ_MODIS` against AMSR-E wind speed to the wind-matched day/night figure
(`fig:wind_matched`), under the same constraints as `σ_AMSR-E`; it should be close to flat if
the rise of `σ_AMSR-E` is a microwave effect. Done: `plot_wind_matched_day_night.m` now draws
two panels on a shared y-axis, run with `'Generation','pcmask5'` (the AMSR-E values reproduce
the text exactly). `σ_MODIS` is not flat but falls with wind, 0.227 to 0.158 °C at night and
0.227 to 0.176 °C by day; one factual sentence and the caption were added to §6.3. How to
interpret the fall is left to Peter.

## Task #57 — Why does σ_MODIS fall with wind speed?

Status: done (2026-10-29) — opened 2026-10-29 (session `1556_cornillon-laptop`, P128)

Peter, P128, after Task #56 showed `σ_MODIS` falling with wind in Figure 6b: test whether the
fall comes from latitude (use 10° bands) or from homogeneity under wind mixing (1 km SST spread
against wind; `σ_MODIS` on a wind × homogeneity grid). Done with `modis_sigma_vs_wind.m`;
results in `ISSUE_ANALYSES/modis_sigma_vs_wind/README.md`. Neither explains it: the fall
persists within 10° bands and within 1 km-homogeneity quintiles, and the 1 km spread barely
changes with wind. Still open: the vertical skin–bulk effect and a wind-dependent `c_AM`,
which `sd(M−B)` against wind could separate (not run).

## Task #58 — σ against wind in 20° bands, night only, with the pair test (revises #57)

Status: done (2026-10-29) — opened 2026-10-29 (session `1556_cornillon-laptop`, P129)

Peter, P129: redo `sigma_vs_wind_by_band.pdf` in 20° bands, at night only, with the band named
at the end of each curve, and run the `sd(A−M)`, `sd(A−B)`, `sd(M−B)` against wind test in the
same bands. Done: `modis_sigma_vs_wind.m` gained a `'Branch'` option, the pair panels and
end-of-curve labels; run for night and for day + night. Results are in
`ISSUE_ANALYSES/modis_sigma_vs_wind/README.md`. `sd(M−B)` falls with wind only in the two
poleward bands. Between 40°S and 40°N the fall in `σ_MODIS` comes from `V_AB` outgrowing `V_AM`,
that is, from a growing `c_AM` or buoy-side variance, not from better MODIS–buoy agreement.

## Task #59 — Figure 6 as one panel over all latitudes; §6.3 wind paragraph with hypotheses (revises #56)

Status: done (2026-10-29) — opened 2026-10-29 (session `1556_cornillon-laptop`, P130)

Peter, P130: Figure 6 becomes one plot with `σ_MODIS` and `σ_AMSR-E`, day and night, over all
latitudes. The third paragraph of §6.3 reports the AMSR-E rise and the MODIS fall with wind
and hypothesizes emissivity (with a reference) for the first and mixing for the second.
Done: `plot_wind_matched_day_night.m` draws one panel and defaults to all latitudes, with
both branches still floored at 6 m/s. The §6.3 numbers were updated from that run: AMSR-E
0.307→0.484 °C at night; MODIS 0.266→0.176 °C at night and 0.276→0.172 °C by day; day–night
AMSR-E −0.006 to +0.008 °C; 2.0 m/s unfloored mean-wind gap; bins of 7,257–550,239. The
day–night agreement became its own paragraph. Meissner & Wentz (2012) was added, verified on
Crossref. Old text is kept as `%P130` comments. Over all latitudes, `sd(M−B)` is nearly flat
with wind (night 0.345→0.316, day 0.355→0.378), which Peter has been told.

## Task #60 — Every manuscript figure again with JAXA's AMSR-E SST instead of RSS's

Status: doing — JAXA figures drawn 2026-11-01 into `ISSUE_ANALYSES/jaxa_amsre/figures/`;
wind field RSS without RSS's mask (P638); 2026-11-01 Peter asked for JAXA's own wind (P642): `MODIS_L2` Task #18 extracting it, figures chained into `ISSUE_ANALYSES/jaxa_amsre/figures_jaxawind/` — opened 2026-10-31 (session `090f3062`, launched in `MODIS_L2`,
log `MODIS_L2/SESSIONS/2026-10-30_1632_EDT_satdat1.md`, P3)

Peter, P3: "When Step 3 is done, reproduce a JAXA version of all figures in the paper and
store them in a JAXA folder." Read as: the headline chain (D75, D76, D77) rerun as a new
`matchup_source` generation reading `PCC-matchups_natural_pcmask_jaxa/` (`MODIS_L2` Task
#17), with `l2eqa_jaxa_sst_natural` (JAXA SST, `proximity_confidence` 12 or 13 kept,
`MODIS_L2` D29) in place of `L2eqa_AMSR_E_SST`, method unchanged; figures under the
manuscript's file names in `ISSUE_ANALYSES/jaxa_amsre/figures/`. Nothing written to `LATEX/`.

## Task #61 — Fraction of invalid 1 km MODIS pixels as the measure of nearby cloud

Status: done (2026-11-04) — D84: 3×3 screen kept, footprint result one paragraph in §6.4 (P687).
3×3 version and cuts run 2026-11-04 (`ISSUE_ANALYSES/cloud_fraction_1km/`):
a cut changes σ_MODIS by ≤ 0.011 °C, and sd(M − B) does not rise with f1km below 0.8;
no local 1 km measure beats the NaN count (P685); footprint run done 2026-11-04 on 29,440
orbits: `fnanfp` beats the 3×3 count by ~0.007 °C in sd(M − B) at equal N, `ffp` does not;
waiting on Peter whether to adopt — opened 2026-11-04 (session `466d9cfa`, P14)

Peter, P13–P14: the 3×3 NaN count stands in for the cloud fraction near a matchup; a
better measure is the fraction of invalid 1 km pixels, ideally weighted by the AMSR-E
footprint. Test first on the 3×3 (the stored per-cell valid counts against the cells'
1 km block sizes), then the footprint-weighted version from `L2eqa_MODIS_num_SST` in the
orbit files if it takes no more than 3–4 days. The manuscript keeps the NaN count
meanwhile.

## Task #62 — Cohesion of the 1 km cloud pattern under the footprint

Status: done (2026-11-04) — dropped by Peter before the full run ("a rabbit hole", P692); code
and the 20-orbit test kept — opened
2026-11-04 (session `466d9cfa`, P20)

Peter, P20: test whether scattered cloud matters less than large masked areas by how the 1 km
measure performs as a function of the cohesion of the clouds — the share of pixels whose
neighbour to the right or below is of the same type, cloud or clear. Code is in
`footprint_cloud_fraction.m` (`'Cohesion', true`): `cohP` as Peter defined it, footprint-weighted,
and `kappa`, the same share rescaled so that 0 is a random arrangement at that cloud fraction.
Not yet run against the orbit files: next is the 20-orbit timing and count check, then a run
sized to fit the time Peter allows.


## Task #63 — Sampling uncertainty by orbit-clustered bootstrap

Status: blocked (on Peter: red-triangle rule; `fig:correlated_sim` bars) — text §5/§6.1 and the wind
figure done; map, Hovmöller and profiles regenerated but not installed — opened 2026-11-04 (session `466d9cfa`, P39)

Peter, P39 ("we should do it correctly"): every bootstrap in the paper resamples matchups one
at a time, as if independent; matchups in one orbit share weather and are not. In the 12–18 m/s
cells of `fig:sst_wind` the orbit-clustered SD was 2–2.5× the matchup SD
(`ISSUE_ANALYSES/amsre_sigma_sst_vs_wind/run_2026-11-04_zigzag.txt`). Redo with whole orbits
resampled: the headline SDs (§6.1, "0.0002–0.0003"), the §5.5 interval width, the red-triangle
rule on the 3° map and the Hovmöller plots, the §6.5 SST × wind statement, the latitude-band
bounds (`stratum_bootstrap_bounds.m`), and any other bootstrap number in the text. Helper:
`ISSUE_ANALYSES/Matlab/cluster_bootstrap_sigma.m`. Fig. 9 also moves to odd-degree SST edges
(−1, 1, 3, …) in the same prompt.

## Task #64 — Regenerate the paper on one matchup per satellite cell (D85)

Status: doing — opened 2026-11-04 (session `466d9cfa`, P45)

Peter, P45: one row per satellite cell; regenerate everything. Generation `pcmask1`. First:
Figs. 7–9 (map, Hovmöller, SST × wind) with the current binning (3°; 3° × 2 months; 2 °C × 2 m/s
on odd edges), no red triangles for now; `fig:correlated_sim` bars left as they are. Then every
number in the text, table and remaining figure. Impact survey (on the old filtered table, before
re-clipping): `ISSUE_ANALYSES/bootstrap_by_orbit/run_2026-11-04_dedupe_impact.txt`.

P716 (2026-11-04): map 5°, Hovmöller 5° × 3 months (Peter). Every data figure regenerated and
installed; every text and table number re-derived on `pcmask1` and revised in place (`%P716`
comments keep the old wording); PDF rebuilt. Runs and change list:
`ISSUE_ANALYSES/one_per_satellite_cell/README.md`. Stays `doing` until Peter has read the revised
text.

P720 (2026-11-05): cascade reordered, missing data before the 3×3 screen (D86); rebuilt tables
and σ identical to the P716 build; cascade table and §5.2 wording updated (`%P720`).

## Task #65 — Regenerate the paper on one matchup per buoy per orbit (D87)

Status: blocked (on Peter's reread and the P734 claim asks; Overleaf push from a machine with the token) — P734: the `pcmask1c` run (D88) done on `satdat1`, 2026-11-05: lookup, builds, every figure and number, the text regenerated (`%P734`). P730: buoy IDs from iQuam replace the track rule. Opened 2026-11-05 (session `466d9cfa`, P60); run on `cornillon-laptop` (satdat1 asked for a login, P727); every number, figure and the text regenerated on `pcmask1b`, 2026-11-05

Peter, P724–P725: add the one-per-buoy-per-orbit filter after one per satellite cell, then
reprocess everything; run on `satdat1`. Filter, generation `pcmask1b` and hooks are written and
the filter tested on `cornillon-laptop`; nothing else has been run. The step list (build, figures,
numbers, `fig:correlated_sim`, manuscript, checks, records, report) is in
`ISSUE_ANALYSES/one_per_buoy_per_orbit/README.md`. Task #64's text changes stay in place and are
revised on top (`%P716` comments keep the older wording).

## Task #66 — Withdraw the lower-bound reading of the satellite σ (D89)

Status: blocked (on Peter's reread of the revised passages)

Peter, P748–P749 (2026-11-06): the sign of `c_AM` is not established, so the recovered satellite σ
are not lower bounds and the recovered buoy σ is not an upper bound; the paper says the σ are
correct to the extent the assumptions hold, and keeps the upper bounds sd(A−B), sd(M−B), which hold
for either sign. Done in P749: `fig:correlated_sim` swept over r_AM from −1 to 1 (r_AM ≥ 0 points
unchanged); 29 tagged edits (`%P749`) in the highlights, abstract, §5.3–5.5, §6.2, §6.5, Discussion,
Conclusions and the region × season appendix; D89. Evidence: `ISSUE_ANALYSES/sign_of_cAM/`.

## Task #67 — State the sign-free lower bounds in the paper (D90)

Status: done (2026-11-07)

Peter, P757: put the lower bound back where D89 removed it, now from `r_AM` ≥ −1, with the
derivation after the upper-bound paragraph of §5.3. Done in P757: new paragraph and `eq:tc_lower`;
14 tagged edits (`%P757`) in the highlights, abstract, §5.3, §5.5, §6.2, Discussion and
Conclusions; σ(A−M) = 0.4164 °C from `ISSUE_ANALYSES/sign_of_cAM/run_2026-11-07_sd_AM.txt`.
Revises #66.

## Task #68 — Bootstrap and stratum values for the sign-free lower bounds (D90)

Status: done (2026-11-07)

Peter, P758 (ASK #3 of P757): give the lower bounds the same footing as the upper ones. Done:
`sign_free_bounds_numbers.m` (global orbit-bootstrap SD 0.00064/0.00065 °C; night-time lower
bounds 0.232/0.214/0.373 °C) and three new columns in `stratum_bootstrap_bounds.m` (median SD
0.0044/0.0048 °C, ≤ 0.023 °C for N ≥ 500). Paper: SD in §6.2, the latitude-band bootstrap
sentence, a "Lower bound" column in `tab:aatsr_comparison` (10 edits, `%P758`). Revises #67.

## Task #69 — Evaluate RSS's per-pixel SSES error against the three-way σ_AMSR-E

Status: doing

Peter, 2026-11-08 (session `63a191d1`, `satdat1`, `LOG.md` P788): with RSS's SSES on the matchups
(`MODIS_L2` Task #19), find what RSS says the fields are and compare them with the three-way result.
Done so far, in `ISSUE_ANALYSES/rss_sses_evaluation/`: the documentation summary
(`RSS_SSES_documentation.md`); `rss_sses_vs_three_way.m` (headline reproduced, natural and nearest
arms); the SSES histogram with the `σ_AMSR-E` estimate and the sign-free limits (the main figure,
Peter's choice), and the per-5°-cell scatter and density figures, kept as secondary (P789). Whether
any of it goes into this manuscript or a new one is open. JAXA's error fields come later.

## Task #70 — Review the manuscript, Introduction through Discussion and the appendices

Status: blocked (on B1, the Zenodo DOI, which is pending; every other review item
decided by 2026-11-12, `LOG.md` P886)

Peter, 2026-11-10 (session `21f6fdbb`, `cornillon-laptop`, `LOG.md` P870): read the whole
document for (1) grammar and unclear text, (2) overall structure, (3) figure, section, equation and
table references, (4) numbers and locations quoted from figures and tables, (5) whether claims are
supported. Proposals only; changes after Peter's calls. The AI-use appendix and its footnotes are
out of scope (to be redone later with ChatGPT), as are the Conclusions and the Abstract (#71).

## Task #71 — Rewrite §8 Conclusions and the Abstract

Status: doing (drafted 2026-11-11, `LOG.md` P880; awaiting Peter's read)

Peter, 2026-11-10 (`LOG.md` P870): once the review changes are in, rewrite the Conclusions and the
Abstract from the paper as it now stands; both predate major changes.

## Task #72 — Add a cascade-stage column to the published matchup tables

Status: done (2026-11-12)

Peter, 2026-11-12 (`LOG.md` P911): what makes the matchup dataset valuable is the filtering, but
the published tables are the full set and a user would have to rerun the cascade. Add a column
giving, for every row, how far through the cascade of Table 1 (`tab:filter_cascade`) it got.

Proposed codes, one per row of that table, in its order: 1 removed by the platform-type filter,
2 by the missing-data filter, 3 by the 3×3 all-valid screen, 4 by the diurnal-warming filter, 5 by
one matchup per satellite cell, 6 by one matchup per buoy per orbit, 7 by the iterative 3σ clip,
8 kept — the headline set. Check: the count of each code must reproduce Table 1, with 495,187
rows of code 8. The per-year files (generation `pcmask`, D88) hold July 2002 – October 2011, two
months either side of the analysis window, so those rows need a code of their own (0 proposed).
The column goes into the per-year files that go to Zenodo (B1), with the files as they were kept
beside them, as D88 did for `buoy_id`; §6.1 and the Data Availability Statement then name it.

Peter, 2026-11-12 (`LOG.md` P912): the codes as proposed, and rows outside September 2002 – August
2011 go through the same filters and get the code + 10 (11–18), not 0. The one-per selections
are made within each set; the out-of-period clip uses the headline clip's final limits.

Done 2026-11-12: codes reproduce Table 1 at every stage and code 8 is exactly the 495,187 rows of the
filtered table (`ISSUE_ANALYSES/cascade_stage_column/README.md`); `cascade_stage` written into all
ten per-year files (originals in `pre_cascade_stage/`) and copied to
`/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/` (sizes equal; the share's originals in
its `pre_cascade_stage/`). Named in §6.1 and the Data Availability Statement (`LOG.md` P914–P916).

## Task #73 — Write the README that goes with the matchup tables on Zenodo

Status: doing (drafted 2026-11-12, `LOG.md` P929; awaiting Peter's read)

Peter, 2026-11-12 (`LOG.md` P914): the Zenodo deposit (B1) needs a file describing its contents,
written to make the tables as easy as possible to use. Proposed: a README (what the tables are,
how they were built, the paper to cite, the cascade-stage codes of Task #72 and how to select the
headline set), a dictionary of every column with units and meaning, and a short example in
Python and in MATLAB that reads one year, selects code 8 and solves the three-way system.
Columns whose meaning is not established from the builders are marked for Peter rather than
guessed.

Drafted 2026-11-12 (`LOG.md` P929) in `DOCS/zenodo/`: `README.md`, `columns.csv` (all 54 columns, checked
against the 2003 file's schema), `example_headline.m` and `example_headline.py`. Both examples were run on
`~/Data/three-way/PCC-matchups_natural_pcmask/` and print N 495187, σ̂ 0.317 / 0.270 / 0.233 °C and the
bounds [0.241, 0.393], [0.175, 0.356], [0, 0.310] °C. Placeholders left for Peter: paper citation, Zenodo
DOI, licence, the meaning of iQuam platform codes 1, 4 and 5, the MR2019 reference.


## Task #74 — Add the nearest-neighbour AMSR-E SST, and its cascade stage, to the matchup tables

Status: done (2026-11-13)

Peter, 2026-11-12 (`LOG.md` P932): §5.2 and the "Nearest" column of Table 2 report the three-way σ
with the AMSR-E sample nearest the L2eqa cell centre instead of the natural-neighbour value — the
answer to "you evaluated a smoothed AMSR-E" — so the published tables must let a reader reproduce
it. The current tables lack that field: `l2eqa_amsre_sst` was dropped from the natural-neighbour
generation (D56), and `native_amsre_sst` is a different sample (equal to it on 53 % of 2005 rows,
P931).

Work: `L2eqa_AMSR_E_SST_nearest` (the `matchups_v2` value, masked where
`l2eqa_amsre_proximity_mask` ≠ 1, as `lonfix_natural_vs_nearest_sigma.m` does) and
`cascade_stage_nearest` (the same cascade run on it), written into the per-year files with the
originals kept, and copied to the share. Check: code 8 of `cascade_stage_nearest` must give Table 2's
Nearest column — N 494,099, σ̂ 0.3202 / 0.2704 / 0.2322 °C (`run_2026-11-05_natural_vs_nearest.txt`).

## Task #75 — Three-way σ by AMSR-E water vapour, and the Gentemann (2014) low-vapour correction

Status: doing (work (1) done: extraction and merge on `satdat1` and `cornillon-laptop`, laptop copies refreshed and verified, 2026-11-23 23:30 UTC; (2) not started)

Peter, 2026-11-21 (`LOG.md` P1107), after Brahim's review. Brahim asked whether the AMSR-E v7
low-vapour correction of Gentemann (2014, Eqs. 2–3) is applied, and suggested comparing the
three-way σ under dry and moist conditions, as was done for wind. Neither RSS nor this project
applies the correction (D99).

Work: (1) `extract_amsre_vapor.m` reads `L2eqa_AMSR_E_water_vapor` and
`L2eqa_AMSR_E_cloud_liquid_water` from the URI MODIS L2 orbit files at every matchup, and computes the
Gentemann correction on the native AMSR-E samples and regrids it to the matchup cells (D100); run on
`satdat1`, then `add_vapor_to_matchups.m` writes four columns into the matchup files (revised P1108:
was a sidecar beside them). (2) Three-way σ by vapour, within buoy-SST bins (vapour and SST are strongly correlated, so a
plain dry/moist split would repeat `fig:sst_wind`). (3) Apply Eqs. 2–3 below 12 mm, rerun the
cascade and clip, and report the change in N and in each σ (moved to #78, P1110, which regenerates every
number). Notes in `ISSUE_ANALYSES/amsre_water_vapour/`.

## Task #76 — Say in §6.5 whether the σ drift over the record

Status: blocked (on Peter's reread of the `%P1107` paragraph)

Peter, 2026-11-21 (`LOG.md` P1107), after Brahim's review. A paragraph in `sec:results_spatial`, after
the seasonal profiles, from the annual-σ analysis of `ISSUE_ANALYSES/sigma_annual_by_latitude/`
(P822–P823): no satellite drift; `σ_buoy` falls within most bands, but the pooled trend is not
significant.

## Task #77 — Where and when are the matchups removed by the iterative 3σ clip?

Status: done (2026-11-21)

Peter, 2026-11-21 (`LOG.md` P1107), after Brahim's review; not for the paper yet.
`clipped_matchups_distribution.m`; results in `ISSUE_ANALYSES/clipped_matchups/README.md`.

## Task #78 — Regenerate every number in the paper with the vapour-corrected AMSR-E SST

Status: blocked (on Peter: the correction worsens AMSR-E agreement below 9 mm — keep, drop, or check Eq. 3 first; `ISSUE_ANALYSES/vapor_corrected_regeneration/README.md`, 2026-11-24)

Peter, 2026-11-22 (`LOG.md` P1110), answering P1108's ask: rerun all numbers with
`L2eqa_AMSR_E_SST + l2eqa_amsre_vapor_correction` (D100), and show a table of new versus old headline
values. Route, as the JAXA generation (Task #60): a new generation in `matchup_source.m` (pcmask1c plus the
correction, its own derived tables and caches, so the pcmask1c outputs stay as the "old" column); refresh
the laptop's matchup files from the share first (SHA check, as P740); then the cascade, clip, three-way,
bootstrap, correlated-error simulation, tables and figures; then the old-vs-new table, the §5 clause and the
§6.4 clipped-matchup sentence (P1108). Also changes the `%P1107` trend paragraph (#76).

## Task #79 — AMSR-E − buoy, then the three-way σ, against water vapour and cloud liquid water

Status: doing (started 2026-11-29; P1160)

Peter, 2026-11-29 (`LOG.md` P1158–P1160): on the current version (`pcmask1c`), (1) AMSR-E − buoy against
vapour and against cloud liquid water over every row with an AMSR-E SST (20,210,945; cloud water missing on
35,817), MODIS − buoy to follow; (2) three-way σ per instrument in ten equal-count groups of each, from the
headline set. Cloud water takes 37 stored values in 0.01 mm steps, so equal-count groups need Peter's choice
of grouping (first step: its histogram). Script `amsre_buoy_by_vapor_clw.m`; notes in
`ISSUE_ANALYSES/amsre_water_vapour/`.

Peter, 2026-11-29 (P1163): cloud water one group per stored value, with the counts in a second panel; σ by
vapour within 15° latitude bands, each band moved to the 0–15°N band's σ_buoy; and a test on 2002 of whether
the 0.01 mm storage of cloud water matters (unrounded re-interpolation from the orbit files; needs the share).
Done 2026-11-29: AMSR-E − buoy by vapour, cloud-water histogram, σ by vapour, σ by vapour × latitude, σ per
cloud-water value. Left: MODIS − buoy; the 2002 rounding test.
Also done (P1164): the latitude plot with hemispheres pooled (`sigma_by_vapor_lat_folded.pdf`) and σ images on
a vapour × latitude grid (`sigma_vapor_lat_image.pdf`).
Also done (P1170): σ against wind, vapour and latitude in one three-panel figure (`sigma_wind_vapor_lat.pdf`).
Also done (P1173, 2026-12-02): MODIS − buoy by vapour and cloud water (`modis_buoy_by_vapor_clw.pdf`). The 2002
rounding test: `clw_unrounded.m` passes its method check on 20 orbits, but reads 69 s/orbit over the VPN;
where to run the full year is Peter's call.
Also done (P1180, 2026-12-03, `satdat1`): the 2002 rounding test on the full year — 2,309 orbits, 0 failed, method
check 100 %; no headline row changes 0.01 mm bin, and ten equal-count groups of the unrounded values give the same
σ curve as the stored values to about 0.01 K (`clw_rounding_sigma_2002.m`; README, "The cloud-water rounding test,
2002"). Every part listed above is now done.

## Task #80 — Make the ten source files self-contained

Status: done (2026-12-02)

Peter, 2026-11-29 (`LOG.md` P1157–P1162): add the three quantities the scripts recompute, so that every
table, figure and number of the current version (`pcmask1c`) comes from the ten
`PCC-matchups_natural_pcmask` files alone: `conv_modis_sst_cs`, `n3x3_nan`, and `in_cloudbin` (the
cloud-edge figure's rows). `selfcontained_sidecars.m`, `add_selfcontained_to_matchups.m`; laptop first, the
share copy when it can be mounted. Notes in `ISSUE_ANALYSES/selfcontained_matchups/`.

Done 2026-12-02 (`LOG.md` P1173–P1178): the share's ten 60-column files moved to its `pre_selfcontained/`, the
ten 63-column laptop files copied over and each `cmp`-identical
(`~/Data/three-way/pcmask1c_derived/copy_share_selfcontained_2026-12-02.txt`; 2011 on a retry after the share
dropped).

## Task #81 — Figure 5 with in-situ winds only

Status: done (2026-12-06)

Peter, 2026-12-05 (`LOG.md` P1181): "build a set of parquet files with rows corresponding to the rows in the
files in pcmask1c. Then generate a figure similar to Figure 5 in the paper using only in situ winds." The
buoy wind is already a column of the source files (`buoy_wind_speed`); Peter, P1182: no new files.
Figure done 2026-12-05 (`ISSUE_ANALYSES/insitu_wind/wind_matched_insitu.pdf`,
`plot_wind_matched_insitu.m`). Night-only comparisons with AMSR-E wind, all night matchups and the same
matchups, done 2026-12-06 (P1182; `wind_night_insitu_vs_amsre_all.pdf`, `…_same.pdf`).

## Task #82 — σ_AMSR-E against wind and SST in the manuscript (Gentemann's comment)

Status: done (2026-12-06)

Chelle Gentemann, on the abstract's "σ̂_AMSR-E rises poleward, mainly with colder water, not higher
wind": that wind also increases poleward and itself adds error. Abstract
sentence reworded (`LOG.md` P1190); quick test and figures in `ISSUE_ANALYSES/amsre_sigma_sst_vs_wind/`
(P1191–P1194). Peter, P1195–P1196: tag a checkpoint of the manuscript (git tag
`earlier-checkpoint`, = `ea34fb4`), then restructure: §6.3 (`sec:results_wind`) retitled "wind speed and
SST" and given the SST × wind result and `fig:sst_wind`, moved from `sec:results_spatial`; §7.2
(`sec:discussion_aatsr`) gains a paragraph comparing with Tsamalis (2022) Fig. 9, which shows the AMSR-E
uncertainty against wind and against SST separately. Tags `%P1196`.
P1197: "falls as SST rises" in four places. P1198: equator-to-pole rise of σ_AMSR-E split with the
`fig:sst_wind`a grid, about 90 % SST and 10 % wind (`sigma_amsre_wind_sst_attribution.m`). P1200: the split and
its method added to §6.3, its numbers to §7.5 (retitled to include SST), and the Conclusions sentence reworded.
P1203–P1205: abstract sentence on the poleward rise (previous work: wind; ≈90 % colder water). P1206: AI appendix
i19 (idea 65/35) and i15 updated; reread of the live text: SST added to the Results introduction, §7.5's opening,
the Conclusions' Tsamalis comparison and the Highlights.

## Task #83 — Figures and Conclusions after the 30 Nov discussion with Chelle Gentemann

Status: doing (started 2026-12-06; P1207)

P1207: Figure 1 (`fig:wind_speed`) is in Gentemann (2014) as her Figure 3 (0–20 m/s, same wiggles above
10 m/s). P1208: Figure 1 cut at 10 m/s as a preview (`ISSUE_ANALYSES/wind_speed_error_bars/wind_speed_stages13_to10.pdf`,
not installed, text unchanged, awaiting Peter); Figure 4 (`fig:correlated_sim`) at full text width; the Hovmöller
figure's latitude-band panels ticked −60…60 (`plot_hovmoller.m`). P1209: Figure 6 (`fig:sst_wind`) 2 × 2 with
(d) the matchup count per bin (`plot_sigma_sst_wind_map(..., 'Counts', true)`), caption updated; Conclusions
gain a paragraph on the 1 km MODIS problems (tails of Figure 2, misclassified cloud, uncorrected vapour; scales
from pixels to hundreds of km; the 1 km follow-on), tagged `%P1209`. P1210: "hundreds" → "tens" of kilometres in that paragraph; §5's
list of tail sources left as it is (Peter); Figure 1 at 10 m/s installed, the §5.2.4 sentence on the bias above
10 m/s removed (`%P1210`), caption's error-bar clause now "at most 0.02 K".

## Task #84 — Public repo brought up to date, then archived on Zenodo with a DOI

Status: doing (started 2026-12-06; P1212)

Chelle Gentemann's suggestion (P1211): cite the public repo through a Zenodo DOI. Step 1 (P1212): bring
`three-way_SST_error_analysis_manuscript-public` up to date with everything since its last snapshot (of `3145634`,
2026-11-21), redacted as in D97/D98: the new session-log and spine text read for redactions, new rows added to
`DOCS/public_release/redactions.csv`, then `./publish.sh`. Later steps (Zenodo switch-on by Peter, `.zenodo.json`,
licence, release, DOI in the §5 software statement) wait on Peter's answers to P1211's asks. Reviewed 2026-12-06 (P1212–P1214): five
reviewers read the ~9,800 new lines; rows R313–R361 and six cuts added (co-author/committee and authorship
deliberation, file-server credentials, the Zoom transcript with Chelle Gentemann, Brahim Boussidi's pasted review
comments, Chelle's verbatim draft comment, this session's P39 onward); borderline calls redacted, not kept, since
Peter was offline (P1214). New guard patterns in `patterns.json`. P1215: Peter: no reversals; licence CC BY 4.0; Zenodo
authors Arup Mazumder and Peter Cornillon (ORCID 0000-0002-7296-3282; Arup's not known); release now. `LICENSE`
(official legal code) and `.zenodo.json` are added by `public_snapshot.py` to the public copy only, from
`DOCS/public_release/`. The release waits on Peter switching on the Zenodo integration (no webhook on the repo). P1217: Peter switched the integration on; release
`v1.0` of the public repo made 2026-12-07; Zenodo record v1.0, DOI 10.5281/zenodo.24917434 (concept DOI, all
versions: 10.5281/zenodo.24917433), creators Mazumder and Cornillon, CC BY 4.0. The DOI is in the §5 software
statement, the AI appendix (whose link pointed at the private repo; now the public one) and the Data Availability
Statement, tags `%P1217`. Open: Arup's ORCID can be added on Zenodo; a later snapshot needs a new release (new
version DOI) if the manuscript should cite it. P1218–P1219: the matchup deposit (10.5281/zenodo.24208339)
is v1.0 of 2026-11-13, the 56-column `pre_vapor/` state; it reproduces the headline, but lacks the seven columns
added since. Peter: update it; Arup, who owns the record, uploads version 1.1 (README and `columns.csv` updated in
`DOCS/zenodo/`). Open: the new version DOI into the Data Availability Statement.

