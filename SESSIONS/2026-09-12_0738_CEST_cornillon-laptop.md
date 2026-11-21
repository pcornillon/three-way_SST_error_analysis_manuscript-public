# Session 2026-09-12 07:38 CEST — `cornillon-laptop`
<!-- session: a631bcbe-bb35-4318-9350-85a9e238210d -->

**Lane:** analysis. Files touched: `ISSUE_ANALYSES/Matlab/compare_natural_vs_nearest_sigma.m`,
`ISSUE_ANALYSES/natural_neighbour_rebuild/`, `TASKS.md`, `LOG.md`, `STATUS.md`,
`SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md`.

**What this session is about:** validating the D56 natural-neighbour matchup rebuild.
Peter is generating the new parquets on `satdat1`; 2002 finished overnight, and the
question is whether its three-way sigmas match the old nearest-neighbour ones closely
enough to trust the rebuild.

## P1 · 2026-09-12 07:38 CEST · Validate the 2002 natural-neighbour parquet

### Prompt

> I am creating the new parquets on satdat1. 2002 is finished.  Run a 3-way analysis on the 2002 data--no stratification within the year--for the old parquet and the new parquet. The reason is to make sure that the new version is OK. The 3-way sigmas will not be identical but they should be very close.

### Response

I'll start by locating both parquets and checking where the project stands.

_[Bash: date '+%Y-%m-%d %H:%M %Z' && scutil --get LocalHostName && echo "--- matchups_v2 ---" &…]_

_[Bash: tail -60 STATUS.md]_

The new parquets are on satdat1 — I need to find where. Checking the rebuild spec from the recent commits.

_[Bash: git log --oneline -8 --stat | head -60]_

_[Bash: grep -rn "satdat1" --include=*.md . | head -30]_

_[Bash: grep -n "parquet\|output\|satdat1\|path\|Dropbox" DOCS/matchup_rebuild_spec.md | head -60]_

_[Bash: sed -n 1,60p DOCS/matchup_rebuild_spec.md]_

_[Bash: ls /Volumes/ 2>&1; echo "--- mount ---"; mount | grep -i smb]_

_[Bash: ls -la /Volumes/MODIS_L2_Orbits/PCC-matchups_natural/ 2>&1 | head -20; echo "--- top --…]_

_[Bash: for d in /Volumes/MODIS_L2_Orbits/AQUA /Volumes/MODIS_L2_Orbits/AQUA-not-shared /Volume…]_

_[Bash: echo "=== PCC-matchups_natural ==="; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_…]_

Both parquets are reachable. Opening the session log, then checking what cascade code exists.

_[Bash: ls ISSUE_ANALYSES/Python/ ISSUE_ANALYSES/ 2>&1; echo "--- Matlab ---"; ls ISSUE_ANALYSE…]_

_[Bash: sed -n '/## 2\./,/## 3\./p' DOCS/matchup_rebuild_spec.md | grep -o '<code[^>]*>[a-z0-9_…]_

_[Bash: cd ISSUE_ANALYSES/Matlab && cat filter_matchups.m]_

_[Bash: cd ISSUE_ANALYSES/Matlab && cat three_way_sigma.m iterative_clip.m]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && cat ISSUE…]_

_[Bash: sed -n '/^## 2\./,/^## 4\./p' DOCS/matchup_rebuild_spec.md | sed 's/<[^>]*>//g' | grep …]_

Reading just the needed columns with pyarrow avoids the new file's 81-element cell columns entirely. Checking what's available.

_[Bash: which python3; python3 -c "import pyarrow, numpy, pandas; print('pyarrow', pyarrow.__ve…]_

_[Bash: python3 -c "import pandas,numpy;print('pandas',pandas.__version__)" 2>&1; python3 -c "i…]_

MATLAB is the sanctioned path here (D31), and `parquetread` can select columns. Checking both schemas first.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Row counts match exactly (1,606,530 both). Writing the comparison script — it runs the full §6.2 cascade independently on each file and also isolates value-change from sampling-change on the common rows.

_[Bash: cat > /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANA…]_

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/…]_

_[Bash: ls -lat ~/Dropbox/claude/transcripts/ 2>&1 | head -5; echo "---"; ls -d ~/.claude/proje…]_

Results are in. Setting up the issue folder and bookkeeping.

_[Bash: grep -n "^## \|^### \|Status:" TASKS.md | tail -40]_

_[Skill: markdown-tables]_

_[Bash: grep -c "^## Task #" TASKS.md; grep -o "^## Task #[0-9]*" TASKS.md | tail -3; echo "---…]_

_[Bash: mkdir -p ISSUE_ANALYSES/natural_neighbour_rebuild && cat > ISSUE_ANALYSES/natural_neigh…]_

_[Bash: python3 - <<'EOF' import re,io p='ISSUE_ANALYSES/natural_neighbour_rebuild/README.md' s…]_

Now the bookkeeping: task, session log, LOG.md.

_[Bash: cat >> TASKS.md <<'MDEOF' --- ## Task #32 — Validate the D56 natural-neighbour rebuild …]_

_[Bash: cat > SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md <<'MDEOF' # Session 2026-09-12 …]_

_[Bash: /Users/petercornillon/Git_Repos/claude-config/session-transcript.sh SESSIONS/2026-09-12…]_

_[Bash: grep -n "^## P1" SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md]_

_[Bash: sed -n '10,30p' SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md; echo "....."; grep -…]_

_[Bash: python3 - <<'PYEOF' p='SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md' s=open(p).rea…]_

_[Bash: tail -25 LOG.md]_

_[Bash: grep -n "^## " LOG.md | tail -4]_

_[Bash: cat >> LOG.md <<'MDEOF' ## Validating the rebuild: 2002 against the old parquet - ★ **P…]_

Now the STATUS.md analysis lane.

_[Bash: grep -n "^## Active thread" STATUS.md; echo "---"; awk 'NR>=1 && /^## Active thread — a…]_

_[Bash: sed -n '632,700p' STATUS.md]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md' s=open(p).read() old_head = "### The D56 rebuild — te…]_

_[Bash: /Users/petercornillon/Git_Repos/claude-config/session-transcript.sh SESSIONS/2026-09-12…]_

#### Findings

**The new parquet is sound.** The three-way sigmas for 2002 are very close, and the small shift is in the predicted direction.

Iterative-3σ, 2002 only, per-year clip:

| Case | σ_AMSR-E | σ_MODIS | σ_buoy | N |
|---|---|---|---|---|
| old (nearest-neighbour) | 0.3669 | 0.2814 | 0.2401 | 60,177 |
| new (natural-neighbour) | 0.3637 | 0.2801 | 0.2404 | 60,019 |
| Δ | **−0.0032 (−0.9 %)** | −0.0013 (−0.5 %) | +0.0003 | −158 |

Three things make that a real verification rather than a coincidence:

- **Both files hold exactly the same 1,606,530 rows in the same order**, and I checked rather than assumed that every cascade input other than AMSR-E is carried through — `buoy_sst`, `l2eqa_conv_modis_sst`, `l2eqa_amsre_wind_speed`, `l2eqa_local_hour`, `buoy_platform_type`, the indices, and the 9-cell `l2eqa_modis_3x3` validity mask are all `isequaln`-identical. So the entire σ change traces to the AMSR-E column.
- **The AMSR-E difference is unbiased and the right size.** Over the 548,307 rows where both regriddings return a value: mean −0.0000 °C, sd **0.0862 °C**, max |d| 2.58 °C. That sd sits right beside the 0.0756 °C measured at field level over orbit 003521 when D56 was written — independent corroboration that the new column really is the natural-neighbour field.
- **The cascade barely moves:** identical through stages 1, 2 and 4; the whole difference is 438 rows lost at stage 3 (0.55 %).

**One number looks alarming and isn't.** Pre-clip σ_AMSR-E is 0.4787 old against 0.4415 new — a 0.037 °C gap. Restricted to the 61,269 rows surviving in *both* cascades it collapses to 0.0031 °C. The 405 old-only rows carry enough outlying AMSR-E to inflate the old pre-clip variance by 8 %; the iterative clip removes them either way. It is sampling, not regridding.

**The direction matches your STATUS.md prediction; the magnitude is smaller.** Item 8 estimated 0.374 → ~0.367, about 2 % down. Measured is 0.9 %, consistent with that estimate having used the field-level sd without allowing for the post-cascade population being the clear-sky, low-gradient subset where the two regriddings agree best.

**What I did not do.** I did not test whether σ_AMSR-E's +0.018 slope against ΔT₃ₓ₃ goes to zero — that is the more consequential claim in STATUS.md item 8 and the control items 4, 5 and 7 rest on, and one half-year is too thin for it. I also did not run the all-years cascade, so neither σ above is the published number: the clip here is per-year, the manuscript's clips all ten years at once. Both columns use the same convention, which is what makes them comparable to each other.

**The coverage loss now has a number, and it is the one thing here that wants your call.** The natural-neighbour column is NaN on **114,030** rows where the nearest-neighbour column had a value, against 4,590 the other way — a **16.5 % net loss** of raw AMSR-E coverage, in line with the 15.8 % the spec had already flagged and set aside. The σ comparison is unaffected, because stage 2's 3×3 screen has already removed most of those rows, and the cascade loses only 438. But the loss is real, repeats in every year, and will move the manuscript's N. I did not investigate where those rows sit geographically or whether the 4,590 gained have a benign explanation.

Files: **ISSUE_ANALYSES/natural_neighbour_rebuild/README.md** holds the full numbers; **ISSUE_ANALYSES/Matlab/compare_natural_vs_nearest_sigma.m** does a year in one call; the result struct is in **~/Dropbox/Data/MODIS_L2/three-way-analysis/natural_vs_nearest_sigma_2002.mat**. 2003, 2006 and 2009 were `.inprogress` when I looked.

#### DECISIONS

1. **Logged this as Task #32, `doing`** — the same check has to run on each of the remaining nine years, so it needs a `Status:` line. This rules out treating the validation as a one-off lookup.
2. **Opened a new issue folder, `ISSUE_ANALYSES/natural_neighbour_rebuild/`** — none of the existing five matched, and rebuild validation will outlive 2002. Later analyses of the rebuild go there until you say otherwise.
3. **Reported three σ triplets rather than two**, so a value change and a sampling change can be told apart. It paid for itself on the pre-clip gap above.
4. **Read only the ten columns the cascade needs**, via `parquetread`'s `SelectedVariableNames`, skipping the 81-element `regridded_sst_9x9` and `SST_In_9x9` cells that account for most of the new file's 329 MB. This rules out validating those new columns at the same time — nothing here touches them.
5. **Updated STATUS.md's analysis lane only**, and marked the seeded search as in the running code rather than "not yet implemented", which it no longer is.

Not committed — you have not asked.

**ASK 1:** The 16.5 % AMSR-E coverage loss — do you want it characterized now (where the 114,030 rows are, what the 4,590 gained are), or is it enough that the cascade only loses 0.55 % and we accept it as the spec already proposed?

**ASK 2:** Should I run this comparison automatically on each year as `satdat1` finishes it, or wait until all ten exist and do the all-years cascade in one pass?

RESPONSE COMPLETE

### Notes

**Verdict: the rebuild is sound.** Iterative-3σ, 2002 only, per-year clip —
σ_AMSR-E 0.3669 → 0.3637 °C, σ_MODIS 0.2814 → 0.2801, σ_buoy 0.2401 → 0.2404.
Full numbers in `ISSUE_ANALYSES/natural_neighbour_rebuild/README.md`.

**Logged as Task #32**, `doing`, because the same check has to run on each of the
remaining nine years as `satdat1` produces them.

**Opened a new issue folder**, `ISSUE_ANALYSES/natural_neighbour_rebuild/` — none of
the existing five matched, and rebuild validation will outlive this one year.

**Decided not to assume the carry-through** the spec promises. The comparison
`isequaln`-checks `buoy_time_unix`, `l2eqa_row`, `l2eqa_col`, `buoy_sst`,
`l2eqa_conv_modis_sst`, `l2eqa_amsre_wind_speed`, `l2eqa_local_hour`,
`buoy_platform_type` and the `l2eqa_modis_3x3` validity mask before comparing
anything. All identical, which is what licenses attributing every σ difference to
the AMSR-E column alone; without that check the comparison would have been
suggestive rather than conclusive.

**Three σ triplets rather than two**, so a value change and a sampling change can be
told apart. It earned its keep immediately: the pre-clip σ_AMSR-E gap is 0.0372 °C
across the two files' own row sets but only 0.0031 °C on the 61,269 rows common to
both. 405 rows surviving the old cascade but not the new carry enough outlying
AMSR-E to inflate the old pre-clip variance by 8 %. Reported as sampling, not as a
regridding effect.

**Read only the ten columns the cascade needs**, via `parquetread`'s
`SelectedVariableNames`. The new file is 329 MB against 86 MB, almost all of it the
81-element `regridded_sst_9x9` and `SST_In_9x9` cells, none of which the three-way
analysis touches. The pair reads in well under a minute this way.

**Not done, and it wants Peter's decision.** The natural-neighbour column is NaN on
114,030 rows where the nearest-neighbour column had a value, against 4,590 the other
way — 16.5 % net loss of raw AMSR-E coverage. The cascade loses only 438 rows
(0.55 %) to it because stage 2's 3×3 screen already removed most, so the σ comparison
is unaffected, but the loss is real and repeats in every year. Where those rows sit
geographically, and whether the 4,590 gained have a benign explanation, was not
investigated.

**Per-year clip, not the manuscript's.** `filter_matchups.m` clips all ten years at
once, so neither σ column here is the published number. Both use the same per-year
convention, which is what makes them comparable to each other. The all-years
comparison is queued in Task #32.

### Prompt

> I am creating the new parquets on satdat1. 2002 is finished.  Run a 3-way analysis on the 2002 data--no stratification within the year--for the old parquet and the new parquet. The reason is to make sure that the new version is OK. The 3-way sigmas will not be identical but they should be very close.

### Response

I'll start by locating both parquets and checking where the project stands.

_[Bash: date '+%Y-%m-%d %H:%M %Z' && scutil --get LocalHostName && echo "--- matchups_v2 ---" &…]_

_[Bash: tail -60 STATUS.md]_

The new parquets are on satdat1 — I need to find where. Checking the rebuild spec from the recent commits.

_[Bash: git log --oneline -8 --stat | head -60]_

_[Bash: grep -rn "satdat1" --include=*.md . | head -30]_

_[Bash: grep -n "parquet\|output\|satdat1\|path\|Dropbox" DOCS/matchup_rebuild_spec.md | head -60]_

_[Bash: sed -n 1,60p DOCS/matchup_rebuild_spec.md]_

_[Bash: ls /Volumes/ 2>&1; echo "--- mount ---"; mount | grep -i smb]_

_[Bash: ls -la /Volumes/MODIS_L2_Orbits/PCC-matchups_natural/ 2>&1 | head -20; echo "--- top --…]_

_[Bash: for d in /Volumes/MODIS_L2_Orbits/AQUA /Volumes/MODIS_L2_Orbits/AQUA-not-shared /Volume…]_

_[Bash: echo "=== PCC-matchups_natural ==="; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_…]_

Both parquets are reachable. Opening the session log, then checking what cascade code exists.

_[Bash: ls ISSUE_ANALYSES/Python/ ISSUE_ANALYSES/ 2>&1; echo "--- Matlab ---"; ls ISSUE_ANALYSE…]_

_[Bash: sed -n '/## 2\./,/## 3\./p' DOCS/matchup_rebuild_spec.md | grep -o '<code[^>]*>[a-z0-9_…]_

_[Bash: cd ISSUE_ANALYSES/Matlab && cat filter_matchups.m]_

_[Bash: cd ISSUE_ANALYSES/Matlab && cat three_way_sigma.m iterative_clip.m]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && cat ISSUE…]_

_[Bash: sed -n '/^## 2\./,/^## 4\./p' DOCS/matchup_rebuild_spec.md | sed 's/<[^>]*>//g' | grep …]_

Reading just the needed columns with pyarrow avoids the new file's 81-element cell columns entirely. Checking what's available.

_[Bash: which python3; python3 -c "import pyarrow, numpy, pandas; print('pyarrow', pyarrow.__ve…]_

_[Bash: python3 -c "import pandas,numpy;print('pandas',pandas.__version__)" 2>&1; python3 -c "i…]_

MATLAB is the sanctioned path here (D31), and `parquetread` can select columns. Checking both schemas first.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Row counts match exactly (1,606,530 both). Writing the comparison script — it runs the full §6.2 cascade independently on each file and also isolates value-change from sampling-change on the common rows.

_[Bash: cat > /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANA…]_

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/…]_

_[Bash: ls -lat ~/Dropbox/claude/transcripts/ 2>&1 | head -5; echo "---"; ls -d ~/.claude/proje…]_

Results are in. Setting up the issue folder and bookkeeping.

_[Bash: grep -n "^## \|^### \|Status:" TASKS.md | tail -40]_

_[Skill: markdown-tables]_

_[Bash: grep -c "^## Task #" TASKS.md; grep -o "^## Task #[0-9]*" TASKS.md | tail -3; echo "---…]_

_[Bash: mkdir -p ISSUE_ANALYSES/natural_neighbour_rebuild && cat > ISSUE_ANALYSES/natural_neigh…]_

_[Bash: python3 - <<'EOF' import re,io p='ISSUE_ANALYSES/natural_neighbour_rebuild/README.md' s…]_

Now the bookkeeping: task, session log, LOG.md.

_[Bash: cat >> TASKS.md <<'MDEOF' --- ## Task #32 — Validate the D56 natural-neighbour rebuild …]_

_[Bash: cat > SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md <<'MDEOF' # Session 2026-09-12 …]_

_[Bash: /Users/petercornillon/Git_Repos/claude-config/session-transcript.sh SESSIONS/2026-09-12…]_

## P2 · 2026-09-12 08:29 CEST · Diagnose the lost AMSR-E; 1 km MODIS three-way

### Prompt

> Ask 1: Select 10 cases where the value in the new parquet is nan but present in the old one and determine if the reason is because of insufficient surrounding values to perform the natural interpolation but fine for nearest.
> Ask 2: No need to run comparisons on other years as they finish, we will perform analyses on all of the data when everything is processed, which should give us confidence for the new parquets as a whole.
>
> Other: 
> 1) Run a 3 way analysis on the buoy, 1 km MODIS and AMSR-E; i.e., replace the L2eqa convolved MODIS with the 1 km value nearest the buoy value so that here we are comparing buoy to MODIS on a much closer spatial scale than in the earlier analysis. This is a test run but we will be doing a lot more of this when the new parquet processing has been completed.

### Response

Two threads here. Starting with the regridding code — it defines the NaN condition directly — and the orbit file layout.

_[Bash: ls -d ~/Git_Repos/MODIS_L2 2>&1 && find ~/Git_Repos/MODIS_L2 -name "regrid_AMSRE_to_L2e…]_

_[Bash: date '+%Y-%m-%d %H:%M %Z'; ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/ 2>&1 | head -5]_

_[Bash: cat ~/Git_Repos/MODIS_L2/Functions/General_Functions/regrid_AMSRE_to_L2eqa.m]_

The NaN condition is now explicit: `griddata(...,'natural')` returns NaN outside the convex hull of the AMSR-E points **and** wherever the natural-neighbour stencil touches a NaN AMSR-E cell. Selecting cases and the cheap population-level context first.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Zero loss at both across-track edges and ~10 % in the middle is the opposite of a convex-hull story — but my denominator was all rows, not rows that had an old value. Recomputing, and locating the orbit files.

_[Bash: ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2002/ 2>&1 | head -3; find /Volumes/MODIS_L…]_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

The orbit files carry the AMSR-E native grid, so I can reproduce the regrid exactly. Writing the diagnostic.

_[Bash: cat > ISSUE_ANALYSES/Matlab/diagnose_lost_amsre_cases.m <<'EOF' function D = diagnose_l…]_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Filename date offset was wrong — the orbit number is 6 digits, not 4. Fixing the parse.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/diagnose_lost_amsre_cases.m' s=open(p).rea…]_

8 of 10 are settled — NaN-SST samples in the stencil, never outside the hull. Two cases didn't reproduce locally, so I'll run the full-orbit production call for those, and fix the across-track denominator.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Reduction bug — `dd` is a matrix so `sum` collapsed by column. Fixing and rerunning.

_[Bash: python3 - <<'PYEOF' p='/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-wa…]_

The two scripts disagree about the same arrays — one has a bug. Checking directly rather than guessing.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

**Found it — and it is not what either of us assumed.** `AMSR_E_lon` in the orbit file runs **−85.30 … 364.05**, while `L2eqaLon` is −180…180. The production `griddata` call mixes the two conventions with no reconciliation. Quantifying how far this reaches.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Now I can separate the two mechanisms. Extending the diagnostic to test the longitude branch in the raw frame as well.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/diagnose_lost_amsre_cases.m' s=open(p).rea…]_

The 10 cases are answered, but the longitude bug needs a population estimate — the rebuild is running now. Sampling 100 random lost rows plus 100 kept controls for the branch test.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

While that runs, the 1 km MODIS three-way. Writing it to swap in the nearest-to-buoy 1 km pixel as *M*.

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_1km_modis.m <<'EOF' function R = three_way_1km_mo…]_

_[Bash: tail -20 /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-an…]_

_[Bash: ls -la /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-anal…]_

_[Bash: ps aux | grep -c "[M]ATLAB_R2025b"; ps -o etime=,pid= -p $(pgrep -f "MATLAB_R2025b.*bra…]_

MATLAB's still working on the branch sample. Pulling the pairwise variances from the 1 km run, which is what explains the σ movement.

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch " S=load(fullfile(getenv(…]_

Two concurrent MATLAB instances collided in the licence logger. Harmless — I'll wait for the background job rather than run alongside it.

_[Bash: for i in $(seq 1 28); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "MATL…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "MATL…]_

Still running — the share link is slow. Writing up while it finishes; there's one more check the longitude finding makes necessary.

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

50 minutes for 180 orbit reads over this laptop's slow SMB link is not worth it. Killing it for a smaller sample plus a check the longitude finding makes more urgent: whether the *non-NaN* new values can come from the wrong part of the orbit.

_[Bash: pkill -f "MATLAB_R2025b" ; sleep 3; pgrep -f MATLAB_R2025b >/dev/null && echo "still up…]_

_[Bash: sleep 5; pgrep -f MATLAB_R2025b >/dev/null && pkill -9 -f MATLAB_R2025b; sleep 3; pgrep…]_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Where the new field *has* a value it is demonstrably better than the old one — so the longitude defect costs coverage, not correctness. Now a smaller branch sample, reading only the cells I need.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Writing up the ASK-1 answer while the sample runs.

_[Bash: cat >> ISSUE_ANALYSES/natural_neighbour_rebuild/README.md <<'MDEOF' --- ## Why the new …]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

Writing up the 1 km analysis. The pairwise variances follow exactly from the σ triplet, which is what makes the result interpretable.

_[Bash: mkdir -p ISSUE_ANALYSES/one_km_modis_three_way && cat > ISSUE_ANALYSES/one_km_modis_thr…]_

_[Bash: sed -i '' 's|<col style="width": 74%;">|<col style="width: 74%;">|' ISSUE_ANALYSES/one_…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

The sample landed. Updating the README with it.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/natural_neighbour_rebuild/README.md' s=open(p).re…]_

Now the bookkeeping: tasks, status, session log.

_[Bash: python3 - <<'PYEOF' p='TASKS.md' s=open(p).read() old = """Status: doing — 2002 validat…]_

_[Bash: sed -n '/^## Task #32/,$p' TASKS.md | sed -n '20,50p' | cat -A | sed 's/\$$//' | head -40]_

_[Bash: sed -n '/^## Task #32/,$p' TASKS.md | sed -n '18,42p']_

_[Bash: python3 - <<'PYEOF' p='TASKS.md' s=open(p).read() s=s.replace("""Status: doing — 2002 v…]_

_[Bash: cat >> TASKS.md <<'MDEOF' --- ## Task #33 — The AMSR-E regrid mixes two longitude conve…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md' s=open(p).read() anchor = """**Next on this thread:**…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P2** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_C…]_

_[Bash: grep -n "^## P2" SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md]_

_[Bash: python3 - <<'PYEOF' p='SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md' s=open(p).rea…]_

#### Findings

##### ASK 1 — the answer is two answers

**8 of the 10 cases are exactly your hypothesis.** Natural-neighbour will not step over AMSR-E cells that carry no retrieval; nearest-neighbour reaches past them to a good cell further away. I demonstrated it by running `griddata` twice on each case, rebuilt from the orbit file's own `/Regrid_to_L2eqa/AMSR_E_{lon,lat,SST}`: once with every sample, as production does — which reproduces the stored NaN — and once with the NaN-SST samples removed, which recovers a value within 0.01–0.15 °C of the old one every time. Good AMSR-E SST existed within 50 km in **all ten** cases, so none of this is a data gap. The stencil simply straddles bad cells.

**The other 2 are a bug.** `AMSR_E_lon` and `L2eqaLon` are each stored continuously unwrapped, on **independent branches**, and `regrid_AMSRE_to_L2eqa.m` hands both to one `griddata` call without reconciling them. Orbit 002993 has `AMSR_E_lon` ∈ [−85.29, 363.74] against `L2eqaLon` ∈ [−551.24, −1.77]. At one matchup the L2eqa cell says longitude −63.685 and the nearest AMSR-E sample *in the frame griddata actually uses* is **2,972 km away**; add 360° and it is 4.5 km away, with 95 of 95 samples within 50 km carrying good SST. The query is thrown outside the convex hull by the branch mismatch alone. `griddata` knows nothing about longitude periodicity, so nothing catches it.

Scope: **14 of 2,309 orbits in 2002 lose 100 %** of their AMSR-E matchups — every one of orbit 000884's 934,264 `L2eqa_AMSR_E_SST` cells is NaN. A 50-row sample puts 7 of 25 lost rows on this mechanism against 1 of 25 kept. That is 28 %, but with a 95 % interval of roughly 12–49 % — significant, not pinned. **The defect is upstream**, in the orbit regrid that wrote the `.nc4` files, not in `build_natural_matchups.m`, which reads the field correctly.

**It costs coverage, not correctness** — I checked, because a displaced query could in principle land inside the hull elsewhere and return a value from the wrong part of the orbit. Measured against `native_amsre_sst`, a direct index that cannot be displaced, the new field beats the old on every measure: sd of difference **0.1312 vs 0.1566 °C**, rows beyond 3 °C **25 vs 105**, sd against the buoy 0.8037 vs 0.8109. So P1's σ comparison stands.

One correction to what I told you this morning: the "zero loss at both across-track edges" was my denominator. The *old* field has no values outside columns 20–199 at all — the AMSR-E swath is narrower than MODIS's. Against the right denominator, loss runs 16–17 % through the interior and rises to 24 % at the inner swath edge.

##### The 1 km MODIS three-way — the σ table invites the wrong reading

2002, full cascade, same rows, only *M* changed:

| M | σ_AMSR-E | σ_MODIS | σ_buoy | N |
|---|---|---|---|---|
| convolved L2eqa (~50 km) | 0.3646 | 0.2781 | 0.2406 | 57,999 |
| 1 km nearest the buoy | 0.3934 | 0.3410 | **0.1821** | 57,984 |

σ_buoy dropping 25 % looks like the buoys improving. It isn't. Converting back to pairwise sds via V_AM = σ_A² + σ_M²: AMSR-E−MODIS **0.4586 → 0.5206**, AMSR-E−buoy 0.4368 → 0.4335 (flat, as it must be — neither series changed), MODIS−buoy **0.3677 → 0.3866**.

**Putting MODIS on the buoy's scale makes the MODIS–buoy agreement slightly worse, not better.** The whole movement is in AMSR-E−MODIS, and σ_B = ½(V_AB + V_MB − V_AM) falls only because V_AM rose. The 1 km pixel is nearer the buoy but carries the full 1 km noise with none of the convolution's averaging, and under 5 km that outweighs the representativeness gain.

Worth flagging for the fuller version: with *M* at 1 km and *A* at ~50 km the two no longer estimate the same quantity, so sub-footprint variability is signal in *M* and absent from *A*, and triple collocation books it as random error. These σ are not directly comparable to the manuscript's.

Distance sweep (stage 2 off, where it shows): σ_MODIS falls monotonically 0.451 → 0.364 as the pixel is required nearer the buoy. With the full cascade the distance cut barely matters — stage 2 already forces a close pixel. `SST_In_center` is consistently ~0.03 °C noisier than `regridded_sst_center`, but that is confounded with `SST_In` being quality-masked and `regridded_sst` not.

##### What I did not do

- Did not separate the two NaN mechanisms on a **common** sample — the 8/10 comes from the case diagnosis, the 28 % from a different 50-row sample.
- Killed a 200-row sampling run after 50 minutes unfinished; this laptop's SMB link to the share is the bottleneck. The smaller rerun is what you have.
- Did not chase the one kept row that also showed a branch mismatch — a stored value produced with no AMSR-E sample within 100 km of the query.
- Did not stratify the 1 km analysis at all, including the cloud-edge cut, which is the one that matters most.
- Did not fix anything in `MODIS_L2`.

Files: **ISSUE_ANALYSES/natural_neighbour_rebuild/README.md**, **ISSUE_ANALYSES/one_km_modis_three_way/README.md**, scripts **diagnose_lost_amsre_cases.m** and **three_way_1km_modis.m**.

#### DECISIONS

1. **Logged the longitude defect as Task #33, `todo`** — measured and localized, not fixed. It is in `MODIS_L2`, so fixing it means re-running the orbit regrid and then the matchup rebuild that is running now.
2. **Logged the 1 km work as Task #34, `doing`**, with its own issue folder `one_km_modis_three_way/`, since you said more of it is coming.
3. **Task #32 stood down from per-year checks** per your ASK 2, and now waits on all ten years.
4. **Reported the 1 km result as pairwise differences first**, because the σ triplet on its own reads as "buoys are better", which the data does not support.
5. **Did not draft a `D##`** for the longitude defect — it is a measurement, and what to do about it is your call, which is ASK 1 below.

Not committed — you have not asked.

**ASK 1:** The longitude defect. Fix `regrid_AMSRE_to_L2eqa.m` and re-run — which means restarting the rebuild currently in flight — or accept the ~16 % coverage loss and note it? If you want it recorded as a decision either way, say so and I will write D57.

**ASK 2:** For the fuller 1 km analysis, do you want `regridded_sst_center` as the primary *M* (the field the convolved value derives from), or should the quality-masked `SST_In_center` be primary?

RESPONSE COMPLETE

### Notes

**The answer to ASK 1 is two answers.** 8 of 10 cases are Peter's hypothesis exactly:
natural-neighbour will not step over AMSR-E cells with no retrieval, nearest-neighbour
reaches past them. Demonstrated by running `griddata` twice — once with every sample, as
production does, which reproduces the stored NaN, and once with the NaN-SST samples
removed, which recovers a value within 0.01–0.15 °C of the old one. Good AMSR-E SST
existed within 50 km in **all ten** cases, so none of this is a data gap.

**The other 2 cases are a bug neither of us was looking for.** `AMSR_E_lon` and
`L2eqaLon` are each stored continuously unwrapped on independent branches — orbit 002993
has [−85.29, 363.74] against [−551.24, −1.77] — and `regrid_AMSRE_to_L2eqa.m` hands both
to one `griddata` call without reconciling them. At one matchup the nearest AMSR-E sample
is 2,972 km away in the raw frame and 4.5 km once unwrapped. Logged as Task #33. **It is
upstream of this repo**, in the orbit regrid that wrote the `.nc4` files, not in
`build_natural_matchups.m`, which reads the field correctly.

**Two false starts worth recording so they are not repeated.** The first across-track
table used all rows as the denominator and appeared to show zero loss at both swath
edges; the truth is that the *old* field has no values outside columns 20–199 at all,
because the AMSR-E swath (~1,445 km) is narrower than MODIS's (~2,330 km). And the first
full-orbit reproduction reported no AMSR-E sample within 200 km of the query — that was
the longitude bug showing up in my own diagnostic, which had unwrapped locally while the
comparison script had not. Chasing the disagreement is what found the defect.

**Checked the thing the defect makes necessary:** whether a displaced query can land
inside the hull elsewhere and return a value from the wrong part of the orbit. Measured
against `native_amsre_sst`, a direct index that cannot be displaced — the new field beats
the old on every measure (sd 0.1312 vs 0.1566 °C, rows beyond 3 °C 25 vs 105, sd against
buoy 0.8037 vs 0.8109). **The defect costs coverage, not correctness**, so the σ
comparison from P1 stands.

**Population estimate is deliberately thin.** The first sampling run — 200 rows over ~180
orbits — was killed after 50 minutes unfinished; this laptop's SMB link to the share is
the bottleneck (`MODIS_L2` D20). Rerun at 50 rows reading only the cells needed: 7 of 25
lost rows show the branch mismatch against 1 of 25 kept. The binomial interval on 7/25 is
~12–49 %, and the write-ups say so rather than quoting 28 % as if it were pinned.

**Task #34, the 1 km three-way — the headline sigmas are misleading on their own.**
σ_B falling 0.2406 → 0.1821 looks like the buoys improving. Converting the σ triplets
back to pairwise sds via V_AM = σ_A² + σ_M² shows MODIS−buoy actually *worsens*,
0.3677 → 0.3866, while AMSR-E−buoy is flat as it must be; the whole movement is
AMSR-E−MODIS, +0.062. σ_B falls only because the inversion subtracts V_AM. Reported that
way round in both the task and the issue README, because the raw σ table invites the
wrong reading.

**Decided to report both 1 km fields.** `regridded_sst_center` and `SST_In_center` are
different pixels — different geolocations, up to 0.15° apart — and `SST_In` additionally
requires 0 ≤ `qual_sst` ≤ 1. `SST_In_center` is ~0.03 °C noisier throughout. The field
difference and the quality-mask difference are confounded and I did not separate them.

**Two new issue folders** rather than one: `natural_neighbour_rebuild/` took the ASK-1
diagnosis, and `one_km_modis_three_way/` is new, because Peter said the 1 km work will
continue once the rebuild finishes.

**Per-year validation stood down** at Peter's instruction (ASK 2): the all-years analysis
when processing completes is what will give confidence in the parquets as a whole. Task
#32 stays `doing` and now waits on all ten years.

### Prompt

> Ask 1: Select 10 cases where the value in the new parquet is nan but present in the old one and determine if the reason is because of insufficient surrounding values to perform the natural interpolation but fine for nearest.
> Ask 2: No need to run comparisons on other years as they finish, we will perform analyses on all of the data when everything is processed, which should give us confidence for the new parquets as a whole.
>
> Other: 
> 1) Run a 3 way analysis on the buoy, 1 km MODIS and AMSR-E; i.e., replace the L2eqa convolved MODIS with the 1 km value nearest the buoy value so that here we are comparing buoy to MODIS on a much closer spatial scale than in the earlier analysis. This is a test run but we will be doing a lot more of this when the new parquet processing has been completed.

### Response

Two threads here. Starting with the regridding code — it defines the NaN condition directly — and the orbit file layout.

_[Bash: ls -d ~/Git_Repos/MODIS_L2 2>&1 && find ~/Git_Repos/MODIS_L2 -name "regrid_AMSRE_to_L2e…]_

_[Bash: date '+%Y-%m-%d %H:%M %Z'; ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/ 2>&1 | head -5]_

_[Bash: cat ~/Git_Repos/MODIS_L2/Functions/General_Functions/regrid_AMSRE_to_L2eqa.m]_

The NaN condition is now explicit: `griddata(...,'natural')` returns NaN outside the convex hull of the AMSR-E points **and** wherever the natural-neighbour stencil touches a NaN AMSR-E cell. Selecting cases and the cheap population-level context first.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Zero loss at both across-track edges and ~10 % in the middle is the opposite of a convex-hull story — but my denominator was all rows, not rows that had an old value. Recomputing, and locating the orbit files.

_[Bash: ls /Volumes/MODIS_L2_Orbits/AQUA/SST_Orbits/2002/ 2>&1 | head -3; find /Volumes/MODIS_L…]_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

The orbit files carry the AMSR-E native grid, so I can reproduce the regrid exactly. Writing the diagnostic.

_[Bash: cat > ISSUE_ANALYSES/Matlab/diagnose_lost_amsre_cases.m <<'EOF' function D = diagnose_l…]_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Filename date offset was wrong — the orbit number is 6 digits, not 4. Fixing the parse.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/diagnose_lost_amsre_cases.m' s=open(p).rea…]_

8 of 10 are settled — NaN-SST samples in the stencil, never outside the hull. Two cases didn't reproduce locally, so I'll run the full-orbit production call for those, and fix the across-track denominator.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Reduction bug — `dd` is a matrix so `sum` collapsed by column. Fixing and rerunning.

_[Bash: python3 - <<'PYEOF' p='/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-wa…]_

The two scripts disagree about the same arrays — one has a bug. Checking directly rather than guessing.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

**Found it — and it is not what either of us assumed.** `AMSR_E_lon` in the orbit file runs **−85.30 … 364.05**, while `L2eqaLon` is −180…180. The production `griddata` call mixes the two conventions with no reconciliation. Quantifying how far this reaches.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Now I can separate the two mechanisms. Extending the diagnostic to test the longitude branch in the raw frame as well.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/diagnose_lost_amsre_cases.m' s=open(p).rea…]_

The 10 cases are answered, but the longitude bug needs a population estimate — the rebuild is running now. Sampling 100 random lost rows plus 100 kept controls for the branch test.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

While that runs, the 1 km MODIS three-way. Writing it to swap in the nearest-to-buoy 1 km pixel as *M*.

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_1km_modis.m <<'EOF' function R = three_way_1km_mo…]_

_[Bash: tail -20 /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-an…]_

_[Bash: ls -la /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-anal…]_

_[Bash: ps aux | grep -c "[M]ATLAB_R2025b"; ps -o etime=,pid= -p $(pgrep -f "MATLAB_R2025b.*bra…]_

MATLAB's still working on the branch sample. Pulling the pairwise variances from the 1 km run, which is what explains the σ movement.

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch " S=load(fullfile(getenv(…]_

Two concurrent MATLAB instances collided in the licence logger. Harmless — I'll wait for the background job rather than run alongside it.

_[Bash: for i in $(seq 1 28); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "MATL…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "MATL…]_

Still running — the share link is slow. Writing up while it finishes; there's one more check the longitude finding makes necessary.

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

50 minutes for 180 orbit reads over this laptop's slow SMB link is not worth it. Killing it for a smaller sample plus a check the longitude finding makes more urgent: whether the *non-NaN* new values can come from the wrong part of the orbit.

_[Bash: pkill -f "MATLAB_R2025b" ; sleep 3; pgrep -f MATLAB_R2025b >/dev/null && echo "still up…]_

_[Bash: sleep 5; pgrep -f MATLAB_R2025b >/dev/null && pkill -9 -f MATLAB_R2025b; sleep 3; pgrep…]_

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Where the new field *has* a value it is demonstrably better than the old one — so the longitude defect costs coverage, not correctness. Now a smaller branch sample, reading only the cells I need.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Writing up the ASK-1 answer while the sample runs.

_[Bash: cat >> ISSUE_ANALYSES/natural_neighbour_rebuild/README.md <<'MDEOF' --- ## Why the new …]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

Writing up the 1 km analysis. The pairwise variances follow exactly from the σ triplet, which is what makes the result interpretable.

_[Bash: mkdir -p ISSUE_ANALYSES/one_km_modis_three_way && cat > ISSUE_ANALYSES/one_km_modis_thr…]_

_[Bash: sed -i '' 's|<col style="width": 74%;">|<col style="width: 74%;">|' ISSUE_ANALYSES/one_…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

The sample landed. Updating the README with it.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/natural_neighbour_rebuild/README.md' s=open(p).re…]_

Now the bookkeeping: tasks, status, session log.

_[Bash: python3 - <<'PYEOF' p='TASKS.md' s=open(p).read() old = """Status: doing — 2002 validat…]_

_[Bash: sed -n '/^## Task #32/,$p' TASKS.md | sed -n '20,50p' | cat -A | sed 's/\$$//' | head -40]_

_[Bash: sed -n '/^## Task #32/,$p' TASKS.md | sed -n '18,42p']_

_[Bash: python3 - <<'PYEOF' p='TASKS.md' s=open(p).read() s=s.replace("""Status: doing — 2002 v…]_

_[Bash: cat >> TASKS.md <<'MDEOF' --- ## Task #33 — The AMSR-E regrid mixes two longitude conve…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md' s=open(p).read() anchor = """**Next on this thread:**…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P2** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_C…]_

## P3 · 2026-09-12 13:43 CEST · Does the fix move σ; two 1 km analyses

### Prompt

> Ask 1: Fixing the longitude defect won't change the comparisons in the table will it, it will simply change the number of matchups? If that is correct, let's not restart.
> Ask 2: I would like two different analyses, one for SST_in_center and the other for regridded_sst_center.
>
> Other:
> 1) Histogram the separation of buoy and 1km MODIS.

### Response

Three things here. Checking the repo's existing histogram conventions first.

_[Bash: sed -n '1,60p' ISSUE_ANALYSES/Matlab/modis_3x3_range_hist.m]_

_[Skill: dataviz]_

The dataviz skill is web-oriented; I'll follow the repo's existing MATLAB figure conventions plus its transferable rules (one axis, legend not color-alone, recessive grid). Writing the three pieces.

_[Bash: cat > ISSUE_ANALYSES/Matlab/buoy_modis_separation_hist.m <<'EOF' function R = buoy_modi…]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_1km_modis.m <<'EOF' function R = three_way_1km_mo…]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/lost_rows_sigma_impact.m <<'EOF' function R = lost_rows_sig…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

The 405 dropped rows are far from ordinary — worth knowing. Now the two separate analyses and the histogram.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Two things to fix: I was reporting field availability after the cool-skin term had already NaN'd out rows with no wind. Correcting and rerunning.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_1km_modis.m' s=open(p).read() s=…]_

Rendering the figure to check it before calling it done.

_[Bash: cd ISSUE_ANALYSES/one_km_modis_three_way && sips -s format png --out /tmp/sep.png buoy_…]_

_[Read: /tmp/sep.png]_

The figure is wrong: the two populations differ so much in scale that one axis hides the analysed distribution entirely, and the median labels render vertically over the data. Rebuilding as a 2×2 with each population on its own scale.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && python3 -…]_

_[Bash: sips -s format png --out /tmp/sep2.png ISSUE_ANALYSES/one_km_modis_three_way/buoy_modis…]_

_[Read: /tmp/sep2.png]_

Figure is right now. Rewriting the 1 km README for two separate analyses.

_[Bash: cat > ISSUE_ANALYSES/one_km_modis_three_way/README.md <<'MDEOF' # one_km_modis_three_wa…]_

Now the ASK 1 answer into the rebuild issue, then bookkeeping.

_[Bash: cat >> ISSUE_ANALYSES/natural_neighbour_rebuild/README.md <<'MDEOF' --- ## Would fixing…]_

_[Bash: python3 - <<'PYEOF' p='TASKS.md' s=open(p).read() s=s.replace("""## Task #33 — The AMSR…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md' s=open(p).read() old = """**So the σ comparison above…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P3** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_C…]_

_[Bash: python3 - <<'PYEOF' import re # LOG.md timestamp must match the session log heading, wh…]_

#### Findings

##### ASK 1 — your premise holds, and I measured it rather than assuming it

Two routes by which a fix could have moved the σ, both bounded:

**Rows restored.** The dropped rows still carry the old nearest-neighbour AMSR-E value, so I ran the old cascade with the old *A* on each set. Dropping **all 405** post-cascade rows the new field loses moves σ_A by **−0.0016 °C**, σ_M by −0.0001, σ_B by −0.0004. That is the ceiling on the entire coverage effect; a longitude fix recovers only the branch-mismatch share, about a quarter, so ≈0.0004 °C.

**Values already wrong.** Post-cascade only 104 rows of 61,342 sit more than 0.5 °C from `native_amsre_sst`, 21 beyond 1 °C, 3 beyond 2 °C, **none beyond 3 °C**. Excluding every one moves σ_A by **−0.0006 °C**.

Both are two orders of magnitude under the 0.0032 °C the rebuild itself moves σ_A. **Not restarting**, recorded as such; Task #33 stays open as a `MODIS_L2` defect to fix on its own merits.

**The test turned up something better than the answer to it.** The 405 dropped rows have a raw AMSR-E−buoy sd of **1.90 °C** against 0.50 on the rows the new field keeps, while MODIS−buoy is nearly unchanged (0.45 vs 0.39) — the fault is specifically in *A*. **The natural-neighbour field is screening out bad AMSR-E, not losing good AMSR-E**: these are exactly where nearest-neighbour reached past missing cells for a distant value and got a poor one. That is an argument for the rebuild independent of coverage, and it makes the −0.0016 pessimistic, since a fix would restore rows with *good* values.

##### The separation histogram changed what the 1 km analysis means

**ISSUE_ANALYSES/one_km_modis_three_way/buoy_modis_separation_2002.pdf**

I had assumed the 50 km search ceiling left the scales loosely matched. It doesn't. In the population the analysis actually uses, the pixel is a **median 0.61 km** from the buoy (`regridded_sst_center`, 68.0 % within 1 km) and **0.55 km** (`SST_In_center`, 81.2 % within 1 km) — against 7.26 and 5.24 km over all available rows. It is **stage 2's 3×3 screen, not the search**, that makes the scales match: it won't pass a matchup whose L2eqa neighbourhood is incomplete, which is exactly when the nearest good 1 km pixel is far. So the distance cut is nearly a no-op under the full cascade (≤50 km → ≤10 km costs 7 matchups of 60,524), and the 1 km result is a genuine same-scale comparison.

##### ASK 2 — two separate analyses

Like for like, identical rows, ≤ 5 km:

| M | σ_A | σ_M | σ_B | N |
|---|---|---|---|---|
| convolved (~50 km) | 0.3646 | 0.2781 | 0.2406 | 57,999 |
| `regridded_sst_center` (1 km) | 0.3934 | 0.3410 | 0.1821 | 57,984 |
| convolved (~50 km) | 0.3635 | 0.2786 | 0.2402 | 59,651 |
| `SST_In_center` (1 km) | 0.3945 | 0.3691 | 0.1838 | 59,697 |

Pairwise sds, convolved → 1 km — `regridded`: A−M **+0.062**, A−B flat, M−B **+0.019**. `SST_In`: A−M **+0.082**, A−B flat, M−B **+0.044**. **MODIS–buoy agreement gets worse for both fields**, so the σ_buoy fall to ~0.18 is the inversion redistributing V_AM, not the buoys improving.

**`SST_In_center` is the noisier *M*** by 0.028 °C in σ_MODIS — backwards for the quality-masked field — and the histogram rules out geometry as the explanation: it lands *closer* to the buoy and is still noisier. Field and mask remain confounded; separating them needs `SST_In` unmasked or `regridded_sst` masked, and neither is in the parquet. `regridded_sst_center` is the right primary for the manuscript, being the field the convolved value is built from.

**One number I gave you this morning was wrong:** 1 km field availability "421,660 rows (26.2 %)" was the field *and* AMSR-E wind, because the cool-skin term NaNs out rows with no wind and I measured availability after applying it. The field alone is on **901,318 rows (56.1 %)** and **980,162 (61.0 %)**. Fixed in the function.

##### What I did not do

- Did not separate the two NaN mechanisms on a common sample — still 8/10 from the case diagnosis and ~28 % from a different 50-row sample.
- Did not fix anything in `MODIS_L2`.
- No stratification of the 1 km analysis, including the cloud-edge cut, which is the one that matters most.
- No bootstrap intervals on any of these numbers.
- Did not chase the one kept row with a branch mismatch.

#### DECISIONS

1. **Recorded "do not restart the rebuild"** in Task #33, STATUS and the issue README, with the numbers behind it. Task #33 is `blocked (deferred by decision)`, not closed — it rules out treating the defect as a non-issue for `MODIS_L2` itself.
2. **Rebuilt the separation figure** after the first version put both populations on one 0–50 km axis, which hid the analysed distribution entirely. Now 2×2: populations by row with their own scales, fields by column.
3. **Loaded the `dataviz` skill and largely set it aside** — it targets HTML/SVG charts. Kept what transfers (one axis, no dual scales, legend only for >1 series, recessive grid) and followed `modis_3x3_range_hist.m` for the rest, since that is the repo's own convention.
4. **Held the two-field comparison to the end** of the README rather than interleaving it, since you asked for the analyses kept apart.

Not committed — you have not asked.

**ASK 1:** Should the "do not restart" call go into `DECISIONS.md` as D57? It constrains future work and someone could reasonably try to re-litigate it.

**ASK 2:** For the stratified 1 km work, do you want it on `regridded_sst_center` alone (my recommendation — it is the convolved value's own source, so the comparison is scale-only), or both fields carried through every stratification?

RESPONSE COMPLETE

### Notes

**ASK 1 answered by measurement, not assertion.** Peter's premise — that fixing the
longitude defect changes the matchup count and not the comparisons — holds, and
`lost_rows_sigma_impact.m` tests both routes by which it could have failed. Dropping all
405 post-cascade rows the new field loses moves σ_A by −0.0016 °C, which is the ceiling
on the whole coverage effect; the branch-mismatch share is about a quarter, so ~0.0004.
Excluding every post-cascade row whose AMSR-E value sits more than 0.5 °C from
`native_amsre_sst` moves σ_A by −0.0006. Both are two orders of magnitude under the
0.0032 °C the rebuild itself moves σ_A. **Decision recorded: do not restart.**

**The test turned up something better than the answer to it.** The 405 dropped rows have
a raw AMSR-E−buoy sd of **1.90 °C** against 0.50 on the rows the new field keeps, while
MODIS−buoy is nearly unchanged (0.45 against 0.39) — so the fault is specifically in *A*.
Natural-neighbour is **screening out bad AMSR-E**, not losing good AMSR-E: these are the
places where nearest-neighbour reached past missing cells for a distant value and got a
poor one. That is an argument for the rebuild independent of the coverage question, and
it makes the −0.0016 pessimistic, since a fix would restore rows carrying *good* values
rather than the bad old ones.

**Corrected a number I had reported this morning.** The 1 km field availability I gave as
"421,660 rows (26.2 %)" was the field **and** AMSR-E wind, because the cool-skin term is
NaN wherever wind is missing and I had measured availability on the already-corrected
value. The field alone is on 901,318 rows (56.1 %) for `regridded_sst_center` and 980,162
(61.0 %) for `SST_In_center`. The function now measures availability on the raw field and
reports the wind-restricted count separately.

**The separation histogram changed what the 1 km analysis means.** I had assumed the
50 km search ceiling left the scales only loosely matched. In the analysed population the
pixel is a **median 0.61 km** from the buoy (`regridded`) and 0.55 km (`SST_In`), against
7.26 and 5.24 km over all available rows — stage 2's 3×3 screen forces it, since it will
not pass a matchup whose L2eqa neighbourhood is incomplete, which is exactly when the
nearest good 1 km pixel is far. So the distance cut in the tables is nearly a no-op, and
the 1 km result is a genuine same-scale comparison rather than an approximate one.

**First version of the figure was wrong and was rebuilt.** Available and analysed were
drawn on one 0–50 km axis; the analysed distribution collapsed into the first bin and the
median labels rendered vertically across the data. Redrawn as 2×2 — populations by row
with their own x-scales (0–50 km and 0–10 km), fields by column, one series per panel so
the title carries identity and no legend is needed.

**It also partly un-confounded the two fields.** `SST_In_center` is the noisier *M* by
0.028 °C in σ_MODIS, which is backwards for the quality-masked field. The histogram rules
out geometry as the explanation: `SST_In` lands **closer** to the buoy (81.2 % against
68.0 % within 1 km) and is still noisier. Field and mask remain confounded with each
other, and separating those needs data the parquet does not carry.

**Ran the two fields as genuinely separate analyses** rather than two columns, per ASK 2.
`three_way_1km_modis(2002,'regridded')` or `'SST_In'` runs one alone; the README is two
top-level sections with the cross-comparison held to the end.

**Loaded the `dataviz` skill and then largely set it aside.** It is written for HTML/SVG
charts — CDN palettes, hover layers, a JS validator — and this is a MATLAB PDF for an
issue folder. Kept what transfers: one axis per panel, no dual scales, legend only where
there is more than one series, recessive grid, selective labels. Followed
`modis_3x3_range_hist.m` for everything else, since that is the repo's own convention.

### Prompt

> Ask 1: Fixing the longitude defect won't change the comparisons in the table will it, it will simply change the number of matchups? If that is correct, let's not restart.
> Ask 2: I would like two different analyses, one for SST_in_center and the other for regridded_sst_center.
>
> Other:
> 1) Histogram the separation of buoy and 1km MODIS.

### Response

Three things here. Checking the repo's existing histogram conventions first.

_[Bash: sed -n '1,60p' ISSUE_ANALYSES/Matlab/modis_3x3_range_hist.m]_

_[Skill: dataviz]_

The dataviz skill is web-oriented; I'll follow the repo's existing MATLAB figure conventions plus its transferable rules (one axis, legend not color-alone, recessive grid). Writing the three pieces.

_[Bash: cat > ISSUE_ANALYSES/Matlab/buoy_modis_separation_hist.m <<'EOF' function R = buoy_modi…]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_1km_modis.m <<'EOF' function R = three_way_1km_mo…]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/lost_rows_sigma_impact.m <<'EOF' function R = lost_rows_sig…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

The 405 dropped rows are far from ordinary — worth knowing. Now the two separate analyses and the histogram.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Two things to fix: I was reporting field availability after the cool-skin term had already NaN'd out rows with no wind. Correcting and rerunning.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_1km_modis.m' s=open(p).read() s=…]_

Rendering the figure to check it before calling it done.

_[Bash: cd ISSUE_ANALYSES/one_km_modis_three_way && sips -s format png --out /tmp/sep.png buoy_…]_

_[Read: /tmp/sep.png]_

The figure is wrong: the two populations differ so much in scale that one axis hides the analysed distribution entirely, and the median labels render vertically over the data. Rebuilding as a 2×2 with each population on its own scale.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && python3 -…]_

_[Bash: sips -s format png --out /tmp/sep2.png ISSUE_ANALYSES/one_km_modis_three_way/buoy_modis…]_

_[Read: /tmp/sep2.png]_

Figure is right now. Rewriting the 1 km README for two separate analyses.

_[Bash: cat > ISSUE_ANALYSES/one_km_modis_three_way/README.md <<'MDEOF' # one_km_modis_three_wa…]_

Now the ASK 1 answer into the rebuild issue, then bookkeeping.

_[Bash: cat >> ISSUE_ANALYSES/natural_neighbour_rebuild/README.md <<'MDEOF' --- ## Would fixing…]_

_[Bash: python3 - <<'PYEOF' p='TASKS.md' s=open(p).read() s=s.replace("""## Task #33 — The AMSR…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md' s=open(p).read() old = """**So the σ comparison above…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P3** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_C…]_

## P4 · 2026-09-12 15:14 CEST · Confirm N-only; write D57 and D58

### Prompt

> Ask 1: I'm a little confused. First, I don't see a D57 in DECISIONS.ms. Second, does the restart only gain us in the number of matchups; it doesn't effect the 3-way analysis, right? This was the focus of my previous question, for which I think you said I was correct. If no impact on the estimates, I would prefer to not restart at this point--I can continue writing the papers and restart the run with the fixes, going to a new parquet filename. This would mean just dropping in the new numbers when rerun but, likely not change and of the discussion.
> Ask 2: When we do the stratified work, it will likely be on regridded_sst_center only.

### Response

_[Bash: sed -n '/^### D56/,$p' DECISIONS.md | head -40; echo "=== last line count ==="; wc -l D…]_

Clear enough to record. Writing both decisions.

_[Bash: cat >> DECISIONS.md <<'MDEOF' ### D57. Do not restart the rebuild for the longitude def…]_

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""Status: blocked (on n…]_

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/natural_neighbour_rebuild/README.md'; s=open(p).r…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-12 14…]_

**On D57 — that confusion was my fault.** P3's ask was *whether* to write D57, not a report that I had. Nothing was written, so there was nothing to find. It exists now, along with D58.

**Yes, you are correct, and here it is at the precision that matters.** A fix moves **N only**.

| | σ_AMSR-E effect |
|---|---|
| Remove *all* 405 post-cascade rows the new field drops | −0.0016 °C (the ceiling) |
| The longitude-defect share of those, ~a quarter | ≈ **0.0004 °C** |
| Exclude every row >0.5 °C from `native_amsre_sst` (104 of 61,342) | −0.0006 °C |
| For scale: what nearest→natural itself moves σ_AMSR-E | 0.0032 °C |
| For scale: the precision the manuscript reports σ to | **0.01 °C** |

Both routes sit more than an order of magnitude below your last reported digit. **No reported σ changes, and no discussion changes.**

One thing worth being explicit about, since it affects your writing plan: **N changes either way.** The rebuild alone takes post-cascade N from 61,674 to 61,342 on 2002; the longitude fix would add back roughly a hundred of those. So the cascade table and the `\num{}` counts are a one-time edit whenever you swap generations — the fix does not create a second round of it.

Your plan is the right one, and the **new parquet filename is the load-bearing part** — I recorded it as such. Overwriting `PCC-matchups_natural/` would leave no way to tell which generation produced a given number, and the two differ in exactly the quantity that moves.

**Recorded as D57 and D58 — object if either is wrong:**

- **D57** — the rebuild is not restarted; the fix goes in later to a new parquet filename, the two generations coexist, you write against the current numbers meanwhile. Live tension noted: the σ bound is measured on **2002 only**. The mechanism is geometric, so I would not expect a different sign or scale elsewhere, but the other nine years are unmeasured.
- **D58** — the stratified 1 km work carries `regridded_sst_center` only. The reason I put in the entry is not that `SST_In_center` is noisier but that it is *uninterpretable*: it differs from the convolved *M* in provenance, quality masking and which pixel it lands on, all at once, whereas `regridded_sst` is the field the convolved value is built from, so the two differ in scale alone. `SST_In_center` stays in the issue README as a 2002 reference point. The field-versus-mask confound is recorded as a live tension, not resolved — that would need `SST_In` unmasked or `regridded_sst` masked, and neither is in the parquet.

I went slightly beyond your "likely" on ASK 2 by writing it as settled. If you want it left provisional, say so and I will soften D58.

**Nothing was recomputed this turn** — every number above comes from the runs in the previous one.

#### DECISIONS

1. **Wrote D57 and D58** rather than asking again, since you stated the call on the restart and the field choice.
2. **Task #33 restated as `blocked (deferred by D57)`** — deferred, not closed, so it stays visible as a `MODIS_L2` defect.
3. **Task #34 and STATUS updated** to name D58 and drop `SST_In_center` from the forward plan.
4. **Noted the ASK-numbering lesson in the session log** — naming a specific `D##` in an ask reads as a report that it exists.

Not committed — you have not asked.

RESPONSE COMPLETE

### Notes

**The confusion was mine to cause.** P3's ASK 1 asked *whether* the do-not-restart call
should become D57; it did not say it had been written, and nothing was written. Peter
went looking for a D57 that never existed. The lesson is that an ASK naming a specific
`D##` reads as a report that the entry is there — if the number is going to be named, it
should either already exist or the ask should avoid the number.

**Confirmed, and stated at the precision that matters.** A fix moves **N only**. The σ
ceiling is 0.0016 °C (removing all 405 dropped rows) and the realistic figure ≈0.0004;
the manuscript reports σ to 0.01 °C, so the effect is more than an order of magnitude
below the last reported digit and two orders below the 0.0032 °C the nearest→natural
change itself produces. The earlier answer said "bounded below 0.002 °C", which is true
but leaves the reader to compare it against the reported precision themselves — this is
the comparison that actually answers the question.

**The one thing that does change is N — and it was already changing.** The rebuild moves
post-cascade N from 61,674 to 61,342 on 2002 regardless of the defect; a fix would add
back roughly a hundred of those. So Peter's "drop in the new numbers" is a change to the
cascade table and the `\num{}` counts either way, and the longitude fix does not add a
separate round of edits.

**D57 records the new-filename part deliberately**, because it is the load-bearing half.
Overwriting `PCC-matchups_natural/` would leave no way to tell which generation produced
a given number, and the two generations differ in exactly the quantity that changes.

**D58 goes further than ASK 2 asked.** Peter said the stratified work will "likely" be on
`regridded_sst_center` only; the decision records it as settled along with the reason,
which is that `regridded_sst` is the field the convolved *M* is built from, so the 1 km
and convolved numbers differ in scale alone. `SST_In_center` differs in provenance, in
quality masking and in which pixel it lands on, all at once. Its noisiness is not the
argument — the uninterpretability is; and the separation histogram is what rules out
geometry as the explanation for the noise, since `SST_In` lands closer to the buoy and is
still worse. The confound is recorded as a live tension rather than resolved, because
resolving it needs data the parquet does not carry.

**Nothing was recomputed this turn.** Every number cited comes from P3's runs
(`lost_rows_sigma_impact_2002.mat`, `three_way_1km_2002.mat`,
`buoy_modis_separation_2002.mat`); this was bookkeeping and a confirmation.

### Prompt

> Ask 1: I'm a little confused. First, I don't see a D57 in DECISIONS.ms. Second, does the restart only gain us in the number of matchups; it doesn't effect the 3-way analysis, right? This was the focus of my previous question, for which I think you said I was correct. If no impact on the estimates, I would prefer to not restart at this point--I can continue writing the papers and restart the run with the fixes, going to a new parquet filename. This would mean just dropping in the new numbers when rerun but, likely not change and of the discussion.
> Ask 2: When we do the stratified work, it will likely be on regridded_sst_center only.

### Response

_[Bash: sed -n '/^### D56/,$p' DECISIONS.md | head -40; echo "=== last line count ==="; wc -l D…]_

Clear enough to record. Writing both decisions.

_[Bash: cat >> DECISIONS.md <<'MDEOF' ### D57. Do not restart the rebuild for the longitude def…]_

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""Status: blocked (on n…]_

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/natural_neighbour_rebuild/README.md'; s=open(p).r…]_

## P5 · 2026-09-12 15:50 CEST · One table for all six three-way comparisons

### Prompt

> Write an md file that summarizes the different 3-way comparisons. Make sure that it is clear exactly what is being compared. I'd like one table with old parquet buoy-convolved MODIS-AMSR-E (nearest), new parquet buoy-convolved MODIS-AMSR-E (natural), new parquet from here on (natural) buoy-L2eqa_ MODIS-AMSR-E, buoy-1km regridded MODIS-AMSR-E, buoy-1km-SST_In MODIS-AMSR-E and buoy-1km regridded MODIS-convolved MODIS

### Response

Row 3 (`l2eqa_modis_sst`, the 10 km cell average without footprint convolution) and row 6 (two MODIS sources) are both new — I need to run them. Confirming the field definitions first.

_[Bash: sed -n '/^## 1\./,/^## 2\./p' DOCS/matchup_rebuild_spec.md | sed 's/<[^>]*>//g' | grep …]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_comparison_table.m <<'EOF' function R = three_way…]_

All six ran, and configuration 3 turns out to be the interesting one. Writing the summary.

_[Bash: cat > DOCS/three_way_comparisons.md <<'MDEOF' # Three-way comparisons — what has been r…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript grep -n 'wid…]_

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""- Once all ten exist,…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-12 16…]_

#### Findings

**DOCS/three_way_comparisons.md** — one table with your six configurations, on 2002, plus a definitions table that names the exact parquet column behind every source so there is no ambiguity about what is being compared.

**Two of the six had never been run**, so this was not just a write-up. Configuration 3 is `l2eqa_modis_sst`, the ~10 km L2eqa cell average *without* the footprint convolution — a distinct column from `l2eqa_conv_modis_sst`. Configuration 6 is the two-MODIS triplet.

Common rows (intersection of all six, 61,249 entering), σ in the order the triplet is named:

| # | pq | source 1 | source 2 | source 3 | σ₁ | σ₂ | σ₃ | sd 1−2 | sd 2−3 | N |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | old | AMSR-E nearest | convolved MODIS | buoy | 0.3654 | 0.2813 | 0.2397 | 0.4611 | 0.3696 | 59,980 |
| 2 | new | AMSR-E natural | convolved MODIS | buoy | 0.3633 | 0.2803 | 0.2403 | 0.4589 | 0.3692 | 59,960 |
| 3 | new | AMSR-E natural | L2eqa MODIS 10 km | buoy | 0.3811 | 0.3055 | **0.1986** | 0.4884 | **0.3643** | 59,826 |
| 4 | new | AMSR-E natural | 1 km regridded | buoy | 0.3912 | 0.3436 | 0.1835 | 0.5207 | 0.3895 | 59,913 |
| 5 | new | AMSR-E natural | 1 km SST_In | buoy | 0.3940 | 0.3718 | 0.1858 | 0.5417 | 0.4156 | 60,049 |
| 6 | new | convolved MODIS | 1 km regridded | buoy | *0.1169* | *0.1683* | *0.3555* | 0.2049 | 0.3933 | 59,257 |

##### The scale sequence is not monotonic, and it complicates the 1 km story

Holding everything but MODIS's scale fixed, rows 2 → 3 → 4:

| MODIS scale | sd(AMSR-E − MODIS) | sd(MODIS − buoy) |
|---|---|---|
| ~50 km convolved | 0.4589 | 0.3692 |
| ~10 km L2eqa cell | 0.4884 | **0.3643** |
| 1 km pixel | 0.5207 | 0.3895 |

**sd(MODIS − buoy) has a minimum at ~10 km.** The 10 km cell average matches a point buoy better than either the AMSR-E-footprint convolution or a single 1 km pixel — so **the 1 km analysis overshoots the optimum**, by 0.025 °C. "Closer in scale to the buoy" and "agrees better with the buoy" turn out not to be the same thing, which is the opposite of what the framing in my earlier answer implied. Meanwhile sd(AMSR-E − MODIS) rises monotonically — that is the scale-mismatch term, and it is what drives σ_buoy down through the inversion. It bears on how §7.1's representativeness argument is put.

##### The scale term is additive in variance, and row 6 measures it directly

σ_MODIS rises 0.2803 → 0.3436 from 50 km to 1 km, which is √(0.3436² − 0.2803²) = **0.199 °C** in quadrature. Row 6 measures the convolved-to-1 km difference **directly** as **0.2049 °C**, with the shared retrieval error cancelling. Agreement to 3 % says the extra dispersion at 1 km really is a scale term adding in variance.

##### Row 6 makes D13 concrete — and its σ must not be lifted

Two MODIS-derived sources break the uncorrelated-error assumption outright: the convolved value is built from the very pixels the 1 km value is drawn from. The failure is visible — the shared error cancels, so sd(1−2) collapses to 0.2049 against 0.4589 for a genuine AMSR-E–MODIS pair; the inversion has nowhere to put the remainder but the buoy, **inflating σ_buoy 48 % to 0.3555**, and deflating both MODIS σ to 0.117 and 0.168. That is exactly the upward bias on σ_buoy that D13 warns about, driven to correlation near one. Its σ are italicised in the doc with the warning attached.

Two other things in the doc worth knowing: pairwise sds are **measured from the data**, not derived from the σ triplet, so the triple-collocation identity is a check rather than an assumption (it agrees to four decimals on row 2, and row 6 is precisely where it would not). And sd(convolved − buoy) reads 0.3692 in row 2 but 0.3742 in row 6 on the same rows — the clip is on a different difference in each, so different rows survive. The doc says so rather than leaving you to doubt the table.

##### What I did not do

2002 only, per-year clip — the doc must be regenerated when all ten years exist, noted in Tasks #32 and #34. Nothing stratified. No bootstrap. Whether the 10 km optimum survives across years, seasons and cloud-edge strata is unmeasured, and is now a named open question under #34.

#### DECISIONS

1. **Put the doc in `DOCS/`**, not an issue folder, since it spans two issues — titled descriptively like `DOCS/matchup_rebuild_spec.md`; D37's filename-and-repo title rule covers the spine files, not `DOCS/` documents.
2. **Made the common-row table primary** and kept an own-row version — the common-row one is what answers "what is being compared", since only the fields differ.
3. **Measured the pairwise sds instead of deriving them**, which is what let row 6's assumption violation show up as an inconsistency rather than hide inside a self-consistent identity.
4. **Recorded the 10 km optimum as an open question under Task #34** rather than acting on it — it may change how §7.1 is framed, and that is yours to judge.

Not committed — you have not asked.

**ASK 1:** The 10 km optimum is the one result here that could touch the manuscript's argument. Do you want it chased next — is it robust across years and cloud-edge strata — or parked until the full rebuild is in?

RESPONSE COMPLETE

### Notes

**Two of the six configurations had not been run before**, so this was not just a
write-up. Configuration 3 is `l2eqa_modis_sst` — the ~10 km L2eqa cell average
**without** the AMSR-E footprint convolution, which is a distinct parquet column from
`l2eqa_conv_modis_sst` and had never been used as *M*. Configuration 6 is the
buoy / 1 km-regridded / convolved-MODIS triplet, which puts two MODIS-derived sources in
one inversion.

**Configuration 3 produced the most interesting result of the day, and it complicates
the 1 km story.** Holding everything but MODIS's scale fixed, sd(MODIS − buoy) is 0.3692
at ~50 km, **0.3643 at ~10 km**, 0.3895 at 1 km — a **minimum at 10 km**. The 10 km cell
average matches a point buoy better than either the footprint convolution or a single
1 km pixel, so **the 1 km analysis overshoots the optimum**. Meanwhile sd(AMSR-E − MODIS)
rises monotonically, 0.4589 → 0.4884 → 0.5207, which is the scale-mismatch term and what
drives σ_buoy down through the inversion. "Closer in scale to the buoy" and "agrees
better with the buoy" are not the same thing, which is the opposite of what P3's framing
implied. It bears on §7.1's representativeness argument.

**Configuration 6 turned out to be worth more than expected.** It was included as one of
Peter's six and it breaks the uncorrelated-error assumption outright — the convolved
value is built from the very pixels the 1 km value is drawn from. The failure is
textbook and visible: the shared error cancels, so sd(1−2) collapses to 0.2049 °C
against 0.4589 for a genuine AMSR-E–MODIS pair; the inversion has nowhere to put the
remainder but the buoy, inflating σ_buoy to 0.3555 (48 % high); and both MODIS σ deflate
to 0.117 and 0.168. **That is D13's caveat made concrete** — the upward bias on σ_buoy
the paper warns about, driven to correlation near one rather than the small residual it
worries over. Reported in italics with the warning attached, so nobody lifts those σ.

**And it yields one genuinely useful assumption-free number.** sd(convolved − 1 km) =
**0.2049 °C** is a direct measurement of the MODIS scale term between ~50 km and 1 km,
with shared retrieval error cancelling. It cross-checks the inversion: σ_MODIS rises
0.2803 → 0.3436 across the same scale change, which is √(0.3436² − 0.2803²) = 0.199 °C
in quadrature. Agreement to 3 % says the extra dispersion really is a scale term adding
in variance, not something about the retrieval.

**Pairwise sds are measured from the data, not derived from the σ triplet.** In P3 I
derived them via V_AM = σ_A² + σ_M², which is exact but only where the inversion is
self-consistent — and configuration 6 is precisely where it is not. Measuring them makes
the triple-collocation identity a check rather than an assumption, and the check is
printed for configuration 2 (agrees to four decimals).

**Both a common-row and an own-row table.** The common-row version is primary because it
is the one that answers "what is being compared" — all six on the intersection of every
cascade, 61,249 rows, so only the fields differ. The own-row version is what each
analysis would report standing alone.

**One apparent inconsistency documented rather than smoothed over.** sd(convolved MODIS
− buoy) reads 0.3692 in row 2 and 0.3742 in row 6 on the same row set, because the clip
is on a different difference in each (59,960 rows survive one, 59,257 the other). A
careful reader would notice and doubt the table, so the doc says it.

**Put in `DOCS/` rather than an issue folder**, since it spans two issues, and titled
descriptively like `DOCS/matchup_rebuild_spec.md` — D37's filename-and-repo title rule
applies to the spine files, not to `DOCS/` documents.

**Not done:** the doc is 2002-only with a per-year clip, so it has to be regenerated when
all ten years exist; noted in the remaining lists of Tasks #32 and #34. Nothing is
stratified. Whether the 10 km optimum is robust across years, seasons and cloud-edge
strata is unmeasured, and is now a named open question under Task #34.

### Prompt

> Write an md file that summarizes the different 3-way comparisons. Make sure that it is clear exactly what is being compared. I'd like one table with old parquet buoy-convolved MODIS-AMSR-E (nearest), new parquet buoy-convolved MODIS-AMSR-E (natural), new parquet from here on (natural) buoy-L2eqa_ MODIS-AMSR-E, buoy-1km regridded MODIS-AMSR-E, buoy-1km-SST_In MODIS-AMSR-E and buoy-1km regridded MODIS-convolved MODIS

### Response

Row 3 (`l2eqa_modis_sst`, the 10 km cell average without footprint convolution) and row 6 (two MODIS sources) are both new — I need to run them. Confirming the field definitions first.

_[Bash: sed -n '/^## 1\./,/^## 2\./p' DOCS/matchup_rebuild_spec.md | sed 's/<[^>]*>//g' | grep …]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_comparison_table.m <<'EOF' function R = three_way…]_

All six ran, and configuration 3 turns out to be the interesting one. Writing the summary.

_[Bash: cat > DOCS/three_way_comparisons.md <<'MDEOF' # Three-way comparisons — what has been r…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript grep -n 'wid…]_

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""- Once all ten exist,…]_

## P6 · 2026-09-13 16:04 CEST · Four years, shared N, bootstrap; the 10 km question

### Prompt

> Ask 1: Before coming to any conclusions, redo the above analysis for all of the complete years--2002, 2003, 2006 and 2009. When you do this, do it such that the number of matchups is the same across all 6 combinations, likely #6, which had 59,257 for 2002 but maybe not, we'll see.
>
> Other:
> 1) is the time between the end of 2002 and the end of 2003, what to expect for the time to process one year? I guess that a better way to ask the question is "How long do you think it will take to finish all of the processing?
> 2) As part of redoing everything, also add on a bootstrap extimate to each of the errors in the table. 
> 3) Does a 10 km minimum make sense.
> 4) Redo the md file with the new data.
> 5) I'm thinking that the headline sigmas should move from those obtained over the entire dataset to those obtained for the cleanest case?

### Response

Checking what's finished and the timing evidence before starting the run.

_[Bash: ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/ 2>&1; echo "=== logs ==="; l…]_

Share has dropped — remounting.

_[Bash: mount | grep -i smb; echo "--- volumes ---"; ls /Volumes/ 2>&1]_

_[Bash: osascript -e 'try mount volume "smb:<orbit-archive-share>" end try…]_

_[Bash: ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/ 2>&1; echo "=== logs (newest…]_

2002, 2003, 2006, 2009 are all complete; 2004, 2007, 2010 are running. Checking memory before pulling four years.

_[Bash: sysctl -n hw.memsize | awk '{printf "RAM: %.0f GB\n", $1/1073741824}'; vm_stat | head -…]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m <<'EOF' function R = three…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

While that runs — the timing question. Getting exact timestamps.

_[Bash: cd /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural && stat -f "%Sm %N" -t "%Y-%m-%d …]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

Computing the processing-time projection precisely while the analysis runs.

_[Bash: python3 - <<'PYEOF' from datetime import datetime, timedelta f="%Y-%m-%d %H:%M:%S" star…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

Pooled N is identical at 932,750 across all six, and the 10 km minimum survives. Reading the full output including the per-year breakdown.

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

_[Bash: F=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-…]_

2002 and 2003 are missing from the captured log. Pulling them from the saved struct instead.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Intermittent licence-logger crash at MATLAB startup — retrying.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: python3 -c "import h5py;print('h5py',h5py.__version__)" 2>&1 | tail -1; ls ~/matlab_cra…]_

MATLAB's licence logger is crashing repeatedly at startup. The `.mat` is v7.3 (HDF5), so I'll read it with h5py instead.

_[Bash: python3 - <<'PYEOF' import h5py, numpy as np, os p=os.path.expanduser('~/Dropbox/Data/M…]_

Three of four years show the 10 km minimum, but **2002 reverses it** — and 2002's sign also flipped when I changed the clip convention. That needs testing before any conclusion. Checking MATLAB will start.

_[Bash: for i in 1 2 3 4; do r=$(arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch …]_

MATLAB is fine — the crashes are intermittent. Rebuilding with a cache so re-analysis is instant, and testing all three clip conventions.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m' s=open(p…]_

While that runs — the physics of Other 3, and my view on Other 5. Checking the run.

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

Decisive. Pulling the complete final numbers.

_[Bash: python3 - <<'PYEOF' import h5py, numpy as np, os p=os.path.expanduser('~/Dropbox/Data/M…]_

Everything checks out internally (rows 2–5 share sd(A−buoy) = 0.4197 exactly, as they must). Rewriting the summary.

_[Bash: cat > DOCS/three_way_comparisons.md <<'MDEOF' # Three-way comparisons — what has been r…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() s=s.replace("√(…]_

Now the bookkeeping and the two judgement questions.

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""### Configuration 3 c…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() old = """### All six three-way conf…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-13 16…]_

#### Findings

**DOCS/three_way_comparisons.md** rewritten over the four complete years, all six configurations on **one identical row set, N = 932,750**, every σ with a bootstrap interval.

Pooled, natural-AMSR-E / convolved-MODIS / buoy: σ_AMSR-E **0.3582**, σ_MODIS **0.2668**, σ_buoy **0.2188**. Not the published numbers — the row set is restricted to rows where all six configurations exist *and* all six clips agree, which is most of why σ_buoy sits at 0.219 against 0.24.

To get identical N I had to choose a clip convention, so I tested three (own clip per configuration; the six intersected; configuration 2's applied to all). That turned out to matter.

##### ASK 1 — you were right to wait. The answer split in two.

| year | N | 10 km − 50 km | 1 km − 50 km |
|---|---|---|---|
| 2002 | 57,644 | **+0.0020** [+0.0004,+0.0035] | +0.0183 |
| 2003 | 146,362 | −0.0065 [−0.0076,−0.0056] | +0.0078 |
| 2006 | 379,457 | −0.0049 [−0.0055,−0.0043] | +0.0092 |
| 2009 | 348,976 | −0.0059 [−0.0065,−0.0053] | +0.0091 |
| pooled | 932,750 | −0.0051 [−0.0055,−0.0047] | +0.0096 |

- **"1 km is worse than 50 km" is solid** — positive in all four years under all three clip conventions. Going to 1 km makes the buoy comparison worse, always.
- **"10 km beats 50 km" holds in the three full years** under every convention, −0.005 to −0.013. **2002 reverses it**, and 2002 is the only year whose sign flips with clip convention (−0.0049 own-clip, +0.0020 intersected, +0.0030 reference). It is the half year and the smallest sample.
- The **magnitude** roughly doubles under the own-clip convention (pooled −0.0105 vs −0.0051), so the sign is robust and the size is not.

##### Other 3 — yes, a minimum makes sense; a monotonic curve would have been the surprise

Var(M_L − B) = R(L) + N(L) + σ_B², with representativeness R rising in L and MODIS noise N falling as 1/N_eff. A rising plus a falling term has an interior minimum generically. The magnitudes check out: 1 km → 10 km removes 0.0101 °C², implying ~0.10 °C of uncorrelated single-pixel MODIS noise; 10 km → 50 km adds 0.0035 °C², ~0.06 °C net of SST structure. Both plausible.

**But three scales cannot locate a minimum.** All that follows is that it lies between 1 and 50 km and that 10 km beats both ends. Logged as Task #35 — and the test needs **no new processing**: `l2eqa_modis_3x3` gives ~30 km and `regridded_sst_9x9` ~9 km, making five scales from columns already in the parquet.

**A confound I could not quantify:** the 10 km and 50 km values are centred on the matched L2eqa cell, the 1 km value on the buoy (median 0.60 km). It works *against* the result — better centring favours 1 km, which loses anyway — so the scale effect is if anything understated. `distance_km` was never read.

**I withdrew a claim from the 2002-only version.** The scale term looked cleanly additive in variance (quadrature 0.199 vs 0.2049 measured, 3 % agreement). Over four years it **fails at 35 %** — 0.155 vs 0.2100. One year of agreement was coincidence.

##### Other 1 — timing

Fitted on the three full years: **hours ≈ 15.5 + 0.027 × MB**, residuals under 0.5 h. The intercept is per-orbit cost, which is why the 2002 half year took 10.05 h rather than the 17.8 h the fit predicts.

Your guess was right for that worker: the **21.0 h between the end of 2002 and the end of 2003 was one year** — it claimed 2003 the minute it finished 2002. It is at the fast end; a full year is **21–33 h** with three workers contending (2006 27.8 h, 2009 31.2 h).

**All ten projected ~2026-09-15 13:00 CEST**, about two days out. Likely conservative — the fit was made entirely under three-way I/O contention, and the last years run with fewer workers. One thing to watch: every file in `logs/` still carries its launch mtime, so nothing has flushed since 09-11; the parquets are on schedule so it is presumably buffering, but the logs won't show you a stall.

##### Other 2 — the bootstrap answered a different question than the one asked

B = 1000, percentile, **paired resamples** across configurations so the differences above are testable. The intervals come out at **±0.0007 °C** on σ_AMSR-E at N ≈ 10⁶. Meanwhile the same quantity ranges **0.3505–0.3630 across the four years**.

The year-to-year spread is an order of magnitude wider than the bootstrap interval. That is direct measured evidence for the pseudo-replication concern in Task #2 / D12. Until a block bootstrap exists, **between-year spread is the more honest error bar**, and anyone taking ±0.0007 at face value will be badly misled.

##### Other 5 — I'd recommend against it

Five reasons, strongest first:

1. **It breaks the Gentemann comparison**, which is a load-bearing part of the paper. The argument is that the L3 σ_MODIS ≈ 0.38 matches *our cloud-edge ceiling* — that needs the full-dataset value and the ceiling both, and readers will compare a clean-stratum headline against L3 numbers that are not clean-stratum.
2. **The headline triple would become incoherent in provenance.** The cloud-edge effect is MODIS-specific; σ_AMSR-E is flat against ΔT₃ₓ₃ (D50/D51/D54). Restricting would move σ_MODIS a lot and the others almost not at all.
3. **"Cleanest" is a choice**, and a headline that depends on it invites "why this cut?" — and makes every downstream number conditional on it.
4. **It describes a product nobody uses.** Users of MODIS L2 SST get all cloud conditions.
5. **N = 2,892,670 is an asset** that the Tsamalis threshold work (Task #23) supports. A clean decile drops it by an order of magnitude and reopens that question for every stratified result.

**What I'd do instead:** keep the full-dataset σ as the headline and lead the abstract with the *range* (σ_MODIS ≈ 0.29 clear-sky → 0.38 cloud-edge). The dependence is the contribution; no single number carries it, and the range foregrounds it without giving up comparability.

##### Not done

The five-scale test (Task #35). No stratification of any kind, cloud-edge included. Six years still processing. No block bootstrap. 2002's reversal is unexplained.

#### DECISIONS

1. **Cached the extracted source vectors** — four years take ~10 min to read over SMB; re-analysis is now instant.
2. **Tested three clip conventions** rather than just the intersected one you asked for — that is what showed the sign is convention-stable for full years and not for 2002.
3. **Reported the bootstrap alongside the year-to-year spread**, rather than presenting ±0.0007 as the uncertainty.
4. **Logged Task #35** for the five-scale test; did not run it.
5. **Left `LATEX/main.pdf` alone** — it shows as modified in the working tree and is the prose lane's, not mine.

Not committed — you have not asked.

**ASK 1:** Other 5 is yours, not mine — do you want the headline kept as-is with the abstract leading on the range, or shall I draft what the clean-case version would look like so you can see both?

**ASK 2:** Should I run Task #35's five-scale test now, or wait for the full ten years?

RESPONSE COMPLETE

### Notes

**Peter's instinct to wait for more years was right, and it changed the answer.** The
2002-only result had 10 km beating 50 km by −0.0049 °C. Over four years the picture is
two claims of very different strength: **1 km is worse than 50 km in every year under
every clip convention** (+0.008 to +0.031), which is solid; and **10 km beats 50 km in
the three full years** (−0.005 to −0.013) but **2002 reverses it** (+0.0020). 2002 is the
half year, the smallest sample, and the only year whose sign flips with clip convention.

**Testing three clip conventions was not in the request and earned its place.** Peter
asked for identical N, which forced a choice about how to clip. Intersecting the six
masks is one answer; clipping each configuration's own residual is another; applying
configuration 2's clip to all six is a third. The sign of the 10 km result is stable
across all three for the full years and flips for 2002 — so the convention is not what
drives the finding, but the *magnitude* roughly doubles under the own-clip convention,
which is worth knowing before anyone quotes a number.

**Withdrew a claim from the 2002-only document.** The scale term had looked cleanly
additive in variance — quadrature 0.199 °C against 0.2049 measured directly, agreeing to
3 %. Over four years it fails at 35 % (0.155 against 0.2100). One year of agreement was
coincidence. The new document says so explicitly rather than quietly dropping it.

**The bootstrap answered a different question than the one asked.** Peter wanted error
bars on the table. The intervals come out at ±0.0007 °C on σ_AMSR-E at N ≈ 10⁶, while
the same quantity ranges 0.3505–0.3630 across the four years. **The year-to-year spread
is an order of magnitude wider than the bootstrap interval**, which is direct measured
evidence for the pseudo-replication concern that has D12 under review (Task #2). Reported
that way round, because a reader who takes ±0.0007 at face value will be badly misled.

**Paired resamples, deliberately.** The same resample indices are used for every
configuration within a replicate, so the difference between two rows has its own
interval. That is what makes the 10 km question answerable at all — the quantity in
doubt is sd(M−B) at 10 km *minus* the same at 50 km, and testing it unpaired would have
thrown away the correlation that makes a 0.005 °C difference detectable.

**Caching the extracted vectors was the right move.** 2009 alone is 11.2 M rows and takes
~4 min to read over SMB; four years is ~10 min. The post-cascade vectors are ~1 M rows,
so they now sit in `three_way_sources_2002_2003_2006_2009.mat` and every later question
about clip convention or stratification is instant.

**On whether a 10 km minimum makes sense — yes, and a monotonic curve would have been
the surprise.** Var(M_L − B) = R(L) + N(L) + σ_B², with representativeness R rising in L
and noise N falling as 1/N_eff; a sum of one rising and one falling term has an interior
minimum generically. The magnitudes are consistent with ~0.10 °C of uncorrelated
single-pixel MODIS noise and ~0.06 °C of SST structure between 10 and 50 km. **But three
scales cannot locate a minimum**, and the write-up says so — all that follows is that it
lies between 1 and 50 km. Task #35 names the five-scale test, which needs no new
processing: `l2eqa_modis_3x3` gives ~30 km and `regridded_sst_9x9` ~9 km.

**A confound I found while reasoning about it and could not quantify.** The 10 km and
50 km values are centred on the matched L2eqa cell; the 1 km value is centred on the
buoy (median 0.60 km). So the sequence mixes scale with centring. It works *against* the
observed result — better centring favours 1 km, which loses anyway — so the scale effect
is if anything understated. But `distance_km`, buoy to L2eqa cell, was never read, so
the size is unknown. The 9×9 mean in Task #35 is buoy-centred at ~9 km and isolates it.

**Timing (Other 1).** Fitted hours ≈ 15.5 + 0.027 × MB on the three full years, residuals
under 0.5 h. The intercept is per-orbit cost, which is why the 2002 half year took 10 h
rather than the 17.8 h the fit predicts. Peter's guess was right for that worker: the
21.0 h between the end of 2002 and the end of 2003 *was* one year, at the fast end.
Projection to all ten: **~2026-09-15 13:00 CEST**, and likely conservative, since the fit
was made under three-way I/O contention and the last years run with fewer workers.

**Recommended against Peter's headline-σ instinct (Other 5), with reasons.** Five
arguments, the strongest being that the paper's Gentemann comparison needs the
full-dataset value and the cloud-edge ceiling *both*, and that restricting the headline
would move σ_MODIS a lot and σ_AMSR-E almost not at all — the cloud-edge effect is
MODIS-specific — leaving the headline triple incoherent in provenance. Offered the
alternative of leading with the range rather than a point value. It is his call and no
decision was recorded.

**MATLAB crashed at startup four times** in `LicenseLogger::initialize`, intermittently
and unrelated to the scripts. Worked around once by reading the `-v7.3` result file with
h5py in Python instead, which is worth remembering: those files are plain HDF5.

### Prompt

> Ask 1: Before coming to any conclusions, redo the above analysis for all of the complete years--2002, 2003, 2006 and 2009. When you do this, do it such that the number of matchups is the same across all 6 combinations, likely #6, which had 59,257 for 2002 but maybe not, we'll see.
>
> Other:
> 1) is the time between the end of 2002 and the end of 2003, what to expect for the time to process one year? I guess that a better way to ask the question is "How long do you think it will take to finish all of the processing?
> 2) As part of redoing everything, also add on a bootstrap extimate to each of the errors in the table. 
> 3) Does a 10 km minimum make sense.
> 4) Redo the md file with the new data.
> 5) I'm thinking that the headline sigmas should move from those obtained over the entire dataset to those obtained for the cleanest case?

### Response

Checking what's finished and the timing evidence before starting the run.

_[Bash: ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/ 2>&1; echo "=== logs ==="; l…]_

Share has dropped — remounting.

_[Bash: mount | grep -i smb; echo "--- volumes ---"; ls /Volumes/ 2>&1]_

_[Bash: osascript -e 'try mount volume "smb:<orbit-archive-share>" end try…]_

_[Bash: ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/ 2>&1; echo "=== logs (newest…]_

2002, 2003, 2006, 2009 are all complete; 2004, 2007, 2010 are running. Checking memory before pulling four years.

_[Bash: sysctl -n hw.memsize | awk '{printf "RAM: %.0f GB\n", $1/1073741824}'; vm_stat | head -…]_

_[Bash: cat > ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m <<'EOF' function R = three…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

While that runs — the timing question. Getting exact timestamps.

_[Bash: cd /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural && stat -f "%Sm %N" -t "%Y-%m-%d …]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

Computing the processing-time projection precisely while the analysis runs.

_[Bash: python3 - <<'PYEOF' from datetime import datetime, timedelta f="%Y-%m-%d %H:%M:%S" star…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

Pooled N is identical at 932,750 across all six, and the 10 km minimum survives. Reading the full output including the per-year breakdown.

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

_[Bash: F=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-…]_

2002 and 2003 are missing from the captured log. Pulling them from the saved struct instead.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Intermittent licence-logger crash at MATLAB startup — retrying.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: python3 -c "import h5py;print('h5py',h5py.__version__)" 2>&1 | tail -1; ls ~/matlab_cra…]_

MATLAB's licence logger is crashing repeatedly at startup. The `.mat` is v7.3 (HDF5), so I'll read it with h5py instead.

_[Bash: python3 - <<'PYEOF' import h5py, numpy as np, os p=os.path.expanduser('~/Dropbox/Data/M…]_

Three of four years show the 10 km minimum, but **2002 reverses it** — and 2002's sign also flipped when I changed the clip convention. That needs testing before any conclusion. Checking MATLAB will start.

_[Bash: for i in 1 2 3 4; do r=$(arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch …]_

MATLAB is fine — the crashes are intermittent. Rebuilding with a cache so re-analysis is instant, and testing all three clip conventions.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m' s=open(p…]_

While that runs — the physics of Other 3, and my view on Other 5. Checking the run.

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

Decisive. Pulling the complete final numbers.

_[Bash: python3 - <<'PYEOF' import h5py, numpy as np, os p=os.path.expanduser('~/Dropbox/Data/M…]_

Everything checks out internally (rows 2–5 share sd(A−buoy) = 0.4197 exactly, as they must). Rewriting the summary.

_[Bash: cat > DOCS/three_way_comparisons.md <<'MDEOF' # Three-way comparisons — what has been r…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() s=s.replace("√(…]_

Now the bookkeeping and the two judgement questions.

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""### Configuration 3 c…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() old = """### All six three-way conf…]_

## P7 · 2026-09-13 17:20 CEST · Define the terms; the clip conventions

### Prompt

> I'm a bit lost with regard to your clip conventions. I sugges that in the future you provide a section, possibly after the Asks where terms and concepts you introduce and/or use, which may not be obvious are defined; own clip. I haven't read through your entire response so there may be other terms you use in the response above.

### Response

_[Bash: readlink ~/.claude/CLAUDE.md; grep -n "RESPONSE COMPLETE\|three parts\|## DECISIONS\|Wo…]_

_[Bash: sed -n '77,99p' ~/.claude/CLAUDE.md]_

You're right, and I should have defined those when I introduced them rather than three paragraphs later.

#### Findings

**Why there are clip conventions at all** — this is the part I skipped, and without it the three names are meaningless.

The manuscript has one clip: stage 5 of the §6.2 cascade throws out rows whose AMSR-E-minus-MODIS residual is more than 3σ from the mean, iterating to convergence. That is unambiguous because there is one triplet.

The comparison table has six triplets, and **the residual is a different physical quantity in each one**. Configuration 2 clips on AMSR-E − convolved MODIS; configuration 4 clips on AMSR-E − 1 km MODIS; configuration 6 clips on convolved MODIS − 1 km MODIS. Run each on its own residual and the six rows of the table rest on six different row sets — which is what you objected to and asked me to fix.

There is no neutral answer, only three defensible ones, and I named them **own clip**, **intersected clips** and **reference clip** without saying so. All three are defined at the end.

I used the intersected one as primary because it is what you asked for, and reported all three because a −0.005 °C effect is small enough that the convention could have decided its sign — which, for 2002, it did.

**Adopting the `## Definitions` section from this response onward.** To make it durable across sessions it needs to go in `global/CLAUDE.md` in **claude-config**, which is yours to approve. Proposed replacement for the "A response has three parts" bullet — paste the lines between the two rows of dots:

....................
- **A response has four parts, and the seams between them must be unmissable.** Peter
  reads them at different speeds: he skips the first, skims the second, reads the third
  closely, and consults the fourth only when a term in the second stopped him. That only
  works if he can find the boundaries without reading to locate them.

  1. **Working narration** — the sentences between tool calls, written while the work is
     happening. One short line per step: what is being checked, and why it is worth
     checking. **Never the result.** This part cannot be moved to the end, because it is
     emitted as the tools run, but it can be kept to almost nothing.
  2. **`## Findings`** — a level-2 heading with exactly that word, marking the start of
     the report. Everything learned goes here and **only** here.
  3. **`## DECISIONS`** and then the `ASK #n:` block, as specified above.
  4. **`## Definitions`** — every term, label or notation the response introduced or
     leaned on that is not self-evident, each in a sentence or two. It goes **last**,
     after the asks, because it is a reference to consult rather than prose to read.

  **What belongs in `## Definitions`.** Anything invented for this piece of work — a
  convention, a shorthand, a name for one of several options being compared ("own clip",
  "reference clip") — and anything borrowed from the project whose meaning Peter may not
  be holding in his head at that moment. The test is not "did I explain it somewhere
  earlier"; it is **"could he read the Findings straight through without stopping?"** A
  term used three paragraphs after it was coined has usually stopped him. Err toward
  including a term: one he does not need costs a line, one he needs and cannot find
  costs a round trip.

  A response that introduces nothing new needs no `## Definitions`, the same way a
  response with no decisions needs no `## DECISIONS`.
....................

#### DECISIONS

1. **Adopting the `## Definitions` section immediately**, without waiting on the rules edit — the behaviour is what you asked for; the file edit only makes it survive into other sessions.
2. **Did not edit `global/CLAUDE.md` myself.** It is yours to own and lives in another repo (**claude-config**); ASK 1 covers it.
3. **Went back through the previous response** rather than defining only "own clip" — the terms below are everything in it I judged non-obvious, which is more than the one you caught.

**ASK 1:** Apply that diff to `global/CLAUDE.md` in **claude-config** myself, or do you want to paste it in? If I do it, it is a second repo touched this session and gets its own session log there (D34).

**ASK 2:** Are the definitions below at the right level? I can go finer (every σ subscript) or coarser (only things I coined myself) — this is my guess at the line.

#### Definitions

**Terms from the previous response, in the order they became load-bearing.**

**The clip.** Stage 5 of the §6.2 filter cascade. Take the residual between two of the three sources, compute its mean and standard deviation, drop every row more than 3 sd from the mean, recompute on what is left, repeat until nothing more is dropped. In the manuscript it removes about 2.3 % of rows.

**Own clip.** Each configuration clips on **its own** residual — configuration 4 on AMSR-E minus 1 km MODIS, configuration 6 on convolved minus 1 km MODIS, and so on. Every configuration gets exactly the treatment it would get if it were the only analysis being run. **N differs between rows of the table.** This is what the 2002-only document did.

**Intersected clips.** Compute all six own-clip masks, then keep only the rows that survive **all six**. N is identical everywhere — what you asked for. The cost is that it is stricter than any single configuration (932,750 rows against 957,870–969,146 individually), and the strictest configuration, number 6, drives most of the extra removal, so the shared row set is shaped by the oddest member of the set.

**Reference clip.** Compute the clip **once**, from configuration 2 — the manuscript's own AMSR-E minus convolved MODIS — and apply that single mask to all six. N is identical, and the row set is the manuscript's rather than a compromise. Arguably the most principled of the three; I reported it but did not make it primary.

**Configuration 1–6.** The six triplets in the table, numbered. 1: nearest-neighbour AMSR-E / convolved MODIS / buoy. 2: natural-neighbour AMSR-E / convolved MODIS / buoy — the manuscript's, with the new AMSR-E. 3: AMSR-E / 10 km L2eqa MODIS / buoy. 4: AMSR-E / 1 km `regridded_sst_center` / buoy. 5: AMSR-E / 1 km `SST_In_center` / buoy. 6: convolved MODIS / 1 km MODIS / buoy — no AMSR-E at all.

**Source 1, source 2, σ₁, σ₂.** The three-way solution returns one σ per source, and which source is "first" changes between rows, so the σ are numbered by position in the triplet rather than named. Source 3 is the buoy in all six.

**sd(1−2), sd(M−B).** The plain standard deviation of the difference between two of the three sources, measured directly from the data. Distinct from σ, which is what the three-way inversion recovers. I measured these rather than deriving them from the σ triplet, so that the triple-collocation identity (V₁₂ = σ₁² + σ₂²) is a check rather than an assumption — and configuration 6 is exactly where it fails.

**Pre-clip / post-cascade.** Pre-clip is after cascade stages 1–4 and after requiring all six configurations' inputs to be present: 985,756 rows pooled. Post-cascade, or the shared set, is after the clip: 932,750.

**Paired resamples.** Within one bootstrap replicate, the **same** resampled row indices are used for all six configurations. That makes the difference between two rows testable, because the shared sampling noise cancels — which is the only reason a 0.005 °C difference is detectable at all.

**i.i.d. bootstrap, pseudo-replication, block bootstrap.** The i.i.d. bootstrap resamples individual matchups as though each were an independent draw. They are not — SST fields are spatially autocorrelated well beyond the matchup radius, and the same buoy recurs for months, so the effective sample size is far below N. That is pseudo-replication, and it makes the intervals too narrow. A block bootstrap resamples whole buoys, orbits or months instead; none has been run here.

**Representativeness, R(L), N(L), N_eff.** In Var(M_L − B) = R(L) + N(L) + σ_B²: *R(L)* is representativeness — the variance of (SST averaged over scale L) minus (SST at the buoy's point), which is zero at L → 0 and grows as more real structure is averaged in. *N(L)* is the MODIS measurement noise surviving that average, falling roughly as 1/N_eff. *N_eff* is the effective number of independent pixels in the average, which is fewer than the actual count because atmospheric and retrieval errors are spatially correlated.

**Additive in variance / in quadrature.** Two error terms combine "in quadrature" if their variances add: total = √(a² + b²). The claim I withdrew was that the scale term behaves this way — it appeared to on 2002 alone and fails by 35 % over four years.

**The centring confound.** The 10 km and 50 km MODIS values are centred on the matched **L2eqa cell**; the 1 km value is the nearest good pixel to the **buoy**. So the scale sequence also varies where the average is centred. It favours the 1 km value, which loses anyway, so it cannot explain the result — but its size is unknown, because `distance_km` (buoy to L2eqa cell) was never read.

**Clear-sky floor, cloud-edge ceiling.** The two ends of the manuscript's §5 result: σ_MODIS ≈ 0.29 °C where all nine cells of the 3×3 MODIS neighbourhood are valid, rising to ≈ 0.38 °C where most are not. The ceiling is what numerically matches Gentemann et al.'s L3 value.

**L2eqa.** The ~10 km equal-area grid the MODIS swath is binned onto, and the grid on which AMSR-E and MODIS are compared. `l2eqa_modis_sst` is one cell of it; `l2eqa_conv_modis_sst` is that field convolved with the AMSR-E footprint to ~50 km.

RESPONSE COMPLETE

## P8 · 2026-09-13 17:29 CEST · Would the cleanest AMSR-E cases give truer σ?

### Prompt

> The reason that I like the cleanest AMSR-E cases (low latitudes nigthtime) for the headline sigmas is that this is the case for which whatever is wrong with AMSR-E doesn't flow into the other comparisons so the sigma values for this case should be the closest to the true values?

### Response

This is a sharper argument than the one I answered before, and it's testable. Let me set up the measurement while I work through whether the premise holds.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m'; s=open(…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

Share dropped again mid-run. Remounting and retrying.

_[Bash: ls <orbit-archive-share>/AQUA/PCC-matchups_natural/ >/dev/null 2>&1 || osascript -e …]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "done…]_

_[Bash: tail -45 /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-an…]_

MATLAB's parquet reader is crashing on the flaky SMB link, not erroring cleanly. Copying the four files locally so the read is reliable.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: mount | grep -ci smb; osascript -e 'try mount volume "smb://<user>@<orbit-archive-server>/MO…]_

_[Bash: ping -c 2 -W 3000 <orbit-archive-server> 2>&1 | tail -3; echo "--- retry mount ---"; for i in 1 …]_

_[Bash: sleep 60; cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-err…]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

_[Bash: ping -c 2 -W 2000 8.8.8.8 2>&1 | tail -2; echo "--- utun/vpn ifaces ---"; ifconfig 2>/d…]_

The server is unreachable — that changes what I can deliver, so let me give you the part that doesn't need data.

#### Findings

**Your premise is wrong as stated, but it points at exactly the right quantity.**

Write A = T + a, M = T + m, B = T + b. Give AMSR-E an extra error component of variance *v* that is **uncorrelated** with the MODIS and buoy errors. Then V_AM and V_AB each rise by *v*, V_MB is untouched, and:

> σ̂_A² → σ_A² + v  σ̂_M² → **unchanged**  σ̂_B² → **unchanged**

All of it lands on AMSR-E. **That insensitivity is the entire reason the method exists** — it is what "without treating any one source as truth" buys you. So a straightforwardly noisier AMSR-E at high latitude or in daylight does *not* flow into σ_MODIS or σ_buoy.

**Leakage needs an assumption to break, and there are two that do.** Let c = Cov(a, m), the AMSR-E–MODIS error covariance. Then:

> σ̂_A² = σ_A² − c  σ̂_M² = σ_M² − c  σ̂_B² = σ_B² **+ c**

**That** is the channel you are reaching for. It is D13, written out: both satellite σ biased low, σ_buoy biased high, all by the same c. The second channel is a common-truth violation — in daytime low wind, AMSR-E reads ~1 mm sub-skin, MODIS ~10 µm skin, and the buoy 0.2–1 m bulk, so the three are not measuring the same water and every σ inflates.

**Low-latitude night plausibly shrinks both.** No diurnal stratification; less atmospheric structure to correlate the microwave and infrared corrections; and low-latitude AMSR-E is in its best SST-sensitivity regime. So your *conclusion* may well survive even though the stated mechanism doesn't.

**But there is a distinction the clean-regime σ cannot escape.** It is simultaneously a *less biased* estimate (smaller c) and an estimate of a *genuinely smaller quantity* (the instruments really do perform better there, and low-latitude SST structure gives less representativeness error). You cannot take the first benefit without paying the second. Calling those values "closest to the true values" is right only if "true" means "true in benign conditions" — as an estimate of the global error they are biased **low by construction**.

**Note which way it cuts per source.** Reducing c *lowers* σ̂_B toward truth but *raises* σ̂_A and σ̂_M toward truth. So your argument is strongest for **σ_buoy**, the one quantity the correlation inflates — and if the clean regime merely made everything smaller across the board, that would be the genuine-improvement effect, not the bias removal you are after.

**The test that decides it, which is now written.** `amsre_clean_regime_test.m` stratifies by |latitude| × day/night on the manuscript's own triplet. The control is **sd(MODIS − buoy)**, which contains no AMSR-E at all, so it measures how MODIS and the buoys genuinely perform in each stratum:

- σ_M tracks σ_A while sd(M−B) stays flat → AMSR-E is leaking, your premise holds.
- σ_M tracks sd(M−B) and ignores σ_A → the method is absorbing AMSR-E's problems as designed.

**Writing this up sharpened it into a better diagnostic than the one I coded.** Since σ̂_M² + σ̂_B² = V_MB exactly regardless of c, the *sum* is uninformative — but the *split* is not:

> σ̂_M² − σ̂_B² = σ_M² − σ_B² − 2c

So if MODIS and buoy performance is roughly stable within a latitude band, the change in (σ̂_M² − σ̂_B²) between day and night measures **−2c directly**. That isolates the correlation you care about instead of inferring it. I have not coded that yet.

**I could not run any of it.** `<orbit-archive-server>` is unreachable — 100 % packet loss, mount fails with error −5014, and the route to it now goes out the local gateway on en0 rather than a tunnel. General internet is fine, so it looks like the VPN has dropped rather than anything being wrong with satdat1. The rebuild itself should be unaffected; it runs on satdat1 writing to its own disk. **Reconnecting the VPN is yours** — `! ` a command or the GUI, then tell me and I'll run the test.

Before the share went, MATLAB's parquet reader **crashed** rather than erroring when the link dropped mid-read (fault in `libmwparquetcore` `ReadableWritableFile::Read`). Worth knowing: a dropped share during a long read costs the whole run, which is why I'd started copying the files locally.

#### DECISIONS

1. **Answered the algebra rather than waiting for the share** — it settles the premise on its own, and the measurement only calibrates how much the two valid channels actually matter here.
2. **Built the test around sd(MODIS − buoy) as the control**, because σ_MODIS and σ_buoy differ between latitude bands for their own reasons and a naive correlation across strata would be confounded.
3. **Did not act on the headline question.** My recommendation from the previous response stands, but it was answering a different reading of "cleanest case" (clear-sky MODIS), and this one deserves the measurement before I push a view.
4. **Bumped the source cache to v2** with latitude, day/night and wind, so the stratified work needs no further parquet reads once it is built.

**ASK 1:** Reconnect the VPN and I'll run it. Do you also want the σ̂_M² − σ̂_B² diagnostic coded, which measures c directly, rather than just the tracking test?

**ASK 2:** If the test comes back showing the clean-regime σ differ mainly through genuine condition-dependence rather than through c, do you want the headline left alone, or still moved with that caveat stated?

#### Definitions

**c, the error covariance.** Cov(a, m), the shared component of the AMSR-E and MODIS error. Zero is what triple collocation assumes. It is the *only* route by which an AMSR-E problem can change σ_MODIS or σ_buoy, and it biases the two satellite σ low and the buoy σ high by exactly the same amount.

**Uncorrelated error increment, v.** Extra AMSR-E error that is independent of the other two sources' errors — ordinary noise. The algebra above shows it lands entirely on σ_AMSR-E.

**σ̂ versus σ.** σ̂ is what the three-way inversion returns from data; σ is the true underlying error. They differ by c, and by any common-truth violation.

**Common truth.** The assumption that all three instruments are estimating the same physical quantity. It fails when they sample different depths of a stratified surface layer — the daytime low-wind case the §6.2 cascade already filters for — and then every recovered σ inflates, rather than the error moving between sources.

**Skin, sub-skin, bulk.** The three depths: MODIS infrared senses the top ~10 µm (skin); AMSR-E microwave the top ~1 mm (sub-skin); the buoy 0.2–1 m (bulk). Under calm daytime heating these differ by tenths of a degree.

**sd(MODIS − buoy) as a control.** The standard deviation of the MODIS-minus-buoy difference. It contains no AMSR-E term at all, so it measures how MODIS and the buoys genuinely perform in a stratum, independent of anything wrong with AMSR-E — which is what lets the test separate "σ_MODIS moved because MODIS is different there" from "σ_MODIS moved because AMSR-E contaminated it".

**Representativeness error.** The mismatch between a point buoy and a spatially averaged satellite value. Genuinely smaller at low latitudes, where mesoscale SST structure is weaker — a real difference in the quantity being estimated, not a bias in estimating it.

**Error −5014.** The macOS `mount volume` failure returned when the SMB server cannot be reached at all, as opposed to an authentication or permissions refusal.

RESPONSE COMPLETE

## ⚙ Background event · 2026-09-13 17:45 CEST · Mount-retry job completed; nothing new

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: ping -c 1 -W 2000 <orbit-archive-server> >/dev/null 2>&1 && echo "server REACHABLE" || echo "ser…]_

That was the mount-retry job I'd already read; nothing new in it. Re-checked just now at 17:45 CEST — **<orbit-archive-server> is still unreachable and the share is still unmounted**, so the stratified test remains blocked on the VPN. No work done, nothing logged.

RESPONSE COMPLETE

## P9 · 2026-09-14 08:22 CEST · Seven years; does AMSR-E error leak into the other σ?

### Prompt

> Ask 1: The c you are referring to here is the covariance between AMSR-E and MODIS correct? I've reconnected to the archive server, so do the analysis and now you have 7 years of matchups.
> Ask 2: Let me think about this one.

### Response

Confirming: yes — **c = Cov(a, m)**, the covariance between the AMSR-E error and the MODIS error. Checking what's available now.

_[Bash: ls /Volumes/ 2>&1 | tr '\n' ' '; echo; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchup…]_

Seven years complete — 2002–2004, 2006, 2007, 2009, 2010. Making the cache per-year first, so a dropped share costs one year instead of the whole run.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m'; s=open(…]_

Adding the Δc diagnostic. One trap to avoid: stage 4 removes daytime low-wind matchups, so an unmatched day/night contrast also compares high-wind against all-wind — the confound Task #26 hit.

_[Bash: cat > ISSUE_ANALYSES/Matlab/amsre_clean_regime_test.m <<'EOF' function R = amsre_clean_…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "cache7.sh|MATLAB_R2025b" >/dev/null 2>&1; then …]_

_[Bash: ls -la ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>/dev/null; e…]_

Six of seven cached; 2010 in flight.

_[Bash: for i in $(seq 1 29); do if [ -f ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_s…]_

All seven cached in 14 minutes. Running the leakage and Δc analysis.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Striking results. Running the seven-year comparison from cache while I check the revised timing.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: python3 - <<'PYEOF' from datetime import datetime, timedelta f="%Y-%m-%d %H:%M:%S" mb={…]_

_[Bash: ls ISSUE_ANALYSES/correlated_uncertainties/ 2>&1; echo "--- head of its README ---"; he…]_

This belongs in `correlated_uncertainties` — Task #15 is exactly "can the correlation be measured". Checking its existing notes so I don't contradict them.

_[Bash: grep -n "^#\|^##\|r_AM\|identifiab\|cannot be" ISSUE_ANALYSES/correlated_uncertainties/…]_

_[Bash: sed -n '48,78p' ISSUE_ANALYSES/correlated_uncertainties/NOTES_estimating_correlation.md]_

Important — the existing notes show c **is** identified from the full covariance matrix, which corrects something I said last turn. Let me compute that estimator too, with its own free diagnostic.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "cmp7…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

The direct estimator fails exactly as the notes predicted — measured, not argued. Pulling the per-year numbers to refresh the comparison doc.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Everything's in. Writing up the c analysis in the issue folder that already owns this question.

_[Bash: cat > ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md <<'MDEO…]_

Now updating the comparison doc to seven years and doing the bookkeeping.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() rep = [ ("**Eve…]_

_[Bash: grep -n "0.4197 in all four\|Two internal checks" DOCS/three_way_comparisons.md; sed -n…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() rep = [ ("**Eve…]_

_[Bash: grep -n "0.0007\|N ≈ 10" DOCS/three_way_comparisons.md]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() rep = [ ("**Eve…]_

Now the per-year sections, which change substantially.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() # ---- section …]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() i1 = s.index("#…]_

Bookkeeping.

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""## Task #35 — Locate …]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() i1 = s.index("### The rebuild's sch…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P7** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_C…]_

_[Bash: grep -n "^## P[0-9]*\|^## ⚙" SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md]_

LOG.md is missing P7 and P8 and my new entry is mislabelled — fixing, along with the session-log subject lines.

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("- ★ **P7** [`07…]_

#### Findings

**Yes — c = Cov(a, m), the covariance between the AMSR-E error and the MODIS error.**

**One correction to what I told you yesterday.** I said c is not identifiable from three sources. That is true of the three pairwise *difference* variances standard TC uses, but **not** of the full 3×3 covariance matrix — your own `NOTES_estimating_correlation.md` §2 identifies c outright as Cov(A,M) − Cov(A,B), given unit sensitivities and a clean buoy. I hadn't read that file when I wrote it. The blanket claim was wrong.

##### The premise doesn't hold, and Δc is ≈ 0

Seven years, **1,918,702 matchups**. An uncorrelated AMSR-E error lands entirely on σ_AMSR-E; only c can reach the other two.

Using σ̂_M² − σ̂_B² = (σ_M² − σ_B²) − 2c to difference night against day:

| \|lat\| band | Δc unmatched | Δc **wind-matched** |
|---|---|---|
| 0–15° | −0.00710 | **+0.00025** [−0.0005, +0.0010] |
| 15–30° | −0.00658 | −0.00110 |
| 30–45° | −0.00747 | −0.00103 |
| 45–90° | −0.00015 | −0.00165 |

**The unmatched column nearly gave me a wrong answer.** Stage 4 drops daytime matchups with wind < 6 m/s and keeps every nighttime one, so a bare day/night contrast is also high-wind against all-wind — night median 6.20 m/s, day 8.00, and only 0.14 % of surviving day rows below 6. That's the Task #26 trap, and it inflates Δc five- to fiftyfold. Wind-matched, **Δc ≲ 0.002 °C²**, worth under 0.004 °C on σ_MODIS.

**Your direct estimator is confirmed unusable, now by measurement.** Its own free check — Cov(A,B) must equal Cov(M,B) — fails by **+0.2402 °C²** against a physical ceiling on c of 0.0588. Four times the entire range c may occupy, and the two ways of forming ĉ disagree in sign (−0.209 vs +0.032). Exactly the sensitivity-mismatch failure §3 predicts; Var(B) = 44.97 °C² is the σ_T² doing it. Whether c is large and *constant* is still open.

##### The decisive finding isn't the one I set out to measure

Wind-matched, across latitude and day/night:

| stratum | σ_AMSR-E | σ_MODIS | σ_buoy |
|---|---|---|---|
| 0–15° night | **0.2896** | **0.2936** | 0.1466 |
| 45–90° day | **0.4966** | **0.2067** | 0.2976 |

**σ_AMSR-E and σ_MODIS are anti-correlated, −0.93.** AMSR-E nearly doubles poleward; MODIS *falls* by a third. Leakage through c would push both the **same** way. This is three independent physics: AMSR-E loses SST sensitivity in cold water, MODIS's IR atmospheric correction is hardest in the warm humid tropics, and σ_buoy (0.147 → 0.316, corr +0.87 with sd(M−B)) is representativeness-dominated — which is itself support for §7.1.

**So the cleanest AMSR-E regime is the worst regime for MODIS, and selecting it flips the satellite ordering:**

| | σ_AMSR-E | σ_MODIS |
|---|---|---|
| all matchups | 0.3689 **>** | 0.2727 |
| < 15°, night | 0.2814 **<** | 0.3188 |

The L2 ordering σ_AMSR-E > σ_MODIS, and its inversion relative to L3, is the paper's central result. Moving the headline there reverses it. That single consequence settles the question more firmly than any of the correlation algebra — it isn't a cleaner view of the same quantities, it's an AMSR-E-favourable corner of a real latitude dependence.

##### Seven years

Comparison doc rebuilt at **N = 1,854,599**. Manuscript triplet: σ_AMSR-E **0.3623**, σ_MODIS **0.2670**, σ_buoy **0.2221**. The 10 km result held in 6 of 7 years and *strengthened* pooled (−0.0051 → −0.0061); 2002 remains the only reversal. Bootstrap CIs are ±0.0005 against a year-to-year spread of 0.030 — **sixty times wider**.

**Processing:** one full year is 21–31 h. The size model has weakened with more data — residuals now ±2.4 h against ±0.5 h on three points — so treat the projection as ±3 h. **All ten by ~2026-09-15 05:30 CEST**, about a day out.

#### DECISIONS

1. **Put this in `correlated_uncertainties/`** rather than a new folder — Tasks #14/#15 already own the question. New file `NOTES_clean_regime_and_delta_c.md`, with a README pointer.
2. **Rebuilt the comparison doc at seven years without being asked again** — its first line said "four complete years" and would have been wrong.
3. **Ran the differential estimator as primary and the direct one as a check**, rather than only the tracking test I described yesterday.
4. **Made the source cache per-year.** The share dropped twice on 09-13 and MATLAB's parquet reader crashed rather than erroring, losing a ten-minute read. Seven years cached in 14 minutes.
5. **Logged as Task #36, done.** Task #35 updated to seven years.

Not committed — you have not asked. **LATEX/main.pdf** shows modified in the tree; that's the prose lane's, and I left it.

**ASK 1:** The ordering flip is the thing to settle before anything else about the headline. Do you want me to work out what §7 and the abstract would have to say if the clean-regime numbers were adopted, so you can see the cost concretely — or park it until you've thought?

**ASK 2:** The `global/CLAUDE.md` diff for the `## Definitions` section is still unapplied from yesterday. Apply it, or will you paste it?

#### Definitions

**c, Δc.** c = Cov(a, m), the AMSR-E/MODIS error covariance the method assumes is zero. Δc is its *change* between two sub-populations — all the differential estimator can see.

**Differential estimator.** Uses σ̂_M² − σ̂_B² = (σ_M² − σ_B²) − 2c across two sub-populations. Needs only that sensitivities be equal in both, not that they equal one — which is why it survives where the direct estimator fails.

**Direct estimator.** ĉ = Cov(A,M) − Cov(A,B), from the full covariance matrix. Identifies c outright, but only under unit sensitivities and a clean buoy.

**Free consistency check.** Cov(A,B) and Cov(M,B) estimate the same thing (σ_T²) under the method's assumptions, so their disagreement measures how badly those assumptions fail — costing nothing extra to compute.

**Wind-matched.** Both day and night restricted to AMSR-E wind ≥ 6 m/s, so that stage 4's daytime-only low-wind exclusion cannot masquerade as a day/night effect.

**Invariance assumption.** That the *true* σ_MODIS and σ_buoy are the same in the two sub-populations being differenced. Δc is only interpretable to the extent it holds; V_MB, which is measured directly, is the check on it.

**σ_T².** The variance of the true SST field itself — 44.97 °C² here. Large enough that a small sensitivity mismatch between instruments swamps c entirely.

RESPONSE COMPLETE

### Notes

**Confirmed c = Cov(a, m)**, the covariance between the AMSR-E error and the MODIS
error, as Peter read it.

**Corrects something I said in P8.** I wrote there that "c itself is not identifiable
from three sources". That is true of the three pairwise *difference* variances that
standard triple collocation uses — three equations, four unknowns — but **not** of the
full 3×3 covariance matrix, which `NOTES_estimating_correlation.md` §2 shows identifies c
outright given unit sensitivities and a clean buoy. I had not read that file when I wrote
P8. The blanket claim was wrong; the narrow one is right, and it matters because it is
the difference between Task #15 being hopeless and being merely hard.

**And the direct estimator is now measured, not predicted.** That file's §3 says
sensitivity mismatch amplified by σ_T² defeats eq. (2). Its own free check —
Cov(A,B) and Cov(M,B) must agree — fails by **+0.24 °C²** against a physical ceiling on c
of 0.059, so the error is four times the entire range c may occupy, and the two ways of
forming ĉ disagree in sign. Confirmed rather than novel, but it converts a predicted
problem into a measured one and closes that route.

**The wind confound nearly produced a wrong answer.** Cascade stage 4 drops daytime
matchups with wind < 6 m/s and keeps every nighttime one, so a bare day/night contrast is
also high-wind against all-wind. Unmatched, Δc looked like a firm −0.007 °C² across three
latitude bands with tight intervals. Wind-matched it collapses by five to fifty times, to
+0.00025 [−0.0005, +0.0010] in the best-supported band. This is the Task #26 trap, and it
is now clear it bites *any* day/night contrast in this dataset — worth a standing warning.

**The decisive finding was not the one I set out to measure.** The leakage test came back
negative, as the algebra said it would. What matters more is that σ_AMSR-E and σ_MODIS are
**anti**-correlated across latitude (−0.93): AMSR-E is at its best where MODIS is at its
worst. So the cleanest AMSR-E regime gives σ_AMSR-E 0.281 against σ_MODIS 0.319 — **the
satellite ordering flips**, and that ordering is the paper's central result. That single
consequence decides the question more firmly than any of the correlation algebra.

**σ_buoy came out of it as a side result worth keeping.** It spans 0.147 in the tropics to
0.316 at 30–45° and correlates +0.87 with sd(MODIS − buoy). That is representativeness,
not buoy instrument error, and it is direct support for §7.1's argument.

**Per-year caching, forced by two failures.** The share dropped twice on 09-13 and MATLAB's
parquet reader *crashed* rather than erroring the second time, losing a ten-minute read.
The cache is now one file per year, so a drop costs one year and the shell just
re-invokes. Seven years cached in 14 minutes.

**Rebuilt the comparison doc at seven years** without being asked again, because it
carried "four complete years" in its first line and would have been wrong. The 10 km
result held: six of seven years negative, pooled *strengthened* from −0.0051 to −0.0061.
2002 remains the sole reversal.

**Timing model has weakened.** Refitting on six full years gives hours ≈ 17.6 + 0.019 × MB
with residuals of ±2.4 h, against ±0.5 h on the first three points. File size is a poorer
predictor than it looked. Projection to all ten: ~2026-09-15 05:30 CEST, and the previous
estimate of 09-15 13:13 was conservative as predicted.

**Not done:** Δc in the latitude direction (the invariance assumption fails there), any
bound on constant c, and the cloud-edge stratification.

### Prompt

> Ask 1: The c you are referring to here is the covariance between AMSR-E and MODIS correct? I've reconnected to the archive server, so do the analysis and now you have 7 years of matchups.
> Ask 2: Let me think about this one.

### Response

Confirming: yes — **c = Cov(a, m)**, the covariance between the AMSR-E error and the MODIS error. Checking what's available now.

_[Bash: ls /Volumes/ 2>&1 | tr '\n' ' '; echo; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchup…]_

Seven years complete — 2002–2004, 2006, 2007, 2009, 2010. Making the cache per-year first, so a dropped share costs one year instead of the whole run.

_[Bash: python3 - <<'PYEOF' p='ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m'; s=open(…]_

Adding the Δc diagnostic. One trap to avoid: stage 4 removes daytime low-wind matchups, so an unmatched day/night contrast also compares high-wind against all-wind — the confound Task #26 hit.

_[Bash: cat > ISSUE_ANALYSES/Matlab/amsre_clean_regime_test.m <<'EOF' function R = amsre_clean_…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "cache7.sh|MATLAB_R2025b" >/dev/null 2>&1; then …]_

_[Bash: ls -la ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>/dev/null; e…]_

Six of seven cached; 2010 in flight.

_[Bash: for i in $(seq 1 29); do if [ -f ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_s…]_

All seven cached in 14 minutes. Running the leakage and Δc analysis.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Striking results. Running the seven-year comparison from cache while I check the revised timing.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: python3 - <<'PYEOF' from datetime import datetime, timedelta f="%Y-%m-%d %H:%M:%S" mb={…]_

_[Bash: ls ISSUE_ANALYSES/correlated_uncertainties/ 2>&1; echo "--- head of its README ---"; he…]_

This belongs in `correlated_uncertainties` — Task #15 is exactly "can the correlation be measured". Checking its existing notes so I don't contradict them.

_[Bash: grep -n "^#\|^##\|r_AM\|identifiab\|cannot be" ISSUE_ANALYSES/correlated_uncertainties/…]_

_[Bash: sed -n '48,78p' ISSUE_ANALYSES/correlated_uncertainties/NOTES_estimating_correlation.md]_

Important — the existing notes show c **is** identified from the full covariance matrix, which corrects something I said last turn. Let me compute that estimator too, with its own free diagnostic.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: for i in $(seq 1 29); do if ! pgrep -f "MATLAB_R2025b" >/dev/null 2>&1; then echo "cmp7…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

The direct estimator fails exactly as the notes predicted — measured, not argued. Pulling the per-year numbers to refresh the comparison doc.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Everything's in. Writing up the c analysis in the issue folder that already owns this question.

_[Bash: cat > ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md <<'MDEO…]_

Now updating the comparison doc to seven years and doing the bookkeeping.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() rep = [ ("**Eve…]_

_[Bash: grep -n "0.4197 in all four\|Two internal checks" DOCS/three_way_comparisons.md; sed -n…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() rep = [ ("**Eve…]_

_[Bash: grep -n "0.0007\|N ≈ 10" DOCS/three_way_comparisons.md]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() rep = [ ("**Eve…]_

Now the per-year sections, which change substantially.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() # ---- section …]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() i1 = s.index("#…]_

Bookkeeping.

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""## Task #35 — Locate …]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() i1 = s.index("### The rebuild's sch…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P7** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_C…]_

## P10 · 2026-09-15 11:51 CEST · Ten years; the cost of a clean-regime headline

### Prompt

> Ask 1: Yes.
> Ask 2: Apply it. 
>
> Other:
> 1) All years are complete. Redo the md summary file for all years. This run is just to give me a sense of where we are, we'll do much more detailed analysis when I have better sense of what the issues are.

### Response

_[Bash: ls /Volumes/ 2>&1 | tr '\n' ' '; echo; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchup…]_

Share is unmounted again — remounting.

_[Bash: ping -c 1 -W 3000 <orbit-archive-server> >/dev/null 2>&1 && echo reachable || echo unreachable o…]_

All ten present. Caching the three new years, then the full run.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

While that runs — applying the `## Definitions` edit. Checking the current file first.

_[Bash: CFG=$(dirname "$(dirname "$(readlink ~/.claude/commands)")"); echo "CONFIG=$CFG"; cd "$…]_

قcaution — there's uncommitted work in claude-config from another session. Checking what changed before I touch it.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git diff --stat global/CLAUDE.md &&…]_

Only change is a stray pasted URL at the end — leaving it. Applying the `## Definitions` edit, which is far from it.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && python3 - <<'PYEOF' p='global/CLAUD…]_

_[Bash: ls ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>/dev/null | wc -…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && cat >> LOG.md <<'MDEOF' ## The resp…]_

_[Bash: head -25 /Users/petercornillon/Git_Repos/claude-config/foreign-keys.sh 2>&1 | grep -n "…]_

_[Bash: grep -n "no LOG.md\|for repo\|LOG.md\"" /Users/petercornillon/Git_Repos/claude-config/f…]_

_[Bash: bash /Users/petercornillon/Git_Repos/claude-config/foreign-keys.sh /Users/petercornillo…]_

_[Bash: ls ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>/dev/null | wc -…]_

All ten cached. Running the full comparison and the clean-regime test over all ten years.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

All ten years. Pulling per-year numbers and reading what §7 and the abstract actually claim.

_[Bash: python3 - <<'PYEOF' import h5py,numpy as np,os p=os.path.expanduser('~/Dropbox/Data/MOD…]_

Eight of ten years now show the 10 km result; 2002 and 2005 are the exceptions. Reading the manuscript's headline claims for ASK 1.

_[Bash: cd LATEX && ls sections/; echo "=== abstract ==="; sed -n '/\\begin{abstract}/,/\\end{a…]_

_[Bash: cat sections/00_abstract.tex]_

_[Bash: grep -n "0\.37\|0\.27\|0\.24\|order\|larger than\|exceeds\|inversion\|L3\|Lthree\|gente…]_

Reading §2's contributions, since the ordering claim is probably one of them.

_[Bash: grep -n "item\|paragraph\|invert\|ordering\|contribution" sections/02_contribution.tex …]_

Now I have what I need. Updating the summary doc to ten years first.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && python3 -…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() i1=s.index("**P…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() i1=s.index("## …]_

Now the ASK 1 deliverable — what adopting the clean-regime numbers would cost.

_[Bash: python3 -c " import math for nm,a,m,b in [('global',0.3686,0.2697,0.2423),('clean',0.28…]_

_[Bash: cat > DOCS/headline_sigma_options.md <<'MDEOF' # Moving the headline σ to the cleanest …]_

Bookkeeping.

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""Status: todo — the th…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() i1=s.index("### The rebuild's sched…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P10** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_…]_

_[Bash: python3 - <<'PYEOF' import re p='SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md'; s=…]_

#### Findings

**The rebuild is finished** — all ten years, just under four days on three workers. **DOCS/three_way_comparisons.md** is rebuilt on the complete record, N = 2,787,641.

**Configuration 2 on its own rows reproduces your published headline:** 0.3686 / 0.2697 / 0.2423 over 2,883,194 matchups, against the published 0.374 / 0.270 / 0.243 on 2,892,670. The σ_AMSR-E difference is the rebuild's own −0.003. That is the first end-to-end confirmation that the rebuilt parquets reproduce the manuscript.

**The 10 km result held.** Eight of ten years negative under the identical-N conventions, **all ten** under the own clip. 2005 joins 2002 as an exception but at +0.0001 [−0.0006, +0.0008] it's a zero, not a reversal. Pooled it barely moved as years accumulated: −0.0051 → −0.0061 → −0.0058. Bootstrap CIs are now **70×** narrower than the year-to-year spread.

##### ASK 1 — the cost of a clean-regime headline

**DOCS/headline_sigma_options.md.** I read §2's four contributions and §7 rather than reasoning from σ alone, and the answer is sharper than I expected.

**B gains one real thing.** Because c ≤ σ̂_buoy², B's smaller σ̂_buoy halves §7's correlated-error bracket:

| | c ≤ | σ_AMSR-E | σ_MODIS | r_AM ≤ |
|---|---|---|---|---|
| A, whole record | 0.0587 °C² | [0.369, 0.441] | [0.270, 0.363] | 0.367 |
| B, < 15° night | **0.0218** | **[0.284, 0.320]** | [0.315, 0.348] | **0.196** |

The satellite σ go from known to ±0.08 °C to ±0.03 °C. That is the paper's largest acknowledged uncertainty, and B genuinely improves it.

**It costs three of the four scientific contributions.** S1's ordering inversion reverses — under B, σ_MODIS > σ_AMSR-E, which is Gentemann's L3 ordering, and B's numbers (0.284 / 0.315) sit close to Gentemann's own (0.28 / 0.38). S3 and S4 lose their domain entirely: R5/R6 are high-latitude daytime, and S4 *is* the latitude dependence. S2 is untested under B, and its ≈0.29 °C clear-sky floor already sits **below** B's σ_MODIS of 0.315. Fifteen of the 24 strata go. N drops to 17.5 %.

**Your own contribution S4 predicts the trap.** It states σ_MODIS "is largest in the tropics". B selects the tropics at night — the best regime for AMSR-E and, by the paper's own finding, the worst for MODIS.

**One result worth adding whichever way you decide:** the satellite ordering is **exactly immune to c**. Since c enters both satellite variances identically, σ_A² − σ_M² = σ̂_A² − σ̂_M² regardless of its value — +0.0631 °C² globally, −0.0186 in the clean regime. §7 doesn't say this, and it makes S1's ordering claim unattackable through the correlated-error assumption.

**A third option is in the document:** keep A as the headline and report B's tightened bracket as a *stratified* result in §7's correlated-error paragraph. Keeps S1–S4, keeps the one thing B is good for, and makes the latitude dependence of the bracket a finding rather than a choice of sample.

##### ASK 2 — applied

`global/CLAUDE.md` now has the four-part response structure with `## Definitions` as part 4. Logged in **claude-config** with a LOG.md line and the foreign-keys block regenerated (D34 — one edit there, session log lives here).

**Two things in claude-config I left alone.** A stray uncommitted line at the very end of `global/CLAUDE.md` — a Dropbox URL for an INSEAD PDF about AI bubbles with `project` concatenated — which looks like an accidental paste and isn't mine to remove. And an uncommitted session log from session `cbdb53c3`, 2026-09-14 16:45 CEST, another lane.

##### Not done

The cloud-edge index inside the tropics-night subset — the single biggest gap in the Task #37 analysis, since S2 is the paper's principal L2-specific claim. Also unmeasured: where the 15°/night boundary should fall (taken from the existing stratification, not optimised), and the seasonal structure that would be all that survives of the 24-stratum table.

#### DECISIONS

1. **Read the manuscript for ASK 1** rather than working from σ alone — that is what surfaced the S4 contradiction and the S2 floor problem.
2. **Put the cost analysis in `DOCS/`**, not an issue folder — it spans the whole paper. Logged as Task #37, done; the decision itself is yours and untaken.
3. **Gave option B its due before listing its costs**, and offered the third option, rather than writing a brief against it.
4. **Did not touch any `.tex`.** You asked what §7 and the abstract would *have to say*; that is a planning document, not an edit, and the prose lane isn't mine.

Not committed — you have not asked. **LATEX/main.pdf** is still showing modified from the prose lane.

**ASK 1:** Shall I run the cloud-edge index inside the tropics-night subset? It is the one gap that could change the Task #37 conclusion, and the cache makes it quick.

**ASK 2:** That stray URL line in `global/CLAUDE.md` — delete it, or is it a note you want kept somewhere?

#### Definitions

**Option A / Option B.** A is the current headline: all matchups, whole record. B is the proposal under test: |latitude| < 15°, night only.

**S1–S4.** The manuscript's four *scientific* contributions in §2 — S1 the L2 framework and the ordering inversion, S2 the cloud-edge index, S3 the AMSR-E swath structure, S4 the latitude and seasonal dependence. M1–M6 are the separate methodological ones.

**The ordering inversion.** That this L2 analysis finds σ_AMSR-E > σ_MODIS while Gentemann et al.'s L3 analysis finds the reverse. S1 is built on it.

**Clear-sky floor / cloud-edge ceiling.** The ends of S2's index: σ_MODIS ≈ 0.29 °C with all nine 3×3 cells valid, ≈ 0.38 °C with eight invalid. The ceiling matching Gentemann's L3 σ_MODIS is offered as a mechanism for the inversion.

**The bracket.** §7's range on each satellite σ, from the recovered value up to the largest value compatible with a non-negative buoy variance — which is what c ≤ σ̂_buoy² gives.

**Own clip / intersected clips / reference clip.** The three ways to clip six configurations that use different residuals: each on its own, the six masks intersected, or configuration 2's applied to all. The last two force an identical N.

RESPONSE COMPLETE

### Notes

**The rebuild finished** — all ten years, just under four days on three workers from
2026-09-11 15:00 CEST. The comparison doc is now on the complete record for the first
time, N = 2,787,641 on the shared row set.

**Configuration 2 on its own rows reproduces the published headline.** 0.3686 / 0.2697 /
0.2423 over 2,883,194 matchups against the published 0.374 / 0.270 / 0.243 on 2,892,670 —
the σ_AMSR-E difference is the natural-neighbour rebuild's own −0.003. Worth recording
because it is the first end-to-end confirmation that the rebuilt parquets reproduce the
manuscript, which is what Task #32 set out to establish back on 09-12.

**The 10 km result got stronger as a claim and weaker as a number.** Eight of ten years
negative under the identical-N conventions, **all ten** under the own clip, and the
pooled value barely moved as years accumulated: −0.0051 at four, −0.0061 at seven,
−0.0058 at ten. 2005 turned out to be a second exception alongside 2002, but at +0.0001
[−0.0006, +0.0008] it is a zero rather than a reversal. The honest statement is now "8 of
10, and all 10 if each configuration clips its own residual".

**ASK 1 produced the most consequential document of the session.** Peter asked to see the
cost of a clean-regime headline concretely, so I read §2's four scientific contributions
and §7 rather than reasoning from the σ alone. The result is sharper than expected:
**three of the four contributions do not survive** — S1's ordering inversion reverses,
S3 and S4 have no domain left inside < 15° night, and S2 is untested with its clear-sky
floor already below the regime's σ_MODIS.

**And the paper already contains the trap.** Contribution S4 states that σ_MODIS "is
largest in the tropics". Option B selects the tropics at night, so by the manuscript's
own finding it takes the headline from MODIS's worst regime. That is a stronger argument
than anything I could have derived independently, and it came from reading the
manuscript rather than the data.

**Gave B its due.** It does gain one real thing: c ≤ σ̂_buoy², so B's smaller σ̂_buoy
halves the correlated-error bracket — r_AM ≤ 0.196 against 0.367, and the satellite σ
known to ±0.03 rather than ±0.08. That is the paper's largest acknowledged uncertainty
and B genuinely improves it. The document says so before listing the costs, and offers a
third option that keeps the gain without the losses: report the tightened bracket as a
*stratified* result inside §7's correlated-error paragraph.

**A new result worth having whichever way Peter decides.** The satellite ordering is
**exactly immune to c**: since c enters both satellite variances identically,
σ_A² − σ_M² = σ̂_A² − σ̂_M² regardless of its value, +0.0631 °C² globally and −0.0186 in
the clean regime. §7 does not say this, and it strengthens S1 as it stands — the ordering
claim cannot be attacked through the correlated-error assumption. It also means B's
reversal is real and cannot be argued away.

**Applied the `## Definitions` rule** to `claude-config`'s `global/CLAUDE.md`, approved
in P9. Logged there with a `LOG.md` line and the foreign-keys block regenerated, per D34
— this repo's session log covers it, since claude-config's share was one edit.

**Left a stray line in `global/CLAUDE.md` alone.** A Dropbox URL for an INSEAD PDF about
AI bubbles, with the word `project` concatenated, sits uncommitted at the very end of the
file below the manuscript-prose section. It looks like an accidental paste and it is not
mine to remove; flagged to Peter instead. There is also an uncommitted session log in
claude-config from session `cbdb53c3` (2026-09-14 16:45 CEST) — another lane, left
untouched.

**Not done:** the cloud-edge index inside the tropics-night subset, which is the single
biggest gap in the Task #37 analysis since S2 is the paper's principal L2-specific claim.
Nothing is committed.

### Prompt

> Ask 1: Yes.
> Ask 2: Apply it. 
>
> Other:
> 1) All years are complete. Redo the md summary file for all years. This run is just to give me a sense of where we are, we'll do much more detailed analysis when I have better sense of what the issues are.

### Response

_[Bash: ls /Volumes/ 2>&1 | tr '\n' ' '; echo; ls -la /Volumes/MODIS_L2_Orbits/AQUA/PCC-matchup…]_

Share is unmounted again — remounting.

_[Bash: ping -c 1 -W 3000 <orbit-archive-server> >/dev/null 2>&1 && echo reachable || echo unreachable o…]_

All ten present. Caching the three new years, then the full run.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

While that runs — applying the `## Definitions` edit. Checking the current file first.

_[Bash: CFG=$(dirname "$(dirname "$(readlink ~/.claude/commands)")"); echo "CONFIG=$CFG"; cd "$…]_

قcaution — there's uncommitted work in claude-config from another session. Checking what changed before I touch it.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git diff --stat global/CLAUDE.md &&…]_

Only change is a stray pasted URL at the end — leaving it. Applying the `## Definitions` edit, which is far from it.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && python3 - <<'PYEOF' p='global/CLAUD…]_

_[Bash: ls ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>/dev/null | wc -…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && cat >> LOG.md <<'MDEOF' ## The resp…]_

_[Bash: head -25 /Users/petercornillon/Git_Repos/claude-config/foreign-keys.sh 2>&1 | grep -n "…]_

_[Bash: grep -n "no LOG.md\|for repo\|LOG.md\"" /Users/petercornillon/Git_Repos/claude-config/f…]_

_[Bash: bash /Users/petercornillon/Git_Repos/claude-config/foreign-keys.sh /Users/petercornillo…]_

_[Bash: ls ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>/dev/null | wc -…]_

All ten cached. Running the full comparison and the clean-regime test over all ten years.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

All ten years. Pulling per-year numbers and reading what §7 and the abstract actually claim.

_[Bash: python3 - <<'PYEOF' import h5py,numpy as np,os p=os.path.expanduser('~/Dropbox/Data/MOD…]_

Eight of ten years now show the 10 km result; 2002 and 2005 are the exceptions. Reading the manuscript's headline claims for ASK 1.

_[Bash: cd LATEX && ls sections/; echo "=== abstract ==="; sed -n '/\\begin{abstract}/,/\\end{a…]_

_[Bash: cat sections/00_abstract.tex]_

_[Bash: grep -n "0\.37\|0\.27\|0\.24\|order\|larger than\|exceeds\|inversion\|L3\|Lthree\|gente…]_

Reading §2's contributions, since the ordering claim is probably one of them.

_[Bash: grep -n "item\|paragraph\|invert\|ordering\|contribution" sections/02_contribution.tex …]_

Now I have what I need. Updating the summary doc to ten years first.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && python3 -…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() i1=s.index("**P…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons.md'; s=open(p).read() i1=s.index("## …]_

Now the ASK 1 deliverable — what adopting the clean-regime numbers would cost.

_[Bash: python3 -c " import math for nm,a,m,b in [('global',0.3686,0.2697,0.2423),('clean',0.28…]_

_[Bash: cat > DOCS/headline_sigma_options.md <<'MDEOF' # Moving the headline σ to the cleanest …]_

Bookkeeping.

_[Bash: python3 - <<'PYEOF' p='TASKS.md'; s=open(p).read() s=s.replace("""Status: todo — the th…]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() i1=s.index("### The rebuild's sched…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P10** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_…]_

## P11 · 2026-09-16 09:37 CEST · Cloud-edge in the clean regime; split the docs

### Prompt

> Ask 1: Yes.
> Ask 2: Remind me what the stray URL line is.
>
> Other:
> 1) Redo three_way_comparisons.md, which presents the results for 2002, but with the same matchups; i.e., eliminate the matchups, which ended up with nan for AMSR-E in configuration 2 from configuration 1. 
> 2) Write another md file, with a different name, for the same comparisons but the entire period, again restricting the analysis on configuration 1 to only those matchups in configuration 2.
> 3) If I recall properly, you have checked and all of the matchups lost between configuration 1 and 2 resulted from "nearest" to "natural"?
> 4) In the findings of the last run, you said "The σ_AMSR-E difference is the rebuild's own −0.003." I don't understand this.
> 5) Write an md file with two sections. In section 1 explain the dependence of the 3-way sigmas on one another, how one goes up as the others go down. In section 2  explain the covariance term. These are really a crucial part of the analysis and I would like a description of them in one place rather than scattered through the transcrips.

### Response

Starting with ASK 1. The cloud-edge index needs stage 2 relaxed, so checking whether `matchups_cloudbin.parquet` already has what I need.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

It has everything, whole record. Writing the cloud-edge test by regime.

_[Bash: cat > ISSUE_ANALYSES/Matlab/cloud_edge_by_regime.m <<'EOF' function R = cloud_edge_by_r…]_

The index **survives and is stronger** in tropics-night — that changes the Task #37 verdict. Pulling 2002's full table for the document split.

_[Bash: python3 - <<'PYEOF' import h5py,numpy as np,os p=os.path.expanduser('~/Dropbox/Data/MOD…]_

Both documents now. First the full-record one, from the current file.

_[Bash: cp DOCS/three_way_comparisons.md DOCS/three_way_comparisons_full_record.md && python3 -…]_

_[Bash: head -12 DOCS/three_way_comparisons_full_record.md; echo "---"; grep -c "On matching th…]_

Something's wrong — that's the original 2002 text. Checking the actual file.

_[Bash: pwd; ls -la DOCS/; echo "=== head of three_way_comparisons.md ==="; head -8 DOCS/three_…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript for s in "2,…]_

Confirmed: the file on disk is the **first** version from 09-12 — none of my 4-, 7- or 10-year rewrites survive in it. It's untracked in git so nothing I ran reverted it, and I can't account for it. You need to know because I told you it was on ten years and it isn't. All the numbers are safe in the saved `.mat` files, so I'm rebuilding both documents from those.

_[Bash: cat > DOCS/three_way_comparisons.md <<'MDEOF' # Three-way comparisons, 2002 — what has …]_

Now the full-record document, built from the 2002 one so the two stay parallel.

_[Bash: python3 - <<'PYEOF' s=open('DOCS/three_way_comparisons.md').read() rep=[ ("""# Three-wa…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() i1=…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() s=s…]_

_[Bash: grep -n "0.2028\|0.4484\|57,644\|0.3545" DOCS/three_way_comparisons_full_record.md]_

Those are 2002's legitimate per-year rows. Fixing the section numbering.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() # m…]_

Now the algebra document (Other 5).

_[Bash: cat > DOCS/three_way_algebra.md <<'MDEOF' # The three-way algebra — why the σ move agai…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_algebra.md'; s=open(p).read() s=s.replace("""> σ̂…]_

Good catch — let me scan everything I've written for unbackticked underscore names.

_[Bash: python3 - <<'PYEOF' import re,glob files = ["DOCS/three_way_comparisons.md","DOCS/three…]_

Scanner found real hazards. Fixing the ones I wrote.

_[Bash: sed -n '467p' STATUS.md | cut -c1-120; echo "---LOG 748---"; sed -n '748p' LOG.md | cut…]_

_[Bash: python3 - <<'PYEOF' import re C='<code style="background:transparent; padding:0; border…]_

_[Bash: python3 - <<'PYEOF' import re C='<code style="background:transparent; padding:0; border…]_

_[Bash: python3 - <<'PYEOF' import re files = ["DOCS/three_way_comparisons.md","DOCS/three_way_…]_

Clean. Bookkeeping, then the answers.

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() old=s[s.index("### All six three-wa…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P11** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-16 09…]_

#### Findings

**Something you need to know first.** `DOCS/three_way_comparisons.md` was on disk in its **original 09-12 form** — the four-, seven- and ten-year rewrites all absent. It's untracked in git, so nothing I ran reverted it, and I can't account for it. You've been reading a document I told you was on ten years. Everything was recoverable from the saved `.mat` files, and both documents are now rebuilt. **These should be committed rather than left untracked.**

##### ASK 1 — S2 survives, and is *better* in the clean regime

| regime | σ_MODIS floor (0 NaN) | ceiling (8 NaN) | rise | monotonic |
|---|---|---|---|---|
| all matchups | 0.2701 | 0.3730 | +0.1029 | 8/8 |
| **tropics night** | **0.3054** | **0.4690** | **+0.1636** | 8/8 |
| everything else | 0.2616 | 0.3595 | +0.0979 | 8/8 |

It's also a **cleaner demonstration of S2's own claim** there: across the tropics-night bins σ_AMSR-E moves only +0.009 and σ_buoy +0.010 while σ_MODIS rises +0.164 — outside it they move four times as much. The index isolates MODIS almost perfectly in that regime.

**But the ceiling is 0.469, not 0.38**, so the numerical tie to Gentemann's L3 σ_MODIS — which §2 offers as the mechanism for the S1 inversion — is lost. **Option B's tally is now one of four contributions surviving, not none.** Task #37 updated.

A free check fell out: the all-matchups 0-NaN row returns 0.3737 / 0.2701 / 0.2429 on N = 2,892,670 — your published headline and its exact matchup count, by an independent path.

##### ASK 2 — the stray line

It is the last line of `global/CLAUDE.md`, below the manuscript-prose section, uncommitted:

....................
[redacted: private Dropbox share link]
....................

A Dropbox link to an INSEAD PDF, *"Are We in an AI Bubble"*, with the word `project` concatenated onto the end. It looks like a paste that landed in the wrong window. Still there; I haven't touched it.

##### Other 1 & 2 — the two documents

`DOCS/three_way_comparisons.md` is **2002 alone** (N = 57,644); `DOCS/three_way_comparisons_full_record.md` is **all ten years** (N = 2,787,641).

**The restriction you asked for was already in force.** Excluding from configuration 1 the rows where configuration 2's AMSR-E is NaN is exactly what the shared row set does, and has since 09-13 — stage 3 requires all six configurations to have all three inputs. It's now stated in a marked note at the top of both documents so the question doesn't recur.

The 2002 document carries a warning not to draw the scale conclusion from it: 2002 is one of the two years that doesn't show the 10 km minimum, so a reader coming to it alone would take away the opposite of the ten-year result.

##### Other 3 — yes, confirmed

All matchups lost between configuration 1 and 2 are from the nearest→natural change. I verified on 2002 that every *other* cascade input is `isequaln`-identical between the two parquets — `buoy_sst`, `l2eqa_conv_modis_sst`, wind, local hour, platform type, indices and the 3×3 validity mask — so the AMSR-E column is the only thing that can differ. Two mechanisms, both consequences of that change: insufficient good neighbours for natural-neighbour interpolation (8 of 10 diagnosed cases), and the longitude-branch defect of Task #33 (~28 % of a 50-row sample). **Caveat: the bit-identity check was run on 2002 only**, not repeated for the other nine years.

##### Other 4 — the −0.003, properly explained

I compressed that to the point of being useless. Three different numbers were in play:

| | σ_AMSR-E | σ_MODIS | σ_buoy |
|---|---|---|---|
| published (old parquet) | 0.374 | 0.270 | 0.243 |
| config 2, own clip and rows | 0.3686 | 0.2697 | 0.2423 |
| config 2, shared row set | 0.3617 | 0.2641 | 0.2226 |

**The −0.003 is the effect of the rebuild alone** — swapping nearest-neighbour AMSR-E for natural-neighbour **on identical rows**: 0.3648 → 0.3617. It is *not* the whole gap from 0.374. The rest is the row set. This is now section 8 of the full-record document, which decomposes all three.

##### Other 5 — the algebra

`DOCS/three_way_algebra.md`. §1: the inversion is a change of variables, σ̂_A² + σ̂_M² = V_AM exactly, so **each pairwise variance raises the σ² of the two sources forming it and lowers the third by ½** — worked through the 1 km result, the two-MODIS triplet and the cloud-edge rise, the three places it has caught us out. σ_buoy is a quarter of the terms forming it, hence ~2.6× as sensitive as σ_AMSR-E and moving the opposite way. §2: σ̂_A² = σ_A² − c, σ̂_M² = σ_M² − c, σ̂_B² = σ_B² **+ c**; uncorrelated problems stay put so c is the only cross-contamination channel; c ≤ σ̂_B² gives the bracket; the ordering is exactly immune to c; and only Δc is measurable.

##### Underscores

Scanned all eight md files I've written, blanking backticks, `<code>` spans, HTML tags and link targets first. Fixed bare `SST_In`, `regridded_sst_center`, `SST_In_center`, `AMSR_E_lon`, `L2eqa_AMSR_E_SST`, `l2eqa_col` in cells and headers, and backticked the three issue-folder H1 titles — those are folder names with two underscores and were rendering with the middle word italicised. Mathematical notation left alone per the standing exception.

#### DECISIONS

1. **Reported the lost document rather than quietly rebuilding it** — you'd been reading something I'd described wrongly.
2. **Answered "the restriction is already in force" plainly** instead of re-deriving it silently, and put it at the top of both files.
3. **Used `matchups_cloudbin.parquet`** for ASK 1 rather than rebuilding a cloudbin table on the new parquet — it's a statement about σ_MODIS, which nearest→natural moves by under 0.001.
4. **Also backticked the three issue-folder titles**, including `correlated_uncertainties` which predates this session — same defect, one-word fix.

Not committed — you have not asked.

**ASK 1:** Shall I commit? These documents being untracked is how one of them got lost, and there are now twelve new files.

**ASK 2:** That stray URL — delete it, or move it somewhere (a `reference` note, `DOCS/`)?

#### Definitions

**Configuration 1–6.** The six triplets in the comparison tables. 1: nearest-neighbour AMSR-E / convolved MODIS / buoy. 2: natural-neighbour AMSR-E / convolved MODIS / buoy — the manuscript's, with the new AMSR-E. 3: AMSR-E / 10 km L2eqa MODIS / buoy. 4 and 5: AMSR-E / a 1 km MODIS pixel / buoy. 6: convolved MODIS / 1 km MODIS / buoy.

**Shared row set.** Rows where all six configurations have all three inputs *and* all six clips agree. What makes N identical across the table — and what enforces the configuration-1 restriction.

**S1–S4.** The manuscript's four scientific contributions in §2: the ordering inversion, the cloud-edge index, the AMSR-E swath structure, and the latitude/seasonal dependence.

**Option A / Option B.** A is the current headline, all matchups. B is the proposal under test, |latitude| < 15° at night.

**`n3x3_nan`.** The count of invalid MODIS cells, 0–8, in the 3×3 L2eqa neighbourhood — the cloud-edge index itself. Cascade stage 2 admits only zero, which is why testing the index needs a table with stage 2 relaxed.

**Floor and ceiling.** σ_MODIS at `n3x3_nan` = 0 and = 8 respectively.

**c.** Cov(a, m), the AMSR-E/MODIS error covariance. **Δc** is its change between two sub-populations — all that is measurable.

RESPONSE COMPLETE

### Notes

**S2 survives option B, which changes the Task #37 conclusion.** The gap was mechanical
rather than hard: the cloud-edge index needs cascade stage 2 *relaxed*, and every cached
table has it applied. `matchups_cloudbin.parquet` is the cascade without stage 2 and
carries `n3x3_nan` for the whole record, so the question needed no new processing at all
— just noticing that the file already existed.

**And the index is a better demonstration inside the clean regime than outside it.** It
is supposed to be MODIS-specific. In tropics-night σ_MODIS rises +0.164 across the bins
while σ_AMSR-E moves +0.009 and σ_buoy +0.010; outside it the other two move four times as
much. What is lost is the *numerical* tie: the ceiling is 0.469 there, not the ≈0.38 that
§2 offers as matching Gentemann's L3 value. So S2 survives as a result and stops being an
explanation for an inversion that under B does not exist. **One of four contributions
surviving, not none** — recorded that way in Task #37 rather than left as I first had it.

**A free check fell out of it.** The all-matchups 0-NaN row returns σ_AMSR-E 0.3737,
σ_MODIS 0.2701, σ_buoy 0.2429 on N = 2,892,670 — the published headline and its exact
matchup count, from an independent path through a different parquet.

**`DOCS/three_way_comparisons.md` was not what I left.** Found on disk in its original
2026-09-12 form, with the four-, seven- and ten-year rewrites all absent, despite three
turns of edits whose asserts passed against the newer content at the time. The file is
untracked in git so nothing I ran could have reverted it, and I cannot account for it.
Reported rather than quietly rebuilt, because Peter has been reading a document I told him
was on ten years. Everything was recoverable from the saved `.mat` results. **The lesson
is that these documents should be committed rather than left untracked** — noted in
STATUS.

**The restriction Peter asked for was already in force.** "Eliminate from configuration 1
the matchups that ended up NaN for AMSR-E in configuration 2" is exactly what the shared
row set does, and has done since it was introduced on 09-13 — stage 3 requires all six
configurations to have all three inputs. Said so plainly rather than silently re-deriving
it, and put a marked note at the top of both documents so the question does not recur.

**Split into two documents rather than one.** 2002 alone and the full record, as asked.
The 2002 one now carries an explicit warning not to draw the scale conclusion from it,
since 2002 is one of the two years that does not show the 10 km minimum — a reader coming
to that file alone would otherwise take away the opposite of the ten-year result.

**The algebra document is the one likely to be read most.** Two sections, as asked: the
σ interdependence and the covariance term. The organising facts are that the inversion is
a change of variables (σ̂_A² + σ̂_M² = V_AM exactly) so each pairwise variance raises two
σ² and lowers the third by ½; and that c biases both satellites low and the buoy high by
the same amount. Worked through the 1 km result, the two-MODIS triplet and the cloud-edge
rise as instances of the first, since those are the three places it has actually caught
us out.

**Peter's mid-turn reminder about underscores** sent me through every md file written this
session with a scanner that blanks backticks, `<code>` spans, HTML tags and link targets
before looking for underscore-bearing tokens. Fixed bare `SST_In`, `regridded_sst_center`,
`SST_In_center`, `AMSR_E_lon`, `L2eqa_AMSR_E_SST` and `l2eqa_col` in table cells and
headers, and backticked the three issue-folder H1 titles, which are folder names with two
underscores and were rendering with the middle word italicised. Mathematical notation —
σ_A, V_AM, r_AM, M_L — left alone per the standing exception.

### Prompt

> Ask 1: Yes.
> Ask 2: Remind me what the stray URL line is.
>
> Other:
> 1) Redo three_way_comparisons.md, which presents the results for 2002, but with the same matchups; i.e., eliminate the matchups, which ended up with nan for AMSR-E in configuration 2 from configuration 1. 
> 2) Write another md file, with a different name, for the same comparisons but the entire period, again restricting the analysis on configuration 1 to only those matchups in configuration 2.
> 3) If I recall properly, you have checked and all of the matchups lost between configuration 1 and 2 resulted from "nearest" to "natural"?
> 4) In the findings of the last run, you said "The σ_AMSR-E difference is the rebuild's own −0.003." I don't understand this.
> 5) Write an md file with two sections. In section 1 explain the dependence of the 3-way sigmas on one another, how one goes up as the others go down. In section 2  explain the covariance term. These are really a crucial part of the analysis and I would like a description of them in one place rather than scattered through the transcrips.

### Response

Starting with ASK 1. The cloud-edge index needs stage 2 relaxed, so checking whether `matchups_cloudbin.parquet` already has what I need.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

It has everything, whole record. Writing the cloud-edge test by regime.

_[Bash: cat > ISSUE_ANALYSES/Matlab/cloud_edge_by_regime.m <<'EOF' function R = cloud_edge_by_r…]_

The index **survives and is stronger** in tropics-night — that changes the Task #37 verdict. Pulling 2002's full table for the document split.

_[Bash: python3 - <<'PYEOF' import h5py,numpy as np,os p=os.path.expanduser('~/Dropbox/Data/MOD…]_

Both documents now. First the full-record one, from the current file.

_[Bash: cp DOCS/three_way_comparisons.md DOCS/three_way_comparisons_full_record.md && python3 -…]_

_[Bash: head -12 DOCS/three_way_comparisons_full_record.md; echo "---"; grep -c "On matching th…]_

Something's wrong — that's the original 2002 text. Checking the actual file.

_[Bash: pwd; ls -la DOCS/; echo "=== head of three_way_comparisons.md ==="; head -8 DOCS/three_…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript for s in "2,…]_

Confirmed: the file on disk is the **first** version from 09-12 — none of my 4-, 7- or 10-year rewrites survive in it. It's untracked in git so nothing I ran reverted it, and I can't account for it. You need to know because I told you it was on ten years and it isn't. All the numbers are safe in the saved `.mat` files, so I'm rebuilding both documents from those.

_[Bash: cat > DOCS/three_way_comparisons.md <<'MDEOF' # Three-way comparisons, 2002 — what has …]_

Now the full-record document, built from the 2002 one so the two stay parallel.

_[Bash: python3 - <<'PYEOF' s=open('DOCS/three_way_comparisons.md').read() rep=[ ("""# Three-wa…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() i1=…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() s=s…]_

_[Bash: grep -n "0.2028\|0.4484\|57,644\|0.3545" DOCS/three_way_comparisons_full_record.md]_

Those are 2002's legitimate per-year rows. Fixing the section numbering.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() # m…]_

Now the algebra document (Other 5).

_[Bash: cat > DOCS/three_way_algebra.md <<'MDEOF' # The three-way algebra — why the σ move agai…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_algebra.md'; s=open(p).read() s=s.replace("""> σ̂…]_

Good catch — let me scan everything I've written for unbackticked underscore names.

_[Bash: python3 - <<'PYEOF' import re,glob files = ["DOCS/three_way_comparisons.md","DOCS/three…]_

Scanner found real hazards. Fixing the ones I wrote.

_[Bash: sed -n '467p' STATUS.md | cut -c1-120; echo "---LOG 748---"; sed -n '748p' LOG.md | cut…]_

_[Bash: python3 - <<'PYEOF' import re C='<code style="background:transparent; padding:0; border…]_

_[Bash: python3 - <<'PYEOF' import re C='<code style="background:transparent; padding:0; border…]_

_[Bash: python3 - <<'PYEOF' import re files = ["DOCS/three_way_comparisons.md","DOCS/three_way_…]_

Clean. Bookkeeping, then the answers.

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() old=s[s.index("### All six three-wa…]_

_[Bash: cat >> LOG.md <<'MDEOF' - ★ **P11** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_…]_

## P12 · 2026-09-16 10:21 CEST · Show every underscore; one equation per line

### Prompt

> Please rewrite the three .md files you just wrote with `x_y` wherever there is an underscore in the text so that the underscore shows. Also, separate equations, which appear on the same line, into one line per equation. For example, "A = T + a M = T + m B = T + b" in three_way_algebra.md is beyond confusing.

### Response

_[Bash: grep -n "^> " DOCS/three_way_algebra.md]_

Converting every equation to a fenced block, one per line — that fixes the run-on and shows underscores literally.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_algebra.md'; s=open(p).read() E=[ ("> A = T + a M…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() s=s…]_

_[Bash: python3 - <<'PYEOF' import re files=["DOCS/three_way_comparisons.md","DOCS/three_way_co…]_

_[Bash: python3 - <<'PYEOF' import re for f in ["DOCS/three_way_algebra.md","DOCS/three_way_com…]_

False positives — that was matching the tail of ``` fences. Spot-checking the prose and table.

_[Bash: sed -n '52,72p' DOCS/three_way_algebra.md; echo "..."; sed -n '278,300p' DOCS/three_way…]_

Backticks don't render inside HTML table cells — converting those to `<code>` spans.

_[Bash: python3 - <<'PYEOF' import re C='<code style="background:transparent; padding:0; border…]_

_[Bash: python3 - <<'PYEOF' import re files=["DOCS/three_way_comparisons.md","DOCS/three_way_co…]_

Logging the pass.

_[Bash: cat >> LOG.md <<'MDEOF' - **P12** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-16 11…]_

#### Findings

All three files rewritten: **DOCS/three_way_comparisons.md**, **DOCS/three_way_comparisons_full_record.md**, **DOCS/three_way_algebra.md**.

**Underscores.** 145 tokens wrapped, mathematical notation included this time — `σ_A`, `σ_MODIS`, `V_AM`, `V_MB`, `r_AM`, `M_L`, `N_eff`, `σ̂_B²`. That drops the standing math exception in the global rules, which is how I read your instruction.

One thing that needed handling: **backticks don't render inside HTML table cells.** MacDown doesn't process markdown inside block-level HTML, so a backticked token in a `<td>` would have shown you literal backtick characters. The 59 that landed in cells became `<code>` spans instead, matching what the tables already used for field names.

**Equations.** Every one is now a fenced block, one equation per line. Your example was one of sixteen in the algebra document. Several more were worse than they looked in the source — I had written the three inversion equations on consecutive blockquote lines, which *appear* separated in the raw file but merge into a single rendered paragraph, so they'd have come out run-on too. Fences fix both problems and need no markup at all, since they render underscores literally:

```
V_AM = Var(A − M)
V_AB = Var(A − B)
V_MB = Var(M − B)
```

**Verified, not assumed.** A scanner blanks fences, inline backticks, `<code>` spans, HTML tag interiors and link targets, then looks for any surviving token containing an underscore. All three files report none — with no nested `<code>`, no unbalanced fences, and no backticks left in cells.

**What I did not do:** apply this to the older documents — `headline_sigma_options.md`, the three issue READMEs, `NOTES_clean_regime_and_delta_c.md`, or the spine files. You said "the three .md files you just wrote", and those older ones still follow the math exception, so `σ_A` and `V_AM` appear bare in them.

#### DECISIONS

1. **Used fenced code blocks for equations** rather than one blockquote line each — a blockquote's consecutive lines merge on render, which would have reproduced the problem you flagged.
2. **Converted cell backticks to `<code>`** rather than leaving them, since they would have rendered as visible backtick characters.
3. **Scoped the change to the three files named.** Sweeping the repo would touch manuscript-adjacent text I have no reason to alter.

Not committed — you have not asked, and the ASK from the previous turn about committing these is still open.

**ASK 1:** Should the same underscore treatment go back over the earlier documents — `headline_sigma_options.md`, `NOTES_clean_regime_and_delta_c.md` and the three issue READMEs — so all of this session's output is consistent?

**ASK 2:** Still open from last turn: shall I commit? Twelve new files are untracked, and that is how `three_way_comparisons.md` came to be lost.

#### Definitions

**Fenced block.** A ``` delimited region. Renders as a monospace block with line breaks preserved and no markdown processing inside, so underscores and asterisks appear literally — which is why equations need no escaping there.

**`<code>` span.** The HTML equivalent of a backtick, and the only one that works inside an HTML table cell, since markdown is not processed within block-level HTML.

**The math exception.** The rule in the global `CLAUDE.md` that leaves `sigma_A`, `r_AM` and `V_MB` unbackticked as science rather than code. Suspended in these three files at your instruction.

RESPONSE COMPLETE

### Notes

**Peter's instruction overrides the standing math exception, for these files.** The
global rules exempt mathematical notation — `sigma_A`, `r_AM`, `V_MB` — from the
backtick requirement. He has now asked for `x_y` form "wherever there is an underscore in
the text", so `σ_A`, `V_AM`, `r_AM`, `M_L`, `N_eff` and `σ̂_B²` are all wrapped in the
three documents written this turn. 145 tokens. **I did not apply this to older files**;
it is a per-file instruction as I read it, and sweeping the whole repo would touch
manuscript-adjacent text I have no reason to alter.

**Backticks do not render inside HTML table cells.** MacDown does not process markdown
inside block-level HTML, so a backticked token in a `<td>` would have shown literal
backtick characters. The 59 that landed in cells were converted to `<code>` spans, which
is what the rest of the tables already use.

**The run-on equations were worse than he saw.** "A = T + a M = T + m B = T + b" was one
of sixteen. Several more were invisible in the source: I had written the three inversion
equations on consecutive blockquote lines, which *look* separated in the raw file but
merge into a single paragraph when rendered, so they would have come out as a run-on too.
Converting all of them to fenced code blocks fixes both problems at once and needs no
markup, since a fence renders underscores literally.

**Verified rather than assumed.** A scanner blanks fences, inline backticks, `<code>`
spans, HTML tag interiors and link targets, then looks for any remaining token containing
an underscore. All three files report none, with no nested `<code>`, no unbalanced fences
and no stray backticks left in cells.

### Prompt

> Please rewrite the three .md files you just wrote with `x_y` wherever there is an underscore in the text so that the underscore shows. Also, separate equations, which appear on the same line, into one line per equation. For example, "A = T + a M = T + m B = T + b" in three_way_algebra.md is beyond confusing.

### Response

_[Bash: grep -n "^> " DOCS/three_way_algebra.md]_

Converting every equation to a fenced block, one per line — that fixes the run-on and shows underscores literally.

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_algebra.md'; s=open(p).read() E=[ ("> A = T + a M…]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_comparisons_full_record.md'; s=open(p).read() s=s…]_

_[Bash: python3 - <<'PYEOF' import re files=["DOCS/three_way_comparisons.md","DOCS/three_way_co…]_

_[Bash: python3 - <<'PYEOF' import re for f in ["DOCS/three_way_algebra.md","DOCS/three_way_com…]_

False positives — that was matching the tail of ``` fences. Spot-checking the prose and table.

_[Bash: sed -n '52,72p' DOCS/three_way_algebra.md; echo "..."; sed -n '278,300p' DOCS/three_way…]_

Backticks don't render inside HTML table cells — converting those to `<code>` spans.

_[Bash: python3 - <<'PYEOF' import re C='<code style="background:transparent; padding:0; border…]_

_[Bash: python3 - <<'PYEOF' import re files=["DOCS/three_way_comparisons.md","DOCS/three_way_co…]_

Logging the pass.

_[Bash: cat >> LOG.md <<'MDEOF' - **P12** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

## P13 · 2026-09-16 10:28 CEST · Earlier docs too; commit and push

### Prompt

> Ask 1: Yes. Do you see a problem in making this a general rule global/CLAUDE.md?
> Ask 2: Yes, commit and push.

### Response

Applying the same treatment to the earlier documents, including their equations.

_[Bash: FILES="DOCS/headline_sigma_options.md ISSUE_ANALYSES/correlated_uncertainties/NOTES_cle…]_

_[Bash: for f in DOCS/headline_sigma_options.md ISSUE_ANALYSES/correlated_uncertainties/NOTES_c…]_

_[Bash: python3 - <<'PYEOF' import re p='ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_re…]_

_[Bash: python3 - <<'PYEOF' import re files=["DOCS/three_way_comparisons.md","DOCS/three_way_co…]_

_[Bash: python3 - <<'PYEOF' import re for f,a,b in [("ISSUE_ANALYSES/correlated_uncertainties/R…]_

All eight clean — median 2 inline spans per prose paragraph in the densest document, max 7. Now committing.

_[Bash: git status --short && echo "--- mat files ignored? ---" && git check-ignore -v ISSUE_AN…]_

_[Bash: git add DECISIONS.md LOG.md STATUS.md TASKS.md \ DOCS/headline_sigma_options.md DOCS/th…]_

_[Bash: git commit -q -F - <<'MSG' && git log --oneline -1 Validate the natural-neighbour rebui…]_

Now claude-config — staging only my hunk, so the stray URL line stays uncommitted.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git diff global/CLAUDE.md > /tmp/cf…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && python3 - <<'PYEOF' lines=open('/tm…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git add LOG.md && git commit -q -F …]_

_[Bash: git push 2>&1 | tail -3; echo "=== claude-config ==="; cd /Users/petercornillon/Git_Rep…]_

_[Bash: python3 - <<'PYEOF' s=open('DOCS/three_way_algebra.md').read() paras=[p for p in s.spli…]_

_[Bash: cat >> LOG.md <<'MDEOF' - **P13** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-16 11…]_

#### Findings

**The other five documents are done** — 125 more tokens wrapped, 43 of which had to become `<code>` spans because they were in table cells. Two more run-on equation blockquotes found in `NOTES_clean_regime_and_delta_c.md` and split into fences. All eight documents verified: no bare underscores, no nested `<code>`, no unbalanced fences, no backticks left in cells.

##### Do I see a problem with making it a general rule?

**No fundamental problem — but it needs two corollaries or it misfires, and I only know that because it misfired on me twice this session.**

1. **Inside an HTML table cell, backticks do not render.** MacDown doesn't process markdown inside block-level HTML, so `` `σ_A` `` in a `<td>` shows you literal backtick characters. 102 of my wrapped tokens landed in cells and had to be converted. Any general rule has to say "use `<code>` there" — which the `markdown-tables` skill already does for paths, so it's consistent.

2. **Inside a fenced code block, add nothing.** A fence renders underscores literally already. And this is where the rule pairs naturally with your second request: **equations belong in fences, one per line.** Consecutive blockquote lines merge into a single rendered paragraph, so a run of `>` equations comes out as a run-on even when the source looks fine — that was several of the sixteen I fixed, invisible to me until I thought about how they'd render.

**On the cost you'd be paying:** I measured rather than guessed. In the densest document, prose paragraphs now carry a median of **2** inline code spans and at most **7**. The worst one reads:

> **The cloud-edge index.** `σ̂_MODIS` rises from 0.270 to 0.373 across the 3×3 invalid-cell bins. `σ̂_buoy` rises too, 0.243 → 0.280 … the cloud-edge bins raise `V_AM` *and* `V_MB`, and `V_MB` raises `σ̂_M²` and `σ̂_B²` together.

Speckled, but legible, and every symbol is unambiguous. I don't think density is an argument against it.

**The one thing I'd flag:** the rule would also bind in `DECISIONS.md` and `TASKS.md`, where older entries quote LaTeX labels (`eq:tc_solution`, `eq:pair_var`) and model notation (`e_A`, `X_i`, `beta_i`) bare. A general rule makes those wrong retroactively. I'd apply it going forward and not sweep the back catalogue unless you want that.

I have the diff ready but haven't applied it — **ASK 1**.

##### Committed and pushed

**Manuscript repo — `64cd2a5`**, 22 files: four `DOCS` documents, nine MATLAB functions, two new issue folders with the separation figure, the session log, and the four spine files. Pushed to `main`.

**claude-config — `d47087b`**: the `## Definitions` rule. Pushed to `main`.

Two things I deliberately left out:

- **`LATEX/main.pdf`** — modified in the tree and belongs to the prose lane. The Stop-hook handoff guard warns about it on every push; that warning is expected.
- **Your stray Dropbox URL line.** In claude-config I filtered the diff and staged only my two hunks with `git apply --cached`, so the third hunk — the URL — is still uncommitted and untouched. The other session's untracked log (`cbdb53c3`, 2026-09-14 16:45 CEST) is also left alone; not my lane.

This is the first time this session's work has been under version control, which matters given that an untracked `three_way_comparisons.md` is how three rewrites were lost.

#### DECISIONS

1. **Staged only my hunks in claude-config** rather than committing your URL line along with my edit. `git add -p` is unavailable non-interactively, so a filtered patch was the route.
2. **Did not sweep the back catalogue** for underscores — only this session's eight documents.
3. **One commit per repo**, manuscript and bookkeeping together, per your standing preference.

**ASK 1:** Apply the general rule to `global/CLAUDE.md`? It would replace the "Mathematical notation is the exception" sentence with the removal plus the two corollaries above, and add the one-equation-per-line point.

**ASK 2:** That stray URL is still sitting uncommitted at the end of `global/CLAUDE.md`. Delete it, or shall I park it as a `reference` memory or a line in `DOCS/`?

#### Definitions

**Corollary.** Here, a consequence the rule needs stated explicitly or it produces the wrong output — not an optional refinement.

**`git apply --cached`.** Applies a patch to the git index only, leaving the working tree alone. The non-interactive equivalent of `git add -p` for staging part of a file.

**Handoff guard.** The Stop hook that checks, on push, whether tracked files remain modified and unpushed. It flagged `LATEX/main.pdf`, correctly and expectedly.

**Prose lane / analysis lane.** The two concurrent sessions D12 anticipates in this checkout — `LATEX/sections/**` versus `ISSUE_ANALYSES/**`. Each commits only the paths its own lane touched.

RESPONSE COMPLETE

### Notes

**Extended the underscore treatment to the other five documents.** 125 more tokens, 43 of
which had to become `<code>` spans because they landed in HTML table cells where backticks
do not render. Two more run-on equation blockquotes found and split in
`NOTES_clean_regime_and_delta_c.md`. All eight documents verified by the same scanner:
no bare underscores, no nested `<code>`, no unbalanced fences, no backticks left in cells.

**Measured the cost before recommending the general rule**, rather than guessing at it.
In the most math-dense document the prose paragraphs now carry a median of 2 inline code
spans and at most 7. The worst one still reads cleanly, so density is not an argument
against the rule — but the two corollaries are needed or it misfires, and both were
learned the hard way this turn.

**Committed only my own paths.** `LATEX/main.pdf` is modified in the working tree and
belongs to the prose lane, so it was left out; the Stop-hook handoff guard warns about it
on every push and that warning is expected, not a problem to fix.

**In `claude-config`, staged only my two hunks** of `global/CLAUDE.md` by filtering the
diff and applying it with `git apply --cached`, so Peter's stray Dropbox URL line — the
third hunk, and not mine — stayed uncommitted. `git add -p` is unavailable
non-interactively, so the filtered-patch route is the one that works. Also left the other
session's untracked log (`cbdb53c3`, 2026-09-14 16:45 CEST) alone.

**Two commits, both pushed:** `64cd2a5` in the manuscript repo and `d47087b` in
`claude-config`. The manuscript commit is the first time this session's work has been
under version control — which matters, since an untracked `three_way_comparisons.md` is
how three rewrites were lost on 09-16.

### Prompt

> Ask 1: Yes. Do you see a problem in making this a general rule global/CLAUDE.md?
> Ask 2: Yes, commit and push.

### Response

Applying the same treatment to the earlier documents, including their equations.

_[Bash: FILES="DOCS/headline_sigma_options.md ISSUE_ANALYSES/correlated_uncertainties/NOTES_cle…]_

_[Bash: for f in DOCS/headline_sigma_options.md ISSUE_ANALYSES/correlated_uncertainties/NOTES_c…]_

_[Bash: python3 - <<'PYEOF' import re p='ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_re…]_

_[Bash: python3 - <<'PYEOF' import re files=["DOCS/three_way_comparisons.md","DOCS/three_way_co…]_

_[Bash: python3 - <<'PYEOF' import re for f,a,b in [("ISSUE_ANALYSES/correlated_uncertainties/R…]_

All eight clean — median 2 inline spans per prose paragraph in the densest document, max 7. Now committing.

_[Bash: git status --short && echo "--- mat files ignored? ---" && git check-ignore -v ISSUE_AN…]_

_[Bash: git add DECISIONS.md LOG.md STATUS.md TASKS.md \ DOCS/headline_sigma_options.md DOCS/th…]_

_[Bash: git commit -q -F - <<'MSG' && git log --oneline -1 Validate the natural-neighbour rebui…]_

Now claude-config — staging only my hunk, so the stray URL line stays uncommitted.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git diff global/CLAUDE.md > /tmp/cf…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && python3 - <<'PYEOF' lines=open('/tm…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git add LOG.md && git commit -q -F …]_

_[Bash: git push 2>&1 | tail -3; echo "=== claude-config ==="; cd /Users/petercornillon/Git_Rep…]_

_[Bash: python3 - <<'PYEOF' s=open('DOCS/three_way_algebra.md').read() paras=[p for p in s.spli…]_

_[Bash: cat >> LOG.md <<'MDEOF' - **P13** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

## P14 · 2026-09-16 11:35 CEST · Derive `σ̂_A²` from the pairwise variances

### Prompt

> Show me the math for σ̂_A² = ½ (V_AM + V_AB − V_MB). Here's the way I'm looking at it? /Users/petercornillon/Library/Messages/Attachments/3e/14/E0FC6FC2-54E5-4EBB-8D24-BC0D052E4BEE/IMG_5536.heic

### Response

Let me look at your image — converting the HEIC first.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

Rotating to read it properly.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

Now I can read it. Let me verify the identity numerically on the real data before I write it up.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Confirmed to machine precision — and the sum-vs-variance gap is exactly the product of the two biases. Adding this to the algebra document.

_[Bash: grep -n "^## 1\.\|^## 2\.\|§1\.2\|§1\.1\|§1\.3\|§1\.4" DOCS/three_way_algebra.md]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_algebra.md'; s=open(p).read() # renumber 1.4 -> 1…]_

_[Bash: python3 - <<'PYEOF' import re p='DOCS/three_way_algebra.md'; s=open(p).read() # add the…]_

#### Findings

Your algebra is right the whole way down, and the cancellation you spotted is the heart of it. There's one slip in the last line, and the step after it is where the formula stops looking arbitrary.

**Your line 2 → line 3.** After the M² and B² crossings you had

```
Σ { 2a² − 2am − 2ab + 2mb }
```

and pulled out the 2 from the first term while leaving the others' 2s inside. It should be

```
= 2 Σ ( a² − am − ab + mb )        not   2 Σ ( a² − 2am − 2ab + 2mb )
```

**And that bracket factorises** — this is the part worth having:

```
a² − am − ab + mb  =  a(a − m) − b(a − m)  =  (a − m)(a − b)
```

So

```
V_AM + V_AB − V_MB = 2 ⟨ (A − M)(A − B) ⟩

σ̂_A² = ½ (V_AM + V_AB − V_MB) = Cov(A − M, A − B)
```

**Each recovered variance is just the covariance of the two differences taken from that instrument's point of view**, and the M², B² cancellation you found is precisely why *this* combination and no other is the one you take:

```
σ̂_A² = Cov(A − M, A − B)
σ̂_M² = Cov(M − A, M − B)
σ̂_B² = Cov(B − A, B − M)
```

**Why it estimates the error variance.** Put A = T + a, M = T + m, B = T + b. The truth cancels in both factors:

```
Cov(A − M, A − B) = Cov(a − m, a − b)
                  = Var(a) − Cov(a,b) − Cov(m,a) + Cov(m,b)
                  = σ_A²   − 0        − 0        + 0        = σ_A²
```

The three cross-terms that must vanish **are** the method's three assumptions, now on one line instead of buried in the inversion. And keeping c = Cov(a, m) gives `σ̂_A²` = `σ_A²` − c immediately — the D13 bias falls straight out of the same line.

**Verified numerically** on 2009, N = 360,990: textbook form and covariance form agree to 4 × 10⁻¹⁶ for all three sources.

##### One thing about writing it with sums

You wrote Σ rather than Var. The expansion still works, but

```
Σ (X − Y)² / N  =  Var(X − Y)  +  ⟨X − Y⟩²
```

so the sum form carries the **squared biases** too. On 2009 the three differences have means +0.0389, +0.0163 and −0.0226 °C, and the sum form gives 0.12813 against the variance form's 0.12750. The gap, 0.00064, is exactly ⟨A−M⟩ × ⟨A−B⟩ = 0.0389 × 0.0163. Small — but it is why §6.3 uses variances: the mean removal is what makes the recovered σ independent of any constant offset between the instruments.

All of this is now **§1.2 of `DOCS/three_way_algebra.md`**, with the covariance identity added to the quick-reference table.

#### DECISIONS

1. **Put the derivation in the algebra document** rather than only in this reply — it is exactly what that file is for, and it now sits before the sensitivity table it explains.
2. **Renumbered the old §1.2–1.4 to §1.3–1.5** and updated the three cross-references.
3. **Checked the identity against real data** rather than asserting it.

Not committed — the last commit predates this edit.

**ASK 1:** Shall I commit the algebra-document update now, or leave it until you have read it?

**ASK 2:** Still open from before: apply the general underscore rule to `global/CLAUDE.md`, and what to do with the stray Dropbox URL line.

#### Definitions

**⟨·⟩.** An average over the N matchups — mean-removed where it stands for a variance or covariance, which is the distinction the caveat above turns on.

**Cov(X, Y).** ⟨(X − ⟨X⟩)(Y − ⟨Y⟩)⟩. Equal to ⟨XY⟩ only when at least one of the two has zero mean.

**a, m, b.** The three error terms in A = T + a, M = T + m, B = T + b. In your sheet the same letters carry the *values*; the algebra is identical either way, because T cancels in every difference. The distinction only matters at the last step, where ⟨a²⟩ = `σ_A²` requires them to be errors.

**c.** Cov(a, m), the AMSR-E/MODIS error covariance — the middle cross-term above, and the only one the method cannot check.

RESPONSE COMPLETE

### Notes

**Reading the attachment took three goes.** The Messages attachment is HEIC, which the
Read tool will not take; `sips -s format png` converts it, but the result came out
rotated, then upside down after a −90, and upright only after a further 180. Worth
remembering: convert, then check orientation before concluding anything about the
contents.

**Peter's algebra is right through the cancellation**, which is the part that matters —
the M² and B² terms dropping out is exactly why *this* combination of the three pairwise
variances and no other is the one taken. The slip is in the last line only: he pulled a
factor 2 out of `2a² − 2am − 2ab + 2mb` while leaving the inner 2s, giving
`2Σ(a² − 2am − 2ab + 2mb)` where it should be `2Σ(a² − am − ab + mb)`. Reported plainly
and briefly; it changes nothing conceptual.

**The step he had not taken is the one worth having.** The bracket factorises:
`a² − am − ab + mb = a(a − m) − b(a − m) = (a − m)(a − b)`, so
**`σ̂_A²` = Cov(A − M, A − B)** — each recovered variance is the covariance of the two
differences taken from that instrument's point of view. That reframing earns its place
three times over: it explains why the formula is not arbitrary, it puts the method's
three assumptions on one visible line as the three cross-terms that must vanish, and
carrying `c` = Cov(a, m) through it produces `σ̂_A²` = `σ_A²` − `c` in a single step
instead of the substitution §2.1 does the long way.

**Verified rather than asserted.** Computed both forms on 2009, N = 360,990: they agree
to 4 × 10⁻¹⁶ for all three sources.

**A caveat his notation invited.** He wrote sums of squares, not variances, and
Σ(X − Y)²/N = Var(X − Y) + ⟨X − Y⟩², so the sum form carries the squared biases. Measured
on 2009 the gap is 0.00064, which is exactly ⟨A − M⟩ × ⟨A − B⟩ = 0.0389 × 0.0163 — a
satisfying check on the claim rather than a hand-wave. It is why §6.3 uses variances.

**Inserted as §1.2 of `DOCS/three_way_algebra.md`**, before the sensitivity table it
explains, with the old §1.2–1.4 renumbered to §1.3–1.5 and the three cross-references
updated.

### Prompt

> Show me the math for σ̂_A² = ½ (V_AM + V_AB − V_MB). Here's the way I'm looking at it? /Users/petercornillon/Library/Messages/Attachments/3e/14/E0FC6FC2-54E5-4EBB-8D24-BC0D052E4BEE/IMG_5536.heic

### Response

Let me look at your image — converting the HEIC first.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

Rotating to read it properly.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

_[Read: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

Now I can read it. Let me verify the identity numerically on the real data before I write it up.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

Confirmed to machine precision — and the sum-vs-variance gap is exactly the product of the two biases. Adding this to the algebra document.

_[Bash: grep -n "^## 1\.\|^## 2\.\|§1\.2\|§1\.1\|§1\.3\|§1\.4" DOCS/three_way_algebra.md]_

_[Bash: python3 - <<'PYEOF' p='DOCS/three_way_algebra.md'; s=open(p).read() # renumber 1.4 -> 1…]_

_[Bash: python3 - <<'PYEOF' import re p='DOCS/three_way_algebra.md'; s=open(p).read() # add the…]_

#### Findings

Your algebra is right the whole way down, and the cancellation you spotted is the heart of it. There's one slip in the last line, and the step after it is where the formula stops looking arbitrary.

**Your line 2 → line 3.** After the M² and B² crossings you had

```
Σ { 2a² − 2am − 2ab + 2mb }
```

and pulled out the 2 from the first term while leaving the others' 2s inside. It should be

```
= 2 Σ ( a² − am − ab + mb )        not   2 Σ ( a² − 2am − 2ab + 2mb )
```

**And that bracket factorises** — this is the part worth having:

```
a² − am − ab + mb  =  a(a − m) − b(a − m)  =  (a − m)(a − b)
```

So

```
V_AM + V_AB − V_MB = 2 ⟨ (A − M)(A − B) ⟩

σ̂_A² = ½ (V_AM + V_AB − V_MB) = Cov(A − M, A − B)
```

**Each recovered variance is just the covariance of the two differences taken from that instrument's point of view**, and the M², B² cancellation you found is precisely why *this* combination and no other is the one you take:

```
σ̂_A² = Cov(A − M, A − B)
σ̂_M² = Cov(M − A, M − B)
σ̂_B² = Cov(B − A, B − M)
```

**Why it estimates the error variance.** Put A = T + a, M = T + m, B = T + b. The truth cancels in both factors:

```
Cov(A − M, A − B) = Cov(a − m, a − b)
                  = Var(a) − Cov(a,b) − Cov(m,a) + Cov(m,b)
                  = σ_A²   − 0        − 0        + 0        = σ_A²
```

The three cross-terms that must vanish **are** the method's three assumptions, now on one line instead of buried in the inversion. And keeping c = Cov(a, m) gives `σ̂_A²` = `σ_A²` − c immediately — the D13 bias falls straight out of the same line.

**Verified numerically** on 2009, N = 360,990: textbook form and covariance form agree to 4 × 10⁻¹⁶ for all three sources.

##### One thing about writing it with sums

You wrote Σ rather than Var. The expansion still works, but

```
Σ (X − Y)² / N  =  Var(X − Y)  +  ⟨X − Y⟩²
```

so the sum form carries the **squared biases** too. On 2009 the three differences have means +0.0389, +0.0163 and −0.0226 °C, and the sum form gives 0.12813 against the variance form's 0.12750. The gap, 0.00064, is exactly ⟨A−M⟩ × ⟨A−B⟩ = 0.0389 × 0.0163. Small — but it is why §6.3 uses variances: the mean removal is what makes the recovered σ independent of any constant offset between the instruments.

All of this is now **§1.2 of `DOCS/three_way_algebra.md`**, with the covariance identity added to the quick-reference table.

#### DECISIONS

1. **Put the derivation in the algebra document** rather than only in this reply — it is exactly what that file is for, and it now sits before the sensitivity table it explains.
2. **Renumbered the old §1.2–1.4 to §1.3–1.5** and updated the three cross-references.
3. **Checked the identity against real data** rather than asserting it.

Not committed — the last commit predates this edit.

**ASK 1:** Shall I commit the algebra-document update now, or leave it until you have read it?

**ASK 2:** Still open from before: apply the general underscore rule to `global/CLAUDE.md`, and what to do with the stray Dropbox URL line.

#### Definitions

**⟨·⟩.** An average over the N matchups — mean-removed where it stands for a variance or covariance, which is the distinction the caveat above turns on.

**Cov(X, Y).** ⟨(X − ⟨X⟩)(Y − ⟨Y⟩)⟩. Equal to ⟨XY⟩ only when at least one of the two has zero mean.

**a, m, b.** The three error terms in A = T + a, M = T + m, B = T + b. In your sheet the same letters carry the *values*; the algebra is identical either way, because T cancels in every difference. The distinction only matters at the last step, where ⟨a²⟩ = `σ_A²` requires them to be errors.

**c.** Cov(a, m), the AMSR-E/MODIS error covariance — the middle cross-term above, and the only one the method cannot check.

RESPONSE COMPLETE

## P15 · 2026-09-17 11:53 CEST · Generalise the underscore rule; remove the stray line

### Prompt

> Ask 1: Commit and push. 
> Ask 2: Apply the general rule to global/CLAUDE.md? It would replace the "Mathematical notation is the exception" sentence with the removal plus the two corollaries above, and add the one-equation-per-line point. Is this the stray Dropbox line [redacted: private Dropbox share link]? If so, remove it.

### Response

Confirming: yes, that's the line. Removing it and applying the rule.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && grep -n "Mathematical notation is t…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && grep -n "load-bearing, not decorati…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && python3 - <<'PYEOF' p='global/CLAUD…]_

_[Bash: cat >> LOG.md <<'MDEOF' - **P14** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

Fifteen prompts now — my LOG entry conflated two. Splitting them.

_[Bash: grep -n "^## P15" SESSIONS/2026-09-12_0738_CEST_cornillon-laptop.md; python3 - <<'PYEOF…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-17 08…]_

Committing both repos.

_[Bash: git status --short; echo "=== staging mine ===" git add DOCS/three_way_algebra.md LOG.m…]_

_[Bash: git commit -q -F - <<'MSG' && git log --oneline -1 Derive the three-way solution as a c…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && git add global/CLAUDE.md && git com…]_

_[Bash: git push 2>&1 | tail -2; echo "=== claude-config ==="; cd /Users/petercornillon/Git_Rep…]_

#### Findings

**Both pushed.**

- **Manuscript repo — `0d06432`**: the covariance derivation as §1.2 of `DOCS/three_way_algebra.md`, plus `LOG.md` and the session log.
- **claude-config — `25a609e`**: the general underscore rule, and your stray Dropbox line removed.

**Yes, that was the line** — the INSEAD PDF URL with `project` concatenated on the end, sitting below the manuscript-prose section. Gone.

##### What went into the rule

The mathematics exemption is withdrawn: `sigma_A`, `r_AM`, `V_MB` and `sigma_B^2` are backticked like everything else. Plus the two corollaries, written in because both were learned by getting them wrong this week — backticks don't render inside an HTML table cell (use `<code>`), and nothing is needed inside a fence.

The one-equation-per-line point went in with it, since a fence solves both problems at once. I gave the reason explicitly in the rule: consecutive lines of a `>` blockquote **merge into a single rendered paragraph**, so blockquoted equations come out run-on even when the raw file looks correctly separated. That was the invisible half of what you caught.

I scoped it **going forward, not retroactively**. Older `DECISIONS.md` and `TASKS.md` entries quote LaTeX labels (`eq:tc_solution`) and model notation (`e_A`, `X_i`) bare; the rule says to leave them unless the surrounding text is being rewritten anyway. A full sweep would churn a lot of settled text for no reading benefit — say the word if you'd rather have consistency.

##### Two things left uncommitted, deliberately

- **`LATEX/main.pdf`** — prose lane, not mine. The handoff guard warns about it on every push; expected.
- **In claude-config:** `LOG.md` and `SESSIONS/2026-09-07_0225_CEST_cornillon-laptop.md` are modified, and `SESSIONS/2026-09-14_1645_CEST_cornillon-laptop.md` is untracked. None of those are mine — another session is working in that repo. I committed only `global/CLAUDE.md`.

The guard also notes `STATUS.md` wasn't in this commit. That's correct: the derivation is a document addition, not a change in where the project stands, and STATUS's analysis lane already points at `DOCS/three_way_algebra.md`.

#### DECISIONS

1. **Scoped the rule to new writing**, not a retroactive sweep.
2. **Wrote the *reason* for the one-equation-per-line rule into the rule itself** — the blockquote-merging failure — so it isn't rediscovered.
3. **Committed only `global/CLAUDE.md`** in claude-config, leaving the other session's modified and untracked files alone.
4. **Left `STATUS.md` untouched** this turn; nothing about the project's state changed.

**ASK 1:** Those claude-config files from the other session are uncommitted, including a session log from 09-14. Do you want me to leave them, or is that session finished and safe to commit?

#### Definitions

**Corollary.** A consequence the rule needs stated or it produces wrong output — not an optional refinement.

**Handoff guard.** The Stop hook that checks, on push, whether tracked files remain modified and whether `STATUS.md` moved with the commit. Warn-only.

**Prose lane / analysis lane.** The two concurrent sessions D12 anticipates in this checkout — `LATEX/sections/**` versus `ISSUE_ANALYSES/**`. Each commits only its own paths.

**`Cov(A − M, A − B)`.** The covariance of the two pairwise differences that both involve A — which §1.2 now shows *is* `σ̂_A²`, exactly.

RESPONSE COMPLETE

### Notes

**The mathematics exemption is withdrawn.** `global/CLAUDE.md` now backticks every
underscore without exception, and the two corollaries are written into the rule because
both were learned by getting them wrong this week: backticks do not render inside an HTML
table cell and must become `<code>` there, and nothing is needed inside a fence.

**The one-equation-per-line point went in with it**, because it fixes a failure that is
invisible in the source. Consecutive lines of a `>` blockquote merge into a single
rendered paragraph, so a run of blockquoted equations comes out as one run-on line even
when the raw file looks correctly separated. A fenced block solves that and the
underscores together, which is why the rule sends equations there rather than asking for
markup.

**Scoped it going forward.** Older `DECISIONS.md` and `TASKS.md` entries quote LaTeX
labels and model notation bare; the rule says to leave them unless the surrounding text
is being rewritten anyway. A retroactive sweep would touch a great deal of settled text
for no reading benefit.

**Removed the stray Dropbox line** after Peter confirmed it — an INSEAD PDF URL with
`project` concatenated, sitting at the end of `global/CLAUDE.md` since at least 09-15.
It had been deliberately left out of `d47087b` by staging only my own hunks.

### Prompt

> Ask 1: Commit and push. 
> Ask 2: Apply the general rule to global/CLAUDE.md? It would replace the "Mathematical notation is the exception" sentence with the removal plus the two corollaries above, and add the one-equation-per-line point. Is this the stray Dropbox line [redacted: private Dropbox share link]? If so, remove it.

### Response

Confirming: yes, that's the line. Removing it and applying the rule.

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && grep -n "Mathematical notation is t…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && grep -n "load-bearing, not decorati…]_

_[Bash: cd /Users/petercornillon/Git_Repos/claude-config && python3 - <<'PYEOF' p='global/CLAUD…]_

_[Bash: cat >> LOG.md <<'MDEOF' - **P14** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

## P16 · 2026-09-17 11:58 CEST · Peter takes `claude-config` from here

### Prompt

> Ask 1: I will work on this in claude-config, so you are done.

### Response

Understood — claude-config is yours. Closing out cleanly on this side.

_[Bash: grep -n "three_way_algebra" STATUS.md | head]_

_[Bash: sed -n '851,872p' STATUS.md]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() old = """**§1, why the three σ move…]_

_[Bash: python3 - <<'PYEOF' import re p='LOG.md'; s=open(p).read() s=s.replace("· 2026-09-17 12…]_

_[Bash: git push 2>&1 | tail -2; echo "=== final state ==="; git status --short; echo "--- last…]_

Done — **claude-config is yours**; I touched nothing further there. Its uncommitted `LOG.md`, the modified `SESSIONS/2026-09-07_0225_CEST_cornillon-laptop.md` and the untracked 09-14 session log are all left as they were.

Closed out the manuscript side in `85362f4`: `STATUS.md`'s algebra section now names the new §1.2, since the guard was right that the derivation went in without a STATUS change and it's worth a cold session finding `σ̂_A²` = Cov(A − M, A − B) from the active thread.

**State at close.** Manuscript repo clean and pushed except `LATEX/main.pdf`, which is the prose lane's and has been left alone all session — that's what the guard is still warning about, and it's expected. Everything from this session is committed across three pushes: `64cd2a5` (the rebuild validation, four DOCS documents, nine MATLAB functions, two issue folders), `0d06432` (the covariance derivation) and `85362f4`.

RESPONSE COMPLETE

### Notes

**Nothing further touched in `claude-config`.** Its uncommitted `LOG.md`, the modified
`SESSIONS/2026-09-07_0225_CEST_cornillon-laptop.md` and the untracked 09-14 session log
belong to Peter or to the other session; my two commits there (`d47087b`, `25a609e`)
staged only `global/CLAUDE.md` and my own `LOG.md` line.

**Closed the manuscript side rather than stopping mid-air.** The handoff guard had
flagged that `STATUS.md` did not move with `0d06432`; that was defensible at the time —
a document addition, not a change in project state — but the new §1.2 is worth a cold
session knowing about, so the algebra section of the active thread now names it.

**State at close.** Manuscript repo clean except `LATEX/main.pdf`, which is the prose
lane's and has been left alone all session. All analysis, all eight documents, nine
MATLAB functions, two issue folders and the full session log are committed and pushed
across `64cd2a5`, `0d06432` and this final commit.

### Prompt

> Ask 1: I will work on this in claude-config, so you are done.

### Response

Understood — claude-config is yours. Closing out cleanly on this side.

_[Bash: grep -n "three_way_algebra" STATUS.md | head]_

_[Bash: sed -n '851,872p' STATUS.md]_

_[Bash: python3 - <<'PYEOF' p='STATUS.md'; s=open(p).read() old = """**§1, why the three σ move…]_

## P17 · 2026-09-17 12:05 CEST · Commit `main.pdf` and close the session

### Prompt

> commit and push. Then /exit

### Response

_[Bash: git status --short; echo "--- main.pdf diff ---"; git diff --stat LATEX/main.pdf; echo …]_

Everything of mine is already committed and pushed; only `LATEX/main.pdf` remains. It's 200 KB smaller than the committed one with no `.tex` changed since 09-02 — checking it's a complete build before I commit someone else's artifact.

_[Bash: cd LATEX && (which pdftotext >/dev/null 2>&1 && echo "pdftotext available") || echo "no…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && git show …]_

Safe — the working-tree PDF has the same text content and *fewer* unresolved refs than the committed one; it's a clean rebuild, just 200 KB smaller. Committing it.

_[Bash: cat >> LOG.md <<'MDEOF' - **P17** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_

### Notes

**Only `LATEX/main.pdf` was outstanding.** Everything of mine had gone in with `64cd2a5`,
`0d06432` and `85362f4`. The PDF is the prose lane's and I had deliberately left it alone
all session, so committing it needed a check rather than a shrug: it is 200 KB smaller
than the committed version with no `.tex` touched since 09-02, which could equally have
been an incomplete build with unresolved cross-references.

**Checked instead of guessing.** Extracted the text from both PDFs: 408,094 characters
against 409,010, 366 occurrences of `AMSR` in each, and **four** `??` in the working-tree
file against **five** in the committed one. Same content, fewer unresolved references — so
the size difference is recompression, and committing it is safe and if anything an
improvement.

**Session closed here.** Sixteen prompts and one background event over six days,
2026-09-12 to 2026-09-17, spanning the D56 rebuild validation, the 1 km and 10 km scale
work, the covariance analysis, four `DOCS` documents, two new issue folders, ten MATLAB
functions and two `global/CLAUDE.md` rule changes. `claude-config` is Peter's from here.

### Prompt

> commit and push. Then /exit

### Response

_[Bash: git status --short; echo "--- main.pdf diff ---"; git diff --stat LATEX/main.pdf; echo …]_

Everything of mine is already committed and pushed; only `LATEX/main.pdf` remains. It's 200 KB smaller than the committed one with no `.tex` changed since 09-02 — checking it's a complete build before I commit someone else's artifact.

_[Bash: cd LATEX && (which pdftotext >/dev/null 2>&1 && echo "pdftotext available") || echo "no…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript && git show …]_

Safe — the working-tree PDF has the same text content and *fewer* unresolved refs than the committed one; it's a clean rebuild, just 200 KB smaller. Committing it.

_[Bash: cat >> LOG.md <<'MDEOF' - **P17** [`0738_cornillon-laptop`](SESSIONS/2026-09-12_0738_CE…]_
