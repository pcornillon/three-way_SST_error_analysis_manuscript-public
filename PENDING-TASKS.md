# PENDING-TASKS.md — `three-way_SST_error_analysis_manuscript`

**Every open task, mapped to the paper's objectives, with what is proposed for it.**

An index, not a record. **Status lives in `TASKS.md` alone** — this file carries no
`Status:` lines, so the two cannot disagree about where a task stands. What it adds is
the one thing `TASKS.md` does not say: which objective each task serves, and whether it
should be kept, parked or closed. Kept current by the rule in `CLAUDE.md`, "Pending-task
map".

## The paper's objectives (Peter, 2026-09-27)

- **O1** — the uncertainty on AMSR-E, and to a lesser extent on L2eqa MODIS and the buoys.
- **O2** — AMSR-E uncertainty by geography, day/night, wind speed and estimated cloud impact.
- **O3** — the spatial mismatch between buoy and satellite observations.
- **O4** — a bound on, or a quantitative understanding of, the AMSR-E/MODIS error
  correlation.

The paper stays a three-way of all three sources, with AMSR-E as the emphasis (D60).

## Open tasks

Mapped 2026-09-27 from task titles and status lines, not from re-reading each task. The
**Proposed** column is Claude's; **Peter's call** is blank until he marks it.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 7%;">
<col style="width: 41%;">
<col style="width: 13%;">
<col style="width: 26%;">
<col style="width: 13%;">
</colgroup>
<thead>
<tr>
<th align="left">Task</th>
<th align="left">Title</th>
<th align="left">Serves</th>
<th align="left">Proposed</th>
<th align="left">Peter's<br>call</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>#66</td>
<td>Withdraw the lower-bound reading of the satellite σ (D89)</td>
<td>O1</td>
<td>keep</td>
<td>yes (2026-11-06)</td>
</tr>
<tr style="background:transparent;">
<td>#65</td>
<td>Regenerate the paper on one matchup per buoy per orbit (D87)</td>
<td>O1, O2</td>
<td>keep</td>
<td>yes (2026-11-05)</td>
</tr>
<tr style="background:transparent;">
<td>#64</td>
<td>Regenerate the paper on one matchup per satellite cell (D85)</td>
<td>O1, O2</td>
<td>keep</td>
<td>yes (2026-11-04)</td>
</tr>
<tr style="background:transparent;">
<td>#63</td>
<td>Sampling uncertainty by orbit-clustered bootstrap</td>
<td>O1, O2</td>
<td>keep — matchup bootstrap understates the SD by ~2×</td>
<td>yes (2026-11-04)</td>
</tr>
<tr style="background:transparent;">
<td>#53</td>
<td>Replace the orbit-position stratification with latitude bands</td>
<td>O2</td>
<td>keep — shorter and clearer; binning choice first</td>
<td>yes (2026-10-26)</td>
</tr>
<tr style="background:transparent;">
<td>#50</td>
<td>Natural- vs nearest-neighbour AMSR-E σ in bins of local SST gradient</td>
<td>O1</td>
<td>keep — decides whether native-L2 σ_AMSR-E is reported</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#47</td>
<td>Attribute the manuscript's ideas to Peter and Claude</td>
<td>—</td>
<td>keep — feeds the GenAI-contribution appendix</td>
<td>yes (2026-10-12); redo after the revisions (2026-10-28)</td>
</tr>
<tr style="background:transparent;">
<td>#46</td>
<td>Name the three MODIS representations consistently</td>
<td>O1</td>
<td>keep — in progress 2026-10-12</td>
<td>yes (2026-10-12)</td>
</tr>
<tr style="background:transparent;">
<td>#45</td>
<td>Shorten the manuscript</td>
<td>O1–O4</td>
<td>keep — orange candidates marked; structural cuts need Peter</td>
<td>orange-mark the fluff (2026-10-09)</td>
</tr>
<tr style="background:transparent;">
<td>#44</td>
<td>Put the σ̂ equations with mismatch and covariance terms into the manuscript</td>
<td>O3, O4</td>
<td>keep — drafted and follow-ons applied 2026-10-07; close on Peter's review</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#49</td>
<td>Make the proximity-masked matchups the headline, with five regions (revises #48)</td>
<td>O1, O2</td>
<td>keep — Peter adopted the mask 2026-10-19; numbers and figures, then the manuscript lane's text</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#38</td>
<td>Move the manuscript onto the natural-neighbour AMSR-E field</td>
<td>O1</td>
<td>keep — critical path</td>
<td>MATLAB, on this laptop, tonight (D63, 2026-10-07)</td>
</tr>
<tr style="background:transparent;">
<td>#32</td>
<td>Validate the D56 natural-neighbour rebuild</td>
<td>O1</td>
<td>close — purpose met</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#2</td>
<td>Are the bootstrap σ uncertainties too small?</td>
<td>O1</td>
<td>keep</td>
<td>keep for now; may pull after reading the full draft (2026-10-09)</td>
</tr>
<tr style="background:transparent;">
<td>#29</td>
<td>Rewrite §7.1 <i>Robustness across estimators</i> from D45–D47</td>
<td>O1</td>
<td>keep</td>
<td>Claude to draft (2026-10-09); drafted, awaiting his read</td>
</tr>
<tr style="background:transparent;">
<td>#7</td>
<td>Revisit: &gt;3σ outliers near AMSR-E NaN regions</td>
<td>O1</td>
<td>park — already deferred</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#17</td>
<td>Stacked layout for the region × season σ figure</td>
<td>O2</td>
<td>close — confirmed by Peter</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#19</td>
<td>What makes R6 anomalous in JJA?</td>
<td>O2</td>
<td>park — unless it changes S4</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#9</td>
<td>Annual and seasonal orbit-position dataset generators</td>
<td>O2</td>
<td>park — likely superseded by #20</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#13</td>
<td>The trend and seasonal comparison itself</td>
<td>O2</td>
<td>park — depends on #9</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#8</td>
<td>Variance of AMSR-E and MODIS relative to in-situ SST</td>
<td>O1 / O3?</td>
<td>unclear — Peter to say</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#42</td>
<td>Scope the 1 km MODIS error paper</td>
<td>paper 2</td>
<td>keep — settle home and mask before drafting</td>
<td>own repo when this paper is ready; MODIS_L2 gets an evaluation subset (D62, 2026-10-01)</td>
</tr>
<tr style="background:transparent;">
<td>#41</td>
<td>Is pooled small-scale-minus-large-scale SST symmetric?</td>
<td>O3</td>
<td>keep — decide whether to separate cloud from ocean</td>
<td>paper 2 (D61, 2026-10-01)</td>
</tr>
<tr style="background:transparent;">
<td>#40</td>
<td>Rewrite <code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_algebra.md</code> with scale-explicit notation</td>
<td>O3, O4</td>
<td>keep — close once Peter has reviewed it</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#39</td>
<td>sd(MODIS−buoy) against 3×3 clear fraction and central-cell std</td>
<td>O3, O1, O2</td>
<td>keep — into the manuscript (session <code style="background:transparent; padding:0; border:none; border-radius:0;">3c925aba</code> P12)</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#34</td>
<td>Three-way with the 1 km MODIS pixel nearest the buoy</td>
<td>O3 / paper 2</td>
<td>split — scale comparison here, stratified 1 km error to paper 2</td>
<td>paper 2 (D61, 2026-10-01)</td>
</tr>
<tr style="background:transparent;">
<td>#35</td>
<td>Locate the MODIS scale optimum against the buoy</td>
<td>O3</td>
<td>keep</td>
<td>paper 2 (D61, 2026-10-01)</td>
</tr>
<tr style="background:transparent;">
<td>#14</td>
<td>Correlated uncertainties</td>
<td>O4</td>
<td>keep</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#15</td>
<td>Estimate the degree of correlation</td>
<td>O4</td>
<td>keep — least advanced</td>
<td></td>
</tr>
<tr style="background:transparent;">
<td>#27</td>
<td>Split §2 into scientific and methodological contributions</td>
<td>framing</td>
<td>keep — now under D60</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#69</td>
<td>Evaluate RSS's per-pixel SSES error against the three-way σ_AMSR-E</td>
<td>O1</td>
<td>keep — decide this paper or a new one</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#70</td>
<td>Full review of §1–§7 and appendices: grammar, structure, references, figure numbers, support for claims</td>
<td>all</td>
<td>keep — precedes #71</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#71</td>
<td>Rewrite §8 Conclusions and the Abstract to match the reworked paper</td>
<td>all</td>
<td>keep — after #70</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#73</td>
<td>README, column dictionary and example for the matchup tables on Zenodo</td>
<td>all</td>
<td>keep — goes with the Zenodo deposit (B1)</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#75</td>
<td>Three-way σ by AMSR-E water vapour, and the Gentemann (2014) low-vapour correction</td>
<td>O1, O2, O4</td>
<td>keep — Brahim's review; vapour columns in all ten matchup files (2026-11-23); σ by vapour next</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#76</td>
<td>Say in §6.5 whether the σ drift over the record</td>
<td>O1</td>
<td>keep — awaiting Peter's reread</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#78</td>
<td>Regenerate every number in the paper with the vapour-corrected AMSR-E SST</td>
<td>O1, O2, O4</td>
<td>keep — Peter asked for it (P1110); its input, the vapour columns from #75, is ready (2026-11-23)</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#79</td>
<td>AMSR-E − buoy, then the three-way σ, against water vapour and cloud liquid water</td>
<td>O1, O2</td>
<td>keep — Peter asked for it (P1160)</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#83</td>
<td>Figures and Conclusions after the 30 Nov discussion with Chelle Gentemann</td>
<td>O1, O2</td>
<td>keep — Peter asked for it (P1208–P1209)</td>
<td></td>
</tr>

<tr style="background:transparent;">
<td>#84</td>
<td>Public repo brought up to date, then archived on Zenodo with a DOI</td>
<td>O1</td>
<td>keep — Peter asked for it (P1212)</td>
<td></td>
</tr>

</tbody>
</table>

## Parked

None yet. A task Peter parks moves here, with the date.
