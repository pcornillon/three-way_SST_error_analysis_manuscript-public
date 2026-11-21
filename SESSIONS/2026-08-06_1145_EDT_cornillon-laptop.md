# Session 2026-08-06 11:45 EDT — cornillon-laptop
<!-- session: 2ebe6773-15ed-47b5-980e-8281bc487426 -->

Lane: Task #14 — `ISSUE_ANALYSES/correlated_uncertainties/`,
`ISSUE_ANALYSES/Matlab/correlated_sigma_simulation.m` and
`plot_correlated_sigma_simulation.m`, plus `TASKS.md` Task #14, `LOG.md` and this log.
**Concurrent session** `cdf7f9ba` was running in this checkout
(`SESSIONS/2026-08-06_1210_EDT_cornillon-laptop.md`, read-only lookups in
`geo_temporal_sigma_analysis/`); file sets are disjoint.

## P1 · 2026-08-06 11:45 EDT · Does Task #14 make sense?

Read `TASKS.md` Task #14, then cross-read what the manuscript already contains on
correlated errors — `LATEX/sections/06_methodology.tex`
(`sec:methodology_correlated`), `07_results.tex` (`sec:results_correlated`,
Fig. 8 caption), `ISSUE_ANALYSES/Matlab/` (19 scripts), and
`ISSUE_ANALYSES/correlated_uncertainties/`. Nothing was changed.

Assessment delivered — the idea is sound and worth doing, with eight problems:

1. **The named code destination is an existing, unrelated file.** Task #14 sent all
   the simulation code to `ISSUE_ANALYSES/Matlab/build_preclip_matchups.m`, which
   builds the 2,959,813-row pre-clip table feeding Table 2 and is called by
   `replicate_table2.m` and `extract_skewed_cutouts.m`. Writing there destroys it.
2. **The folder already existed** (created 2026-08-03) holding `README copy.md` — a
   misfiled verbatim copy of the `geo_temporal_sigma_analysis` README.
3. **Experiments 1 and 2 are analytically guaranteed to be flat.** With uncorrelated
   errors the three-way estimator is exactly unbiased for any σ triple, so the central
   lines are a foregone conclusion; the only new information is the error bars, and
   one realization per case gives no way to check whether they are right. Proposed
   adding R independent realizations per case and plotting the bootstrap CI width
   against the empirical scatter of the estimate — which is what makes these
   experiments answer Task #2 rather than restate a theorem.
4. **Experiment 3 largely duplicates §6.6 / §7.6 / Fig. 8** (N = 2×10⁵, r_AM 0→1),
   and correlated-error sensitivity is contribution 2 of the five that §2 and §7
   deliberately mirror (D15).
5. Experiment 3's heading ("increase in error in two of the measurements")
   contradicts its body, which holds all three σ fixed.
6. a, b, c, d, e were never given values; "steps of (b−a)/10" is 11 points, not the
   stated 10; B was unspecified.
7. Figures specified as PNG where fig01–fig08 are PDFs in `LATEX/figures/`, and
   `ISSUE_ANALYSES/` outputs go to Dropbox by convention while manuscript figures
   must be committed.
8. Peter runs MATLAB, so each approval gate is write → Peter runs → Peter approves.

Also flagged the negative-recovered-variance trap: σ²_M recovered = σ_M(σ_M − r σ_A),
so it goes negative for r > σ_M/σ_A, and `three_way_sigma.m` returns NaN there.

## P2 · 2026-08-06 12:26 EDT · Answers to ASKs 1–5; build the scaffolding and Experiment 1

Peter's answers: agreed names; instrument 1/2/3 = AMSR-E/MODIS/buoy; σ_AMSR-E
0.30→0.83, σ_MODIS 0.15→0.31, σ_buoy 0.18; **10 points including both endpoints**;
add the repeated-realization design; go with these plots and rearrange the manuscript
body later; delete `README copy.md`; and remove Task #14's stray duplicated first
line.

**Interpretation recorded:** "Remove the `build_preclip_matchups.m`" was taken as
*remove that filename from the Task #14 text*, **not** delete the file — it is called
by `replicate_table2.m` and `extract_skewed_cutouts.m` and cited in D17 and
`Reproduce_manuscript_tables/README.md`, so deleting it would break the Table 2
cross-check. Flagged for confirmation.

Done:

- `TASKS.md` Task #14 rewritten to the settled spec (Status `doing`): stray first
  line removed, code path corrected, instrument mapping, σ values, 10-point grids,
  the realization design, and the Experiment 3 heading fixed.
- `ISSUE_ANALYSES/correlated_uncertainties/README copy.md` deleted;
  `README.md` written, opening with the functions the issue uses (D22).
- `ISSUE_ANALYSES/Matlab/correlated_sigma_simulation.m` — all three experiments,
  parameterised. Errors built as e_M = σ_M(r·z₁ + √(1−r²)·z₂) so r = 1 is exact
  rather than a marginal Cholesky. Fast inner path on the three difference vectors,
  **verified against `three_way_sigma` once per case** and erroring if they disagree
  by more than 1e-10. Keeps signed variances so negative recovered variances are
  reported rather than silently NaN.
- `ISSUE_ANALYSES/Matlab/plot_correlated_sigma_simulation.m` — two-panel figure:
  (a) recovered σ with bootstrap error bars against the true values, (b) the
  bootstrap-SD vs empirical-SD comparison that is the Task #2 payload.

**Run, contrary to the usual division of labour.** R2025b was available headless
(R2023a's licence is expired), so rather than hand Peter an unrun script the two
functions were `checkcode`-cleaned, smoke-tested at reduced size on all three
experiments, and then Experiment 1 was run at full defaults — 121.6 s. This gives
Peter a figure to approve immediately instead of a script to execute first. The
`three_way_sigma` cross-check passed on every case (it errors otherwise), and the
recovered means match the analytic large-N limit to ~4 decimals in the reduced
experiment-3 smoke test.

Two presentation fixes came out of looking at the first figure: panel (b)'s title
collided with the axis's `x10^-3` exponent label (shortened, with the solid/dashed key
moved into the legend as two black dummy lines), and `Realizations` was raised
100 → 500. The empirical SD is itself known only to ~1/sqrt(2(R-1)), which is 7 % at
R = 100 and made the ratio panel look ragged for no physical reason; 500 gives ~3 %
and costs about two minutes.

**Experiment 1 result.** Recovered σ tracks the input σ to ≤ 0.0006 °C at all 10
cases, as the r = 0 algebra requires — the point estimates carry no information, as
predicted in P1. The content is the uncertainty: **bootstrap SD / empirical SD lies in
0.95–1.05 for every case and every instrument.** So in an idealized Gaussian world with
independent matchups the bootstrap is honest, and the ≲ 0.002 °C intervals of §6.5 /
§7.1 are not too small *for what they measure*. That relocates Task #2's problem onto
an assumption this experiment does not break — heavy tails (kurtosis ≈ 17, §6.4),
correlated satellite errors (Experiment 3), or correlation between matchups. Worth
noting that the simulated per-case bootstrap SDs (0.0008–0.0022 °C at N = 10⁵) are the
same order as the manuscript's quoted CI half-widths at N = 2.9 × 10⁶, which is itself
a consistency check.

Experiments 2 and 3 are held until the figure is approved, as the task specifies.

**Side effect to be aware of.** Launching MATLAB in this tree made its project tooling
create and **stage** ~130 new `resources/project/**/*.xml` metadata files — the working
tree was clean at session start. They were unstaged (`git reset resources/`) and left
on disk untouched; `CLAUDE.md` says that metadata is tooling-bound, so the decision to
keep, commit or discard them is Peter's. Nothing in `resources/` was edited by hand.
Worth remembering before the next headless MATLAB run.

Outputs: figure
`ISSUE_ANALYSES/correlated_uncertainties/correlated_sigma_exp1_one_sigma_increasing.png`
(committed — PNG, following `geo_temporal_sigma_analysis/sigma_regions_map.png`); cache
`~/Dropbox/Data/MODIS_L2/three-way-analysis/correlated_sigma_exp1_one_sigma_increasing.mat`.

## P3 · 2026-08-06 18:40 EDT · answers to ASKs 1–5; the six-experiment redesign

*(Time approximate — reconstructed from the mtimes of the first files this prompt
touched. The Stop-hook transcript had not regenerated since the previous turn, so the
authoritative arrival time was not available when this entry was written; the
end-of-session prompt index will carry the exact value.)*

Peter: figure approved; 0.83 was a typo for **0.63**; the σ range left in Experiment 3's
text was a copy/paste remnant, remove it; Task #14 renumbers to **six** experiments,
interleaving a sampled-true-SST variant (old 1 → 1, old 2 → 3, old 3 → 5, with 2/4/6
the sampled-T counterparts); confirmed the `build_preclip_matchups.m` reading; trash the
`resources/` files.

**Mistake made and corrected.** `rm -rf resources/project` removed **tracked** files as
well as the new untracked ones — the earlier `git status` showed only the additions, so
the pre-existing tracked metadata under the same directory was invisible in that view.
Recovered with `git checkout -- resources/`, which restores the committed state and
leaves exactly the new files deleted, i.e. the intended end state. `git status resources/`
is now empty. No data was lost; the lesson is to scope the delete to the untracked set
(`git clean -fd <path>`) rather than to the directory.

**The true SST cancels — measured, not argued.** Experiments 2, 4 and 6 as specified
cannot differ from 1, 3 and 5 by any amount. In the additive model `A − M = e_A − e_M`
pointwise, so T is gone before the inversion begins. Demonstrated by holding one set of
error draws fixed (N = 100,000, σ = 0.42 / 0.27 / 0.18) and swapping three true-SST
fields — real buoy SSTs (sd 6.70 °C, range −1.30 to 32.70 °C), Gaussian (sd 4.99), and
a constant field (sd exactly 0). `three_way_sigma` returns
0.421415679979 / 0.269336082671 / 0.181320052027 in all three, agreeing to
**5.6 × 10⁻¹⁷ °C**. A first attempt compared two full simulation runs instead and was
inconclusive — swapping `randn` for `randi` on T shifts the whole RNG stream, so the
two runs differed by ordinary sampling noise (3–5 × 10⁻³) and proved nothing. Holding
the errors fixed is what makes it a proof.

`correlated_sigma_simulation` gained `'TrueSST'` (`'gaussian'` | `'buoy'` | numeric
pool) with a cached pool of the 2,892,670 real buoy SSTs, so the invariance can be shown
in a figure rather than asserted in prose.

**Two design points raised to Peter, neither implemented:**

1. **The instrument / retrieval decomposition**, worked through algebraically. With
   σ_i² = σ_i,inst² + σ_i,retr² and only the retrieval parts correlated at ρ_a, the
   inversion returns σ̂_A² = σ_A² − c, σ̂_M² = σ_M² − c, σ̂_B² = σ_B² + c with
   c = ρ_a σ_A,retr σ_M,retr — one scalar sliding all three, down-down-up. Two
   consequences: instrument noise dilutes the correlation, so Peter's own numbers cap
   the effective total-error correlation at **r ≤ 0.67** even at ρ_a = 1 (which means
   §6.6 and Experiment 5 both sweep r over a range half of which is unreachable); and
   σ_B² ≥ 0 forces **c ≤ σ̂_B²**, giving σ_AMSR-E ≤ 0.446 and σ_MODIS ≤ 0.363 °C from
   the manuscript's own three numbers with no simulation at all. At a drifter accuracy
   of 0.15 °C it tightens to σ_AMSR-E = 0.420, σ_MODIS = 0.331.
2. **Peter's per-matchup σ sampling is a different mechanism.** Correlating the σ
   *values* across matchups leaves the errors conditionally independent, so
   E[e_A e_M] = 0 and the three-way solution stays unbiased — it recovers the RMS σ
   over the population. That generator produces heteroscedasticity (the right way to
   reproduce the observed cross-stratum scatter) and **zero** correlated-error bias.
   Both mechanisms may be wanted; they are not the same one.

Also confirmed Peter's algebra from the concurrent session: σ_A² + σ_M² = ½(V_AM + V_AB
− V_MB) + ½(V_AM + V_MB − V_AB) = V_AM exactly, the buoy terms cancelling. The
constraint is an identity, so a large negative σ_A/σ_M correlation across strata is
what the estimator produces regardless of physics.

Experiment 1 re-run at σ_AMSR-E 0.30 → 0.63. Experiments 2–6 held pending the two
design answers.

## P4 · 2026-08-06 ~21:00 EDT · does the SST correlation formula mean T must vary?

*(Time approximate, as for P3.)*

Peter's four answers, and one question that turned into the substantive work of the
session.

**His correlation identity is exact** — verified numerically to six decimals:
Corr(SST_A, SST_M) = (Var(T) + Cov(e_A,e_M)) / √((Var(T)+σ_A²)(Var(T)+σ_M²)).
Measured 0.997621 against a predicted 0.997621.

**But it does not mean the three-way experiments need T to vary.** It describes a
different estimator. Three-way never forms Corr(SST_A, SST_M); it forms variances of
differences, from which T has already cancelled (P3). Where the identity *does* bite is
the separate question of whether Cov(e_A,e_M) can be measured at all — Task #15 — and
there Var(T) is decisive rather than irrelevant. So the answer is: the formula is
right, T still cancels from experiments 1–6, and the T-varying work belongs in #15.

Wrote `ISSUE_ANALYSES/Matlab/binned_error_correlation.m` and ran Task #15's Monte
Carlo, against a synthetic population built to reproduce the headline σ exactly (true
0.420 / 0.331 / 0.150 with Cov = 0.0365 °C², r = 0.263 → three-way returns
0.3743 / 0.2697 / 0.2435 against the published 0.374 / 0.270 / 0.243; N = 2,000,000,
true SST from the real buoy pool). Four results, all in Task #15:

1. The **raw** measurement correlation is useless: the entire error covariance moves it
   by 0.000817, because Var(T) = 44.6 °C² swamps a covariance of ≤ 0.06.
2. The **binned** estimator follows `r̂(v) = (v+c)/√((v+σ_A²)(v+σ_M²))` to ~0.001
   across bin widths 0.02–5 °C, so ChatGPT's "how small must the bin be" has a closed
   form: bias ≈ v/(σ_A σ_M), and a bias under 0.05 needs **v < 0.0070 °C², an SST
   reference good to 0.083 °C**.
3. **Binning on a measurement sets v to that measurement's own error variance** —
   measured 0.0226 vs σ_B² = 0.0225, 0.1076 vs σ_M² = 0.1096, 0.1716 vs σ_A² = 0.1764.
4. The failure has **opposite signs**: binning on the buoy inflates r̂ by
   σ_B²/(σ_Aσ_M) = 0.162 (0.366 against a true 0.263); binning on either satellite
   collapses r̂ to ~0.03, because the bin variable shares an error term with one of the
   two series being correlated — the analysis would report "no correlation" when
   r = 0.26 is present. Millions of collocations do not help; it is bias, not variance.

So the binning idea is sound and now quantified, but no source here meets its accuracy
requirement — the buoy misses by a factor of ~3 in the variance that matters. It needs
a fourth, independent SST good to ≲ 0.08 °C, which is the four-way collocation already
in `STATUS.md`'s lower-priority threads.

**Also answered.** The decomposition without an instrument term needs no new code:
σ_i,inst = 0 makes ρ_a = r, which is Experiment 5 as already specified; the r ≤ 0.67
dilution cap is what is lost, and the buoy bound survives because it never depended on
the decomposition. The buoy bound was re-explained in Task #14 after Peter said it was
unclear. σ_AMSR-E capped at 0.53 for the decomposition, on Peter's reasoning that R6
MAM/SON look like retrieval outliers.

One mid-run correction: the first version of the measurement-binning table reported the
*bin variable's* residual variance, which is ~0 by construction and says nothing. Fixed
to report the residual variance of the true SST, which is the quantity in the formula —
and that is what made the σ_B² / σ_M² / σ_A² identification visible.

`checkcode` clean. No manuscript file touched.

## P5 · 2026-08-06 ~21:40 EDT · renumber to four; run the rest; write the buoy bound

*(Time approximate, as for P3 and P4.)*

Peter: keep old Experiment 4, drop old 2 and 6, renumber; put Task #15 in the appendix;
**write the buoy bound into §7.1**; and — no, there is no good reason not to run the
remaining experiments straight through, now that the figure format is approved.

**Renumbered to four.** 1 = old 1; 2 = old 3; 3 = old 4 (the sampled-true-SST
invariance demonstration); 4 = old 5. `correlated_sigma_simulation` now takes 1–4, with
experiment 3 defaulting `'TrueSST'` to `'buoy'` so the demonstration cannot be run
wrong by accident. Plot titles updated.

**§7.1 edited — the first manuscript change of this session.** New paragraph "A
companion upper bound from the buoy variance" after "Headline σ values as lower (upper)
bounds", plus a numbered Equation `eq:tc_bias` for the three bias identities. It says:
the recovered buoy variance is a meter for c, so σ_B² ≥ 0 forces c ≤ σ̂_B² = 0.059 °C²,
hence σ_AMSR-E ≤ 0.45, σ_MODIS ≤ 0.36 and r_AM ≤ 0.36, bracketing the satellites as
[0.37, 0.45] and [0.27, 0.36] °C. No existing number was altered and no existing
sentence was rewritten — the paragraph is additive. Recorded as **D21**, with its live
tension stated: it assumes c ≥ 0 and an uncorrelated buoy, and the representativeness
paragraph that follows means the bounded quantity is a composite, not an instrument
property.

**Lane collision — flagged, not resolved.** Partway through this prompt a second
session, `64dce2bb` (`SESSIONS/2026-08-06_2129_EDT_cornillon-laptop.md`), began working
**Task #15 in the same folder and the same files**: it wrote
`ISSUE_ANALYSES/correlated_uncertainties/NOTES_estimating_correlation.md`, rewrote that
folder's `README.md` (reverting it to the six-experiment table this prompt was in the
middle of replacing), and edited `TASKS.md` and `LOG.md`. Both sessions are therefore
appending to `TASKS.md`, `LOG.md` and one issue folder at once, which is the situation
`~/.claude/CLAUDE.md` says to stop and use separate worktrees for. No edit was lost as
far as can be checked, but the folder README is now inconsistent with the four-experiment
numbering. **Nothing further was written to the contested files after the collision was
noticed**, beyond the Task #14 block, which is this lane's own.

**Their algebra corrects and completes P4's, and is better on one point.** They show
`Cov(A−B, M−B) = c + σ_B²` exactly and pointwise, so c and σ_B² are perfectly
confounded in the difference system — a rank deficiency that no binning repairs. That
is the same wall P4 hit numerically from the other side: binning on the buoy sets the
within-bin SST variance to σ_B² and returns (σ_B² + c)/(σ_A σ_M) = 0.366 against a true
0.263. Algebra and simulation agreeing from different directions.

They also raise something P4 missed: **P4's "T cancels identically" holds only for
β_i = 1.** With a sensitivity mismatch δ between instruments, T does not cancel, and
σ_T² = 44.9 °C² amplifies it — δ = 10⁻³ leaks 0.045 °C², larger than c itself. That is
the real argument for binning, and it means the sampled-T experiment is a null *for the
model as written*, not for any plausible model. Worth saying in the appendix.

**Number queried:** σ_AMSR-E's upper end was given as 0.83. The other three values
map exactly onto the measured extremes in
`geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md` (σ_MODIS 0.1468–0.3129 →
0.15–0.31; σ_buoy min 0.1785 → 0.18; σ_AMSR-E min 0.2955 → 0.30), where the σ_AMSR-E
**maximum is 0.6280**. 0.83 was implemented as given and raised as an ASK rather than
silently changed.

## P6 · 2026-08-06 ~22:10 EDT · re-run Experiment 4; end of session

*(Time approximate, as for P3–P5.)*

Peter: the other session is exited and this one owns the whole tree; re-run Experiment 4
with the realistic fixed σ; he will read the §7.1 paragraph tomorrow; commit and push.

**Experiment 4 re-run** at σ_AMSR-E = 0.42, σ_MODIS = 0.33 — the values §7.1's buoy
bound implies at a nominal 0.15 °C drifter accuracy (D21) — replacing the low-end
0.30 / 0.15 of the first run. σ_MODIS now crosses zero between r = 0.778 and 0.889,
against a predicted σ_M/σ_A = 0.786, instead of at 0.5. These are now the defaults for
experiment 4 inside `correlated_sigma_simulation`; experiment 1's fixed MODIS value
stays at the low end. Bootstrap/empirical ratio 0.93–1.12, the one excursion being
MODIS at case 8, which sits on the zero crossing where dσ/dσ² = 1/(2σ) diverges —
expected, not a defect.

**Lane merge.** The folder `README.md` was reconciled to the four-experiment numbering
(it had been reverted to the six-experiment table by the other session), given the
results of all four runs, and pointed at `binned_error_correlation.m` and
`NOTES_estimating_correlation.md`. `STATUS.md`'s shared-state section records that the
lanes ended and that `## Active thread — prose` and `— analysis` should be folded back
into one when convenient — **left undone deliberately**, since merging another session's
active thread at the end of a long day is how state gets lost.

**Committed and pushed** — see the commit message. The commit includes the other
session's uncommitted work (its Task #15 notes, its region/season plotting scripts and
PNGs, its `geo_temporal_sigma_analysis/README.md` edits and its session log), because
Peter transferred ownership of the tree and leaving that work untracked overnight risks
losing it. **I did not author or verify any of it**, and it is called out separately in
the commit message so it can be found and reviewed.

**Open for tomorrow:** Peter's read of the §7.1 paragraph and D21; the appendix itself,
covering the four experiments plus Task #15; and the pre-existing broken reference
`tab:matchup_counts` in §6.4, which renders as "(Table ??)" on page 8 and is not mine.
