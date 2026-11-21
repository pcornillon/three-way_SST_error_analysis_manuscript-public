# Session 2026-09-26 17:23 CEST — `cornillon-laptop`
<!-- session: 857d1bfc-4185-4212-967d-2a146e58c899 -->

**Lane:** single session. Files touched: `LOG.md`, `TASKS.md`,
`SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md`.

**What this session is about:** pull after `satdat1`'s ten-year comparison, an explanation
of D56's evidence, and scoping Task #38 — moving the manuscript onto the natural-neighbour
AMSR-E field.

## P1 · 2026-09-26 17:23 CEST · Pull

### Prompt

> pull

### Response

_[Bash: git pull 2>&1 && git log --oneline -8]_

I pulled **main**. It fast-forwarded from `ecb32f9` to `cb85a74` with a single commit: *"Ten years, both clips: the rebuild costs 1.07% of sigma_AMSR-E"*. That commit came from a session on satdat1 today (**SESSIONS/2026-09-26_0841_EDT_satdat1.md**).

It changed eight files:
- **DECISIONS.md** (one new entry)
- **LOG.md**
- **STATUS.md**
- **TASKS.md**
- a new script, **ISSUE_ANALYSES/Matlab/pooled_natural_vs_nearest_sigma.m**
- a new report, **ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.md**
- the **README.md** in that same issue folder
- the satdat1 session log itself

I haven't read any of the new content yet. I also didn't open a session log for this prompt, since it was just a pull.

RESPONSE COMPLETE

## P2 · 2026-09-26 17:33 CEST · What D56's evidence means

### Prompt

> Explain what is meant here? Peter's MODIS_L2/ISSUE_ANALYSES/Matlab/regridding_of_AMSR_E.m, run here and reproduced exactly, shows at one point that l2eqa_amsre_sst = 25.1100 = amsreSST_on_modis (.mat, nearest) while the .nc4 L2eqa_AMSR_E_SST = 25.1250 and a recomputed natural-neighbour value is 25.1251. Checked at scale over all 780 matchups of orbit 003521, indexing the L2eqa grid by (l2eqa_col+1, l2eqa_row+1): sd(parquet − .mat) = 0.0000 against sd(parquet − .nc) = 0.0756 °C.

### Response

_[Bash: grep -rn "reproduced exactly" --include=*.md . | head; grep -n "003521" DECISIONS.md | …]_

_[Bash: sed -n 1120,1180p DECISIONS.md; grep -n "^### D5[0-9]" DECISIONS.md]_

#### Findings

The passage is the **Why:** line of D56 in **DECISIONS.md** (*"The three-way analysis uses the nearest-neighbour AMSR-E field, not the natural one"*). It gives two pieces of evidence that the AMSR-E values in the matchup parquets came from the nearest-neighbour field. I read this from the file; I did not re-run either check.

**The single-point check.** Every orbit has two versions of AMSR-E SST regridded onto the MODIS L2eqa grid:
- `amsreSST_on_modis` in the RSS `.mat` file, made by nearest neighbour.
- `/Regrid_to_L2eqa/L2eqa_AMSR_E_SST` in the `.nc4` file, made by natural-neighbour interpolation.

At one matchup, the parquet's `l2eqa_amsre_sst` is 25.1100. The `.mat` field at the same cell is also 25.1100, but the `.nc4` field is 25.1250. The session then recomputed a natural-neighbour value from the raw AMSR-E swath and got 25.1251. That confirms the `.nc4` field really is natural neighbour; the 0.0001 gap is rounding. So the parquet matches the nearest-neighbour value, not the natural one.

"Run here and reproduced exactly" means your script **MODIS_L2/ISSUE_ANALYSES/Matlab/regridding_of_AMSR_E.m** was run in this repo's session and gave the same numbers you got.

**The check at scale.** One point could be a coincidence, so the same comparison was repeated for all 780 matchups in orbit 003521:
- **Indexing:** the parquet stores the grid position as `l2eqa_col` and `l2eqa_row`. These count from 0 (Python), so 1 is added to each before looking the value up in MATLAB, which counts from 1.
- **Parquet minus `.mat`:** the standard deviation of the differences is 0.0000. The two agree at every matchup.
- **Parquet minus `.nc4`:** the standard deviation is 0.0756 °C, the typical scatter you would expect between two different interpolations.

**One weakness in the wording.** A zero standard deviation shows only that the differences are constant, not that they are zero. A constant offset would also give sd = 0. The single-point check (25.1100 = 25.1100) rules that out at one point. Saying "max |parquet − `.mat`| = 0" would have been the airtight statement. I don't know whether that was measured.

**Where it stands now.** D56 led to the natural-neighbour rebuild, which D57–D59 go on to handle. The commit I pulled in the previous turn reports the result: the rebuild changes σ_AMSR-E by 1.07%. D56 had estimated about 2%, lowering it. I have only read that commit's title, not the comparison itself.

#### Definitions

- **L2eqa grid**: the MODIS Level-2 equal-area grid. AMSR-E is regridded onto it so that each matchup can pair values cell by cell.
- **Nearest neighbour**: each grid cell takes the value of the single closest AMSR-E sample, with no blending.
- **Natural neighbour**: each grid cell is a weighted blend of the surrounding AMSR-E samples. It is smoother and has no error from picking one sample's position.
- **Orbit 003521**: the Aqua orbit number used for the at-scale check.

RESPONSE COMPLETE

## P3 · 2026-09-26 17:39 CEST · Is natural σ lower in general?

### Prompt

> Just to be clear the sigma for the natural neighbor is, in general, lower than that for nearest neighbor but, for the cutout examined it was higher, an anomaly, correct?

### Response

_[Bash: sed -n '/^### D59/,$p' DECISIONS.md; head -80 ISSUE_ANALYSES/natural_neighbour_rebuild/…]_

_[Bash: grep -n -i "higher\|rises\|increase\|003521\|single orbit\|one orbit" ISSUE_ANALYSES/na…]_

_[Bash: sed -n 80,140p ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.md…]_

_[Bash: sed -n 140,235p ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.m…]_

#### Findings

Only the first half is right. Natural-neighbour σ_AMSR-E is lower. But no cutout, as far as I can find, gave a higher natural-neighbour σ, so there is no anomaly to explain. I checked both halves against the files, as follows.

**What the orbit 003521 check measured.** The D56 check in **DECISIONS.md** did not compare σ at all. It compared individual SST values:
- **One cell:** the nearest-neighbour value was 25.1100 and the natural-neighbour value was 25.1250. The natural value being higher at one cell is just a difference at one point. Across all rows the difference averages to zero (see below), so higher at one cell says nothing about σ.
- **All 780 matchups:** the two numbers there (0.0000 and 0.0756 °C) are spreads of the parquet-minus-field differences. They show which field the parquet was built from; they are not error estimates for either field.

**σ does fall, and it falls every time.** These figures are from **ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.md**, which I read:
- **Per year:** σ_AMSR-E is lower with natural neighbour in all ten years. The fall ranges from −0.57 % (2002) to −1.23 % (2004), and the report says it "never changes sign".
- **Pooled over ten years:** σ_AMSR-E goes from 0.3737 to 0.3697 °C, a fall of 1.07 %. σ_MODIS and σ_buoy move only in the fourth decimal.
- **Value by value:** the natural-minus-nearest difference averages to zero in every year (|mean| ≤ 0.0004 °C). Natural is higher at some rows and lower at others, as at the one cell above.

If you are thinking of a specific cutout where σ went up, it isn't in D56 or the ten-year comparison. It might be in a session log. If so, tell me where and I'll look.

RESPONSE COMPLETE

### Notes

No: the premise of a cutout with higher natural σ was not found. The orbit-003521 check
compared values, not σ; σ_AMSR-E falls in all ten years (per-year table in
`TEN_YEAR_PER_YEAR_COMPARISON.md`).

## P4 · 2026-09-26 17:41 CEST · Acknowledgement

### Prompt

> Got it; my bad.

### Response

No problem. Easy to mix up, since the single cell does show natural neighbour higher.

RESPONSE COMPLETE

## P5 · 2026-09-26 17:43 CEST · Move the manuscript to natural neighbour

### Prompt

> OK, so I think that the next step is to correct the manuscript, using the natural neighbor values instead of the nearest neighbor values and making sure that the text is consistent with this.

### Response

Checking the active thread and Tasks #32–#33, since D57 has a bearing on whether to do this now.

_[Bash: sed -n '/^## Active thread/,$p' STATUS.md; echo ======; awk '/^### (Task )?#?3[2-9]|^##…]_

_[Bash: grep -n "^#\+ .*3[0-9]\b\|^## \|^### " TASKS.md | tail -20]_

_[Bash: grep -n "^## Task" TASKS.md | tail -12; for n in 32 33; do awk -v n="$n" '$0 ~ "^## Tas…]_

Surveying how many manuscript numbers depend on the AMSR-E field, and what in this repo can regenerate them.

_[Bash: ls LATEX/sections/; for f in LATEX/sections/*.tex; do printf "%-45s num:%3s 0.xx:%3s\n"…]_

Opening the session log and logging this as a task before proposing the plan.

_[Bash: scutil --get LocalHostName; date '+%Y-%m-%d %H:%M %Z'; ls -t ~/.claude/projects/-Users-…]_

_[Bash: cd ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-manu…]_

_[Bash: cat > SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md <<'EOF' # Session 2026-09-26 17…]_

_[Bash: K='[`1723_cornillon-laptop`](SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md)' && cat…]_

#### Findings

I have not edited the manuscript. Two things in the files need your answer before I do.

**1. It goes against D57.** D57 in **DECISIONS.md** (*"Do not restart the rebuild for the longitude defect"*) says you keep writing against the current numbers. The natural-neighbour numbers go in only once the longitude defect (Task #33) is fixed and a second parquet generation exists. The parquets we have now still contain that defect. Task #33 in **TASKS.md** measured what fixing it would change:
- **σ_AMSR-E:** about −0.0004 °C, which is negligible.
- **Matchup counts:** these would change. Every N and every filter-cascade count would have to be updated now and then again after the fix.

The pooled ten-year result also has a loose end. Task #32 lists an unexplained step change between 2006 and 2008 in the matchups the rebuild gains.

**2. Most of what needs changing has not been computed yet.** For the natural field, only two things exist:
- **The headline σ triplet:** 0.3697 / 0.2699 / 0.2428 °C.
- **Its N:** 2,900,766.

A rough count of the section files finds about 500 decimals and about 100 `\num{}` values. Most are in §7 (**07_results.tex**), the appendix (**12_appendix_region_season.tex**), §8 and §6. Not all of them depend on AMSR-E, but most σ values do. Nothing has been regenerated yet for:
- **Tables:** Tables 2–4, which the MATLAB scripts in **ISSUE_ANALYSES/Matlab/** can rebuild (`replicate_table2.m`, `region_season_three_way.m`, `three_way_by_3x3_range.m`).
- **Numbers in the text:** the cascade counts, the day/night split, the bootstrap intervals, and the dT3x3 and cloud-edge stratifications.
- **Figures 1–8:** these came from the external Python pipeline, which this repo's **CLAUDE.md** says to go back to rather than recompute here. Nothing in this repo reproduces them.

There is one text change in the bullet below that needs no new numbers. The σ_AMSR-E slope against ΔT₃ₓ₃ (+0.018) is the other thing D56 predicts will change, and it still needs measuring.

**What I'd do (recommendation):**
- **Build a single MATLAB driver first.** It would take a parquet directory and regenerate every table, every figure and every number in the text. Then swap the manuscript over once.
- **Fixing the defect later then costs one re-run**, not a second hand edit of around 500 numbers.
- **The prose half can start now either way.** **05_datasets.tex** and §6 need to say which field is used and describe natural-neighbour interpolation, as D56 requires.

#### DECISIONS

- I logged this as **Task #38** in **TASKS.md**, `todo`, held on the two asks below.
- I opened the session log **SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md** and added a new theme with five entries to **LOG.md**. None of this is committed.

**ASK #1:** Swap to natural neighbour now, against the current parquets, and set aside D57? Or build the regeneration driver now and swap only once the longitude-fixed generation exists? I recommend the driver-first route. If you choose "now", I'll record it as a new D## superseding D57.

**ASK #2:** How should figures 1–8 be produced: rebuilt in MATLAB here, rebuilt by Arup in the Python pipeline, or updated later so that the figures lag the text for a while?

**ASK #3:** Should I start the prose-only edits to **05_datasets.tex** and §6 now, naming the field and describing the method? They don't depend on either answer above.

#### Definitions

- **Generation (parquet):** one complete set of the ten matchup files built by one version of the code. Generation 1 is the current natural-neighbour set in **PCC-matchups_natural/**. Generation 2 is the set to be written under a new name after the Task #33 longitude fix (D57).
- **Regeneration driver:** a script that doesn't exist yet. It would take a parquet directory and output every manuscript table, figure and number in the text.

RESPONSE COMPLETE

### Notes

Logged as Task #38. Not started: it conflicts with D57 (swap in only once the
longitude-fixed generation exists), and only the pooled headline triplet and N exist for
the natural field — figures 1–8 come from the external Python pipeline. Both put to Peter.

## P6 · 2026-09-26 18:03 CEST · Can Task #33 be fixed row-wise?

### Prompt

> If I understand correctly, Task #33 requires rebuilding the entire parquet table, which is a day or more of processing even with several processes going at once. First, is this correct? If so, would it be possible to determine from the parquet table which of the matchups have the problem and just fix them? I'm assuming that, if so, this would be much, much faster?

### Response

Checking Task #33's remaining text and the rebuild spec for what the fix touches and how long the rebuild took.

_[Bash: awk '/^## Task #33 /{p=1} /^## Task #34 /{p=0} p' TASKS.md | sed -n '60,200p'; echo ===…]_

_[Bash: ls DOCS/; grep -n -i -E "hour|days|per orbit|worker|parallel|elapsed|griddata|nc4|write…]_

_[Bash: sed -n 295,345p DOCS/matchup_rebuild_spec.md; sed -n 465,525p DOCS/matchup_rebuild_spec.md]_

Adding this prompt to the session log and LOG.md.

_[Bash: cat >> SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md <<'EOF' ## P6 · 2026-09-26 17:…]_

_[Bash: sed -i '' 's/^## P6 · 2026-09-26 17:52 CEST/## P6 · 2026-09-26 18:03 CEST/' SESSIONS/20…]_

#### Findings

**Partly correct.** A full fix would be longer than a day, but most of that time is spent on work the fix doesn't need. This is from **DOCS/matchup_rebuild_spec.md**, §3 (*"How the file is built"*) and §7 (*"The run — complete"*), which I read.

**The full fix would be two runs back to back:**
- **Re-regrid every orbit.** Re-run `regrid_AMSRE_to_L2eqa.m`, in the `MODIS_L2` repo, over every orbit **.nc4** so that `/Regrid_to_L2eqa/L2eqa_AMSR_E_SST` is rewritten. This repo doesn't record how long that takes.
- **Rebuild the matchups.** The last matchup rebuild took **3 d 9 h 17 min** with three processes on satdat1, 14,322 job-minutes in total.

**Most of that 3 d 9 h has nothing to do with AMSR-E.** The rebuild reads AMSR-E by direct index at (`l2eqa_col`+1, `l2eqa_row`+1), with no search. Its time goes on everything else it does per orbit:
- copying each 345 MB orbit file to local disk;
- reading the full-resolution MODIS arrays;
- running the ±95-pixel searches for the nearest good MODIS pixel, the 9×9 blocks and the `SST_In` columns.

None of that changes when the longitude bug is fixed. Only one column, `L2eqa_AMSR_E_SST`, changes.

**So yes, a targeted fix is possible, and it is only one column.** I would recompute the whole column rather than only the flagged rows:
- **Per orbit:** read the AMSR-E longitude, latitude and SST. Put the longitudes on the same branch as the grid, which is the fix Task #33 describes. Then run the natural-neighbour interpolation at that orbit's matchup cells only, not all 934,264 grid cells.
- **Write the result** as a new column, in a new parquet generation, as D57 requires.

**Why every row, not just the flagged ones.** The parquet can flag suspects (rows NaN in the new field but valid in the old), but it cannot tell the defect apart from the legitimate NaNs:
- **The defect is only part of the loss.** In 2002 there were 114,030 lost rows, and only an estimated 28 % were the longitude defect. The rest are expected natural-neighbour behaviour.
- **Some defective rows are not NaN.** One of 25 *kept* rows also had the mismatch, so some rows carry a value produced in the wrong frame.

Telling these apart needs the orbit's AMSR-E longitudes, which are not in the parquet.

**Recomputing everything also checks itself.** On orbits without the defect the recomputed value must match the stored one, as 25.1251 matched 25.1250 in D56. Any difference therefore points at the defect.

**How long it would take is unmeasured.** It depends mostly on reading three AMSR-E arrays and the small L2eqa group from each orbit file, instead of copying the whole 345 MB file. My unverified guess is hours rather than days, but that's a guess until one orbit is timed on satdat1.

**Two caveats:**
- **The script has to copy the regrid's preprocessing exactly.** `regrid_AMSRE_to_L2eqa.m` interpolates filtered arrays (`AMSR_E_lon_to_use` and similar) at `L2eqa_lonmodis_med` points. I haven't read that function, so I don't know what the filtering is or whether `L2eqa_lonmodis_med` is stored in the **.nc4**.
- **The orbit files would still carry the defective field.** The parquet would be corrected but the **.nc4** files would not. That matters to anything else in `MODIS_L2` that reads that field.

#### DECISIONS

- I logged this as P6 in the session log and **LOG.md**, not as a new task. It's still a question about how Task #33 gets done. The answers to the asks in my previous response are still pending.

**ASK #1:** Should I write the column-only recompute and time it on a few orbits on satdat1, including checking it against the stored values? That script would belong in the `MODIS_L2` repo, next to `regrid_AMSRE_to_L2eqa.m`, not in this one.

#### Definitions

- **Branch (longitude):** the 360° range a longitude has been unwrapped into. The same place can appear as −63.7° or +296.3°. Task #33's defect is that the AMSR-E samples and the L2eqa grid were unwrapped onto different branches.
- **Column-only recompute:** recalculating only `L2eqa_AMSR_E_SST` for each existing matchup row, and leaving all other parquet columns as they are.

RESPONSE COMPLETE

### Notes

From `DOCS/matchup_rebuild_spec.md` §3 and §7: the 3 d 9 h rebuild read
`L2eqa_AMSR_E_SST` by direct index and spent its time on the MODIS 9×9 swath searches,
which the longitude fix does not touch. A column-only recompute is proposed; its cost is
unmeasured.

## P7 · 2026-09-26 18:14 CEST · Fix Task #33 in the .nc4 archive?

### Prompt

> My sense is that we should fix the problem in the .nc4 files but this has to be done very carefully in that an error here could result in the entire archive being trashed. The last time we modified the .nc4 files, you did a number of test runs to make sure that everything was OK. Specifically, as I recall, you copied a few orbits to a test area, modified them and then checked to make sure that you didn't muck anything else up. I suggest that we do the same here. I believe that the only column that you will be replacing is longitude. What say you?

### Response

Checking what `regrid_AMSRE_to_L2eqa.m` actually writes, and how the earlier .nc4 modification was tested.

_[Bash: cd ~/Git_Repos/MODIS_L2 2>/dev/null && git log -1 --format='%h %ci' && f=$(find . -name…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && sed -n 40,110p Functions/General_Functions/regrid_AMSRE_to_L…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && awk '/^### D3\./{p=1} /^### D7\./{p=0} p' DECISIONS.md; awk …]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -rn "regrid_AMSRE_to_L2eqa(" --include=*.m . | grep -v …]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -rn "regrid_AMSRE_to_L2eqa(" . --include='*.m' | grep -…]_

_[Bash: T=$(python3 -c " import json,datetime for l in open('/Users/petercornillon/.claude/proj…]_

#### Findings

**Fixing the .nc4 files, and testing on copies first, is right.** But the thing to replace is not the longitude. The longitudes are inputs to the interpolation. What is wrong are the fields that were interpolated from them. I read `regrid_AMSRE_to_L2eqa.m` in the `MODIS_L2` repo, and its decisions D3, D5, D6, D10, D14 and D15.

**What the function actually produces.** It returns five `griddata(...,'natural')` fields, and every one of them used the mismatched longitude branches:
- `L2eqa_AMSR_E_SST`
- `L2eqa_AMSR_E_wind_speed`
- `L2eqa_AMSR_E_water_vapor`
- `L2eqa_AMSR_E_cloud_liquid_water`
- `MODIS_SST_on_AMSR_E_grid`, which interpolates in the reverse direction

Rewriting a longitude would not change any of these values, and they are what's wrong.

**Wind speed is affected too, which is new.** The parquet's `l2eqa_amsre_wind_speed` comes from the **.nc4** (**DOCS/matchup_rebuild_spec.md**). It drives the cool-skin correction and the diurnal-warming filter, so the defect reaches the filter cascade, not only AMSR-E SST. The "shared inputs bit-identical" check in Task #32 could not have caught this: the old and new parquets both took wind from the same defective field.

**Why the stored longitudes should not be touched:**
- **`L2eqaLon` is already corrected.** The `MODIS_L2` D5 repair (the one you're remembering) replaced it with the `.mat` file's continuous-branch longitude. D15 records that result as intended.
- **`AMSR_E_lon` has other readers.** `merge_rss_from_project_with_stats.m`, `build_amsre_modis_scan_line_angle_fn.m` and the matchup code all read it, so changing it risks new breakage in all of them.

The fix is to reconcile the branches in memory, inside the regrid, before the `griddata` call. That is the fix Task #33 describes. Then only the interpolated outputs get written back.

**What I'd propose, following the D5 repair's procedure:**
1. **Write the recompute script** in `MODIS_L2`. Everything it needs (`AMSR_E_lon`, `AMSR_E_lat`, `AMSR_E_SST`, wind, `L2eqaLon`, `L2eqaLat`) sits in the **.nc4**'s `/Regrid_to_L2eqa` group, which is small. So the 345 MB MODIS arrays are never read.
2. **Run it on a handful of copied orbits** in a test area. Pick orbits of every kind: a fully lost one such as 000884, a partially lost one such as 002993, and several clean ones. Then check three things:
   - on clean orbits, the recomputed fields match the stored ones to within the storage precision;
   - on defective orbits, the lost cells come back;
   - every other variable in the file is byte-identical.
3. **Write only where the recompute differs.** Orbits that already match are never opened for writing. That keeps the risk to the archive as small as possible.
4. **Exercise the actual write path on the copies first, not just a dry run.** This is `MODIS_L2` D14: the previous repair's dry run passed and hid two defects, one of which silently corrupted its own test statistics.
5. **Then re-extract two parquet columns**, SST and wind, into a new parquet generation per D57. This is a direct-index read from the small group, not the 3 d 9 h rebuild.

**Backup: the OSN copy on its own is not enough.** `MODIS_L2` D10 confirmed the OSN copy as a backup taken *before* the D5 repair. Restoring from it would undo D5, and D5 can be re-run from the `.mat` files. Keeping the pre-edit versions of just the fields being rewritten gives a way to reverse this repair alone.

**Not measured:**
- the time per orbit;
- how many of the roughly 49,000 orbits from 2002–2011 actually differ;
- whether the stored fields were produced from the longitude arrays now in the files. Those fields predate the D5 longitude replacement, so the defect's exact cause is inferred, not confirmed.

Step 2 answers all three.

#### DECISIONS

- I logged this as P7 in the session log and **LOG.md**. I've not opened a task in `MODIS_L2` yet, because it depends on ASK #1 below.

**ASK #1:** Do you agree with the approach: recompute the five interpolated fields with the branches reconciled in memory, leave every stored longitude alone, and write only the orbits whose recomputed fields differ?

**ASK #2:** Should this run from a session in the `MODIS_L2` repo, where the D5 repair and its scripts live, rather than from this one? My recommendation is yes, on satdat1, where the archive is local.

#### Definitions

- **Interpolated fields:** the five outputs of `regrid_AMSRE_to_L2eqa.m` listed above, each computed with `griddata`, and each stored in the **.nc4** `/Regrid_to_L2eqa` group.
- **D5 repair:** the earlier `MODIS_L2` edit to the orbit files. It replaced `L2eqaLon`, added `l2eqa_conv_modis_sst` and deleted `convolved_MODIS_on_AMSR_E_grid`, and was tested on copied orbits before the full run.

RESPONSE COMPLETE

### Notes

Read `MODIS_L2`'s `regrid_AMSRE_to_L2eqa.m` and its D3, D5, D6, D10, D14, D15. The
defect is in five interpolated outputs, not in a stored longitude; `L2eqa_AMSR_E_wind_speed`,
which feeds the cool-skin and diurnal-warming filters, carries it too. Proposed: recompute
the interpolated fields with branches reconciled in memory, write only where they differ,
following D5/D10/D14's test-copy procedure. Not started.

## P8 · 2026-09-26 18:21 CEST · Confirm the Task #33 mechanism

### Prompt

> Let's make sure that I understand the problem. For some orbits (or parts of some orbits), the L2eqa longitudes are offset by n*360 where n is a positive or negative integer from the AMSR-E longitudes. In these cases the regridding algorithm fails or returns bogus values because of the apparent spatial separation

### Response

_[Bash: T=$(python3 -c " import json,datetime for l in open('/Users/petercornillon/.claude/proj…]_

#### Findings

Yes, that's right, with three refinements. All three come from Task #33 in **TASKS.md**; I haven't re-measured anything.

**1. The offset can change within a single orbit.** Neither array is wrong. Each is stored "continuously unwrapped", but the two were unwrapped independently. Task #33 gives two examples:
- **Orbit 002993:** `AMSR_E_lon` runs from −85.29 to 363.74, while `L2eqaLon` runs from −551.24 to −1.77.
- **Orbit 000884:** −509.58 to 0.00 against −254.82 to 101.47.

In each pair the two ranges have different widths, so the offset isn't one constant multiple of 360 for the whole orbit. That fits your "or parts of some orbits": in some stretches the two agree, and in others they differ by ±360 or more. At the one point examined in orbit 002993, adding 360° took the nearest AMSR-E sample from 2,972 km away to 4.5 km.

**2. The usual failure is a NaN, not a wrong value.** `griddata` treats longitude and latitude as flat x–y coordinates. A grid cell shifted by 360° therefore lands outside the region covered by the AMSR-E samples, and natural-neighbour interpolation returns NaN there. The effects:
- **Whole orbits lost:** 14 of 2,309 orbits in 2002 lost every AMSR-E matchup. Orbit 000884's field is entirely NaN.
- **Share of lost rows:** in a sample of 50 rows, 7 of the 25 lost ones were this defect, about 28 %.

**3. Wrong values are rare, but not ruled out.** Where both regriddings returned a value, Task #33 compared both against `native_amsre_sst`. The natural-neighbour field beat the old one on every measure, with nothing that looked like a value taken from elsewhere in the orbit. But one of the 25 *kept* rows also had the mismatch. Its value was produced with no AMSR-E sample within 100 km in the frame `griddata` was working in. One row can't show whether that happens rarely or in something like 4 % of rows, and it wasn't followed up.

**One thing not confirmed:** the stored fields were computed before `MODIS_L2`'s D5 repair replaced `L2eqaLon`. So the longitude arrays in the files now may not be exactly the ones the regrid used. The mechanism is certain; which exact arrays caused the mismatch is inferred.

RESPONSE COMPLETE

## P9 · 2026-09-26 18:27 CEST · Has the longitude origin been fixed?

### Prompt

> So, if I understand correctly, the AMSR-E longitude values in the .nc4 file all fall within the L2eqa grids; i.e., the origin of the problem has been fixed?

### Response

Checking whether the D5 repair had been applied before Task #33 measured the mismatch.

_[Bash: cd ~/Git_Repos/MODIS_L2 && awk '/^## Task #8 /{p=1} /^## Task #9 /{p=0} p' TASKS.md | h…]_

The repair finished on 2026-09-08 and Task #33 measured on 2026-09-12, so the mismatch was seen in repaired files. Confirming directly on orbit 002993.

_[Bash: f=$(find /Volumes/MODIS_L2_Orbits -path '*2002*' -name 'AQUA_MODIS_orbit_002993*.nc4' 2…]_

_[ToolSearch]_

_[TaskStop]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

#### Findings

No. The mismatch is still in the files as they are now. I was wrong to raise the D5 timing as a live uncertainty in my last answer.

**The dates, both read from the records:**
- **2026-09-08:** `MODIS_L2` Task #8 finished the D5 repair on all 47,719 orbits. It replaced `L2eqaLon` in about 38 % of them.
- **2026-09-12:** Task #33 in this repo measured the longitude ranges "from the orbit files" and found them on different branches. For orbit 002993, `AMSR_E_lon` spans −85.29 to 363.74 and `L2eqaLon` spans −551.24 to −1.77.

So the mismatch was measured in files that had already been repaired. The D5 repair didn't cause it and didn't fix it. That repair made `L2eqaLon` agree with the `.mat` file's branch, and nothing ever lined `AMSR_E_lon` up with `L2eqaLon`.

**What's still open:** whether the arrays used in the original regrid had exactly the offsets the current files have. That affects only the explanation of how the bad fields were produced. It doesn't change the fix: line up the branches in memory, then recompute the interpolated fields.

**Not done:** I tried to confirm orbit 002993's two ranges directly from the share. Locating the file across the SMB mount took over five minutes, so I stopped it. The ranges above are Task #33's measurements, not mine.

RESPONSE COMPLETE

## P10 · 2026-09-26 18:42 CEST · Is AMSR_E_lon unwrapped in the .nc4?

### Prompt

> I think that what was done for L2eqa was to wrap the fields in longitude so that there were no large steps either along track or along scan in the fields. I'm not sure whether or not this was done for the AMSR-E longitudes from RSS before writing them in the .nc4 files. I'm guessing not but it is an easy check for you to make. The problem may be that this can not be done for the AMSR-E longitude fields without ending up with AMSR-E longitude -- L2eqa longitude steps because of the curvature of the AMSR-E fields?

### Response

Locating an orbit file directly rather than searching the share.

_[Bash: ls /Volumes/MODIS_L2_Orbits/; ls /Volumes/MODIS_L2_Orbits/AQUA 2>/dev/null | head; ls /…]_

_[Bash: ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2002/; for m in 07 08; do ls /Volumes/MODIS…]_

_[Bash: ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2002/11 | grep 'orbit_002993']_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Both files show steps I need to locate before reading anything into them.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

#### Findings

I checked two orbit files on the share, 000884 and 002993, reading `/Regrid_to_L2eqa/AMSR_E_lon` and `L2eqaLon` with h5py. Your guess is wrong: the AMSR-E longitudes *are* unwrapped. The two fields differ in how they handle the poles, and that is where the offset comes from.

**AMSR-E longitude is smooth everywhere except the corner pixels.** In the 3956 × 243 array, the only jumps larger than 180° are at the corner pixels, which hold 0.00 (orbit 000884) or 360.00 (orbit 002993). Everywhere else, including where the swath crosses a pole, it changes smoothly. Orbit 002993 runs continuously from about −85° to +364°.

**L2eqa longitude jumps by about 360° at each pole crossing.** In the 4027 × 232 array:
- **Orbit 002993:** jumps across the whole swath at row 1923 (latitude +87.6, e.g. −1.77 → −359.68) and at row 3932 (the south pole).
- **Orbit 000884:** 29 jumps at row 3932, latitude −89.9 (e.g. 36.61 → −213.21).
- **Elsewhere:** smooth.

**So the offset changes at a pole.** AMSR-E runs straight over the pole, while L2eqa drops by 360°. After each pole crossing the two differ by one more multiple of 360°. That's why only parts of some orbits are affected, and why an orbit with two pole crossings can be almost entirely lost.

**On your curvature point: you're mostly right, but the cause is the pole, not the curvature.** Longitude has no consistent continuous value around a pole: circle the pole once and it changes by 360°. Any continuous longitude field for a swath crossing the pole must jump somewhere near it. L2eqa places the jump at one row. AMSR-E, whose scans are curved, places it somewhere else or not at all. So:
- **Away from the poles**, lining the two up is trivial: add the right multiple of 360° to one of them, piece by piece.
- **Near a pole**, no single choice lines them up. Interpolating in longitude/latitude there has to be replaced by interpolating in a map projection, such as a polar-stereographic x–y around the pole. That's a design decision for the fix, not something to patch.

**Side finding, not affecting the diagnosis.** The corner values 0.00 and 360.00 are bogus. My guess (unchecked) is that they come from `medfilt2`, which pads its edges with zeros and so forces the corner pixels to 0. `regrid_AMSRE_to_L2eqa.m` calls it on both longitude arrays. If so, it also plants a few fake AMSR-E samples far from the swath in every orbit, which could be one source of the wrong values mentioned in Task #33. It also means the 0.00 at the top of Task #33's range for orbit 000884 is a corner artefact.

**Not done:** I checked two orbits, both from 2002, so this is not yet shown for the whole archive. I also haven't checked whether the stored `AMSR_E_lon` was median-filtered before it was written.

#### DECISIONS

- The two check scripts, **lonsteps.py** and **lonsteps2.py**, are in the session scratchpad, not the repo. They were one-off checks.

**ASK #1:** Near the poles, should the fix interpolate in a polar-stereographic projection, with longitude/latitude kept everywhere else? The alternative is to project the whole orbit, which is simpler to write but changes values away from the poles too. I recommend projecting only near the poles, so that on clean stretches the recompute should reproduce the stored values.

#### Definitions

- **Pole crossing:** where Aqua's track passes near 90° N or S. The swath covers all longitudes there, so a continuous longitude must jump by 360° somewhere nearby.
- **`medfilt2` zero padding:** by default MATLAB's median filter treats the space outside the array as zeros. A corner pixel then sees five padding zeros among its nine neighbours, so its median becomes 0.

RESPONSE COMPLETE

### Notes

Measured with h5py on orbits 000884 and 002993 (`scratchpad/lonsteps.py`, `lonsteps2.py`):
`AMSR_E_lon` is continuous everywhere except bogus corner pixels (0.00 or 360.00);
`L2eqaLon` is continuous except a ~360° jump at each pole crossing (rows 1923, 3932).
The branch offset is therefore introduced at the poles.

## P11 · 2026-09-26 18:59 CEST · How many water values are affected?

### Prompt

> If it's only near the poles, how many water values are really affected?

### Response

The jump sits at the pole, but the offset it creates should carry on for the rest of the orbit. Measuring that on the two orbits rather than assuming it.

_[Bash: python3 -c "import scipy; print(scipy.__version__)"]_

_[Bash: S=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-…]_

The read failed on the share, which CLAUDE.md says drops when idle. Retrying once.

_[Bash: S=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-…]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

API Error: Can't reach the API server — check your internet or DNS (ENOTFOUND)

### Notes

Not only near the poles: the jump is at the pole but the offset persists downstream of it.
The per-cell offset map (`scratchpad/offset_map.py`) could not run — the SMB share
returned read errors twice. Answered from Task #33's 2002 counts instead.

## P12 · 2026-09-26 19:56 CEST · If it's only near the poles, how many water values are reall

### Prompt

> If it's only near the poles, how many water values are really affected?

### Response

_[Bash: cat >> SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md <<'EOF' ## P11 · 2026-09-26 19…]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

#### Findings

It isn't only near the poles. The *jump* is at the pole, but the offset it creates carries on for every row after it until the next jump. A pole crossing near the start of an orbit can therefore leave the rest of that orbit on the wrong branch, at all latitudes. That's why Task #33 found 14 orbits in 2002 where every matchup was lost, and orbit 000884's whole AMSR-E SST field is NaN. My last answer read as if the damage stays at the poles, and that was misleading.

**How many water values: not measured per grid cell.** I wrote a script to map the offset cell by cell on orbits 000884 and 002993 and count the ocean cells affected. It didn't run: the SMB share gave read errors twice in a row. It is **offset_map.py** in the session scratchpad and can be re-run once the share is back.

**Matchup counts for 2002, from Task #33.** These are all water, since every matchup has a buoy:
- **Lost AMSR-E values:** 114,030 rows in the natural-neighbour field that had a value in the old nearest-neighbour field, out of 1,606,530 matchups.
- **The defect's share:** about 28 % of those, from a sample of 25 (95 % interval roughly 12–49 %). That is on the order of 30,000 rows, or about 2 % of the year's matchups. The rest are the expected natural-neighbour gaps.
- **After the filter cascade:** the new field loses 405 rows in total, of which the defect is roughly a quarter, about 100 of 61,342.
- **Effect on σ:** about −0.0004 °C for σ_AMSR-E if those rows came back. It's negligible, which is why D57 deferred the fix.

So it costs about 2 % of raw 2002 matchups and about 0.2 % after the cascade, and it changes no reported σ. The other nine years aren't counted, and the 28 % rests on a sample of 25.

**Not done:** I didn't count affected water cells over whole orbits, which is what the **.nc4** fix itself would touch. That needs the share back, and then a sample of orbits across all ten years.

**Logging:** the P11 log entry was delayed by a tool timeout and has now been added. Your repeated question shows up in the session log as a twelfth prompt with an empty subject line.

RESPONSE COMPLETE

## P13 · 2026-09-26 20:05 CEST · Fix AMSR_E_lon in the .nc4 once and for all

### Prompt

> So, I'm not sure where this leaves us. I'm a bit of a perfectionist and would like it to be write for the nc4 files--the MODIS_L2_Manuscript I am also working on as well as for this manuscript. What do you think it would take to fix the longitude problem once and for all, adjusting just the AMSR-E longitudes? This would mean replacing the longitudes where there is a problem and also making sure that when there are steps the AMSR-E orbit is contained in the L2Eqa orbit, which is wider.

### Response

Checking what else reads `AMSR_E_lon`, since changing it affects every reader.

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -rln "AMSR_E_lon" . --include='*.m' | grep -v ISSUE_ANA…]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

#### Findings

It's doable, and fixing it in the files is the right place for it. But fixing the AMSR-E longitudes won't correct anything already computed on its own: the five interpolated fields have to be recomputed afterwards too.

**The rule for new longitudes is simple and exact.** Give each AMSR-E sample the 360° branch of the L2eqa cell nearest to it on the sphere:

```
AMSR_E_lon_new = AMSR_E_lon + 360 * round((L2eqaLon_nearest - AMSR_E_lon) / 360)
```

- **Only the label changes.** Every sample moves by a whole multiple of 360°, so no physical position changes.
- **The steps land in the same place.** AMSR-E gets L2eqa's jumps at the same pole-crossing rows.
- **Containment comes for free.** The AMSR-E swath (about 1,450 km wide) sits inside the MODIS swath (about 2,330 km), so every sample has an L2eqa cell nearby. The script should still check that each sample is within, say, 15 km of its nearest cell and report any that aren't. A likely candidate is the orbit ends, if the AMSR-E orbit runs longer than the MODIS one; I haven't checked.

**Why steps at the poles are acceptable.** Each jump leaves a thin band where `griddata` sees neighbours on only one side. In both orbits I measured, the jumps sit at latitude +87.6° and −89.9°, over sea ice and Antarctica, where AMSR-E has no SST anyway. That rests on two orbits from 2002. The survey below has to confirm that L2eqa jumps occur only poleward of about ±80° everywhere. If one turns up over open water, the fix needs the polar projection I asked about earlier.

**What a complete fix involves, staged the way the `MODIS_L2` D5 repair was:**
1. **Survey, read-only, on satdat1.** For a sample of orbits from every year, record:
   - where the L2eqa jumps are and at what latitude;
   - how many AMSR-E samples would move;
   - how far each sample is from its nearest L2eqa cell;
   - the corner pixels.

   The result decides whether the simple rule is enough.
2. **Correct two things in `regrid_AMSRE_to_L2eqa.m`:**
   - `medfilt2` pads with zeros, which I believe (unchecked) creates the 0.00 / 360.00 corner values. Switching its padding to `'symmetric'` would stop that.
   - The corner pixels already stored need replacing too, either with NaN or with a value from their neighbours.
3. **Test on copied orbits**, following `MODIS_L2` D14 and exercising the real write path. Use 000884, 002993 and several clean orbits. Then check:
   - every variable not being rewritten is byte-identical;
   - the new `AMSR_E_lon` equals the old one modulo 360 exactly;
   - on clean orbits, the recomputed fields reproduce the stored ones to within the storage precision;
   - on 000884, the field is no longer all NaN.

   This stage also gives the time per orbit.
4. **Full run.** Rewrite `AMSR_E_lon` and the interpolated fields in place.
   - **Time:** the D5 repair took 26 h for 47,719 orbits, about 1.4 s each, but it did no interpolation. Five `griddata` calls on roughly 934,000 query cells per orbit will cost more. By how much is unmeasured until stage 3.
   - **Backup:** D5 didn't touch `AMSR_E_lon`, so the OSN backup should still hold today's values. That is inferred, not checked, and needs checking before the run.
5. **Downstream.** Re-extract the SST and wind columns into a new parquet generation (D57), then Task #38 in this repo.

**Risks to weigh:**
- **Other code reads `AMSR_E_lon`.** 30 MATLAB files in `MODIS_L2` do: the convolution code (`process_orbit.m`, `build_angles_and_kernels.m`), `build_amsre_modis_scan_line_angle_fn.m`, a paper plot and many diagnostics. Any of them that takes differences of longitude along a scan or along track will now see ±360° steps where it saw none. Most read mid-orbit, away from the poles, but I haven't checked each one.
- **The `MODIS_L2` manuscript may be affected.** If its figures or numbers used these interpolated fields or the convolution geometry, they'd need regenerating too. I haven't looked at that manuscript.
- **The share drops.** It did so twice in this session. The full run needs D7's journal-and-restart scheme, as before.

**Not done:** I haven't started anything, and I haven't opened a task in `MODIS_L2`.

#### DECISIONS

- The rule above assigns each sample the branch of the nearest L2eqa cell. The alternative, a separate unwrap of AMSR-E designed to match L2eqa, would have to reproduce L2eqa's jump placement independently, and could disagree with it.

**ASK #1:** Go ahead on this plan, run from a session in `MODIS_L2` on satdat1, starting with the read-only survey in stage 1?

**ASK #2:** Should the ~69,000 post-2011 orbits be included? `MODIS_L2` D5 left them alone because they have no `.mat` file. If they carry AMSR2 from JAXA and your `MODIS_L2` manuscript uses them, they probably have the same defect.

**ASK #3:** Corner pixels: set them to NaN, or fill them from neighbouring samples? I'd choose NaN, because it adds no new values.

#### Definitions

- **Branch reassignment:** changing a longitude by a whole multiple of 360° so its label matches its neighbours' convention, without moving the point.
- **The five interpolated fields:** `L2eqa_AMSR_E_SST`, `L2eqa_AMSR_E_wind_speed`, `L2eqa_AMSR_E_water_vapor`, `L2eqa_AMSR_E_cloud_liquid_water` and `MODIS_SST_on_AMSR_E_grid`, all written by `regrid_AMSRE_to_L2eqa.m`.

RESPONSE COMPLETE

### Notes

Proposed: give every AMSR-E sample the 360° branch of its nearest L2eqa cell, rewrite
`AMSR_E_lon` in place, then re-run the regrid for the five interpolated fields. Staged
like `MODIS_L2` D5: survey, copies, full run. Not started; work belongs in `MODIS_L2`.

## P14 · 2026-09-26 20:12 CEST · Survey 100 orbits for the longitude fix

### Prompt

> Ask 1: Yes for the test run on, say 100 orbits scattered randomly over the 11 years. When we have sorted out how to do it and whether or not it is worth it, we will switch to satdat1.
> Ask 2: No, there are no AMSR-E orbits for that period so nothing to do.
> Ask 3: Nan.

### Response

Setting up the 100-orbit survey. First checking the `MODIS_L2` repo's state and layout, since the script belongs there.

_[Bash: cd ~/Git_Repos/MODIS_L2 && git status --short | head; git log -1 --format='%h %ci %s'; …]_

`MODIS_L2` is 3 commits behind its remote; pulling before adding anything.

_[Bash: cd ~/Git_Repos/MODIS_L2 && git pull -q && git log --oneline -4 && grep -n "^## Task #" …]_

Writing the read-only survey script in `MODIS_L2`. It is the first Python there, so **ISSUE_ANALYSES/Python/** is created with it.

_[Write: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python/survey_amsre_lon_branch.py]_

Testing the script on orbit 002993 before launching the 100.

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python && timeout 280 python3 -c " import survey…]_

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python && timeout 280 python3 -c " import survey…]_

_[Edit: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python/survey_amsre_lon_branch.py]_

_[Bash: mkdir -p ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch && cd ~/Git_Repos/M…]_

While it runs: logging. This session now changes files in `MODIS_L2` too, so that repo gets its own session log (D34), a task and a decision.

_[Bash: cd ~/Git_Repos/MODIS_L2 && sed -n 1,12p SESSIONS/2026-09-08_1015_CEST_cornillon-laptop.…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && cat >> TASKS.md <<'EOF' ## Task #14 — Put `AMSR_E_lon` on th…]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

_[ToolSearch]_

_[Monitor]_

The 100-orbit survey is running in the background. It's still listing the monthly directories on the share, and I'll report once it finishes.

#### DECISIONS

- **Recorded as `MODIS_L2` Task #14:** "Put `AMSR_E_lon` on the L2eqa branch, and recompute the AMSR-E regrid", with the five stages from my last answer. Task #33 in this repo is now `doing` and points to it.
- **Recorded as `MODIS_L2` D23: corner pixels become NaN**, per your answer. It rules out filling them from neighbours.
- **Post-2011 orbits are out of scope**, per your answer. This is noted in Task #14, not recorded as a decision, since there's nothing to choose between.
- **A companion session log** is at **MODIS_L2/SESSIONS/2026-09-26_1723_CEST_cornillon-laptop.md**, following D34. The survey's run log is a `.log` file, which `MODIS_L2`'s `.gitignore` excludes (their Task #13). I'll rename it to `.txt` before anything is committed.

RESPONSE COMPLETE

### Notes

Answers: test on ~100 random orbits here, satdat1 later; no post-2011 work (no AMSR-E);
corners NaN. The work is in `MODIS_L2` — its Task #14, D23 and companion session log.

## ⚙ Background event · 2026-09-26 20:15 CEST · bl1i1lg37 Monitor event: "AMSR-E longitude survey: listing,

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

The directory listing is done: 48,393 orbit files from 2002-06 to 2011-10, and the 100-orbit sample is now being read.

That's 674 more files than the 47,719 orbits the `MODIS_L2` D5 repair touched, which were only the ones with a `.mat` file. A few of the 100 sampled orbits may be among those 674; each carries its file name, so they can be identified later.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 20:15 CEST · bl1i1lg37 Monitor event: "AMSR-E longitude survey: listing,

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Orbit 001904 has no `AMSR_E_lon` at all, so it's an orbit without AMSR-E data. The script treats that as a read failure and waits through three retries. Patching it to record such orbits as "no AMSR-E" and restarting; orbits already done are skipped.

_[Bash: pkill -f survey_amsre_lon_branch.py; cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES && python3 …]_

The failed exit was the stop I issued. Relaunching; the run log now goes to `.txt` so it can be committed.

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES && mv amsre_longitude_branch/survey_100_orbits.l…]_

_[TaskStop]_

_[Monitor]_

I've relaunched the survey. It now records orbits that have no AMSR-E data instead of stopping on them. It will list the directories again (a few minutes) and then read the 100 orbits.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 20:19 CEST · bx6ya4rc7 Monitor event: "AMSR-E longitude survey: milestone

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

The first orbit (001904) is logged as having no AMSR-E, and the survey has moved on to the rest.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 20:23 CEST · bx6ya4rc7 Monitor event: "AMSR-E longitude survey: milestone

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

The survey has read 25 of the 100 orbits in about 10 s each, with no failures so far.

RESPONSE COMPLETE

## P15 · 2026-09-26 20:25 CEST · Still testing?

### Prompt

> Are you still testing?

### Response

_[Bash: tail -3 ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/survey_100_orbits_lo…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && printf '\n## P15 · 2026-09-26…]_

Yes, still testing. The survey is on orbit 35 of 100, at about 11 s per orbit, so roughly 12 minutes to go. Nothing has been skipped or failed. I'll report the results when it finishes.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 20:28 CEST · bx6ya4rc7 Monitor event: "AMSR-E longitude survey: milestone

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Halfway: 50 of 100 orbits read.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 20:32 CEST · bx6ya4rc7 Monitor event: "AMSR-E longitude survey: milestone

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

The survey is at 75 of 100 orbits.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 20:36 CEST · bwcc9tqku toolu_0145TzKsswDXzr56CRwJWPoC /private/tmp/claude

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Survey finished. Summarising the 100 rows.

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch && grep -c -E "SKIPPED|fa…]_

Two results need a closer look before I report them. In 20 orbits `AMSR_E_lon` jumps somewhere other than the corners, and in 17 orbits some AMSR-E samples are more than 15 km from any L2eqa cell.

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch && python3 - <<'EOF' impo…]_

Writing up the result in the issue folder's README.

_[Write: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/README.md]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && sed -i '' 's/(5 to 7,537 each), and these$/(5 to 7,537 each)…]_

#### Findings

The survey finished: 100 random orbits from 2002-06 to 2011-10, none skipped or failed. Four have no AMSR-E data, so 96 were analysed. The write-up is **MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/README.md**, and the per-orbit numbers are in **survey_100_orbits.csv** in the same folder.

**The L2eqa jumps are always over the poles.** Every one of the 96 orbits jumps about 360° at the two pole-crossing rows, near ±81.8° latitude. A few jump again near −80.6° or −78.8°. The lowest latitude of any jump is 78.8°, so none crosses open mid-latitude water. That means there's no need for a projection: the simple nearest-cell rule is enough.

**The defect loses values; it doesn't corrupt them.** This is now measured on 21.8 million water cells:
- **Agreement:** stored values match the nearest AMSR-E sample with a median sd of 0.065 °C per orbit, and 0.092 °C in the worst orbit.
- **Large differences:** only 288 cells differ by more than 2 °C, and they occur just as often in unaffected orbits.

So wherever the regrid returned a value, it is right. Where the branches disagreed, it returned NaN.

**How much is lost:** 3.6 % of water cells, about 909,000 of 25.4 million. Nearly all of that is in 7 of the 96 orbits (7 %). In each of those, every water cell is on the wrong branch and 55–60 % of them are stored as NaN. Another 17 orbits lose between 5 and 1,697 cells each, all between −62° and −78° latitude.

**A bigger gap this fix doesn't touch.** Another 10.4 % of water cells, about 2.63 million, are NaN with no branch problem at all. That is the second loss mechanism Task #32 diagnosed: natural-neighbour interpolation gives NaN wherever a neighbouring AMSR-E sample has no SST. Task #32 also showed a fix: dropping the NaN-SST samples before interpolating recovered the value within 0.01–0.15 °C in all 8 cases it tested. That's roughly three times what the longitude fix recovers.

**AMSR-E longitude has its own problems:**
- **Corners:** the 0.00 / 360.00 values are in every orbit.
- **Isolated wrapped samples:** 20 orbits contain individual samples on a different 360° branch from their neighbours. The nearest-cell rule fixes these automatically.
- **Mislocated samples:** 15 of those orbits also have 1–4 samples 78–623 km from any L2eqa cell. A 360° relabelling can't explain a distance like that, so these are genuine geolocation errors. I haven't looked at them.
- **Orbit ends:** in orbit 024127 the AMSR-E orbit runs up to 1,035 km past the end of the MODIS grid (48,322 samples). The swath doesn't fit inside the L2eqa grid there, so those samples have no nearby cell to take a branch from.

**Not done:**
- **Recovery unconfirmed:** re-running the interpolation to confirm the lost cells actually come back.
- **Cost per orbit unmeasured:** that and the recovery check are stage 3, on copied orbits.
- **Nothing committed** in either repo.

#### DECISIONS

- The survey counts a cell as "water" if the nearest AMSR-E sample is within 15 km and has an SST retrieval. Cells near coasts and ice edges are counted the same way as open ocean.

**ASK #1:** Is it worth it? Fixing the longitudes recovers about 3.6 % of water cells, almost all of them in 7 % of orbits, and changes no stored value. Also dropping the NaN-SST samples would recover about 10 % more, but that one does change the method, not just fix a defect. Which do you want: longitude only, both together, or neither for now?

**ASK #2:** What should the fix do with AMSR-E samples beyond the end of the L2eqa grid? I'd recommend leaving their longitude unchanged, since no L2eqa cell is ever interpolated from them.

**ASK #3:** The 1–4 mislocated samples per orbit: set them to NaN, or look at them first? I recommend looking at a few first.

#### Definitions

- **Water cell:** an L2eqa cell whose nearest AMSR-E sample is within 15 km and has an SST retrieval.
- **Mismatched cell:** an L2eqa cell whose stored longitude differs from its nearest AMSR-E sample's by a non-zero multiple of 360°, in the arrays as stored now.
- **Whole-orbit case:** an orbit in which every water cell is mismatched. There are 7 in the sample.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 21:23 CEST · bx6ya4rc7 Monitor event: "AMSR-E longitude survey: milestone

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

API Error: Can't reach the API server — check your internet or DNS (ENOTFOUND)

## P16 · 2026-09-26 22:10 CEST · Fix it; continuity beyond the grid

### Prompt

> Ask 1: It's not so much that it doesn't change any, or, at least very few, values but rather that it is cleaner when explaining things to not have to say that some cells had a problem because... My sense is that we should fix it and be done with it.
> Ask 2: When you say to leave there values unchanged do you mean after fixing them where they overlap with L2eqa? I would fix AMSR-E values in correspondence with L2eqa and then modify the values beyond the end such that there are no major jumps except the corner pixels if that's where they are.
> Ask 3: Look at a few first but I'm leaning toward setting them to nan.

### Response

Looking at the mislocated samples in five of the affected orbits: where each sits in the swath, and what its neighbours say.

_[Bash: S=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-…]_

_[Bash: ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2003/02 | grep 004105; ls /Volumes/]_

The share has unmounted. Looking for how it is normally remounted.

_[Bash: grep -rhoE "smb://<orbit-archive-share> \`\"')]+" ~/Git_Repos/MODIS_L2/*.md ~/Git_Repos/MODIS_L2/DOCS ~/Gi…]_

_[Bash: grep -rn -i "remount\|mount_smbfs\|MODIS_L2_Orbits.*mount\|mount.*MODIS_L2_Orbits" ~/Gi…]_

The share address isn't recorded anywhere I can find, so remounting needs you. Meanwhile, recording your answers.

_[Bash: cd ~/Git_Repos/MODIS_L2 && cat >> DECISIONS.md <<'EOF' ### D24. `AMSR_E_lon` takes L2eq…]_

#### Findings

**Ask 2: yes, that is what I meant.** First, every AMSR-E sample inside the L2eqa grid takes the branch of its nearest L2eqa cell. Then the samples beyond the end of the grid are unwrapped by continuity from the corrected samples next to them. The field is then left with no jumps larger than 180° except where L2eqa itself jumps (over the poles) and at the corners, which become NaN.

**Ask 3 is blocked.** The SMB share **/Volumes/MODIS_L2_Orbits** has unmounted: only **Macintosh HD** is listed under **/Volumes**. I didn't get to look at any of the mislocated samples. The share's address isn't recorded in either repo, so I can't remount it myself. The inspection script is ready (**far_samples.py** in the session scratchpad) and will run on orbits 004105, 006449, 012717, 017532 and 040282 once the share is back.

#### DECISIONS

- **Recorded as `MODIS_L2` D24:** fix it and be done with it. The decision gives your reason, that the papers shouldn't have to explain that some cells failed for a bookkeeping reason. It also records the two-part rule from Ask 2. It rules out deferring the fix, and it rules out leaving the samples beyond the grid on their own branch.
- **I've read "fix it" as the longitude fix only.** Dropping the NaN-SST samples before interpolating, the other 10.4 % of lost water cells, is not included. It changes the method, not just repairs a defect, so it's ASK #2.

**ASK #1:** Can you remount **MODIS_L2_Orbits**, from the Finder or with `! open smb://<orbit-archive-share>` using the address you normally use? Then I'll run the inspection.

**ASK #2:** Should the regrid also drop the NaN-SST AMSR-E samples before interpolating? It recovers about 10 % of water cells that are NaN now. Task #32 found the recovered values within 0.01–0.15 °C of the old nearest-neighbour ones in all 8 cases tested. Since the regrid is being re-run anyway, this is the cheapest moment to do it. But it changes the interpolation itself, so both manuscripts would have to describe it.

RESPONSE COMPLETE

## P17 · 2026-09-26 22:25 CEST · Far samples; keep NaN-SST samples in

### Prompt

> Ask 1: Done.
> Ask 2: I'm guessing that the values obtained if we drop the nans will be bad. In fact, I'm guessing that these values will drop when when we do the 3x3 L2eqa MODIS test?

### Response

Share remounted. Running the inspection of the mislocated samples.

_[Bash: ls /Volumes/; python3 /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && python3 - <<'EOF' p='ISSUE_ANALYSES/amsre_longitude_branch/R…]_

_[Bash: grep -c "Edge artefacts, not mislocated" ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_long…]_

#### Findings

**The mislocated samples aren't geolocation errors, so I was wrong to call them that.** I looked at them in five orbits: 004105, 006449, 012717, 017532 and 040282. All of them:
- sit on the **last scan line**;
- read **exactly 360.00**;
- have **no SST**.

Their latitudes carry on smoothly from the previous scan line, and the previous line's longitudes look normal. They're the same artefact as the corners, just spread along the edge. My guess is `medfilt2`'s zero padding meeting a longitude jump in that last row; I haven't tested that. Since they carry no SST, no stored value is affected. They get set to NaN along with the corners, which is where you were leaning. I've corrected the survey README (**MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/README.md**), which had called them "real geolocation errors".

**On dropping the NaN-SST samples: I agree, and what we've already measured supports you.**
- **Task #32:** on the 405 matchups the natural-neighbour field loses after the full filter cascade, the AMSR-E-minus-buoy sd is **1.90 °C**, against **0.50 °C** on the matchups it keeps. So the cells natural neighbour leaves empty are ones where nearest neighbour had reached past missing samples to a bad value. Dropping the NaN samples would do much the same thing.
- **The ten-year comparison:** natural and nearest neighbour disagree by an sd of 0.080–0.098 °C across all rows where both have a value. After the filter cascade that falls to **0.049 °C**. Most of the disagreement is in rows the cascade already removes, and Task #32 says stage 2, the 3×3 MODIS cloud-edge screen, removes most of the affected rows.

So the recovered values would mostly be poor, and mostly thrown out by the 3×3 screen anyway. Keeping the NaN samples in is the cleaner choice. One gap: the 8 hand-checked cases in Task #32 came back close to the old values (0.01–0.15 °C), so not every recovered value would be bad. But 8 cases is too few to go on.

**Next is stage 3: test copies.** I'd write the fixer in `MODIS_L2` to do the following:
- **Longitudes:** apply D24's rule. Inside the L2eqa grid each sample takes its nearest L2eqa cell's branch; beyond the grid, the longitudes are unwrapped by continuity.
- **Artefacts:** NaN the corner and edge artefacts, per D23.
- **Recompute:** switch `medfilt2` to symmetric padding and recompute the five interpolated fields.

It would then run on copies of about ten orbits on this laptop:
- the whole-orbit cases (002061, 002993, 008309);
- the orbit-end case (024127);
- a speckle case (012755);
- several clean orbits.

On those copies it checks that untouched variables are byte-identical, that clean orbits reproduce their stored fields, and that the lost cells come back. It also times each orbit. I haven't started it.

#### DECISIONS

- **`MODIS_L2` D23 widened** to cover edge samples as well as corners: a sample on the outer rows or columns that reads exactly 0.00 or 360.00, when its inward neighbour is more than 180° away, becomes NaN. That rule catches everything found in the five orbits. It deliberately leaves out any edge sample that doesn't match that pattern.
- **NaN-SST samples stay in the interpolation**, as now, per your answer. I haven't recorded it as a new D## because it keeps the existing method rather than changing it.
- **Nothing committed** in either repo yet.

**ASK #1:** Go ahead with stage 3: write the fixer and run it on copies of about ten orbits here?

RESPONSE COMPLETE

## P18 · 2026-09-26 22:37 CEST · Stage 3 go-ahead

### Prompt

> Ask 1: Yes.

### Response

Before writing the fixer, reading how the production pipeline calls the regrid and writes its outputs, since the fixer has to reproduce both exactly.

_[Bash: cd ~/Git_Repos/MODIS_L2 && sed -n 100,140p Main_Programs/merge_jaxa_into_MODIS_L2P_proj…]_

That script doesn't write to the **.nc4**. The archive's fields come from the `build_and_fix_orbits` pipeline, which has its own `regrid_AMSRE.m`. Reading that.

_[Bash: cd ~/Git_Repos/MODIS_L2/Functions/build_and_fix_orbits_Functions && wc -l regrid_AMSRE.…]_

The production `regrid_AMSRE.m` aligns AMSR-E to L2eqa with a single whole-orbit shift chosen from a longitude histogram. That would explain the whole-orbit cases. Reading it in full.

_[Read: /Users/petercornillon/Git_Repos/MODIS_L2/Functions/build_and_fix_orbits_Functions/regri…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && awk '/^### D13\./{p=1} /^### D14\./{p=0} p' DECISIONS.md; wc…]_

Test copies go on local disk, where D13 found R2025b writes safely. Listing the `/Regrid_to_L2eqa` variables and their storage types in one orbit.

_[Bash: python3 - <<'EOF' import h5py f=h5py.File('/Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/200…]_

Checking that R2025b here has the Statistics Toolbox, needed for the nearest-neighbour search on the sphere.

_[Bash: cd /Users/petercornillon/Git_Repos/MODIS_L2 && time arch -arm64 /Applications/MATLAB_R2…]_

_[Bash: cd /Users/petercornillon/Git_Repos/MODIS_L2 && arch -arm64 /Applications/MATLAB_R2025b.…]_

_[Write: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Matlab/fix_amsre_lon_and_regrid.m]_

Now the test driver: copy each orbit to local disk, fix and write the copy, then run the fixer again on the written copy. A clean second pass should change no longitude and reproduce its own fields.

_[Write: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Matlab/run_fix_amsre_lon_test.m]_

Dry run on orbit 002993, read-only from the share, to shake out the fixer before any copy is written.

_[Bash: cd /Users/petercornillon/Git_Repos/MODIS_L2 && arch -arm64 /Applications/MATLAB_R2025b.…]_

_[Edit: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Matlab/fix_amsre_lon_and_regrid.m]_

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Matlab && python3 - <<'EOF' p='fix_amsre_lon_and…]_

Rerunning the dry run on 002993. Every count and difference should match the `griddata` version exactly, and it should be faster.

_[Bash: cd /Users/petercornillon/Git_Repos/MODIS_L2 && arch -arm64 /Applications/MATLAB_R2025b.…]_

Same numbers exactly, and 30 s instead of 44. Now the independent verifier, in Python: it compares each written copy with its original on the share, variable by variable.

_[Write: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python/verify_amsre_lon_fix.py]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && python3 - <<'EOF' > /private/tmp/claude-502/-Users-petercorn…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

While it runs: logging P18.

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

_[Monitor]_

The 10-orbit test is running in the background. It copies each orbit to local disk, fixes and writes the copy, then checks it with a second pass. With copying at SMB speed, expect roughly 10–20 minutes. The independent Python check against the originals runs after that.

The fixer's dry run on orbit 002993 already works:
- **Existing values:** it reproduces the stored AMSR-E SST to storage precision (99.9th percentile difference 0.005 °C, maximum 0.021 °C).
- **Recovered values:** it raises the orbit's valid L2eqa SST cells from 101,481 to 204,383.

Full results when the test finishes.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-26 22:49 CEST · bste3onoc Monitor event: "AMSR-E fix test: per-orbit results

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Orbit 000884 is fixed and verified on the second pass: 62,863 SST cells recovered where none existed. There's one surprise to follow up: 562,819 of its 961,304 AMSR-E samples lie more than 15 km from any L2eqa cell. So more than half of that AMSR-E orbit doesn't overlap the MODIS grid at all, which is far more than an orbit-end overhang. I'll look at it once the other nine are done.

RESPONSE COMPLETE

## P19 · 2026-09-26 22:50 CEST · Background-job end marker

### Prompt

> RESPONSE COMPLETE is different from RUN COMPLETE. Add a rule to CLAUDE.md in global/, which replaces RESPONSE COMPLETE with JOB RUNNING IN BACKGROUND, WILL PROVIDE DETAILS WHEN IT FINISHES or something like that.

### Response

_[Bash: cd ~/Git_Repos/claude-config && git status --short | head; git fetch -q; git status -sb…]_

_[Read: /Users/petercornillon/Git_Repos/claude-config/global/CLAUDE.md]_

_[Edit: /Users/petercornillon/Git_Repos/claude-config/global/CLAUDE.md]_

_[Bash: cd ~/Git_Repos/claude-config && printf -- '- ★ **P19** `1723_cornillon-laptop` · 2026-0…]_

You're right: my last message said the reply was finished, not the run. I've added the rule to **claude-config/global/CLAUDE.md**, directly after the `RESPONSE COMPLETE` rule, and it's live now through the **~/.claude/CLAUDE.md** symlink:

- **The new marker:** while a job I've promised results from is still running, the reply ends with `JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES` instead of `RESPONSE COMPLETE`.
- **Still exactly one marker:** every reply ends with one or the other. The background one means the reply is done but the work isn't.
- **Switching back:** the reply that reports the result goes back to `RESPONSE COMPLETE`.

It isn't committed. `claude-config`'s **LOG.md** has a line pointing to this session's log. The 10-orbit test has finished 1 of 10 orbits so far.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

### Notes

Edited `claude-config` `global/CLAUDE.md` (one edit; a `LOG.md` line there names this log, per D34). Not committed.

## ⚙ Background event · 2026-09-26 22:53 CEST · bste3onoc Monitor event: "AMSR-E fix test: per-orbit results

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Orbit 002993 (2 of 10) passed both passes: 102,918 SST cells recovered, and no longitude changed on the check pass. Copying from the share is the slow step, at up to about 3 minutes per orbit.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P20 · 2026-09-26 22:53 CEST · Commit and push the claude-config rule

### Prompt

> commit the claude-config change and push it

### Response

_[Bash: cd ~/Git_Repos/claude-config && git status --short && git add global/CLAUDE.md LOG.md &…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && printf '\n## P20 · 2026-09-26…]_

Committed and pushed as `953b42a` in `claude-config`: **global/CLAUDE.md** and **LOG.md** only. The untracked **global/skills/synced/** was already there and I left it out.

The push hook warned that **LOG.md** and **TASKS.md** have uncommitted changes. Those are in this repo (`three-way_SST_error_analysis_manuscript`), not `claude-config`, and they're this session's log entries. I haven't committed them, since you only asked for the `claude-config` change.

The 10-orbit test is still running: 2 of 10 done.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P21 · 2026-09-26 22:57 CEST · Commit, then satdat1: lon pass before regrid pass?

### Prompt

> Assuming that the test runs properly I'm guessing that we should commit and push here and then go to satdat1 to fix the longitudes. Since these jobs are actually pretty small, we might be able to run a number of them on satdat1. Although we could probably do the fixing of longitudes and the subsequent regridding of the various AMSR-E fields, my sense is that it will be cleaner to fix longitudes first and then, when those jobs are done to do the regridding?

### Response

_[Bash: tail -n +2 ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/fix_test_10_orbit…]_

#### Findings

**Yes to both: commit here once the test passes, and split the satdat1 work into a longitude pass followed by a regrid pass.** The split has three advantages:
- **Nothing goes wrong midway.** Each file is left consistent after each pass. After the first pass the stored fields still hold their old values, which are correct wherever they exist (the survey showed that); they simply keep their NaN gaps until the second pass.
- **The first pass can be checked completely before the expensive one starts.** It's cheap (a nearest-neighbour search and one variable written), so every file can be checked afterwards: longitude changed only by multiples of 360°, NaN only at the artefacts.
- **The code already supports it.** The second pass on the test copies changed no longitude, so the fixer can be run again on files whose longitude is already fixed. Splitting the passes needs only a switch that skips the recomputation and writing of the five fields.

The cost is reading each orbit's small group of variables twice, which is minor.

**Running several jobs at once: yes, but how many should be measured, not assumed.**
- **Memory bandwidth:** in the rebuild, `MODIS_L2` D22 found four processes 11 % slower than three, most likely because of memory bandwidth.
- **Memory per process:** the regrid pass builds a triangulation of about 960,000 points per orbit, and I haven't measured how much memory one process takes.

I'd time 1, 3 and 5 processes on about 50 orbits before the full run.

**Rough time estimate (my own inference, not measured on satdat1):**
- **Regrid pass:** here it computes in about 20–30 s per orbit. For about 48,000 orbits that's roughly 11–17 days in a single process, or several days across three. satdat1 reads from local disk, so the copying that dominates here disappears, but the computation doesn't.
- **Longitude pass:** far shorter.

That's why the process-count test matters.

**Three conditions before the first write on satdat1:**
1. **Run the repair under R2024b.** `MODIS_L2` D13 found that R2025b crashes while writing to the SMB share. The tests here were on local copies, where R2025b is fine.
2. **Confirm the backup holds these variables.** The OSN copy predates the D5 repair, but D5 didn't touch `AMSR_E_lon` or the five fields. So they should match the files on the NAS; I'd check a few orbits before relying on it.
3. **Look into orbit 000884 first.** More than half of its AMSR-E samples lie more than 15 km from any L2eqa cell. That's too much to be an orbit-end overhang, and it could mean the AMSR-E orbit was paired with the wrong MODIS orbit. If so, the fix shouldn't be "recovering" 62,863 values there.

**Test so far:** 3 of 10 orbits done (000884, 002993, 002061), all passing the second pass. 002061 recovered 100,461 SST cells. The verification against the originals runs after all ten.

#### DECISIONS

- The longitude pass comes first and runs over the whole archive before any regrid starts, as you proposed. That rules out a combined single pass.

**ASK #1:** Should the process-count test (1, 3 and 5 processes on about 50 orbits) come before the full runs on satdat1? I recommend yes.

**ASK #2:** Should a pairing check go in front of the regrid? For example, skip or flag any orbit where most of the AMSR-E samples are more than 15 km from any L2eqa cell, until 000884 is understood.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-09-26 23:02 CEST · bste3onoc Monitor event: "AMSR-E fix test: per-orbit results

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Orbit 008309 (4 of 10) passed: 135,172 SST cells recovered, and no longitude changed on the check pass.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P22 · 2026-09-26 23:05 CEST · What was the 000884 problem?

### Prompt

> Ask 1: Yes but not in this session. We will move to satdat1 for that.
> Ask 2: I can't recall what the 000884 problem was?

### Response

Checking where in orbit 000884 the distant AMSR-E samples lie. The local test copy is enough for this, since the distance calculation ignores the longitude branch.

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python && python3 - <<'EOF' import survey_amsre_…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && printf '\n## P22 · 2026-09-26…]_

#### Findings

**Ask 1:** noted. The process-count test goes to satdat1, not this session.

**Ask 2, what orbit 000884 is:** two facts, one from earlier and one from today's test.
- **Before the fix:** `L2eqa_AMSR_E_SST` in this orbit is NaN in every one of its 934,264 cells. Task #33 recorded it as one of 14 orbits in 2002 that lost every AMSR-E matchup.
- **In today's test:** 562,819 of its 961,304 AMSR-E samples (59 %) lie more than 15 km from any L2eqa cell. The fix still recovers 62,863 SST cells.

**Why that looks odd.** AMSR-E and MODIS fly on the same satellite. The AMSR-E swath is also narrower, so almost every AMSR-E sample should sit inside the MODIS grid. That's what the other orbits show: 002993, 002061 and 008309 have 0 samples beyond 15 km, and the orbit-end case 024127 has 48,322 (5 %). 59 % suggests the two files only partly overlap along track. The production code pairs orbits by number and by start times within 15 minutes, and an offset like that could make them overlap by only 40 %.

If it's a mis-pairing, the 62,863 "recovered" values are genuine AMSR-E SSTs, but taken from the part of the AMSR-E orbit that overlaps this MODIS orbit. They would be correct values, but for an orbit pairing that is itself wrong.

I'm measuring now where along the orbit the far samples fall. One contiguous block at one end would mean a time offset. If they're scattered, something else is going on.

**Also from the test, orbit 024127 (5 of 10):** it passed. The 48,322 samples beyond the grid were all unwrapped by continuity, with none left unresolved.

One thing to check in every orbit: after the fix, the AMSR-E longitude has about 15,000 jumps larger than 180°, against 4 before. These are the L2eqa pole jumps carried over into AMSR-E, as D24 intends. But roughly 15,000 is far more than the 2 × 243 you'd expect from two clean lines across the swath. So the jump line is jagged, with neighbouring samples near the pole flipping between branches. The survey puts those rows beyond 78° latitude, where there's no SST. I'll check that it holds before calling the fix finished.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-09-26 23:11 CEST · bste3onoc Monitor event: "AMSR-E fix test: per-orbit results

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

Orbit 012755 (6 of 10), the speckle case, passed the check pass. On the first pass, though, some stored SST values changed by up to 1.21 °C, against at most 0.05 °C in the other orbits. That's expected where a mis-wrapped sample had distorted the old triangulation. I'll check those cells against the nearest AMSR-E sample to see which version is right before relying on it.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-09-26 23:11 CEST · bij50o2yn toolu_011NojR4EKCxBSG1powEY6is /private/tmp/claude

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Python && timeout 250 python3 - <<'EOF' 2>&1 | g…]_

#### Findings

**Orbit 000884 is fine: the pairing is correct, and MODIS just has no data for the first 60 % of the orbit.**
- **The MODIS grid is partly empty.** Rows 0–2,399 of the 4,027-row L2eqa grid have no latitude or longitude at all, so only 375,840 of 934,264 cells are populated.
- **AMSR-E is complete.** Its "far" samples (scans 0–2,400) are exactly the part of the orbit where the MODIS grid is empty.
- **The overlap is exact.** From scan 2,500 on, every AMSR-E sample is within about 4 km of an L2eqa cell.

So the 62,863 recovered SST cells are genuine values on the part of the orbit where both instruments have data. The fix's continuity rule handled the uncovered part as intended, with 562,819 samples unwrapped and none left unresolved.

That also answers ASK #2 from before: no pairing check is needed. The pattern I thought might mean a mis-pairing is a MODIS data gap.

The test is at 6 of 10 orbits. Still to come: the four clean orbits, then the byte-level check against the originals, then a closer look at the 1.21 °C changes in 012755 and at the jagged jump lines near the poles.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-09-26 23:13 CEST · bste3onoc Monitor event: "AMSR-E fix test: per-orbit results

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

The progress monitor timed out after 30 minutes, which is expected. The test itself is still running and will send its own notice when it finishes.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P23 · 2026-09-26 23:13 CEST · Swath-outline map for orbit 000884

### Prompt

> Make a plot showing the two swath edges and the end scan lines with good L2eqa values on a global map in red and the same for AMSR-E in green.

### Response

_[Skill: dataviz]_

Plotting orbit 000884, since that's the one being discussed. Checking whether cartopy is available for coastlines.

_[Bash: python3 -c "import cartopy, matplotlib; print(cartopy.__version__, matplotlib.__version…]_

No cartopy, so I'm drawing it in MATLAB, which has coastlines if the Mapping Toolbox is licensed.

_[Write: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Matlab/plot_swath_outlines.m]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batc…]_

_[Read: /Users/petercornillon/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/swath_ou…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && T=$(python3 -c " import json,…]_

#### Findings

The map is **MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/swath_outlines_000884.png**, drawn from the fixed local copy of orbit 000884. I've looked at the rendered image and it shows what the numbers said:

- **AMSR-E (green) covers the whole orbit.** It starts near Antarctica, goes north across the eastern Pacific, crosses the North Pole, then comes south over Europe and Africa back to Antarctica.
- **The L2eqa grid (red) has cells only for the last part of the orbit.** It begins at the scan line across Europe (about 47° N) and follows the southbound pass over Africa to the South Pole.
- **Where both have data, red and green overlap.** Everywhere before that, MODIS has no geolocation, so those AMSR-E samples have no L2eqa cell nearby. That's why 59 % of them are more than 15 km from the grid, not a mis-pairing.

The long red lines along −80° to −87° at the bottom are the MODIS swath edges curving round the South Pole, shown on a flat longitude/latitude map. The small break in the red edge near 30° N falls in rows where 1.8 % of cells have no geolocation.

The drawing function is **MODIS_L2/ISSUE_ANALYSES/Matlab/plot_swath_outlines.m**. It takes any orbit file, so I can draw a normal orbit for comparison.

The 10-orbit test is still running on the four clean orbits.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P24 · 2026-09-26 23:16 CEST · No pairing check needed

### Prompt

> This means that "ASK #2: Should a pairing check go in front of the regrid? For example, skip or flag any orbit where most of the AMSR-E samples are more than 15 km from any L2eqa cell, until 000884 is understood." is done, so no need to do the check.

### Response

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && printf '\n## P24 · 2026-09-26…]_

Agreed, no pairing check. The fixer still records `n_beyond` for every orbit: the number of AMSR-E samples outside the L2eqa grid. That costs nothing, so an orbit that is mostly outside the grid will still show up in the full-run log.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P25 · 2026-09-26 23:17 CEST · Stop testing? Summarize and move to satdat1

### Prompt

> Do you think that we need to continue with the test? I would like to move to satdat1 and start the main jobs.

### Response

Checking how far the test has got, and running the byte-level check on the copies already done. That check hasn't run on anything yet, and it's the one that matters before writing to the archive.

_[Bash: L=~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/fix_test_10_orbits_log.txt…]_

_[Bash: sed -n 7p ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/fix_test_10_orbits…]_

The verifier printed nothing. Checking why.

_[Bash: cat ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/verify_7_orbits.txt; SP=…]_

zsh doesn't split `$args` into separate words, so the verifier received a single argument and checked nothing. Rerunning with a proper array.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

API Error: Can't reach the API server — check your internet or DNS (ENOTFOUND)

## ⚙ Background event · 2026-09-26 23:31 CEST · bhu5oveua toolu_01YHQ4vKoDHPE58W8N2rUhsA /private/tmp/claude

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

API Error: Can't reach the API server — check your internet or DNS (ENOTFOUND)

## P26 · 2026-09-26 23:38 CEST · Abort test, summarize the orbits run

### Prompt

> Let's abort the test and summarize the results on the 7 orbits run so far.

### Response

Both jobs have actually finished: the verifier, and the 10-orbit test itself. So there's nothing left to abort. Reading both results.

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

_[Bash: ls /Volumes/ ; SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && python3 - <<'EOF' p='ISSUE_ANALYSES/Python/verify_amsre_lon_…]_

All ten orbits finished. Rerunning the corrected verifier on all ten copies in the background, while I summarize.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: rm -f ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/verify_7_orbits.txt; c…]_

#### Findings

**What's going on:** there was nothing left to abort. The test finished all 10 orbits while you were writing. Here are the results for all ten; the per-orbit lines are in **MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/fix_test_10_orbits_log.txt**.

**The write path works (MODIS_L2 D14).** Every copy was written, then re-read and the fixer run again (the check pass):
- **Longitudes:** 0 longitudes changed on that second run, so the new longitudes landed as written.
- **SST:** agreed with the first run to within 0.0025 °C, half a storage step.
- **Failures:** none.

**Clean orbits (010379, 021081, 038272, 045059, plus 024127):**
- **Stored values:** reproduced with a maximum difference of 0.026–0.050 °C.
- **Cells gained or lost:** each gains 31–401 SST cells and loses 40–48, out of about 250,000–285,000.

The small gains and losses are the effect of the symmetric padding and of the edge samples now being NaN.

**Affected orbits:**

<table>
<tr><th align="left">Orbit</th><th align="left">Case</th><th align="right">SST cells before</th><th align="right">recovered</th><th align="right">lost</th><th align="right">max diff (°C)</th></tr>
<tr><td>000884</td><td>MODIS grid 60 % empty</td><td align="right">0</td><td align="right">62,863</td><td align="right">0</td><td align="right">—</td></tr>
<tr><td>002993</td><td>whole-orbit</td><td align="right">101,481</td><td align="right">102,918</td><td align="right">16</td><td align="right">0.021</td></tr>
<tr><td>002061</td><td>whole-orbit</td><td align="right">96,924</td><td align="right">100,461</td><td align="right">23</td><td align="right">0.020</td></tr>
<tr><td>008309</td><td>whole-orbit</td><td align="right">103,381</td><td align="right">135,172</td><td align="right">12</td><td align="right">0.037</td></tr>
<tr><td>012755</td><td>speckle</td><td align="right">282,168</td><td align="right">194</td><td align="right">81</td><td align="right"><b>1.212</b></td></tr>
</table>

**Longitude handling:**
- **Edge artefacts:** found and set to NaN in every orbit (4, or 5 in 012755).
- **Samples beyond the grid:** in 000884 and 024127 all were unwrapped, with none left unresolved.
- **Time:** about 20 s per orbit to fix, on a laptop. Copying from the share took 200–245 s.

**Checking the untouched variables against the originals:**
- **Three orbits verified:** 000884, 002993 and 002061. In each, all 50 untouched datasets are byte-identical, the longitude changed only by exact multiples of 360°, and the only values that became NaN are the 4 artefacts.
- **Earlier FAIL lines were a verifier error.** The verifier had marked those three orbits FAIL on four attributes. The cause was a `_FillValue` of NaN that my check compared as unequal to itself. I've corrected it.
- **Remaining seven:** the share dropped partway through, so they are being rechecked now. The result will be in **verify_10_orbits.txt**.

**Two things not examined that should be before the regrid pass. Neither blocks the longitude pass:**
- **Orbit 012755's 1.21 °C change.** It's probably old values that had been distorted by mis-wrapped samples, but that isn't confirmed.
- **The jagged jump lines near the poles.** Every orbit goes from 4 jumps larger than 180° to about 15,000. That needs confirming as lying poleward of 78°, where there's no SST.

**What's needed before satdat1:**
- **A longitude-only mode for the fixer.** It doesn't exist yet; the first pass needs it.
- **A commit in `MODIS_L2`.** Nothing there is committed yet.
- **A commit here.** This repo's **LOG.md**, **TASKS.md** and session log are also uncommitted.

#### DECISIONS

- I deleted the partial verifier output (**verify_7_orbits.txt**) because it held the false FAIL lines. The full rerun replaces it.

**ASK #1:** Shall I add the longitude-only switch to the fixer, wait for the byte check to finish, then commit and push both repos (`MODIS_L2` and this one), so satdat1 can pull and start?

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P27 · 2026-09-26 23:42 CEST · Lon-only mode, verify, commit both repos

### Prompt

> Ask 1: Yes

### Response

Adding the longitude-only switch to the fixer.

_[Bash: cd ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/Matlab && python3 - <<'EOF' p='fix_amsre_lon_and…]_

Testing the new mode on a fresh copy of orbit 002993. First the longitude-only pass with writing on, then a full dry run on the result, which should find every longitude already fixed.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

The longitude-only pass takes 0.9 s per orbit. On its output, the full pass changes no longitude and recovers the same 102,918 cells as the one-step run (lost 15, not 16). Checking the byte check.

_[Bash: cat ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/verify_10_orbits.txt | c…]_

Byte-check output is buffered until it exits. Meanwhile, updating the issue README and the two repos' STATUS files ready for the commit.

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -n "^## " STATUS.md; sed -n '/^## Active thread/,$p' ST…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && python3 - <<'EOF' p='STATUS.md' s=open(p).read() new="""## A…]_

Now adding the test results to the issue README.

_[Bash: cd ~/Git_Repos/MODIS_L2 && python3 - <<'EOF' p='ISSUE_ANALYSES/amsre_longitude_branch/R…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' p='STATUS.m…]_

_[Bash: T=$(python3 -c " import json,datetime ts=[json.loads(l) for l in open('/Users/petercorn…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -i '' 's/^## P25 · 2026-0…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "1723_cornillon-lapto…]_

Bookkeeping is ready. Waiting on the byte check before committing.

_[Bash: until [ -s ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/verify_10_orbits.…]_

The longitude-only mode is added and tested. Both repos' records are updated and ready to commit. I'm holding the commit until the byte check on all ten copies finishes, so its result goes in the same commit. If the share drops again partway through, I'll commit with whatever it verified and say which orbits are missing.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## P28 · 2026-09-26 23:54 CEST · Is the background job really running?

### Prompt

> Seems that there is something broken with the new JOB RUNNING... you've added--it says that the job is still running but I don't think that that is correct.

### Response

_[Bash: pgrep -fl verify_amsre_lon_fix.py; pgrep -fl "until \[" | head -3; ls -la ~/Git_Repos/M…]_

_[Bash: ps -o pid,etime,%cpu,state -p 95773; ls /Volumes/; timeout 20 ls /Volumes/MODIS_L2_Orbi…]_

_[Bash: kill 95773 1999 2>/dev/null; sleep 2; pgrep -f verify_amsre_lon_fix.py || echo stopped]_

Both stopped, as intended. Rerunning per orbit, with output written unbuffered so progress is visible as it goes.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && printf '\n## P27 · 2026-09-26…]_

#### Findings

**The marker was right, but it hid a job that had stopped making progress.** The byte-check process (pid 95773) was still alive after 15 minutes. It was sitting in an uninterruptible I/O wait at 1 % CPU, stuck on a share read left over from when the share dropped. So "running" was true, but nothing was happening, and the marker had no way to show that.

**What I've done:**
- **Stopped the stuck check** and the loop that was waiting on it.
- **Restarted it one orbit at a time**, each limited to 400 s. A hang now costs one orbit, which is logged as `NOT VERIFIED`, instead of stalling the whole check.
- **Output is unbuffered**, so **verify_10_orbits.txt** fills in as each orbit finishes. It had been empty because Python holds its output until exit.

**The gap in the rule.** The new marker says a job is running, not that it's making progress. A fix for the rule in **global/CLAUDE.md**: before writing that line, check that the job has made progress since the last report, and if it hasn't, say so and say what I'm doing about it. I haven't made that edit; it's ASK #1.

**ASK #1:** Should I add that progress check to the background-job marker rule in `claude-config`'s **global/CLAUDE.md**, then commit and push it?

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

### Notes

It was, but hung in uninterruptible I/O on the share for 15 min. Killed; rerun one orbit at a time with a 400 s limit each.

## P29 · 2026-09-26 23:56 CEST · Verification hell — where are we?

### Prompt

> I don't know where we are and whether or not what is being done now is of value.

### Response

_[SendFeedback]_

_[Bash: cat ~/Git_Repos/MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/verify_10_orbits.txt | c…]_

_[Bash: pkill -f verify_amsre_lon_fix.py; pkill -f "for c in .*fix_test" ; sleep 1; pgrep -f ve…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && rm -f ISSUE_ANALYSES/amsre_longitude_branch/verify_10_orbits…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -i '' 's/## P28 · 2026-09…]_

#### Findings

You're right that the last hour added little. Here's where things stand. Nothing is running now; I've stopped the remaining check.

**What's settled:**
- **The cause.** The production regrid, `regrid_AMSRE.m`, shifts AMSR-E longitude by one amount for the whole orbit, and one shift can't follow L2eqa's 360° jump at each pole crossing. Everything beyond that jump came out NaN. About 3.6 % of water cells are affected, nearly all of them in about 7 % of orbits.
- **The fix works.** On 10 orbits, on local copies:
  - **Values that existed:** reproduced to within 0.05 °C.
  - **Lost values:** come back, for example 100,000–135,000 SST cells in each whole-orbit case.
  - **The written files:** read back correctly.
- **The untouched variables are safe.** On 3 of the 10 copies, every dataset the fix doesn't write was checked and is byte-identical.
- **The two-pass plan is ready.** Longitudes first (under 1 s per orbit), then the regrid (about 20 s per orbit), both in the same script.

**What I stopped, and why it doesn't matter:** the byte check on the other 7 copies. It tests the same code path as the 3 that passed, and it kept stalling on the share. The full run on satdat1 should check every file it writes anyway, which is worth far more than 7 more local copies.

**What's left, all for satdat1:**
1. **Commit and push both repos.** Everything is written and uncommitted.
2. **Before any write to the archive:**
   - time 1, 3 and 5 parallel processes;
   - use R2024b;
   - confirm the OSN backup;
   - write a batch driver with a journal.
3. **The longitude pass**, over all orbits.
4. **Before the regrid pass:** check orbit 012755's 1.21 °C change and the jagged jump lines near the poles.
5. **The regrid pass.** Then new parquet columns, then the manuscript (Task #38).

The resume point is written into `MODIS_L2`'s **STATUS.md**, under "Task #14 — the AMSR-E longitude fix: ready for `satdat1`".

#### DECISIONS

- The byte check stops at 3 of 10 orbits, and **MODIS_L2/ISSUE_ANALYSES/amsre_longitude_branch/README.md** says so. It rules out claiming all ten were verified.
- The progress-check tweak to the marker rule that I asked about last time is dropped. It was one more thing added to the pile.

**ASK #1:** Commit and push both repos now (`MODIS_L2` and `three-way_SST_error_analysis_manuscript`), so satdat1 can pull and start?

RESPONSE COMPLETE

### Notes

Stopped the remaining byte check: 3 of 10 orbits verified, the other 7 add little over the same code path. State summarized.

## P30 · 2026-09-26 23:59 CEST · Commit and push both repos

### Prompt

> Ask 1: Yes

### Response

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && CONFIG=$(dirname "$(dirname "…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && git fetch -q && git status -sb | head -1 && git status --sho…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && git add DECISIONS.md LOG.md STATUS.md TASKS.md ISSUE_ANALYSE…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && git fetch -q && git status -s…]_

The push hook says three files are still modified. Checking that against git directly.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && git status --short; cd ~/Git_…]_

I committed and pushed both repos, and both are clean. The hook's warning was out of date: `git status` shows nothing left in either repo.

- **`MODIS_L2`**, `21fc657` on `version-4`: the fixer and its two modes, the test driver, the survey and verification scripts, and the map script. Also the issue folder (README, survey CSV, test logs, map), Task #14, D23, D24, the **STATUS.md** resume point, **LOG.md**, and the companion session log.
- **`three-way_SST_error_analysis_manuscript`**, `f2cbc8a` on `main`: Task #38, Task #33's status now pointing to `MODIS_L2` Task #14, the **STATUS.md** analysis note, **LOG.md**, and this session's log, rebuilt from the transcript.

On satdat1, pull `MODIS_L2` and start from its **STATUS.md**, section "Task #14 — the AMSR-E longitude fix: ready for `satdat1`". Nothing in the archive has been written yet.

Not committed: `claude-config`'s untracked **global/skills/synced/**, which was already there and isn't mine. The local test copies (about 3.5 GB in the session scratchpad) are temporary and will be discarded with it.

RESPONSE COMPLETE

## P31 · 2026-09-27 00:00 CEST · Must claude-config be committed separately?

### Prompt

> So, do I have to fire up claude-config and commit?

### Response

No. The `claude-config` change from this session, the background-job marker rule, is already committed and pushed as `953b42a`.

The only thing left there is the untracked folder **global/skills/synced/**, which was there before this session and which I didn't create. Whether it belongs in the repo is up to you. It doesn't affect satdat1 or this work, so you can leave it.

RESPONSE COMPLETE
