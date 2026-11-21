# Borderline adjudication, batch 5 — Task #47 run 2

Ideas: K44, K46, K49, K50, K54, K56, K57. Peter's test as given in `BRIEF_borderline.md`.
All quotations were checked against the session logs named. Four of the seven (K49, K50, K54,
K56) are baseline ideas the assistant reprocessed. They are dealt with briefly, except K56,
where the assistant corrected Peter's reading of the evidence.

## K44 — The bootstrap measures sampling uncertainty only, and for the global values it is negligible next to the shift a correlated AMSR-E–MODIS error would cause
- **Category:** B
- **Peter asked:** to cut the bootstrap material to one sentence saying the intervals are of little value because the AMSR-E–MODIS error correlation dominates (1021_1556 P78, restated in P79). In P82 he proposed bootstrapping the Fig. 3 points, and in P83 he specified the two reference error bars.
- **The assistant pointed to:** in P81, without being asked, it noticed that the "differences between strata larger than about 0.01 °C" clause had been measured on the old orbit strata of 143,000 or more matchups. It bootstrapped the new latitude-band strata, found the clause wrong for the smallest ones (SD up to 0.014 °C), and said so. In P82 it added that a correlated-error shift common to all strata cancels in a between-strata difference, so the bootstrap still matters there.
- **Why this category:** The core distinction and the decision not to report global intervals are Peter's (P78, P79). The Fig. 3 error-bar design is also his: in P83 he overruled the assistant's advice against it. But the qualification now in the idea, that the dominance fails in the smallest stratum below some `r_AM`, came from the assistant's unrequested re-check of a number Peter had not questioned. Peter's next prompt treats it as news ("it seems that this is no longer so obvious") and takes up the between-strata point in P84. That is the "you flag results I may have missed" case. The attributable part is the qualification and the strata caveat, not the headline distinction.
- **Evidence:**
  - "the 0.01 °C figure was measured on the old orbit-position strata, each with at least 143,000 matchups, and the latitude-band strata are much smaller. So I bootstrapped them" — assistant, 1021_1556 P81.
  - "Now, it seems that this is no longer so obvious." — Peter, 1021_1556 P82.
  - "I agree with regard to the shift due to r_{AM} will likely apply to all strata but maybe we should still include bootstrapping in those cases?" — Peter, 1021_1556 P84.
- **Confidence:** medium. A reader who weighs only the headline sentence would call it A: the distinction is Peter's, and the assistant conceded it in P79 ("You're right; I overstated the disagreement").

## K46 — The three-way σ is solved independently in latitude bands (5° in the tropics, 10° poleward), each split into day and night branches
- **Category:** A
- **Peter asked:** to compute the seasonal σ for geographically defined regions, compare them with the orbit-region values, and, if they were close, "chuck the orbital stuff" for zonal plots in 5° bands (1021_1556 P69). In P71 he raised the binning choice himself, including variable bins.
- **The assistant pointed to:** geographic regions reproduce the orbit-region σ to within 0.003 °C, and the day/night split still carries information for AMSR-E (P69). It recommended 5° bins within ±40° and 10° poleward (P71), and kept day and night visible as a caveat (P70).
- **Why this category:** Peter set the hypothesis (the orbit strata reduce to latitude), the remedy (latitude bands) and the binning option the assistant then recommended: his P71 already lists "bins that are finer near the Equator and broader at high latitudes". The 0.003 °C agreement is the plain answer to the comparison he asked for. The day/night difference was already visible in the orbit regions (R1/R5 and R2/R4 are day/night pairs), so Peter would have seen it. The processing (identical rows and solver, a function-name clash fixed) is routine. The high-wind caveat on the daytime branch was carried over from the earlier orbit-strata text (commented-out line in `06_methodology.tex`); I did not trace who first wrote it.
- **Evidence:**
  - "I would do this for the entire dataset to start with and see what it gives, then I would chuck the orbital stuff and concentrate on Fig. 9 and latitude plots for the seasonal stuff." — Peter, 1021_1556 P69.
  - "we need to decide whether to do 5 degree bins, 10 degree bins or bins that are finer near the Equator and broader at high latitudes" — Peter, 1021_1556 P71.
  - "My recommendation is **variable bins: 5° between 40°S and 40°N, and 10° poleward of that.**" — assistant, 1021_1556 P71.
- **Confidence:** high.

## K49 — The iterative-3σ estimates over the whole filtered set are the paper's headline values (AMSR-E 0.317, MODIS 0.270, buoy 0.233 °C)
- **Category:** A
- **Peter asked:** baseline headline. The assistant regenerated it through each matchup-set change. In 0912_0738 P6 Peter asked whether the headline should move to the cleanest regime, and in P10 he said "Yes" to a cost analysis.
- **The assistant pointed to:** in P10, that the clean regime (tropics, night) flips the satellite ordering and removes the domain of other contributions. Its recommendation was to keep the whole-record headline.
- **Why this category:** The idea is the baseline's, and the values are reprocessing. The P10 cost analysis did contain a non-obvious finding (the clean regime is the worst one for MODIS, so it reverses the ordering). That finding helped keep the headline where it already was, but it did not create the idea. If credit is due for it, it belongs with K50 or the anti-correlation idea, not with the headline values.
- **Evidence:**
  - "I'm thinking that the headline sigmas should move from those obtained over the entire dataset to those obtained for the cleanest case?" — Peter, 0912_0738 P6.
  - "**It costs three of the four scientific contributions.** S1's ordering inversion reverses — under B, σ_MODIS > σ_AMSR-E, which is Gentemann's L3 ordering" — assistant, 0912_0738 P10.
- **Confidence:** medium. B is arguable if "argued the headline into staying" counts as a contribution to the idea.

## K50 — The L2 sensor ordering, MODIS below AMSR-E, is the reverse of Gentemann's L3 ordering
- **Category:** A
- **Peter asked:** baseline claim. The regime check came out of his P6 question about a clean-regime headline (0912_0738).
- **The assistant pointed to:** the ordering reverses in the tropics-night regime (0912_0738 P10). In the same reply it noted that the ordering is immune to `c_AM`.
- **Why this category:** The inversion and its explanation are in the baseline, and the current wording is Peter's. The regime flip is a robustness check on the claim, not part of the claim. The `c_AM`-immunity point is a genuine assistant insight, but it is the separate covariance-free-difference idea in `IDEAS.md` (§7.4, "Reading the stratified values"), not K50. Peter's reply (P11, "Ask 1: Yes", to the cloud-edge test) does not treat the flip as new to the ordering claim.
- **Evidence:**
  - "S1's ordering inversion reverses — under B, σ_MODIS > σ_AMSR-E, which is Gentemann's L3 ordering" — assistant, 0912_0738 P10.
- **Confidence:** medium-high.

## K54 — Even with a valid centre cell, the MODIS estimate rises from about 0.27 to 0.37 °C as invalid cells in the 3×3 neighbourhood increase
- **Category:** A
- **Peter asked:** baseline central result (0.29 to 0.38 °C there). The assistant reproduced it on each matchup generation.
- **The assistant pointed to:** that the result survives the changes, plus robustness checks, for example that it is stronger in the tropics-night regime (0912_0738 P11).
- **Why this category:** Reprocessing a baseline result. The within-bin clip, the one piece of non-trivial method, is scored separately as K55.
- **Evidence:**
  - "σ_MODIS still rises from 0.27 to 0.37 °C." — assistant, 1019_1357 P2 (quotation taken from `claude_stage2.csv`; I did not re-open that session).
- **Confidence:** high.

## K56 — The AMSR-E estimate rises much less with nearby cloud than MODIS, and the buoy estimate also rises
- **Category:** B (for the qualification only; the two observations are baseline, A)
- **Peter asked:** in 1103_1429 P134 he said §7.3's claim confused him, and offered his own reading: σ_buoy rises with NaN count because of cloud-contaminated pixels flagged clear.
- **The assistant pointed to:** cloud contamination the mask misses is MODIS-only and goes to σ_MODIS, so it cannot raise σ_buoy. A rise in σ_buoy needs a term common to both satellites, either representativeness or a shared error `c_AM`. So the NaN-count rise is consistent with representativeness but does not isolate it, and the direct evidence is the SST-spread stratification.
- **Why this category:** The AMSR-E and buoy observations are in the baseline, and recomputing them is reprocessing. But the "does not isolate that term" qualification now in §6.4 rests on reasoning that corrected Peter's own mechanism. That is something he had not seen, not a feature of a plot he asked for. The wording itself reached §6.4 later, through review item D28 applied at LOG P879 (`%P879 (review D28)` in `07_results.tex`), and the argument comes from P134.
- **Evidence:**
  - "But my understanding of the rise in sigma_buoy with nan count in the 3x3 square was a result in the increase pixels flagged as clear but really cloud-contaminated." — Peter, 1103_1429 P134.
  - "Cloud contamination that the mask misses is a MODIS-only error. It appears in A − M and M − B but not in A − B, so the three-way solution assigns it to σ_MODIS … It cannot raise σ_buoy." — assistant, 1103_1429 P134.
- **Confidence:** medium. If the idea is scored on the observations rather than the qualification, A.

## K57 — The three estimates are mapped on a 5°×5° grid and shown as Hovmöller plots with latitude-band profiles beside them
- **Category:** A
- **Peter asked:** each design step, in 1030_2136 P2–P16: the 500 and 200 thresholds, the 3° and 4° test grids, 2-month bins, flagging sparse cells, flagging on bootstrap half-width at 0.05 °C, and the profiles beside the Hovmöller rows.
- **The assistant pointed to:** test figures and counts on request. It suggested an absolute rather than a relative half-width cut (P9). It dropped "and near coasts" after testing it (P11), a test Peter had already doubted.
- **Why this category:** Peter specified every design choice and judged each test figure himself. The assistant's bootstrap numbers answer a question he asked (P7 item 4). Its coastal test confirmed his own doubt rather than revealing something new to him (P12: "No, I really don't see enhancement in coastal areas"). The processing is routine plotting. (The idea text says 5° × 5°, and the live §6.5 sentence at `07_results.tex` line 262 does say 5°; the 3° version from that session is now a commented alternative.)
- **Evidence:**
  - "Maybe a better approach would be to the four stacked plots in Fig. 8 but plot the sigma_{AMSR-E} plots of Figs 9 and 10 to the right of the Hovmoller plot for AMSR-E and similarly for MODIS and buoy." — Peter, 1030_2136 P14.
  - "I'm wondering if we, instead of the triangles on all grid elements between 200 and 500, we should put triangles on all cells for which the 95% halfwidth divided by the cells sigma exceeds 10%." — Peter, 1030_2136 P9.
- **Confidence:** high.

K44 B · K46 A · K49 A · K50 A · K54 A · K56 B · K57 A
