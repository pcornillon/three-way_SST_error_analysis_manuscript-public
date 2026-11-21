# Attribution comparison, Claude vs ChatGPT — `three-way_SST_error_analysis_manuscript`

**Where the independent check of Claude's GenAI-contribution attribution stands: what files exist, what the first comparison showed, and what has to change before the rerun.** Task #47. Written 2026-10-20 by session `5d321c4d` (started 2026-10-14 23:05 EDT); state as of commit `9ccff80`.

## What this is

Claude attributed each of the manuscript's 39 ideas: who originated it, who did the work, and the class of Claude's contribution (D71, D73). To check that attribution, ChatGPT was asked to make its own, in two stages, from these uploads:

- **The prompt** (`genai_attribution_prompt.md`). It defines the idea and work splits and the classes `i`, `p`, `R`, `E` and `none`, so ChatGPT used Claude's classification scheme but none of Claude's answers.
- **The manuscripts:** the current manuscript as a PDF (`main.pdf`, commit `e1a0a64`, before the AI-contribution markers were added) and the 2026-07-20 baseline as LaTeX source.
- **The records:** `DECISIONS.md` and `LOG.md`, with the attribution work removed (D71, D73 and the rows recording the attribution).
- **The session logs** from `SESSIONS/`, uploaded as files in 19 batches, without the attribution session (`598b5e5a`) and without the attribution prompts of the 2026-10-12 15:18 EDT session. ChatGPT had no access to the folder itself.
- **At stage 2 only, Claude's list of the 39 ideas** (`idea_list.md`): each idea's ID, a short name and the section where it first appears. **No class, split, prompt or evidence of Claude's was given**, so ChatGPT never saw Claude's attribution, only which ideas to score.

Stage 1 is therefore fully independent, while stage 2 uses Claude's choice of ideas. `ISSUE_ANALYSES/Python/compare_attribution.py` scores the two stage-2 attributions against each other, row by row.

## Terms

**Classes**, the most important kind of contribution the assistant made to an idea, in the order ideas > processing > writing. Each idea gets the highest class that applies:

- **`i`, idea:** the assistant originated part of the intellectual content: a result, an interpretation, a derivation, or a correction of a published result.
- **`p`, processing:** the idea was the humans'; the assistant contributed computation, code, a check or a small derivation within it.
- **`R`, regeneration:** the assistant's only contribution was its part in the manuscript-wide regeneration of every number, table and figure (Task #38), which Appendix B covers in one statement rather than marking each idea.
- **`E`, writing:** the assistant's only contribution was wording, terminology or organisation.
- **`none`:** the assistant made no contribution.

**Scores.** For each idea, each model gives:

- **Idea split:** who originated the idea, as human/assistant percentages in multiples of 5 that sum to 100. A human request that the assistant carried out counts toward the human. A finding the assistant made that the request did not anticipate counts toward the assistant. An idea already in the baseline is 100/0.
- **Work split:** who did the work on it (analysis, drafting and revision together), in the same form.
- **Analysis, drafting, revision:** one code each: `h` humans, `c` the assistant, `b` both, `-` none.
- In the tables here, "idea" and "work" are the **assistant's** share, the second number of each split.

**The two stages and the two lists:**

- **Stage 1 (`MERGE`):** after reading everything, ChatGPT lists the ideas it found on its own and scores each: **X01–X159**, in `chatgpt_merge.md`. This tests idea-finding, which a fixed list cannot. Stage-1 scores are not used by `compare_attribution.py`.
- **Stage 2 (`LIST`):** ChatGPT is given Claude's idea list and scores each of its ideas: **A01–A39**, in `chatgpt.csv`. These are the scores compared with Claude's.
- **Both lists combine all the classes in one numbering.** A01–A39 runs in order of first appearance in the manuscript, whatever the class. Claude's own table numbers the `i` and `p` ideas separately as manuscript markers (i1, i2, …; p1, p2, …), and `idea_key.csv` maps them to A numbers. X01–X159 runs in ChatGPT's order and also includes 10 ideas ChatGPT classed `none`. Claude's list leaves out ideas with no assistant contribution, so it has no `none` rows.

## Files

All paths are relative to `DOCS/`.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 48%;">
<col style="width: 12%;">
</colgroup>
<thead>
<tr>
<th align="left">File</th>
<th align="left">What it holds</th>
<th align="center">In git</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td colspan="3"><b>Claude's side</b></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">genai_contribution_attribution.md</code></td>
<td>Claude's full attribution table: 39 ideas, splits, classes, prompts, evidence. <b>The current version</b>, renumbered after the masked rerun (see Issue 3).</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">ai_contribution_markers.md</code></td>
<td>The <code style="background:transparent; padding:0; border:none; border-radius:0;">\aic{}</code> marker placements and Appendix B text, generated by <code style="background:transparent; padding:0; border:none; border-radius:0;">ai_appendix.py</code>.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>claude.csv</code></td>
<td>Claude's table in the CSV format the prompt asks for. <b>Frozen at <code style="background:transparent; padding:0; border:none; border-radius:0;">cd027d5</code></b>, the same state ChatGPT saw.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>idea_key.csv</code></td>
<td>A01–A39 mapped to Claude's markers (i, p, R, E).</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td colspan="3"><b>What ChatGPT was given</b></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">genai_attribution_prompt.md</code></td>
<td>The prompt, a map of the folder, and the run steps. Run notes from the first run were added on 2026-10-20.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>upload/</code></td>
<td>The frozen upload set, built at <code style="background:transparent; padding:0; border:none; border-radius:0;">cd027d5</code>: manuscript, records, 19 batches of session logs, <code style="background:transparent; padding:0; border:none; border-radius:0;">MANIFEST.md</code>. On <code style="background:transparent; padding:0; border:none; border-radius:0;">cornillon-laptop</code> only.</td>
<td align="center">no</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>idea_list.md</code></td>
<td>The A01–A39 idea list given to ChatGPT at stage 2.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td colspan="3"><b>ChatGPT's side (first run, 2026-10-14 to 2026-10-16)</b></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>ChatGPT_ledgers/</code></td>
<td>ChatGPT's replies to batches 15–19 (earlier ones were not saved), and <code style="background:transparent; padding:0; border:none; border-radius:0;">manuscript_check.md</code>, the check that it still held both manuscripts before <code style="background:transparent; padding:0; border:none; border-radius:0;">MERGE</code>.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>chatgpt_merge.md</code></td>
<td>Stage 1: ChatGPT's own idea list, found without a fixed list, X01–X159.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>chatgpt.csv</code></td>
<td>Stage 2: ChatGPT's attribution of A01–A39. Header corrected (see Issue 5).</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>chatgpt_list.md</code></td>
<td><b>Placeholder.</b> Parts 2–4 of the stage-2 reply have not been saved yet.</td>
<td align="center">yes</td>
</tr>
<tr style="background:transparent;">
<td colspan="3"><b>The comparison</b></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>comparison.csv</code></td>
<td>One row per idea, both attributions side by side. Rewritten on every run of the script.</td>
<td align="center">no</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">attribution_comparison/<wbr>idea_share_agreed.pdf</code></td>
<td>Assistant idea share, Claude vs ChatGPT, for the 22 ideas where the class agrees (plus a <code style="background:transparent; padding:0; border:none; border-radius:0;">.png</code>). Made by <code style="background:transparent; padding:0; border:none; border-radius:0;">plot_attribution_idea_share.py</code>.</td>
<td align="center">yes</td>
</tr>
</tbody>
</table>

## First comparison (2026-10-20)

Command, from the repo root:

```
python3 ISSUE_ANALYSES/Python/compare_attribution.py DOCS/attribution_comparison/claude.csv DOCS/attribution_comparison/chatgpt.csv
```

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 35%;">
<col style="width: 65%;">
</colgroup>
<thead>
<tr>
<th align="left">Measure</th>
<th align="left">Result</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>Class agreement</td>
<td>23 of 39; Cohen's kappa 0.35</td>
</tr>
<tr style="background:transparent;">
<td>Idea split, assistant share</td>
<td>mean difference 14.9 points; within 10 points on 24 of 37 (ChatGPT gave <code style="background:transparent; padding:0; border:none; border-radius:0;">NA</code> on A17 and A31)</td>
</tr>
<tr style="background:transparent;">
<td>Work split, assistant share</td>
<td>mean difference 12.8 points; within 10 points on 25 of 39</td>
</tr>
<tr style="background:transparent;">
<td>Analysis / drafting / revision</td>
<td>69 of 117 codes agree</td>
</tr>
<tr style="background:transparent;">
<td>Prompt overlap</td>
<td>mean Jaccard 0.28</td>
</tr>
</tbody>
</table>

**Class counts.** Claude: 16 `i`, 9 `p`, 11 `R`, 3 `E`. ChatGPT: 30 `i`, 5 `p`, 3 `R`, 1 `E`.

**Where they agree.** All 16 ideas Claude classed `i` are `i` for ChatGPT too. ChatGPT never classed as `p`, `R` or `E` an idea that Claude classed `i`.

**Where they disagree, it is almost always in one direction.** In 14 of the 16 disagreements ChatGPT says `i` where Claude said less: 7 Claude `R`, 6 Claude `p`, 1 Claude `E`.

**On the splits, ChatGPT gives the assistant less, not more.** Its idea share is on average 10.3 points lower than Claude's, and its work share 2.6 points lower (signed ChatGPT minus Claude, computed from the two CSVs on 2026-10-20). So ChatGPT is more generous to the assistant in the class and less generous in the numbers.

**Prompt overlap is low mainly because ChatGPT cites far more prompts.** On A01 Claude lists 11 and ChatGPT 29, and all 11 of Claude's are among ChatGPT's.

## Every item Claude contributed to

One row per item. Claude's 39 ideas come first, each carrying the ChatGPT stage-1 ideas (X) matched to it. They are followed by the ChatGPT stage-1 ideas that match none of Claude's and in which ChatGPT says the assistant contributed. Each score is the assistant's **class · idea share · work share**, the shares in percent. For Claude's ideas, ChatGPT's score is its stage-2 score, for the same idea. For a ChatGPT-only idea it is the stage-1 score, and the Claude cell is empty. The matching of X ideas to A ideas is Claude's judgement (2026-10-20). Generated by `ISSUE_ANALYSES/Python/attribution_union_table.py`; rerun it rather than editing the table.

<!-- UNION-TABLE:BEGIN -->
<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 5%;">
<col style="width: 15%;">
<col style="width: 50%;">
<col style="width: 15%;">
<col style="width: 15%;">
</colgroup>
<thead>
<tr>
<th align="right">#</th>
<th align="left">Items</th>
<th align="left">Description</th>
<th align="left">Claude<br>class · idea · work</th>
<th align="left">ChatGPT<br>class · idea · work</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td align="right">1</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A01</code><br>X01 X04 X14</td>
<td>The analysis is done on the L2 swath grid, not on L3 composites, so cloud-edge contamination stays visible. In the baseline; the assistant regenerated its numbers and redrafted the contributions section.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 20</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">2</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A02</code><br>X02</td>
<td>The abstract and text say that <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code> is the uncertainty of convolved MODIS, not of 1 km pixels. Peter found the overclaim; the assistant found four more instances and reworded five places.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 35 · 70</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 30</td>
</tr>
<tr style="background:transparent;">
<td align="right">3</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A03</code><br>X31 X32 X33 X34 X35</td>
<td>AMSR-E is regridded to L2eqa by natural-neighbour interpolation rather than nearest neighbour. Peter suspected nearest was used; the assistant found the inconsistent pipelines, the longitude defect and that natural-neighbour screens bad AMSR-E samples.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 40 · 75</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 65</td>
</tr>
<tr style="background:transparent;">
<td align="right">4</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A04</code><br>X22 X27 X30</td>
<td>MODIS is convolved to the AMSR-E footprint before any three-way solution. A baseline method; the assistant wrote the definition, and ChatGPT adds the footprint centring and orientation.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 0 · 15</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 30</td>
</tr>
<tr style="background:transparent;">
<td align="right">5</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A05</code><br>X36</td>
<td>Three names for three MODIS fields: 1 km, L2eqa and convolved. Peter proposed naming them; the assistant supplied the scheme and two factual fixes.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 40 · 75</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 30 · 80</td>
</tr>
<tr style="background:transparent;">
<td align="right">6</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A06</code><br>X37 X38 X39</td>
<td>Ships and coastal moorings are excluded from the buoy set. Baseline; the assistant recomputed the platform statistics that justify the exclusion, because the published ones could not be traced.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 25</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 45</td>
</tr>
<tr style="background:transparent;">
<td align="right">7</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A07</code><br>X40 X41 X42</td>
<td>At most one matchup per buoy per orbit. Baseline text; the assistant recomputed two numbers.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 15</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 25</td>
</tr>
<tr style="background:transparent;">
<td align="right">8</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A08</code><br>X46 X47 X48</td>
<td>The 3×3 all-valid cloud screen, built on L2eqa MODIS. Baseline; the assistant corrected the field it is built on, from convolved to L2eqa, and regenerated the cascade counts.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 15</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">9</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A09</code><br>X49 X50</td>
<td>The cool-skin correction applied to MODIS. Baseline; text unchanged, re-applied in the regeneration.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 15</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 20</td>
</tr>
<tr style="background:transparent;">
<td align="right">10</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A10</code><br>X51</td>
<td>Low-wind daytime matchups are excluded to remove diurnal warming. Baseline; the assistant regenerated the wind figure.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 15</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 25</td>
</tr>
<tr style="background:transparent;">
<td align="right">11</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A11</code><br>X52 X53 X55 X57</td>
<td>The three-way equations keep the satellite covariance and the δ (representativeness) terms. Peter proposed both; the assistant placed them and followed through the consequences in the text.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 35 · 65</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 45 · 65</td>
</tr>
<tr style="background:transparent;">
<td align="right">12</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A12</code><br>X62 X63 X64 X65 X104</td>
<td>Iterative 3σ clipping as the estimator for heavy-tailed differences. Baseline; the assistant added the Gaussian benchmark ratio and regenerated the figures and numbers.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 25</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">13</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A13</code><br>X67 X68 X69</td>
<td>Bootstrap confidence intervals, separating sampling precision from systematic uncertainty. Baseline; the assistant fixed an overclaim and recomputed the interval widths.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 20</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">14</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A14</code><br>X06 X70 X71</td>
<td>A Monte Carlo of correlated satellite errors turns the σ values into bounds. Baseline; the assistant merged two sections and placed the literature.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 30</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 30</td>
</tr>
<tr style="background:transparent;">
<td align="right">15</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A15</code><br>X79</td>
<td>R6 is the west (left-of-track) half-swath. The assistant found the side was wrong; Peter specified the footnote. Removed from the manuscript by the proximity-masked rerun.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 75 · 90</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 70 · 80</td>
</tr>
<tr style="background:transparent;">
<td align="right">16</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A16</code><br>X72 X73 X74</td>
<td>The two-panel orbit-position σ figure. Peter's design; the assistant set the count floor and colour range and rebuilt it.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 20 · 85</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 70</td>
</tr>
<tr style="background:transparent;">
<td align="right">17</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A17</code><br>X76 X77 X78 X80 X81 X82 X83 X134</td>
<td>Six orbit-position regions × four seasons. Peter designed the regions; the assistant defined the seasons, checked homogeneity, pooled years and set the 200-matchup threshold.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 25 · 80</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · NA · 75</td>
</tr>
<tr style="background:transparent;">
<td align="right">18</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A18</code><br>X03</td>
<td>The study period is trimmed to whole seasons, Sep 2002 – Aug 2011. Peter proposed it; the assistant measured the effect (≤ 0.004 °C) and reran everything.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 35 · 90</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 80</td>
</tr>
<tr style="background:transparent;">
<td align="right">19</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A19</code><br>X84 X85 X86 X87 X88 X89 X90</td>
<td>Stratifying by <code style="background:transparent; padding:0; border:none; border-radius:0;">ΔT_3x3</code>, the L2eqa 3×3 SST range, as a homogeneity index. Peter's idea; the assistant added the lower-bound caveat, the 0.005 °C quantisation and the clip convention.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 40 · 85</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 20 · 80</td>
</tr>
<tr style="background:transparent;">
<td align="right">20</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A20</code><br>X96</td>
<td>Tsamalis's wind-threshold test confounds wind with latitude. Peter's conclusion; the assistant's explanation, from Tsamalis's Fig. 8b.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 60 · 85</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 80 · 90</td>
</tr>
<tr style="background:transparent;">
<td align="right">21</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A21</code><br>X98 X99 X100 X101</td>
<td>The across-track test: AMSR-E−buoy is odd about nadir, MODIS−buoy even. Peter asked for the orbit-position map; the assistant found the parity split and tested its effect on σ.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 60 · 80</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 65 · 75</td>
</tr>
<tr style="background:transparent;">
<td align="right">22</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A22</code><br>X103 X106 X107 X108</td>
<td>Odd-one-out attribution of outliers; the heavy tails are mostly satellite. Peter's gradient hypothesis; the assistant's attribution method and reading of the satellite clip.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 50 · 80</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 75 · 85</td>
</tr>
<tr style="background:transparent;">
<td align="right">23</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A23</code><br>X66 X102 X105</td>
<td>An audit of the estimator comparison: a cross-table error, and <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code> amplified by the inversion. Peter brought the outside critiques; the assistant found the pre/post-clip mismatch and the leverage argument.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 60 · 80</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 55</td>
</tr>
<tr style="background:transparent;">
<td align="right">24</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A24</code><br>X13 X15 X91 X92</td>
<td>Why the satellite ordering inverts between L2 and L3. Baseline; the assistant softened "coincides" to "is close to" and corrected premises about Gentemann et al.'s method.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 20</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 35</td>
</tr>
<tr style="background:transparent;">
<td align="right">25</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A25</code><br>X54 X109 X110 X111 X112 X113 X114</td>
<td>An upper bound on the satellite σ from non-negative buoy variance. Proposed by the assistant unprompted; Peter added the simpler σ(A−B) route.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 70 · 90</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 80 · 85</td>
</tr>
<tr style="background:transparent;">
<td align="right">26</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A26</code><br>X58 X59 X115</td>
<td>Representativeness error is carried in <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code>. Baseline; the assistant tied it to <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_δ²</code>, added a measurement and moved the text.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 35</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 35</td>
</tr>
<tr style="background:transparent;">
<td align="right">27</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A27</code><br>X116 X117</td>
<td>The bias-vs-wind figure is shown before the diurnal-warming cut. The assistant found the published figure was drawn after the cut; Peter agreed.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 65 · 95</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 50</td>
</tr>
<tr style="background:transparent;">
<td align="right">28</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A28</code><br>X94 X118 X119</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code> vs wind speed, with day and night matched. Peter questioned each step; the assistant found the 6 m/s selection effect and built the matched test.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 50 · 85</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 40 · 75</td>
</tr>
<tr style="background:transparent;">
<td align="right">29</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A29</code><br>X121 X122 X123 X124 X125 X126</td>
<td>The cloud-edge index predicts <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code> — the paper's L2 result. Baseline; the assistant showed the published figure was irreproducible and chose the within-bin clip (0.27 → 0.37 °C).</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">30</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A30</code><br>X127 X128</td>
<td>Strict vs lenient 3×3 screening sensitivity. Baseline text; the assistant recomputed N and σ.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 20</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">31</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A31</code><br>X09 X75 X95 X97 X120 X138</td>
<td>A daytime, AMSR-E-specific west/east half-swath asymmetry in R6. Peter's glint question; the assistant isolated the asymmetry; Peter made it a headline. Removed from the manuscript by the proximity-masked rerun.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 50 · 80</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · NA · 75</td>
</tr>
<tr style="background:transparent;">
<td align="right">32</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A32</code><br>X10 X136 X155 X156 X157 X158</td>
<td>Across-track σ for the three MODIS fields: changing the MODIS scale shifts all three σ. Peter drove the questions and the framing; the assistant's analysis.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 40 · 85</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 30 · 80</td>
</tr>
<tr style="background:transparent;">
<td align="right">33</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A33</code><br>X137 X139 X140 X141</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A²</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M²</code> = Var(A−M) explains the apparent anti-correlation of the strata. Peter asked for the scatter; the assistant derived the identity unprompted.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 80 · 90</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 80 · 85</td>
</tr>
<tr style="background:transparent;">
<td align="right">34</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A34</code><br>X129 X130 X131 X132 X133</td>
<td>2°×2° σ maps and the Hovmöller diagram. Baseline; the assistant audited the sample sizes behind a caveat and regenerated the figures.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 30</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">35</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A35</code><br>X142</td>
<td>The bootstrap is honest, and correlated error is a bias, not a variance. Peter doubted the intervals; the assistant's realisation test and "three quantities" framing.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 65 · 75</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 60 · 75</td>
</tr>
<tr style="background:transparent;">
<td align="right">36</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A36</code><br>X143 X148</td>
<td>Correlated error moves both satellite σ the same way, so it cannot create opposing patterns. Derived by the assistant in reply to Peter's atmospheric-correlation idea.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 75 · 90</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 25</td>
</tr>
<tr style="background:transparent;">
<td align="right">37</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A37</code><br>X144</td>
<td>A reference-SST (NLSST) mechanism for the MODIS tropics. Peter's mechanism; the assistant refined the algebra.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 20 · 70</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 35 · 60</td>
</tr>
<tr style="background:transparent;">
<td align="right">38</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A38</code><br>X07 X08 X135 X145 X146 X147</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code> rises with latitude, with a winter maximum. Peter's observation; the assistant checked it region by region.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 25 · 65</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 55</td>
</tr>
<tr style="background:transparent;">
<td align="right">39</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">A39</code><br>X05 X159</td>
<td>Every number regenerated in MATLAB from the natural-neighbour matchups. Peter set the goal; the assistant proposed the route, found the published inconsistencies and did the regeneration.</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 50 · 95</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 80</td>
</tr>
<tr style="background:transparent;">
<td align="right">40</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X16</code></td>
<td>Organise the contributions around swath analysis, screening and error assumptions. A writing contribution to §2, which has since been removed from the build (D72).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 0 · 45</td>
</tr>
<tr style="background:transparent;">
<td align="right">41</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X19</code></td>
<td>Distinguish MODIS pixel noise from spatially coherent retrieval errors, in the MODIS error budget (§3.2). Claude's table omits the error-budget sections as having no assistant contribution.</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 25</td>
</tr>
<tr style="background:transparent;">
<td align="right">42</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X20</code></td>
<td>Footprint averaging suppresses uncorrelated MODIS pixel noise (§3.2). Same section as the item above.</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 25</td>
</tr>
<tr style="background:transparent;">
<td align="right">43</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X21</code></td>
<td>Distinguish the native and the footprint-averaged MODIS error budgets (§3.2). ChatGPT classes this one i.</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 30</td>
</tr>
<tr style="background:transparent;">
<td align="right">44</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X43</code></td>
<td>The matchup table retains neighbourhood, geometry, quality and wind metadata (§5.1).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 35</td>
</tr>
<tr style="background:transparent;">
<td align="right">45</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X44</code></td>
<td>The filter cascade's order, descriptions and counts corrected (§5.2). Claude's table counts this inside the regeneration (A39) and the screen (A08).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 0 · 45</td>
</tr>
<tr style="background:transparent;">
<td align="right">46</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X45</code></td>
<td>Matchups with missing SST or a required wind value are excluded (§5.2.1).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 25</td>
</tr>
<tr style="background:transparent;">
<td align="right">47</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X56</code></td>
<td>The three instrument variances are recovered by pairwise inversion (§5.3) — the core of the method.</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 35</td>
</tr>
<tr style="background:transparent;">
<td align="right">48</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X60</code></td>
<td>The collocation literature is used to qualify the independence assumptions (§5.3).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 55</td>
</tr>
<tr style="background:transparent;">
<td align="right">49</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X61</code></td>
<td>Observable pair spreads are distinguished from inferred instrument errors (§5.3).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 30 · 70</td>
</tr>
<tr style="background:transparent;">
<td align="right">50</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X93</code></td>
<td>Global day/night σ differences are largest for AMSR-E (§6.1).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">R</code> · 0 · 40</td>
</tr>
<tr style="background:transparent;">
<td align="right">51</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X149</code></td>
<td>An independent fourth source, or a physical model, could constrain the error covariance (§7).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">p</code> · 0 · 30</td>
</tr>
<tr style="background:transparent;">
<td align="right">52</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X150</code></td>
<td>Prefer the raw MODIS−buoy differences for cautious geographic interpretation (§8).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">i</code> · 30 · 70</td>
</tr>
<tr style="background:transparent;">
<td align="right">53</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X151</code></td>
<td>The principal findings are consolidated in the conclusions rather than a separate contributions section (§8; D72).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 25 · 70</td>
</tr>
<tr style="background:transparent;">
<td align="right">54</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X152</code></td>
<td>Extending the framework to successor instruments (§8).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 0 · 10</td>
</tr>
<tr style="background:transparent;">
<td align="right">55</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X153</code></td>
<td>Releasing the matchup table and cloud index for reuse (§8).</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 0 · 10</td>
</tr>
<tr style="background:transparent;">
<td align="right">56</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">X154</code></td>
<td>Acronym definitions standardised across the abstract and main text.</td>
<td></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">E</code> · 0 · 85</td>
</tr>
</tbody>
</table>
<!-- UNION-TABLE:END -->

## Major issues

1. **Claude's `R` rows do not fit the prompt's definition of `R`.** The prompt defines `R` as the assistant's **only** contribution being the manuscript-wide regeneration. Claude's table defines it without "only". Claude's own evidence for six of its seven `R` → `i` rows records something beyond the regeneration. A08: "Field corrected to L2eqa MODIS by Claude". A12: "Gaussian benchmark ratio 1.015 added by Claude". A13: "Claude fixed a §6.5 overclaim". A24: a Claude critique softened "coincides". A34: "Claude audited N". A01: Claude redrafted §2. A30 is the one clean `R`. *Open: reclass those rows to `p`, or remove "only" from the prompt.*
2. **The prompt is missing Peter's p2/p8 ruling.** Claude's table follows Peter's accepted borderline call that small corrections inside Peter's ideas are `p`, not `i`. The prompt's `i` includes "a correction of a published result", and ChatGPT read that as covering corrections of the manuscript's own claims, so it classed them `i`. ChatGPT's reading is grounded in the logs: four of its quotations for the `R` → `i` rows (A13, A24, A30, A34) were checked, and all four are verbatim in `SESSIONS/` or `DECISIONS.md`. *Open: add the ruling to the prompt.*
3. **Claude's attribution has changed since the freeze.** The proximity-masked rerun (Task #48, done 2026-10-19) removed the two R6 half-swath ideas from the manuscript, A15 and A31; both are now "i (removed)" in `genai_contribution_attribution.md`. The i-markers were renumbered on 2026-10-20 (`LOG.md` P449). `claude.csv` and the upload set are both still at `cd027d5`, so the first comparison is like for like, but stale.
4. **A rerun on the current manuscript has no upload set yet.** `ISSUE_ANALYSES/Python/attribution_upload_set.py` refuses to build from the current tree, because the `\aic` markers and Appendix B in `LATEX/` would show ChatGPT Claude's classes. Rerunning on the current manuscript needs a builder that strips them. Rerunning on the frozen set needs only the prompt fixes, and must be done from `cornillon-laptop`.
5. **Small faults in the first run, fixed or harmless.** The copied CSV header turned the underscores into asterisks (`idea*h`); it was corrected by hand, and the run notes now say to check it. ChatGPT sometimes cites a `LOG.md` running number in session form ("1012_1518 P417"), which does not affect the scores. Ledgers for batches 1–14 were not saved.
6. **ChatGPT often gives the assistant `i` and a 0 % idea share on the same idea.** `idea_share_agreed.pdf` plots the two models' assistant idea shares for the 22 ideas where the class agrees (A31 left out: ChatGPT gave `NA`). Twelve sit within 10 points of each other, and three more differ by 20–25 points (A19, A20, A22). Seven sit on ChatGPT's zero line where Claude gives 20–75 %: A03, A16, A18, A23, A27, A36, A39. Four of those, A03, A23, A27 and A36, are `i` for both models. In each, ChatGPT's own evidence says the assistant "discovers" or "derives" something, yet it scores the idea 100/0, apparently because Peter directed the work (prompt rule 1) or the idea was in the baseline (rule 5). Rule 2, which credits the assistant for findings the request did not anticipate, seems not to have been applied. Only A23 and A36 cite the baseline. Script: `ISSUE_ANALYSES/Python/plot_attribution_idea_share.py`. *Open: whether the prompt should say how rule 2 interacts with rules 1 and 5.*
7. **Not yet looked at:** ChatGPT's stage-1 list (X01–X159) has not been compared with Claude's 39 ideas, which is the test of whether either missed ideas. Nor has the stage-2 Parts 2–4 reply, which is not saved.

## Run conditions to record

- ChatGPT was run in the **Work** tab, at ChatGPT's own prompting, although the run steps say Chat; the model pill read "GPT-6 Astra Light" before the level was raised. The thinking level started at High and dropped to Medium fairly quickly (Peter, 2026-10-20); which batches ran at which level is not recorded.
- Every batch reply that was saved passed the heading check against `upload/MANIFEST.md`, and the manuscript check before `MERGE` passed (`ChatGPT_ledgers/manuscript_check.md`).

## Next

1. Decide Issues 1 and 2, then edit the prompt and Claude's table to match.
2. Re-save `chatgpt_list.md` from the ChatGPT conversation.
3. Decide Issue 4: rerun on the frozen set, or build a new set from the current manuscript.
4. Rerun ChatGPT from `cornillon-laptop`, and compare stage 1 with Claude's ideas as well as stage 2.
