# Borderline adjudication 2 — K63, K11, K27

Applied the test in `BRIEF_borderline.md` from the session logs. Every quotation below was
copied from the log entry cited. Session keys follow the brief's form (`0829_1230 P1` is
`## P1` in `SESSIONS/2026-08-29_1230_*.md`).

## K63 — The buoy estimate is largest downstream of where the major western boundary currents separate from the coast
- **Category:** A
- **Peter asked:** He proposed the cause himself (co-anomalous satellite values "could well occur in regions of large spatial gradients") and asked for the fraction and "the latitude and longitude of the matchup" of co-anomalous MODIS/AMSR-E values (0829_1230 P1). Later he asked whether high-latitude SST really is the most spatially variable (1030_2136 P7, item 5).
- **The assistant pointed to:** In 0829_1230 P1 it reported that the buoy-odd hotspots are western-boundary-current fronts (Gulf Stream / Grand Banks, Brazil–Malvinas). In 1030_2136 P7 it gave the latitude-band `σ_buoy` profile and said that by eye the map's buoy maxima sit on the Gulf Stream, Kuroshio, Brazil–Malvinas and Agulhas, proposing a "30°–50° latitude, notably in the western boundary currents" sentence.
- **Why this category:** The location of the hotspots is the direct answer to the lat/lon Peter asked for, and it confirms his own gradient hypothesis. The manuscript sentence rests on the `fig:spatial_sigma`c map, which Peter read himself: he rejected the assistant's proposed wording, said what he saw on the map, and wrote the sentence in Overleaf (1030_2136 P8). The 0829 attribution analysis (robust z-scores, gradient deciles) was real work, but the manuscript claim does not depend on it, so it does not lift this to A+.
- **Evidence:**
  - Peter: "This could well occur in regions of large spatial gradients. (2) Check to see what fraction of the MODIS anamalous values correspond to anamalous AMSR-E values and for those what the latitude and longitude of the matchup is." (0829_1230 P1)
  - Assistant: "The hotspots are without exception western-boundary-current fronts — Grand Banks and the Gulf Stream north wall (peak 17.4 % at 43°N 49°W), Brazil–Malvinas (39°S 55°W)." (0829_1230 P1)
  - Peter: "No. I don't see even of higher values at higher latitudes except in the region of the western boundary currents in the southern hemisphere. ... I rewrote." (1030_2136 P8)
- **Confidence:** medium-high. The band numbers in the idea (0.13, 0.36, 0.34 °C) are the assistant's computation, but they answer Peter's item-5 question and only support his reading.

## K11 — Natural-neighbour interpolation of AMSR-E trades slight smoothing against displacement, at little cost to σ
- **Category:** A+
- **Peter asked:** He raised the regridding objection (0807_1209 P15), found that the three-way analysis had read the nearest-neighbour field (0829_1230 P43), specified the rebuild (0829_1230 P45), asked for an old-versus-new three-way comparison that "should be very close" (0912_0738 P1), and asked for the §5.2 trade-off to be stated, "specifically, the point about the convolved MODIS and AMSR-E covering the same area" (1012_1518 P23).
- **The assistant pointed to:** It designed the comparison on the common rows, separating a change in value from a change in sampling (0912_0738 P1). While diagnosing the coverage loss Peter asked about, it found the longitude-branch defect in the upstream regrid (0912_0738 P2), which led to the `_lonfix` rebuild that the current §5.2 numbers come from. It also raised the displacement cost of nearest-neighbour as the counterweight to smoothing (1012_1518 P22).
- **Why this category:** The measured effect (about 1 % on `σ_AMSR-E`) is the plain output of the comparison Peter asked for, and he predicted its size and direction. The trade-off framing is mainly his: P22 for "true L2 value", P23 for "same area". It is not plain A because a trustworthy number needed processing the assistant sorted out itself: the common-row design, the longitude defect it found and diagnosed, and the reruns on the `_lonfix` and masked matchups. On the other side, Peter, not the assistant, caught the key provenance error: the assistant's 0829_1230 P38 and P41 answers were wrong in turn, and Peter's P43 settled it.
- **Evidence:**
  - Peter: "The bottom line is that we appear to have used the "nearest" version of the regridding of AMSR-E, which was in the mat file ... rather than the "natural" version, which was in the .nc file." (0829_1230 P43)
  - Assistant: "`AMSR_E_lon` and `L2eqaLon` are each stored continuously unwrapped, on **independent branches**, and `regrid_AMSRE_to_L2eqa.m` hands both to one `griddata` call without reconciling them." (0912_0738 P2)
  - Peter: "Need to make it clear what the trade offs we made when going with natural-neighbor versus nearest-neigbor, specifically, the point about the convolved MODIS and AMSR-E covering the same area. Well, this is sort of true, natural-neighbor interpolation sort of moves the data around." (1012_1518 P23)
- **Confidence:** medium. The displacement half of the framing came first from the assistant (1012_1518 P22, "up to several km from the cell centre where the convolved MODIS value sits"), and Peter took it up in P23. That could be read as a B element, but it does not change the overall call.

## K27 — The wind-speed bias figure is drawn before the diurnal-warming cut, so it shows what the cut removes
- **Category:** B
- **Peter asked:** "Yes, write the scripts for figures that have none" (1006_2146 P24, Ask 2). This was a request to reproduce the published figures, not to question what `fig:wind_speed` showed.
- **The assistant pointed to:** When its reproduction of the figure did not match at low wind, it found that the published figure had been drawn after the diurnal-warming cut, so it "does not show the warming the 6 m/s cut removes, although its caption presents it that way". It made a before-cut version and proposed using it (1006_2146 P24). It then explained why the after-cut figure still has low-wind daytime points: 2,071 early-morning survivors (1006_2146 P26).
- **Why this category:** The finding is contrary to what the plot appears to show. The published figure had daytime bias points below 6 m/s, and Peter read them as showing the warming signal. Seeing that they are post-cut survivors took a further cut of the data that he had not asked for. His next prompt shows he had not seen it: he was "confusd" by the low-wind biases and asked "Am I missing anything?" (P26). Finding the defect also needed some processing (matching the published points to the v2 filtered table), but the core is a feature he would likely have missed.
- **Evidence:**
  - Assistant: "**The published figure was drawn after the diurnal-warming cut.** I reproduced its points to two decimals from the v2 filtered table." (1006_2146 P24)
  - Peter: "It seems to me that the plot should show the biases before the cut so that we can see what is cut out. But I'm a bit confusd because the figure currently in the Latex version shows a bias for data with wind speeds < 6 m/s. Am I missing anything?" (1006_2146 P26)
  - Assistant: "So the published figure shows what is left after the cut, not what the cut removed." (1006_2146 P26)
- **Confidence:** high.

K63: A · K11: A+ · K27: B
