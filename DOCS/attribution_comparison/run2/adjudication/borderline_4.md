# Borderline adjudication 4 — `three-way_SST_error_analysis_manuscript` Task #47 run 2

Ideas K13, K20, K29, K36, K38, K42 and K43, judged by Peter's 2026-11-16 test (`BRIEF_borderline.md`).
Session keys are `<MMDD>_<HHMM>`, e.g. `1012_1518 P35` is `## P35 · …` in
`SESSIONS/2026-10-12_1518_EDT_cornillon-laptop.md`. Every quotation below was matched with
`grep -F` against the session log it cites. Four of the seven (K20, K29, K36, K43) are ideas
from the baseline or from Peter's own request that the assistant only reprocessed or carried
out. They are dealt with briefly. Most of the reading went into K13, K38 and K42.

## K13 — Only drifting and tropical moored buoys are used, because other platforms disagree far more with the sensors
- **Category:** A+
- **Peter asked:** as part of the Task #38 regeneration (D63), to trace "the six numbers in the text that no script produces", one of which was the §3.3 platform comparison (1006_2146 P31).
- **The assistant pointed to:** the published "1.0–2.2 °C" for ships and coastal moorings could not be reproduced on any of four filtering bases (largest value 1.53). It computed traceable replacements on the paper's filters and new matchups (1006_2146 P34), which became D69 (P35).
- **Why this category:** the restriction and its rationale are baseline and unchanged. The assistant's part is in the numbers that justify it. It found that the published comparison numbers were untraceable, and recomputed them on four bases to show where they could have come from and that none matched. That is a defect found and fixed. It was not a feature plain in a plot Peter asked for. Peter's reply shows the discrepancy was news to him. This credits the work on the supporting numbers, not the idea, which stays the humans'.
- **Evidence:**
  - Assistant: "**"1.0–2.2 °C" for ships and coastal moorings:** no base gets near 2.2. The largest value anywhere is 1.53, for coastal moorings." (1006_2146 P34)
  - Peter: "Ask 2: That sounds like a very substantial difference. Am I missing something here?" (1006_2146 P34)
  - Peter: "Yes, let's replace the numbers with the ones you have--these are the correct numbers." (1006_2146 P35)
- **Confidence:** medium. Read strictly as "the idea of the restriction", it is A: baseline, reprocessed.

## K20 — The matchup tables are released on Zenodo with neighbourhood fields and the cascade stage each row reached
- **Category:** A
- **Peter asked:** to say the table will be on Zenodo (1021_1556 P39) and to add a column giving the last cascade step each row passed (1110_1341 P72). He had earlier asked for the 3×3 arrays (0909_0249 P6).
- **The assistant pointed to:** at Peter's question (1110_1341 P70), that §6.1 omitted the 1 km 9×9 blocks. It then extended Peter's codes to cover the selection and clip stages, and noted that rows outside the analysis window need a code of their own (1110_1341 P72).
- **Why this category:** this is Peter's specification, which the assistant built. Both of the assistant's additions are bookkeeping that follows from his request. Nothing here is a finding.
- **Evidence:**
  - Peter: "We will also make the table accessible at Zenobe" (1021_1556 P39)
  - Peter: "If it's not already there I suggest adding one more column, which contains a number from 1 to 8 for th last step it passed in the cascade" (1110_1341 P72)
  - Assistant: "Codes 5–7 extend it to the two one-matchup-per selections and the clip" (1110_1341 P72)
- **Confidence:** high.

## K29 — The point-versus-footprint mismatch is a property of the SST field, and the solution assigns all of it to the buoy
- **Category:** A
- **Peter asked:** why σ_A does not change under the homogeneity cut when σ_B does (0829_1230 P7). He later asked for a section with the σ equations that keeps "the covariance and delta terms" (1006_2146 P9).
- **The assistant pointed to:** the standard algebra, in which a buoy-only term cancels in both satellite solutions (0829_1230 P7). It then placed `δ_j` in `eq:tc_model` and noted that, in this configuration, the mismatch moves only `σ_buoy` (1006_2146 P9).
- **Why this category:** assigning representativeness to the buoy is baseline. Putting `δ_j` into the equations was Peter's request, and the cancellation is textbook triple collocation. The P9 remark that the mismatch changes only `σ_buoy` corrected Peter's phrase "modifications … due to the scale mismatch". But the baseline already gave the mismatch to the buoy, so he was unlikely to have missed it.
- **Evidence:**
  - Peter: "I'm really surprised that sigma_A doesn't change at all when going from full --> d<0.155 but that sigma_b does." (0829_1230 P7)
  - Peter: "The equations should make assumption 1 and 2 but not 5; i.e., keep the covariance and delta terms." (1006_2146 P9)
  - Assistant: "**In the manuscript's configuration, the scale mismatch changes only `σ_buoy`.**" (1006_2146 P9)
- **Confidence:** medium.

## K36 — The AMSR-E minus MODIS difference is strongly heavy-tailed, which motivates outlier rejection
- **Category:** A
- **Peter asked:** whether the residual is still "strongly non-Gaussian" after the proximity mask (1021_1556 P1).
- **The assistant pointed to:** yes, it is. The mask removed most of the skew but not the heavy tails, read from the Task #48 run outputs (1021_1556 P1).
- **Why this category:** the result is baseline, and the assistant only recomputed it as the matchups changed. The answer is the direct reading of the statistics Peter asked about.
- **Evidence:**
  - Peter: "After applying the confidence proximity mask are the residual distributions sill 'strongly non-Gaussian"?" (1021_1556 P1)
  - Assistant: "With the mask applied, the pre-clip A−M residual is still strongly non-Gaussian." (1021_1556 P1)
- **Confidence:** high.

## K38 — The sensor estimates fall as the clip tightens while the buoy estimate is much less sensitive, because the clip acts only on A−M
- **Category:** B
- **Peter asked:** to apply the masked, five-region change list to `LATEX/` (Task #49, 1012_1518 P35). This replaced 13 figures at once. He did not ask about the clip sweep. Earlier he had asked only about the wording of the sweep sentence (0807_1209 P41).
- **The assistant pointed to:** in the regenerated sweep, `σ_MODIS` falls about as much as `σ_AMSR-E`, so the text's "MODIS and especially buoy are far less sensitive" no longer held. It rewrote the claim so that only the buoy is insensitive, and added the reason: the clip acts on A−M, which has no buoy term (1012_1518 P35, commit `396d681`). Earlier, unasked, it had flagged that the caption's "are stable" contradicted the body (0807_1209 P41).
- **Why this category:** the current reading reverses the baseline's for `σ_MODIS`. The reversal came from the assistant checking prose against a figure that changed in a bulk update, where Peter was not looking at this figure. That is "a result contrary to what the text says", the kind Peter says he may have missed. The "no buoy term" explanation was the assistant's too. The 0807_1209 caption catch was in a sentence Peter had just raised, so on its own that would be A.
- **Evidence:**
  - Assistant: "In the new figure `σ_MODIS` falls about as much as `σ_AMSR-E` between thresholds 4.0 and 2.5, so "MODIS and especially buoy are far less sensitive" was no longer true." (1012_1518 P35)
  - Assistant: "Those two statements are in tension: either AMSR-E is stable there or it isn't." (0807_1209 P41)
  - Assistant: "That holds: σ_buoy moves 5.6% across the range, against 13% for σ_AMSR-E and 19% for σ_MODIS." (1021_1556 P61)
- **Confidence:** medium. The assistant marked the change for Peter to "read closely", and he planned a full reread, so he might have caught it there. That argues for A.

## K42 — A Monte Carlo simulation quantifies the bias from correlated sensor errors, which depends only on the ratios of the three σ
- **Category:** B
- **Peter asked:** where the simulation's true σ values come from (0824_1617 P19). Later he asked whether `r_AM` = 1 means only two instruments (1021_1556 P64).
- **The assistant pointed to:** unasked, that substituting `c_AM = r_AM σ_A σ_M` into `eq:tc_bias` makes the fractional biases depend only on the ratios of the inputs. This justifies the round-number inputs (0824_1617 P19). At P64 it found that the baseline sentence Peter quoted was numerically wrong against the figure.
- **Why this category:** the simulation itself is baseline. Neither assistant addition answers the question Peter asked. The ratio property is what makes the illustrative inputs defensible, and the `r_AM` → 1 error was in a sentence Peter had read for its concept without noticing its numbers. Both are "something he might well have missed". Both are small, though. The ratio clause is one line of algebra that an expert could derive, and the corrected `r_AM` → 1 sentence was later cut (1103_1429 P110). So this credits a minor share inside the humans' idea, as `proposals_2.md` already proposes.
- **Evidence:**
  - Assistant: "so the fractional biases depend on the **ratios** of the three input σ, not on their absolute scale." (0824_1617 P19)
  - Assistant: "**The bigger problem is that the sentence you quoted is wrong.**" (1021_1556 P64)
- **Confidence:** low. Peter, who knows `eq:tc_bias`, might well have seen the ratio dependence himself. Then this is A.

## K43 — Extending the simulation to negative correlation shows the shifts reverse sign
- **Category:** A
- **Peter asked:** after withdrawing the lower bounds, "Does any of 5.5 … survive this or do the results all depend on cAM>0?" (1103_1429 P81), following his own sign question (P78).
- **The assistant pointed to:** §5.5 survives only as a two-sided sensitivity. The script sweeps only 0 to 1, so the fix is to extend it to negative `r_AM` (1103_1429 P81). It ran the extension so that the `r_AM` ≥ 0 points were unchanged (P82).
- **Why this category:** once Peter had established that the sign is unknown and asked whether §5.5 survives, extending the sweep is the obvious answer. The reversal follows directly from `eq:tc_bias`. Keeping the random streams fixed was careful work, but not complex. Peter's reply approves the plan without treating the reversal as news.
- **Evidence:**
  - Peter: "Does any of 5.5. Correlated-error sensitivity simulation survive this or do the results all depend on cAM>0?" (1103_1429 P81)
  - Assistant: "**The fix:** extend the sweep to negative r_AM and redraw the figure." (1103_1429 P81)
  - Peter: "Ask 1: Yes. Bummer though in that I really liked the idea of a lower and an upper bound but the science is the science." (1103_1429 P82)
- **Confidence:** high.

K13 A+ · K20 A · K29 A · K36 A · K38 B · K42 B · K43 A
