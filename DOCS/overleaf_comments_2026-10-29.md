# Overleaf comments of 2026-10-29 — responses

**Task #54 · session `1556_cornillon-laptop`, P125 · Claude, 2026-10-29**

Your Overleaf edits came in as commit `f851d3d` ("LATEX/: Overleaf edits up to a39b9d5…").
Part 1 checks the edits you made. Part 2 takes your red comments in the order they appear in
the PDF and gives, for each, the text it was attached to, your comment verbatim, my response
and what I changed. Every addressed red comment has been removed from the source; the one
still waiting on you (C7) is still red in the PDF. Removed or replaced manuscript text is kept as
`%P125` comments beside the new wording.

Numbers quoted below were read from the files or from runs made today, as stated in each
entry; none is from memory.

## Part 1 — your edits

**§6.1, day–night paragraph.** "However, the two analyses differ in how wind speed is
controlled" — fine. "…a dependence on latitude, which is evident in the figures of Section 6.5"
— right section (I checked `main.aux`: §6.5 is `sec:results_spatial`), but typed as "6.5". I
replaced it with `\ref{sec:results_spatial}` so it follows renumbering.

**§6.1, Gentemann paragraph.** "…discussed in Section 6.2" — same: correct, now
`\ref{sec:results_bounds}`. This sentence was then rewritten for C4 below.

**§6.1, AATSR discussion, "South of 35°S…".** Your sentence: "South of 35°S their range,
0.5–0.6 K, sits about 0.1 K above ours, 0.409–0.513 K with much of it exceeding our upper
bound." The content is right (their 0.5–0.6 against our recovered 0.409 and upper bound
0.513; most of their range is above 0.513). Two small fixes: a comma after "0.513", and our
values in °C, as everywhere else in the paragraph (theirs stay in K as published).

**§6.1, AATSR discussion, "Two differences of method…".** "…act in the direction of the
differences between the AATSR and MODIS analyses" — fine; `\ac{MODIS}` changed to the
`{\modis}` macro used everywhere else.

**§6.1, AATSR discussion, last sentence.** Your addition "…less likely to be correlated in
addition to which the AATSR atmospheric corrections are superior to those of MODIS." —
reworded under C6 below.

**§6.2, "Headline σ values as lower (upper) bounds".** You commented out the orange
`\superfluous{The magnitude of the bias is quantified by Figure…}` sentence (8%, 14%, 18% at
`r_AM = 0.2`). Your `%` comments out the rest of that source line, so the whole sentence is
gone from the PDF, which I take to be what you meant. Nothing else on that line was lost.

**§6.2, "A companion upper bound from the buoy variance".** You un-oranged "The
corresponding pairwise bound on the buoy, … = 0.355 °C, is far weaker than the recovered …
0.232 °C…". Fine; braces balance and it builds.

## Part 2 — your red comments

### C1 · Figure 1 (`fig:residual_distribution`), caption

**Your comment:**

> I would remove the mean and sigma values defining the Gaussian fit from the left hand panel
> so that the legend doesn't cover the top of the curve. Add the mu and sigma to the caption. I
> would also add a black curve to the left and center panels showing the Gaussian fit to the
> clipped values. Add the mu and sigma for this fit to the caption as well. I would also color
> the portion of the bins in the left and center panel for the fraction of values lost in the
> clipping, green, with the appropriate comment in the caption. Finally, I would color the
> clipped dots in the right panel green.

**Done, all five.** `ISSUE_ANALYSES/Matlab/plot_residual_distribution.m` now runs the
iterative 3σ clip itself (`iterative_clip`) and reproduces the headline: 9 iterations,
2,484,326 retained, 1.47% removed. From that run:

```
all values       mu = -0.0209   sigma = 0.4656   N = 2,521,372
retained values  mu = -0.0305   sigma = 0.4182   N = 2,484,326
clip bounds      -1.285 to 1.224 °C
```

- Left and centre panels: bins stacked blue (retained) and green (removed); red curve =
  Gaussian of all values; black curve = Gaussian of the retained values, scaled by their share
  of the sample (0.985) so it is on the same density scale. Legend has no numbers.
- Right panel: removed quantiles green.
- **One change you did not ask for:** the dashed orange lines in the Q–Q panel were ±3σ of
  *all* values (μ ± 3σ = −1.42 / 1.38 °C). I moved them to the final clip bounds (μ ± 3σ of the retained
  values, −1.285 / 1.224 °C), so that the green dots start exactly at the lines. With the old
  lines, green dots would have begun inside them. The caption says so.
- The green is barely visible in the linear panel (the removed tails are at densities below
  0.01); it is clear in the log panel.
- Caption now: "…(Left) linear-scale histogram; the green part of each bin is the values
  removed by the iterative 3σ clip of Section 5.4 (1.5% of the sample). The red curve is the
  Gaussian with the mean and standard deviation of all values (μ = −0.021, σ = 0.466 °C), the
  black curve that of the retained values (μ = −0.031, σ = 0.418 °C), scaled to their share of
  the sample. … (Right) … the removed values in green; dashed orange lines mark the final clip
  bounds, μ ± 3σ of the retained values."

### C2 · §5.4, after "removes 1.5% of the pre-clip sample."

**Your comment:**

> A simple reference to the black curves and green bars/dots, which I suggest adding to Fig. 1
> should go here.

**Done:** "The removed values are shown in green in Figure 1, beside the Gaussian of the
retained values."

### C3 · §6.1 estimator paragraph, "Rejecting the extreme residuals (clipping) and down-weighting them (MAD)"

**Your comment:**

> should we say 'including but' here? My sense is that the important difference is that the
> extreme residuals have been included only not weighted as significantly as they are in the
> unclipped version. My concern is that by excluding or down-weighting we are, to some extent,
> doing the same thing?

**Response.** Yes, and that is the point of the comparison rather than a weakness of it. Both
estimators limit the influence of the tails; they differ in how — one excludes, the other
includes with bounded weight. Their agreement says the answer does not depend on *how* the
tails are suppressed; the unclipped value, which gives the tails full weight and is
0.02–0.05 °C higher, is the contrast that says the tails matter at all. Together those are what
license "set by the nearly Gaussian core".

**Changed** to your wording: "Removing the extreme residuals (clipping) and including them
with reduced weight (MAD) therefore reach nearly the same answer…"

### C4 · §6.1 Gentemann paragraph, "The higher buoy σ in the present study is consistent with the representativeness contribution…"

**Your comment:**

> I'm not sure that agree that the higher buoy values in our study are due completely to the
> representativeness issue. I'm guessing that part of the difference is that the mean sigmas of
> Gentemann's satellite sigmas is higher than the the mean sigmas of ours, which, I think would
> tend to depress her buoy sigmas?

**Response.** Partly right, and the mechanism is sharper than "higher satellite σ". A higher
satellite σ *by itself* does not move the recovered buoy σ: if `σ_A²` rises by `x`, then
`V_AM` and `V_AB` both rise by `x`, and the third line of Equation (5) is unchanged. What does
move it is variance that enters `A−M` alone. Gentemann et al. did not match the MODIS area to
the AMSR-E footprint (the paragraph already says so), so a mismatch variance `v` enters
`V_AM` only, and Equation (5) gives

```
sigma_A^2 -> sigma_A^2 + v/2
sigma_M^2 -> sigma_M^2 + v/2
sigma_B^2 -> sigma_B^2 - v/2
```

So the same unmatched areas that the paragraph already blames for her higher `σ_MODIS` also
lower her buoy σ — your intuition, with the specific cause.

**Changed** (old sentence kept as a comment): "The higher buoy σ in the present study has two
likely sources. One is the representativeness contribution discussed in Section 6.2. The other
is the mismatch between the satellite areas of the L3 analysis, which adds variance to the
AMSR-E-minus-MODIS difference alone; by Equation (5) half of such a variance is added to each
satellite variance and half is subtracted from the buoy variance, so the mismatch that raises
the L3 `σ_MODIS` also lowers the L3 `σ_buoy`."

**Knock-on change:** the last sentence of "Representativeness contribution to `σ_buoy`" (§6.2)
called representativeness "the most likely explanation" for our 0.23 vs her 0.20, through a
mechanism ("L3 averaging absorbs the representativeness mismatch into the gridded satellite
value") that I do not think holds: in her L3 cells both satellites still share a grid cell
against a point buoy, so that mismatch still lands on the buoy. Now: "It is one of the two
likely sources, discussed in Section 6.1, of the gap between our 0.23 °C and the 0.20 °C
reported by Gentemann [1]." Old sentence kept as a comment. **This changes a claim — see ASK 2
in the session reply.**

### C5 · §6.1 AATSR discussion, "North of 35°S they agree (≈0.3 K against 0.297 °C); if the errors of AMSR-E and the AATSR are uncorrelated…"

**Your comment:**

> Remove the remainder of this sentence. I'm guessing that the AMSR-E and AATSR values could
> be slightly correlated although much less so that AMSR-E and MODIS but we don't get much out
> of this statement so I don't think that it is worth the potential push back nor the space.

**Done.** The sentence now ends at "(≈ 0.3 K against 0.297 °C)."; the rest is kept as a
comment.

### C6 · §6.1 AATSR discussion, "…the AATSR atmospheric corrections are superior to those of MODIS."

**Your comment:**

> Look for a reference to the last comment.

**Response.** I found no paper that compares AATSR and MODIS SST atmospheric correction
head-to-head. What is well documented is that the ATSR **dual-view** correction is more
robust to aerosol than **single-view** retrievals, which is what MODIS uses. Two papers, both
checked against Crossref today and added to `refs.bib`:

- Brown, Harris, Mason & Závody (1997), *New aerosol robust sea surface temperature
  algorithms for the along-track scanning radiometer*, JGR Oceans 102(C13), 27973–27989,
  doi 10.1029/97JC01192 — single-look retrievals 0.67 K cooler than dual-look on average
  around the British Isles in 1992, the difference attributed to aerosol (Pinatubo).
- Murray, Allen, Mutlow, Závody, Jones & Forrester (1998), *Actual and potential
  information in dual-view radiometric observations of sea surface temperature from ATSR*,
  JGR Oceans 103(C4), 8153–8165, doi 10.1029/97JC02180 — dual-view retrieval reduces
  atmospheric signatures relative to single view.

I read the abstracts only (via EarthRef), not the full papers.

**Changed**, because "superior to those of MODIS" claims more than these support: "…are less
likely to be correlated; in addition, the dual-view atmospheric correction of the AATSR is
more robust to aerosol than single-view retrievals such as that of MODIS [Brown 1997; Murray
1998]."

### C7 · §6.2, the `\paragraph{…}` run-in headers

**Your comment** (still red in the PDF):

> Although I found these headers to be helful while I was reading this manuscript, I don't
> think that they are standard in the published literature and, more importantly, they are not
> used consistently throughout this manuscript.

**Response.** Agreed on both counts. Live `\paragraph` headers (some may sit inside `\iffalse`
blocks; I have not separated those): 10 in §6, 7 in §7, 1 in §8, 5 in Appendix A. They are
uncommon in *Remote Sensing* papers and are used in some subsections and not others. Removing
them means folding each header's content into its paragraph's first sentence where the
paragraph needs it — e.g. "Representativeness contribution to `σ_buoy`." is already said by the
paragraph's own text, while "Limitations." in §7 would need an opening clause. **Not done —
ASK 1 in the session reply**, since it touches every section.

**Done in P126**, after your yes. Every live header is gone: eight in §6, six in §7, one in §8
(the five in Appendix A are in `12_appendix_region_season.tex`, which is not in the build, and
three more sit inside `\iffalse`). Each is kept as a `%P126 … run-in header removed:` comment
above its paragraph. Where the paragraph's first sentence did not carry the header's content,
it now does:

- §6.3 wind paragraph: "Wind speed affects the recovered `σ_AMSR-E` as well as the bias."
- §6.4 strict-vs-lenient paragraph: "The sensitivity of the headline values to the 3×3 screen
  is tested by relaxing it."
- §7 first paragraph: "The two analyses differ" became "The present analysis and that of
  Gentemann et al. (2014) differ".
- §7 "Three quantities should be kept distinct" gained "in reading the stratified values".
- §7 "The following are advanced as hypotheses" became "The mechanisms below are advanced as
  hypotheses for the stratified pattern".
- §8 "Two natural extensions" gained "of this work".

The rest, including "A companion upper bound from the buoy variance.", needed nothing.

### C8 · §6.2 "Headline σ values as lower (upper) bounds", after "some non-zero `r_AM` is physically expected."

**Your comment:**

> The lower bound is actually not the lower bound, sigmas can be slightly lower due to
> sampling error. I think that it is important that we include a comment here that, for the
> headline values, the sampling error is likely to be much smaller that that due to the
> correlation in AMSR-E and MODIS errors, hence it is very close to a lower bound but that for
> other three-way analyses discussed in other sections, such as that on the geographic
> distribution the sampling error could result in a lower value. We could, at this point, just
> say the first part and leave the comment with regard to it potentially being significantly
> lower for the sections in which that is the case?

**Response.** Right. I bootstrapped the headline table (new script
`ISSUE_ANALYSES/Matlab/headline_bootstrap_bounds.m`, 200 resamples, seed 1, N = 2,484,326):

```
sigma_A  0.3206   bootstrap SD 0.00020
sigma_M  0.2685   bootstrap SD 0.00024
sigma_B  0.2323   bootstrap SD 0.00026
sd(A-B)  0.3959   bootstrap SD 0.00023
sd(M-B)  0.3551   bootstrap SD 0.00020
```

For scale, the comment you removed put the bias at `r_AM = 0.2` at about 8% of `σ_AMSR-E`,
≈ 0.026 °C — two orders of magnitude larger. **Caveat:** the bootstrap treats matchups as
independent. They are not (same orbit, same buoy, same weather), so the true sampling error
is larger; a block bootstrap by orbit or by buoy would measure by how much. It would have to
be roughly 100 times larger to matter here, which I doubt but have not shown. The text says
"treating the matchups as independent" so as not to claim more.

**Added, first part only as you suggested:** "Sampling error could also place a recovered value
below the true one, but for the headline values it is negligible: treating the matchups as
independent, the bootstrap standard deviation of each is 0.0002–0.0003 °C." The point about
the stratified solutions is left for the sections where it applies.

### C9 · §6.2 "A companion upper bound from the buoy variance", at its start

**Your comment:**

> Couldn't the upper bounds be a little higher due to sampling errors, similar to my comments
> related to the sampling error and the lower bound--a different set of tripet obs could result
> in a different σ(A-B)? Again small but...

**Response.** Yes, same answer: bootstrap SD 0.0002 °C for both `σ(A−B)` and `σ(M−B)` (table
under C8). **Added:** "These limits are the observed σ(A−B) = 0.396 and σ(M−B) = 0.355 °C,
each with a bootstrap standard deviation of 0.0002 °C, so the bracket…"

### C10 · §6.2, before "Any independent knowledge of the buoy error tightens the bound further: adopting a nominal drifting-buoy accuracy of 0.15 °C…"

**Your comment:**

> Yes, this is true but all of the analyses, ours, Gentemann's and the AATSR ones show about the
> same buoy sigma suggesting that it is a pretty good estimate of true value--the resolution and
> depth issues folded into the buoy error are still part of that error. If you agree then the
> following sentence doesn't add much at all.

**Response.** Agreed. The sentence assumes a buoy error (0.15 °C) that four three-way analyses
— 0.232, 0.20, 0.23, 0.22 — all put well above, so it tightens the bound using a number the
data argue against. **Removed** (kept as a comment). The sentence after it, on `σ_δ²` lowering
the limits further, still applies to the `c_AM ≤ 0.054` limits and stays.

An observation, not put in the text: the agreement you point to is also weak evidence that
`r_AM` is small. Our recovered buoy variance carries `+c_AM` (Equation 6); the AATSR analyses
have little or no shared satellite error, yet find nearly the same buoy σ. Read naively,
`0.232² − 0.22² ≈ 0.005 °C²`, i.e. `r_AM ≈ 0.06`. That is heavily confounded — different
years, buoy sets, gridding and mismatch terms — so I would not print it, but it points the same
way as the rest of the paper's evidence. It belongs to Task #15 (estimate the degree of
correlation) if you want it pursued.

### C11 · §6.2 "Representativeness contribution to `σ_buoy`", first sentence

**Your comment:**

> Is this really true? The spatial mismatch could have been partially represented in the
> satellite sigmas and partially in the buoy sigma, it simply makes more sense to put it all in
> the buoy sigma. Think of it this way: suppose the 3-way analysis was done with AMSR-E, L2eqa
> MODIS and buoy values. Then each we would take any one of the three as the reference value and
> include the representativeness contribution to AMSR-E for the the AMSR-E--MODIS size
> difference and similarly to the buoy for the buoy--MODIS size difference. Or, we could have
> chosen the buoy as the reference and... So, it's really not the 3-way formula that does this
> attribution, but us--it makes the most sense but is not mandated.

**Response.** The algebra does the attribution, and the choice of reference does not change
it; what is ours to choose is only what we *call* it. Your own example shows this. Write the
true SST at three scales — AMSR-E footprint `T50`, L2eqa cell `T10`, buoy point `Tp` — with
`T10 = T50 + d1` and `Tp = T10 + d2` (`d1`, `d2` independent, variances `v1`, `v2`). Then

```
A - M = eA - eM - d1          V_AM = sA^2 + sM^2 + v1
A - B = eA - eB - d1 - d2     V_AB = sA^2 + sB^2 + v1 + v2
M - B = eM - eB - d2          V_MB = sM^2 + sB^2 + v2
```

and Equation (5) gives

```
sA_hat^2 = sA^2 + v1
sM_hat^2 = sM^2
sB_hat^2 = sB^2 + v2
```

The AMSR-E-to-L2eqa mismatch lands on AMSR-E and the L2eqa-to-point mismatch on the buoy —
the observation whose scale differs from the other two — and the result is the same whichever
of the three you take as truth, because the recovered values depend only on the three
variances `V`. Taking the buoy point as truth instead turns `d1 + d2` into an error shared by
both satellites; Equation (5) then puts it on the buoy exactly as before. So in our setup,
where A and M refer to the same area, the point-vs-area mismatch is common to `A−B` and `M−B`
and absent from `A−M`, and it can only appear in the buoy term.

The old wording ("attributes any variance not shared with the other two observations to the
third") was loose, though, so I **rewrote** the first sentence to say exactly this (old one
kept as a comment): "Variance that appears in both differences with the buoy, A − B and
M − B, but not in A − M is assigned by Equation (5) to `σ̂_buoy`, whichever observation is
taken as the reference, and the spatial-representativeness mismatch between a point in-situ
measurement and the two satellite values, which refer to the same area, is variance of that
kind."

## Not done

- **The block bootstrap** that would test C8/C9's "treating the matchups as independent" —
  not run; only worth doing if a referee is likely to press it.
- **The `[[CITE: Zenodo DOI…]]`** red placeholder in the matchup-construction subsection of §5 and the old red "This is the figure I
  would remove" (inside `\iffalse`) are not yours from today and were left alone.
