# STATUS.md

Living snapshot of where the manuscript stands and what's actively in play.
Update this when the state changes. Last updated: **2026-07-18**.

---

## Independent MATLAB cross-check & derived datasets (session 2026-07-18)

Peter asked for an independent MATLAB reimplementation of the analysis, both to
verify the student's Python three-way pipeline and to serve as the substrate for
additional three-way analyses to come. Status so far:

**Working layout (reorganised 2026-07-20):** Claude-driven diagnostic work is kept
one folder per issue under `Claude_diagnostic_analyses/<issue>/`, each holding its
own `Matlab/` scripts, notes (`*.md`), and output. Issues so far:
`Reproduce_manuscript_tables/` (this cross-check) and
`skewed_AMSR-E_MODIS_differences/` (the heavy-tailed A−M residual — has notes but no
MATLAB work yet).

**`.mat` outputs moved to Dropbox (2026-07-23):** all generated `.mat` caches/outputs
now live in **`~/Dropbox/Data/MODIS_L2/three-way-analysis/`** (not in the repo), and
`Claude_diagnostic_analyses/**/*.mat` is `.gitignore`d. The diagnostic scripts default
their output `.mat` into that folder; the `matchups_*.parquet` inputs stay in the sibling
`matchups_v2/` folder.

- **Derived datasets** (in `~/Dropbox/Data/MODIS_L2/matchups_v2/`, built from the
  ten per-year `matchups_yyyy.parquet` files):
  - `matchups_combined.parquet` — all valid triples (buoy/AMSR-E/convolved-MODIS
    SST all non-NaN), **14,142,219 rows**, all 30 original columns. This is the
    pre-cascade, NaN-screened intersection (18.1% of 77,980,509 raw rows).
  - `matchups_preclip.parquet` — after cascade stages 1–4 (platform → 3×3
    all-valid → missing-SST/wind → diurnal-warming), cool-skin column
    `conv_modis_sst_cs` added, **2,959,813 rows**. The base for the Unclipped/MAD
    columns; cache for reuse.
  - `matchups_filtered.parquet` — full cascade incl. iterative-3σ clip,
    **2,892,670 rows** (the headline dataset).
- **Reusable MATLAB toolset** (in
  `Claude_diagnostic_analyses/Reproduce_manuscript_tables/Matlab/` as of
  2026-07-20 — run from inside that folder, or add it to the MATLAB path):
  - `three_way_sigma.m` — core TC decomposition; `'Estimator'` = `std`|`mad`,
    optional `'Clip'` (iterative nσ on A−M). Returns σ + diagnostics.
  - `iterative_clip.m` — iterative nσ clip to convergence (returns mask).
  - `build_preclip_matchups.m` — builds/caches the pre-clip table.
  - `combine_matchups.m`, `filter_matchups.m` — dataset builders.
  - `replicate_table2.m` — driver that reproduces Table 2.
- **Verification results:**
  - Filter cascade (Table 1) reproduced **exactly** at every stage
    (45,472,832 / 5,684,548 / 3,899,026 / 2,959,813 / 2,892,670).
  - Table 2 (three-way σ) reproduced **exactly to all three printed decimals**
    for every computed column — Iterative-3σ All/Day/Night, Unclipped, MAD:
    σ_AMSR-E 0.374/0.407/0.349/0.471/0.363; σ_MODIS 0.270/0.260/0.278/0.312/0.269;
    σ_buoy 0.243/0.249/0.236/0.235/0.169. Gentemann column is literature, not
    recomputed.
  - **Day/night count discrepancy — investigated & corrected (2026-07-18).** The
    draft's day/night *N* (≈1,167,000 / ≈1,725,000) were *not* a rounding of the
    real split and could not be reproduced by any day/night boundary (the local-
    hour distribution is bimodal with an empty gap, so the boundary is irrelevant
    to within a few hundred). The day/night **σ values** pin the method down
    exactly: global iterative-3σ clip, then split on the `is_day` flag
    (= local hour ∈ [6,18)), which reproduces all six day/night σ to 3 decimals.
    The true split for that method is **1,162,690 day / 1,729,980 night** (sums
    exactly to 2,892,670); the draft figures were stale/imprecise and did not
    match it. Table 2 headers and the surrounding text in `07_results.tex` were
    corrected to the exact values, with a red note to Arup to trace the origin of
    the old figures in the Python pipeline. (An alternative "split-then-clip-each-
    stratum" method gives 1,169,935 / 1,724,893 but different σ, so it is *not*
    what produced the reported σ.)
- **Next:** additional three-way analyses Peter will specify (to be logged here).

---

## Manuscript state

- **Stage:** complete working draft. All eight body sections (`sections/01`–`08`),
  backmatter, and acronyms are written; all eight figures (`fig01`–`fig08`) are present and
  referenced; `bib/refs.bib` is populated; `main.pdf` builds and is committed.
- **Git:** branch `main`, clean working tree as of last check (2 commits: initial Overleaf
  import + `main.pdf`). Remote `origin` on GitHub (`pcornillon/three-way_SST_error_analysis_manuscript`).
- **Not yet done / loose ends:**
  - Several superseded prose blocks remain commented out (`%`) beside current wording in
    `06_methodology.tex` and `07_results.tex` — intentional, not yet pruned.
  - A few `\sout{}` struck fragments remain (e.g. the "beyond ±5σ" clause in 6.4).
  - Journal metadata still placeholder (`\doinum{10.3390/------}`, `\pubvolume{xx}`,
    dates "date") — normal for pre-submission.
  - `main.pdf` is committed but regenerate before relying on any cross-reference.
- **Analysis provenance:** the σ values, filter-cascade counts (Table 1), cloud-edge bins,
  and correlated-error percentages all come from an **external Python notebook/pipeline not
  in this repo**. Any request to re-derive or change a number has to go back to that source.

## Issue: skewed AMSR-E − MODIS differences (session 2026-07-20)

Diagnostic issue in `Claude_diagnostic_analyses/skewed_AMSR-E_MODIS_differences/`,
supporting a planned new Section 7.1 that characterises the heavy-tailed >3σ
matchups (why they were rejected — unresolved cloud, RFI, rain, representativeness).
Source notes: `Analysis_of_Skewed_Differences.md`, `sigma_of_sigma_June 14.md`.

- **Task #1 done.** `Matlab/extract_skewed_cutouts.m` samples 50 positive-tail and
  50 negative-tail matchups (A − M_cs beyond μ±3σ) from the **pre-clip** table and
  cuts a 33×33 AMSR-E and convolved-MODIS field patch around each from the L2eqa
  orbit archive. Output: `skewed_3sigma_cutouts.mat` (100-row table: all
  matchup columns + `tail`, `sel_diff`, `amsre_cutout`, `modis_cutout`) — now written
  to `~/Dropbox/Data/MODIS_L2/three-way-analysis/` (see the .mat-location note below).
  - Uses **pre-clip** because `matchups_filtered` has **zero** >3σ points by
    construction of the clip (verified 0; pre-clip has 28,985 pos / 6,883 neg — the
    ~4:1 positive asymmetry that is the skewness under study). Peter confirmed.
  - Restricted to **2004** (the archive year the task points at): 1,711 pos / 422
    neg candidates. μ=0.0275, σ=0.5649; pos `sel_diff` [1.72, 5.02], neg [−4.09,
    −1.67]. Verified: each cutout's centre pixel == stored matchup value exactly.
  - Selection uses the cool-skin-corrected difference (the manuscript residual);
    the displayed field difference is raw AMSR-E − raw convolved MODIS from orbits.
  - Script has a `'Display',true` step-through (AMSR-E | conv-MODIS | diff, shared
    colour scale for the two SST panels); **not** run in batch, per the task.
- **Data caveat (Peter, 2026-07-20):** the proper convolved MODIS currently lives in
  the separate `AQUA_RSS_orbit_*.mat` files (field `modis_rss`, verified ==
  matchup `l2eqa_conv_modis_sst`), **not yet merged** into the MR2019 `.nc4` orbit
  files — to be cleaned up later. When merged, update `orbitname_to_matfile` and the
  `modis_rss` field name in the script.

## Headline numbers (for quick reference)

| Estimator | σ_AMSR-E | σ_MODIS | σ_buoy | N |
|-----------|---------:|--------:|-------:|--:|
| Iterative-3σ (headline) | 0.374 | 0.270 | 0.243 | 2,892,670 |
| Unclipped | 0.471 | 0.312 | 0.235 | 2,959,813 |
| MAD-based | 0.363 | 0.269 | 0.169 | 2,959,813 |
| Gentemann 2014 (L3) | 0.28 | 0.38 | 0.20 | 178,353 |

Bootstrap 95% CIs currently reported as **width ≲ 0.002 °C** (Section 6.5 / 7.1).
Correlated-error bias at r_AM = 0.2: σ_AMSR-E −8%, σ_MODIS −14%, σ_buoy +18% (Section 6.6 / 7.6).

---

## ACTIVE THREAD — the bootstrap in Section 6.5

**This is the current agenda.** Peter wants a critical take on whether the Section 6.5
bootstrap is the right way to quantify uncertainty on the σ estimates for AMSR-E, MODIS, and
in-situ. Not yet discussed in depth; the points below are the open questions identified from
reading the manuscript, staged for that conversation — **not settled conclusions.**

**What 6.5 currently does:** resample the matchup table with replacement to its original
size N, recompute the three-way solution (Eq. `tc_solution`), repeat B = 1000, report the
[2.5, 97.5] percentile interval. Stratified analyses (year, month, spatial cell, cloud bin)
bootstrap independently within each stratum. Cites Efron & Tibshirani (1986) for the method
and Tsamalis (2022) for sample-size adequacy. The text is explicit that the interval
captures **sampling variability only**, not the systematic uncorrelated-error uncertainty.

**Open questions to work through:**

1. **Pseudo-replication / effective sample size.** The row-wise bootstrap treats ~2.9M
   matchups as independent draws. They almost certainly are not — SST fields and retrieval
   errors are spatially autocorrelated over scales well beyond the 25 km matchup radius,
   the same buoy is sampled repeatedly over time, and atmospheric error is shared across
   nearby matchups. If the effective sample size is far below N, an i.i.d. bootstrap will
   **understate** the true sampling uncertainty. The ≲ 0.002 °C CI width is a symptom worth
   scrutinizing. A **block / cluster bootstrap** (resample whole buoys, orbits, 2° cells, or
   months rather than individual rows) is the natural alternative to weigh.

2. **Is the CI even the dominant uncertainty?** The correlated-error bias in Section 6.6 is
   ~8–18% of the σ values — i.e. tens of milli-°C, one to two orders of magnitude larger
   than the reported bootstrap CI. Worth stating the relative magnitudes side by side so the
   narrow CI isn't read as "the σ values are known to ±0.001 °C."

3. **Choice of interval.** Percentile intervals are fine for near-symmetric large-N
   estimators, but σ_buoy shows non-Gaussian / sub-population structure (the MAD-vs-iterative
   gap, 0.169 vs 0.243). If the buoy bootstrap distribution is skewed, a bias-corrected
   (BCa) interval could matter there. Probably negligible for the satellite σ.

4. **Negative-variance resamples.** Triple-collocation can yield negative σ² estimates,
   especially in small strata (sparse spatial cells, tail cloud-edge bins) or under strong
   shared error. Does any resample produce σ² < 0, and if so how is it handled? Relevant to
   the spatial (Fig. 6) and Hovmöller (Fig. 7) strata and to the CI whiskers in Fig. 3.

5. **Stratified-bootstrap reporting.** Text says N exceeds Tsamalis's floor "in every
   stratum reported" — worth having the per-stratum counts on hand to back that up,
   especially for the sparsest 2°×2° cells (masked below 100 matchups) and the 8-invalid
   cloud bin.

**Suggested first move for the discussion:** decide what quantity the interval is meant to
represent (sampling noise of the estimator vs. total uncertainty on the physical σ), then
judge the current i.i.d. bootstrap against that goal — the independence assumption (item 1)
and the relative-magnitude framing (item 2) are the highest-leverage points.

---

## Other open threads (lower priority)

- **Estimating r_AM** (the AMSR-E–MODIS error cross-correlation) is flagged in the paper as
  the natural next step, via a fourth independent SST source (Pathfinder L2, AVHRR/3, or
  reanalysis) — i.e. a four-way collocation. This is the route to a genuinely two-sided
  uncertainty on the satellite σ, and it interacts with the bootstrap discussion (systematic
  vs sampling uncertainty).
- **Prose cleanup:** prune commented-out alternates and resolve `\sout{}` fragments before
  submission.
- **Journal metadata / author affiliations** to finalize at submission.
