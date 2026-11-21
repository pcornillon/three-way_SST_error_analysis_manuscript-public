# Borderline adjudication 6 — `three-way_SST_error_analysis_manuscript` Task #47 run 2

Ideas K58, K59, K60, K64, K70, K83, judged by Peter's 2026-11-16 test (`BRIEF_borderline.md`).
Session keys are `<MMDD>_<HHMM>`, e.g. `1030_2136 P24` is `## P24 · …` in
`SESSIONS/2026-10-30_2136_EDT_cornillon-laptop.md`. Every quotation below was matched by `grep`
against the session log it cites. K58 and K60 are baseline findings that the assistant only
recomputed, and they get a short entry. Most of the reading went into K59 and K70.

## K58 — The AMSR-E estimate is lowest in the tropics and rises poleward to 0.41–0.43 °C beyond 40° in both hemispheres
- **Category:** A
- **Peter asked:** to recompute the three-way σ on latitude bands instead of the orbit regions (1021_1556 P69). The poleward rise itself is in the baseline ("the highest errors are at high latitudes in both hemispheres", per `IDEAS.md` and `common/common_list.csv`).
- **The assistant pointed to:** the 5° zonal profile, with a 0.26–0.27 °C floor in the tropics rising to 0.41–0.43 °C beyond 40° (1021_1556 P69). Later, when Peter asked whether the Gentemann (2014) citation fitted our retrieval version, it checked and found that she used the same RSS v7 data (1030_2136 P5).
- **Why this category:** the finding predates the assistant's work. The assistant recomputed it on the new matchups and binning, and its numbers are the plain reading of the profile Peter asked for. The literature check answered Peter's own question and needed no difficult processing.
- **Evidence:**
  - Assistant: "**σ_AMSR-E:** a floor of 0.26–0.27 between 17.5°S and 22.5°N, rising to 0.41–0.43 poleward of 40°." (1021_1556 P69)
  - Peter: "My only concern here is that Gentemann was using an earlier version of the AMSR-E retrievals--is it clear that the ice problem was not addressed in going from the version she used to the version we used?" (1030_2136 P5)
  - Assistant: "Gentemann (2014) used the same RSS v7 retrievals we do." (1030_2136 P5)
- **Confidence:** high.

## K59 — Solving on a buoy-SST × wind grid shows that cold water, not wind, carries most of the poleward AMSR-E rise
- **Category:** A
- **Peter asked:** to remove the effect of temperature on `σ_AMSR-E` before looking at wind, because he suspected that wind and SST were confounded through latitude (1030_2136 P24). This was a direct test of the wind attribution he had just been reading.
- **The assistant pointed to:** at fixed wind, cold water accounts for nearly all of the rise. It said this reversed the emphasis of the sentence Peter had just approved, and that the cold-water effect is much larger than the radiometer-noise term modelled by Gentemann et al. (2010) (1030_2136 P24).
- **Why this category:** the cold-versus-warm contrast is the main reading of the grid Peter designed the test to produce, and his prompt already doubted the wind attribution. So "the emphasis is backwards" is the answer to his question, not a separate discovery. The processing was routine: an SST × wind binning with N ≥ 1,000 per cell and a night-only check. The comparison with the Gentemann noise term reuses arithmetic the assistant had already given Peter one prompt earlier, in answer to his citation question (P23). Peter's later reactions show he was reading the figure himself. He said the figure, not the tables, made it clear to him (P27). He reshaped the bins (1103_1429 P39, P42). And he corrected the assistant's "only in warm water" reading, which the figure does not support (1110_1341 P22).
- **Evidence:**
  - Peter: "If we are going to go here we should try to remove the impact of temperature on sigma_{AMSR-E} and then look at the wind speed relationship. I'm guessing that wind speed is correlated with temperature--higher wind speeds at higher latitudes." (1030_2136 P24)
  - Peter: "The figure--a picture is worth a thousand words and, it wasn't until I saw the figure that it was clear to me." (1030_2136 P27)
  - Peter: "I'm not sure that I see this "...whereas at fixed SST it rises steeply with wind speed only in warm water" in Figure 9a? It seems to rise at almost all SSTs?" (1110_1341 P22)
- **Confidence:** medium. The strongest case for B is the assistant's statement that the cold-water effect is "far larger than the radiometer-noise part Gentemann et al. model" (1030_2136 P24). That links the grid to the literature and fed the Discussion's "substantial part of the rise, but probably not all". If that clause is counted as part of K59, a share of the idea goes to the assistant. I read it as a consequence of Peter's own test and of the citation check he requested.

## K60 — The MODIS estimate is largest in the deep tropics, with its maximum in the eastern tropical North Atlantic off West Africa
- **Category:** A
- **Peter asked:** for the latitude-band and seasonal recomputations (1021_1556 P69, P70). The tropical Atlantic maximum and the dust link are in the baseline (`IDEAS.md`).
- **The assistant pointed to:** `σ_MODIS` peaking at 2.5°N (1021_1556 P69), and a tropical maximum that "moves with the season" (P70).
- **Why this category:** the finding is the baseline's, and the assistant regenerated it. Its one addition, the seasonal shift of the maximum, was rejected by Peter, who reworded it because he could not see it in the figure (1030_2136 P12). So the only assistant-specific reading did not survive.
- **Evidence:**
  - Assistant: "**σ_MODIS's tropical maximum moves with the season.** It sits at 2.5°N in DJF (0.358) and at 12.5°N in JJA (0.372)." (1021_1556 P70)
  - Peter: "It suggests that a season-to-season step, which I really don't see. I’ve reworded." (1030_2136 P12)
- **Confidence:** high.

## K64 — The seasonal profiles separate widely in the Northern Hemisphere, in opposite senses for AMSR-E and MODIS, but nearly coincide in the south
- **Category:** A
- **Peter asked:** for the seasonal zonal profiles (1021_1556 P69 ASK #1, answered "Yes" in P70). Peter himself then named the hemispheric contrast and asked for the paragraph to be rewritten around it (1030_2136 P13).
- **The assistant pointed to:** `σ_AMSR-E` being larger in local winter band by band, with one southern example (1021_1556 P70). Later it corrected the band limits in Peter's draft (1030_2136 P12).
- **Why this category:** the north–south contrast is Peter's reading. The assistant's description framed the pattern as local-winter rises in both hemispheres and did not mention the asymmetry. Peter's own pasted draft (P12) already put the MODIS separation "primarily in the Northern Hemisphere", with the opposite sign to AMSR-E. The assistant's band-limit corrections are checks within his idea.
- **Evidence:**
  - Assistant: "**σ_AMSR-E is larger in local winter, band by band.** At 42.5°N it is 0.455 in DJF against 0.346 in JJA. At 32.5°S it is 0.366 in JJA against 0.314 in DJF." (1021_1556 P70)
  - Peter's draft: "In contrast, the winter-summer separation of $\sigma_{\scriptsize\modis}$ is seen primarily in the Northern Hemisphere" (1030_2136 P12)
  - Peter: "Looking more carefully at Fig. 11, what really stands out is the spread betwen winter and summer in the northern hemisphere compare with little to no spread in the southern hemisphere in both AMST-E amd MODIS." (1030_2136 P13)
- **Confidence:** high.

## K70 — Stratified by the spread of the nine 10 km MODIS cells, the buoy estimate rises from 0.15 to 0.43 °C
- **Category:** A
- **Peter asked:** for a histogram of the 3×3 MODIS max−min SST, followed by the three-way analysis binned on it. His stated aim was to separate the point-versus-area contribution from `σ_buoy` (0829_1230 P4). He set the bin edges and asked for deciles as a robustness check (P5).
- **The assistant pointed to:** `σ_buoy` falling to 0.154 °C in the most uniform decile and rising to 0.435 °C in the least uniform. Over the same deciles `σ_AMSR-E` is flat, which it presented as a control, and `σ_MODIS` rises by about half as much as the buoy (0829_1230 P5). In November it reproduced the result with the spread defined as the SD of the nine cells. It did this in answer to Peter's open question about what drives `σ_buoy` (1030_2136 P29).
- **Why this category:** the steep `σ_buoy` rise is the result Peter's request was designed to find. The flat AMSR-E and rising MODIS columns are in the same table he asked for, and Peter was reading them himself. He saw the convexity the assistant had missed (P28), and he called the parallel buoy and MODIS rises "startling" (P35). In November his question already listed representativeness as candidate (b), so the reproduction confirmed his own hypothesis. The assistant did sort out real processing on the way, but none of it decides the result. It found that the histogram's comb was aliasing on the 0.005 °C quantum (D48). It chose to clip globally and then bin (D49). And it was corrected by Peter on the "straight line" reading (P28).
- **Evidence:**
  - Peter: "I'm interested in seeing if we can reduce the contribution of the buoy uncertainty due to the point (buoy) measurement versus the areal (satellite) measurements." (0829_1230 P4)
  - Assistant: "σ_MODIS runs 0.235 → 0.336, roughly half the buoy's excursion." (0829_1230 P5)
  - Peter: "What I see is a startling linear increase in sgma(buoy) and sigma(MODIS) vs dT3x3 so there must be a straightforward explanation for it, one that involves dT3x3." (0829_1230 P35)
- **One B-like element, outside the core finding:** the manuscript's caveat "so the spread is not a pure measure of σ_δ²" came from the assistant's 2026-11-10 review (item D3 in `DOCS/manuscript_review_2026-11-10.md`). The review found that §7.3 reported only the flat AMSR-E and omitted the MODIS rise shown in Appendix B. It linked that rise to the alternative terms Appendix B already lists. This is a link between two parts of the paper that Peter had not made in §7.3, so it could earn the assistant a small idea share for the caveat. It does not change the category of the idea.
- **Confidence:** medium-high.

## K83 — Appendix A solves the three-way system by across-track position in five latitude bands, for three MODIS representations
- **Category:** A
- **Peter asked:** for across-track σ profiles (1009_2020 P4) in L2eqa and 1 km versions (P5, P6). He then proposed them for an appendix (P11), asked for convolved and L2eqa curves (P12) and 1 km curves (P13), and approved latitude bands for the appendix (1021_1556 P75).
- **The assistant pointed to:** the profiles themselves. It suggested the latitude-band layout as a follow-on to Task #53 (1021_1556 P74 ASK #2), which replaced the orbit strata after Peter questioned their value (P69).
- **Why this category:** every structural element of the appendix (the across-track bins, the three MODIS fields, the appendix placement) was specified by Peter. The latitude-band layout followed from the orbit-strata removal, which Peter had already premised. The assistant's processing work in this thread was the complete 9×9-block cloud check, the choice of the 1 km field (D58), and the finding that R6 is the left, not right, half-swath. That work belongs to other ideas (K62 and the swath-side wording), not to this one.
- **Evidence:**
  - Peter: "Also, I would show curves for convolved MODIS and L2eqa MODIS." (1009_2020 P12)
  - Peter: "Although we are thinking of a paper focused on 1km, I would like to see 1 km curves (3-way with AMSR-E and MODIS), let's say dash-dot on each of the panels." (1009_2020 P13)
  - Assistant: "**ASK #2:** Appendix A (across-track σ by region): should I redraw it by latitude band (for example tropical, and poleward of 30° in each hemisphere, day and night pooled), or keep it on the five orbit regions as now defined in its text?" (1021_1556 P74); Peter: "Yes, Appendix A should be by latitude--there it no reason to address the 5 regions." (1021_1556 P75)
- **Confidence:** high.

K58 A · K59 A · K60 A · K64 A · K70 A · K83 A
