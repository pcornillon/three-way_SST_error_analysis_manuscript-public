# Adjudication proposals, batch 4: K72, K73, K79, K80, K84

## K72 — Moored buoys below drifters in every spread decile
- **Proposed:** class i · idea 35/65 · work 10/90
- **Closer:** neither (ChatGPT on the idea split, Claude on the work split)
- **Why:** The platform contrast was first raised by the assistant. In 1030_2136 P29 Peter asked what sets `σ_buoy` and offered three candidate sources (retrieval, footprint size, atmosphere), none of which was platform; the assistant split by platform on its own initiative. In 1103_1429 P148 Peter turned that contrast into a message: buoys differ, but representativeness makes the difference hard to sort out. The assistant then ran the platform-by-spread-decile cross-tabulation, which produced the "every decile" result, and drafted ¶3 of §7.3. The closing caveat ("cannot be established from these data") restates Peter's framing. The decile result is new intellectual content found by the assistant, so the class is i. Peter's framing earns a real share of the idea split, more than Claude's 10.
- **Evidence:**
  - `1030_2136 P30` (response): "Moored buoys, all in water warmer than about 20 °C (288,115 matchups): σ_buoy = 0.116 °C."
  - `1103_1429 P148` (prompt): "That different buoys, even those useed for this study have different values but, because the true values are overwhelmed by the representativeness problem it's tough to sort them out."
  - `1103_1429 P148` (response): "Moored buoys stay well below drifters in every decile."
- **Read:** 1030_2136 P29–P32; 1103_1429 P148–P151; a grep for "moored" across all session logs, to check that Peter had not raised the platform contrast earlier. He had not. In 1001_1658 P19 the assistant had listed "buoy platform" as a stratification still to run.
- **Note on the models:** Claude's quotation is verbatim. It sits under the `## P30` heading because the P29 response runs on past that heading, so the citation is correct as given. ChatGPT gives no quotation.
- **Confidence:** medium. If Peter mentioned platform in a prompt the grep missed (for example as "TAO" or "mooring"), the idea split would move toward 50/50.

## K73 — Only relative change of the two sensor estimates is covariance-free
- **Proposed:** class i · idea 30/70 · work 15/85
- **Closer:** Claude
- **Why:** Peter raised the general concern twice: that a varying `c_AM` contaminates stratum-to-stratum comparisons (0807_1209 P12), and that the paper was "ignoring the possible correlation" when reading relative movements (1103_1429 P164). The positive result is the assistant's: `c_AM` cancels from the difference of the two satellite estimates, so their relative change is free of it. It first appears unprompted in 0912_0738 P10, is derived again in 1103_1429 P164, and is used in 1110_1341 P7 to correct Peter, whose prompt asserted the opposite. The assistant drafted the paragraph. Peter's share is the concern and the presentation: no sum or difference written out, Appendix C dropped. ChatGPT's 55/45 credits Peter with a conclusion he had the wrong way round.
- **Evidence:**
  - `0912_0738 P10` (response): "the satellite ordering is **exactly immune to c**. Since c enters both satellite variances identically, σ_A² − σ_M² = σ̂_A² − σ̂_M² regardless of its value"
  - `1110_1341 P7` (prompt): "more importantly, we can't argue that a differential change between them is real or due to c_AM."
  - `1110_1341 P7` (response): "a differential change is the one thing `c_AM` **cannot** produce."
- **Read:** 0806_1502 P4–P8 (these entries carry no verbatim prompts); 0807_1209 P12; 0912_0738 P9–P10; 1103_1429 P155–P169 (prompts), plus the P155 and P164 responses; 1110_1341 P1–P8 (prompts), plus the P7 and P8 responses.
- **Note on the models:** both models' quotations are verbatim at the cited prompts. ChatGPT's quotation (0807_1209 P12) is the assistant agreeing with Peter's concern. It is not the covariance-free result itself.
- **Confidence:** medium-high. The idea split depends on how much the anchor sentence's first half, "the change in either estimate alone cannot be attributed to its sensor", counts as part of K73. That half is closer to Peter's concern. Counting it fully would give about 40/60.

## K79 — Reference-SST amplification of atmospheric error raises tropical MODIS estimate
- **Proposed:** class p · idea 90/10 · work 30/70
- **Closer:** Claude
- **Why:** The mechanism is Peter's, and so is its correction. On 2026-08-06 he proposed that the reference-SST term multiplies brightness-temperature error and so raises `σ_MODIS` in the tropics. He then withdrew the detector-noise version himself, because the σ values are from 10 km averages, and put atmospheric corruption, possibly shared with AMSR-E, in its place. The assistant made a small correction to the form of the term: in NLSST the multiplier acts on the split-window difference (T11 − T12), not on T11 alone. It also noted that the SST × wind panel for MODIS, which Peter had asked about in 1030_2136 P27, supports the mechanism. Both are a check and a small correction inside Peter's idea, so the class is p, not i. ChatGPT credits the assistant with restating the atmospheric version, but that version came from Peter.
- **Evidence:**
  - Peter's original wording is not in the curated log, because 0806_1502 entries have no `### Prompt`. It is in the Stop-hook transcript **~/Dropbox/claude/transcripts/ea6b7287-572c-4ba0-a504-6ded4f08e3cb.md** (session `ea6b7287`), in Peter's message: "I think that th reference term is still a problem, but not due to instrument noise but rather to atmospheric corruption, which might, in fact, be correlated with AMSR-E atmospheric retrieval issues."
  - `0806_1502 P6` (log entry): "**ASK 2 — Peter corrected the mechanism.**"
  - `1030_2136 P27` (response): "They directly support the reference-SST mechanism that §8 already proposes for MODIS."
- **Read:** 0806_1502 P4–P6; the session-`ea6b7287` transcript (Peter's two messages and the assistant's NLSST ASK); **ISSUE_ANALYSES/geo_temporal_sigma_analysis/NOTES_for_appendix.md**, "Peter's reading of the scatter"; 1001_1658 P19–P20; 1030_2136 P22–P28 (prompts) and the P27 response; a grep for "reference-SST" in 1030_2136, 1103_1429 and 1110_1341.
- **Note on the models:** ChatGPT's quotation is verbatim at 0806_1502 P6. It is the assistant's write-up of Peter's correction, not an assistant contribution. Claude's quotation (1001_1658 P20) is verbatim and is Peter's prompt.
- **Confidence:** high on class and idea split; medium on the work split. Who drafted the final §7.5.2 sentences was not traced prompt by prompt.

## K80 — Cold-water loss of 6.9 GHz sensitivity explains much AMSR-E rise
- **Proposed:** class i · idea 45/55 · work 20/80
- **Closer:** Claude (narrowly)
- **Why:** A generic cold-water explanation is in the baseline: "consistent with the known increase in microwave retrieval error in cold-water and proximity-to-ice regimes". The assistant itself later said the cause rested on mechanisms "already in the paper". The new content is the quantitative verdict: about 0.1 K of radiometer noise maps into a warm-to-cold error ratio of 1.4 (Gentemann et al. 2010), against an observed 1.5–1.7 at fixed wind, so the sensitivity loss accounts for "a substantial part ... probably not all". The assistant found that verdict, chose the ratio comparison, and with it withdrew its own earlier "far larger" claim. Peter chose and supplied the Gentemann source (P22–P23) and proposed removing the temperature effect before looking at wind (P24), the control that makes the fixed-wind comparison possible. ChatGPT's 25/75 overlooks the baseline and Peter's control; Claude's 60/40 slightly under-credits the verdict.
- **Evidence:**
  - `1030_2136 P13` (response): "So, apart from the wind and SST numbers above, nearly all the reasoning relies on mechanisms already in the paper."
  - `1030_2136 P24` (prompt): "If we are going to go here we should try to remove the impact of temperature on sigma_{AMSR-E} and then look at the wind speed relationship."
  - `1030_2136 P27` (response): "So the loss of sensitivity can account for a substantial part of the rise, though probably not all of it."
- **Read:** the baseline (the cold-water sentence in the spatial-σ paragraph); 1030_2136 P3, P13 (response), P22–P27, and the P28 prompt; a grep for "6.9 GHz" across August–October logs. It appears only in footprint contexts before 1030_2136.
- **Note on the models:** both models' quotations are verbatim at 1030_2136 P27.
- **Confidence:** medium. If the baseline's "cold-water" clause is read as already naming the sensitivity mechanism, the idea split moves to about 55/45. If it is read as only a regime label, the split moves to about 35/65.

## K84 — Finer MODIS representation moves footprint mismatch from buoy to AMSR-E
- **Proposed:** class i · idea 15/85 · work 10/90
- **Closer:** Claude
- **Why:** Peter asked for the 1 km three-way (0912_0738 P2) and expected that bringing MODIS closer to the buoy's scale would sharpen the comparison. The finding that the footprint-to-point mismatch is instead charged to AMSR-E, the odd one out, is the assistant's. It is anticipated in 0912_0738 P2 ("σ_B … falls only because V_AM rose") and stated explicitly in 0927_1138 P14, with the 0.018 °C² transfer. Peter's later prompts are questions about the result (0927_1138 P17–P18, 1103_1429 P136), and in 1110_1341 P44 he was still puzzled by the Appendix A wording, so the "both developed the algebra" reading overstates his share. The assistant ran every configuration and drafted the text; Peter's work was review and rewording requests.
- **Evidence:**
  - `0927_1138 P14` (prompt): "The idea here is that the 1 km MODIS is approaching the buoy obs in scale--not quite there but a good bit of the way."
  - `0927_1138 P14` (response): "The buoy/satellite mismatch variance doesn't disappear; it moves from the buoy to AMSR-E."
  - `1110_1341 P44` (prompt): "The discussion of the scale-mismatch is a bit puzzling. I thought that there was no scale correction for MODIS since we are using convolved MODIS, which is at the same scale of AMSR-E and AMSR-E is used as the reference scale."
- **Read:** 0912_0738 P2–P6 (prompts), plus a search of their responses; 0927_1138 P14, P17 and P18 (prompts); 1103_1429 P136–P137 (prompts); 1110_1341 P44–P47 (prompts) and the P46 response.
- **Note on the models:** **ChatGPT's quotation is mis-cited.** "Over four years it **fails at 35 %**" is verbatim, but it is in `0912_0738 P6`, not `0927_1138 P6`; the 1112_2308 session log already records this. It is also about the scale term failing to add in quadrature, not about the transfer to AMSR-E. Claude's quotation is verbatim at 0927_1138 P14.
- **Confidence:** high. A Peter prompt predicting the transfer to AMSR-E would change this. None was found among the prompts read.
