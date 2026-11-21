# Session 2026-10-01 16:58 CEST — `cornillon-laptop`
<!-- session: 48e37de8-f3eb-4d67-9493-be9920efaceb -->

Lane: `DOCS/three_way_algebra.md` notation rewrite (Task #40), plus this log and the task
bookkeeping. `LOG.md` held: the checkout is one commit behind `origin/main` and that commit
touches `LOG.md`.

## P1 · 2026-10-01 16:58 CEST · three_way_algebra.md notation rewrite

### Prompt

> I have been struggling with the variables and equations in three_way_algebra.md. I know what the problem is. You start off with equations 
>
> <pasted_content id="75d2">
> A = T + a
> M = T + m
> B = T + b
> </pasted_content id="75d2">
>
>  where T is the true temperature. The problem is that you don't make a distinction in these equations with regard to what is actually being measured. Specifically, in A = T + a, A is defined as the temperature measured by AMSR-E, T as the true temperature and a as the AMSR-E error. Similarly, B = T + b is the same for the buoy. However, the Ts are not the same. The T in the AMSR-E equaiton is the true temperature for the weighted region that the AMSR-E sensor samples, while the T in the buoy equation is the point buoy measurement, likely very different. Rewrite all equations with the following nomenclature: for each of the measured temperatures use T_{x} with a tilda over the T = T_{x} + \epsilon_{x}, where x is A for AMSR-E, M_A for MODIS convolved to the AMSR-E grid, M_{10} for MODIS on the 10 km equal area grid, M_{1} for  MODIS on the modified original approximately 1 km grid and B for buoy. Use c_{...} for covariance terms and you can use symbols for terms like T_A - T_B. Note that in principle T_A = T_{M_A}. Redo three_way_algebra.md with this nomenclature.

### Response

Locating the file and reading the session-start context.

_[Bash: find . -name 'three_way_algebra*' ; sed -n '/Active thread/,$p' STATUS.md | head -40; l…]_

_[Bash: wc -l DOCS/three_way_algebra.md && cat DOCS/three_way_algebra.md; git log --oneline -3 …]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/DOCS/three_way_…]_

Checking what the "10 km equal-area" MODIS value is in the data, and the task/log files I'll need to append to.

_[Bash: python3 -c " import pyarrow.parquet as pq s=pq.read_schema('/Users/petercornillon/Dropb…]_

_[Bash: grep -n '10 km\|L2eqa\|l2eqa' DOCS/three_way_comparisons_full_record.md | head -20; sed…]_

M_10 is **l2eqa_modis_sst** (the 10 km L2eqa cell average, no convolution). Getting the prompt's arrival time from the session JSONL to open the session log.

_[Bash: cd ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-manu…]_

Opening the session log, then writing the rewritten document.

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/SESSIONS/2026-1…]_

_[Write: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

Fixing three wording slips in the draft (a stray "§0", an awkward sentence, and an inequality that should be an equality), then converting the table shorthand to the doc's code style.

_[Bash: python3 - <<'EOF' src='/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-wa…]_

Checking that every number in the old document survives unchanged in the new one.

_[Bash: python3 - <<'EOF' import re,subprocess old=subprocess.run(['git','show','HEAD:DOCS/thre…]_

All numbers carried over; the only new one is "iQuam v2.10" (from **CLAUDE.md**). Now the task bookkeeping.

_[Bash: sed -n 30,60p PENDING-TASKS.md; grep -n 'Task #39\|#39' PENDING-TASKS.md]_

_[Bash: sed -n 138,160p PENDING-TASKS.md]_

_[Bash: cat >> TASKS.md <<'EOF' ## Task #40 — Rewrite `DOCS/three_way_algebra.md` with scale-ex…]_

Rebuilding the session log from the transcript.

_[Bash: CONFIG=$(dirname "$(dirname "$(readlink ~/.claude/commands)")") && cat >> SESSIONS/2026…]_

#### Findings

I rewrote **DOCS/three_way_algebra.md** throughout in your notation. Nothing is committed.

**Your diagnosis was right for the opening and for §1–§2.** §3 already had separate true SSTs for the point, the 1 km pixel and the ~50 km footprint (`T_p`, `T_1`, `T_50`), but in different symbols from the rest of the document, and the single *T* at the top set the wrong frame for everything that followed.

**The notation, as now defined in the doc's new "The model" section:**
- Every source is `T̃_x = T_x + ε_x`, for x = A, `M_A`, `M_10`, `M_1`, B.
- `M_10` is **l2eqa_modis_sst**. I took that from **DOCS/three_way_comparisons_full_record.md**, not from the parquet schema: pyarrow isn't installed in this shell, so I couldn't read the schema.
- `T_A = T_{M_A}` is taken as exact, and the doc says so.
- A difference between true SSTs at two scales is a mismatch, `δ_{x,y} = T_x − T_y`. Its variance is `s_{x,y}²`.
- Error variances are `σ_x²` and error covariances are `c_{x,y}`. The covariance of the two scale bands is `c_δ`.
- Four assumptions are now listed once, at the top.

**Three results change once the mismatch is written out.** Each is now in the doc:
1. **§2.5:** the covariance-matrix estimator actually returns `c_{A,M_A} − Cov(T_A, δ_{B,A})`. Getting `c_{A,M_A}` out of it needs a fourth assumption: the buoy's point-versus-footprint mismatch is uncorrelated with the footprint SST. This doesn't change the "unusable" verdict.
2. **§2.6:** the measured day/night Δc is strictly `Δc_{A,M_A} + ½ Δs_{B,A}²`. A zero could therefore be a cancellation, if day and night differ in sub-footprint structure. The old notation hid this inside "σ_B is the same in both". It bears on the conclusion in **ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md**, which I did not edit.
3. **§2.4:** the satellite ordering is immune to the covariance only because `T_A = T_{M_A}`. With MODIS at any other scale it is not.

**Two errors in the old text are fixed:**
- §1.4 called 0.2110 a variance; it is sd(`T̃_{M_A} − T̃_{M_1}`).
- §1.4 said `V_AM` was the *only* thing that changed in the 1 km comparison. `V_MB` changed too (0.3453 → 0.3537 in sd), so it now says "almost all".

**Checked:** a script compared every number in the committed version against the rewrite. None was dropped or altered. The only addition is "v2.10", the iQuam version.

**Not done:**
- `M_10` gets its three result lines at the end of §3.3, by relabelling. There's no worked derivation and no ten-year numbers for it.
- **NOTES_estimating_correlation.md** is still in the single-*T* notation, and the doc says so.
- **LOG.md** has no line for this prompt; see ASK #1.
- Nothing is committed.

#### DECISIONS

- **Task #40 opened** in **TASKS.md** and **PENDING-TASKS.md**, set to `doing` until you've reviewed it.
- **Multi-letter subscripts use braces and commas:** `V_{A,M_A}`, `δ_{B,M_1}`. Without the comma, `V_{AM_A}` is ambiguous.
- **Error–mismatch covariances are written `Cov(ε_x, δ_{y,z})`, not `c`.** `c` is kept for error–error covariances plus `c_δ`, because every error–mismatch term is zero by assumption. This means I didn't follow "use c for covariance terms" literally for those terms.
- **The old `σ_T² ≈ 45 °C²` is now `Var(T_A)`.** The number is unchanged.

**ASK #1:** **three_way_SST_error_analysis_manuscript** is one commit behind `origin/main` (c1ed5b2, session `f2024211`), and that commit touches **LOG.md**. May I pull it and then append the **LOG.md** line for this prompt?

**ASK #2:** Session `3abf6c80` in **three_way_SST_error_analysis_manuscript** (started 2026-09-30 23:17 CEST) left one prompt unlogged in **SESSIONS/2026-09-30_2317_CEST_cornillon-laptop.md**. Do you want it backfilled?

**ASK #3:** Should I add a caveat to **NOTES_clean_regime_and_delta_c.md** saying its Δc result also assumes `s_{B,A}²` is the same day and night (Findings, point 2)?

#### Definitions

- **Mismatch (`δ_{x,y}`):** the difference between the true SSTs two sources sample. It belongs to the ocean, not to either instrument.
- **`c_δ`:** the covariance between the point-versus-1 km mismatch and the 1 km-versus-footprint mismatch.

RESPONSE COMPLETE

### Notes

Task #40 opened. All derivations redone in the new notation; every number in the old
document checked present and unchanged in the new one (scripted set comparison). Three
consequences the old single-*T* notation hid, now written into the doc: §2.5's covariance
estimator also needs Cov(`T_A`, `δ_{B,A}`) = 0; §2.6's measured Δc is strictly
`Δc_{A,M_A}` + ½ `Δs_{B,A}²`; §2.4's ordering immunity rests on `T_A` = `T_{M_A}`. Two
slips in the old text corrected: §1.4 called sd(M50 − M1) = 0.2110 a variance, and said
`V_AM` was the *only* change in the 1 km comparison. `LOG.md` not written — checkout is
one commit behind `origin/main` on that file.

## P2 · 2026-10-01 17:19 CEST · show the V-to-σ steps

### Prompt

> You have skipped steps. For example in Section 1.1 you go from the V_{A,M_A} equations to the sigma equations. Please expand the V equations and show how you get to sigma with what assumptions.

### Response

Reading the current §1.1–§1.2 and §2.1–§2.2 text to rework them.

_[Bash: grep -n '^## \|^# \|^### ' DOCS/three_way_algebra.md | sed -n 1,40p; date '+%Y-%m-%d %H…]_

Rewriting §1.1 as a full derivation, moving the variance rule up from §3.1 so it is defined before first use.

_[Bash: cat > /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analy…]_

Expanding the §1.2 buoy line the same way, and making the covariance-expansion rule explicit there.

_[Bash: python3 - <<'EOF' p='DOCS/three_way_algebra.md'; t=open(p).read() def rep(a,b): global …]_

Filling the same V→σ̂ gap in §2.1 and §2.2, and pointing §3.1's duplicate rule back to §1.1.

_[Bash: python3 - <<'EOF' p='DOCS/three_way_algebra.md'; t=open(p).read() def rep(a,b): global …]_

_[Bash: python3 - <<'EOF' import re,subprocess p='DOCS/three_way_algebra.md'; t=open(p).read() …]_

_[Bash: sed -i '' 's/assumption 5 is not used — `c_{A,M_1}`$/assumption 5 is not used — the AMS…]_

_[Bash: sed -i '' '844s/^is kept throughout\./covariances are kept throughout./' DOCS/three_way…]_

#### Findings

You were right: **DOCS/three_way_algebra.md** went straight from the V definitions to the σ̂ formulas. **§1.1 is now a five-step derivation:**

1. **Each difference in terms of the model.** Substituting `T̃_x = T_x + ε_x` cancels `T_A` from all three differences. `δ_{B,A}` stays in both differences that contain the buoy.
2. **Each variance expanded**, with every covariance term written out. The variance rule now sits at the top of §1.1, where it is first needed, instead of in §3.1.
3. **The assumptions applied, one bullet each, naming the terms each one removes.** That leaves three equations in five unknowns.
4. **The system closed, in two moves that are different in kind:**
   - `c_{A,M_A} = 0`. This is a real assumption, now numbered as **assumption 5** in the model section.
   - `σ_B²` and `s_{B,A}²` treated as one unknown. This is not an assumption: they only ever appear as a sum, so no combination of the V can separate them.
5. **Solved, term by term,** with the same bookkeeping columns as §3.2.
6. **The estimator defined.** The three right-hand sides become σ̂ by definition. The doc then states what each one equals under assumptions 1, 2 and 5; for the buoy that is `σ_B² + s_{B,A}²`, even when every assumption holds.

The "runs the other way" identities now show the addition rather than asserting it.

**The same skipped step was in three other places, and I filled those too:**
- **§1.2:** both covariance expansions are written out in full, nine terms for the buoy, with each zeroed term tagged by its assumption.
- **§2.1:** the substitution of the V into σ̂ with `c_{A,M_A}` kept.
- **§2.2:** the extra-error case, from the differences through to the cancellation.

**Checked:** I re-ran the number comparison against the committed version: nothing dropped or changed. Code fences balance. I have not looked at it rendered in MacDown.

**Gaps I left alone**, because they are calculations, not V→σ̂ steps:
- **§2.5:** the three `Cov(T̃_x, T̃_y)` lines are stated, not expanded.
- **§3.4:** the subtraction of §3.2 from §3.3 is stated, not shown.
- **§1.5:** the sensitivity percentages are given without the arithmetic.
- **§2.6:** the Δ line is given without the expansion.

Nothing is committed. **LOG.md** is still held back (ASK #2).

#### DECISIONS

- **`c_{A,M_A} = 0` is now numbered assumption 5.** Its scope is "§1.1 only", because §2 and §3 keep the covariance.

**ASK #1:** Do you want the four gaps listed at the end of Findings (§2.5, §3.4, §1.5, §2.6) expanded the same way?

**ASK #2:** From my previous reply, still open: may I pull c1ed5b2 into **three_way_SST_error_analysis_manuscript** and then write the **LOG.md** lines for this session's two prompts? Also, should the unlogged prompt from session `3abf6c80` (started 2026-09-30 23:17 CEST) be backfilled, and should **NOTES_clean_regime_and_delta_c.md** get the `s_{B,A}²` caveat?

#### Definitions

- **Estimator definition (§1.1 Step 5):** σ̂ is *defined* as a fixed combination of the three measured V. What it equals then depends on which assumptions hold.

RESPONSE COMPLETE

### Notes

Task #40 continues. §1.1 rebuilt as a five-step derivation (differences → expanded
variances → assumptions → solve → estimator definition). `c_{A,M_A}` = 0 is now an
explicitly numbered assumption 5, and the doc separates it from the `σ_B²` + `s_{B,A}²`
lumping, which is forced by the algebra rather than assumed. §1.2's covariance
expansions, §2.1 and §2.2 had the same skipped step and were expanded too. Number check
against `HEAD` rerun: nothing dropped.

## P3 · 2026-10-01 19:11 CEST · is within-patch SST Gaussian

### Prompt

> If I make a million randomly selected point SST measurements from a 50x50 km^2 patch randomly selected in the world ocean is there any reason to think that the distribution of these measurements minus the their mean will be anything other than Gaussian?

### Response

_[Bash: grep -o '"timestamp":"[^"]*"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-…]_

_[Bash: CONFIG=$(dirname "$(dirname "$(readlink ~/.claude/commands)")") && "$CONFIG/session-tra…]_

#### Findings

**Yes, there is every reason to expect it not to be Gaussian.** What follows is reasoning; I have run nothing on data for this answer.

**A million points don't make it Gaussian.** The central limit theorem applies to *averages* of many independent samples, not to the distribution of the samples themselves. A million point measurements from one patch just trace out, very precisely, how temperature is spread over the area of that particular 50 × 50 km field. Whatever shape the field gives, they reproduce it. The million points aren't independent either. Within 50 km the field is correlated over mesoscale and submesoscale distances, so the patch holds only a handful of independent structures.

**How common SST structures shape the distribution:**
- **A smooth linear gradient across the patch gives a *uniform* distribution**, flat-topped and with no tails. This is probably the most common open-ocean case, and it is already far from Gaussian.
- **A front through the patch gives a bimodal distribution**, one peak for each water mass. Examples are the Gulf Stream wall, shelf-slope fronts and upwelling fronts.
- **Diurnal warming at low wind gives a positive skew**: a warm tail from patchy near-surface warm layers.
- **Upwelling filaments and eddy cores give a tail on one side** only.
- **Near sea ice there is a hard floor at about −1.8 °C**, so the distribution is truncated.
- **A Gaussian shape would need a field that looks like a random superposition of many independent small features** at scales well below 50 km. Submesoscale turbulence in a quiet region might come close, but that is one regime out of several, not the default.

**Across many randomly chosen patches, the shape gets heavier-tailed, not more Gaussian.** Pooling deviations from each patch's own mean mixes patches with very different spreads: quiet subtropical gyre against western-boundary-current fronts. A mixture of distributions with different variances has kurtosis above 3 even if every component were Gaussian. In this project's terms, that pooled quantity is the distribution of `δ_{B,A}` across matchups, the buoy-minus-footprint mismatch in **DOCS/three_way_algebra.md**. It is a plausible contributor to the heavy-tailed residuals in the manuscript (kurtosis ≈ 17 for AMSR-E − MODIS). However, that particular residual has `δ_{M_A,A}` = 0 in principle, so the mismatch would show up in the buoy pairs, not in AMSR-E − MODIS.

**Why it matters here:**
- **The three-way inversion itself doesn't need Gaussianity.** It uses variances only, and §1.1's derivation has no distributional assumption anywhere.
- **The iterative 3σ clip does.** Its threshold makes sense for a Gaussian population. If the mismatch distribution is heavy-tailed, the clip removes genuine large-mismatch matchups as "outliers" and so reduces `s_{B,A}²`, and therefore `σ̂_B`, by an amount that depends on the tail shape. That is an inference from the algebra, not something I have measured.

**Not done:** I haven't tested any of this on the 1 km MODIS fields. Doing so would mean measuring within-footprint distributions directly, with the caveat from §3.6 that MODIS pixel noise adds its own spread. I haven't opened a task for it.

#### Definitions

- **`δ_{B,A}`:** the true SST at the buoy's point minus the true SST averaged over the AMSR-E footprint; a property of the ocean, not of either instrument.
- **Kurtosis:** a measure of how heavy a distribution's tails are. It is 3 for a Gaussian.

RESPONSE COMPLETE

## P4 · 2026-10-01 19:18 CEST · is pooled patch-demeaned SST symmetric

### Prompt

> I mistated the quesiton. What I was really wondering was whether the pooled observations of the differences are symmetric; specifically, if I make 10^6 measurements from each of 10^6 patchs (both measurements and patches randomly selected) and for each patch, to remove the mean of that patch from the 10^6 measurements would the resulting distribution be symmetric?

### Response

_[Bash: printf '\n## P4 · 2026-10-01 %s CEST · is pooled patch-demeaned SST symmetric\n' "$(dat…]_

#### Findings

**No principle forces the pooled distribution to be symmetric.** It will be symmetric only if the physical processes that skew SST one way are balanced by those that skew it the other way, and there is no reason they should balance. As before, this is reasoning; I have not measured anything.

**What averages out.** Removing each patch's mean makes every patch's deviations average to zero, so the pooled distribution also averages to zero. Its third moment (skewness) is the sum of each patch's third moment, and those cancel only if positive and negative skew occur equally often. Purely geometric structure does cancel:
- A linear gradient gives a symmetric distribution whatever its direction.
- A front placed at random in the patch is as likely to leave the warm side larger as the cold side, so the opposite skews of different patches average out.

**What does not average out: processes with a built-in sign.**
- **Diurnal warming → warm tail.** It makes shallow, patchy warm layers at low wind and has no cold counterpart. Daytime patches therefore have positive skew, and nothing balances it.
- **Upwelling filaments and cold wakes → cold tail.** Coastal upwelling filaments and the cold wakes behind tropical cyclones are narrow, intense cold features set into warmer surroundings.
- **Submesoscale frontogenesis → probably a cold tail.** My recollection is that the literature finds cold filaments sharpen more than warm ones. I have not checked this. [[CITE: cold-filament asymmetry in submesoscale frontogenesis]]
- **Freezing point → warm tail.** Near ice, SST cannot fall much below about −1.8 °C, so deviations are bounded on the cold side only.
- **Rain → small cold tail.** Rain makes cool, fresh surface lenses.

**My expectation (not measured):**
- **Daytime pooled:** positively skewed, most strongly at low wind.
- **Nighttime pooled:** much closer to symmetric, possibly with a slight cold tail.
- **All hours pooled:** the sign of the skew depends on the mix, so only data can settle it.

**Two practical consequences, both inferences rather than measurements:**
- **The variance algebra is unaffected,** because skewness never enters any `V`.
- **The symmetric 3σ clip is affected.** On a skewed `δ_{B,A}` it removes more from one tail than the other. That lowers `s_{B,A}²`, and so `σ̂_B`. It also shifts the post-clip mean of the satellite-minus-buoy differences away from zero, so the clip can manufacture a bias.

**How it could be measured, and the trap.** The obvious test is to take the 1 km MODIS pixels within each AMSR-E footprint, subtract the footprint mean, and pool. **MODIS cloud contamination is cold-biased**, though, so that test will show a cold tail that comes from the instrument, not the ocean. It would need strict clear-sky screening and a day/night split before its skewness meant anything. I haven't opened a task for this.

#### Definitions

- **Skewness:** the normalised third moment; zero for a symmetric distribution, positive when the warm tail is longer.
- **`δ_{B,A}`:** true SST at the buoy's point minus true SST averaged over the AMSR-E footprint.
- **`s_{B,A}²`:** the variance of `δ_{B,A}` across matchups.

RESPONSE COMPLETE

## P5 · 2026-10-01 19:29 CEST · skewness test on the matchups

### Prompt

> Can you use the matchup database to do the test. We have the 81 1km MODIS values in each matchup with the corresponding AMSR-E and L2eqa MODIS. I realize that we are only sampling a small portion of the AMSR-E cell but we have >2M samples so histogramming the difference between the central value of the 81 minus the AMSR-E value over all >2M should provide a 1st order guess at possible skewness?

### Response

Checking the matchup columns and which tool can read the parquet files here.

_[Bash: ls ISSUE_ANALYSES/ ISSUE_ANALYSES/Python 2>/dev/null | head -40; head -20 ISSUE_ANALYSE…]_

_[Bash: ls ISSUE_ANALYSES/one_km_modis_three_way; head -30 ISSUE_ANALYSES/one_km_modis_three_wa…]_

No Python with pyarrow, so MATLAB (D31). Finding the script that built the ten-year 1 km comparison, to reuse its row set and column handling.

_[Bash: grep -ln 'regridded_sst_9x9\|regridded_sst_center' ISSUE_ANALYSES/Matlab/*.m; grep -n '…]_

_[Bash: wc -l ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m ISSUE_ANALYSES/Matlab/thre…]_

_[Bash: ls -la ~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_src_v2_*.mat 2>&1 | awk '{p…]_

All ten are there. Logging the prompt and opening Task #41, then writing the script.

_[Bash: grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-e…]_

_[Bash: grep -n '^## P' SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md]_

_[Bash: printf '\n## P5 · 2026-10-01 19:29 CEST · skewness test on the matchups\n' >> SESSIONS/…]_

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/…]_

Ran over all ten years. Looking at the figure before interpreting.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Adding a third-cumulant closure check to the script, so those numbers come from a recorded run rather than my hand arithmetic.

_[Edit: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/…]_

Writing the issue README and the task bookkeeping.

_[Bash: cat > ISSUE_ANALYSES/subfootprint_skewness/README.md <<'EOF' # `subfootprint_skewness` …]_

#### Findings

**I ran the test over all ten years: N = 2,944,769 matchups, before the iterative clip.** As well as your difference I computed five others, chosen so that instrument error and scale mismatch can be told apart. Each one is small scale minus large scale, so a warm small-scale feature comes out positive. Below, `M_1` is the central 1 km MODIS pixel, `M_A` is MODIS convolved to the AMSR-E footprint, `M_10` is the 10 km L2eqa cell, A is AMSR-E and B is the buoy.

| difference | contains | p1/p99 skew | 3rd cumulant (°C³) |
|---|---|---:|---:|
| `M_1` − A (your test) | 1–50 km mismatch + `M_1` error − A error | −0.163 | −0.1669 |
| `M_1` − `M_A` | same mismatch, AMSR-E error removed | −0.165 | −0.0152 |
| `M_1` − `M_10` | 1–10 km mismatch + MODIS errors | −0.158 | −0.0067 |
| B − A | point-vs-footprint mismatch + B error − A error | −0.126 | −0.1150 |
| B − `M_A` | same mismatch, MODIS instead of AMSR-E | **+0.085** | +0.0238 |
| `M_A` − A (control) | **no mismatch in principle**, errors only | −0.154 | −0.1304 |

**1. Every difference is skewed, and the skew is stable.** The p1/p99 skew of each difference keeps its sign in all ten years; for your test it ranges from −0.146 to −0.203. The p1/p99 skew compares the 1st- and 99th-percentile tails, so it measures the far tails rather than the core. The figure is **ISSUE_ANALYSES/subfootprint_skewness/subfootprint_skewness.png**: each panel overlays the distribution on its own mirror image, so where the two lines separate, the distribution is asymmetric.

**2. The skew in your test is mostly instrument error, not sub-footprint structure.** The control (`M_A` − A) has no scale mismatch in principle, yet it has the same skew. Its third cumulant is 78 % of yours. The part that carries the 1–50 km mismatch (`M_1` − `M_A`) contributes only −0.015 of your −0.167 °C³.

**3. The 1–50 km mismatch itself does look cold-skewed, but it can't yet be separated from cloud.** In `M_1` − `M_A` and `M_1` − `M_10`, AMSR-E error is gone, so what remains is the mismatch plus MODIS pixel-level error. Both are cold-skewed with a normalised moment skewness of about −0.8 to −0.9, which is as strong as the rest. The skew is stronger at night than by day (−0.188 against −0.134 for `M_1` − `M_A`). That pattern fits residual cloud in single 1 km pixels: MODIS cloud masking is weaker at night, without visible channels. It equally fits cold filaments. These columns can't distinguish the two.

**4. The buoy rows point the same way, with an extra complication.**
- B − `M_A` is the only difference skewed warm. That fits MODIS's cold tail (cloud) outweighing anything in the point-versus-footprint mismatch.
- B − A is cold-skewed, and more so by day (−0.148) than by night (−0.082). My inference: AMSR-E measures roughly the top millimetre and warms by day relative to the buoy's depth. That is a vertical difference, not the horizontal one your thought experiment is about.
- The daytime rows also have the low-wind matchups removed (cascade stage 4), so most diurnal warming is excluded from all of this by construction.

**5. Skewness has no three-way solution.** The algebra goes through for variances but not for skewness. Third cumulants add for independent terms, but the third cumulant of a difference is odd in each source. So the three-source system has rank 2: it gives differences between the sources' skewnesses, never the values themselves. What it does provide is a test of independence:
- B − A = −0.115 against the predicted −0.107.
- `M_1` − A = −0.167 against the predicted −0.146.

The small gaps are co-skewness between the pieces, which means their errors are not fully independent. This is the third-moment counterpart of `c_{A,M_A}`.

**Not done:**
- I didn't use the 81-pixel 9×9 block. The cached rows I used hold only the central pixel, and the 9×9 values are only in the parquets on the SMB share, which is slow and has crashed MATLAB's reader before.
- I didn't run the headline clipped set. The clip would trim exactly the tails being measured.

**Files:** new script **ISSUE_ANALYSES/Matlab/subfootprint_skewness.m**, new issue folder **ISSUE_ANALYSES/subfootprint_skewness/** with its README and the figure, and the result struct in the Dropbox cache folder. Nothing is committed.

#### DECISIONS

- **Task #41 opened** in **TASKS.md** and **PENDING-TASKS.md**, with a new issue folder **subfootprint_skewness**. The existing **skewed_AMSR-E_MODIS_differences** folder is about the instrument residual, not scale mismatch, so I kept them apart.
- **The run used the natural-neighbour AMSR-E field and the pre-clip rows of the ten-year comparison**, not **matchups_filtered.parquet**. It reuses existing caches and keeps the tails.

**ASK #1:** Should I run the test that separates cloud from ocean? It would stratify the skew of `M_1` − `M_A` by how many of the 81 pixels in the 9×9 block are invalid. If the skew disappears when all 81 are clear, it is cloud; if it persists, it is ocean structure. It needs a ten-year re-read of the 9×9 column from the SMB share, which takes minutes per year and is crash-prone. I'd run it in the background with per-year caching.

**ASK #2:** Still open from earlier: may I pull c1ed5b2 into **three_way_SST_error_analysis_manuscript** and write the **LOG.md** lines for this session's five prompts?

#### Definitions

- **p1/p99 skew:** (p99 + p1 − 2·median) / (p99 − p1). It is zero for a symmetric distribution and negative when the cold tail is longer. It is robust to the extreme outliers that dominate moment skewness.
- **Third cumulant:** the mean of (x − mean)³, in °C³. Unlike normalised skewness, it adds across independent terms.
- **Co-skewness:** the part of a sum's third cumulant that comes from dependence between the terms.

RESPONSE COMPLETE

### Notes

Task #41 opened; new issue folder `ISSUE_ANALYSES/subfootprint_skewness/`. Ran on the
cached ten-year rows rather than the parquets: the caches already hold the central 1 km
value, so no SMB read was needed. The 81-pixel 9×9 block is not cached and was not used.
Added an instrument-only control (MA − A) and a third-cumulant closure test, which showed
that skewness has no triple-collocation solution (rank 2).

## P6 · 2026-10-01 19:42 CEST · add B-M_1 and B-M_10

### Prompt

> Add B-M_1 and B-M_10 to the table.

### Response

Logging the prompt, then adding the two differences to the script and rerunning.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: sed -i '' 's/^## P6 · 2026-10-01 Thu Oct 1 17:42:42 CEST 2026 CEST · /## P6 · 2026-10-0…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Updating the issue README's result block and the session notes.

_[Bash: python3 - <<'EOF' p='ISSUE_ANALYSES/subfootprint_skewness/README.md'; t=open(p).read() …]_

#### Findings

I reran **ISSUE_ANALYSES/Matlab/subfootprint_skewness.m** with B − `M_1` and B − `M_10` added, on the same N = 2,944,769 matchups. The six earlier rows reproduced exactly. In the figure, **ISSUE_ANALYSES/subfootprint_skewness/subfootprint_skewness.png**, the two new rows are the bottom-right panels.

| difference | contains | p1/p99 skew | 3rd cumulant (°C³) |
|---|---|---:|---:|
| `M_1` − A (your test) | 1–50 km mismatch + `M_1` error − A error | −0.163 | −0.1669 |
| `M_1` − `M_A` | same mismatch, AMSR-E error removed | −0.165 | −0.0152 |
| `M_1` − `M_10` | 1–10 km mismatch + MODIS errors | −0.158 | −0.0067 |
| B − A | point-vs-footprint mismatch + B error − A error | −0.126 | −0.1150 |
| B − `M_A` | point vs ~50 km + B error − `M_A` error | +0.085 | +0.0238 |
| **B − `M_10`** | **point vs 10 km + B error − `M_10` error** | **+0.159** | **+0.0482** |
| **B − `M_1`** | **point vs 1 km + B error − `M_1` error** | **+0.201** | **+0.0681** |
| `M_A` − A (control) | no mismatch in principle, errors only | −0.154 | −0.1304 |

**The buoy-minus-MODIS warm skew grows steadily as the MODIS scale shrinks.** Going from ~50 km to 10 km to 1 km, the p1/p99 skew of B − MODIS goes +0.085 → +0.159 → +0.201. That ordering holds in every one of the ten years, and day and night both show it. In the B − `M_1` panel the warm tail sits about a decade above its mirror image beyond +1.5 °C.

**What this suggests, as inference:** B − `M_1` has the smallest scale mismatch of any row, since a buoy and a 1 km pixel median 0.61 km apart see nearly the same water. Yet it is the most skewed. If the buoy error is roughly symmetric, which I assumed and did not test, then most of that skew comes from **the 1 km MODIS error having a cold tail**. Averaging to 10 km and then to ~50 km dilutes it. Residual cloud in single pixels is the obvious candidate.

The alternative still isn't ruled out: point-versus-area structure that is itself cold-skewed and grows with area would push B − `M_A` toward less warm skew in the same way. The two explanations predict the same ordering.

**The pieces don't add up independently.** B − `M_1` is exactly (B − `M_A`) − (`M_1` − `M_A`). If those two pieces were independent, its third cumulant would be 0.0238 + 0.0152 = 0.039 °C³; the measured value is 0.068. I did that sum by hand from the printed values; the script doesn't print this closure. The remainder means the buoy-relative and footprint-relative parts of the 1 km MODIS value are strongly dependent in their tails, which is what a shared contaminant like cloud would produce.

**The test that would settle it is unchanged:** stratify by how many of the 81 pixels around the matchup are invalid. If the skew of B − `M_1` falls toward zero for fully clear 9×9 blocks, it was cloud.

The README in **ISSUE_ANALYSES/subfootprint_skewness/** is updated. Nothing is committed.

**ASK #1:** Should I run the 9×9 cloud-stratified test? It needs a ten-year re-read of the 9×9 column from the parquets on the SMB share. I'd run it in the background with per-year caching.

**ASK #2:** May I pull c1ed5b2 into **three_way_SST_error_analysis_manuscript** and write the **LOG.md** lines for this session's six prompts?

RESPONSE COMPLETE

### Notes

Task #41 continues. `B − M1` and `B − M10` added to `subfootprint_skewness.m`; figure
now 2×4. Rerun on the same N = 2,944,769 rows; the six earlier rows reproduced exactly.

## P7 · 2026-10-01 20:04 CEST · remove ten-year mean before stats

### Prompt

> Redo the stats after removing the mean difference over the ten years for each pair. Include the mean difference in the table.

### Response

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: cat >> SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md <<'EOF' ## P7 · 2026-10-01 20:…]_

#### Findings

**Removing each pair's ten-year mean doesn't change any of the asymmetry statistics, so I didn't rerun the script.** Each of them is computed from deviations about the distribution's own mean or median, so subtracting a constant leaves it unchanged:
- moment skewness and kurtosis;
- Bowley and p1/p99 skewness;
- the third cumulant;
- the tail ratio, which counts values more than 1 °C above or below the median;
- the figure, which already plots the difference minus its median.

The only columns that change are the mean, which becomes 0, and the median, which becomes median − mean.

Here is the table with the ten-year mean difference added and the median shown after mean removal. The means and medians come from the run in my previous reply; the subtraction is my arithmetic on those printed values.

| difference | mean (°C) | median − mean | sd | p1/p99 skew | 3rd cumulant (°C³) |
|---|---:|---:|---:|---:|---:|
| `M_1` − A | −0.0265 | +0.0355 | 0.6019 | −0.163 | −0.1669 |
| `M_1` − `M_A` | −0.0048 | +0.0179 | 0.2623 | −0.165 | −0.0152 |
| `M_1` − `M_10` | −0.0124 | +0.0124 | 0.1929 | −0.158 | −0.0067 |
| B − A | −0.0078 | +0.0278 | 0.5006 | −0.126 | −0.1150 |
| B − `M_A` | +0.0139 | −0.0074 | 0.3862 | +0.085 | +0.0238 |
| B − `M_10` | +0.0063 | −0.0178 | 0.3830 | +0.159 | +0.0482 |
| B − `M_1` | +0.0188 | −0.0289 | 0.4071 | +0.201 | +0.0681 |
| `M_A` − A (control) | −0.0217 | +0.0265 | 0.5379 | −0.154 | −0.1304 |

The median − mean column shows the skew directly: the mean is pulled toward the long tail. It is positive (median above mean) for every cold-skewed pair and negative for every warm-skewed one.

**Removing a mean *per stratum* would change the shape statistics.** Per year, per region, or day and night separately are examples. Pooling strata whose means differ adds a mixture component that can create or cancel skew. The day/night offsets are not small: B − A has mean −0.0565 °C by day and +0.0254 °C at night.

**ASK #1:** Did you mean per-year, per-region or per-day/night mean removal rather than a single ten-year mean? If so, which stratification should I use?

**ASK #2:** Still open: should I run the 9×9 cloud-stratified test in the background?

**ASK #3:** Still open: may I pull c1ed5b2 into **three_way_SST_error_analysis_manuscript** and write the **LOG.md** lines for this session's seven prompts?

RESPONSE COMPLETE

### Notes

Not rerun: every shape statistic in the table is invariant to subtracting a constant, so
removing each pair's ten-year mean changes only the mean and median columns. Means
quoted from the P6 run output.

## P8 · 2026-10-01 20:21 CEST · answers: day/night, 9x9 test, backfill, LOG, caveat

### Prompt

> Ask 1: day vs night.
> Ask 2: Yes, tun the 9x9 cloud-stratified test.
> Ask 3: Backfill the prompt of session 3abf6c80 in three_way_SST_error_analysis_manuscript, which was left unlogged in SESSIONS/2026-09-30_2317_CEST_cornillon-laptop.md.
>
> Other: 
> 1) Earlier Ask 1: Pull and append the LOG.md line for the for three_way_SST_error_analysis_manuscript, which is one commit behind origin/main (c1ed5b2, session f2024211).
> 2) Earlier Ask 2: Yes, add a caveat to NOTES_clean_regime_and_delta_c.md saying its Δc result also assumes s_{B,A}² is the same day and night (Findings, point 2).

### Response

Logging the prompt first, then pulling.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: printf '\n## P8 · 2026-10-01 20:21 CEST · answers: day/night, 9x9 test, backfill, LOG, …]_

Rebuilding session `3abf6c80`'s log from its JSONL to see which prompt is missing.

_[Bash: CONFIG=$(dirname "$(dirname "$(readlink ~/.claude/commands)")") && "$CONFIG/session-tra…]_

_[Bash: sed -n 60,121p SESSIONS/2026-09-30_2317_CEST_cornillon-laptop.md; git log --oneline -6]_

Session `3abf6c80`'s rebuild recovered the missing prompt as its P3 (23:21 CEST, "Ask 1: Yes." → STATUS.md refreshed, **cab26c9**). Giving it a subject line and writing the **LOG.md** lines.

_[Bash: sed -i '' 's/^## P3 · 2026-09-30 23:21 CEST · Ask 1: Yes\.$/## P3 · 2026-09-30 23:21 CE…]_

Now the caveat in the Δc notes file — finding the passage it qualifies.

_[Bash: f=ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md && grep -n …]_

_[Edit: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Adding the day/night mean-removal block to the skewness script.

_[Edit: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/…]_

The day/night mean removal barely changes anything (results in Findings). Now the 9×9 test: checking that the SMB share is mounted and how the 9×9 column is read in the existing scripts.

_[Bash: ls <orbit-archive-share>/AQUA/PCC-matchups_natural/ 2>&1 | head -12; grep -n '9x9' I…]_

Mounted. No script reads the 9×9 column yet, so checking its name and storage format in the 2002 file.

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "i=parquetinfo('/Volumes/…]_

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Test run on 2002, the smallest year, before launching the other nine.

_[Bash: time arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANAL…]_

_[Bash: LOGF=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analys…]_

_[Bash: cat /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysi…]_

My launch loop was wrong: zsh doesn't word-split a variable holding a command, so MATLAB never started. Relaunching it as a script.

_[Bash: SP=/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis…]_

While that runs: updating the README and session notes.

_[Bash: python3 - <<'EOF' p='ISSUE_ANALYSES/subfootprint_skewness/README.md'; t=open(p).read() …]_

#### Findings

Your items, in the order you gave them:

**1. Day/night mean removal (your ASK 1).** Removing each pair's day mean from the day rows and its night mean from the night rows, then pooling, makes almost no difference. The largest change in p1/p99 skew is in B − A, from −0.126 to −0.114. Every other pair moves by 0.005 or less, and no sign changes. The day/night offset is therefore not what drives the asymmetry. Numbers are from the rerun of **ISSUE_ANALYSES/Matlab/subfootprint_skewness.m**:

| difference | mean, day | mean, night | ten-year mean | p1/p99, one mean | p1/p99, day/night means | 3rd cumulant (°C³) |
|---|---:|---:|---:|---:|---:|---:|
| `M_1` − A | −0.0559 | −0.0066 | −0.0265 | −0.163 | −0.160 | −0.1651 |
| `M_1` − `M_A` | −0.0066 | −0.0036 | −0.0048 | −0.165 | −0.166 | −0.0152 |
| `M_1` − `M_10` | −0.0114 | −0.0132 | −0.0124 | −0.158 | −0.155 | −0.0066 |
| B − A | −0.0565 | +0.0254 | −0.0078 | −0.126 | −0.114 | −0.1103 |
| B − `M_A` | −0.0072 | +0.0283 | +0.0139 | +0.085 | +0.085 | +0.0239 |
| `M_A` − A (control) | −0.0493 | −0.0029 | −0.0217 | −0.154 | −0.150 | −0.1279 |
| B − `M_1` | −0.0006 | +0.0319 | +0.0188 | +0.201 | +0.199 | +0.0677 |
| B − `M_10` | −0.0120 | +0.0188 | +0.0063 | +0.159 | +0.160 | +0.0481 |

**2. The 9×9 cloud-stratified test is running in the background.** It uses a new script, **ISSUE_ANALYSES/Matlab/subfootprint_skewness_9x9.m**. For each matchup it counts how many of the 81 pixels in the 9×9 block are invalid, then computes the skewness of every difference in bins of that count, with day and night separately.
- 2002 ran in the foreground first, in 21 s. Its 61,249 rows match the cached row set exactly, and pixel 41 of the block equals the central pixel in every row, so the block is oriented as assumed.
- 2003–2011 are now running.

**3. Session `3abf6c80` is backfilled.** I rebuilt its log from the JSONL. The missing prompt was its P3, at 23:21 CEST: "Ask 1: Yes.", which led to the **STATUS.md** refresh committed as **cab26c9**.
- I appended a **LOG.md** row for it.
- That session's existing **LOG.md** row was labelled P1 but described its P2 (its P1 was an API error), so I relabelled it P2.

**4. Pulled and logged.** I pulled **c1ed5b2** as a fast-forward; it didn't overlap with anything changed here. **LOG.md** now has rows for P1–P8 of this session under a new heading, "Scale-explicit three-way algebra and sub-footprint skewness".

**5. The caveat is in.** In **ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md**, it follows the paragraph ending "the invariance assumption is plainly false there". It states that the measured quantity is `Δc_{A,M_A} + ½ Δs_{B,A}²`, which equals Δc only if `s_{B,A}²` is the same by day and by night.

**Not done:** nothing is committed, and the session's own `P1` API-error prompt has no **LOG.md** row, since adding one now would mean inserting a line into the middle of an append-only file.

#### DECISIONS

- **I changed one character in an existing LOG.md row** (P1 → P2 for session `3abf6c80`). It corrects a wrong reference, not history.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

### Notes

Pulled `c1ed5b2` (fast-forward; no overlap with this session's files). Session `3abf6c80`
backfilled by rebuilding its log from the JSONL: its missing prompt was P3, 23:21 CEST,
"Ask 1: Yes." (STATUS.md refresh, `cab26c9`). Its `LOG.md` row was labelled P1 but
described P2 (P1 was an API error); relabelled P2, and a P3 row appended. Caveat added to
`NOTES_clean_regime_and_delta_c.md`. Day/night mean removal added to
`subfootprint_skewness.m`: negligible effect. New `subfootprint_skewness_9x9.m`; 2002
tested in the foreground (rows and centre pixel verified), other years in the background.

## P9 · 2026-10-01 20:31 CEST · separate day and night stats and plots

### Prompt

> You say "Removing each pair's day mean from the day rows and its night mean from the night rows, then pooling, makes almost no difference." When you say "then pooling" does that mean that you pooled the demeaned daytime values with the demeaned nighttime values? If so, I would like to see the stats for them separately and new sets of plots for daytime and for nighttime.

### Response

Yes: the day values (minus the day mean) and the night values (minus the night mean) went into one distribution. Logging the prompt, then producing separate day and night tables and figures.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: printf '\n## P9 · 2026-10-01 20:31 CEST · separate day and night stats and plots\n' >> …]_

_[Bash: python3 - <<'EOF' p='ISSUE_ANALYSES/Matlab/subfootprint_skewness.m'; t=open(p).read() d…]_

Looking at the two new figures.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Checking the background job and updating the session notes.

_[Bash: grep -v Warning /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-e…]_

#### Findings

**Yes.** In my last reply, "pooled" meant the day values (minus the day mean) and the night values (minus the night mean) were combined into one distribution. Day and night are separated below.

Removing a stratum's own mean doesn't change any of its shape statistics. So these day and night tables have the same skewness values as the day and night rows I reported two replies ago (which weren't mean-removed); the third-cumulant column is new. All numbers are from the rerun of **ISSUE_ANALYSES/Matlab/subfootprint_skewness.m**.

**Day** (N = 1,192,737):

| difference | mean | median − mean | sd | p1/p99 skew | moment skew | 3rd cumulant (°C³) |
|---|---:|---:|---:|---:|---:|---:|
| `M_1` − A | −0.0559 | +0.0403 | 0.6258 | −0.168 | −0.693 | −0.1699 |
| `M_1` − `M_A` | −0.0066 | +0.0134 | 0.2321 | −0.134 | −0.524 | −0.0066 |
| `M_1` − `M_10` | −0.0114 | +0.0064 | 0.1689 | −0.122 | −0.527 | −0.0025 |
| B − A | −0.0565 | +0.0365 | 0.5437 | −0.148 | −0.892 | −0.1433 |
| B − `M_A` | −0.0072 | −0.0101 | 0.3906 | +0.122 | +0.445 | +0.0265 |
| `M_A` − A (control) | −0.0493 | +0.0373 | 0.5771 | −0.180 | −0.784 | −0.1506 |
| B − `M_1` | −0.0006 | −0.0273 | 0.3949 | +0.201 | +0.807 | +0.0497 |
| B − `M_10` | −0.0120 | −0.0192 | 0.3787 | +0.180 | +0.763 | +0.0414 |

**Night** (N = 1,752,032):

| difference | mean | median − mean | sd | p1/p99 skew | moment skew | 3rd cumulant (°C³) |
|---|---:|---:|---:|---:|---:|---:|
| `M_1` − A | −0.0066 | +0.0313 | 0.5841 | −0.150 | −0.811 | −0.1617 |
| `M_1` − `M_A` | −0.0036 | +0.0215 | 0.2809 | −0.188 | −0.954 | −0.0212 |
| `M_1` − `M_10` | −0.0132 | +0.0132 | 0.2076 | −0.168 | −1.053 | −0.0094 |
| B − A | +0.0254 | +0.0146 | 0.4662 | −0.082 | −0.867 | −0.0878 |
| B − `M_A` | +0.0283 | −0.0057 | 0.3825 | +0.061 | +0.397 | +0.0222 |
| `M_A` − A (control) | −0.0029 | +0.0180 | 0.5086 | −0.112 | −0.854 | −0.1124 |
| B − `M_1` | +0.0319 | −0.0289 | 0.4147 | +0.198 | +1.121 | +0.0799 |
| B − `M_10` | +0.0188 | −0.0171 | 0.3853 | +0.145 | +0.921 | +0.0527 |

The median − mean column is my subtraction from the printed median and mean.

The new figures are **ISSUE_ANALYSES/subfootprint_skewness/subfootprint_skewness_day.png** and **…_night.png**. Each is centred on that stratum's own mean, so where the peak sits off zero you are seeing the mean-versus-median offset directly.

**What separating day from night shows:**
- **Pairs without a buoy that involve AMSR-E are more skewed by day.** `M_A` − A goes from −0.112 at night to −0.180 by day. The pairs involving the 1 km pixel without AMSR-E (`M_1` − `M_A`, `M_1` − `M_10`) are more skewed at night. If the 1 km cold tail is residual cloud, the night excess fits MODIS's weaker night-time cloud mask; that is inference, not tested.
- **B − A and B − `M_A` are more skewed by day:** −0.148 against −0.082, and +0.122 against +0.061.
- **B − `M_1` is equally skewed day and night (+0.20).** Its normalised moment skew is actually larger at night (+1.12 against +0.81). In the night figure, the warm tail of B − `M_1` stands one to two decades above its mirror image beyond +2 °C. This is the clearest asymmetry in either figure, and it doesn't depend on the time of day.
- The day rows still exclude low-wind daytime matchups (cascade stage 4), so none of this tests daytime diurnal warming.

**The 9×9 cloud-stratified run is still going.** 2003–2008 are cached; every year so far has matched the cached rows exactly and had no missing 9×9 blocks. 2009–2011 and the analysis remain.

Nothing is committed.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

### Notes

Confirmed the P8 day/night result was pooled. Shape statistics per stratum are
unchanged by removing that stratum's mean, so the day and night tables are the P6
`day`/`night` rows, now with the third cumulant added. New figures
`subfootprint_skewness_day.png` and `subfootprint_skewness_night.png`, centred on each
stratum's mean.

## ⚙ Background event · 2026-10-01 20:38 CEST · 9×9 cloud-stratified skewness finished

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: grep -v Warning /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-e…]_

All ten years ran. Looking at the figure.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

The legend has a stray "data1" entry from the zero line. Fixing that and re-running the analysis step (the caches are done, so it's quick), then recording the results.

_[Bash: sed -i '' "s/ yline(ax, 0, ':');/ yline(ax, 0, ':', 'HandleVisibility','off');/" ISSUE_…]_

_[Bash: cat >> ISSUE_ANALYSES/subfootprint_skewness/README.md <<'EOF' ## Skewness against inval…]_

#### Findings

**The cold tail of the 1 km MODIS value is mostly about cloud nearby.** The 9×9 test ran on all ten years, on the same 2,944,769 matchups. For every year the rows matched the cached set exactly, and pixel 41 equalled the central value in every row.

For each matchup, the script counted how many of the 81 pixels in the 9×9 block around it are invalid. The p1/p99 skewness of each difference, from fully clear blocks (0 invalid) to the cloudiest bin (40–81 invalid), is below. The middle bins move steadily between the two ends.

| difference | all | day | night |
|---|---|---|---|
| `M_1` − `M_A` | −0.067 → −0.245 | −0.071 → −0.194 | −0.072 → −0.268 |
| `M_1` − `M_10` | −0.046 → −0.180 | −0.043 → −0.153 | −0.050 → −0.190 |
| B − `M_1` | +0.057 → +0.268 | +0.138 → +0.235 | **+0.004** → +0.280 |
| B − `M_10` | +0.037 → +0.240 | +0.122 → +0.225 | −0.022 → +0.246 |
| B − `M_A` | +0.011 → +0.163 | +0.069 → +0.186 | −0.030 → +0.152 |
| `M_A` − A (control) | −0.168 → −0.177 | −0.184 → −0.206 | −0.128 → −0.142 |
| B − A | −0.140 → −0.110 | −0.155 → −0.150 | −0.111 → −0.044 |

**1. Every difference involving MODIS, but not AMSR-E, follows the cloud count.** The more invalid pixels nearby, the stronger MODIS's cold tail. In the cloudiest bin the sd of B − `M_1` also rises, from 0.338 to 0.461 °C.

**2. At night in fully clear blocks, B − `M_1` is symmetric** (p1/p99 skew +0.004, third cumulant +0.0042 °C³). That is the closest thing in this data to your thought experiment: a point measurement against a 1 km area, with cloud out of the picture. Its distribution shows no preferred sign. **So at night, the asymmetry we were seeing in the MODIS differences is cloud contamination, not ocean structure.**

**3. A small cold skew remains in clear blocks in the MODIS-only differences:** −0.07 for `M_1` − `M_A` and −0.05 for `M_1` − `M_10`. That is the most that cold-skewed sub-footprint ocean structure can contribute. It is still an upper bound, because a fully clear 9×9 block can still sit inside a cloudier 50 km footprint.

**4. Daytime clear blocks still show a warm skew in B − `M_1` (+0.138).** Cloud doesn't explain it. Diurnal warming would push the other way, since the MODIS skin warms more than the buoy's depth. I don't have an explanation; one candidate is daytime cloud-mask errors that this count doesn't capture.

**5. The pairs involving AMSR-E but not the 1 km pixel don't follow the cloud count at all.** Their skew is in fact strongest in clear blocks: `M_A` − A goes −0.168 clear against −0.126 in the 1–4 bin, and B − A at night −0.111 against −0.044 to −0.074. In clear blocks, both the buoy and MODIS have a negative skew against AMSR-E while B − `M_A` is near-symmetric. That pattern points to a warm tail in AMSR-E itself, in clear-sky conditions. I have not investigated why.

**Caveat:** clear and cloudy blocks also come from different ocean regimes, so the cloud bins are confounded with region and season. I didn't control for that.

**Files:**
- **ISSUE_ANALYSES/Matlab/subfootprint_skewness_9x9.m** (new);
- **ISSUE_ANALYSES/subfootprint_skewness/skewness_by_invalid_pixels.png**;
- per-year invalid-pixel counts as `subfootprint_nbad81_YYYY.mat` in the Dropbox cache folder;
- a results section added to the issue README;
- a `⚙` entry in the session log and in **LOG.md**.

Nothing is committed.

**ASK #1:** Should I follow up the AMSR-E warm tail in clear sky (point 5), for example by stratifying `M_A` − A by wind speed and latitude within the clear bin? Or should Task #41 stop here?

RESPONSE COMPLETE

### Notes

All ten years cached and analysed; rows and centre pixel verified for every year. The
zero line's stray legend entry fixed and the analysis step rerun at 20:39 CEST.

## P10 · 2026-10-01 20:47 CEST · what is the third cumulant

### Prompt

> What is the third cumulant?

### Response

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: printf '\n## P10 · 2026-10-01 20:47 CEST · what is the third cumulant\n' >> SESSIONS/20…]_

The third cumulant is the mean of the cubed deviations from the mean:

```
κ3 = ⟨ (x − ⟨x⟩)³ ⟩        units: °C³
```

For the first three orders, the cumulants equal the central moments:
- the first cumulant is the mean;
- the second is the variance, ⟨(x − ⟨x⟩)²⟩;
- the third is the third central moment above.

From the fourth order on they differ from the moments.

The familiar skewness is the third cumulant scaled by the standard deviation cubed, which makes it dimensionless:

```
skewness = κ3 / σ³
```

So both have the same sign: negative when the cold tail is longer, positive when the warm tail is.

I used κ3 alongside skewness because κ3 adds when the terms are independent, the way variances do:

```
κ3(x + y) = κ3(x) + κ3(y)        if x and y are independent
κ3(−x)    = −κ3(x)
```

Skewness doesn't add like this, because each term's σ³ is a different denominator. That additivity is what made the closure checks possible: for example, testing whether κ3(B − A) equals κ3(B − `M_A`) + κ3(`M_A` − A). It also explains why skewness has no three-way solution. The sign flip, κ3(−x) = −κ3(x), means the three pairwise equations are linearly dependent, so they cannot be solved for each source's own κ3.

RESPONSE COMPLETE

## P11 · 2026-10-01 20:50 CEST · day and night figures, clear 9x9 blocks only

### Prompt

> Make new daytime and nighttime figures for all of the pairs histogramming only the matchps with no missing values in the 9x9 regions.

### Response

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

Adding a clear-block plotting mode to the 9×9 script.

_[Bash: printf '\n## P11 · 2026-10-01 20:50 CEST · day and night figures, clear 9x9 blocks only…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: cat >> ISSUE_ANALYSES/subfootprint_skewness/README.md <<'EOF' ## Fully clear 9×9 blocks…]_

#### Findings

The two new figures are in **ISSUE_ANALYSES/subfootprint_skewness/**:
- **subfootprint_skewness_clear9x9_day.png**: N = 424,409;
- **subfootprint_skewness_clear9x9_night.png**: N = 551,930.

They include only matchups whose 9×9 block has no invalid pixel, with each stratum's own mean removed. Each panel title gives the p1/p99 skewness. The table values are from the run that made the figures:

| difference | day mean | day p1/p99 | night mean | night p1/p99 |
|---|---:|---:|---:|---:|
| `M_1` − A | +0.0257 | −0.172 | +0.0846 | −0.126 |
| `M_1` − `M_A` | +0.0137 | −0.071 | +0.0262 | −0.072 |
| `M_1` − `M_10` | −0.0031 | −0.043 | −0.0012 | −0.050 |
| B − A | −0.0727 | −0.155 | −0.0066 | −0.111 |
| B − `M_A` | −0.0846 | +0.069 | −0.0649 | −0.030 |
| `M_A` − A (control) | +0.0119 | −0.184 | +0.0584 | −0.128 |
| B − `M_1` | −0.0984 | +0.138 | −0.0911 | +0.004 |
| B − `M_10` | −0.1014 | +0.122 | −0.0923 | −0.022 |

**Night, clear blocks:** every difference that doesn't involve AMSR-E is close to symmetric. In B − `M_1`, B − `M_10` and B − `M_A` the distribution and its mirror image overlie each other down to 10⁻⁴. The only clear asymmetry left is in the four pairs that contain AMSR-E. Each has a longer tail on the side where AMSR-E reads warm, so AMSR-E has a warm tail in clear sky.

**Day, clear blocks:** B − `M_1` and B − `M_10` keep a warm tail, visible from about +1 °C outward. So clearing the 9×9 block doesn't remove it. The pairs that don't involve the buoy (`M_1` − `M_A`, `M_1` − `M_10`) are nearly symmetric by day too. That points the daytime asymmetry at the buoy-versus-MODIS comparison, not at 1 km structure. That is an inference; I don't know the cause.

**The mean changes as well as the shape.** In clear blocks, B − `M_1` averages −0.09 to −0.10 °C by day and night, against +0.019 °C over all rows. So restricting to clear blocks moves the mean buoy-minus-MODIS difference by about 0.11 °C. That fits cloud contamination pulling the all-rows MODIS mean cold. However, clear blocks also sample different regions and seasons, so I can't attribute the whole shift to cloud.

The script change is a new `'clearplots'` mode in **ISSUE_ANALYSES/Matlab/subfootprint_skewness_9x9.m**. Its skewness values reproduce the 0-invalid column of the earlier 9×9 run exactly. Nothing is committed.

**ASK #1:** Do you want to follow up AMSR-E's clear-sky warm tail (by wind and latitude within the clear blocks), or the daytime warm tail of B − `M_1` in clear blocks? Either would be part of Task #41.

RESPONSE COMPLETE

### Notes

New `'clearplots'` mode in `subfootprint_skewness_9x9.m`; two figures. Clear-block
skewness values reproduce the 0-invalid column of the 9×9 run exactly.

## P12 · 2026-10-01 21:00 CEST · bootstrap error bars on skewness by invalid pixels

### Prompt

> Add error bars to the skewness_by_invalid_pixels plot using the bootstrap approach--that makes sense right?

### Response

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: printf '\n## P12 · 2026-10-01 21:00 CEST · bootstrap error bars on skewness by invalid …]_

The one-year test runs in 9 s. The full run is about 50 times the data, so it goes in the background.

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/…]_

_[Bash: printf -- '- **P12** [`1658_cornillon-laptop`](SESSIONS/2026-10-01_1658_CEST_cornillon-…]_

#### Findings

**The bootstrap gives you an error bar, but it will be too small.** A row-wise bootstrap resamples matchups as if each were independent. They aren't: the same buoy recurs, neighbouring matchups share an orbit and its weather, and SST and retrieval errors are correlated over large distances. So the bars will be a **lower limit** on the real uncertainty. This is the same objection the project already has to the §6.5 bootstrap intervals (Task #2).

The proper fix is to resample whole groups (all matchups from one buoy, or from one orbit) rather than single rows. The cached rows carry neither a buoy ID nor an orbit, so I can't do that without another read of the parquet files.

**What I've done instead:**
- **The plot gets the bootstrap bars**, ±1.96 standard errors from 200 resamples, and the figure title says they are a floor.
- **I also compute a second standard error from the year-to-year spread.** The p1/p99 skewness is computed separately for each of the ten years, and the standard error is the sd of those ten values divided by √10. Years are much closer to independent than rows are. If this number comes out several times the bootstrap's, that is a measure of how much the bootstrap understates the uncertainty.

The script, **ISSUE_ANALYSES/Matlab/subfootprint_skewness_9x9.m**, ran cleanly on 2002 alone (9 s). The ten-year run is in the background, and I'll report both standard errors and the new figure when it finishes.

JOB RUNNING IN BACKGROUND — WILL REPORT WHEN IT FINISHES

## ⚙ Background event · 2026-10-01 21:04 CEST · bootstrap error bars finished

### Trigger

_No prompt: the harness woke the session when a background job exited._

### Response

_[Bash: grep -A10 'standard error\|Elapsed' /private/tmp/claude-502/-Users-petercornillon-Git-R…]_

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: cat >> SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md <<'EOF' ## ⚙ Background event …]_

Checking the ratio range from the result struct rather than by eye.

_[Bash: arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "R=load(fullfile(getenv('…]_

Correcting the ratio range I wrote into three files: the measured range is 0.82–5.41, not 1.5–6.

_[Bash: sed -i '' 's/Year-to-year SE is 1.5–6× the i.i.d. bootstrap SE, typically 2–4×\./Year-t…]_

_[Bash: grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-e…]_

_[Bash: printf '\n## P13 · 2026-10-01 21:04 CEST · split the 1 km work into a second manuscript…]_

#### Findings

**Error bars.** The figure **ISSUE_ANALYSES/subfootprint_skewness/skewness_by_invalid_pixels.png** now has ±1.96 standard-error bars from a row-wise bootstrap with 200 resamples. As expected, they understate the uncertainty. Across the 144 combinations of bin, difference and day/night, the year-to-year standard error is a median 2.4 times the bootstrap one (interquartile 1.8–3.2, range 0.8–5.4).

**The conclusions survive even at the larger, year-based error.**
- B − `M_1` rises from +0.057 in fully clear blocks to +0.268 in the cloudiest bin. The year-based standard errors are about 0.01, so the trend is roughly twenty times its error.
- The nighttime clear-block value for B − `M_1`, +0.004, is consistent with zero (year-based SE 0.010).
- The daytime clear-block warm skew, +0.138 ± 0.015, is real.

**On your question: yes, and I'd split it now, before the 1 km material starts creeping into this manuscript.** The reasons:
- **It doesn't fit this paper's frame.** D60 keeps this paper a three-way comparison of AMSR-E, L2eqa MODIS and buoys, with AMSR-E as the emphasis. Today's results are about MODIS at 1 km: pixel-level cloud contamination, how σ and skewness change with scale, and the mismatch terms (`s_{B,M_1}²`, `s_{M_1,A}²`) of §3 of **DOCS/three_way_algebra.md**. Adding them would put a second subject inside the first.
- **It's already half-decided.** The **PENDING-TASKS.md** row for Task #34 already proposes "split — scale comparison here, stratified 1 km error to paper 2".
- **The cloud result is strong enough to lead a paper.** Without cloud nearby, the 1 km MODIS-minus-buoy distribution is symmetric at night. With cloud nearby, the cold tail grows steadily, and it shifts the mean by about 0.1 °C. That deserves to be the headline of its own paper, not a subsection here.

**Where I'd draw the line, which is the one thing to get right:**
- **This paper keeps** the 3×3 L2eqa cloud-edge index, the paper's central L2 contribution. It operates at 10 km, and nothing found today undermines it.
- **This paper should also keep** a short statement of AMSR-E's clear-sky warm tail if it holds up, because that is about AMSR-E.
- **Paper 2 gets** the 1 km three-way (Task #34) and the scale optimum (Task #35). It also gets the 9×9 invalid-pixel stratification, the skewness work (Task #41), and the mismatch decomposition from §3 of the algebra document.

**The danger is overlap.** Paper 2's cloud result is a finer-scale version of this paper's cloud-edge index, so the two must not appear to claim the same thing. This paper says cloud edges raise `σ_MODIS` at 10 km. Paper 2 says why, pixel by pixel, and what that does to the shape of the distribution.

**"Enough to scope it" is not yet "enough to write it."** Four gaps:
- All of today's 1 km numbers rest on the natural-neighbour AMSR-E field. The manuscript still uses the nearest-neighbour field (Task #38).
- Region and season are not separated from the cloud count.
- The error bars are not yet from a proper grouped resampling (by buoy or orbit).
- The daytime clear-sky warm tail in B − `M_1` is unexplained.

None of these blocks the decision. All of them would have to be closed before submission.

Nothing is committed.

#### DECISIONS

- **The bootstrap error bars stay on the figure,** labelled as a floor. The year-to-year standard errors are in the printed output and in the result struct, not on the plot.

**ASK #1:** Do you want the split recorded? If yes, I'll draft it as D61 ("move the 1 km MODIS analysis to a second manuscript") with the boundary above. I'll also mark Tasks #34, #35 and #41 as paper 2 in **PENDING-TASKS.md** and open a task to scope paper 2. If the boundary is wrong, say where.

**ASK #2:** Where should paper 2 live: a new repository, or a folder in **three_way_SST_error_analysis_manuscript** until it's further along? **MODIS_L2_Manuscript** already exists and might be the natural home; I haven't checked what it holds.

#### Definitions

- **Year-to-year standard error:** the sd of the ten per-year values of a statistic, divided by √10. It is a rough estimate that treats years as independent, which matchups within a year are not.

RESPONSE COMPLETE

### Notes

Peter sent a message mid-turn at 21:04 CEST, which the transcript rebuild does not
capture as its own prompt:

> My sense is that we are getting to the point where there is enought information in the 1 km data to separate it out into a separate manuscript. What our recent work says about cloud contamination is quite important and, it, along with the other stuff is too much for this paper?

Answered in this turn: agreed in direction, boundary proposed.

Ten-year run, 183 s. Year-to-year SE is 0.82–5.41× the i.i.d. bootstrap SE (144 cells), median 2.44×, interquartile 1.82–3.15×.

## P13 · 2026-10-01 21:21 CEST · record the split; read MODIS_L2_Manuscript

### Prompt

> Ask 1 annd 2: Yes, let's record the split. With regard to where to put the results, that trickier. The focus of MODIS_L2_Manuscriptis on the modifications made to the R2019 MODIS 1km dataset. It could use an evaluation section in which the error stats of the new fields are presented. However, these only say that we didn't screw anything up in the modification made to the R2019 dataset; the analysis could apply as well to the original R2019 dataset so the 1 km error work could stand on its own and the MODIS_L2 manuscript is getting long. Read the manuscript in its current state and see what you think.

### Response

Logging the prompt, then finding **MODIS_L2_Manuscript** and its current state.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: cd ~/Git_Repos/MODIS_L2_Manuscript && sed -n 12,80p CLAUDE.md; ls LATEX LATEX/* | head …]_

_[Bash: cd ~/Git_Repos/MODIS_L2_Manuscript && ls -la LATEX/Main*.tex LATEX/Main*.pdf LATEX/Over…]_

The current draft is **LATEX/Main_claude.tex** (18,215 words, 2026-08-10); **Main.tex** is the older one. Reading its structure, abstract and any evaluation or error material.

_[Bash: cd ~/Git_Repos/MODIS_L2_Manuscript && grep -n '\\section\|\\subsection\|\\subsubsection…]_

_[Read: /Users/petercornillon/Git_Repos/MODIS_L2_Manuscript/LATEX/Main_claude.tex]_

Reading the archive, characterisation, discussion and limitations sections.

_[Read: /Users/petercornillon/Git_Repos/MODIS_L2_Manuscript/LATEX/Main_claude.tex]_

Checking the draft's length and how much of it is the flag-correction method.

_[Bash: cd ~/Git_Repos/MODIS_L2_Manuscript && (pdfinfo LATEX/Main_claude.pdf 2>/dev/null || mdl…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -rln "regridded_sst" --include=*.m Main_Programs | head…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -rln 'regridded_sst' Main_Programs | head; grep -rn "SS…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && sed -n 570,640p Main_Programs/build_and_fix_orbits.m]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && grep -rn "fix_mask *= *" Main_Programs | grep -v '^.*%.*fix_…]_

_[Bash: cd ~/Git_Repos/MODIS_L2 && sed -n 300,320p Main_Programs/build_and_fix_orbits.m]_

Reading done. Production defaults to `fix_mask = 1`, so the matchup MODIS fields almost certainly carry the corrected mask. Now recording the split as D61 and updating the task files.

_[Bash: tail -30 DECISIONS.md | head -30; grep -n '^## Task #4[0-9]' TASKS.md; grep -n '<td>#34…]_

Switching the figure's error bars to the year-to-year standard error and dropping the bootstrap from the run.

_[Bash: python3 - <<'EOF' p='ISSUE_ANALYSES/Matlab/subfootprint_skewness_9x9.m'; t=open(p).read…]_

Year-based values reproduce the previous run exactly. Checking the figure.

_[Read: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

Figure is right. Now D61, the task updates and the logs.

_[Bash: grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-e…]_

_[Bash: cat >> DECISIONS.md <<'EOF' ### D61. Move the 1 km MODIS error analysis to a second man…]_

_[Bash: cat >> SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md <<'EOF' ## P14 · 2026-10-01 21…]_

_[Bash: grep -n '^## ' SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md | tail -6]_

The transcript rebuild treats a message sent mid-turn as part of the turn it arrived in, so my extra P13 and P15 headings were folded in. Checking what survived and fixing the numbering to match.

_[Bash: F=SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md && grep -n 'separate manuscript\|Re…]_

_[Bash: python3 - <<'EOF' p='SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md'; t=open(p).read…]_

_[Bash: F=SESSIONS/2026-10-01_1658_CEST_cornillon-laptop.md && grep -n 'Ten-year run\|mid-turn\…]_

#### Findings

**The figure is redone.** **ISSUE_ANALYSES/subfootprint_skewness/skewness_by_invalid_pixels.png** now shows ±1.96 standard errors computed from the spread of the ten per-year values, with no bootstrap. The bootstrap is switched off in the script by default. The year-based values reproduced the earlier run exactly. Nothing changes in the conclusions:
- B − `M_1` goes from +0.057 ± 0.020 in fully clear blocks to +0.268 ± 0.011 in the cloudiest bin.
- Its nighttime clear-block value, +0.004 ± 0.020, is consistent with zero.

**The split is recorded as D61**, with Task #42 opened to scope paper 2. In **PENDING-TASKS.md**, Tasks #34, #35 and #41 are marked "paper 2" as your call.

**What I found in MODIS_L2_Manuscript.** I read **LATEX/Main_claude.tex**, the current draft (2026-08-10, 33 pages, about 18,000 words), and changed nothing in that repo.
- It is a dataset-descriptor paper. Its stated purpose is to document how R2019M was built and why.
- Methods take about 8,600 words, the flag correction alone about 3,500.
- Its evaluation section, "Technical characterisation", is entirely placeholders. Not one number has been measured.
- The draft carries 29 placeholder tags for missing numbers, figures, citations and rationale.
- Its own Limitations section already lists "a comparison of the MODIS and AMSR-E fields on the common equal-area grid" as future work.

**I agree the 1 km error work should stand on its own,** for the reasons you gave. A buoy-referenced triple-collocation study with day/night, cloud-bin and scale structure would be a second paper inside a methods paper that is already long and unfinished.

**But one finding changes your premise slightly.** I checked the build code in the **MODIS_L2** repo, in **Main_Programs/build_and_fix_orbits.m**:
- **regridded_sst** and both L2eqa MODIS fields are made from `SST_In_Masked`, which is masked with the corrected mask whenever `fix_mask` = 1.
- `fix_mask` defaults to 1. I did not check the production job settings, so this is the code default, not confirmed for the archive run.
- If the default held, **every MODIS value in our matchups carries R2019M's corrected mask, not R2019's `qual_sst`.** So today's cloud-contamination results describe the modified archive. They would apply to R2019 only after a rerun with the original mask.

**That gives the two papers a clean division, with one shared measurement:**
- **MODIS_L2_Manuscript gets the comparison of the two masks**: the same matchup analysis on the same rows, once with R2019's `qual_sst` mask and once with the corrected mask. Its central missing number is the false-recovery rate: how much cloud contamination the corrected mask lets back in. Buoy-referenced skewness and sd by invalid-pixel bin, under each mask, is an independent measurement of exactly that. It would be short — a table and a figure — and it is the evaluation of a modification, which is what that paper is for.
- **Paper 2 gets the science:** 1 km error, cloud contamination as an error mechanism, scale, and mismatch.
- **The rerun with `qual_sst` serves both.** It needs the original-swath 9×9 values and a per-pixel `qual_sst` from the matchup files. The parquets have **SST_In_9x9** and **SST_In_center**, but I haven't checked whether they hold `qual_sst` or whether **SST_In** there is already masked.

**On paper 2's home:** I'd give it a new repository when drafting starts, not before. Until then the analyses stay in this repo's **ISSUE_ANALYSES/**, where the scripts and caches already are. A repository with no text yet would just be one more place to keep in sync.

Nothing is committed in either repo. **MODIS_L2_Manuscript** has another session's uncommitted **LOG.md** and **STATUS.md**, which I left alone.

#### DECISIONS

- **D61, as recorded in DECISIONS.md:** the 1 km MODIS analyses (Tasks #34, #35, #41 and §3 of **DOCS/three_way_algebra.md**) move to a second paper. This paper keeps the 3×3 L2eqa cloud-edge index and anything found about AMSR-E itself. It rules out a 1 km section in this paper and a full error analysis inside **MODIS_L2_Manuscript**. The mask issue and paper 2's home are listed as open tensions in D61.
- **Session-log numbering.** Your two mid-turn messages (21:04 and 21:24 CEST) are quoted in the Notes of the turns they arrived in, and marked `↳ mid-turn` in **LOG.md**. The transcript rebuild doesn't treat a mid-turn message as its own prompt, so they have no P numbers of their own.

**ASK #1:** Do you agree with the division — the corrected-versus-`qual_sst` comparison in **MODIS_L2_Manuscript**, the science in paper 2? If yes, I'll check whether the matchup parquets carry what the `qual_sst` rerun needs and open it as a task.

**ASK #2:** Keep paper 2 in this repo's **ISSUE_ANALYSES/** until drafting starts, then give it a new repository? Or create the repository now?

RESPONSE COMPLETE

### Notes

D61 recorded; Task #42 opened; Peter's call written into `PENDING-TASKS.md` for #34,
#35, #41. Read `MODIS_L2_Manuscript/LATEX/Main_claude.tex` (read-only; that repo has
another session's uncommitted `LOG.md`/`STATUS.md`). Verified in `MODIS_L2`'s
`build_and_fix_orbits.m` that `regridded_sst` and the L2eqa fields are built from
`SST_In_Masked`, the corrected mask when `fix_mask` is 1, its default.

Peter sent a second message mid-turn at 21:24 CEST:

> Redo the skewness_by_invalid_pixels figure with error bars based on the 10 year spread. Do not include the bootstrap values.

Done in this turn: bootstrap off by default (`nBoot` = 0), bars ±1.96 × year-to-year SE;
year-to-year values reproduced the previous run exactly.

## P14 · 2026-10-01 21:38 CEST · paper 2 home and MODIS_L2 evaluation subset

### Prompt

> Ask 1 and 2: I'm leaning your way but I still think that there will need to be some form of validation (well, really evaluation) of the modified R2019. If done with the matchup dataset, then I agree we will need to add the R2019 SSTs and quality flags on a similar 9x9 region but we will have to be careful because the R2019 regions are not continuous squares in geophysical space because of the bow-tie. Not saying that we can't pull 9x9 squares only that we will have to think it through. Bottom line: for now, let's think in terms of a new 1 km paper with its own repo and a small subset of the analyses included in the MODIS_L2 manuscript. I also agree that we keep the 1km stuff here for now and when this paper is ready to go, we make the new 3-way 1km project.

### Response

_[Bash: grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-e…]_

_[Bash: cat >> DECISIONS.md <<'EOF' ### D62. Paper 2 gets its own repository when this paper is…]_

#### Findings

I recorded your answer as D62 and added the outcome to Task #42 and its row in **PENDING-TASKS.md**.

D62 says:
- **The 1 km work becomes a new three-way 1 km project with its own repository,** created when this manuscript is ready to submit.
- **Until then its analyses stay** in **ISSUE_ANALYSES/** of **three_way_SST_error_analysis_manuscript**.
- **MODIS_L2_Manuscript gets a small evaluation subset,** comparing R2019M with R2019.
- **Your bow-tie point is recorded as D62's open question:** a 9×9 block in the original R2019 swath array is not a contiguous square of ocean the way a 9×9 block of **regridded_sst** is. So "the same neighbourhood under both masks" has to be defined before the matchups are extended.

**Two choices for that neighbourhood:**
- **Apply the R2019 `qual_sst` mask to the regridded geometry.** The regridded 9×9 block would keep its geometry, and only the mask would change. That compares the masks without comparing the geometries.
- **Select R2019 pixels by distance from the buoy rather than by array index.** For example, all original-swath pixels within about 4.5 km. That gives a real neighbourhood on the ground, but its pixel count varies with scan angle.

The first is cleaner for the evaluation subset, if the build can carry `qual_sst` through the regridding. Matchup generation lives in the **MODIS_L2** repo (Task #14 there), so either change would be made there. I've touched nothing in **MODIS_L2** or **MODIS_L2_Manuscript**.

**Not decided yet:** which analyses form the **MODIS_L2_Manuscript** subset. Task #42 lists that as open.

Nothing is committed this session. The uncommitted work covers the algebra rewrite, Tasks #40–#42, D61–D62, the two skewness scripts, their figures and README, the NOTES caveat, the backfilled session `3abf6c80` log, **LOG.md**, and this session's log.

RESPONSE COMPLETE

### Notes

D62 recorded: paper 2 gets its own repository when this paper is ready; analyses stay
here until then; `MODIS_L2_Manuscript` gets a small R2019-vs-R2019M evaluation subset.
Peter's bow-tie caveat on R2019 9×9 neighbourhoods is D62's live tension. No change made
in `MODIS_L2` or `MODIS_L2_Manuscript`.

## P15 · 2026-10-01 21:52 CEST · Cov(B,A), Cov(B,MA), clear 9x9, day/night

### Prompt

> The whole reason I started the symmetry analysis was to see if we could put a bound on the correlation, if any, between the various spatial scale terms. B-A and B-MA suggest that the covariance is likely not zero for these. Calculate the cov(B,A) and cov(B,MA). I understand that these are estimates for the contribution of spatial scale to the covariance but the numbers should serve as an upper bound. Divide the estimates into day and night and obtain only for the very clear in the 9x9 square category.

### Response

Logging the prompt, then checking what these two covariances actually measure before computing them.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Write: /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/ISSUE_ANALYSES/…]_

_[Bash: printf '\n## P15 · 2026-10-01 21:52 CEST · Cov(B,A), Cov(B,MA), clear 9x9, day/night\n'…]_

_[Bash: cat >> ISSUE_ANALYSES/subfootprint_skewness/README.md <<'EOF' ## Covariances bounding t…]_

#### Findings

**Cov(B,A) and Cov(B,`M_A`) can't serve as an upper bound on a scale term.** In the model:

```
Cov(T̃_B, T̃_A)     = Var(T_A) + Cov(T_A, δ_{B,A})
Cov(T̃_B, T̃_{M_A}) = Var(T_A) + Cov(T_A, δ_{B,A})
```

`Var(T_A)` is the true-SST variance across all matchups: tropics against high latitudes, summer against winter. It swamps everything else. I computed both as asked, on clear 9×9 blocks only (±1.96 × year-to-year SE, °C²):

| | day (N = 424,409) | night (N = 551,930) |
|---|---:|---:|
| Cov(B, A) | 53.41 ± 3.35 | 47.53 ± 2.71 |
| Cov(B, `M_A`) | 53.06 ± 3.32 | 47.21 ± 2.72 |
| Cov(A, `M_A`) | 53.18 ± 3.35 | 47.39 ± 2.70 |
| (a) Cov(B,A) − Cov(A,`M_A`) | +0.233 ± 0.044 | +0.139 ± 0.060 |
| (b) Cov(B,`M_A`) − Cov(A,`M_A`) | −0.113 ± 0.137 | −0.184 ± 0.072 |
| (c) Cov(B,A) − Cov(B,`M_A`), zero in the model | **+0.346 ± 0.131** | **+0.324 ± 0.057** |
| (d) Cov(B − `M_1`, `M_1` − `M_A`) | −0.0106 ± 0.0009 | −0.0198 ± 0.0010 |
| (e) Cov(B − `M_10`, `M_10` − `M_A`) | −0.0006 ± 0.0004 | −0.0058 ± 0.0006 |

**Subtracting Cov(A,`M_A`) cancels `Var(T_A)`, but this route still fails.**
- Rows (a) and (b) should both equal Cov(`T_A`, `δ_{B,A}`) − `c_{A,M_A}`. That covariance is the one assumption 4 of the algebra document sets to zero.
- Instead they disagree in sign, because row (c) is far from zero.
- Row (c) is about 0.6 % of `Var(T_A)`. AMSR-E and MODIS respond slightly differently across the 50 °C² SST range, and a 0.6 % mismatch in their response is enough to swamp a covariance of a few tenths of a °C². This is the same failure as §2.5 of **DOCS/three_way_algebra.md**: no covariance involving a raw SST, rather than a difference, can resolve the scale terms. Clearing the 9×9 block doesn't help, because the problem is the global SST range, not cloud.

**What does work: differences only, so `Var(T_A)` never enters.** Row (d) expands to:

```
Cov(T̃_B − T̃_{M_1}, T̃_{M_1} − T̃_{M_A}) = c_δ − (σ_{M_1}² − c_{M_1,M_A})
```

The bracket is MODIS 1 km pixel noise not shared with the convolved field, and it can't be negative while `σ_{M_1}` ≥ `σ_{M_A}`. So row (d) is a **lower bound on `c_δ`**, the covariance between the point-versus-1 km and 1 km-versus-footprint mismatches:

```
c_δ ≥ −0.011 °C²  (day)        c_δ ≥ −0.020 °C²  (night)
```

Both are small next to the variances involved. For scale, the whole 1 km configuration's `σ̂_B²` is 0.031 °C².

**An upper bound exists only through §3.4.** The ten-year transfer measured there:

```
s_{M_1,A}² + c_δ + (c_{A,M_A} − c_{A,M_1}) = 0.018 °C²
```

If `c_{A,M_1}` = `c_{A,M_A}`, which §3.5's atmospheric argument supports, then `c_δ` ≤ 0.018 °C², since `s_{M_1,A}²` ≥ 0. That figure is for all rows, not clear blocks or day/night. On that assumption, `c_δ` lies between about −0.02 and +0.02 °C².

**On the skewness motivation:** the different skews of B − A and B − `M_A` don't show a nonzero scale covariance. The clear-block analysis put that difference on AMSR-E's warm tail, which is an error term, not a mismatch term.

The new script is **ISSUE_ANALYSES/Matlab/subfootprint_covariances.m**; results are in the issue README and the Dropbox cache folder. Nothing is committed.

**ASK #1:** Shall I compute the §3.4 transfer on clear 9×9 blocks, day and night? That would turn `c_δ` ≤ 0.018 °C² into an upper bound matched to the same rows as the lower bound above. It takes a minute from the existing caches.

#### Definitions

- **`c_δ`:** Cov(`δ_{B,M_1}`, `δ_{M_1,A}`), the covariance between the point-versus-1 km mismatch and the 1 km-versus-footprint mismatch.
- **Assumption 4:** in **DOCS/three_way_algebra.md**, that the mismatch `δ_{B,A}` is uncorrelated with the footprint SST `T_A`.

RESPONSE COMPLETE

### Notes

Premise questioned: raw Cov(B,A), Cov(B,MA) ≈ Var(T_A) + Cov(T_A, δ_BA), dominated by the
~50 °C² SST variance, so not a bound on any scale term. Computed them as asked plus the
combinations that cancel Var(T_A), and a difference-only lower bound on `c_δ`. New
script `subfootprint_covariances.m`.

## P16 · 2026-10-01 21:58 CEST · upper bound on c_delta, clear 9x9, day/night

### Prompt

> Ask 1: Yes

### Response

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

Adding the §3.4 transfer to the covariance script, with the 10 km analogue alongside.

_[Bash: printf '\n## P16 · 2026-10-01 21:58 CEST · upper bound on c_delta, clear 9x9, day/night…]_

_[Bash: cat >> ISSUE_ANALYSES/subfootprint_skewness/README.md <<'EOF' Upper bound (P16): the §3…]_

#### Findings

I computed the §3.4 transfer on the same clear 9×9 rows, split by day and night. The transfer is the change in AMSR-E's recovered variance when the convolved MODIS value is replaced by the 1 km pixel (°C², ±1.96 × year-to-year SE):

| | day (N = 424,409) | night (N = 551,930) |
|---|---:|---:|
| (f) `σ̂_A²`(`M_1`) − `σ̂_A²`(`M_A`) | +0.0360 ± 0.0029 | +0.0382 ± 0.0028 |
| (g) `σ̂_B²`(`M_A`) − `σ̂_B²`(`M_1`), the check | +0.0360 ± 0.0029 | +0.0382 ± 0.0028 |
| (h) the same transfer with `M_10` | +0.0279 ± 0.0019 | +0.0296 ± 0.0019 |
| `σ̂_B²` with `M_A` | 0.0636 | 0.0598 |
| `σ̂_B²` with `M_1` | 0.0275 | 0.0217 |

Row (g) equals row (f) by construction, because the AMSR-E-minus-buoy variance is the same in both configurations. It confirms the arithmetic, not the model.

**The bounds on `c_δ`.** In the model, (f) is `s_{M_1,A}²` + `c_δ` + (`c_{A,M_A}` − `c_{A,M_1}`). If the AMSR-E/MODIS error covariance is the same at 1 km and at the footprint (`c_{A,M_1}` = `c_{A,M_A}`, the §3.5 argument), then `c_δ` ≤ (f). The lower bound comes from the previous run.

```
day:    −0.011  ≤  c_δ  ≤  +0.036  °C²
night:  −0.020  ≤  c_δ  ≤  +0.038  °C²
```

**What that means in practice:** `c_δ` is at most about 0.04 °C², roughly 0.19 °C as a standard deviation. Neither bound excludes zero. The interval is narrow in absolute terms but not relative to the terms it sits beside. `σ̂_B²` in the 1 km configuration is only 0.022–0.028 °C², and `c_δ` enters it directly (§3.3). So the bound can't yet say whether the scale-band covariance is a negligible or a major part of the buoy's recovered variance.

**Not comparable with the 0.018 in §3.4.** That value used the clipped ten-year row set, all rows. These are unclipped clear-block rows, and the variance-based transfer is sensitive to the tails the clip removes. The two shouldn't be compared directly. I haven't run the clipped clear-block version.

**What would tighten the upper bound:** an independent estimate of `s_{M_1,A}²`, the variance of true SST between a 1 km pixel and the footprint, since `c_δ` = (f) − `s_{M_1,A}²`. §3.6 already notes this could come from the 1 km MODIS field itself, once pixel noise is removed. I haven't attempted that.

The values are written to the result struct by **ISSUE_ANALYSES/Matlab/subfootprint_covariances.m**, with the bounds added to the issue README. Nothing is committed.

#### Definitions

- **Transfer (§3.4):** the amount of recovered variance that moves from the buoy to AMSR-E when the convolved MODIS value is replaced by the 1 km pixel.
- **`c_δ`:** Cov(`δ_{B,M_1}`, `δ_{M_1,A}`), the covariance between the point-versus-1 km and 1 km-versus-footprint mismatches.

RESPONSE COMPLETE

### Notes

Transfer added to `subfootprint_covariances.m` as rows (f)–(h). Unclipped, so roughly
twice the clipped all-rows 0.018 of `DOCS/three_way_algebra.md` §3.4; the two are not
directly comparable.

## P17 · 2026-10-01 22:05 CEST · commit and push

### Prompt

> commit and push

### Response

Logging the prompt, then updating **STATUS.md**'s active thread (the rule for "commit and push") before committing.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: sed -n 1,12p STATUS.md; sed -n 660,690p STATUS.md]_

_[Bash: printf '\n## P17 · 2026-10-01 22:05 CEST · commit and push\n' >> SESSIONS/2026-10-01_16…]_

_[Bash: git commit -q -F - <<'EOF' Scale-explicit algebra, sub-footprint skewness, paper-2 spli…]_

#### Findings

I committed and pushed everything to `main` as **4d60f14**, in one commit, staging only the files this session touched. The working tree is now clean. The commit contains:
- the rewrite of **DOCS/three_way_algebra.md**;
- the three new scripts **subfootprint_skewness.m**, **subfootprint_skewness_9x9.m** and **subfootprint_covariances.m**;
- the **ISSUE_ANALYSES/subfootprint_skewness/** folder, with its README and six figures;
- the caveat in **NOTES_clean_regime_and_delta_c.md**;
- D61 and D62, Tasks #40–#42, and **PENDING-TASKS.md**;
- the backfilled log for session `3abf6c80`;
- this session's log and **LOG.md**.

**STATUS.md is updated.** It has a new "Last updated" header line, plus a subsection headed "Session `48e37de8` (2026-10-01): scale-explicit algebra, sub-footprint skewness, paper 2" at the top of "Active thread — analysis".

**Not done:**
- **The session log stops at the "commit and push" prompt.** This reply isn't in it, because the transcript is rebuilt from the session's JSONL and this reply wasn't there yet when I rebuilt. The next rebuild of that log, on this machine, will add it.
- **Task #40 stays `doing` until you've reviewed the algebra rewrite.**
- **I didn't fold together the old prose and analysis lane sections in STATUS.md.** It's a structural rewrite of a 1,400-line file, and still awaits your go-ahead.

RESPONSE COMPLETE

## P18 · 2026-10-01 22:08 CEST · summary of the 1 km findings in DOCS/

### Prompt

> Write an md file summarizing what we found with regard to the 1 km stuff, which we will port to either a new 1 km paper and/or to MODIS_L2_Manuscript. Put the file in DOCS/

### Response

Logging the prompt, then reading the earlier 1 km results so the summary quotes them from their sources rather than from memory.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Skill: markdown-tables]_

Writing **DOCS/one_km_modis_findings.md**. Every number in it is taken from a recorded run or from **DOCS/three_way_comparisons_full_record.md** and **DOCS/three_way_algebra.md**.

_[Write: /private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-ma…]_

_[Bash: python3 - <<'EOF' src='/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-wa…]_

#### Findings

I wrote **DOCS/one_km_modis_findings.md** (about 2,800 words). It is meant to be read cold by whoever ports it, so it restates the notation and data rather than pointing back to this session. Its sections:

1. **What was compared:** the five sources and their matchup variables, the rows used, and the caveat that these results describe the modified archive (R2019M) because the matchup MODIS fields carry the corrected mask.
2. **Scale:** σ at 50, 10 and 1 km; 1 km worse than 50 km and 10 km best; about 0.099 °C of single-pixel MODIS noise; optimum not located.
3. **The inversion moves mismatch between the σ rather than removing it:** why `σ̂_B` falls 20 % at 1 km, and the 0.018 °C² transfer.
4. **Skewness:** the eight differences, the control carrying 78 % of the third cumulant, and why skewness has no three-way solution.
5. **The 1 km cold tail is cloud:** the invalid-pixel table, nighttime clear-block symmetry, the 0.11 °C mean shift, and the unexplained daytime warm tail and AMSR-E clear-sky warm tail.
6. **Bounds on the scale-band covariance `c_δ`:** why raw Cov(B,A) can't bound it, and the bounds −0.011 to +0.036 °C² by day, −0.020 to +0.038 by night.
7. **Error bars:** the year-to-year standard error is a median 2.4 times the bootstrap one.
8. **What goes where:** the new paper; the R2019-versus-R2019M mask comparison for **MODIS_L2_Manuscript**, with your bow-tie caveat and the two candidate 9×9 definitions; and what stays in the three-way manuscript.
9. **Open items before either paper can use this.**
10. **Sources:** scripts, figures and caches.

**Where the numbers come from.** Every number is taken from this session's MATLAB run outputs, or from §4 of **DOCS/three_way_comparisons_full_record.md** and from **DOCS/three_way_algebra.md**. None is recalled from memory. The one claim not verified from its source is the ~100 km atmospheric correlation length, which carries a `[[CITE: …]]` placeholder, as it already does in the algebra document.

**Not done:**
- **Nothing is committed.** The new file, the session log and **LOG.md** are uncommitted.
- **The file has no figures.** It names the figure files in its sources table but doesn't embed them.

RESPONSE COMPLETE

### Notes

New `DOCS/one_km_modis_findings.md`. Numbers taken from this session's run outputs and from
`DOCS/three_way_comparisons_full_record.md` §4 and `DOCS/three_way_algebra.md`; none
recalled. Not committed.

## P19 · 2026-10-01 22:14 CEST · why is daytime B − M1 warm-skewed?

### Prompt

> While I'm thinking of it, one thing that troubles me with regard to the positive skewness of the daytime B-M1 plot is that the skewness is positive. If I understand properly that means that there are more cases with the buoy being warmer than the MODIS value; the 1 m or deeper temperature > SST. I would have thought that diurnal warming would have resulted in the opposite?

### Response

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: printf '\n## P19 · 2026-10-01 22:14 CEST · why is daytime B − M1 warm-skewed?\n' >> SES…]_

#### Findings

**Your reading of the sign is right, with one correction.** Positive skew in B − `M_1` means the long tail is on the side where the buoy is warmer than MODIS. It doesn't mean there are *more* such cases. On the daytime clear-block rows, the mean of B − `M_1` is −0.098 °C, so the typical case is MODIS warmer than the buoy, which is what your diurnal-warming intuition predicts. What's odd is the tail: the rare large disagreements fall disproportionately on the buoy-warm side.

**Why diurnal warming doesn't show up as a cold-buoy tail: we removed most of it.** Cascade stage 4 drops daytime matchups with wind below 6 m/s between 10:00 and 16:00 local time. Those are exactly the conditions where a warm skin layer builds and MODIS would read well above a buoy at depth. That warm-MODIS tail would have made B − `M_1` *negatively* skewed by day. With it filtered out, whatever pushes the other way is left visible. I haven't checked how large the skew would be with those rows kept in.

**What the other differences say about the cause** (inference from the existing numbers, not a test):

- **It isn't single-pixel.** In daytime clear blocks, `M_1` − `M_10` (−0.043) and `M_1` − `M_A` (−0.071) are nearly symmetric. Yet B − `M_10` (+0.122) and B − `M_A` (+0.069) carry the same warm tail as B − `M_1` (+0.138). So the cold-MODIS (or warm-buoy) events are coherent over at least 10–50 km. That rules out an undetected cloud in one pixel and points to something spread out.
- **Candidates for a spatially coherent cold MODIS value by day:**
  - **The daytime retrieval.** Daytime MODIS SST uses only the 11/12 µm split window; nighttime can also use the 4 µm bands. Split-window retrievals can read cold in very moist atmospheres or under aerosol such as Saharan dust. I recall that as a known issue but haven't checked it here. [[CITE: daytime split-window SST cold bias in high water vapour / dust]]
  - **The corrected mask.** As I recall from **MODIS_L2_Manuscript**, its Bit 5 correction recovers pixels that the reference-field test had flagged as too cold, and never re-flags warm ones. If some recovered pixels are residual cloud or aerosol, they add a cold MODIS tail. I haven't checked whether that is worse by day. If it is, this belongs to the R2019-versus-R2019M evaluation.
- **Candidate on the buoy side:** daytime solar heating of drifter hulls could produce occasional warm buoy readings. I recall this being raised in the literature but haven't verified it. [[CITE: drifting-buoy daytime warm bias]] Drifters measure at about 20 cm and moored buoys at about 1 m, so separating the two buoy types would test it.

**Tests that would discriminate, none run yet:** stratify the daytime clear-block B − `M_1` skew by:
- **AMSR-E water vapour**, which is in the orbit files but not in our caches;
- **buoy platform**, drifting versus tropical moored;
- **latitude band**;
- **wind**, above the 6 m/s cutoff.

The first two need one more read of the parquet files to add the columns.

**ASK #1:** Should I run those daytime stratifications? I'd do water vapour and platform type first, since they separate the retrieval explanation from the buoy one.

RESPONSE COMPLETE

## P20 · 2026-10-01 22:20 CEST · record daytime tests and SST-dependent MODIS error

### Prompt

> Ask 1: Don't run it now, but record it in the document you just wrote. There is another issue that might come into play: the R2019 MODIS values have a larger sigma compared with in situ values as SST increases. This is due to the construction of the retrieval algorithm. Not sue exactly how it would come into play but it's something to consider. Note this in the md file as well.

### Response

Adding both points to **DOCS/one_km_modis_findings.md** as a new section on open problems, and cross-referencing it from the other sections.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: sed -n 185,188p DOCS/one_km_modis_findings.md && python3 - <<'EOF' p='DOCS/one_km_modis…]_

_[Bash: python3 - <<'EOF' p='DOCS/one_km_modis_findings.md'; t=open(p).read() a='''- **the corr…]_

#### Findings

Both points are now in **DOCS/one_km_modis_findings.md**, in a new section 9, "Two open problems: the daytime warm tail, and SST-dependent MODIS error". Sections 10 and 11 were renumbered, and the open-items list in section 10 now points to section 9.

**9.1, the daytime warm tail.** It records:
- the explanation from my last reply;
- the four stratifications, as planned and not run, on your instruction: water vapour, buoy platform, latitude, and wind above 6 m/s;
- that the first two need one more read of the parquet files.

**9.2, the R2019 MODIS error growing with SST.** It is attributed to you, with a `[[CITE: …]]` placeholder for a source. What I wrote about how it might come into play, as considerations rather than results:
- **A variance that changes with SST doesn't bias the three-way estimates.** The algebra only needs the MODIS error to be uncorrelated with the true SST. But every pooled σ̂ becomes an average weighted by the sample's SST distribution.
- **On its own it makes the pooled distribution heavy-tailed, not skewed.** Skewness also needs the error's mean or shape to change with SST.
- **If the error's mean also changes with SST, that assumption fails outright.** It then acts as a gain difference: MODIS tracking SST slightly differently from the other sources. Section 6 found exactly that kind of difference between AMSR-E and MODIS, about 0.6 % of the SST variance, though which instrument causes it is unknown.
- **It confounds the cloud and day/night strata**, because clear, cloudy, day and night rows sample different SST ranges. Stratifying by SST or latitude within each cloud bin would separate the two.

**A correction to my last reply.** I said the corrected mask's Bit 5 step recovers only pixels flagged as too cold. That was wrong. **MODIS_L2_Manuscript** says the correction never *re-flags* retrievals warmer than the reference, which is a different statement. The bullet in section 9.1 now says only that recovered pixels which are actually cloud- or aerosol-affected would read cold. The conclusion is unchanged: the corrected mask remains a candidate cause of the warm tail.

Nothing is committed.

RESPONSE COMPLETE

### Notes

New section 9 in `DOCS/one_km_modis_findings.md`: 9.1 the daytime warm tail and the four
planned stratifications (not run, at Peter's instruction); 9.2 Peter's point that the R2019
MODIS error grows with SST, with how it might bear on the results. Corrected the P19
statement about the Bit 5 correction: `MODIS_L2_Manuscript` says it never *re-flags* warm
retrievals, not that it recovers only cold ones.

## P21 · 2026-10-01 22:24 CEST · commit and push

### Prompt

> commit and push

### Response

Logging the prompt, adding the new findings document to **STATUS.md**'s session subsection, then committing.

_[Bash: ts=$(grep '"type":"user"' ~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-…]_

_[Bash: python3 - <<'EOF' p='STATUS.md'; t=open(p).read() a=" bow-tie makes the original-swath …]_
