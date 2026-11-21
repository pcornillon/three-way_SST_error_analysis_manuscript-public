<!-- CONTRACT: Task #47 working table. Regenerate from the session logs if the manuscript changes. -->
# GenAI contribution attribution — `three-way_SST_error_analysis_manuscript`

**Where Claude contributed to the manuscript — to the ideas, to the processing, or to the writing — and how much.** Task #47, drafted 2026-10-12; work columns added the same day (D71).

## How this was made

- **Ideas.** Candidate ideas were taken from §2's contribution list and from every section and paragraph heading of `LATEX/main.tex` as built on 2026-10-12. Ideas found in the logs and present in the text were added; ideas that went only to `DOCS/` or to the planned 1 km paper (D61) are excluded.
- **Baseline.** Anything already in the manuscript at commit `4cffce9` (2026-07-20) — which differs from the 2026-07-06 Overleaf import only by two edits in §7 — predates the session logs and is marked **h, 100/0**. That text was written by the authors (the backmatter credits A.M. with the original draft and analysis); the logs cannot apportion it between them.
- **Attribution.** Every session log in `SESSIONS/` (28 logs, 2026-07-21 to 2026-10-12) was read by Claude subagents, one per block of logs, against a common idea list; the 2026-08-06 logs, which lack verbatim prompts, were checked against the Stop-hook transcripts. Each report gave the first prompt where the idea appears, who proposed it, quoted evidence and an estimated split; the reports were merged here, and three attributions were spot-checked against the logs and git history.
- **Two splits (D71).** *Idea h/c* is the share of the idea's origination: Claude running an analysis Peter asked for counts toward Peter; a result, interpretation or correction Claude found and proposed counts toward Claude. *Work h/c* is the share of the work — analysis, drafting and revision together; Peter's direction counts only where the logs show him running code, writing equations or text, or editing the `.tex` himself, not for approval. For pre-log rows, h includes the authors' original pipeline and text, weighed against Claude's later regeneration (Task #38). Both splits are estimates, rounded to 5, and are not measurements.
- **A D R.** Who did the analysis (code written and run), the first draft of the passage, and later revision: h, c, b (both), or – (none). Work evidence is the *Work:* clause in the last column; it was gathered by two Claude subagents from the logs, the four manuscript commits without a Claude co-author line (`baeeb71`, `e3797b3`, `4cdcb6a`, `86b3e9e`), and word-diffs of each section against `4cffce9`.
- **Markers (D73).** Each row is classed by the most important kind of contribution Claude made to it, in Peter's order ideas > processing > editing. **i*n***: Claude originated part of the intellectual content — a result, interpretation, derivation, or a correction of a published result (16 rows, 14 of them marked in the manuscript). **p*n***: the idea was Peter's or the authors' and Claude's contribution was computation or a check (9 rows). **R**: Claude's contribution was the Task #38 regeneration of every number, table and figure, covered by one statement in the appendix rather than a marker (11 rows). **E**: wording or terminology only, covered by the appendix statement on writing (3 rows). i*n* and p*n* are numbered separately, in the order each idea is first developed in the manuscript as built on 2026-10-13 after §2 was removed (D72), within a subsection by position in the text; the abstract does not count. Borderline calls, accepted by Peter: i10 (Claude's finding changed a headline value) as i; p2 and p8 (small corrections inside Peter's ideas) as p; p3, the correlated-error Monte Carlo, moved from E to p on 2026-10-14 for the same reason — Claude's ratio algebra in §5.6 (Peter, P9). *Where* uses the section numbers of that build, and its first entry was checked against the text for every marked row on 2026-10-14 (two moved: the Tsamalis comparison is first developed in §6.1, the whole-season period first stated in §5.7); section numbers inside *Evidence* are as they stood when the logged work was done, one higher than now for §3 onward. Only R and E rows lack an in-text marker. Labels carry no hyphen because a superscript i-3 reads as i minus 3. **Renumbered 2026-10-20** (Peter, LOG P444 and P449): the two R6 ideas were taken out of the manuscript when R6 was merged into R5 (D76); their rows are kept here as `i (removed)`, with no marker, and the other ideas were renumbered i1–i14 in the same order (old i3–i11 → i2–i10, old i13–i16 → i11–i14). The numbers in the borderline-calls sentence above are the new ones. Expected to change again when ChatGPT's attribution is merged.
- **Prompts.** Every logged prompt whose prompt or response develops, computes, tests, drafts, revises, corrects or debates the idea — not bookkeeping, and not a passing mention. Found by six Claude subagents, each reading one block of `SESSIONS/` entry by entry (2026-10-14), merged with the prompts cited in *Evidence*. Numbers are the project-wide running numbers of `LOG.md` (D60); 20 prompt–idea links point to prompts that have no `LOG.md` row and are cited by session date and number instead ("no LOG row"). ⚙ background turns are not listed. Which prompts count is a judgement, and a prompt can serve several ideas.
- **Evidence key.** `0807 P55` means `## P55` in the session log starting on 2026-08-07 (`SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`); where two logs start the same day the start time is added (`0806_1502`). `D##` refers to `DECISIONS.md`; ⚙ is a background turn.
- **Only ideas Claude touched are listed.** A row where Claude contributed neither to the idea nor to the work is omitted (Peter, 2026-10-13); two were dropped, GUM terminology (§3) and the MODIS and AMSR-E error budgets (§4). An idea no longer in the manuscript is also omitted (Peter, 2026-10-14): "Contributions split into scientific and methodological" went with §2 (D72).
- **No idea is pure c.** Every Claude-originated item answered a question Peter asked or a task he set; the lowest human idea share is 20 %.
- **Totals** (unweighted means over rows). Claude's idea share: 30 % over all 39 rows, 49 % over the 24 post-log rows, with Claude the majority on 13 of them. Claude's work share: 59 % over all rows, 23 % over the 15 pre-log rows, 82 % over the 24 post-log rows, with Claude the majority on all 24. Of 1,395 manuscript lines changed in 53 commits since `4cffce9`, 1,179 (49 commits) carry Claude's co-author line and 216 (4 commits) do not — counted by `git show --numstat`; this counts who typed the text, so wording Peter dictated in a prompt counts as Claude's.

## Table

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 19%;">
<col style="width: 9%;">
<col style="width: 6%;">
<col style="width: 7%;">
<col style="width: 7%;">
<col style="width: 6%;">
<col style="width: 13%;">
<col style="width: 33%;">
</colgroup>
<thead>
<tr>
<th align="left">Idea</th>
<th align="left">Where</th>
<th align="center">Marker</th>
<th align="center">Idea h/c</th>
<th align="center">Work h/c</th>
<th align="center">A D R</th>
<th align="left">Prompts</th>
<th align="left">Evidence</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>Natural-neighbour AMSR-E regridding</td>
<td>§4.2</td>
<td align="center">i1</td>
<td align="center">60/40</td>
<td align="center">25/75</td>
<td align="center">b c c</td>
<td>P71–P72, P167–P172, P180–P181, P183–P184, P187–P188, P192, P201–P206, P210–P211, P218–P219, P222, P225–P227, P229–P230, P232–P240, P242–P244, P247–P249, P252–P253, P255, P346, P373, P411, P413–P417; no LOG row: 0829_1230 P43, 0829_1230 P45, 0829_1230 P46, 0829_1230 P47, 0829_1230 P48, 0926_1723 P12</td>
<td>Peter raised regridding, suspected and proved nearest was used (0807 P15–P16; 0829 P37–P43, D56); Claude found the inconsistent pipelines, the longitude defect and that natural screens bad AMSR-E (0912 P2–P3). <em>Work:</em> Peter ran his own regridding test (0829 P43); Claude built the natural-neighbour matchups (0908 P12).</td>
</tr>
<tr style="background:transparent;">
<td>R6 is the west (left-of-track) half-swath</td>
<td>§5.7, §6.5</td>
<td align="center">i (removed)</td>
<td align="center">25/75</td>
<td align="center">10/90</td>
<td align="center">c c c</td>
<td>P382–P384</td>
<td>Claude found the side was wrong; Peter specified the footnote (1009 P12–P13). <em>Work:</em> Claude's check and text (1009 P12; 4044dc8).</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">ΔT_3x3</code> homogeneity stratification</td>
<td>§5.8</td>
<td align="center">i2</td>
<td align="center">60/40</td>
<td align="center">15/85</td>
<td align="center">c c c</td>
<td>P132–P135, P142, P155, P157–P165, P336, P373, P375, P385; no LOG row: 0829_1230 P31</td>
<td>Peter's idea and aim (0829 P4); Claude: lower-bound caveat, 0.005 °C quantum, clip convention (D48–D49). <em>Work:</em> Claude's scripts and runs; Peter wrote the correction formula (0829 P30).</td>
</tr>
<tr style="background:transparent;">
<td>Tsamalis's test confounds wind with latitude</td>
<td>§6.1, §6.3</td>
<td align="center">i3</td>
<td align="center">40/60</td>
<td align="center">15/85</td>
<td align="center">c c b</td>
<td>P373, P375</td>
<td>Peter's conclusion; Claude's explanation from Tsamalis Fig. 8b (1009 P2). <em>Work:</em> Claude's reading and text; Peter rearranged the paragraph (86b3e9e).</td>
</tr>
<tr style="background:transparent;">
<td>Across-track test: A−B odd, M−B even</td>
<td>§6.1</td>
<td align="center">i4</td>
<td align="center">40/60</td>
<td align="center">20/80</td>
<td align="center">b c c</td>
<td>P16, P21–P23, P26–P29, P65, P373–P376; no LOG row: 0721_1441 P25</td>
<td>Peter asked for the orbit-position map (0721 P16); Claude's parity split and σ-impact test (0722 P2; 1009 P2–P4). <em>Work:</em> Claude wrote the script, Peter ran it before D31 (0722 P2); text Claude's.</td>
</tr>
<tr style="background:transparent;">
<td>Odd-one-out outlier attribution; satellite tails</td>
<td>§6.1</td>
<td align="center">i5</td>
<td align="center">50/50</td>
<td align="center">20/80</td>
<td align="center">c c c</td>
<td>P3, P5, P130, P303, P373; no LOG row: 0721_1441 P25</td>
<td>Peter's gradient hypothesis and question; Claude's attribution method and "satellite clip" reading (0829 P1; D45–D46). <em>Work:</em> Claude's scripts (outlier_attribution.m) and text (9ec899a).</td>
</tr>
<tr style="background:transparent;">
<td>Estimator audit corrected: cross-table error, <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code> amplification</td>
<td>§6.1</td>
<td align="center">i6</td>
<td align="center">40/60</td>
<td align="center">20/80</td>
<td align="center">c c c</td>
<td>P117–P120, P130, P373</td>
<td>Peter brought outside critiques and the ratio framing; Claude found the pre/post-clip mismatch and leverage argument, wrote the paragraph (0824 P11–P14; 0829 P1; 1009 P2). <em>Work:</em> Claude ran the diagnostics and wrote the paragraph (0829 P1; 9ec899a).</td>
</tr>
<tr style="background:transparent;">
<td>Upper bound from non-negative buoy variance</td>
<td>§6.2</td>
<td align="center">i7</td>
<td align="center">30/70</td>
<td align="center">10/90</td>
<td align="center">c c b</td>
<td>P40–P41, P53, P56, P67, P71, P90, P118, P210–P211, P336, P344–P345, P373, P375; no LOG row: 0807_1209 P35</td>
<td>Claude proposed it unprompted (0806_1145 P3, D21); Peter added the simpler σ(A−B) route (0807 P15, D28). <em>Work:</em> Claude's derivation, numbers and text (9b678b3); Peter's edit is notation.</td>
</tr>
<tr style="background:transparent;">
<td>Bias vs wind shown before the cut</td>
<td>§6.3</td>
<td align="center">i8</td>
<td align="center">35/65</td>
<td align="center">5/95</td>
<td align="center">c c c</td>
<td>P358–P360, P373</td>
<td>Claude found the published figure was drawn after the cut; Peter agreed (1006_2146 P24–P26). <em>Work:</em> Claude drew the figure and counted survivors (1006_2146 P24–P26).</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR</code>-E vs wind, matched day/night</td>
<td>§6.3</td>
<td align="center">i9</td>
<td align="center">50/50</td>
<td align="center">15/85</td>
<td align="center">c c b</td>
<td>P82–P86, P107–P108, P123, P209, P357, P365, P373; no LOG row: 0824_1617 P18</td>
<td>Peter's questions and pushback at each step; Claude found the 6 m/s selection effect and built the matched test (0807 P27–P30). <em>Work:</em> Claude's tests, figure and text (3ba3b2f); Peter reworded a sentence (86b3e9e).</td>
</tr>
<tr style="background:transparent;">
<td>Cloud-edge index predicts <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></td>
<td>§6.4</td>
<td align="center">i10</td>
<td align="center">100/0</td>
<td align="center">60/40</td>
<td align="center">b h c</td>
<td>P100, P206, P210–P211, P261–P262, P267–P268, P270–P271, P358–P364, P373–P375, P392–P393, P399, P406; no LOG row: 0829_1230 P3</td>
<td>Pre-log. Claude showed the published figure irreproducible and chose the within-bin clip, 0.27→0.37 °C (D67, D70; 1006_2146 P24–P30). <em>Work:</em> Claude rebuilt the figure, found the one-pass clip, rewrote §7.4 (D67, D70).</td>
</tr>
<tr style="background:transparent;">
<td>Daytime west/east AMSR-E half-swath asymmetry (R6)</td>
<td>§6.5, §7</td>
<td align="center">i (removed)</td>
<td align="center">50/50</td>
<td align="center">20/80</td>
<td align="center">c c b</td>
<td>P28, P65, P70, P78–P80, P83, P86, P100, P107–P108, P134–P136, P139–P140, P153, P155, P373, P375–P376, P378, P382, P399, P402, P406–P407</td>
<td>Peter's glint question and MODIS control (0807 P22–P23); Claude isolated daytime-only, AMSR-E-specific asymmetry; Peter made it the headline (0807 P55). <em>Work:</em> Claude ran the controls and wrote §7 (3ba3b2f); Peter edited the sentence (86b3e9e).</td>
</tr>
<tr style="background:transparent;">
<td>Across-track σ for three MODIS fields</td>
<td>§6.5, Appendix A</td>
<td align="center">i11</td>
<td align="center">60/40</td>
<td align="center">15/85</td>
<td align="center">c c c</td>
<td>P202–P207, P209–P211, P375–P385, P389, P391, P407, P409</td>
<td>Peter drove the questions and framed the novelty (0912 P2, P5; 1009 P5–P13); Claude: scale mismatch shifts all three σ, cloud check. <em>Work:</em> Claude's script and figures; Peter set axes and curves (1009 P5–P13).</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code>²+<code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code>²=Var(A−M) explains strata anti-correlation</td>
<td>§6.5, §7</td>
<td align="center">i12</td>
<td align="center">20/80</td>
<td align="center">10/90</td>
<td align="center">c c c</td>
<td>P40, P45–P50, P56, P64, P70, P135, P209, P211, P214, P357, P407</td>
<td>Peter asked for the scatter; Claude derived the identity unprompted and the de-constrained plot (0806_1502 P4–P8). <em>Work:</em> Claude derived and checked the identity and built the scatter (0806_1502 P6–P7).</td>
</tr>
<tr style="background:transparent;">
<td>Bootstrap honest; correlation is bias, not variance</td>
<td>§7</td>
<td align="center">i13</td>
<td align="center">35/65</td>
<td align="center">25/75</td>
<td align="center">b c c</td>
<td>P38–P39, P67–P68, P70, P74, P206</td>
<td>Peter doubted the CIs (Task #2); Claude's realization test and "three quantities" framing (0806_1145 P1–P2; 0807 P11–P12). <em>Work:</em> Claude's scripts, run by Peter before D31; §8 text Claude's (cf0566b).</td>
</tr>
<tr style="background:transparent;">
<td>Correlated error moves both satellite σ together</td>
<td>§7</td>
<td align="center">i14</td>
<td align="center">25/75</td>
<td align="center">10/90</td>
<td align="center">c c c</td>
<td>P40, P47, P56, P68, P118, P208–P211, P214, P276, P278, P299, P333, P336–P337, P341–P342</td>
<td>Claude derived it in reply to Peter's atmospheric-correlation idea (0806_1502 P6). <em>Work:</em> Claude's derivation and text (0806_1502 P6).</td>
</tr>
<tr style="background:transparent;">
<td>Ships and coastal moorings excluded</td>
<td>§4.3</td>
<td align="center">p1</td>
<td align="center">100/0</td>
<td align="center">75/25</td>
<td align="center">b h c</td>
<td>P368–P369, P373</td>
<td>Pre-log. Published SDs untraceable; recomputed by Claude (D69; 1006_2146 ⚙ after P33). <em>Work:</em> Claude recomputed the platform SDs (D69).</td>
</tr>
<tr style="background:transparent;">
<td>Covariance and δ terms kept in equations</td>
<td>§5.3</td>
<td align="center">p2</td>
<td align="center">65/35</td>
<td align="center">35/65</td>
<td align="center">b c c</td>
<td>P90, P211, P214, P276–P280, P287–P289, P299–P300, P313–P314, P320, P323–P326, P328–P329, P333, P336–P337, P341–P345; no LOG row: 0807_1209 P35, 0807_1209 P40</td>
<td>Peter proposed the covariance terms (0807 P34, D38) and the δ framing (1006_2146 P2, P9); Claude placed them and fixed the consequences (1006_2146 P10–P11). <em>Work:</em> Peter supplied the equations (1006_2146 P2, P9); Claude drafted §6.3.</td>
</tr>
<tr style="background:transparent;">
<td>Correlated-error Monte Carlo → bounds</td>
<td>§5.6</td>
<td align="center">p3</td>
<td align="center">100/0</td>
<td align="center">70/30</td>
<td align="center">h h b</td>
<td>P38–P41, P51–P54, P118–P120, P124–P125, P210, P336, P375, P395, P421</td>
<td>Pre-log. Merged with §7.5 at Peter's request; literature placed by Claude (0824 P12–P14). <em>Work:</em> figure not rerun; Claude merged §7.5 into §6.6 (0824 P14), Peter changed notation (baeeb71).</td>
</tr>
<tr style="background:transparent;">
<td>Two-panel orbit-position σ figure</td>
<td>§5.7</td>
<td align="center">p4</td>
<td align="center">80/20</td>
<td align="center">15/85</td>
<td align="center">b c c</td>
<td>P29–P30, P66, P70, P73–P74; no LOG row: 0723_1615 P5, 0723_1615 P6, 0723_1615 P7</td>
<td>Peter's design; Claude set count floor and colour range (0807 P10, P17; D30). <em>Work:</em> from Peter's July MATLAB runs; Claude rebuilt and regenerated it (0807 P17).</td>
</tr>
<tr style="background:transparent;">
<td>Six regions × four seasons</td>
<td>§5.7, §6.5</td>
<td align="center">p5</td>
<td align="center">75/25</td>
<td align="center">20/80</td>
<td align="center">b c b</td>
<td>P31, P42–P46, P48–P49, P56, P59, P64–P66, P68–P70, P74, P79, P98, P134–P143, P155, P355–P357, P360, P365, P368–P369, P373, P407, P409; no LOG row: 0723_1615 P7, 0807_1209 P52</td>
<td>Peter designed regions and promoted the table (0807 P10); Claude: season definition, homogeneity check, year pooling, 200 threshold (0807 P13, P23; D65, D68). <em>Work:</em> Claude coded and ran the regions (Task #12); Peter edited §6.7 (e3797b3).</td>
</tr>
<tr style="background:transparent;">
<td>Whole-season study period, Sep 2002–Aug 2011</td>
<td>§5.7</td>
<td align="center">p6</td>
<td align="center">65/35</td>
<td align="center">10/90</td>
<td align="center">c c c</td>
<td>P357–P360, P373</td>
<td>Peter proposed it; Claude measured ≤0.004 °C effect (1006_2146 P23–P26; D66). <em>Work:</em> Claude measured it and reran every table and figure (D66).</td>
</tr>
<tr style="background:transparent;">
<td>Representativeness in <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></td>
<td>§6.2</td>
<td align="center">p7</td>
<td align="center">100/0</td>
<td align="center">65/35</td>
<td align="center">c h c</td>
<td>P130, P132–P135, P155, P157–P159, P163–P165, P205–P206, P209, P268, P270–P272, P275–P280, P287–P289, P299–P302, P336, P343–P345, P375</td>
<td>Pre-log. Tied to <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_δ²</code> and moved to new §7.2 at Claude's suggestion (1006_2146 P10; 1009 P4). <em>Work:</em> Claude added the B-odd measurement (D46) and moved the text to §7.2 (1009 P4).</td>
</tr>
<tr style="background:transparent;">
<td>Reference-SST (NLSST) mechanism for MODIS tropics</td>
<td>§7</td>
<td align="center">p8</td>
<td align="center">80/20</td>
<td align="center">30/70</td>
<td align="center">c b c</td>
<td>P46–P47, P56, P70</td>
<td>Peter's mechanism; Claude refined the algebra (0806_1502 P5–P6). <em>Work:</em> Peter wrote the mechanism; Claude checked and drafted §8 (0806_1502 P5–P6).</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR</code>-E rises with latitude, winter maximum</td>
<td>§7</td>
<td align="center">p9</td>
<td align="center">75/25</td>
<td align="center">35/65</td>
<td align="center">b b c</td>
<td>P46, P83, P100, P134, P209–P210, P373–P374, P399, P406–P407</td>
<td>Peter's observation; Claude checked it region by region (0806_1502 P5); latitude part partly pre-log. <em>Work:</em> Peter dictated the seasonal reading; Claude checked and drafted it (0806_1502 P5).</td>
</tr>
<tr style="background:transparent;">
<td>Three-way analysis at L2, not L3</td>
<td>§1</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">80/20</td>
<td align="center">b h b</td>
<td>P100, P271–P272, P410–P413, P415–P417, P419</td>
<td>Pre-log: in the 2026-07-20 text (<code style="background:transparent; padding:0; border:none; border-radius:0;">4cffce9</code>). <em>Work:</em> authors' pipeline; Claude regenerated the numbers (Task #38) and redrafted §2 (0807 P55).</td>
</tr>
<tr style="background:transparent;">
<td>One matchup per buoy per orbit</td>
<td>§5.1</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">85/15</td>
<td align="center">b h c</td>
<td>—</td>
<td>Pre-log. <em>Work:</em> text at baseline; Claude recomputed two numbers (1006_2146 ⚙).</td>
</tr>
<tr style="background:transparent;">
<td>3×3 all-valid L2eqa cloud screen</td>
<td>§5.2.2</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">85/15</td>
<td align="center">b h c</td>
<td>P261, P265, P267–P268, P270, P396, P399, P402, P406, P417–P419</td>
<td>Pre-log. Field corrected to L2eqa MODIS by Claude (1012 P8). <em>Work:</em> Claude corrected the field and regenerated the cascade counts (Task #38).</td>
</tr>
<tr style="background:transparent;">
<td>Cool-skin correction</td>
<td>§5.2.3</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">85/15</td>
<td align="center">b h c</td>
<td>—</td>
<td>Pre-log. <em>Work:</em> text unchanged; Claude re-applied the correction in the regeneration.</td>
</tr>
<tr style="background:transparent;">
<td>Diurnal-warming exclusion</td>
<td>§5.2.4</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">85/15</td>
<td align="center">b h h</td>
<td>P86, P358, P360, P419</td>
<td>Pre-log. <em>Work:</em> text unchanged; Claude regenerated the wind figure (1006_2146 P24).</td>
</tr>
<tr style="background:transparent;">
<td>Iterative 3σ clip for heavy tails</td>
<td>§5.4</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">75/25</td>
<td align="center">b h c</td>
<td>P93, P130, P301–P302, P358, P373, P375; no LOG row: 0807_1209 P42</td>
<td>Pre-log. Gaussian benchmark ratio 1.015 added by Claude (0829 P1). <em>Work:</em> Claude regenerated both figures and the §6.4 numbers.</td>
</tr>
<tr style="background:transparent;">
<td>Bootstrap CIs, sampling vs systematic</td>
<td>§5.5</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">80/20</td>
<td align="center">b h c</td>
<td>P27–P28, P67, P74, P82, P206</td>
<td>Pre-log. <em>Work:</em> Claude fixed a §6.5 overclaim (0807 P26) and recomputed CI widths.</td>
</tr>
<tr style="background:transparent;">
<td>L2–L3 inversion of satellite ordering explained</td>
<td>§6.1, §7</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">80/20</td>
<td align="center">b h b</td>
<td>P100, P107–P108, P206, P209–P211, P261–P262, P373, P412, P415–P417, P419</td>
<td>Pre-log. Later Claude critique softened "coincides" to "is close to" (0927 P4; 1009 P2). <em>Work:</em> Peter rewrote the §7.1 lead (86b3e9e); Claude regenerated the numbers.</td>
</tr>
<tr style="background:transparent;">
<td>Strict-vs-lenient 3×3 sensitivity</td>
<td>§6.4</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">80/20</td>
<td align="center">b h c</td>
<td>P418–P419</td>
<td>Pre-log. <em>Work:</em> text unchanged; Claude recomputed N and σ.</td>
</tr>
<tr style="background:transparent;">
<td>2°×2° σ maps and Hovmöller</td>
<td>§6.5</td>
<td align="center">R</td>
<td align="center">100/0</td>
<td align="center">70/30</td>
<td align="center">b h c</td>
<td>P80–P83, P358, P375</td>
<td>Pre-log. Tsamalis sample-size caveat: Peter asked, Claude audited N (0807 P24–P26). <em>Work:</em> Claude regenerated both figures and drafted the sample-size caveat (0807 P25–P26).</td>
</tr>
<tr style="background:transparent;">
<td>All numbers regenerated in MATLAB, natural-neighbour</td>
<td>provenance</td>
<td align="center">R</td>
<td align="center">50/50</td>
<td align="center">5/95</td>
<td align="center">c c c</td>
<td>P227, P232, P346–P347, P353, P355–P360, P365, P373, P417</td>
<td>Peter set the goal (0926_1723 P5; 1006_2146 P12); Claude proposed the MATLAB route and found the published inconsistencies (D63–D70). <em>Work:</em> Claude's inventory, regeneration, figures and text (Task #38).</td>
</tr>
<tr style="background:transparent;">
<td>MODIS convolved to the AMSR-E footprint</td>
<td>§4.2</td>
<td align="center">E</td>
<td align="center">100/0</td>
<td align="center">85/15</td>
<td align="center">h h b</td>
<td>P100, P272, P275–P277, P280, P299, P414–P416</td>
<td>Pre-log method; listing it as a contribution was Peter's (0807 P55). <em>Work:</em> pre-log convolution; Claude wrote the §5.2 definition (c0375f0), Peter edited §4 (baeeb71).</td>
</tr>
<tr style="background:transparent;">
<td>Abstract and text: <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code> is convolved MODIS</td>
<td>§1, §6.4, §8</td>
<td align="center">E</td>
<td align="center">65/35</td>
<td align="center">30/70</td>
<td align="center">– c c</td>
<td>P391–P396, P410</td>
<td>Peter spotted the overclaim (1012 P3); Claude found four more (1012 P4). <em>Work:</em> Claude reworded five places (f73a8fa).</td>
</tr>
<tr style="background:transparent;">
<td>Naming 1 km / L2eqa / convolved MODIS</td>
<td>§4.2</td>
<td align="center">E</td>
<td align="center">60/40</td>
<td align="center">25/75</td>
<td align="center">– c c</td>
<td>P395–P396, P402</td>
<td>Peter proposed names (1012 P7); Claude's scheme and two factual fixes (1012 P8). <em>Work:</em> Claude's naming pass and §5.2 text (c0375f0).</td>
</tr>
</tbody>
</table>

## CRediT statement for Claude (estimate)

The share of each CRediT role done by Claude, judged from the table and the logs. These are estimates in four bands, not measurements.

- **Conceptualization:** substantial — Claude has the majority idea share on 13 of the 39 ideas, all of them post-log.
- **Methodology:** substantial — the buoy-variance bound, the outlier attribution and the within-bin clip are Claude's (D21, D45–D46, D67).
- **Software:** major after 2026-07-21 — nearly every script in `ISSUE_ANALYSES/Matlab/`; Peter wrote at least one (`regridding_of_AMSR_E.m`, 0829 P43). The original Python pipeline is the authors'.
- **Data curation:** substantial — Claude built the natural-neighbour matchups (0908 P12; work done in the `MODIS_L2` repo, whose own logs were not read for this table).
- **Formal analysis:** major — every reported number was regenerated by Claude in MATLAB (Task #38, D63).
- **Investigation:** substantial.
- **Visualization:** major — every figure was regenerated by Claude (Task #38).
- **Writing – original draft:** substantial — the pre-log text is the authors'; most post-log passages were first drafted by Claude.
- **Writing – review & editing:** major.
- **Supervision, project administration, resources, funding acquisition:** none.
