# Session log — 2026-10-19_1357_EDT
<!-- session: 1e2b5ee3-233c-4107-8028-3d34f298c193 -->

Lane: analysis (Task #48, the proximity-masked rerun). Files: `ISSUE_ANALYSES/**`, the Task #48 rows of `TASKS.md` / `PENDING-TASKS.md`. Not `LATEX/`.

## P1 · 2026-10-19 13:57 EDT · rerun everything on the proximity-masked matchups

### Prompt

> <pasted_content id="cf40">
> Context from MODIS_L2. This comes from session 7c9e6681 on satdat1, started 2026-10-17 13:47 EDT. Its records are MODIS_L2 Tasks #15 and #16, and decisions D25, D26 and D28.
>
> 1. Flags and mask added to the archive (MODIS_L2 Task #15, done 2026-10-19).
>    - Every AQUA orbit .nc4 file from 2002-06 to 2011-10 now has three AMSR-E L2 v7 (RSS) flags in /Regrid_to_L2eqa/, on the native AMSR-E grid: AMSR_E_rejection_flag, AMSR_E_confidence_flag and AMSR_E_proximity_confidence.
>    - It also has a 0/1 L2eqa mask, L2eqa_AMSR_E_proximity_mask. A cell is 1 only if every AMSR-E sample in its natural-neighbour regrid has proximity_confidence = 4 (D26).
>    - Setting the mask's 0 cells of L2eqa_AMSR_E_SST to NaN gives exactly the regrid of the masked AMSR-E field (D25).
>    - 26.1% of the archive's L2eqa AMSR-E SST cells are masked.
> 2. A new matchup generation (MODIS_L2 Task #16, done 2026-10-19): <orbit-archive-share>/PCC-matchups_natural_pcmask/matchups_2002.parquet to matchups_2011.parquet.
>    - It was made from PCC-matchups_natural_lonfix/ and has the same 77,980,509 rows in the same order. The 50 columns are documented in DOCS/matchup_rebuild_spec.md.
>    - What changed:
>      - L2eqa_AMSR_E_SST and l2eqa_amsre_wind_speed are NaN where the mask is 0.
>      - native_amsre_sst is NaN where the native proximity_confidence is below 4.
>      - Two int8 columns are appended:
>        - l2eqa_amsre_proximity_mask: 1 or 0, and −1 where there is nothing to read;
>        - native_amsre_proximity_confidence: 1 to 4, and −1 where there is nothing to read.
>    - Rows were kept on purpose (D28). Drop matchups by requiring a finite AMSR-E value, as before.
> 3. How much the mask removes:
>    - L2eqa AMSR-E SST: 8,535,576 of 28,746,521 values (29.7%), ranging by year from 26.6% (2006) to 32.8% (2011).
>    - Native AMSR-E SST: 36.3%.
>    - Wind: 10,752,678 values.
>    - Peter accepts losing roughly 30% of the matchups. He wants to know whether the mask lowers the AMSR-E sigma significantly.
>
> What Peter asks (open this as a new task and say so):
>
> 1. Rerun every number the manuscript needs or reports: text, tables, captions and appendices in LATEX/main.tex and LATEX/sections/*.tex.
>    - Use the manuscript's method unchanged: the same screening cascade, iterative 3σ, day/night split, bootstrap, stratifications and so on. Only the input table changes.
>    - First inventory every number and figure, with where it appears (file, section, a short quote) and the script or pipeline that produced it.
> 2. Compute each number three ways, because Task #38 is still todo:
>    - (a) as printed now, from the nearest-neighbour tables (matchups_v2, where the AMSR-E column is the .mat regrid; MODIS_L2 D2);
>    - (b) from PCC-matchups_natural_lonfix/, natural neighbour, unmasked;
>    - (c) from PCC-matchups_natural_pcmask/, masked.
>    - The b-to-c difference is the effect of the mask, and a-to-b is the Task #38 change. Report N at every step of the cascade, not only at the end.
>    - The pooled natural-neighbour triplet already in Task #38 (0.3697 / 0.2699 / 0.2428 °C, N = 2,900,766) is a check on (b).
> 3. Redo every figure on (c), saved under new names with _masked in the filename (for example fig3_masked.pdf). Do not overwrite the existing figures.
>    - Figures 1–8 come from the external Python pipeline that Task #38 was held on. Find it and run it on (c).
>    - If you cannot find it or cannot run it, stop and ask Peter rather than rebuilding the figures some other way.
> 4. Make difference tables in a new issue folder under ISSUE_ANALYSES/, as markdown that follows the markdown-tables skill.
>    - One row per number: where it appears, the value under each of (a), (b) and (c), and the differences c − a and c − b, with N for each.
>    - Lead with the AMSR-E, MODIS and buoy sigmas.
>    - Give the significance of the change in AMSR-E sigma between (b) and (c), using the manuscript's own bootstrap or uncertainty method.
> 5. Do not edit the manuscript's text or numbers in LATEX/. Produce the tables and the _masked figures, then ask Peter how to bring them into the paper.
> 6. Bookkeeping: keep the usual spine: a task, decisions, the session log and LOG.md. Commit and push when the work is checked.
> </pasted_content id="cf40">

### Response

Reading the spine and Task #38 first, then looking for the external Python pipeline, since step 3 depends on it.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && date '+%Y-%m-%d %H:%M %Z' && …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 2390,2415p TASKS.md &&…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && cat ISSUE_ANALYSES/Matlab/mat…]_

The masked matchups are not reachable from **cornillon-laptop**: `/Volumes/MODIS_L2_Orbits` isn't mounted. Setting up the task and the session log while that is waiting on Peter.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && CONFIG=$(dirname "$(dirname "…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && head -c 3000 ~/.claude/projec…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 66,82p PENDING-TASKS.m…]_

Opening Task #48 and the session log.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && cat >> TASKS.md <<'EOF' ## Ta…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && cat >> LOG.md <<'EOF' ## Prox…]_

#### Findings

I've opened this as **Task #48**. Its status is `blocked`, and I have run nothing. Two things stop it.

**1. The masked matchups can't be reached from this machine.** `/Volumes/MODIS_L2_Orbits` isn't mounted on **cornillon-laptop**, so **PCC-matchups_natural_pcmask/** isn't there. For Task #38, the `_lonfix` files were copied to **~/Data/three-way/PCC-matchups_natural_lonfix/**, and the scripts read them from that copy.

**2. The request assumes Task #38 hasn't been done, but it has.** I checked **TASKS.md** under "Task #38 — Move the manuscript onto the natural-neighbour AMSR-E field" and the git log:
- **The text is already on `_lonfix`.** The `.tex` update was applied on 2026-10-09, in commit `9ec899a`. So the numbers as printed now are **(b)**, not (a).
- **(a) still exists.** The old nearest-neighbour values are listed old → new in **ISSUE_ANALYSES/lonfix_regeneration/tex_change_list.md**, and `matchups_v2` is still in Dropbox, so (a) can be read off that list or recomputed.
- **The figures already come from MATLAB, not Python.** Under D63, the Python pipeline was never re-run. The twelve figures in **LATEX/figures/** were made by **ISSUE_ANALYSES/Matlab/run_lonfix_all.m** and its `plot_*.m` scripts.
- **So the request's figure step doesn't fit.** It says to find the Python pipeline, and to stop rather than rebuild the figures "some other way". The MATLAB scripts aren't another way: they are what made the figures now in the paper.

**What running (c) would take, once the data is reachable:**
- Add a `'pcmask'` case to **matchup_source.m**, with its own derived-table folder and `.mat` cache folder, so the `_lonfix` outputs are never touched.
- Run the **run_lonfix_all.m** steps with `'Generation','pcmask'`.
- Save the figures with `_masked` in their names.

**One behaviour to know before the run.** `l2eqa_amsre_wind_speed` is NaN wherever the mask is 0, and the cascade uses wind for the cool-skin correction and the diurnal-warming cut. I haven't checked whether the cascade treats a missing wind as a rejection. If it does, the extra loss lands on the same rows as the masked SST, since both are blanked by the same mask. The N at each cascade step will show this either way.

**Not done, because of the block:**
- The number and figure inventory. The 2026-10-08 inventory in **ISSUE_ANALYSES/lonfix_regeneration/README.md** is the starting point, but the text has changed since then (§3 and §4 were reorganised, and Appendix A was added).
- The `'pcmask'` change to **matchup_source.m**.
- The new issue folder.
- No `D##` is recorded yet, because nothing has been decided.

#### DECISIONS

- **Task #48 is opened, with a row in PENDING-TASKS.md.** It serves O1 and O2, and I proposed "keep". The task entry records that the request's view of Task #38 is out of date.
- **This session is in the analysis lane:** **ISSUE_ANALYSES/** and the Task #48 rows only, not **LATEX/**.
- **Committed and pushed `3dad874` to `main`:** **TASKS.md**, **PENDING-TASKS.md**, **LOG.md** (P439, under a new heading "Proximity-masked AMSR-E (Task #48)") and **SESSIONS/2026-10-19_1357_EDT_cornillon-laptop.md**.
- **STATUS.md is unchanged**, because no results exist yet.

**ASK #1:** How should I reach **PCC-matchups_natural_pcmask/** from **cornillon-laptop**?
- (i) You mount the share here, and I copy the ten files to **~/Data/three-way/PCC-matchups_natural_pcmask/**. This is the same arrangement as `_lonfix`, and I recommend it.
- (ii) I read the files straight off the mounted share.
- (iii) The run happens on **satdat1** instead.

**ASK #2:** Should I make the masked figures with the existing MATLAB scripts, since they made the figures now in the paper? And should (a), (b) and (c) be nearest-neighbour `matchups_v2`, then `_lonfix` (the numbers printed now), then the masked matchups? (a) would come from **tex_change_list.md** where it lists the value, and would be recomputed from `matchups_v2` where it doesn't.

#### Definitions

- **(a) / (b) / (c)**: the three versions of each number in your request. (a) is from the nearest-neighbour `matchups_v2`, (b) from `PCC-matchups_natural_lonfix/` (unmasked natural neighbour), and (c) from `PCC-matchups_natural_pcmask/` (proximity-masked).
- **`'Generation'` option**: the switch in the Task #38 scripts that picks which set of matchups they read (`'v2'` or `'lonfix'`). **matchup_source.m** defines each one.

RESPONSE COMPLETE

## P2 · 2026-10-19 15:38 EDT · share mounted; MATLAB figures; (a)/(b)/(c) order confirmed

### Prompt

> Ask 1: I'v mounted the share on this machine, copy away.
> Ask 2: Yes, mak them with th existing Matlab scripts. Yes, with regard to the order of the datasets used.

### Response

Checking the mount and the size of the masked files before copying.

_[Bash: ls /Volumes/; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/ 2>&1; d…]_

Starting the 15 GB copy in the background.

_[Bash: mkdir -p ~/Data/three-way/PCC-matchups_natural_pcmask && rsync -a --info=progress2 /Vol…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -o '"type":"user","messa…]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

_[Bash: rsync -a /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/ ~/Data/three-way/PC…]_

While the copy runs: logging P2, then reading the cascade script to see how it handles a missing wind value.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' p='SESSIONS…]_

Stage 3 drops rows with a missing wind, but the mask blanks SST and wind on the same rows, so wind adds no extra loss. Now finding every script that hard-codes `'lonfix'`.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

Several scripts hard-code `matchup_source('lonfix')`. Before adapting them, checking how long the Task #38 run took, and how the earlier inventory is laid out.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/lonfix_regenerati…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/lonfix_regenerati…]_

Shell checks are failing for the moment, so I'm reading the inventory files directly.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

The earlier inventory and change list give the (a) and (b) values. Now listing the figures currently in the build, so I know which scripts the masked run has to cover.

_[Grep: ^[^%]*(includegraphics|\\input\{)]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/LATEX && grep -n "^[^%]*\(includ…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/LATEX && grep -n "^[^%]*\(includ…]_

The masked run needs 13 figures, including Appendix A's `region_sigma_across_track`. A subagent will inventory every number in the current text while I adapt the scripts.

_[Agent: Inventory manuscript numbers]_

Now checking which scripts would write into the v2 or lonfix cache folders whatever generation they are given, since a masked run must not overwrite either.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && for f i…]_

Adding the `pcmask` generation to **matchup_source.m**.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Pointing the three scripts with a fixed v2 cache path at their own generation's folder.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Adding a `'Generation'` option to the two across-track scripts.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Two of these scripts can write straight into **LATEX/figures/** (`appendix_region_sigma_profiles.m` through its default `'PaperFile'`), so I'm checking every plotting script's default output path.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && cat run…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

Finding the exact calls that made the installed `sd_pairwise_region_season_maps` and region/season figures, so the masked versions match them.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && ls ISSUE_ANALYSES/lonfix_rege…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && cat ISSUE_ANALYSES/Matlab/ext…]_

Adding the `'Generation'` and output-folder options to the across-track scripts, the two Task #38 drivers and the extra-numbers script. Defaults stay `'lonfix'`, so earlier calls behave as before.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Checking whether any script branches on the generation name, which would treat `'pcmask'` like v2.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

The scripts take `'pcmask'` cleanly. Reading §6.5 so the significance test uses the manuscript's own bootstrap.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && awk '/label\{sec:methodology_…]_

Writing the significance script. It applies the manuscript's iid bootstrap to each generation, then adds a paired version that resamples the shared rows together, and an orbit-cluster version.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Checking that my three-way formula matches the repo's `three_way_sigma.m`, and that `read_matchup_table` aliases the AMSR-E column for any generation.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -v…]_

Writing the Task #48 driver, **run_pcmask_all.m**. Each step is wrapped so one failure doesn't stop the rest, and the finished figures are renamed to the manuscript's names with `_masked`.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Checking the copy's progress.

_[Bash: ls -l ~/Data/three-way/PCC-matchups_natural_pcmask/ | awk 'NR>1{s+=$5;n++} END {print n…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

The 2002 counts don't fit the spec as given: only two mask values occur. Cross-tabulating the mask against whether `_lonfix` has a valid AMSR-E value.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

The masked files are still copying to **~/Data/three-way/PCC-matchups_natural_pcmask/**. Once they are all here, I'll start the masked run, **run_pcmask_all.m**. A subagent is building the number inventory at the same time.

Nothing has been computed yet.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

The inventory is back (452 rows). Checking the copy.

_[Bash: ls -l ~/Data/three-way/PCC-matchups_natural_pcmask/ | awk 'NR>1{s+=$5;n++} END {print n…]_

The copy is about a quarter done (3.5 of 15.4 GB), so roughly 40 minutes to go. Spot-checking the inventory meanwhile.

_[Bash: cd /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Checking only the scripts in the masked run for fixed Dropbox paths.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && for f i…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

Every cache path in the chain follows the generation, so neither run can touch the v2 or `_lonfix` caches. Starting the column-(a) rerun on `matchups_v2` now, while the copy finishes.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

Copying the inventory into the issue folder, then waiting on the two background jobs.

_[Bash: cp /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Two jobs are running in the background:
- **the copy** of the masked matchups to **~/Data/three-way/PCC-matchups_natural_pcmask/**, which will take roughly another 35 minutes;
- **the column-(a) rerun** of the full chain on `matchups_v2`. Its derived tables and caches go to their own folders, so the v2 headline files are not touched.

The masked run starts once the copy finishes.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

### Notes

- Copied the ten masked files to `~/Data/three-way/PCC-matchups_natural_pcmask/` (sizes checked against the share). Checked on 2002: same rows and keys as `_lonfix`, AMSR-E bit-identical where the mask is 1; the mask is 0, not −1, where there is nothing to read.
- D74: all three columns rerun through `run_pcmask_all.m` into their own folders, so the v2 and `_lonfix` headline files are untouched; (b) is the rerun, which reproduces every printed (b) value but four.
- Result: σ_AMSR-E 0.3702 → 0.3206 °C (z −112 to −311 depending on the bootstrap), in every stratum, largest in R6. Manuscript not edited, per the request.

### Prompt

> Ask 1: I'v mounted the share on this machine, copy away.
> Ask 2: Yes, mak them with th existing Matlab scripts. Yes, with regard to the order of the datasets used.

### Response

Checking the mount and the size of the masked files before copying.

_[Bash: ls /Volumes/; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/ 2>&1; d…]_

Starting the 15 GB copy in the background.

_[Bash: mkdir -p ~/Data/three-way/PCC-matchups_natural_pcmask && rsync -a --info=progress2 /Vol…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -o '"type":"user","messa…]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

_[Bash: rsync -a /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/ ~/Data/three-way/PC…]_

While the copy runs: logging P2, then reading the cascade script to see how it handles a missing wind value.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' p='SESSIONS…]_

## ⚙ Background event · 2026-10-19 16:09 EDT · masked matchups copied; v2 rerun started

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

All ten files copied, with sizes matching the share. The v2 rerun log already has 22 timing lines, which is suspiciously fast, so checking it for failures.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^TIME\|FAILED\|^####…]_

No failures so far. Checking that the v2 cascade reproduces the old Table 1.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 18,27p ISSUE_ANALYSES/…]_

The v2 rerun reproduces the old Table 1 and Table 3 exactly. Checking memory, then starting the masked run beside it.

_[Bash: sysctl -n hw.memsize | awk '{print $1/2^30 " GB"}'; vm_stat | head -4]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

Adding a `'lonfixrerun'` generation as well. Rerunning (b) through the same current code makes b → c purely the mask, and checks every printed (b) value against today's scripts.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

The masked run and the column-(a) run are both going. The (b) rerun on `_lonfix` starts once the (a) run finishes, to keep the machine's load down.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-10-19 16:20 EDT · v2 rerun finished; lonfix rerun started

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^TIME [^ ]*[^)]*$\|F…]_

As expected, Appendix A can't run on v2: v2 has no 1 km MODIS column. Everything else finished. Starting the (b) rerun.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

While the (b) rerun goes, reading the v2 log's output formats, so one parser can pull the same values out of all three logs.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n '1365,1404p;1506,1527p…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n '1582,1600p;1619,1835p…]_

The §6.7 spread uses a minimum of 10 matchups per bin here, but the text uses 200, so it needs its own run. Reading the spread code and the rest of the v2 log.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 140,200p ISSUE_ANALYSE…]_

Writing a small script for the §6.7 spread at the text's 200-matchup minimum, and looking up how D47 defines the §7.1 elasticities.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && awk '/^### D47/,/^### D48/' D…]_

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Testing it against the printed (b) values (0.052 / 0.108; R3 0.375–0.823; 104 bins; 0.3 %), using the existing `_lonfix` caches.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

The spread script reproduces the printed (b) values exactly. Checking the masked run's progress.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

The masked cascade has finished: 2,484,326 matchups after the clip, against 2,948,911 for `_lonfix`. Reading the inventory compactly, to map each number to the value that recomputes it.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

_[Read: /Users/petercornillon/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-er…]_

_[Read: /Users/petercornillon/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-er…]_

Building the difference tables needs the column layout of the region × season CSV.

_[Bash: head -3 ~/Dropbox/Data/MODIS_L2/three-way-analysis/v2rerun/region_season_three_way.csv;…]_

I need the field names in the ΔT₃ₓ₃ cache for the two §6.8 numbers the log doesn't print: the count below 0.155 °C and the share above 3 °C.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

Writing a helper that prints those two numbers and the 200-minimum spread for each generation.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Now the table builder, **ISSUE_ANALYSES/Python/mask_difference_tables.py**. It parses the three run logs and the three region × season CSVs, and maps each inventory row to its recomputed value.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

Both runs are progressing. Testing the parser on the finished v2 log.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

The system Python predates `statistics.correlation`, so I'm replacing it with a local Pearson function.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

The parser reads the v2 log correctly. Two jobs are still running: the masked chain (column c) and the `_lonfix` rerun (column b). Once both finish, I'll run the extra-numbers helper and the table builder, then check the masked figures.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-10-19 17:00 EDT · masked run finished; significance and figures

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

No failures in the masked run, and all 13 `_masked` figures were written. Checking the `_lonfix` rerun's progress.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

The (b) rerun has about 20 minutes left. Meanwhile, looking at two of the masked figures.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

The two figures render correctly. The spatial map also shows that the mask removes matchups near coasts and poleward of about 55°, so the masked sample is a geographically different population. The region × season comparison will separate that from a true drop in error.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-10-19 17:07 EDT · lonfix rerun finished; tables built, bookkeeping

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

The (b) rerun has finished. Running the extra-numbers helper on all three generations, then building the tables.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "FAILED" ISSUE_ANALYS…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -i '' "s/fprintf('EXTRA %…]_

That reproduces the printed 283,648 exactly. Checking the generated tables: the headline, the cascade, and every row where the (b) rerun disagrees with the printed value.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

_[Bash: cd ~ && python3 - <<'EOF' import csv from pathlib import Path M=Path.home()/'Dropbox/Da…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

The `_raw*` byproduct folders hold about 16 MB of intermediate PDFs, so I'll leave them uncommitted. Writing the findings into the issue README.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^## \|^### " STATUS.…]_

Appending the findings to the issue README.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

Verifying two claims the README makes from other sources: the R6 shares in the (b) rerun log, and the stale §7.1 paragraph the inventory agent reported.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "R6 share" ISSUE_ANAL…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/proximity_mask_re…]_

Now the bookkeeping: D74, the Task #48 status, the pending-task row, the STATUS analysis thread, `LOG.md` and the session log.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^### D7" DECISIONS.m…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && cat >> LOG.md <<'EOF' - ★ **P…]_

The rebuilt session log shows four background-event turns, and the protocol gives each a ⚙ row in `LOG.md`. Taking their times from the session log.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^## " SESSIONS/2026-…]_

Giving the four ⚙ entries readable subject lines and adding their `LOG.md` rows.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' import re p…]_

Checking what else the runs changed in the working tree before committing.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && git status --short | grep -v …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && git add DECISIONS.md LOG.md P…]_

#### Findings

**The proximity mask lowers σ_AMSR-E from 0.370 to 0.321 °C, and the drop is far beyond sampling error.** I computed these values in this session's runs, with the manuscript's method unchanged (pooled iterative 3σ, Sep 2002 – Aug 2011):

| | (a) v2 | (b) lonfix | (c) masked | c − b |
|---|---:|---:|---:|---:|
| σ_AMSR-E | 0.3737 | 0.3702 | 0.3206 | −0.0496 |
| σ_MODIS | 0.2701 | 0.2696 | 0.2685 | −0.0011 |
| σ_buoy | 0.2429 | 0.2429 | 0.2323 | −0.0106 |
| N | 2,892,670 | 2,948,911 | 2,484,326 | −464,585 |

- **Significance of the b → c drop in σ_AMSR-E**, computed three ways:

  | Method | 95 % interval | z |
  |---|---|---:|
  | §6.5 bootstrap, B = 1000 | (b) 0.3697–0.3706, (c) 0.3202–0.3210 | −168 |
  | Paired, resampling the shared rows together | −0.0498 to −0.0492 | −311 |
  | Paired, resampling whole orbits | −0.0504 to −0.0487 | −112 |

  The buoy drop is also significant (z between −27 and −68).
- **Removing the masked rows explains the whole drop; re-converging the clip plays no part.** On just the rows the mask keeps, (b) already gives 0.3206 without re-clipping. The clip then needs 9 iterations instead of 13, and the skewness of A − M before the clip falls from 0.75 to 0.15.
- **The drop isn't just a change of geography.** σ_AMSR-E falls in all 24 region × season strata. In the tropical R2 it falls by 0.022–0.026 °C, although only about 10 % of matchups there are masked.
- **R6 is where it acts most, and much of the paper's R6 argument goes with it.**
  - The mask removes 87 % of R6 JJA and 80 % of R6 MAM.
  - σ_AMSR-E in R6 JJA falls from 0.623 to 0.420 °C, and R6's seasonal range from 0.201 to 0.062.
  - The daytime excess at matched wind (§7.3) disappears: the day − night gap goes from +0.044…+0.113 to −0.029…+0.008 °C.
  - I have not checked what RSS's `proximity_confidence` encodes, or why it hits R6 so selectively.
- **The cloud-edge result is unchanged:** σ_MODIS still rises from 0.27 to 0.37 °C.
- **N at every cascade step is in the tables.** The mask acts only at stage 3 (missing SST and wind): 3,279,605 matchups pass it instead of 4,001,742.
- **Four printed (b) values don't match the rerun.** Two are wrong in the text:
  - The stale §7.1 paragraph beginning "We adopt the iterative-$3\sigma$ headline…" still prints σ_buoy MAD = 0.169, the old v2 value; Table 3 has 0.174.
  - "by $0.003$\,$^{\circ}$C when the daytime and night-time branches are fitted separately" should be 0.004 (the rerun gives 0.0038).

  The other two (roughly 80 %, and 0.4 %) still hold.

**Where it is.** Everything is in **ISSUE_ANALYSES/proximity_mask_rerun/**:
- **README.md**, with these findings and the method;
- **difference_tables.md**: the sigmas and their significance first, then the cascade, then one row per number;
- **inventory.csv**: all 452 numbers, each with its file, section and a quote you can search for;
- the run logs;
- the 13 `*_masked.pdf` figures under **figures/**.

The figures came from the existing MATLAB scripts. The `_raw*` folders of intermediate outputs (about 16 MB) are left uncommitted.

**Not done:**
- **The manuscript is untouched**, as the request said.
- **34 numbers were not recomputed:** synthetic (10), the §5.2 nearest-vs-natural comparison (5), readings off a figure (7), source unknown (3), and 9 others. The figure readings have to be checked against the `_masked` figures.
- **(a) is the full record, as it was printed.** So a → b mixes three changes: nearest → natural neighbour, the wind longitude fix, and the trim to Sep 2002 – Aug 2011.
- **CLAUDE.md's list of issue folders doesn't include the new folder.** That file is yours, so I left it.

#### DECISIONS

- **D74, recorded: all three columns are rerun through one driver, each into its own folders.** "A rerun generation reads an existing set of matchups but writes its derived tables to `~/Data/three-way/<name>_derived/` and its caches to `three-way-analysis/<name>/`." This means the v2 and `_lonfix` headline files are never overwritten, and b → c measures the mask alone. It rules out comparing (c) against the printed (b) values.
- **For (a)**, I used the printed pre-Task-#38 value where one exists and the v2 rerun otherwise (marked † in the tables).
- **Several existing scripts gained a `'Generation'` option**, defaulting to the old behaviour. Three of them (`outlier_attribution.m`, `buoy_clip_gaussianity.m`, `sigma_ratio_bootstrap.m`) used to write their caches into the v2 folder whatever generation they ran on; they now write into that generation's own folder.
- **Committed and pushed `3dad874` and `f1d487a` to `main`.** `3dad874` holds the Task #48 opening. `f1d487a` holds the scripts, the issue folder, D74, **TASKS.md** (#48 is `blocked`, waiting on you), **PENDING-TASKS.md**, **STATUS.md** (analysis thread), **LOG.md** (P440 and four ⚙ rows) and the session log.
- **The masked files' mask flag doesn't match the spec you pasted.** The spec says −1 where there is nothing to read; in the 2002 file it is 0 there. Nothing here depends on it. I've noted it in the README and not raised it with the `MODIS_L2` session.

**ASK #1:** Do you want the mask adopted in the paper? If so, how should it come in? The options I see:
- (i) It replaces the headline. Every number and the 13 figures change, and the R6 and daytime-excess discussion in §7.3, §7.5 and §8 has to be rewritten.
- (ii) It goes in as a sensitivity section, and the headline stays as it is.
- (iii) Hold it until we know what `proximity_confidence` encodes.

**ASK #2:** Should the manuscript lane fix the two wrong printed values now, whatever you decide on ASK #1? They are the stale §7.1 paragraph with 0.169, and "0.003", which should be 0.004.

#### Definitions

- **(a) / (b) / (c):** the three sets of values. (a) is nearest-neighbour `matchups_v2` (full record); (b) is natural-neighbour `PCC-matchups_natural_lonfix`; (c) is the same matchups with the AMSR-E proximity mask applied. (b) and (c) cover Sep 2002 – Aug 2011.
- **`v2rerun` / `lonfixrerun` / `pcmask`:** the generation names the scripts use for (a), (b) and (c). The two rerun generations write to their own folders, so the published caches stay untouched.
- **Paired bootstrap:** both σ estimates come from one resample of the union of the (b) and (c) matchups. Rows the two share are drawn once for both, so their common sampling noise cancels in the difference. In the orbit version, whole orbits are resampled instead of single matchups.
- **R6:** the southern, daytime, right half of the swath, one of the paper's six orbit-position regions (Table 2).

RESPONSE COMPLETE

## P3 · 2026-10-19 18:37 EDT · adopt the mask; five regions

### Prompt

> Ask 1: Yes, RSS says that the masked values are suspect at best, we should not be using them. It should go in as (i). I see no reason to include any results based on AMSR-E with values clearly flagged as suspect. It is also not obvious to me why we would keep R5 and R6, define a new R5 region with the same latitudinal range as the old R5 but that spans the entire swath width and regenerate stats based on this region. I realize that this will result in significant changes but a lot of the problems, which I couldn't explain go away.
> Ask 2: Yes.

### Response

Starting with how R5 and R6 are defined, to check whether a full-swath R5 at the old R5 latitudes runs into any other region.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^### D6[3-9]\|^### D…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 1336,1352p DECISIONS.m…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && ls ~/Dropbox/Data/MODIS_L2/th…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && for gen in lonfixrerun pcmask…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && cat mat…]_

_[Bash: cat run_pcmask_all.m; sed -n 1,80p run_lonfix_tables.m]_

The other scripts load the regions from the generation's cache folder, so a five-region file there will reach them automatically. Checking whether any of them rebuild the regions themselves.

_[Bash: grep -n "define_sigma_regions(" *.m | grep -v "^define_sigma_regions.m"; grep -ln "matD…]_

Several scripts rebuild the regions from the cache folder with `Save` off, so the scheme has to live in that folder. I'll store it next to the D64 fixed line. Reading the remaining six-region spots.

_[Bash: sed -n 1,30p extra_text_numbers_20261009.m; echo ----APP; grep -n "6\b\|R6\|numel(R\|Rg…]_

Edits are scoped. Doing the bookkeeping first: the prompt time, the next LOG and D numbers, and the task rows.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && J=~/.claude/projects/-Users-p…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n '2555,$p' TASKS.md; gr…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 21,32p PENDING-TASKS.m…]_

Writing the task, decision and log entries now, before running anything.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' import re p…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "^## " SESSIONS/2026-…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && printf '\n## P3 · 2026-10-19 …]_

Now the code. First the generation, in **matchup_source.m**.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Now **define_sigma_regions.m**: it reads the scheme from the fixed-line file and builds five masks when the scheme is `'five'`.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -i …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Three scripts look up R6 by name and would fail on the five-region scheme. Checking how the wind-matched plot uses it.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -n …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && grep -n…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -i …]_

Still adapting the plotting scripts to five regions. Then the full masked chain gets rerun under the new `'pcmask5'` generation.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -i …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && sed -i …]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Matlab && python3…]_

Starting the full `'pcmask5'` run in the background, with its log in the new issue folder.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && arch -arm64 /Applications/MAT…]_

While the run goes, I'm reading the table builder to plan a change list (printed value → headline value) from the new log.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && wc -l m…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

The Task #48 tables come out byte-identical after that change. Writing the change-list script.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

Checking the start of the run log to confirm Table 2 came out with five regions.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && grep -n "FAILED\|regions\b\|f…]_

Table 2 is five regions and the region totals add up to the pooled N. The rest of the run is in progress, and the change list and README will be written from its log when it finishes.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

### Notes

- Checked before acting: R5 and R6 share one along-track range and differ only by the half-swath split at bin 14/15; the boundary line arches from row 10 to row 14 inside old R6. On the masked cache sigma(A-B) is flat across the swath, so "same latitudinal range as old R5" is read as a flat boundary at row 10 (D76), not as R5 + R6.

## ⚙ Background event · 2026-10-19 19:16 EDT · five-region masked run finished; change list, figures

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/masked_five_regio…]_

The run finished with no step failing and all 13 figures written. Building the change list, and checking the non-region numbers against the Task #48 masked run.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/Python && python3…]_

All 150 values that don't depend on the regions match the Task #48 masked run exactly; the cascade comes from that run, as intended. Reading the region results.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/masked_five_regio…]_

The numbers look right. Checking two figures by eye: the region × season maps (the annotation layout assumed a half-swath R5) and the orbit pair.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/masked_five_regio…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' p='ISSUE_AN…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

Annotations are clear now. Writing the issue README; first, counting what the change list flags.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/masked_five_regio…]_

The change list covers numbers only. Next I'm finding prose about R6, the half-swath split or the arched boundary, which the five-region scheme also invalidates.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/LATEX && grep -n -i "R6\|R_6\|R5…]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/LATEX && grep -n "\\\\input" mai…]_

Appendix B (**12_appendix_region_season.tex**) has its own six-region table, but the Task #48 inventory lists no numbers from that file. Checking whether it is actually in the build.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/LATEX && grep -n "12_appendix\|i…]_

Appendix B is commented out of **main.tex**, so it isn't built and the inventory was complete. Writing the README.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Checking which subsections those prose lines sit in before I cite them.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/LATEX && grep -n "\\\\section\|\…]_

Section numbers have moved (Results is §6 in the last build), so the README will name subsections instead of numbering them.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/masked_five_regio…]_

Now the spine: the #49 status, the STATUS analysis subsection and a LOG note.

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && sed -n 740,758p STATUS.md]_

_[Bash: cd ~/Git_Repos/three-way_SST_error_analysis_manuscript && python3 - <<'EOF' p='STATUS.m…]_
