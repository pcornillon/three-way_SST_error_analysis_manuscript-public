# HANDOFF — orbit-position dependence of the AMSR-E − MODIS bias

Written 2026-07-22 at the end of a long session, right before a `/clear`, so the next
session can pick up with full context. **Read `CLAUDE.md` and `TASKS.md` first** (this is
**Task #6**), then this file.

## Where we are

We are investigating whether the AMSR-E − MODIS SST difference depends on **position in the
orbit** (across-track scan position and along-track/latitude), and what that does to the
three-way (triple-collocation) σ estimates.

### What we found so far (Task #5, `Matlab/orbit_diff_position_map.m`)

- Averaging `A − M` over **all pixels of 100 random 2004 orbits** (the FULL-ORBIT fields from
  the `.mat` archive, **pre-clip**) shows a clear **across-track (scan-position) bias
  gradient** from one side of the scan to the other, plus along-track/latitude structure.
- The asymmetry is **strongest on the ascending pass, ~70°S–10°S**.
- **Ascending = DAY.** Aqua is an afternoon satellite (ascending-node crossing ~13:30 local),
  so the ascending pass is daytime (~1:30 PM) and descending is night (~1:30 AM). The
  asymmetric region is the southern, **daytime** part of the orbit → points toward a
  **solar/thermal** cause (residual diurnal warming, cool-skin, sun-glint geometry across
  scan, MODIS solar-geometry atmospheric correction). Confirm empirically via the matchup
  local-solar-time column.

### Why it matters (the key result, from §6.3 Eq. tc_solution)

With `σ_A² = ½(V_AM + V_AB − V_MB)`: if one instrument carries a deterministic across-track
bias `b(x)` on top of its random error, the algebra gives

- `σ_A²(est) = σ_A² + Var(b)`  ← inflated by the **full** bias variance
- `σ_M²(est) = σ_M²`,  `σ_B²(est) = σ_B²`  ← **unchanged**

So a scan-angle bias inflates **only the σ of the instrument that carries it**, by `Var(b)`
over the sampled scan positions — a *systematic* error mislabeled as *random*. This is exactly
the flavor of **Task #2** (concern that the bootstrap σ uncertainties are too small; the
bootstrap captures sampling noise, not this).

## The pivot (what to do now)

Move from the full-orbit pre-clip fields to the **fully filtered matchup table** — the one
that yields the **headline** σ values — because that is what actually drives the three-way
estimates. The three-way uses matchups, and the **diurnal-warming filter removes day + wind
< 6 m/s**, i.e. much of the ascending/day pass — so the asymmetry's *impact on σ* depends on
whether it survives in the filtered matchups.

### Data

- **`~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_filtered.parquet`** (214 MB) — fully
  filtered (filter cascade + iterative 3σ clip → headline, N ≈ 2.89 M). **USE THIS.**
- `matchups_preclip.parquet` (219 MB) — pre-clip (used for the tail/skew work, Tasks #3/#4/#7).
- `matchups_combined.parquet` (951 MB) — Task #1 output (all years, non-NaN rows).
- **Generated `.mat` caches/outputs** live in `~/Dropbox/Data/MODIS_L2/three-way-analysis/`
  (moved out of the repo 2026-07-23; `Claude_diagnostic_analyses/**/*.mat` is `.gitignore`d).
  The scripts default their output `.mat` there via
  `fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis')`.
- Columns (verify with `parquetinfo`/`parquetread` in MATLAB; from the pre-clip scripts):
  `l2eqa_col` (across-track, 0-based, ~232 wide), `l2eqa_row` (along-track, 0-based, ~4027),
  `l2eqa_lat`, `l2eqa_lon`, `l2eqa_amsre_sst` (= A), `conv_modis_sst_cs` (= M, cool-skin
  corrected convolved MODIS), the buoy SST column (verify name — Task #1 spec calls it
  `buoy_sst`), `year`, `orbit_name`, and a local-solar-time / wind column for day/night.

### First step (Task #6.1)

**A NEW binned script** (matchups are sparse points, so this is NOT the dense-field
`orbit_diff_position_map.m`). Put it in
`Claude_diagnostic_analyses/orbit_position_dependence/Matlab/` (e.g.
`matchup_orbit_position_map.m`). Read `matchups_filtered.parquet`, bin the matchups by
**across-track column × along-track (or nadir latitude)**, and map the **mean `A−M`, `A−B`,
`M−B`, and matchup count** per bin. Overlay/report the across-track sampling histogram (do the
matchups even sample the asymmetric scan positions?). Keep the along-track-vertical /
latitude-labelled presentation from Task #5 where it makes sense.

Then Task #6 steps 2–4 (attribution, σ impact, seasonal control) per `TASKS.md`.

## Conventions for the new session

- **Keep a transcript** in this folder: start `TRANSCRIPT_<YYYYMMDD_HHMMSS>.md` (get the time
  from `date`), one `P##` entry per prompt, mirroring the previous session's transcript
  (`Claude_diagnostic_analyses/skewed_AMSR-E_MODIS_differences/TRANSCRIPT_20260721_144115.md`)
  — that file also documents the token/cost setup.
- Follow the **`TASKS.md` Status convention**; set Task #6 to `doing`, and update as you go.
- **Governing principle** (from `TASKS.md`): propose structural changes (esp. any manuscript
  edits) for approval; never change reported numbers/σ; don't fabricate.
- Background infra already active: two Stop hooks (`~/Dropbox/claude/claude-usage-log.sh`,
  `claude-prose-log.sh`) auto-log token usage and a prose transcript per session; MATLAB is
  run by Peter (Claude writes scripts, Peter runs them); the RSS orbit archive is an SMB share
  that drops when idle (remount if `.mat` lookups fail).

## Deferred

- **Task #7**: >3σ `A−M` outliers cluster near **AMSR-E NaN regions**, not MODIS clouds — revisit.
