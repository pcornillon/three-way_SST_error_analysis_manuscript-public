# borderline_3.md — Task #47 run 2, borderline ideas K41 K71 K02

Peter's test is applied as set out in `BRIEF_borderline.md`. Every quotation below was copied from the session log named and checked against it.

## K41 — The sign of the sensor-error covariance is unknown, so the estimated values are not bounds
- **Category:** A
- **Peter asked:** He raised the point himself. He questioned the manuscript's claim that `c_AM` ≥ 0 and asked whether the correlation could be negative (1103_1429 P78). Two prompts later he decided to remove every lower bound (P81).
- **The assistant pointed to:** It agreed and gave the physical reasons the sign could go either way. Wind roughness biases the microwave retrieval while wind mixing acts on the infrared skin–bulk relation, so the two errors could move in opposite directions. It listed what survives, namely the upper bounds, and what fails, namely the lower-bound reading (P78). At P79 it designed and ran Peter's between-stratum test and found the shared part small and mostly positive.
- **Why this category:** This is not an analysis Peter requested. It is a challenge Peter made to the paper's own framing, and both the idea and the decision to drop the bounds are his. The assistant had built the opposite reading earlier: its 0806_1145 P5 bound paragraph (D21) "assumes c ≥ 0". At P79 it still proposed keeping "lower bounds if `c_AM` ≥ 0", and Peter overruled that at P81. The assistant's physical reasoning and the between-stratum estimator are useful support, but they are not the idea. The between-stratum test was Peter's own suggestion (P79), so it is not A+ for K41.
- **Evidence:**
  - "Why is expected that cAM>0? If the MODIS error is anti-correlated with the AMSR-E error, can't the correlation be negative?" (1103_1429 P78, prompt)
  - "**You're right: nothing in the paper establishes that `c_AM` is positive.**" (1103_1429 P78, response)
  - "I think that we should pull all mention of a lower bound out of the article and simply say that the sigma values we get from the 3-way analysis are only correct to the extent that our assumptions are correct although we can establish an upper bound (and do)." (1103_1429 P81, prompt)
- **Confidence:** high.

## K71 — The buoys' own error is probably nearer 0.16 °C than the published 0.20–0.23 °C
- **Category:** A
- **Peter asked:** In September he asked for the three-way solution binned on `ΔT_3x3`, with deciles as a robustness check (0829_1230 P5). In November he stated the claim himself: the true buoy value is "closer to 0.16 or 0.17", and §7.3 should say so (1103_1429 P148).
- **The assistant pointed to:** At 0829_1230 P5 it reported the most-uniform-decile floor, `σ_buoy` = 0.154 °C, which is the obvious bottom row of the decile table Peter asked for. It explicitly warned against reading the floor as instrument error. At 1103_1429 P148 it refined Peter's number: 0.159 for drifters against 0.148 for all buoys. It also ran a platform-by-decile cross-tabulation and drafted §7.3.
- **Why this category:** The 0.15–0.16 floor is the plain end point of the ladder Peter requested, and the interpretation was Peter's. The assistant argued against that interpretation at first ("not a measurement of buoy instrument error"). The caveat that the value moves with the sign of the AMSR-E–MODIS correlation was also Peter's (1110_1341 P56), not the assistant's, as ChatGPT's account implies. The assistant's contributions were the drifter qualifier, the routine cross-tabulation and arguing to keep the clause in the Conclusions (1110_1341 P55). None of these needed complex processing.
- **Evidence:**
  - "it is one bin of a monotone ladder, not a measurement of buoy instrument error." (0829_1230 P5, response Notes)
  - "the true value is substantially smaller than what all of the studies quoted--which show values quite close to one another--closer to 0.16 or 0.17" (1103_1429 P148, prompt)
  - "Yes to both although with the caveat that the 0.16 does not account for AMSR-E, MODIS correlation, which could raise or lower the value." (1110_1341 P56, prompt)
- **Confidence:** high on A. If the drifter-versus-all-buoys refinement (0.159 against 0.148) were counted as an idea in its own right, it would be a minor B.

## K02 — A single global σ hides how errors depend on conditions, which L2 resolves matchup by matchup
- **Category:** B
- **Peter asked:** A read-through of the whole manuscript, after he had reworked it from the Introduction through the Discussion (1110_1341 P31). He did not ask about the Introduction's framing in particular.
- **The assistant pointed to:** Structural item S1 of the Task #70 review. §1 announces only clipping, the cloud screen and correlated errors, while most of Results and Discussion is about wind, latitude, season, buoy SST and representativeness. It proposed a fourth aim (⚙ background event 2026-11-10 21:12 EST, after 1110_1341 P31).
- **Why this category:** This is a link between two parts of the paper. Peter had just reworked both parts himself and had not flagged it, so it is something he might well have missed. That is B under his test. Peter reshaped the fix so that the four issues are parallel (P32), which is his share of the wording, not of the observation. The stratifications themselves were Peter's direction throughout, as ChatGPT says. The idea here is only the framing that §1 should announce them. The "matchup by matchup" clause cited by Claude at 1103_1429 P12 was added to §6.4's cloud paragraph, not to the Introduction issue. It shows the assistant using that phrase, but it is not where K02 originated.
- **Evidence:**
  - "Most of Results and Discussion is now about wind, latitude, season, buoy SST and representativeness, none of which §1 announces. I propose adding a fourth aim and a short roadmap at the end of §1." (`SESSIONS/2026-11-10_1341_EST_cornillon-laptop.md`, ⚙ Background event 2026-11-10 21:12 EST, response)
  - "As presented, there seems to be a lack of parallelism in the fix--the new items being treated as less important." (1110_1341 P32, prompt)
  - Source tag in `LATEX/sections/01_introduction.tex`: "%P871 (S1), was: "three methodological issues ... have not been addressed at {\Ltwo} resolution""
- **Confidence:** medium. An argument for E (organisation) rather than an idea remains, as `proposals_1.md` notes. On Peter's A/B test, though, it is clearly something the assistant supplied.

K41 A · K71 A · K02 B
