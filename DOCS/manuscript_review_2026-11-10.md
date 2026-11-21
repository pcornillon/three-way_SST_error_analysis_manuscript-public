# Manuscript review — 2026-11-10

**Task #70, `LOG.md` P870.** Introduction through Discussion, plus Appendices A and B. The
Conclusions, the Abstract and the AI-use appendix are out of scope (Task #71 and later).

**How to answer:** by ID — "A5 yes, B7 no, C12 your call". An ID not mentioned is left alone.
Nothing in this file has been applied to the manuscript.

**How it was made:** four reviewers, one per block of sections, read the source (comments,
`\iffalse` blocks and `\superfluous{}` text excluded) and the figure PDFs; the structural
section (S) is mine. Each finding says whether it was checked against its target (VERIFIED) or
only suspected. I re-checked every `must` against the source. Section numbers are the rendered
ones (`main.aux`, 2026-11-10 build).

**Counts:** 11 must, 62 should, 49 optional, plus 7 structural (S1–S7).


## Round 2 — flagged for Peter (2026-11-10, `LOG.md` P871)

Everything editorial in A–C has been applied, and the grammar, terminology and pointer fixes in
D; each edit carries a `%P871` tag in the source with the old wording. The items below were
**not** applied, because each would change a claim, a hedge, a number or the content, or needs
something only you know. Answer by ID as before.

**Peter's calls, 2026-11-10 (`LOG.md` P872), all applied with tag `%P872`:** A12 sentence
removed; A14 noted as pooled over the whole record, each range spanning the two platform types
(re-derived, `ISSUE_ANALYSES/insitu_platform_types/`); A15 softened and cited to Kennedy (2014);
A16 no change (iQuam carries wind speed and direction); A18 hedge added; A21 sentence added on
high-resolution drifters (from 2008, 440 matchups); A7 cited to Bertin & Arnouts (1996);
A5 pointer commented out by Peter, no paragraph in its place. The rest of the list is open.

**Peter's calls on Section 5, 2026-11-11 (`LOG.md` P874), applied with tag `%P874`:** B1 left for
Peter's student (Zenodo DOI). B4: Peter's Overleaf rewording, polished. B5, B16, B19, B20 applied as
proposed, except that B16 says the tails "inflate" rather than "dominate" the variance (they add about
12 % and 29 % to the AMSR-E and MODIS variances, Table 2), B19 says "percentage points" (the shifts
change by 1.1, 1.9 and 2.9 points at r = 0.2), and B20's "displayed" is applied to all three counts
(746, 680, 106 are the cells and bins with N ≥ 200, `run_2026-11-05_text_numbers.txt`). B22: no
change; the statement holds for every instrument (positive r: MODIS and buoy cross at 0.25, AMSR-E at
0.30; negative r: MODIS and buoy at −0.30, AMSR-E at −0.40; `sign_of_cAM/run_2026-11-06_correlated_sim_two_sided.txt`),
so the reviewer misread Figure 4. B25: no change; the sentence is commented out and not in the
build. B27: Figure 3's legend moved to the lower right; the buoy points at clip 1.5–1.9 were hidden
behind it, not off the axis, so the axis was not extended. B31: Peter's sentence, with
"skin-to-bulk" and "cool-skin temperature difference"; Donlon et al. (2002) put the skin layer at
about 500 µm and the sub-skin at its base (p. 354). B23: §5.5 retitled "Correlated-error sensitivity
and sampling uncertainty"; every stated resample count checked against its script and found correct
(global 1000; Figures 3, 5, 6, A1 200; Figure 8 1000); §5.3 corrected from "resampling the matchups"
to "redrawing whole orbits"; "(200 resamples)" added to the Figure A2 caption.

**Peter's calls on Section 6, 2026-11-11 (`LOG.md` P875), applied with tag `%P875`:** C5: the
2005-step sentence deleted. C6: "with a faint seasonal cycle between 0° and 30°N … (Figure 8d)"
dropped (the cycle aligns with a seasonal cycle in the matchup count). C8: the two MODIS
winter/summer statements merged into the first (30–60°N, 0.03–0.08 °C, and 60–80°N within the
sampling uncertainty); the last sentence keeps the AMSR-E statement and the south-of-30°S MODIS
clause. C10, C17 as proposed (C10 rests on the reviewer's colour-map reading, not checked). C11:
"≈ 57 %". C12, C25: "generally". C13, C31: unchanged. C15: "from 0.32 to at most 0.35 °C" (bins 0
to 6 of `run_2026-11-05_all_figures.txt`, 0.317 to 0.351, back to 0.344 at bin 8); the "relatively
insensitive … as expected" clause eliminated, not moved. C20: "than theirs" restored without the
numbers. **C7 held:** in the four-season table of `run_2026-11-05_all_figures.txt` the AMSR-E
spread at 10–25°N is only 0.034–0.042 °C, less than the ≤ 0.056 °C the text calls "nearly
coincide" south of the Equator; the MODIS contraction spans 25–35°N (spread 0.055 and 0.031 °C).
After C5 and C6, Figure 8d and 8j are cited nowhere.
**Follow-up, 2026-11-11 (`LOG.md` P876, tag `%P876`):** C7 applied in the split form ("North of
about 25°N for AMSR-E, and north of about 10°N for MODIS except for a contraction at 25–35°N, …").
Panels a, d, g and j now cited in the sentence introducing Figure 8. S3: 7.5.1 back to Peter's
P871 heading, "Sensor error correlations and their effect on the estimated σ: Figure 5 as a case
study"; it sets on one line.

**Peter's calls on Section 7, D1–D7, 2026-11-11 (`LOG.md` P877), applied with tag `%P877`:** D1:
Peter's sentence, polished ("the $0.16$ °C σ_buoy of the drifting buoys in the most uniform tenth",
"a correlation between the AMSR-E and MODIS errors"); the "this too is an upper estimate" clause
is gone. D2: unchanged. D3: "likely accounts", plus the MODIS rise. D4: "changes by only 0.03 °C".
D5, D6 as proposed (D6's clause reworded to avoid "rise of σ_buoy … raising σ_buoy"). D7: the
mixing sentence dropped. The remaining open D items are shown paragraph by paragraph, in colour,
in `DOCS/round2_D_items/round2_D_items.pdf` (built by `ISSUE_ANALYSES/Python/review_redline.py`);
checks made for it: D19 against Gentemann et al. (2010) p. 5, D26 against Tsamalis and Saunders
(2018) Conclusions (no change needed), D34 against `matchup_rebuild_spec.md` (≈ 82 pixels),
D36 against `across_track_and_averaging_findings.md`, D18 and D25 against the run log and Table 3.

**Peter's calls on the red-line items, 2026-11-11 (`LOG.md` P879), applied with tag `%P879`:** P877
ASK 1 (add back the footprint-variability point to D1): no. D21 and D22: the combined paragraph of
the red-line file. D24: as proposed, with the two bounds put in equation order ("upper and lower
bounds of Equations (7) and (8), the former the largest"). D38, D26: no change. D25: as proposed.
D27: no change; ancillary numbers supporting the discussion need no Results counterpart. D28:
option (a). D9 and D11, both accepted: D11 applied (the repeated `c_AM` sentences cut, with a
pointer back to the first paragraph of §7.4), using D9's "the sensor errors"; the rest of D9 corrected
sentences that D11 removes. D15: "is consistent with the sign". D16: Merchant et al. (2006),
"Saharan dust in nighttime thermal imagery" (RSE 104, 15–30), replaces `merchant2008accuracy` at
both live citations (§7.5.2), and the water-vapour clause becomes its own sentence in Peter's
wording. D18, D19, D12, D13: as proposed. Still open: D14, D30, D31, D33, D34, D36, D37.

**Peter's call on D14, 2026-11-11 (`LOG.md` P880), applied with tag `%P880`:** as proposed, with
"although quite weakly" in place of "though aerosol does not". This was the last main-text item; the
Abstract and Conclusions were then rewritten (Task #71), using S6, C4, D20 and C29. Still open: the
appendix items D30, D31, D33, D34, D36, D37.

**Peter's Figure A1 caption points, 2026-11-12 (`LOG.md` P883), applied with tag `%P883`:** asking
what "latitude adjustment" meant settles D36: deleted. Also "(all but 3)" deleted, and "cool-skin
corrected" spelled out as the skin-to-sub-skin conversion of Equation (1). Still open: D30, D31, D33,
D34, D37.

**Peter's calls on the last appendix items, 2026-11-12 (`LOG.md` P886), applied with tag `%P886`:** D30,
D31, D33: as proposed (D33 with "sensor"). D34: Peter's rewrite of the opening of the second paragraph of
Appendix A (no figure pointer, no numbers read off Figure A1), plus "some 80 pixels of 1 km". D37: no
change; the curves at 15°S–15°N are close but keep their order (pooled σ_AMSR-E 0.270 / 0.276 / 0.278,
σ_buoy 0.147 / 0.135 / 0.131 °C, run `figure_sampling_bars/run_2026-11-12_figA1_colour.txt`). No D
items remain open; B1 is with Peter's student.

### Sections 1–4 (6)

- **A12** — 05_datasets.tex: "while introducing negligible loss of accuracy" and "also improves the accuracy of this regridding"
  Not editorial. Either claim can be fixed only by adding a number (1 km vs 10 km convolution difference, unmeasured), adding a citation, or weakening it to "little cost in accuracy". Peter decides which, or whether to leave it.
- **A14** — 05_datasets.tex: "0.59--0.86 °C for ships and coastal moorings against 0.30--0.41"
  Not editorial, because I cannot confirm what the ranges span: the two platform types, the years, or day/night. The source is not in the repo (the review also lists these numbers as unverified). Peter, or a re-run, must say what the range is over before the wording can be fixed.
- **A15** — 05_datasets.tex: "The larger values reflect platform-specific problems: engine-room intake…"
  Not editorial: the fix adds a citation and softens a causal claim to "consistent with". kennedy2014review is in refs.bib and plausibly covers ship engine-room intakes. I have not checked that it covers coastal-mooring depth or shore proximity. Peter decides whether to cite it and whether to soften "reflect".
- **A16** — 05_datasets.tex: "Each retained report contributes an {\sst} observation, a wind-speed estimate, and…"
  Not editorial: it deletes a factual statement I cannot verify (whether iQuam v2.10 reports carry wind). The paper never uses buoy wind; 06_methodology.tex uses only the AMSR-E RSS wind. Peter decides: drop "a wind-speed estimate", or keep it if iQuam does supply one.
- **A18** — 04_background.tex: "is thus dominated by atmospheric error in clear scenes…"
  Not editorial: the proposed fix "is therefore likely to be dominated" adds a hedge to a claim, and the paper treats hedges as load-bearing. The reviewer's point is that no result shows atmospheric error dominating in clear scenes, and that the 0.38→0.35 °C comparison also reflects a change in buoy representativeness. Peter decides whether to add the hedge.
- **A21** — 05_datasets.tex: high-resolution drifters are listed among iQuam platforms, but their exclusion is never explained, here or in 06_methodology.tex
  Not editorial: it adds content I do not know, namely why they are excluded or whether they fall under platform code 2. Peter supplies the reason, or decides to drop them from the list.

- **A7** — 01_introduction.tex: "Iterative clipping is standard in fields such as astronomical photometry"
  Needs a citation not in `refs.bib`, or softening to "widely used in other fields". Left as it was in the S1 rewrite.
- **A5 (applied, but check)** — 05_datasets.tex, §3.2: the paragraph on MODIS error sources, which grouped water-vapour error under "cloud contamination", was replaced by a pointer to §4 ("The sources of error in {\modis} {\sst} are described in Section~\ref{sec:background}."), as the AMSR-E subsection already does. This removes a paragraph; the old text is in the `%P871 (review A5)` tag if you want it back.

### Section 5 (10)

- **B1** — Zenodo placeholder left as is (red [[CITE]] still renders).
  Not editorial: there is no DOI in refs.bib, and the reviewer's interim wording ("will be made publicly available ... upon publication") changes the data-availability statement. Peter must decide: supply the DOI and bib entry, or approve the interim wording.
- **B4** — "the AMSR-E bias decreases ... on both branches and becomes negative above about 10 m/s" left as is.
  Not editorial: it is a description of Figure 1, and the reviewer's fix adds new numbers read off the figure (within 0.07 °C of zero up to 10 m/s, ≈ −0.2 °C at 12–14 m/s) that appear nowhere in the paper. I did not check the figure. Peter must decide whether the sentence describes the figure correctly and, if it does not, which wording to use.
- **B5** — Applied: removed the stale pointer "returned to in Section~\ref{sec:results_bounds}". I checked: §6.2 says nothing about depth mismatch or stratification.
  Flagged: "sub-footprint" is wrong for a vertical (depth) effect, and the reviewer's replacement ("enters the buoy term δ_j ... and so σ̂_buoy") is a new statement about where the depth-mismatch variance lands in the solution. The paper does not say this anywhere. Peter must decide whether to state where it lands, and what to call it instead of "sub-footprint".
- **B16** — Applied: "the Gaussian error model assumed by the three-way analysis" -> "a Gaussian distribution". This makes the text agree with the live §5.3, whose estimator uses second moments only; only the §5.5 Monte-Carlo is Gaussian.
  Flagged: the reviewer also proposed weakening "indicate" to "suggest" and adding that the tails "dominate the sample variance". The first weakens a claim and the second is a new claim, so I applied neither. Peter must decide whether to soften "indicate".
- **B19** — "round numbers chosen to sit close to the values estimated" and "Little turns on the particular choice" left as is.
  Not editorial: the reviewer reports, from the paper's own ratio formula, that the estimated ratios would give about −9 %, −12.5 % and +15 % at r = 0.2, against the stated 8 / 14 / 18 %. Fixing it means either rerunning the simulation with 0.32/0.27/0.23 or softening the claim. Peter must choose rerun, soften, or leave.
- **B20** — Applied: "five of the displayed band--season strata". I checked: the Fig 8 caption in 07_results.tex says 70°S–60°S JJA and SON (< 200) are not drawn, so the list counts only displayed strata.
  Flagged: I could not confirm what the "746" map cells count (displayed cells with N ≥ 200, or all occupied cells). ISSUE_ANALYSES/buoy_id_iquam/README.md gives "map 421 of 746" without saying. The same question applies to Hovmöller "680" and SST × wind "106". Peter, or a rerun, must confirm before "displayed" is added to those counts.
- **B22** — "smaller than the shift for r_AM ≳ 0.30 or r_AM ≲ −0.40" left as is.
  Not editorial, and only SUSPECTED: the reviewer reads Fig 4 as showing that the threshold depends on the instrument (for AMSR-E at r = 0.3 the ±2 SD bar still exceeds the shift). This needs the plotted values checked. Peter must decide whether to name the instruments once that check is done.
- **B25** — "the more consequential of the standard assumption violations" left as is.
  SUSPECTED and not purely grammar: changing it to "the most consequential" attributes a superlative finding to Yilmaz & Crow (2014), which I cannot confirm without the paper. If they compared only two violations, "more" is correct. Peter must check the paper and decide.
- **B27** — Fig 3 caption left as is.
  Not editorial: the fix is either a figure change (extend the y-axis; the figure file is outside this .tex) or new caption text asserting how the plot treats negative variances ("plotted as zero"). I cannot verify that from the paper. Peter must choose: replot, or approve the caption note after confirming it against the plotting script.
- **B31** — Cool-skin "to the sub-skin reference frame" sentence left as is.
  Not editorial (SUSPECTED physics): the reviewer's addition, that in the absence of diurnal warming the Donlon skin-to-bulk difference is also the skin-to-sub-skin difference, is a new physical statement. Peter must decide whether to state that assumption.

- **B23 (rest)** — 06_methodology.tex: the live bootstrap text is the end of §5.5, whose title ("Correlated-error sensitivity simulation") does not mention it; and the text says 1000 resamples where the figure captions say 200. Which is right, and should §5.5's title name the bootstrap?

### Section 6 (13)

- **C5** — "the well-known step in early 2005" (matchup count, Figure 8j) left as is.
  Not editorial: re-describing the figure, and it needs a citation. What the figure shows, read from hovmoller_profiles.pdf: no distinct step in early 2005. Counts rise gradually over about 2005–2006, mostly at 20–40° in both hemispheres. Decide: reword to "increases over 2005--2006" with a citation for drifter-array completion (September 2005), or delete the sentence.
- **C6** — "faint seasonal cycle between 0° and 30°N in the Hovmöller plot" left as is.
  Not editorial, because it is a judgement read off the figure. In panel 8d the cycle does look faint on the 0–0.6 °C colour scale. In panel 8f, JJA exceeds DJF by 0.10–0.11 °C at 10–25°N, which the same paragraph quotes. Decide: drop "faint", or re-locate it to 10–25°N and point to the numbers below.
- **C7** — "North of about 25°N the seasons separate widely for both sensors" left as is.
  Not editorial, because it changes which latitudes the claim covers. In 8f the MODIS separation is largest at 10–25°N and small at 25–35°N. Decide: move the threshold to 10°N, or give the AMSR-E (25°N) and MODIS latitudes separately.
- **C8** — repeated MODIS winter/summer statement left as is.
  It is near-editorial, but merging the two drops the "35–60°N, 0.07–0.08 °C" figures and depends on how C7 is settled. Decide it together with C7.
- **C10** — "rises with wind speed in warm water, but changes little in cold water" left as is.
  Not editorial: it re-describes Figure 9a, a colour-map reading I did not verify. The reviewer reads a rise at 2–12 °C, with only the coldest rows flat, matching §7.5's "above about 5 °C" wording. Decide whether to adopt that wording.
- **C11** — "≈ 55 %" left as is.
  It is a new number, not in the paper. Figure 5 reads +56 % by day and +59 % at night (my look at the PDF agrees: about 0.307 → 0.478 and 0.303 → 0.481). Decide: "55--60 %", or leave.
- **C12** — "depends little on wind speed below about 11 m s⁻¹" (σ_buoy, Figure 9c) left as is.
  Not editorial: it adds an exception, or a hedge, from a colour-map reading I did not verify. The reviewer reads 0–2 m/s at 10–16 °C as about 0.45 against about 0.33 at 2–4 m/s. Decide: add the exception, soften to "generally", or leave.
- **C13** — flagged (c) · "Buoy errors are largest following separation of…" changed to "$\sigma_{\textrm{buoy}}$ is largest downstream of the separation of…", with a comma added before "where". The interpretive "where the underlying field is most spatially variable---recall that…" clause was left in place.
  Flag (c): moving that clause to §7.3, or cutting it to a pointer, moves interpretation out of Results. That is your call.
- **C15** — the σ_AMSR-E clause "indicating that microwave SST retrieval errors are relatively insensitive … as expected" left as is.
  Not editorial: the fix moves interpretation to §7 and adds the numbers 0.32 → 0.35 °C, which are not currently in the live text. Decide whether to state the rise numerically and move the reading to the Discussion.
- **C17** — the repeated "diurnal-warming exclusion … high-wind subsample" explanation in 6.3 and 6.5 left as is.
  Not editorial: it removes or moves interpretation, and the duplicate is also in 06_methodology.tex. Decide which single place keeps it.
- **C20** — "our $\sigma_{\textrm{buoy}}$ is higher" has no object, because "than theirs" sits in a % comment.
  Grammatically it is editorial, but someone deliberately commented "than theirs" out, and I may not edit existing comments. Decide: restore "than theirs" (optionally with "0.233 against 0.20 °C"), or leave as is.
- **C25** — "smallest south of 40°S and intermediate poleward of 40°N" left as is.
  Adding "generally" is a hedge change. The reviewer reads 60–70°N (≈ 0.19) below 50–60°S (≈ 0.21) in 8e. Decide: add "generally", or leave.
- **C31** — the lenient-count caveat was not restored.
  Not editorial: it adds a caveat that was deliberately removed (P134/P135/P659). Decide whether to restore "An L2eqa cell counts as valid if any of its 1 km pixels holds a good retrieval, so the count is a lenient measure of cloud cover."

### Section 7 and Appendices (31, plus the S3 title)

- **S3** — both §7.5 subsubsection headings retitled as specified, with the old heading kept in the `%P871 (S3)` comment after the closing brace. On reading, 7.5.1 is about **two** things: possible mechanisms for the wind dependence (emissivity for AMSR-E, the hard-to-explain MODIS fall, the buoy rise, mixing), and how a `c_AM` that rises with wind would move all three estimates. Its own opening says it is examined "both because it suggests a plausible scenario for the wind-speed dependence and because it illustrates how the three estimated σ would move together were the errors of the two sensors correlated". The correlation part is a large share but not most of it, so the title leaves the mechanism part out. I kept the author's structure as instructed.
  Decision: is the 7.5.1 title acceptable? A possible alternative that covers both parts: `\subsubsection{Dependence on wind speed and the effect of correlated sensor errors: Figure~\ref{fig:wind_matched} as a case study}`.
- **D1** — this is a sign condition on `c_AM` (the "upper estimate" of the buoy error).
  Decision: should the sentence be made conditional on the sign of `c_AM`? Proposed: "…and, since even the most uniform tenth retains some variability within the footprint, this too is an upper estimate, provided that the error covariance $c_{AM}$ is not negative (Equation~(\ref{eq:tc_bias}))."
- **D2** — a causal claim ("agree with ours because they contain the same representativeness contribution").
  Decision: should the cause be hedged? Proposed: "…are likely to agree with ours in part because they contain a comparable representativeness contribution, rather than because they measure the same instrument error; the error of the buoys themselves is probably substantially smaller, …"
- **D3** — the claim and the added numbers (σ_MODIS rises 0.24→0.33 across the spread deciles, from Appendix B).
  Decision: should the topic sentence be hedged and the MODIS rise be added? Proposed: "This mismatch probably accounts for much of the estimate." and, after "changes by less than $0.04$\,$^{\circ}$C", add ", while $\sigma_{\scriptsize\modis}$ also rises, from $0.24$ to $0.33$\,$^{\circ}$C, so the spread is not a pure measure of $\sigma_{\delta}^{2}$ (Appendix~\ref{sec:app_area_terms})".
- **D4** — a number.
  Decision: should "less than $0.04$" be replaced by the Appendix B value? Proposed: "changes by only $0.03$\,$^{\circ}$C" (Appendix B gives 0.027).
- **D5** — a sign condition on `c_AM`. It claims both method differences "act in the direction" of the observed gap, but the second does so only if `c_AM > 0`.
  Decision: should this be hedged? Proposed: "Two differences of method could act in the direction of the differences…", and "…so an error they share shifts both estimated sensor $\sigma$, lowering them if the correlation is positive, the case that would act in this direction (Section~\ref{sec:methodology_correlated}), whereas…"
- **D6** — about `c_AM`. It has two parts.
  Part 1 changes wording only: does "both" mean the fall of σ_MODIS and the rise of σ_buoy? Proposed: "…would produce both the fall of $\sigma_{\scriptsize\modis}$ and the rise of $\sigma_{\textrm{buoy}}$, lowering…". Part 2 adds new content: should a compositional caveat be added? Proposed, after the `c_AM` sentence: "At fixed buoy {\sst}, however, $\sigma_{\textrm{buoy}}$ depends little on wind speed (Figure~\ref{fig:sst_wind}c), so part of its rise in Figure~\ref{fig:wind_matched} may reflect the colder water in which high winds occur."
- **D7** — a mechanism claim; it is unclear which observation the mixing hypothesis explains.
  Decision: rewrite or delete the mixing sentence? Proposed: "Increased mixing at higher wind speeds … may contribute to the decrease of the {\modis}-minus-buoy standard deviation with wind speed poleward of $40^{\circ}$, but it would act through the point-versus-footprint mismatch in $\sigma_{\textrm{buoy}}$ rather than through $\sigma_{\scriptsize\modis}$." The alternative is to delete it.
- **D9** — math about how `c_AM` enters the solution.
  Decision: should the closing sentences of §7.4 be corrected? Proposed: "…because the estimated variance in each stratum is $\sigma^{2}-c_{AM}$ for either sensor. If $c_{AM}$ itself varies with latitude and season, part of that spread is variation in $c_{AM}$ rather than in the sensor errors. The two cannot be separated with three observing systems, since each estimate contains $c_{AM}$ only in combination with the variances it modifies (Equation~(\ref{eq:tc_bias})), and separating them requires…"
- **D11** — deletes substantive content.
  Decision: should the repeated `c_AM` sentences in the second §7.4 paragraph be cut? Proposed: keep the bootstrap / bounds / spread distinction, end at "…variation of the \emph{estimated} $\sigma$ with position and season", and point back to the first paragraph. This interacts with D9: if D11 is accepted, D9 becomes moot.
- **D12** — a claim (the hemispheric scope of the opposite seasonal variation).
  Decision: restrict the topic sentence to the north? Proposed: "At northern mid and high latitudes $\sigma_{\scriptsize\amsre}$ and $\sigma_{\scriptsize\modis}$ vary oppositely with season (Figures~\ref{fig:hovmoller}c and f)."
- **D13** — a causal attribution.
  Decision: soften "We attribute" and drop "thus"? Proposed: "We suggest that the hemispheric contrast of the seasonal profiles (Section~\ref{sec:results_spatial}) reflects the seasonal cycle of the conditions identified above. The northern oceans, bordered by continents from which cold, dry air flows out over them in winter, see stronger winds, …"
- **D14** — a claim about the error correlation (dust is nearly transparent at 6.9 GHz).
  Decision: restrict the shared part to water vapour? Proposed: "…the water-vapour part of that atmosphere also affects the {\amsre} retrieval, though aerosol does not, so the errors of the two sensors could be correlated."
- **D15** — a causal claim.
  Decision: "accounts for" → "is consistent with"? Proposed: "…and the same wind dependence is consistent with the sign of the day--night difference…"
- **D16** — a citation; it needs the author's knowledge.
  Decision: is `merchant2008accuracy` (Merchant et al. 2008, SEVIRI optimal estimation) the intended dust reference in §7.5.2, in both places? If not, cite `luo2019improving` there as well, or a dedicated dust paper. [[CITE: dust contamination of IR SST]]
- **D18** — it adds a claim ("in both hemispheres", "on both branches alike") that needs checking against Fig. 8. The reviewer also says the MODIS profile is not a clean mirror image.
  Decision: replace the two sentences? Proposed: "$\sigma_{\scriptsize\amsre}$ is smallest in the tropics and rises poleward in both hemispheres (Figure~\ref{fig:hovmoller}b), broadly the reverse of the {\modis} profile; it does so on the daytime and night-time branches alike. The poleward rise is consistent…" Check "alike" against the figure first. The commented-out P669 text shows that "without exception" originally meant every latitude band.
- **D19** — a number that needs the source.
  Decision: add the starting SST of the Gentemann et al. (2010) curve? Proposed: "…as {\sst} falls from [[RESULT: starting SST from Gentemann et al. 2010]] toward $-1$\,$^{\circ}$C…"
- **D21** — a claim plus new content (75×43 km footprint against a 25 km cell).
  Decision: say why representativeness is larger at L2? Proposed: "One is the representativeness contribution discussed below, which is larger here because the convolved footprint, approximately 75\,km$\times$43\,km, is larger than a 25\,km cell." (The footprint size was not verified here.)
- **D22** — deletes content.
  Decision: shorten the second §7.1 paragraph? Proposed: "The higher buoy $\sigma$ in the present study has two likely sources: the representativeness contribution discussed below, and the {\Lthree} area mismatch above, which lowers the {\Lthree} buoy estimate."
- **D24** — it adds the lower bound, together with the sign-free claim "whatever the value of `r_AM`", to the sentence about Table 3.
  Decision: mention both bounds? Proposed: "…together with the lower and upper bounds of Equations~(\ref{eq:tc_lower}) and (\ref{eq:tc_upper}), the latter the largest $\sigma_{\scriptsize\amsre}$ compatible with a non-negative buoy variance, whatever the value of $r_{AM}$."
- **D25** — numbers and a comparison.
  Decision: restate the south-of-35°S comparison against the estimate? Proposed: "South of $35^{\circ}$S their range, $0.5$--$0.6$\,K, lies $0.1$--$0.2$\,K above our estimate of $0.410$\,$^{\circ}$C and mostly above our upper bound of $0.520$\,$^{\circ}$C."
- **D26** — a claim about another paper; it needs Tsamalis and Saunders (2018).
  Decision: change "mainly at southern mid-latitudes"? Proposed, if only the mean is known: "…lie mainly in the southern hemisphere (mean latitude about $25^{\circ}$S; \citealt{tsamalis2022clarifications})…"
- **D27** — provenance of several numbers that appear only in §7, three marked "(not shown)": night mean latitude 0.3°N; day/night latitude match 0.6° and 4°–12°; drifter share 90 %; moored/drifter σ_buoy by decile; SD(M−B) by wind in 20° bands; spread against wind.
  Decision: move these to Results or Appendix B, or name the `ISSUE_ANALYSES` script and run log that produced each (for example as a source comment). [[RESULT: provenance of these numbers]]
- **D28** — the dangling pointer is in `07_results.tex`, which is not one of my files; the alternative fix adds new content to §7.3.
  Decision: either (a) in `07_results.tex` point the NaN-count sentence to `Appendix~\ref{sec:app_area_terms}` in place of `sec:discussion_representativeness` (whoever owns that file), or (b) add to §7.3: "The rise of $\sigma_{\textrm{buoy}}$ with the invalid-cell count (Figure~\ref{fig:cloud_proximity}) is consistent with this term but does not isolate it (Appendix~\ref{sec:app_area_terms})."
- **D29** — S3 replaced the reviewer's alternative headings.
- **D30** — math (an omitted term), in an appendix not covered by the go-ahead.
  Decision: add `σ²_buoy` to the list? Proposed: "An increase of $\hat{\sigma}_{\scriptsize{buoy}}$ therefore requires an increase of $\sigma_{\scriptsize{buoy}}^{2}$, of $\sigma_{\delta_{AB}}^{2}$ or of $c_{AM}$, or a decrease of $c_{\delta_{AM}\delta_{AB}}$."
- **D31** — it changes an assumption caveat.
  Decision: add the near-cloud caveat? Proposed, after "…raises the {\modis} estimate alone": ", although near cloud it is unlikely to be uncorrelated with $\delta_{AM,j}$, and their covariance would add to the {\modis} estimate as well."
- **D33** — it adds mathematical content (the equivalence conditions).
  Decision: make "unaffected" precise? Proposed: "Only if the satellite area terms leave the variances of the differences with the buoy unchanged, that is, $\mathrm{Var}(\delta_{CA}-\delta_{CB}) = \mathrm{Var}(\delta_{CB}) = \mathrm{Var}(\delta_{CM}-\delta_{CB})$, which is equivalent to $\mathrm{Var}(\delta_{CA}) = 2\,\mathrm{Cov}(\delta_{CA},\delta_{CB})$ and $\mathrm{Var}(\delta_{CM}) = 2\,\mathrm{Cov}(\delta_{CM},\delta_{CB})$, does…" If adopted, also change "satellite area terms" to "sensor area terms" (house rule).
- **D34** — a number ("some 80 1 km pixels").
  Decision: is 80 the nadir pixel count of the L2eqa geometry? If yes, keep it, but reword to "some 80 pixels of 1\,km" to avoid "80 1 km". If no: "…even though each \ac{L2eqa} cell averages a median of 54 valid 1\,km pixels (Section~\ref{sec:background})".
- **D36** — I do not know what "latitude adjustment" refers to, so I cannot define it.
  Decision: define "without latitude adjustment" in a clause (what adjustment is meant?) or delete it from the Fig. A1 caption.
- **D37** — a claim in the caption.
  Decision: restrict to bands outside the tropics? Proposed: "…pooled over each band outside $15^{\circ}$S--$15^{\circ}$N, the finer the {\modis} field, …"
- **D38** — a hedge (the upper bound also assumes the buoy error is uncorrelated with the sensor errors).
  Decision: add the condition? Proposed: "…the true value cannot exceed that bound, provided the buoy error is uncorrelated with the sensor errors (Section~\ref{sec:methodology_3way})."


## Structural (S)

### S1 · structure · should
The Introduction's last two paragraphs set out three gaps — clipping, the cloud screen, correlated
errors — and say the study closes them. Most of Results and Discussion is now about something
else: σ by wind speed, latitude, season and buoy SST (§6.3, §6.5, §7.5), the representativeness
term in `σ_buoy` (§7.3) and the cloud-proximity rise of `σ_MODIS` (§6.4). A reader of §1 is not
told any of that is coming.
- Proposed: add a fourth aim, e.g. "and we resolve the three errors by wind speed, latitude,
  season and cloud proximity, which the {\Ltwo} swath allows matchup by matchup", and close §1
  with a one-paragraph roadmap of Sections 2–8.

### S2 · structure · should
§6.5 is titled "Spatial and spatio-temporal structure" but also holds Figure 9 (σ on the buoy-SST
× wind grid), which is neither.
- Proposed: retitle §6.5 "Dependence on location, season and sea surface temperature". (Moving
  Figure 9 to §6.3 is the alternative, but §7.5 reads it in its latitude-and-season part, so it
  sits better where it is.)

### S3 · structure · should
The two §7.5 subsubsection headings are figure pointers — "Three-way sigmas of Figure 5,
Section 6.3" and "Three-way sigmas of Figure 8, Section 6.5". Headings that name figure numbers
are unusual in MDPI papers and read as working notes.
- Proposed: "Wind speed" and "Latitude and season".

### S4 · xref · should
Table 2 is first cited in §3.2 (Datasets), before Table 1 is cited in §5.2. MDPI asks for tables
to be cited in numerical order.
- Proposed: in §3.2, cite the result by section ("Section~\ref{sec:results_global}") instead of
  by table.

### S5 · structure · optional
§4 (Background) has no subsections but carries three labels, `sec:background_modis`,
`sec:background_amsre` and `sec:background_scale`; all render as "Section 4". Harmless, but a
`\ref` to one of them reads as though a subsection existed.
- Proposed: leave, or replace the three with `sec:background`.

### S6 · structure · should — for Task #71
Three pointers from the out-of-scope Conclusions and Abstract no longer land, and the rewrite
should not inherit them: the Conclusions cite MODIS-minus-buoy differences in §6.5 that are now
inside `\iffalse` (C4); the Conclusions cite the match between the cloud-edge `σ_MODIS`
(≈ 0.37 °C, §6.4) and Gentemann's L3 value, which no live text in §6 or §7 states (D20); the
Abstract's brackets assume a positive correlation (C29). Not proposing edits now; listed so #71
starts from them.

### S7 · structure · optional
The paper's central L2 result — `σ_MODIS` rising from ≈ 0.27 to ≈ 0.37 °C with the 3×3
invalid-cell count (§6.4) — has no Discussion subsection since "Nearby cloud" was removed (P823).
§7.1 uses it in passing to explain the L3 `σ_MODIS`. If D20's Gentemann match is to be made
anywhere, §7.1 is the natural place (one sentence).

## Duplicates across reviewers

- **B23 = D8** (bootstrap pointed at §5.4; it is in §5.5). Answer either.
- **C4, D20, C29** are about the Conclusions and Abstract: see S6.


## Sections 1–4 (A)


Note: main.pdf could not be rendered (pdftoppm is not installed), so the rendered-text checks were made against the source with TeX comment semantics applied. Paths are relative to `LATEX/sections/`.

### A1 · grammar · must · VERIFIED
- File: 01_introduction.tex:16–17
- Quote: "not been addressed at {\Ltwo} resolution %{\color{red} or at"
- Problem: The trailing `%` comment swallows the line break, so the PDF reads "…addressed at L2 resolution First, the residual distribution…" with no punctuation between the two sentences.
- Proposed: `not been addressed at {\Ltwo} resolution. %{\color{red} ...}` (add the full stop before the `%`).

### A2 · claim · must · VERIFIED
- File: 01_introduction.tex:19
- Quote: "every cell of the $3\times 3$ \ac{L2eqa} neighbourhood around a matchup to hold a cloud-free"
- Problem: Section 5.2.2 (`sec:methodology_cloud`) says an L2eqa cell counts as valid "if even one of its 1 km pixels holds a good retrieval, so a matchup that passes this screen is not necessarily free of cloud". So "cloud-free" overclaims what the screen requires.
- Proposed: `…requires every cell of the $3\times 3$ \ac{L2eqa} neighbourhood around a matchup to hold a valid {\modis} value.`

### A3 · structure · must · VERIFIED
- File: 05_datasets.tex:36 against 04_background.tex:12
- Quote: "1\,km {\modis} is used directly only in Appendix~\ref{sec:app_across_track}."
- Problem: Section 4 reports "the standard deviation of 1 km MODIS minus buoy is 0.38 °C", which is a direct use of 1 km MODIS, so "only in Appendix A" is false. Appendix A does use the 1 km pixel nearest the buoy (caption of `fig:app_region_sigma_profiles`).
- Proposed: `1\,km {\modis} is used directly only in Section~\ref{sec:background} and Appendix~\ref{sec:app_across_track}.`

### A4 · grammar · must · VERIFIED
- File: 05_datasets.tex:34
- Quote: "The {\amsre} {\rss} wind speed, used for the cool-skin and diurnal-warming filters"
- Problem: Subject–verb disagreement ("wind speed … were"). Also, cool-skin is a correction (Section 5.2.3 `sec:methodology_coolskin`, which uses the AMSR-E RSS v7 wind as `WS`), not a filter.
- Proposed: `The {\amsre} {\rss} wind speed, used for the cool-skin correction and the diurnal-warming exclusion (Sections~\ref{sec:methodology_coolskin} and~\ref{sec:methodology_dw}), was also regridded to the \ac{L2eqa} grid.`

### A5 · structure · should · VERIFIED
- File: 05_datasets.tex:22
- Quote: "these effects are collectively referred to as ``cloud contamination.''"
- Problem: This lumps water-vapour error into "cloud contamination". Section 4 (04_background.tex:12) instead separates "atmospheric" from "misclassification" error, and says the atmospheric error dominates in clear scenes. The two sections contradict each other. The collective term is also never used again in live text: "cloud contamination" occurs elsewhere only in 06_methodology.tex:24, in its ordinary sense. The paragraph also restates error sources that Section 4 covers with citations.
- Proposed: Delete the paragraph and let Section 4 carry the MODIS error sources, as 05_datasets.tex:11 already does for AMSR-E ("described in Section~\ref{sec:background_amsre}"). Or replace it with: `The sources of error in {\modis} {\sst} are described in Section~\ref{sec:background_modis}.`

### A6 · terminology · should · VERIFIED
- File: 01_introduction.tex:10
- Quote: "who reported standard errors of $0.42$\,K for {\amsre} and $0.23$\,K"
- Problem: "Standard error" (the SD of an estimator) is not one of the Section 2 GUM terms. The quantities are error standard deviations. Values are correct against Table 2 (O'Carroll: 0.42, 0.23).
- Proposed: `who reported error standard deviations of $0.42$\,K for {\amsre} and $0.23$\,K for buoy {\sst}…`. Optional: report the published values in $^{\circ}$C (as Table 2 does) rather than K, for consistency.

### A7 · claim · should · SUSPECTED
- File: 01_introduction.tex:17
- Quote: "Iterative clipping is standard in fields such as astronomical photometry but"
- Problem: Unsupported general claim with no citation.
- Proposed: Add a citation, e.g. a sigma-clipping reference from astronomy [[CITE: iterative sigma clipping in astronomical photometry]], or soften to "Iterative clipping is widely used in other fields, such as astronomical photometry, but…" with the citation.

### A8 · clarity · should · VERIFIED
- File: 01_introduction.tex:19
- Quote: "so that the two satellite values represent the same area of ocean"
- Problem: Section 3.2 (05_datasets.tex:33) says natural-neighbour interpolation makes the two values "refer approximately to the same area". The Introduction drops the hedge.
- Proposed: `…so that the two satellite values represent approximately the same area of ocean.`

### A9 · xref · should · VERIFIED
- File: 05_datasets.tex:10
- Quote: "in the \ac{URI} swath archive, https://sst.uri.edu/Aqua/SST\_Orbits/, described in the next section"
- Problem: (a) The archive is described in Subsection 3.2, not "the next section" (Section 4 is Background). (b) The URL is bare text, whereas the iQuam URL (05_datasets.tex:40) uses `\url{}`.
- Proposed: `…in the \ac{URI} swath archive (\url{https://sst.uri.edu/Aqua/SST_Orbits/}), described in Section~\ref{sec:datasets_modis}.`

### A10 · clarity · should · VERIFIED
- File: 05_datasets.tex:10
- Quote: "the leading and trailing scan lines that carry no geolocation and storage at"
- Problem: Reads as if the scan lines carry "no geolocation and [no] storage".
- Proposed: `…and unaltered apart from two changes: the leading and trailing scan lines, which carry no geolocation, are removed, and the values are stored at a resolution of 0.005\,$^{\circ}$C.`

### A11 · clarity · should · VERIFIED
- File: 05_datasets.tex:31
- Quote: "sampled at 10\,km intervals along and across the {\amsre} scan"
- Problem: The preceding sentence says both fields are evaluated at L2eqa cell centres, and the next says the footprint is centred on each L2eqa cell. Read literally, "sampled … along and across the AMSR-E scan" says the convolved field sits on the AMSR-E grid. Presumably it is the footprint model that is discretised at 10 km.
- Proposed: `…with the empirical {\amsre} footprint model of \citet{Boussidi_et_all}, itself discretised at 10\,km intervals along and across the {\amsre} scan.` (Confirm the intended meaning.)

### A12 · claim · should · SUSPECTED
- File: 05_datasets.tex:31
- Quote: "substantially reduces the computational cost of this step while introducing negligible loss of accuracy"
- Problem: "Negligible loss of accuracy" is asserted without a number or a reference. In the same paragraph, "also improves the accuracy of this regridding" is likewise unsupported.
- Proposed: Quantify the loss (e.g. the RMS difference between a 1 km and a 10 km convolution on a test orbit) [[RESULT: 1 km vs L2eqa convolution difference]], cite Boussidi et al. if it is shown there, or soften to "at little cost in accuracy".

### A13 · claim · should · SUSPECTED
- File: 05_datasets.tex:34
- Quote: "The increase is nearly independent of the local {\sst} gradient, rising only in the steepest fifth"
- Problem: A result that no figure or table shows, and the inference drawn from it (smoothing rather than displacement) rests on it.
- Proposed: Add "(not shown)", or cite the supplementary or appendix location.

### A14 · clarity · should · SUSPECTED
- File: 05_datasets.tex:40
- Quote: "is 0.59--0.86\,$^{\circ}$C for ships and coastal moorings against 0.30--0.41"
- Problem: It is not said what the range spans (the two platform types, years, or day/night?). The reader cannot interpret 0.59–0.86.
- Proposed: State the dimension, e.g. `…is 0.59 and 0.86\,$^{\circ}$C for coastal moorings and ships respectively, against 0.30 and 0.41…` (order to be confirmed), or `ranges over the years of the record from…`.

### A15 · claim · should · SUSPECTED
- File: 05_datasets.tex:40
- Quote: "The larger values reflect platform-specific problems: engine-room intake contamination on ships"
- Problem: A causal attribution with no citation. The platform problems are documented in the literature already cited.
- Proposed: `The larger values are consistent with known platform-specific problems \citep{kennedy2014review}: engine-room intake…`

### A16 · claim · should · SUSPECTED
- File: 05_datasets.tex:40
- Quote: "Each retained report contributes an {\sst} observation, a wind-speed estimate, and"
- Problem: The analysis uses AMSR-E RSS wind throughout (06_methodology.tex:72, "We use the {\amsre} \ac{RSS} v7 wind-speed retrieval … as $WS$"). It is unclear whether iQuam reports carry a usable wind speed, and if they do, it is never used.
- Proposed: Drop "a wind-speed estimate," unless the buoy wind is used somewhere.

### A17 · clarity · should · VERIFIED
- File: 04_background.tex:12
- Quote: "Sharper features, such as atmospheric fronts, occupy a small fraction of the ocean. We refer to these as"
- Problem: "these" now attaches to the fronts sentence rather than to the atmospheric-correction and residual-cloud errors. The fronts sentence's purpose (that they are exceptions to the ~100 km scale) is also left implicit.
- Proposed: `…generally of order 100\,km \citep{merchant2019satellite}; sharper features, such as atmospheric fronts, occupy only a small fraction of the ocean. We refer to these two classes as the atmospheric and misclassification errors.` Also: "lie at both ends of the range of scales and in between" → "span the full range of scales".

### A18 · claim · optional · VERIFIED
- File: 04_background.tex:12
- Quote: "is thus dominated by atmospheric error in clear scenes and by misclassification error near cloud"
- Problem: Section 6.4 shows that σ_MODIS rises with the invalid-cell count, which supports the misclassification part. Nothing shows that atmospheric error dominates in clear scenes. The 0.38→0.35 comparison also mixes in a change in buoy-point representativeness: the analysis notes in `ISSUE_ANALYSES/modis_error_scale/README.md` say so in their caveat.
- Proposed: `…is therefore likely to be dominated by atmospheric error in clear scenes and by misclassification error near cloud (Section~\ref{sec:results_cloud}).`

### A19 · claim · optional · VERIFIED
- File: 04_background.tex:14
- Quote: "the averaging that suppresses the instrument noise of {\modis} has no counterpart for {\amsre}"
- Problem: Section 3.2 says natural-neighbour interpolation "slightly smooths the field", lowering σ_AMSR-E by about 1% against the nearest sample. "No counterpart" is slightly too absolute.
- Proposed: `…has no counterpart for {\amsre} beyond the slight smoothing of the natural-neighbour interpolation (Section~\ref{sec:datasets_modis}).`

### A20 · grammar · optional · VERIFIED
- File: 05_datasets.tex:18
- Quote: "imaging spectroradiometer the thermal-infrared channels of which support"
- Problem: Awkward relative construction. Also "Level-2" is typed out rather than using the `{\Ltwo}` macro.
- Proposed: `{\modis} is a multispectral imaging spectroradiometer whose thermal-infrared channels support high-resolution {\sst} retrievals.` and `…onto a modified {\Ltwo} projection…`

### A21 · structure · optional · SUSPECTED
- File: 05_datasets.tex:40
- Quote: "Argo floats, and high-resolution drifters from the \acf{GTS}"
- Problem: High-resolution drifters are listed among the iQuam platforms, but their exclusion is never explained, unlike that of ships, coastal moorings and Argo floats. Methodology 06_methodology.tex:54 also omits them.
- Proposed: Add a clause stating why they are excluded (or whether they fall under platform code 2).

### A22 · clarity · optional · VERIFIED
- File: 01_introduction.tex:13
- Quote: "on {\Ltwo} swath data, without remapping to an Earth-fixed grid."
- Problem: The comma makes the restrictive phrase read as an aside.
- Proposed: `…on {\Ltwo} swath data without remapping to an Earth-fixed grid.`

#### Checked and found consistent (no action)
- Introduction: the Gentemann L3 values (0.28/0.38/0.20) and O'Carroll's (0.42/0.23) match Table 2 (`tab:three_way_summary`) and §8. The "audit against unclipped and scaled MAD" claim matches §6.1. "Explicit convergence diagnostics" matches §5.4 (9 iterations, threshold sweep). The `\citet` targets (stoffelen1998, o2008three, lean2013, gentemann2014, saha2020, tsamalis2022, donlon2007, kennedy2014, xu2014) have titles that fit their claims.
- Section 3.1: "the nine complete years … (Section 5.6)" — §5.6 does justify the September 2002 to August 2011 period.
- Section 3.2: the nearest-versus-natural-neighbour numbers agree with Table 2 (0.317 against 0.320; MODIS and buoy within 0.001), and the text correctly says the table uses each set's own matchups. The "invalid-cell count of Section 5.2.2" target exists.
- Section 4: "bounds it at r_AM ≤ 0.39" matches §6.2 (07_results.tex:185). merchant2019, perezdiaz2022, chang2011 and wentz2003 fit their claims.
- Section 2 (Terminology): no problems. No "satellites"-for-sensors or "recovered" leftovers in live text of these four files.
- Not verified, because there is no current source in the repo: 29.7% (AMSR-E proximity-confidence removal); 0.38/0.35 °C and the median of 54 pixels in §4 (the `modis_error_scale` README holds the pre-D85 run: 0.378/0.351, median 55); and the platform SD ranges in §3.3.

## Section 5, Methodology (B)


Checked and found correct (no entry below):
- Algebra: `eq:pair_var` follows from `eq:tc_model` under the two stated assumptions; substituting into `eq:tc_solution` gives `eq:tc_bias` exactly; `sigma_A^2 + sigma_B^2 = V_AB` and `sigma_M^2 + sigma_B^2 = V_MB` (so `eq:tc_upper` is right); the `c_AM >= -a m/(a+m)` step and `a+m = V_AM` are right, so `eq:tc_lower` is right, with equality at `r_AM = -1`; `eq:iter_clip` matches the text and the Figure 2 caption. With the headline values (0.317, 0.270, 0.233) the bounds come out as 0.393, 0.357, 0.241, 0.175 and `c_AM >= -0.042`, matching 07_results.tex.
- Table 1: every per-stage and cumulative percentage recomputes correctly from the N column (41.35/41.35, 82.88/89.96, 56.47/95.63, 23.12/96.64, 71.57/99.04, 29.88/99.33, 1.50/99.34). 2,521,372/716,948 = 3.52 matches "about 3.5 matchups per L2eqa cell". 495,187 and 502,719 agree with Table 2 in 07_results.tex. "Sep 2002–Aug 2011" agrees with 05_datasets.tex and 09_conclusions.tex. The 1.5 % clip agrees in the text, the table and the Figure 2 caption.
- Figure numbers: Fig 1 shows lowest-bin day bias ≈0.61 (AMSR-E) and ≈0.80 (MODIS), and MODIS ≈0 above 6 m/s. Fig 3 at 4σ shows 0.331, 0.292, 0.228. Fig 4: the ±0.2 percentages (8/14/18 % and 7/13/21 %) follow from the inputs (−7.8, −14.4, +17.6 %; +7.2, +12.5, −21.5 %), and the N=232 / 495,187 labels match. Fig 6 shows `sigma_MODIS` rising monotonically. The post-clip σ(A−M)=0.416 in the Fig 2 caption agrees with sqrt(0.317²+0.270²)=0.4164 and with §6.2. Excess kurtosis ≈12 agrees with 09_conclusions.tex.
- No live "recovered", and no "satellite" used for AMSR-E or MODIS.

### B1 · number · must · VERIFIED
- File: 06_methodology.tex:18
- Quote: "publicly available from Zenodo {\color{red}[[CITE: Zenodo DOI of the matchup tables]]}"
- Problem: An unresolved placeholder renders in red in the PDF.
- Proposed: Insert the Zenodo DOI and its bib entry before submission. Until the DOI exists, write "will be made publicly available from Zenodo upon publication".

### B2 · math · should · VERIFIED
- File: 06_methodology.tex:244
- Quote: "follows from Equation~(\ref{eq:pair_var}) only when $c_{AM} = c_{AB} = c_{MB} = 0$, and of the three it is $c_{AM}$ that is least likely to hold"
- Problem: In the live §5.3, `eq:pair_var` already assumes `c_AB = c_MB = 0` and contains no `c_AB` or `c_MB`. `eq:tc_solution` is defined as an estimator, not derived, and it equals the true variances only when `c_AM = 0`, and for the buoy only when `sigma_delta^2 = 0` as well. A covariance also cannot "hold".
- Proposed: "The estimates of Equation~(\ref{eq:tc_solution}) equal the true satellite error variances only when $c_{AM} = 0$ (Equation~(\ref{eq:tc_bias})), and of the assumptions made it is $c_{AM} = 0$ that is least likely to hold:"

### B3 · xref · should · VERIFIED
- File: 06_methodology.tex:246
- Quote: "The bounds are those of Equations~(\ref{eq:tc_upper}) and (\ref{eq:tc_lower})."
- Problem: This is a leftover of the cut paragraph (comment P782: "The limits that hold for either sign of r_AM are those of"). Figure 4 draws no bounds, so "The bounds" has no referent.
- Proposed: "Unlike the estimated values, the limits of Equations~(\ref{eq:tc_upper}) and (\ref{eq:tc_lower}) hold for either sign of $r_{AM}$." Alternatively, delete the sentence.

### B4 · number · should · VERIFIED
- File: 06_methodology.tex:83
- Quote: "the {\amsre} bias decreases with increasing wind speed on both branches and becomes negative above about 10"
- Problem: In Fig 1, the AMSR-E bias between 6 and 10 m/s is flat to slightly rising (day ≈−0.04 → +0.01; night ≈−0.07 → −0.04). It falls only above ≈10 m/s, to ≈−0.2 °C at 12–14 m/s, and recovers somewhat above 15 m/s. The night branch is already negative from ≈5 m/s, so "becomes negative above about 10" fits only the day branch.
- Proposed: "whereas the {\amsre} bias stays within $0.07\,^{\circ}$C of zero up to about 10\,m\,s$^{-1}$ and falls to $\approx -0.2\,^{\circ}$C at 12--14\,m\,s$^{-1}$ on both branches."

### B5 · xref · should · VERIFIED
- File: 06_methodology.tex:73
- Quote: "the sub-footprint representativeness contributions returned to in Section~\ref{sec:results_bounds}"
- Problem: §6.2 (`sec:results_bounds`) says nothing about depth mismatch or near-surface stratification. §7.3 (`sec:discussion_representativeness`) treats horizontal point-versus-footprint mismatch but not vertical stratification either. Variability in the depth mismatch is also vertical, not "sub-footprint".
- Proposed: "That variability enters the buoy term $\delta_{j}$ of Equation~(\ref{eq:tc_model}) and so $\hat{\sigma}_{\textrm{buoy}}$ (Section~\ref{sec:discussion_representativeness})." Alternatively, drop the second sentence.

### B6 · math · should · VERIFIED
- File: 06_methodology.tex:70
- Quote: "M_{a,\text{cs}} \;=\; M_{\scriptsize\amsre} - \Delta T_{\text{cs}}."
- Problem: Neither `M_{a,cs}` nor `M_{AMSR-E}` is defined anywhere in the paper (grep finds them only here). §5.3 then uses `M_j` for the same corrected quantity.
- Proposed: Write `M_{\text{cs}} = M - \Delta T_{\text{cs}}` and add "where $M$ is the convolved {\modis} {\sst}; $M_{\text{cs}}$ is the $M_{j}$ of Equation~(\ref{eq:tc_model})."

### B7 · clarity · should · VERIFIED
- File: 06_methodology.tex:75
- Quote: "on the same matchups (cascade stages 1--4) without the correction"
- Problem: "Stages 1–4" (platform, missing data, 3×3, diurnal warming) excludes the two one-matchup-per selections. However, the 0.270 quoted is exactly the headline `sigma_MODIS` of Table 2, which is computed after both selections; the earlier values in the comments also changed with D85, D87 and D88. So the label is wrong or at least misleading.
- Proposed: "on the same matchups (Table~\ref{tab:filter_cascade} up to, but not including, the iterative clip)".

### B8 · structure · should · VERIFIED
- File: 06_methodology.tex:24
- Quote: "A four-step filter cascade reduces the table to the set of high-quality triples"
- Problem: Table 1 has seven reduction stages: four filters, the two one-matchup-per selections (described in §5.1) and the clip (§5.4). The text never says that the last three rows are described elsewhere.
- Proposed: Add after the sentence: "Table~\ref{tab:filter_cascade} also lists the two one-matchup-per selections of Section~\ref{sec:methodology_matchups} and the outlier rejection of Section~\ref{sec:methodology_iter_clip}, which follow the cascade."

### B9 · clarity · should · VERIFIED
- File: 06_methodology.tex:190
- Quote: "after application of the platform-type, missing-data, $3\times3$ all-valid, and diurnal-warming filters and the cool-skin modification"
- Problem: The sample in Fig 2 (N = 502,719) is also after the one-per-cell and one-per-buoy selections, which this list omits. "Modification" is also used here, where §5.2.3 calls it a "correction".
- Proposed: "...and diurnal-warming filters, the two one-matchup-per selections of Section~\ref{sec:methodology_matchups} and the cool-skin correction described above."

### B10 · grammar · should · VERIFIED
- File: 06_methodology.tex:160
- Quote: "appears in both differences that contain the buoy and in neither of the others so"
- Problem: There is only one other difference (A−M), and a comma is missing before "so".
- Proposed: "$\delta_{j}$ appears in both differences that contain the buoy and not in $A-M$, so the decomposition assigns all of $\sigma_{\delta}^{2}$ to the buoy:"

### B11 · grammar · should · VERIFIED
- File: 06_methodology.tex:181
- Quote: "This lower limit rests on the same two assumptions"
- Problem: There are two limits, one for each sensor, and the sentence goes on with "they would rise".
- Proposed: "These lower limits rest on the same two assumptions as Equation~(\ref{eq:pair_var}) and on nothing else; were $c_{AM}$ known to be non-negative, they would rise to the estimated values themselves."

### B12 · grammar · should · VERIFIED
- File: 06_methodology.tex:244
- Quote: "encoding the cross-correlation between {\amsre} and {\modis} errors and $r_{AM}$ is the Pearson correlation coefficient"
- Problem: The run-on clause is ungrammatical. `r_AM` is also already defined in §5.3, before `eq:tc_lower`. A covariance matrix has two equal off-diagonal elements, not "a single" one.
- Proposed: "...and a single non-zero pair of off-diagonal elements $r_{AM}\sigma_{\scriptsize\amsre}^{\text{true}}\sigma_{\scriptsize\modis}^{\text{true}}$, with $r_{AM}$ the correlation coefficient of Section~\ref{sec:methodology_3way}."

### B13 · clarity · should · VERIFIED
- File: 06_methodology.tex:134
- Quote: "The second assumption is the more secure physically"
- Problem: The comparison has no stated alternative. The assumption it is more secure than, `c_AM = 0`, is introduced only later, in the paragraph after `eq:tc_bias`.
- Proposed: "The second assumption is physically more secure than the corresponding assumption for the two satellite sensors, $c_{AM} = 0$, discussed below: a drifting buoy shares neither hardware nor atmospheric path with either radiometer."

### B14 · clarity · should · VERIFIED
- File: 06_methodology.tex:226
- Quote: "The alternative interpretation, in which the heavy tails are treated as part"
- Problem: The interpretation it is the alternative to ("interpreted as arising from rare retrieval failures ...") is three paragraphs and a figure back, so "The alternative" has no nearby antecedent.
- Proposed: "If instead the heavy tails are treated as part of the instrument-error distribution and retained, the result is the unclipped error estimates reported in Section~\ref{sec:results_global}." Alternatively, move the sentence to the end of the paragraph beginning "Quantitatively, the sample excess kurtosis".

### B15 · grammar · should · VERIFIED
- File: 06_methodology.tex:6
- Quote: "the filter cascade that screens that table for cloud contamination, diurnal warming, and non-Gaussian residuals"
- Problem: "That table" follows "tables of triple matchups" (plural). The outlier rejection also appears twice: as "non-Gaussian residuals" in (ii) and as "iterative outlier rejection" in (iii).
- Proposed: "(ii) the filter cascade that screens the pooled table for cloud contamination and diurnal warming; and (iii) the three-way error decomposition itself, together with the iterative outlier rejection and the correlated-error sensitivity simulation."

### B16 · claim · should · VERIFIED
- File: 06_methodology.tex:202
- Quote: "not well described by the Gaussian error model assumed by the three-way analysis"
- Problem: The three-way estimator (`eq:pair_var`–`eq:tc_solution`) uses only second moments and does not assume Gaussian errors. Only the Monte-Carlo of §5.5 does. "Indicate" is also stronger than the evidence (a kurtosis) supports.
- Proposed: "The heavy tails suggest a small population of matchup failures and representativeness errors that a Gaussian distribution does not describe and that dominate the sample variance on which the three-way analysis rests."

### B17 · clarity · should · VERIFIED
- File: 06_methodology.tex:75
- Quote: "which removes the {\modis}-minus-buoy mean difference ($-0.20$ to $-0.01\,^{\circ}$C) but which"
- Problem: The parenthesis reads as a range rather than as before and after values, and the double "which" clause is awkward.
- Proposed: "The correction is chiefly a mean shift, $+0.20\,^{\circ}$C on average, which reduces the {\modis}-minus-buoy mean difference from $-0.20$ to $-0.01\,^{\circ}$C but to which the three-way solution is insensitive."

### B18 · math · optional · VERIFIED
- File: 06_methodology.tex:244
- Quote: "and substituting into Equation~(\ref{eq:tc_solution}) gives"
- Problem: The ratio follows directly from substituting into `eq:tc_bias`. `eq:tc_solution` is written in terms of the V's.
- Proposed: "substituting into Equation~(\ref{eq:tc_bias}) gives".

### B19 · claim · optional · VERIFIED
- File: 06_methodology.tex:244
- Quote: "round numbers chosen to sit close to the values estimated"; "Little turns on the particular choice."
- Problem: The inputs (0.40/0.30/0.25) are 26 %, 11 % and 7 % above the estimates (0.317/0.270/0.233). By the paper's own ratio formula, the estimated ratios give shifts at r=0.2 of ≈−9 %, −12.5 % and +15 %, against the stated 8, 14 and 18 %. The difference is modest but not "little" for the buoy.
- Proposed: Either rerun with 0.32/0.27/0.23, or soften to: "The percentages depend only on the ratios of the three input values (below), and change by a few per cent if the estimated values are used instead."

### B20 · clarity · optional · SUSPECTED
- File: 06_methodology.tex:271
- Quote: "the $5^{\circ}\times 5^{\circ}$ map (421 of 746 cells)"
- Problem: The text does not say what 746 counts, presumably cells with at least 200 matchups. The band–season list omits 70°S–60°S JJA and SON, which 07_results.tex (Fig 8 caption) says hold fewer than 200. That is consistent only if the list counts displayed strata, which the reader has to infer.
- Proposed: "(421 of its 746 displayed cells)", and "five of the displayed band--season strata".

### B21 · clarity · optional · VERIFIED
- File: 06_methodology.tex:252 (caption) and :259
- Quote: "the smallest latitude-band stratum of Section~\ref{sec:results_spatial} ($N=\num{232}$"
- Problem: 232 is the daytime branch of 70°S–60°S, not a latitude band. The band itself holds 598 (line 263).
- Proposed: "the smallest latitude-band--branch stratum (the daytime branch of $70^{\circ}$S--$60^{\circ}$S, $N=\num{232}$)" in both places.

### B22 · number · optional · SUSPECTED
- File: 06_methodology.tex:259
- Quote: "it is smaller than the shift for $r_{AM}\gtrsim 0.30$ or $r_{AM}\lesssim -0.40$"
- Problem: The threshold depends on the instrument. In Fig 4 the N=232 ±2 SD bar for `sigma_AMSR-E` at r=0.3 (≈±0.06) still exceeds its shift (≈0.035). The statement seems to hold for MODIS (positive r) and the buoy (negative r) only.
- Proposed: Name the instrument(s), e.g. "smaller than the shift in $\sigma_{\scriptsize\modis}$ for $r_{AM}\gtrsim 0.30$ and in $\sigma_{\textrm{buoy}}$ for $r_{AM}\lesssim -0.40$". Check against the plotted values first.

### B23 · structure · optional · VERIFIED
- File: 06_methodology.tex:258
- Quote: "The sampling uncertainty of a three-way $\sigma$ is commonly estimated by bootstrap"
- Problem: The bootstrap method sits under the heading "Correlated-error sensitivity simulation", yet is cited as the bootstrap section from §5.3, the Fig 3 caption and §6. The text says "repeat this 1000 times", while the Fig 3, Fig 5 and Fig 6 captions use 200 resamples. Cross-file: 08_discussion.tex:114 cites "The bootstrap intervals of Section~\ref{sec:methodology_iter_clip}", which is the wrong section.
- Proposed: Retitle §5.5 "Correlated-error sensitivity and sampling uncertainty". Add "(200 for the binned figures, as stated in their captions)". Point 08_discussion.tex:114 to `sec:methodology_correlated`.

### B24 · clarity · optional · VERIFIED
- File: 06_methodology.tex:160
- Quote: "None of the error covariances is zero in principle, and the assumption is treated as an assumption throughout."
- Problem: As written, the sentence says every covariance is non-zero, which sits oddly with the paper's assumption `c_AB = c_MB = 0`. "The assumption" also does not say which one.
- Proposed: "None of the error covariances need be zero, and each zero-covariance assumption is treated as an assumption throughout."

### B25 · grammar · optional · SUSPECTED
- File: 06_methodology.tex:160
- Quote: "find error cross-correlation to be the more consequential of the standard assumption violations"
- Problem: Yilmaz & Crow (2014) evaluate more than two assumptions (the bib title is "Evaluation of assumptions in soil moisture triple collocation analysis"), so the superlative is needed.
- Proposed: "the most consequential".

### B26 · xref · optional · VERIFIED
- File: 06_methodology.tex:58
- Quote: "although not all cloud-contaminated matchups (Section~\ref{sec:discussion})"
- Problem: The pointer is to the whole of Section 7. The only relevant passage is §7.1 ("which the 3×3 screen ... reduces at L2").
- Proposed: `Section~\ref{sec:discussion_gentemann}`.

### B27 · number · optional · VERIFIED
- File: 06_methodology.tex:222 (Fig 3 caption)
- Quote: "Each point is the converged $\sigma$ after iterating to a stable subset"
- Problem: In Fig 3 the `sigma_buoy` points at 1.7–1.9σ lie above the 0.35 axis limit and are not drawn. `sigma_AMSR-E` and `sigma_MODIS` plot as exactly 0 at 1.5–1.6σ, presumably negative variances floored at zero. The caption mentions neither.
- Proposed: Extend the y-axis, or add: "Negative estimated variances are plotted as zero; $\sigma_{\textrm{buoy}}$ at 1.7--1.9 lies above the plotted range."

### B28 · grammar · optional · VERIFIED
- File: 06_methodology.tex:195
- Quote: "The green part of each bin is the values removed by the iterative"
- Problem: Subject–verb mismatch.
- Proposed: "The green part of each bin shows the values removed by the iterative $3\sigma$ clip".

### B29 · structure · optional · VERIFIED
- File: 06_methodology.tex:228
- Quote: "where $\mathrm{MAD}_{XY}$ is the median absolute deviation of the difference"
- Problem: The MAD acronym (11_acronyms.tex) is first used through `\ac{MAD}` in 07_results.tex:14. It will therefore expand there, after §5.4 has already spelled it out by hand.
- Proposed: "where $\mathrm{MAD}_{XY}$ is the \ac{MAD} of the difference $X-Y$ about its median", and "the \ac{MAD} is insensitive" later in the paragraph.

### B30 · clarity · optional · VERIFIED
- File: 06_methodology.tex:54
- Quote: "Both are applied before the $3\times3$ screen"
- Problem: "Both" follows a sentence about the wind requirement, so it is unclear whether it means the platform and missing-data filters or the SST and wind requirements.
- Proposed: "The platform-type and missing-data filters are both applied before the $3\times3$ screen".

### B31 · claim · optional · SUSPECTED
- File: 06_methodology.tex:64
- Quote: "We correct the convolved {\modis} value to the sub-skin reference frame using the empirical relation"
- Problem: The Donlon et al. (2002) relation is a skin-minus-bulk (subsurface) difference, as the preceding sentence ("MODIS-to-bulk mean offset") says. Using it to reach "sub-skin" relies on bulk ≈ sub-skin in the absence of diurnal warming, which the text does not state.
- Proposed: Add: "which, in the absence of diurnal warming, is also the skin-to-sub-skin difference".

## Section 6, Results (C)


How the figures were checked: each figure PDF was rendered at 400 dpi with ghostscript, and values were read by pixel position against the gridlines. Reading precision is about ±0.003 °C on the profile panels of Figures 5, 6 and 8, and about ±0.02 °C on the colour maps of Figures 7 and 9. A number quoted to three decimals is marked VERIFIED only where the pixel reading agrees within that precision. The rendered page 17 of `main.pdf` was also inspected.

What checked out, with no finding needed:
- Every number in Table 2 that the text of 6.1 quotes.
- The day/night counts: 197,569 + 297,618 = 495,187.
- The 6.2 arithmetic: 0.233² = 0.054; σ_A ≤ 0.393; σ_M ≤ 0.357; r ≤ 0.39; σ(A−M) = 0.416; c ≥ −0.042; lower bounds 0.24 and 0.175.
- Every Figure 5 number in 6.3, except the "≈55 %" in C11.
- Figure 6 against 6.4: the bin-0 values (0.317, 0.270, 0.233) match Table 2, and MODIS goes 0.27 → 0.374.
- Figure 8b/e/h: the band values 0.26–0.27, 0.41–0.43, 0.46, 0.13, 0.36 and 0.34, and the day−night ranges.
- Figure 8f: JJA−DJF of 0.10–0.11 (10–25°N) and 0.07–0.08 (35–60°N).
- Figure 8c/f/i: 70°S–60°S has only DJF and MAM.
- Appendix A, Figure A1: 0.27 → 0.39 at 15°S–15°N.
- Cross-section agreement: the Conclusions numbers (0.02 and 0.05 unclipped excess; MAD within 0.01; brackets; 0.27 → 0.37; stratum spans 0.234–0.523 and 0.131–0.371) and the Discussion numbers (0.067 and 0.018 °C² toward the cloud edge; 0.21 °C² with wind; 0.309 night).

### C1 · claim · must · VERIFIED
- File: 07_results.tex:71
- Quote: "shows that the headline values are robust to the choice of estimator"
- Problem: The sentence covers all three values, but only the satellite values are robust. The buoy value is 0.233 (iterative), 0.225 (unclipped) and 0.167 (MAD), so the MAD value is 28% lower. The paragraph then discusses only the satellites, and no live text explains the buoy spread (the explanation was cut at P124).
- Proposed: `Table~\ref{tab:three_way_summary} shows that the headline satellite values are robust to the choice of estimator.` Also add one sentence on the buoy MAD value, or a pointer to where it is explained, e.g. `The buoy value is less robust ($0.167\,^{\circ}$C under \ac{MAD}), because $\sigma_{\textrm{buoy}}^{2}$ is a small residual of larger pairwise variances (Equation~(\ref{eq:tc_solution})).`

### C2 · grammar · must · VERIFIED
- File: 07_results.tex:71
- Quote: "and the clip, applied to $A-M$ (Equation~(\ref{eq:iter_clip})), involves no buoy value"
- Problem: This final clause has been tacked onto a sentence about the Gaussian core and does not follow from it. It is a remnant of the deleted buoy discussion, and on its own the reader cannot see why it matters.
- Proposed: End the sentence at "…difference distribution." Then either delete the clause or make it its own sentence that says why it matters: `Because the clip is applied to $A-M$ (Equation~(\ref{eq:iter_clip})), which contains no buoy value, it does not remove matchups in which only the buoy is anomalous.`

### C3 · clarity · should · VERIFIED
- File: 07_results.tex:14
- Quote: "were computed on the same filtered matchup set using three estimators"
- Problem: The three estimators do not use the same set. The iterative values use the post-clip set (N = 495,187); the unclipped and MAD values use the pre-clip set (502,719), as the caption and line 71 say. The caption's wording, "the same filter cascade", is accurate.
- Proposed: `Three-way $\sigma$ values were computed after the same filter cascade using three estimators: …`

### C4 · xref · must · VERIFIED
- File: 09_conclusions.tex:13 (points into this section)
- Quote: "The directly observed {\modis}-minus-buoy differences (Section~\ref{sec:results_spatial}) involve no such division"
- Problem: The live text of Section 6.5 presents no MODIS-minus-buoy differences. The pairwise-difference figure and paragraphs are inside `\iffalse` (07_results.tex lines 396–461), or commented out. The Conclusions therefore cite something that is not rendered.
- Proposed: Either restore a short statement of σ(M−B) across strata to 6.5, or change the Conclusions pointer. Flagged here because the fix may land in 07_results.tex.

### C5 · claim · should · SUSPECTED
- File: 07_results.tex:264
- Quote: "shows the well-known step in early 2005 when the global drifting buoy network"
- Problem: Panel 8j shows a gradual rise in counts over roughly 2005–2006, mostly at mid-latitudes and from mid-2006 at 60–80°N. No distinct step in early 2005 is visible. The usual milestone, completion of the 1250-drifter array, is September 2005, and the sentence has no citation.
- Proposed: `The matchup count (Figure~\ref{fig:hovmoller}j) increases over 2005--2006 as the global drifting-buoy array was completed \citep{[[CITE: drifter array completion]]}.` Alternatively, delete the sentence.

### C6 · claim · should · VERIFIED
- File: 07_results.tex:304
- Quote: "with a faint seasonal cycle between $0^{\circ}$ and $30^{\circ}$N in the Hovm"
- Problem: In Figure 8f, JJA exceeds DJF by 0.10–0.11 °C at 10–25°N, which is about 35–40% of σ_MODIS there; line 312 quotes this. "Faint" contradicts the paper's own numbers, even if the Hovmöller colour scale makes the cycle look weak.
- Proposed: `with a seasonal cycle between $10^{\circ}$N and $25^{\circ}$N (Figure~\ref{fig:hovmoller}d), quantified below.` Alternatively, drop "faint".

### C7 · clarity · should · VERIFIED
- File: 07_results.tex:310–312
- Quote: "North of about $25^{\circ}$N the seasons separate widely for both sensors"
- Problem: The MODIS seasonal separation quoted next is largest at 10–25°N (0.10–0.11 °C), which is south of 25°N. At 25–35°N the MODIS seasons are close (JJA−DJF ≈ 0.03 at 30–35°N). The opening sentence therefore does not frame the MODIS numbers that follow it.
- Proposed: `North of about $10^{\circ}$N the seasons separate widely for both sensors, and in opposite senses.` Alternatively, keep 25°N for AMSR-E and give the MODIS latitudes separately.

### C8 · structure · optional · VERIFIED
- File: 07_results.tex:312
- Quote: "whereas $\sigma_{\scriptsize\modis}$ is smaller in local winter in every band from $30^{\circ}$N"
- Problem: This repeats the earlier sentence in the same paragraph ("JJA exceeding DJF by … $0.07$ to $0.08$ … between $35^{\circ}$N and $60^{\circ}$N"), with a slightly different range (0.03–0.08 from 30°N). The two ranges are consistent with the figure (0.030 at 30–35°N), but the reader has to reconcile them.
- Proposed: Merge into one statement, e.g. keep the final sentence with 30°N–60°N, 0.03–0.08, and drop the "35°N–60°N, 0.07–0.08" clause.

### C9 · claim · optional · VERIFIED
- File: 07_results.tex:312
- Quote: "In every band poleward of $30^{\circ}$ $\sigma_{\scriptsize\amsre}$ is larger in local winter"
- Problem: 70°S–60°S has no JJA point (the caption says so), so "every band" cannot be tested there. Typographically, two math expressions also sit side by side ("30° σ").
- Proposed: `In every band poleward of $30^{\circ}$ in which both seasons are drawn, $\sigma_{\scriptsize\amsre}$ is larger in local winter …` (note the comma). The same wording is repeated in 09_conclusions.tex:13.

### C10 · claim · should · SUSPECTED
- File: 07_results.tex:287–288
- Quote: "rises with wind speed in warm water, but changes little in cold water"
- Problem: In Figure 9a, the 8–12 °C rows rise from about 0.42 to about 0.50 °C between low wind and 14–16 m/s, and the 2–4 °C row rises from about 0.37 to about 0.48. Only the very coldest rows are flat. Section 7.5 (08_discussion.tex:139) says it more precisely: "at almost every temperature above about 5 °C … hardly at all in the coldest water". "Warm" versus "cold" is undefined here.
- Proposed: `At fixed {\sst}, $\sigma_{\scriptsize\amsre}$ rises with wind speed at most temperatures above about $5\,^{\circ}$C but changes little in the coldest water.` Precision is colour-map only.

### C11 · number · optional · VERIFIED
- File: 07_results.tex:219
- Quote: "rises monotonically by $\approx 55$\% on both branches"
- Problem: Read from Figure 5: day 0.307 → 0.478 (+56%) and night 0.303 → 0.481 (+59%). The MODIS fall of about 40% checks: day −40%, night −38%.
- Proposed: `by $\approx 55$--$60$\%`, or leave as is.

### C12 · claim · should · SUSPECTED
- File: 07_results.tex:306
- Quote: "depends little on wind speed below about 11\,m\,s$^{-1}$"
- Problem: In Figure 9c the 0–2 m/s column is clearly elevated at 10–16 °C (about 0.45 against about 0.33 at 2–4 m/s in the same rows). σ_buoy therefore does depend on wind at the lowest winds in mid-temperature water.
- Proposed: `… and, except in the lowest wind bin at 10--16\,$^{\circ}$C, depends little on wind speed below about 11\,m\,s$^{-1}$.` Alternatively, soften to "generally".

### C13 · claim · should · VERIFIED
- File: 07_results.tex:306
- Quote: "Buoy errors are largest following separation of the major western boundary currents"
- Problem: There are three issues.
  - (a) "Buoy errors" contradicts the point the sentence then makes, that this quantity contains representativeness (σ_δ²). The section uses σ_buoy elsewhere.
  - (b) "Following separation" reads as temporal.
  - (c) "Where the underlying field is most spatially variable" and the "recall that…" clause are interpretation, and no figure here shows field variability.
  The map does show maxima at the Gulf Stream, Kuroshio and Brazil–Malvinas regions.
- Proposed: `$\sigma_{\textrm{buoy}}$ is largest downstream of the points where the major western boundary currents separate from the continental margin (Figure~\ref{fig:spatial_sigma}c).` Move the "recall that…" clause to Section 7.3, or keep it as a short pointer: `(see Section~\ref{sec:discussion_representativeness})`.

### C14 · claim · optional · SUSPECTED
- File: 07_results.tex:306
- Quote: "at $40^{\circ}$N--$50^{\circ}$N and $50^{\circ}$S--$40^{\circ}$S, the latitudes of those separations"
- Problem: The Gulf Stream and Kuroshio separate at about 35°N. 40–50°N is downstream (the extension or North Atlantic Current), not the separation latitude. The values 0.36 and 0.34 check against Figure 8h.
- Proposed: `the latitudes of the boundary-current extensions`.

### C15 · claim · should · VERIFIED
- File: 07_results.tex:245–246
- Quote: "indicating that microwave {\sst} retrieval errors are relatively insensitive to the cloud cover"
- Problem: This is interpretation in Results ("as expected"). It also understates the data: σ_AMSR-E rises 0.317 → 0.351 (+11%, bin 6), which is a third of the MODIS rise, not negligible. "Mostly over the first three invalid cells" checks: +0.024 of +0.034.
- Proposed: `Second, $\sigma_{\scriptsize\amsre}$ rises less with the NaN count, from $0.32$ to $0.35\,^{\circ}$C, mostly over the first three invalid cells.` Move the "relatively insensitive … as expected" reading to Section 7.

### C16 · clarity · should · VERIFIED
- File: 07_results.tex:231 and 244
- Quote: "the $\text{NaN count}=0$ bin"
- Problem: The paragraph defines "the number of invalid cells", then switches to "NaN count" (also used on the figure axis) without saying they are the same thing.
- Proposed: At line 231: `…stratify the matchups by the number of invalid cells in the neighbourhood (the NaN count of Figure~\ref{fig:cloud_proximity}), …`

### C17 · structure · optional · VERIFIED
- File: 07_results.tex:220, 290; also 06_methodology.tex:265
- Quote: "the diurnal-warming exclusion having made the daytime branch a high-wind subsample"
- Problem: The same explanation appears in 5.6, 6.3 and again in 6.5 (line 290: "since the diurnal-warming exclusion leaves the daytime branch a high-wind subsample"). In Results it is also interpretation.
- Proposed: Keep it in 6.3 at most. At line 290 replace it with `, the sign expected from the wind-speed dependence of Section~\ref{sec:results_wind}.`

### C18 · clarity · optional · VERIFIED
- File: 07_results.tex:301 and 306
- Quote: "Zonally averaged (Figure~\ref{fig:hovmoller}e)"
- Problem: Panels e and h are σ solved independently in each latitude band. They are not zonal averages; the caption reserves "zonally-averaged" for the Hovmöller panels.
- Proposed: `Solved in latitude bands (Figure~\ref{fig:hovmoller}e), …` and the same for h.

### C19 · grammar · should · VERIFIED
- File: 07_results.tex:286
- Quote: "although only weakly with each other (correlation $-0.26$)"
- Problem: "Vary … only weakly with each other" is ungrammatical. The value −0.26 is not checkable from any figure.
- Proposed: `Wind speed and {\sst} both vary with latitude but are only weakly correlated with each other ($r=-0.26$), so we separated them …`

### C20 · grammar · optional · VERIFIED
- File: 07_results.tex:80–81
- Quote: "and our $\sigma_{\textrm{buoy}}$ is higher"
- Problem: The comparison has no stated object, because "than theirs" is commented out (`%`). The rendered text reads "our σ_buoy is higher; both differences…".
- Proposed: `… and our $\sigma_{\textrm{buoy}}$ is higher than theirs ($0.233$ against $0.20\,^{\circ}$C); both differences are discussed in Section~\ref{sec:discussion_gentemann}.`

### C21 · structure · should · VERIFIED
- File: 07_results.tex:186
- Quote: "The satellite values are therefore bounded above, $\sigma_{\scriptsize\amsre} \le 0.39$"
- Problem: This repeats the bounds stated in the previous sentence (line 185). The phrase "each with a bootstrap standard deviation, redrawing whole orbits, of $0.0006$" also appears twice in the paragraph.
- Proposed: Delete the restating sentence and start with `These limits are the observed $\sigma(A-B)=0.393$ and $\sigma(M-B)=0.356\,^{\circ}$C, the largest values compatible with a non-negative buoy variance.` Give the bootstrap SD once for all four limits.

### C22 · clarity · optional · VERIFIED
- File: 07_results.tex:185
- Quote: "would require a buoy of negative variance"
- Problem: The wording is loose: a variance belongs to an error, not to a buoy. The subscript `\scriptsize{buoy}` also renders in math italic (seen on PDF page 17), unlike `\textrm{buoy}` everywhere else.
- Proposed: `would require a negative buoy error variance`. Use `\hat{\sigma}_{\textrm{buoy}}^{2}`.

### C23 · structure · should · VERIFIED
- File: 07_results.tex:377
- Quote: "also rises from nadir towards both swath edges between $40^{\circ}$S and $40^{\circ}$N"
- Problem: This is a single orphan sentence at the end of 6.5, after the seasonal paragraph, and "also" has no clear antecedent. It cites the appendix but not the figure. The values check against Figure A1: about 0.265 at nadir and 0.39 at the right edge for 15°S–15°N. Note the rise is asymmetric: the left edge reaches only about 0.35.
- Proposed: Move it to the end of the MODIS paragraph (line 304), as `Across the swath, $\sigma_{\scriptsize\modis}$ rises from nadir towards both edges between $40^{\circ}$S and $40^{\circ}$N, from $0.27$ to $0.39\,^{\circ}$C at $15^{\circ}$S--$15^{\circ}$N (Appendix~\ref{sec:app_across_track}, Figure~\ref{fig:app_region_sigma_profiles}).`

### C24 · claim · optional · VERIFIED
- File: 07_results.tex:300–301
- Quote: "the highest errors are in the tropical Atlantic"
- Problem: In Figure 7b the maximum is specifically the eastern tropical North Atlantic off West Africa (about 0–20°N, 30°W–0°). The more precise location matters for the dust argument in 7.5.
- Proposed: `the highest errors are in the eastern tropical North Atlantic, off West Africa`.

### C25 · claim · optional · SUSPECTED
- File: 07_results.tex:301–303
- Quote: "smallest south of $40^{\circ}$S and intermediate poleward of $40^{\circ}$N"
- Problem: In Figure 8e, 60–70°N (≈0.19) is lower than 50–60°S (≈0.21), so the ordering is not strict band by band. It holds as a generalisation.
- Proposed: Add "generally", or leave.

### C26 · structure · optional · VERIFIED
- File: 07_results.tex:225, 240, 281
- Quote: "Error bars are bootstrap standard deviations within each bin"
- Problem: Error-bar conventions differ between figures. Figures 5 and 6 use ±1 SD from 200 resamples; Figure 8 uses ±2 SD from 1000; Section 5.5 describes 1000. Colours also differ: the day branch is "orange" in the Figure 5 caption and "red" in the Figure 8 caption for the same orange-red. Figure 6 uses (Left)/(Right) where the other figures use (a)/(b).
- Proposed: State ±1 explicitly in the Figure 5 caption. Use one colour word. Optionally relabel Figure 6 panels (a)/(b).

### C27 · clarity · optional · VERIFIED
- File: 07_results.tex:217–225
- Quote: "Figure~\ref{fig:wind_matched} shows $\sigma_{\amsre}$ and $\sigma_{\modis}$"
- Problem: Typography: Section 6.3 and its caption use `\sigma_{\amsre}` without `\scriptsize`, so the subscript renders visibly larger than elsewhere in Section 6 (seen on PDF page 17). The Figure 5 sentence also omits σ_buoy, although the next paragraph discusses it.
- Proposed: Use `\sigma_{\scriptsize\amsre}` / `\sigma_{\scriptsize\modis}` throughout 6.3. Write `shows $\sigma_{\scriptsize\amsre}$, $\sigma_{\scriptsize\modis}$ and $\sigma_{\textrm{buoy}}$ as a function of …`

### C28 · grammar · optional · VERIFIED
- File: 07_results.tex:77
- Quote: "are nighttime matchups. The day/night imbalance"
- Problem: "Nighttime" here, "night-time" everywhere else. There is a double space before "The day–night", and both "day/night" and "day--night" are used.
- Proposed: `night-time`; `day--night imbalance`.

### C29 · number · optional · SUSPECTED
- File: 00_abstract.tex:5 (vs 07_results.tex:186)
- Quote: "placing $\sigma_{\amsre}$ between $0.32$ and $0.39\,^{\circ}$C"
- Problem: The abstract brackets [0.32, 0.39] and [0.27, 0.36] assume c_AM ≥ 0 ("likely positive"). Section 6.2 and the Conclusions give the sign-free brackets [0.24, 0.39] and [0.175, 0.36] (D90). This is not an error, but it is inconsistent with the paper's statement that the sign is undetermined.
- Proposed: Either say "if the correlation is positive" explicitly in the abstract, or use the sign-free brackets. Outside this file; for the owner of the abstract.

### C30 · structure · optional · VERIFIED
- File: figures/sigma_sst_wind_map.pdf (Figure 9)
- Quote: "in bins of $2$\,$^{\circ}$C of buoy {\sst} and 2\,m\,s$^{-1}$"
- Problem: A thin white horizontal line crosses all three panels at about 3.5 °C SST. It is a rendering artefact (bin-edge gap) in the figure file. The caption's bin sizes match the figure. Note that CLAUDE.md's figure map says the wind bins are 1 m/s; the map is stale, not the caption.
- Proposed: Regenerate the figure without the gap, e.g. with pcolor/imagesc edge alignment.

### C31 · claim · optional · SUSPECTED
- File: 07_results.tex:231
- Quote: "the larger the fraction of cloud around a pixel flagged as clear"
- Problem: The motivation is reasonable and cited (Kilpatrick 2019). Only "fails most often near clouds and for small or thin clouds" rests on the citation, which I could not check. The 3×3 count measures 10 km cells containing no valid 1 km pixel, not a cloud fraction. The deleted P134 text said so, and nothing live does.
- Proposed: Optionally restore the caveat: `An \ac{L2eqa} cell counts as valid if any of its 1\,km pixels holds a good retrieval, so the count is a lenient measure of cloud cover.`

Not found: no use of "satellite" for a sensor in the live text ("satellite values/retrievals" refers to the satellite-borne estimates collectively). No "recovered" outside comments. No live references to figures that exist only in the `\iffalse` blocks. No `\superfluous` in live text. Figures 5–9 are all referenced, and in order.

## Section 7 and Appendices A, B (D)


What was checked against the files or figures themselves (VERIFIED):
- Every number in Table 3 against Table 2. The lower and upper bounds were recomputed from Equations (7)–(8), e.g. night 0.309²/√(0.309²+0.272²)=0.232 and √(0.309²+0.233²)=0.387; the regional rows are internally consistent.
- The day–night range −0.003 to +0.006, the 0.21 °C² wind figure and the ≈55 %/40 % changes, against `wind_matched_day_night.pdf`.
- The 0.067 and 0.018 °C² cloud figures, against `cloud_proximity.pdf`.
- The decile values 0.148→0.425, 0.235→0.330 and 0.027, against `sigma_vs_3x3_spread.pdf`.
- The 0.27→0.39 across-track rise, against `latband_sigma_across_track.pdf`.
- The tropical-Atlantic MODIS maximum, against `spatial_sigma.pdf`.
- The algebra of Equations A2, A3 and A4, and the "only if" condition below A4. All are correct, and the condition is both necessary and sufficient.
- Every `\ref` target, against `labels.txt`.

The bib titles of every citation in §7.1, §7.2 and §7.5 are plausible for their claims, with one exception (D16).

### D1 · claim · must · VERIFIED
- File: 08_discussion.tex:59
- Quote: "and since even the most uniform tenth retains some variability within the footprint, this too is an upper estimate"
- Problem: By Eq. (6), σ̂²_buoy = σ²_buoy + σ²_δ + c_AM. The decile value is an upper estimate of the buoy error only if c_AM ≥ 0, and the paper holds that the sign of c_AM is unknown (D89/D90). As written, the sentence contradicts the paper's own framing.
- Proposed: "…and, since even the most uniform tenth retains some variability within the footprint, this too is an upper estimate, provided that the error covariance $c_{AM}$ is not negative (Equation~(\ref{eq:tc_bias}))."

### D2 · claim · must · VERIFIED
- File: 08_discussion.tex:59
- Quote: "agree with ours because they contain the same representativeness contribution, not because"
- Problem: This is stated as an established cause, but it is not established. The L3 (25 km cell) and AATSR (0.25° grid) mismatches are not "the same" contribution as point-versus-convolved-footprint. In Gentemann's L3 case, Appendix B (Eq. A4) shows the buoy estimate can be raised or lowered.
- Proposed: "…are likely to agree with ours in part because they contain a comparable representativeness contribution, rather than because they measure the same instrument error; the error of the buoys themselves is probably substantially smaller, …"

### D3 · claim · should · VERIFIED
- File: 08_discussion.tex:59
- Quote: "This mismatch accounts for much of the estimate."
- Problem: The supporting evidence is the spread deciles. But Appendix B (line 67, Fig. A2) shows σ̂_MODIS also rises, 0.235→0.330 °C, across the same deciles, and §7.3 reports only that σ_AMSR-E is flat. By Table A1 and Eq. A3, a rise in both σ̂_MODIS and σ̂_buoy with σ̂_AMSR-E flat fits a fall of c_{δAMδAB}, or MODIS error growing with spread, as well as σ²_δAB. Appendix B line 37 itself lists these alternatives. As written, the spread is treated as a clean proxy for σ²_δ.
- Proposed: Hedge the topic sentence ("This mismatch probably accounts for much of the estimate."). After "changes by less than $0.04$" add: ", while $\sigma_{\scriptsize\modis}$ also rises, from $0.24$ to $0.33$\,$^{\circ}$C, so the spread is not a pure measure of $\sigma_{\delta}^{2}$ (Appendix~\ref{sec:app_area_terms})".

### D4 · number · optional · VERIFIED
- File: 08_discussion.tex:59
- Quote: "while $\sigma_{\scriptsize\amsre}$ changes by less than $0.04$"
- Problem: Appendix B (line 67) and Fig. A2 give 0.027 °C. "Less than 0.04" is true but looser than needed.
- Proposed: "changes by only $0.03$\,$^{\circ}$C".

### D5 · claim · should · VERIFIED
- File: 08_discussion.tex:48
- Quote: "Two differences of method act in the direction of the differences between the"
- Problem: The second difference (a shared AMSR-E/MODIS error) acts in the direction of the observed difference only if c_AM > 0. The same sentence and §5.5 say its sign is unknown.
- Proposed: "Two differences of method could act in the direction of the differences…", and in the second: "…so an error they share shifts both estimated sensor $\sigma$, lowering them if the correlation is positive, the case that would act in this direction (Section~\ref{sec:methodology_correlated}), whereas…"

### D6 · claim · should · VERIFIED
- File: 08_discussion.tex:126
- Quote: "An error covariance $c_{AM}$ that increases with wind speed would produce both"
- Problem 1: "both" has no clear antecedent (the fall of σ_MODIS and the rise of σ_buoy are two sentences apart).
- Problem 2: Fig. 9c (Results line 306: "$\sigma_{\textrm{buoy}}$ … depends little on wind speed below about 11 m/s") shows that at fixed SST σ_buoy does not rise with wind; in cold water it falls at high wind. The rise of σ_buoy in Fig. 5 may therefore be compositional: high-wind matchups lie in colder, more variable water. The paragraph rules out platform mix and 3×3 spread but not this, and Fig. 9 also argues against a c_AM rising with wind.
- Proposed: "…would produce both the fall of $\sigma_{\scriptsize\modis}$ and the rise of $\sigma_{\textrm{buoy}}$…". Then add: "At fixed buoy {\sst}, however, $\sigma_{\textrm{buoy}}$ depends little on wind speed (Figure~\ref{fig:sst_wind}c), so part of its rise in Figure~\ref{fig:wind_matched} may reflect the colder water in which high winds occur."

### D7 · clarity · should · SUSPECTED
- File: 08_discussion.tex:126
- Quote: "Increased mixing at higher wind speeds, which reduces both the horizontal variability"
- Problem: Reduced horizontal variability would lower σ²_δ and hence σ_buoy, the opposite of the observed rise, and the previous sentence says the spread does not change with wind. It is unclear which observation the mixing hypothesis is meant to explain. It may be the high-latitude fall of SD(M−B) with wind, mentioned earlier in the paragraph.
- Proposed: Say what mixing would explain. For example: "Increased mixing at higher wind speeds … may contribute to the decrease of the {\modis}-minus-buoy standard deviation with wind speed poleward of $40^{\circ}$, but it would act through the point-versus-footprint mismatch in $\sigma_{\textrm{buoy}}$ rather than through $\sigma_{\scriptsize\modis}$." Otherwise delete the sentence.

### D8 · xref · must · VERIFIED
- File: 08_discussion.tex:114
- Quote: "The bootstrap intervals of Section~\ref{sec:methodology_iter_clip} measure sampling precision"
- Problem: The bootstrap is described in §5.5 (`sec:methodology_correlated`, last paragraph), not §5.4 (`sec:methodology_iter_clip`).
- Proposed: `Section~\ref{sec:methodology_correlated}`.

### D9 · math · should · VERIFIED
- File: 08_discussion.tex:114
- Quote: "since $c_{AM}$, $\sigma_{\textrm{buoy}}^{2}$ and $\sigma_{\delta}^{2}$ enter the solution only through their sum"
- Problem: That sum is how they enter the buoy estimate only. The sentence is about separating c_AM from σ²_AMSR-E, where c_AM enters as σ²_A − c_AM (Eq. 6). Also, "the estimated value in each stratum is $\sigma_{\scriptsize\amsre}^{2}-c_{AM}$" names AMSR-E only, although the spread discussed is that of all three instruments in Fig. 8.
- Proposed: "…because the estimated variance in each stratum is $\sigma^{2}-c_{AM}$ for either sensor. If $c_{AM}$ itself varies with latitude and season, part of that spread is variation in $c_{AM}$ rather than in the sensor errors. The two cannot be separated with three observing systems, since each estimate contains $c_{AM}$ only in combination with the variances it modifies (Equation~(\ref{eq:tc_bias})), and separating them requires…"

### D10 · grammar · should · VERIFIED
- File: 08_discussion.tex:72–73
- Quote: "each estimated sensor variance is the true variance less $c_{AM}$ and the limits on"
- Problem: Two independent clauses are run together without a comma, so it reads at first as "less c_AM and the limits".
- Proposed: "…is the true variance less $c_{AM}$, and the limits on $c_{AM}$ that give…"

### D11 · structure · optional · VERIFIED
- File: 08_discussion.tex:114
- Quote: "Three quantities should be kept distinct in reading the stratified values."
- Problem: The second paragraph of §7.4 repeats the c_AM-varies-between-strata point of its first paragraph (lines 72–73) and the closing point of §5.5.
- Proposed: Cut the repeated c_AM sentences from this paragraph. Keep the bootstrap-versus-bounds-versus-spread distinction, ending at "…variation of the \emph{estimated} $\sigma$ with position and season", with a pointer back to the first paragraph.

### D12 · claim · should · VERIFIED
- File: 08_discussion.tex:141
- Quote: "At high latitude $\sigma_{\scriptsize\amsre}$ and $\sigma_{\scriptsize\modis}$ vary oppositely with season"
- Problem: Results (line 312) says the opposite variation holds for MODIS only from 30°N to 60°N, within sampling uncertainty at 60–80°N, and "south of $30^{\circ}$S it is not consistently smaller". The topic sentence generalises to both hemispheres.
- Proposed: "At northern mid and high latitudes $\sigma_{\scriptsize\amsre}$ and $\sigma_{\scriptsize\modis}$ vary oppositely with season (Figures~\ref{fig:hovmoller}c and f)."

### D13 · claim · should · VERIFIED
- File: 08_discussion.tex:143
- Quote: "We attribute the hemispheric contrast of the seasonal profiles"
- Problem: §7.5 opens by saying these mechanisms are hypotheses that the stratifications "establish none of". "We attribute" and the "thus" in the next sentence state an attribution as fact.
- Proposed: "We suggest that the hemispheric contrast of the seasonal profiles (Section~\ref{sec:results_spatial}) reflects the seasonal cycle of the conditions identified above. The northern oceans, bordered by continents from which cold, dry air flows out over them in winter, see stronger winds, …" (drop "thus").

### D14 · claim · should · SUSPECTED
- File: 08_discussion.tex:144
- Quote: "the same atmosphere also corrupts the {\amsre} retrieval, so the errors of the two sensors would be correlated"
- Problem: Line 143 makes aerosol (dust) part of the proposed MODIS mechanism, but dust is nearly transparent at 6.9 GHz. Only the water-vapour part is shared with AMSR-E, so the inference is stated too strongly.
- Proposed: "…the water-vapour part of that atmosphere also affects the {\amsre} retrieval, though aerosol does not, so the errors of the two sensors could be correlated."

### D15 · claim · should · VERIFIED
- File: 08_discussion.tex:133
- Quote: "the same wind dependence accounts for the sign of the day--night difference"
- Problem: This is an attribution where Results (line 290, for AMSR-E) only claims "the sign expected". The AMSR-E analogue in §7.2 was checked at matched wind; this MODIS one was not.
- Proposed: "…and the same wind dependence is consistent with the sign of the day--night difference…"

### D16 · claim (citation) · should · SUSPECTED
- File: 08_discussion.tex:133 (also 143)
- Quote: "atmospheric aerosols (Saharan dust) that contaminate \ac{IR} {\sst} retrievals \citep{merchant2008accuracy}"
- Problem: The bib key `merchant2008accuracy` resolves to Merchant et al. (2008), "Sea surface temperature from a geostationary satellite by optimal estimation" (RSE). The key name suggests a different paper was intended. That paper does treat SEVIRI over the dust-affected Atlantic, so it may be acceptable, but it is not a direct dust-contamination reference. Line 143 already has `luo2019improving`, which is.
- Proposed: Confirm that the intended reference is the 2008 optimal-estimation paper. Otherwise cite `luo2019improving` here too, or a dedicated dust paper (e.g. Merchant et al. 2006 on Saharan dust in thermal imagery). [[CITE: dust contamination of IR SST]]

### D17 · clarity · should · VERIFIED
- File: 08_discussion.tex:133
- Quote: "$\sigma_{\scriptsize\modis}$ also falls with wind speed, so the high-wind southern latitudes favour it"
- Problem: "favour it" is unclear: favour a large σ, or a small one?
- Proposed: "$\sigma_{\scriptsize\modis}$ also falls with wind speed, which contributes to its low values at the windy southern mid-latitudes, and the same wind dependence is consistent with…"

### D18 · clarity · should · VERIFIED
- File: 08_discussion.tex:136–138
- Quote: "The ordering is the reverse of the {\modis} one and holds without exception. The rise is consistent"
- Problem: "holds without exception" does not say over what: every band, every season, or day and night? "The rise" has no antecedent, since only "smallest in the tropics" has been said. Also, the MODIS profile (Fig. 8e) is not a clean mirror image: it is intermediate north of 40°N.
- Proposed: "$\sigma_{\scriptsize\amsre}$ is smallest in the tropics and rises poleward in both hemispheres (Figure~\ref{fig:hovmoller}b), broadly the reverse of the {\modis} profile; it does so on the daytime and night-time branches alike. The poleward rise is consistent…" Check "alike" against the figure before adopting it.

### D19 · clarity · optional · VERIFIED
- File: 08_discussion.tex:139
- Quote: "rises from about $0.20$\,$^{\circ}$C to $0.28$\,$^{\circ}$C, by a factor of $1.4$, as {\sst} falls toward $-1$"
- Problem: The starting SST is not stated, so the reader cannot compare this range with the "smaller range of {\sst}" (25 → 5 °C) used in the next sentence.
- Proposed: "…as {\sst} falls from [[RESULT: starting SST from Gentemann et al. 2010]] toward $-1$\,$^{\circ}$C…"

### D20 · structure · should · VERIFIED
- File: 08_discussion.tex:16
- Quote: "inflates the {\Lthree} $\sigma_{\scriptsize\modis}$ (Section~\ref{sec:results_cloud})"
- Problem 1: The quantitative link that makes this mechanism credible appears in no live text of Results or Discussion: σ_MODIS at NaN count 8 (≈0.37, Fig. 6) is close to Gentemann's L3 0.38 (Table 2). Yet Conclusions (09, "The upper value is close to the {\Lthree} $\sigma_{\modis}$ of \citet{gentemann2014three}") cite it with `(Section~\ref{sec:results_cloud})`.
- Problem 2: "inflates" is stated as fact.
- Proposed: "…very likely inflates the {\Lthree} $\sigma_{\scriptsize\modis}$: at {\Ltwo}, $\sigma_{\scriptsize\modis}$ reaches $\approx 0.37$\,$^{\circ}$C when only the centre cell of the $3\times 3$ neighbourhood is valid (Section~\ref{sec:results_cloud}), close to the {\Lthree} value of $0.38$\,$^{\circ}$C;"

### D21 · claim · should · SUSPECTED
- File: 08_discussion.tex:18
- Quote: "One is the representativeness contribution discussed below."
- Problem: Gentemann's L3 buoy value also contains a point-versus-area mismatch (point versus 25 km cell). Representativeness is a source of a *higher* buoy σ here only if the mismatch is larger at L2: the convolved footprint is ≈75×43 km, larger than a 25 km cell. The reason is unstated, so the reader may take it to point the other way.
- Proposed: "One is the representativeness contribution discussed below, which is larger here because the convolved footprint, approximately 75\,km$\times$43\,km, is larger than a 25\,km cell."

### D22 · structure · optional · VERIFIED
- File: 08_discussion.tex:16 and 18
- Quote: "To the extent that this variance is absent from the differences with the buoy"
- Problem: The second paragraph of §7.1 restates the area-mismatch mechanism of the first paragraph almost verbatim.
- Proposed: Shorten the second paragraph to: "The higher buoy $\sigma$ in the present study has two likely sources: the representativeness contribution discussed below, and the {\Lthree} area mismatch above, which lowers the {\Lthree} buoy estimate."

### D23 · clarity · should · VERIFIED
- File: 08_discussion.tex:24
- Quote: "The two earlier three-way analyses of {\amsre}, by \citet{o2008three} and"
- Problem: Gentemann (2014), discussed in §7.1, is also an earlier three-way analysis of AMSR-E, so "The two earlier" is literally false.
- Proposed: "The two earlier three-way analyses of {\amsre} that did not use {\modis}, by \citet{o2008three} and \citet{tsamalis2018quality}, used the \ac{AATSR}…"

### D24 · clarity · should · VERIFIED
- File: 08_discussion.tex:24
- Quote: "together with the upper bound of Equation~(\ref{eq:tc_upper})"
- Problem: Table 3 also gives the lower bound (Eq. 8), which the sentence omits.
- Proposed: "…together with the lower and upper bounds of Equations~(\ref{eq:tc_lower}) and (\ref{eq:tc_upper}), the latter the largest $\sigma_{\scriptsize\amsre}$ compatible with a non-negative buoy variance, whatever the value of $r_{AM}$."

### D25 · clarity · should · VERIFIED
- File: 08_discussion.tex:48
- Quote: "sits about $0.1$\,K above ours, $0.373$--$0.520\,^{\circ}$C, with much of it exceeding"
- Problem: "Ours" here is the bracket [lower, upper], not an estimate, so "about 0.1 K above" has no clear reference. Against the estimate (0.410) the gap is 0.1–0.2 K; against the bracket the published range overlaps it.
- Proposed: "South of $35^{\circ}$S their range, $0.5$--$0.6$\,K, lies $0.1$--$0.2$\,K above our estimate of $0.410$\,$^{\circ}$C and mostly above our upper bound of $0.520$\,$^{\circ}$C."

### D26 · claim · optional · SUSPECTED
- File: 08_discussion.tex:47
- Quote: "the night-time triples of \citet{tsamalis2018quality} lie mainly at southern mid-latitudes"
- Problem: Line 51 quotes Tsamalis (2022): their night-time collocations have a mean latitude of about 25°S. That is subtropical rather than "mainly mid-latitude", although the sample may be skewed toward the south.
- Proposed: Check against Tsamalis and Saunders (2018). If only the mean is known: "…lie mainly in the southern hemisphere (mean latitude about $25^{\circ}$S; \citealt{tsamalis2022clarifications})…"

### D27 · structure · optional · VERIFIED
- File: 08_discussion.tex:47, 51, 59, 61, 125–126
- Quote: "mean latitude $0.3^{\circ}$N" / "agrees to within $0.6^{\circ}$" / "make up 90\,\% of the matchups"
- Problem: §7 reports several new results that appear nowhere in Sections 5–6 or the appendices, and three are marked "(not shown)":
  - our night-time mean latitude;
  - the day/night latitude match in each wind bin (0.6°, 4°–12°);
  - the drifter share (90 %);
  - the moored-versus-drifter σ_buoy by decile (0.11/0.24, 0.08/0.16, 0.16/0.44);
  - SD(M−B) by wind in 20° bands;
  - the 3×3 spread versus wind.
  None could be checked against the paper. The by-decile moored/drifter values are the support for a substantive claim ("The difference is therefore not only…").
- Proposed: Either move the buoy-type and spread-versus-wind results into Results or Appendix B (one sentence or a table row each), or give the analysis that produced them (`ISSUE_ANALYSES` script) so the numbers are traceable. [[RESULT: provenance of these numbers]]

### D28 · structure · should · VERIFIED (target in 07_results.tex, not one of my files)
- File: 07_results.tex:247, with 08_discussion.tex §7.3
- Quote: "consistent with the representativeness mechanism discussed in Section~\ref{sec:discussion_representativeness}"
- Problem: Results defers the rise of σ_buoy with NaN count to §7.3, but §7.3 no longer discusses the NaN count; that text was removed at P813/P814. The only live treatment is Appendix B line 37, and it lists alternatives (c_AM, c_δδ).
- Proposed: In Results point to `Appendix~\ref{sec:app_area_terms}`, or add one sentence to §7.3: "The rise of $\sigma_{\textrm{buoy}}$ with the invalid-cell count (Figure~\ref{fig:cloud_proximity}) is consistent with this term but does not isolate it (Appendix~\ref{sec:app_area_terms})."

### D29 · structure · optional · VERIFIED
- File: 08_discussion.tex:120, 130
- Quote: "\subsubsection{Three-way sigmas of Figure~\ref{fig:wind_matched},  Section~\ref{sec:results_wind}}"
- Problem: The heading carries cross-references and an informal plural ("sigmas"), and the first has a double space. The parent title already names wind speed, latitude and season, so descriptive headings would read better.
- Proposed: `\subsubsection{Dependence on wind speed}` and `\subsubsection{Dependence on latitude and season}`. Keep the figure references in the first sentence of each.

### D30 · math · should · VERIFIED
- File: 15_appendix_area_terms.tex:37
- Quote: "An increase of $\hat{\sigma}_{\scriptsize{buoy}}$ therefore requires an increase of $\sigma_{\delta_{AB}}^{2}$ or of $c_{AM}$"
- Problem: By Eq. A3, an increase of the true buoy error variance σ²_buoy also raises σ̂_buoy, and the sentence omits it. As written, it implies the buoy instrument error cannot change between strata.
- Proposed: "An increase of $\hat{\sigma}_{\scriptsize{buoy}}$ therefore requires an increase of $\sigma_{\scriptsize{buoy}}^{2}$, of $\sigma_{\delta_{AB}}^{2}$ or of $c_{AM}$, or a decrease of $c_{\delta_{AM}\delta_{AB}}$."

### D31 · claim · optional · SUSPECTED
- File: 15_appendix_area_terms.tex:21 and 37
- Quote: "extended so that the error terms are also uncorrelated with $\delta_{AM,j}$"
- Problem: Line 37 places cloud missed by the mask in ε^MODIS. Invalid cells are mostly cloud, so undetected cloud and partial coverage δ_AM both grow near cloud and are unlikely to be uncorrelated. The assumption is probably violated in exactly the strata where δ_AM ≠ 0. This does not affect the headline (all-valid) set, but it weakens the "raises the MODIS estimate alone" reading for the NaN-count strata.
- Proposed: Add after "…raises the {\modis} estimate alone": ", although near cloud it is unlikely to be uncorrelated with $\delta_{AM,j}$, and their covariance would add to the {\modis} estimate as well."

### D32 · xref · should · VERIFIED (house rule)
- File: 15_appendix_area_terms.tex:47; table row at line 61
- Quote: "The mismatch between the two satellite areas adds" / "Shared satellite error"
- Problem: The house rule calls AMSR-E and MODIS sensors, not satellites.
- Proposed: "The mismatch between the two sensor areas adds…" and "Shared sensor error".

### D33 · clarity · optional · VERIFIED
- File: 15_appendix_area_terms.tex:47
- Quote: "Only if it leaves the differences with the buoy unaffected, that is if"
- Problem: The conditions are correct; they are both necessary and sufficient. But "unaffected" does not say relative to what, and the satellite area mismatch still enters V_AB and V_MB through Var(δ_CA) and Var(δ_CM).
- Proposed: "Only if the satellite area terms leave the variances of the differences with the buoy unchanged, that is, $\mathrm{Var}(\delta_{CA}-\delta_{CB}) = \mathrm{Var}(\delta_{CB}) = \mathrm{Var}(\delta_{CM}-\delta_{CB})$, which is equivalent to $\mathrm{Var}(\delta_{CA}) = 2\,\mathrm{Cov}(\delta_{CA},\delta_{CB})$ and $\mathrm{Var}(\delta_{CM}) = 2\,\mathrm{Cov}(\delta_{CM},\delta_{CB})$, does…"

### D34 · number · optional · SUSPECTED
- File: 13_appendix_across_track.tex:25
- Quote: "near nadir each \ac{L2eqa} cell averages some 80 1\,km pixels"
- Problem: A 10 km × 10 km cell at nadir holds about 100 1 km pixels. Section 4 (`04_background.tex`) gives a median of 54 *valid* pixels per cell. "Some 80" fits neither without explanation.
- Proposed: Check the number. If it is the nadir pixel count of the L2eqa geometry, keep it. Otherwise: "…even though each \ac{L2eqa} cell averages a median of 54 valid 1\,km pixels (Section~\ref{sec:background})". Also put "80" in `\num{}` or rephrase to avoid "80 1 km" ("some 80 pixels of 1\,km").

### D35 · claim · optional · VERIFIED
- File: 13_appendix_across_track.tex:25
- Quote: "coherent over at least 10\,km and is not reduced by spatial averaging, which again points"
- Problem 1: The convolved (footprint-averaged) curve shows the same nadir-to-edge rise. That implies coherence over the footprint scale (tens of km), not merely ≥10 km, so the conclusion is weaker than the evidence allows.
- Problem 2: "again" refers back to an argument in §7.5, which the appendix reader may not have read.
- Proposed: "…is therefore coherent over scales at least as large as the {\amsre} footprint and is not reduced by spatial averaging, which, as in Section~\ref{sec:discussion_mechanisms}, points to retrieval errors as opposed to instrument errors." The nadir-to-edge shape is also what a view-angle (path-length) dependence of the atmospheric correction would produce; this could be added as the candidate.

### D36 · clarity · optional · VERIFIED
- File: 13_appendix_across_track.tex:21 (caption)
- Quote: "are used, without latitude adjustment"
- Problem: "Latitude adjustment" is not defined anywhere in my files.
- Proposed: Define it in a clause, or delete it.

### D37 · clarity · optional · VERIFIED
- File: 13_appendix_across_track.tex:21 (caption)
- Quote: "pooled over each band, the finer the {\modis} field, the larger $\sigma_{\scriptsize\amsre}$"
- Problem: At 15°S–15°N the three representations give almost identical σ_AMSR-E and σ_buoy (Fig. A1, third column), so "each band" overstates.
- Proposed: "…pooled over each band outside $15^{\circ}$S--$15^{\circ}$N, the finer the {\modis} field, …"

### D38 · claim · optional · VERIFIED
- File: 08_discussion.tex:46
- Quote: "whatever the sign of such an error's correlation, the true value cannot exceed that bound"
- Problem: The upper bound also rests on c_AB = c_MB = 0 (§5.3, "it is not tested here"). The hedge is load-bearing elsewhere but missing here.
- Proposed: "…the true value cannot exceed that bound, provided the buoy error is uncorrelated with the sensor errors (Section~\ref{sec:methodology_3way})."

#### Checked and found consistent (no entry)
- No live "recovered" in my three files.
- No live "satellite" used for AMSR-E/MODIS in §7 or Appendix A; the only instances are in Appendix B (D32).
- All `\ref` targets resolve to what the sentences say, apart from D8 and D28. "fourth independent source discussed in Section~\ref{sec:conclusion}" is correct: §8 discusses four-way collocation.
- §7.2: 0.309 and N = 297,618 match Table 2 Night. Buoy values 0.22/0.23 match 0.233. O'Carroll 0.42 and Tsamalis 0.47 both exceed the upper bound of 0.387.
- §7.4: 0.067 and 0.018 °C² match Fig. 6 (0.270→0.374, 0.317→0.344), and so does the difference of about 0.05. The 0.21 °C² from Fig. 5 night (σ_A 0.275→0.481, σ_M 0.286→0.166) gives 0.156 + 0.054 = 0.210.
- §7.5 hedging at the opening ("advanced as hypotheses … establish none of them") is good. Lines 132–133 and 139 are hedged appropriately.
- Appendix B: Eqs. A2, A3 and A4 are algebraically correct. A3 reduces to Eq. (6) when δ_AM = 0. Table A1 matches A3.
- No hard-coded section numbers typed as text in live paragraphs.
