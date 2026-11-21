# TASK — Work with Peter to address concerns he has in the manuscript

> Arup has completed a first draft of the manuscript for this project.
> Peter is now going through the manuscript editing and addressing concerns
> related to content. The task to be undertaken by Claude are designed to 
> address content and presentation issues.

**Prerequisite:** read access to the repo for this manuscript, ~/Git_Repos/three-way_SST_error_analysis_manuscript and to /Users/petercornillon/Dropbox/Data/MODIS_L2/matchups_v2/, which contains the matchups by year in parquet files. These may be used to experiment with additional analyses.

 Before any work, read `CLAUDE.md`.

**Governing principle:** Propose structural changes for approval — never apply them unasked. Only make changes specifically requested. Do not make up stuff.


# Guardrails:

- **Never fabricate** results, statistics, numbers, figure contents, rationales,
  or citations. Use `[[RESULT: …]]`, `[[FIG: …]]`, `[[WHY: …]]`, `[[CITE: …]]`
  placeholders and list every one at the end under "Placeholders to fill."
- Follow the MDPI class and `Petes.bib` conventions; preserve my notation/voice.


# Conventions:

- Each task carries a **`Status:`** line — `todo`, `doing`, or `done` (with a date).
  "Execute task N" means: do task N, set its Status, and log it in the session transcript
  (`Claude_diagnostic_analyses/<issue>/TRANSCRIPT_*.md`, one per session, in the issue
  folder being worked on) with the corresponding `P##` reference. New tasks are appended with the next number.
- Diagnostic/exploratory work lives under `Claude_diagnostic_analyses/<issue>/`; manuscript
  edits live in `sections/`. A diagnostic task records where its code and outputs live.

## Task #1 extract the matchup data from the matchup dataset

**Status:** likely done — `matchups_combined.parquet` (951 MB) present in
`~/Dropbox/Data/MODIS_L2/matchups_v2/` as of 2026-07-17; verify it meets the spec below.

Task #1. The SST fields of interest in the matchup files `~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_yyyy.parquet`, where yyyy is the year from 2002 through 2011, contain many nans, which are of no interest. Write a Matlab script to read each of the matchup files, find all rows in each for which the entries for buoy_sst, l2eqa_amsre_sst and l2eqa_conv_modis_sst are not nan values and build a new table with all of the columns of the original tables in one new parquet file for all of the years and store it in `~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_combined.parquet`.

STOP at this point to allow me to check the files.

## Task #2

**Status:** todo

Task #2. Read `CLAUDE.md`. Read Section 6.5. Bootstrap confidence intervals and Section 7.1. Global three-way errors with paricular attention on the last paragraph before the heading "Robustness across estimators". I'm concerned that the uncertainties of the various sigma values obtained from the bootstrap method are way too small

---

# Diagnostic tasks (exploratory analyses feeding the manuscript concerns)

> These arose in conversation (see the session transcript). They are cross-checks on the
> AMSR-E − MODIS difference structure — relevant background for Task #2 (are the bootstrap
> σ uncertainties too small?). Code + outputs under
> `Claude_diagnostic_analyses/`. Numbers/σ values in the manuscript are NOT changed by these.

## Task #3 skewed (>3σ) AMSR-E − MODIS difference case studies

**Status:** done (2026-07-22; transcript P1, P5)

Sample matchups from the heavy tails of the AMSR-E − convolved-MODIS difference and pull the
surrounding SST fields so the physical cause of each outlier can be inspected. Fixed the
interactive display (key-nav focus bug), added a black dot at the matchup pixel, moved to a
4-panel view (AMSR-E, MODIS, difference, difference histogram), and 65×65 cutouts.
Code: `Claude_diagnostic_analyses/skewed_AMSR-E_MODIS_differences/Matlab/extract_skewed_cutouts.m`.

## Task #4 well-matched but locally-variable cutouts

**Status:** done (2026-07-22; transcript P3, P5, P6, P16)

Counterpart to Task #3: matchups where AMSR-E and MODIS agree well (|d − μ| < 0.1σ) yet the
convolved-MODIS field has high local variability (std of `modis_rss` in a 33×33 window
> 0.5 °C). 65×65 cutouts, 4-panel display with a multi-row header (35×35 vs whole-orbit
difference stats, matchup row/col of totals, fixed-range difference histogram).
Code: `Claude_diagnostic_analyses/skewed_AMSR-E_MODIS_differences/Matlab/extract_highvar_cutouts.m`.

## Task #5 orbit-position dependence of the AMSR-E − MODIS bias

**Status:** done (2026-07-22; transcript P16, P21, P22, P23)

Accumulate AMSR-E − MODIS (and |difference|) by pixel location over 100 random 2004 orbits to
test whether the bias depends on where in the orbit a pixel sits. Result showed a cross-scan
(across-track) bias gradient plus along-track/latitude structure. Plot: three images with
along-track vertical (labelled by nadir latitude), across-track profiles beneath (75/25
split), each image overlaid with the nadir track and the tilted equator.
Code: `Claude_diagnostic_analyses/orbit_position_dependence/Matlab/orbit_diff_position_map.m`.

## Task #6 orbit-position dependence in the FILTERED matchup data (headline dataset)

**Status:** doing (started 2026-07-22; see `orbit_position_dependence/HANDOFF.md`).
Code: `Claude_diagnostic_analyses/orbit_position_dependence/Matlab/matchup_orbit_position_map.m`;
transcript `orbit_position_dependence/TRANSCRIPT_20260722_161940.md` (P1–P3).

- **6.1 binned map — done** (2026-07-22). N = 2,892,670 filtered matchups occupy columns
  32–207 of the 232-px grid (AMSR-E's swath is narrower than the MODIS L2eqa grid).
- **6.2 attribution — done for the instrument identification** (2026-07-22). Decomposing the
  latitude-adjusted across-track profile into components even and odd about nadir separates
  the two instruments almost completely: **A−B is 92% ODD** (left–right antisymmetric, zero
  at nadir — an azimuthal/conical-scan signature ⇒ **AMSR-E**), **M−B is 97% EVEN**
  (symmetric in |scan angle| — path-length/view-zenith ⇒ **MODIS**). Var(b): A−B
  0.00085 °C², M−B 0.00018 °C². Day/night split still to run.
- **6.3 σ impact — preview only.** Those Var(b) imply σ_AMSR-E 0.37 → 0.3689 (−0.0012 °C)
  and σ_MODIS 0.27 → 0.2697 (−0.0003 °C): comparable to the quoted 95% bootstrap CI width
  (≲0.002 °C, §7.1), so it demonstrates Task #2's point but is an order-10⁻³ effect.
  No manuscript number changed.

Task #5 used the **full-orbit fields, pre-clip, all pixels** and revealed a strong across-track
(scan-position) bias asymmetry — largest on the **ascending (DAY) pass, ~70°S–10°S** — plus
along-track/latitude structure. This task moves the analysis onto the **fully filtered matchup
table** (`matchups_filtered.parquet`, the one that yields the headline σ), because that is what
actually drives the three-way estimates. Note: matchups are **sparse points**, so "redo the
orbit map" means a NEW **binned** map (bin by across-track column × along-track/latitude),
mapping mean `A−M`, `A−B`, `M−B`, and counts — not a dense-field average.

Why it matters (worked out 2026-07-22): a deterministic across-track bias `b(x)` in one
instrument inflates **only that instrument's** three-way σ, by `Var(b)` over the sampled scan
positions (σ of the other two unchanged) — a systematic error mislabeled as random. This bears
directly on **Task #2** (bootstrap σ uncertainties too small).

Plan: (1) binned matchup orbit-position map; (2) attribution — `A−B` vs across-track and `M−B`
vs across-track (which instrument), split day/night; (3) impact — reproduce three-way σ pooled
vs after removing the across-track-position mean; (4) seasonal/annual control (all years, not
just 2004). Only then (5) propose a manuscript subsection (approval-gated).

## Task #7 revisit: >3σ AMSR-E−MODIS outliers near AMSR-E NaN regions

**Status:** todo (deferred)

While scanning the >3σ `A−M` case studies (Task #3), a surprising number of outliers sat near
**NaN regions in AMSR-E**, not — as expected — near clouds in MODIS. Revisit with the pre-clip
data to characterise this (proximity-to-AMSR-E-NaN vs proximity-to-MODIS-cloud for the tail
population). Bears on the heavy-tail/skew interpretation in §6.4 and on Task #2.

## Task #8 Explore the variance of AMSR-E and MODIS with regard to in situ SSTs

**Status:** doing (2026-07-23; transcript `orbit_position_dependence/TRANSCRIPT_20260723_161523.md`, P1)
Code: `Claude_diagnostic_analyses/orbit_position_dependence/Matlab/matchup_orbit_position_map.m`
(new `plot_figure3` + `std_map`/`pooled_std` helpers; called at the end of `plot_results`).

I'm interested in know what the variance of the AMSR-E and of MODIS SSTs look like compared to in situ SSTs. To do this add a Figure 3 to matchup_orbit_position_map, which plots the standard deviation of AMSR-E minus MODIS, AMSR-E minus buoy, MODIS minus buoy and the number of matchups per bin--identical to Figure 1--but occupying the upper 75% of the figure and a line drawing of the sigmas from the entire orbit versus scan line position. 

- **Done (2026-07-23):** added Figure 3 — `tiledlayout(4,4)`: upper 75% = per-bin
  std(A−M), std(A−B), std(M−B) and matchup-count maps (same along-track-vertical /
  nadir-latitude / nadir+equator presentation as Figure 1, sequential colour since std is a
  magnitude); lower 25% = line drawing of the whole-orbit across-track std profiles
  (`profSD*`) vs scan-line position. Reads from the cached running sums (`sum*`, `sumsq*`,
  `count`, `profSD*`) so **no rebuild** — `matchup_orbit_position_map('Plot', true)` now
  raises three figures. Changes no manuscript number.
- **Also (2026-07-23, P2):** added `Matlab/set_map_range.m` — a standalone helper to set the
  image colour range (`clim`) of the difference maps in Figures 1 & 3 after they are drawn:
  `set_map_range(W)` = every map to centre±W (same contrast, the main use), `[LO HI]` =
  absolute common range, `{a,b,c}` = per-panel A-M/A-B/M-B, `[]` = reset; `'Kind'` selects
  Figure 1 (`mean`) or Figure 3 (`std`). Map axes are tagged at draw time (`tag_map` in
  `matchup_orbit_position_map`); default appearance unchanged.
- **Awaiting:** Peter's run to confirm the figure renders as intended (→ `done`).

## Task #9 The results of tasks 6 and 8 are very interesting. 

**Status:** doing (2026-07-23; transcript `orbit_position_dependence/TRANSCRIPT_20260723_161523.md`, P3)
Code (all in `Claude_diagnostic_analyses/orbit_position_dependence/Matlab/`):
`annual_orbit_position_datasets.m`, `seasonal_orbit_position_datasets.m`, and small additions
(`'Months'`/`'Label'` options) to `matchup_orbit_position_map.m`.

**Clarified before coding:** the two figures being studied (Figure1.png = biases,
Figure3.png = stds) come from the **binning** script `matchup_orbit_position_map` on the
**filtered** matchups — not `orbit_diff_position_map`. Peter confirmed he wants "the function
that bins the data from the orbits." So both generators drive `matchup_orbit_position_map`, and
each year/season uses **all** its matchups (no orbit sub-sampling — that would only discard
data; the per-bin count map records sampling). Awaiting Peter's confirmation on the no-subsample
choice and on whether DJF should be calendar-year or Dec(Y)+JanFeb(Y+1) winter.

The two plots I'm focusing on at this point are /Users/petercornillon/Git_repos/three-way_SST_error_analysis_manuscript/Claude_diagnostic_analyses/orbit_position_dependence/Figure1.png and Figure2.png. The results are very interesting. It's time to determine if there are any trends in the variability or not of the biases and standard deviations over the 8 years of the data set as well as wether or not there are any seasonal differences. Write two functions: 1) The first should generate the annual datasets necessary to reproduce the two figures for each year mentioned above. For each year, run 1000 orbits. I believe that this is simply a  function which loops over the years calling orbit_diff_position_map.m for each year, which can be accomplished with no modifications--I think. 2) This script will generate four datasets, one for each season December-February, March-... Randomly sample 5000 orbits over the entire period. This will, likely, require some modifications to the code.

- **Done (2026-07-23):** two generators written, both driving `matchup_orbit_position_map`:
  - `annual_orbit_position_datasets.m` — loops years (default 2002:2011; pass 2003:2010 for
    eight full years), one binned dataset per year → `..._all_<year>_c8_r64.mat`. Returns
    `A(k).year/.S`; prints per-year N + occupied-bins + cache.
  - `seasonal_orbit_position_datasets.m` — four datasets DJF/MAM/JJA/SON pooled over the whole
    record (or a `'Years'` subset) → `..._all_<SEASON>_c8_r64.mat`. Returns `A(k).season/.months/.S`.
  - `matchup_orbit_position_map.m` gained `'Months'` (filters the `month` column) and `'Label'`
    (clean cache tag); annual needed no change (existing `'Years'`). `checkcode` clean;
    arg-forwarding smoke-tested. No manuscript number changed.
- **Awaiting:** Peter's runs; confirmation on (a) no orbit sub-sampling and (b) DJF grouping.
- **Next (candidate Task #10):** the actual trend/seasonal *comparison* over the generated
  datasets (biases + σ vs year, and DJF/MAM/JJA/SON differences) — not part of this task.

## Task #10 Per-year and grouped map plotting tools (A−M / A−B / M−B)

**Status:** done (2026-07-24; transcript P5–P6). Code (in
`Claude_diagnostic_analyses/orbit_position_dependence/Matlab/`):
`plot_annual_AB_maps.m`, `plot_grouped_AB_maps.m`.

Side-by-side maps of a pairwise-difference statistic over the annual/pooled orbit-position
datasets (Task #9), for reading trends/noise structure:
- **`plot_annual_AB_maps(years, ...)`** — one panel per year, shared colour range. Four views via
  `Stat` × `Anomaly`: σ, σ − entire-period, mean, mean − entire-period. Entire-period reference =
  the `_allyr_` pooled dataset (`'RefYears'` to override). `'Pair'` default `AB` (also `AM`/`MB`).
- **`plot_grouped_AB_maps(groups, ...)`** — `groups` a cell of year vectors (one pooled panel each),
  combined by summing the additive per-bin `sum/sumsq/count` (exact pooled statistic, beats down
  noise). `'Normalize'` **divides** by the entire-period σ (ratio), vs the annual script's subtraction.
- Both verified headless against the real caches; `checkcode` clean. Change no manuscript number.
- **Untracked / not yet committed** as of 2026-07-29.

## Task #11 Standard-deviation map figures — colormap/range options, entire-period plots

**Status:** done (2026-07-29; transcript P7–P8). Code (in the diagnostic `Matlab/` folder):
`plot_seasonal_std_maps.m`, `plot_annual_std_maps.m` (pre-existing scripts I extended).

Per-bin std maps of A−M, A−B, M−B by orbit position (seasonal quad / annual 3×3), read directly
from the seasonal/annual `.mat`. Changes:
- **`'Colormap'`** (default `jet`; name or N×3) applied to every figure (replacing a broken
  `colormap(jet)` line that recoloured only one subplot).
- **`'Range'`** per-pair colour limits `{[lo hi]_AM, [lo hi]_AB, [lo hi]_MB}` (empty → auto),
  applied to a pair's main figure and its entire-period plot.
- **Two-line subplot titles** with the pair difference bolded.
- **Entire-period plots:** seasonal adds 3 single-panel figures (all 4 seasons combined → whole
  record) + an "ALL" pooled row; annual adds 3 single-panel pooled (2003–2010) σ figures.
- **Relocation (2026-07-29):** both scripts moved from a repo-root `MATLAB_scripts/` folder into
  `Claude_diagnostic_analyses/orbit_position_dependence/Matlab/` (`git mv`, history preserved);
  `MATLAB_scripts/` removed.
- Verified headless (seasonal 6 figs, annual 7 figs, Range/Colormap honoured); `checkcode` clean.
  Change no manuscript number. **Move staged, not yet committed** as of 2026-07-29.

## Housekeeping — .mat outputs moved to Dropbox (2026-07-23)

All generated `.mat` caches/outputs were moved out of the repo into
`~/Dropbox/Data/MODIS_L2/three-way-analysis/`. The diagnostic scripts
(`matchup_orbit_position_map`, `orbit_diff_position_map`, `extract_skewed_cutouts`,
`extract_highvar_cutouts`) now default their output `.mat` into that folder via
`fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis')`, and
`Claude_diagnostic_analyses/**/*.mat` is `.gitignore`d. New diagnostic scripts should follow
the same convention. (Cache filenames like `..._all_<year>_c8_r64.mat` above are unchanged —
only their directory moved.)

## On completion

- Update `STATUS.md` (codification rows via the procedure) and note the new
  main-text state and open placeholders.
- Add a `DECISIONS.md` entry recording the outline chosen, the codification plan
  executed, and why.
- Summarize what you drafted, which functions you codified, what is placeholdered,
  and what you need from me — especially any `[[WHY: …]]` rationales only I can
  provide.
