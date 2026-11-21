# proposals_2.md — `three-way_SST_error_analysis_manuscript`

**Task #47 run 2, stage-2 adjudication: K11, K18, K31, K42, K43.** Proposals for Peter's call, following `adjudication/BRIEF.md`. All quotations below were checked against the session logs with an exact-string search before being written.

## K11 — Natural-neighbour versus nearest AMSR-E sample, and its effect
- **Proposed:** class i · idea 70/30 · work 30/70
- **Closer:** Claude
- **Why:** The baseline has no natural-versus-nearest discussion. Peter raised the regridding objection (0807_1209 P15) and asked which `griddata` method was best (0829_1230 P37). He then caught, twice, that the matchups used the nearest-neighbour field (P38, and P43 after the assistant had wrongly reversed itself at P41). He also specified and ran the natural-neighbour rebuild, and dictated the same-area point of the trade-off (1012_1518 P23). The assistant's intellectual share is the displacement-versus-smoothing analysis that the manuscript's trade-off sentences carry (0829_1230 P37–P39), plus the common-row comparison design and the measured effect. Its longitude-defect and "screening" findings (0912_0738 P2–P3) are not in the current §3.2 text, so they earn nothing here. Peter's discovery of the wrong field and his dictated framing argue against ChatGPT's 55 % assistant share.
- **Evidence:**
  - "The bottom line is that we appear to have used the "nearest" version of the regridding of AMSR-E" (0829_1230 P43, prompt). ChatGPT's quotation of this passage has curly quotes around ‘nearest’; the log has straight quotes. Otherwise it is verbatim.
  - "It introduces a **positional error proportional to the local SST gradient**" (0829_1230 P39, response).
  - "the point about the convolved MODIS and AMSR-E covering the same area. Well, this is sort of true, natural-neighbor interpolation sort of moves the data around." (1012_1518 P23, prompt).
- **Read:** 0807_1209 P15–P16; 0829_1230 P37–P41, P43, P45–P47; 0912_0738 P1–P4; 1012_1518 P23; current `05_datasets.tex` paragraph; baseline (no natural/nearest text). Claude's quotation (0912_0738 P3) was found where it says.
- **Confidence:** medium. Two things could move it. If the displacement-versus-smoothing trade-off is read as fully anticipated by Peter's P37 question, the split moves toward 80/20. If the never-printed longitude and screening findings are counted, it moves toward ChatGPT.

## K18 — One matchup per satellite cell per orbit
- **Proposed:** class i · idea 40/60 · work 20/80
- **Closer:** ChatGPT
- **Why:** The baseline has one matchup per buoy per orbit, not per satellite cell. Peter's question was about buoy reuse and the "shared weather" reasoning. While checking it, the assistant found that satellite values are reused about 3.5 times, which his request did not anticipate (rule 2). It also proposed the nearest-in-time remedy as an option. Peter then chose that option *against* the assistant's own recommendation to keep all rows, and gave the reason (rule 4). That is real human judgement, so the split is not 35/65, but the defect and the remedy are the assistant's, so it is not 60/40 either. The assistant wrote the code, regenerated the tables and drafted the text.
- **Evidence:**
  - "I have not tested keeping the buoy report nearest in time to the overpass, which is the natural choice." (1103_1429 P46, response).
  - "**My recommendation:** keep all rows and use the orbit bootstrap." (1103_1429 P47, response).
  - "I would prefer one row per satellite cell. I understand that it means regenerating everything but it is a lot cleaner." (1103_1429 P48, prompt). Both models quote this, and it is verbatim.
- **Read:** 1103_1429 P45–P48, P51, P53; current `06_methodology.tex` §5.1 paragraph; baseline contribution "Buoy-iterated matchup".
- **Confidence:** medium-high. Only a reading that weights Peter's override more heavily would change it, toward 50/50.

## K31 — Sensor-error covariance shifts sensor and buoy estimates oppositely
- **Proposed:** class i · idea 70/30 · work 25/75
- **Closer:** Claude
- **Why:** The *direction* is in the baseline: the cross-correlation biases "both satellite σ values low and the buoy σ high", and it "appears in the third equation … with the opposite sign". That part is 100/0. The anchor sentence, however, introduces `eq:tc_bias`, the exact identity: one `c_AM` subtracted from both sensors and added to the buoy. The assistant derived that identity unprompted, first in 0806_1502 P6 and again in 0806_1145 P3, and turned a simulation result into algebra. Peter later chose to put the identity in Methods, with the covariance and representativeness terms kept (1006_2146 P9). The identity is short, but it reorganised how the paper argues the point. It is the basis of the upper bounds, and the paper now reads the simulation as confirming the algebra. That is more than a "small derivation", so class i, not p.
- **Evidence:**
  - "**Correlated satellite error moves both σ the same way.** With cov(A,M) = c > 0 the" (0806_1502 P6, response). The quotation ends at a line break in the log; the next line begins "solution returns σ_A² − c, σ_M² − c and σ_B² + c."
  - "one scalar sliding all three, down-down-up." (0806_1145 P3, response). This is Claude's quotation, verbatim. ChatGPT's quotation "σ̂_A² = σ_A² − c, σ̂_M² = σ_M² − c, σ̂_B² = σ_B² + c" is also verbatim in the same entry.
  - "I think that we need to add a section to the paper with the equations for the estimates of the sigmas." (1006_2146 P9, prompt).
- **Read:** 0806_1145 P1–P6; 0806_1502 P6; 1006_2146 P3–P5, P9; 0824_1617 P12; current `06_methodology.tex` at `eq:tc_bias`; baseline §6.6 and §7.5 wording.
- **Confidence:** medium. If Peter regards the identity as a one-line restatement of what the baseline already said in words, it becomes class p at about 90/10, which is closer to ChatGPT.

## K42 — Monte Carlo correlated-error simulation; biases depend on sigma ratios
- **Proposed:** class p · idea 85/15 · work 40/60
- **Closer:** ChatGPT
- **Why:** The simulation is in the baseline: N = 2×10⁵, `r_AM` from 0 to 1, inputs 0.40 / 0.30 / 0.25, and the 8 / 14 / 18 % biases. So most of the idea is the humans'. The ratio clause is the assistant's. Peter asked only where the σ_true values came from (0824_1617 P19), and the assistant added, unasked, the substitution showing that the fractional biases depend only on the σ ratios. That is a one-line derivation that changed no value or conclusion, so the class is p. It still earns a little idea credit under rule 2 (reason for idea_c > 0 with class p). Other assistant work was checks and small corrections, for example replacing the baseline's "σ_buoy inflates by ~1.5" sentence after Peter's question (1021_1556 P64–P65). Two-sided extension is K43, not here. Claude's class i with 30 % overstates a clause that justifies the choice of inputs.
- **Evidence:**
  - "We don't say where $(\sigma_{\scriptsize\amsre}^{\text{true}})$" (0824_1617 P19, prompt).
  - "and correspondingly for the other two, so the fractional biases depend on the **ratios** of the three input σ, not on their absolute scale." (0824_1617 P19, response). Both models' quotations are substrings of this line and are verbatim.
- **Read:** 0806_1145 P1–P6; 0824_1617 P12, P19–P20; 1021_1556 P63–P68; baseline §6.6 and §7.5; current §5.5 paragraph.
- **Confidence:** medium. If the ratio clause is counted as the idea's defining half, both its name and Peter's view, it becomes class i at about 70/30, which is Claude's score.

## K43 — Two-sided simulation: negative correlation reverses the shifts
- **Proposed:** class p · idea 90/10 · work 15/85
- **Closer:** ChatGPT
- **Why:** Peter raised the negative sign: "can't the correlation be negative?" (1103_1429 P78). He then asked directly whether §5.5 survives without assuming `c_AM` > 0 (P81). The assistant's answer was to extend the sweep to negative `r_AM`. That follows directly from his question (rule 3), and the reversal itself follows from `eq:tc_bias`. The assistant designed and ran the extension, which keeps the positive half's random streams identical, and wrote the text and numbers. Peter cut the paragraph down (P109–P110). The 10 % covers the assistant's specific two-sided redesign (reason for idea_c > 0 with class p). Claude's 50/50 class i gives the assistant an idea that Peter's two questions had already determined.
- **Evidence:**
  - "If the MODIS error is anti-correlated with the AMSR-E error, can't the correlation be negative?" (1103_1429 P78, prompt).
  - "Does any of 5.5. Correlated-error sensitivity simulation survive this or do the results all depend on cAM>0?" (1103_1429 P81, prompt).
  - "extend the sweep to negative r_AM and redraw the figure." (1103_1429 P81, response). This is Claude's quotation, verbatim. ChatGPT recorded no quotation.
- **Read:** 1103_1429 P78–P83, P109–P110; 1110_1341 P35 (opening only: B22 concerns the figure's error bars, not the reversal); current §5.5 "the shifts reverse" sentence.
- **Confidence:** medium-high. Only a reading that the two-sided design was a non-obvious methodological choice, rather than the direct answer to P81, would raise the assistant's share.

K11 i, K18 i, K31 i, K42 p, K43 p.
Closer: Claude on K11 and K31; ChatGPT on K18, K42 and K43.
