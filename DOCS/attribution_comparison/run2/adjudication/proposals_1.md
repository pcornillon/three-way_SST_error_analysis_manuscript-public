# proposals_1.md — Task #47 run 2 adjudication, K01 K02 K15 K17 K28

## K01 — L2 swath analysis rather than gridded L3 composites
- **Proposed:** class p · idea 100/0 · work 75/25 (analysis h, drafting h, revision b)
- **Closer:** neither (ChatGPT on class, Claude on work)
- **Why:** The idea is in the baseline ("the analysis is conducted on the original {\Ltwo} swath grid"), so idea 100/0. Peter raised every problem with the L2 wording (1012_1518 P17, P18, P20). In P20 the assistant added more than wording: it named the specific reviewer objection (by GHRSST levels this is L3U, not L2) and supplied the defence, that the L2eqa grid is fixed to the swath, keeps swath geometry and combines no overpasses. Peter approved that defence at P22 ("Ask 3: Yes for both"), and it is now the §5.2 sentence "It is in this sense that the analysis is described as {\Ltwo}" and the §1 phrase "without remapping to an Earth-fixed grid". This is a small correction inside the humans' idea that changed no headline value, so p, not E. ChatGPT's work 35/65 is too high for an idea whose analysis was done before the logs began.
- **Evidence:**
  - "The problem is that our analysis is not conducted on the original grid but on AMSR-E regridded from the original grid to L2eqa grid." 1012_1518 P18, prompt
  - "The specific objection to expect: by GHRSST's own definitions this is L3U, not L2." 1012_1518 P20, response
  - "The grid moves with the swath." 1012_1518 P20, response
- **Read:** 1012_1518 P17–P22; 1110_1341 P48, P49. Checked the baseline, and the current `01_introduction.tex` and `05_datasets.tex`.
- **Confidence:** medium. If the swath-geometry justification counts as intellectual content (a reframing that defends the central claim), the class could be i with idea 95/5. Read as wording alone, it is E.

## K02 — Error dependence on conditions, resolvable matchup by matchup at L2
- **Proposed:** class i · idea 70/30 · work 30/70 (analysis -, drafting c, revision b)
- **Closer:** Claude
- **Why:** The fourth Introduction issue ("Fourth, a single global σ … conceals the dependence of the errors on the conditions") is not in the baseline. The manuscript's own tag says so: "%P871 (S1): … the Fourth issue is new". The assistant proposed it as structural item S1 of the Task #70 review, in a background-event turn after 1110_1341 P31. Peter reshaped it in P32 so that the four issues are parallel. The clause tying condition dependence to resolution "matchup by matchup" on the L2 swath was the assistant's addition at 1103_1429 P12, flagged there as new wording. The substance behind the framing (stratifying by wind, latitude, season, SST and orbit position) was Peter's direction throughout, for example 0807_1209 P10. That is why the split is mostly human. The assistant originated the framing that organises the paper, so the class is i. ChatGPT's 100/0 treats a new §1 framing as baseline, which the source tag contradicts.
- **Evidence:**
  - "I propose adding a fourth aim and a short roadmap at the end of §1." `SESSIONS/2026-11-10_1341_EST_cornillon-laptop.md`, ⚙ Background event 2026-11-10 21:12 EST (after P31), response
  - "As presented, there seems to be a lack of parallelism in the fix--the new items being treated as less important." 1110_1341 P32, prompt
  - "One clause is added: "on the L2 swath this can be measured matchup by matchup". It ties the result to the paper's L2 argument." 1103_1429 P12, response
- **Read:** 1103_1429 P12, P13; 1110_1341 P31, P32 and the background events between them; 0807_1209 P10. Checked the baseline Introduction and the current `01_introduction.tex`.
- **Confidence:** medium. If adding an Introduction issue counts as organisation, the class would be E. But the definitions list "a framing that organises the paper" as an idea.

## K15 — 1 km versus 10 km MODIS-minus-buoy spread
- **Proposed:** class i · idea 60/40 · work 25/75 (analysis c, drafting c, revision b)
- **Closer:** Claude
- **Why:** Peter built the 1 km fields into the matchups (0829_1230 P45) and asked for the 1 km comparison (0912_0738 P2). When the L2eqa curves were not much lower than the 1 km curves, he asked why, because he had expected otherwise (1009_2020 P8). The assistant supplied the interpretation now in §4: the pixel errors are not independent, so averaging removes only the uncorrelated part, and what survives is error shared over at least 10 km, plausibly atmospheric. Rule 2 credits an unanticipated finding to the assistant, and rule 3 gives a "why does this look wrong?" question only partial credit. Peter then made the interpretation his §4 point (1021_1556 P30) and chose the statistic (P32, P33). The assistant computed every number, including the median pixel count. ChatGPT's p with 100/0 overlooks that the explanation was the opposite of Peter's stated expectation.
- **Evidence:**
  - "I expected that the L2eqa curves to be substantially lower than the 1km curves especially near nadir where up to 100 pixels are being averaged?" 1009_2020 P8, prompt
  - "You have the averaging right; what doesn't hold is the assumption that each 1 km pixel's error is independent of its neighbours'." 1009_2020 P8, response
  - "the sigma of the L2eqa MODIS values is much larger than the sigma of 1km MODIS quoted in the literaure over 100 because a significant component of the 1 km MODIS sigma is due to the amospherre" 1021_1556 P30, prompt
- **Read:** 0829_1230 P45; 0909_0249 P6; 0912_0738 P2, P3 (searched, not read in full); 1009_2020 P8–P10; 1021_1556 P30–P34. Checked the current `04_background.tex`.
- **Confidence:** medium-high. It would drop to p if an earlier prompt shows Peter stating the correlated-error explanation before 1009_2020 P8. The 0912_0738 responses already estimated "~0.10 °C of uncorrelated single-pixel MODIS noise", which is the assistant's again.

## K17 — Buoy-iterated nearest-cell matchups within 25 km and 3 h
- **Proposed:** class E · idea 100/0 · work 90/10 (analysis h, drafting h, revision b)
- **Closer:** Claude
- **Why:** The construction is in the baseline almost word for word: "iterating over the in-situ archive", 25 km, ±3 h, k-d tree, haversine check. In the logs the assistant only reworded it. It removed the sentences Peter asked to drop (1021_1556 P36, P37). It explained why "at most one matchup per orbit" invited Peter's misreading and drafted a clearer sentence, which he approved (P38, P39). Peter's own correction to "L2eqa" followed (1103_1429 P73). The satellite-cell and per-buoy duplicate findings in 1103_1429 P46 and P58 are K18 and K19, not this idea, so they do not lift K17 to p. ChatGPT's analysis code `c` and work 55/45 have no computation behind them for this idea.
- **Evidence:**
  - "This passage says that there will only be one matchup orbit per buoy ob and then says that about .4% of the matchups consist of one buoy with two or more orbits?" 1021_1556 P38, prompt
  - "I have not made this edit, because it changes the sentence's structure." 1021_1556 P38, response
  - "I think that it should be L2eqa in this sentence" 1103_1429 P73, prompt
- **Read:** 1021_1556 P36–P39; 1103_1429 P46, P58, P73. Checked the baseline §6.1 against the current `06_methodology.tex`.
- **Confidence:** high, if K18 and K19 are scored separately as the common list intends.

## K28 — Three-way error model, solution and estimate notation
- **Proposed:** class p · idea 100/0 · work 50/50 (analysis -, drafting b, revision b)
- **Closer:** ChatGPT (class); both are equally far from the work split
- **Why:** The model and solution are in the baseline, and the notation choices are Peter's: covariance terms in the equation (0807_1209 P34), "estimated" for "recovered" (1103_1429 P102, D91), consistent source letters (P95–P99), hats on estimates (1110_1341 P49, D93). The assistant made one substantive addition in P34. It pointed out that the bounds also require `c_AB = c_MB = 0`, an assumption the manuscript had not stated. That disclosure is now in §5.3 ("it is the assumption on which the bounds of Section … rest, and it is not tested here"). This is a small check within the humans' idea that changed no headline value, so p rather than E. The assistant drafted most of the equation edits on Peter's direction. The covariance-shift result (`σ̂² = σ² − c_AM`) belongs to K31, not here.
- **Evidence:**
  - "Do you think that the Eq. 7 should show the correlation terms and then say that we assume they are zero although we come back to that later." 0807_1209 P34, prompt
  - "Right now that assumption appears nowhere in the manuscript — a referee who notices it has caught something the paper never told them." 0807_1209 P34, response
  - "why not replace recovered with estimated everywhere?" 1103_1429 P102, prompt
- **Read:** 0807_1209 P26, P32, P34 (full), P36; 1103_1429 P86, P95, P96, P98–P102, P104, P105 (prompts only); 1110_1341 P49. Checked `DECISIONS.md` D90–D93 and the current §5.3.
- **Confidence:** medium. If the `c_AB`/`c_MB` disclosure is judged wording, the class is E. The work split is soft: I did not read the responses to P95–P105, and in those turns Peter dictated much of the text.

K01 p · K02 i · K15 i · K17 E · K28 p
Claude closer on K02, K15, K17; ChatGPT on K28 (class); neither on K01.
