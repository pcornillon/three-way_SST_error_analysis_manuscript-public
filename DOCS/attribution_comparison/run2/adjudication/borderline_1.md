# Borderline adjudication 1 — `three-way_SST_error_analysis_manuscript` Task #47 run 2

Ideas K52, K61, K62, judged by Peter's 2026-11-16 test (`BRIEF_borderline.md`). Session keys
are `<MMDD>_<HHMM>`, e.g. `1021_1556 P127` is `## P127 · …` in
`SESSIONS/2026-10-21_1556_EDT_cornillon-laptop.md`. Every quotation below was matched by
`grep` against the session log it cites.

## K52 — Above 6 m/s, the AMSR-E estimate rises with wind speed and the MODIS estimate falls
- **Category:** A
- **Peter asked:** to add `σ_MODIS` against AMSR-E wind to Fig. 6 "with the same constraints as AMSR-R", predicting it would be nearly flat if the AMSR-E rise is microwave (1021_1556 P127).
- **The assistant pointed to:** the MODIS panel it drew is not flat but falls with wind, 0.227 → 0.158 °C at night (1021_1556 P127); later, that the night branch below 6 m/s gives an AMSR-E minimum at 4–6 m/s (1103_1429 P119), and that `σ_buoy` rises above 6 m/s (1110_1341 P13).
- **Why this category:** the fall of `σ_MODIS` is the plain reading of the one panel Peter asked for, drawn with an existing script under constraints he named; he had stated his expectation, so a contrary result would have been obvious to him on sight. The AMSR-E rise was already in the figure and in Tsamalis (0807_1209 P26, P28), and the low-wind minimum and the `σ_buoy` rise are likewise plain in the requested extensions. Peter's next prompt treats the result as something to explain ("Why is such a large latitude range used for Fig. 6?"), not as a discovery. The two parts of this thread that are not A are recorded as separate ideas and should be credited there, not here: the 6 m/s matched-wind floor, which removed the filter's selection effect (K53, 0807_1209 P28), and the pair-difference test showing that `sd(M−B)` falls only poleward of 40°, so the MODIS fall between 40°S and 40°N comes from the inversion (K76, K78; 1021_1556 P129).
- **Evidence:**
  - Peter: "It should be pretty close to flat if the rise in sigma_{AMSR-E} is due to microwave effects." (1021_1556 P127)
  - Assistant: "So the part of your test that matters holds: MODIS does not share the AMSR-E rise, which fits a microwave origin. But "close to flat" does not hold." (1021_1556 P127)
  - Peter, next prompt: "Your last hypothesis, that c_AM might depend on wind speed is intriguing and significant if it is correct." (1021_1556 P128). What was new to him was the hypothesis, not the fall.
- **Confidence:** medium. It is A only if the matched-wind floor and the `c_AM` interpretation are credited under K53, K76 and K78. If the idea is read as including them, it becomes A+ (floor) or B (interpretation).

## K61 — On the SST × wind grid, the MODIS estimate is largest in the warmest water and generally falls with wind speed
- **Category:** A
- **Peter asked:** after seeing the AMSR-E SST × wind map, "Will we also need a similar figure for MODIS?" (1030_2136 P27). He had already said the R2019 MODIS error grows with SST (1001_1658 P20).
- **The assistant pointed to:** the MODIS panel on the same bins: highest, about 0.35–0.40 °C, above about 28 °C, lowest between 5 and 20 °C, falling only weakly with wind, and supporting "the reference-SST mechanism that §8 already proposes" (1030_2136 P27).
- **Why this category:** this is exactly the result Peter predicted a month earlier from how the retrieval is built, and it is the plain reading of the panel he asked for. The processing was trivial: an instrument option added to an existing map script. The mechanism it supports was already in the paper. Peter's reply turns straight to layout and the buoy panel, without treating the MODIS pattern as new.
- **Evidence:**
  - Peter: "There is another issue that might come into play: the R2019 MODIS values have a larger sigma compared with in situ values as SST increases. This is due to the construction of the retrieval algorithm." (1001_1658 P20)
  - Assistant: "On the same bins, σ_MODIS depends mostly on SST:" and "They directly support the reference-SST mechanism that §8 already proposes for MODIS." (1030_2136 P27)
  - Peter, next prompt: "I'm guessing, given earlier line drawings, that the buoy panel does not show a clear picture as the satellite panels do." (1030_2136 P28)
- **Confidence:** high.

## K62 — The MODIS estimate rises from nadir toward both swath edges between 40°S and 40°N, and the shape survives 10 km averaging
- **Category:** A
- **Peter asked:** for an across-track σ plot like the bias plot ("Previous Ask 3: Generate a similar plot for sigma", 1009_2020 P4). He then asked for L2eqa MODIS and 1 km versions (P5, P6) and for Appendix A by latitude band (1021_1556 P75).
- **The assistant pointed to:** "σ_MODIS is a symmetric U" in the requested figure (1009_2020 P4). It later showed that the U is the same for L2eqa and 1 km MODIS (P5, P6), that it survives in complete cloud-free 9×9 blocks (⚙ event after P12, 2026-10-11 20:47 EDT), and that in latitude bands it is clear only between 40°S and 40°N (1021_1556 P75).
- **Why this category:** the U is the plain feature of the σ panel Peter asked for, and Peter, not the assistant, saw what made it significant: that the shape survives L2eqa averaging. The 40° restriction is plain in the latitude-band figure Peter chose. The assistant's reading of it was a correction of its own "at all latitudes" wording, not a feature he would have missed. The complete-block check was real work the assistant designed: it reasoned that stage 2 already makes every matchup clear at 10 km, so the open question was cloud at 1 km, and it joined the raw 9×9 blocks to test it. But that check confirmed the result rather than fixing or removing anything, and Peter kept it as a diagnostic, so it does not by itself make this A+.
- **Evidence:**
  - Assistant: "**σ_MODIS is a symmetric U**, 0.24 °C near nadir rising to 0.37 °C at the swath edges." (1009_2020 P4)
  - Peter: "What is new here is that the average over L2eqa cells has this shape. If Kilpatrick commented on the L2 variance as function of scan angle, tha applies to the L2 data, not to the L2eqa values." (1009_2020 P12)
  - Assistant: "the nadir minimum and the rise towards the swath edges in σ_MODIS are clear in the three bands between 40°S and 40°N. Poleward of 40° the rise is weak and the profiles are noisy." (1021_1556 P75)
- **Confidence:** medium. A reader who counts the cloud-confound check (1009_2020 P11 proposal, P12 run) as "complex processing sorted out" would put this at A+.

K52: A · K61: A · K62: A
