# Idea-description brief — Task #47 run 2

Peter (Peter Cornillon, the second author; an oceanographer who knows the science) is deciding how
the AI assistant's contribution to each idea of a manuscript is disclosed. The idea list
(K01–K85) names each idea in five to ten words, which is too short for him to recall what the idea
is. Your job: for each of your ideas, write a title and a description he can read without opening
anything else.

Repo root: `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript`. Read only;
write only your own output file (named in your task), in `DOCS/attribution_comparison/run2/ideas/`.

## Inputs

- `DOCS/attribution_comparison/run2/common/common_list.csv` — id, short idea, section, and an anchor quotation that locates the idea in the current manuscript.
- `LATEX/sections/*.tex` — the current manuscript. Find the anchor (grep a few distinctive words; macros like `{\amsre}` stand for AMSR-E) and read the surrounding paragraph(s).
- `DOCS/attribution_comparison/run2/upload/1_manuscript/manuscript_2026-07-20.txt` — the manuscript before the logs began (the baseline). Note whether the idea was already there.
- `DOCS/attribution_comparison/run2/claude_stage2.csv`, `chatgpt_stage2.csv` — each model's class and its evidence line for the idea.
- `DOCS/attribution_comparison/run2/adjudication/proposals_*.md` — for some ideas, a log reader's proposed call with quotations. Use it where it exists.
- `SESSIONS/*.md` — the session logs, if you need them; a citation `1012_1518 P20` is `## P20 · …` in `SESSIONS/2026-10-12_1518_*.md`.

## Output — one section per idea, in id order

```
## Kxx — <title>

**The idea.** <description>

**The assistant's part.** <description>
```

- **Title:** a full, specific phrase, up to about fifteen words, saying what the idea claims or does — not a topic label. "Requiring all nine 10 km cells around the buoy to be valid removes cloud-edge matchups" rather than "3x3 cloud screen".
- **The idea:** three to six sentences. What the manuscript says or does, where (section and, if useful, figure or table label), and why it matters to the paper's argument. Quote numbers only as the manuscript states them, and say if the idea was already in the baseline.
- **The assistant's part:** two to four sentences. What the two models' evidence says the assistant contributed, in plain words; where the two models differ, what the difference is about. If a proposal file covers the idea, say what it proposes. Do not restate class letters or percentages — those are added from the CSVs by script.

## Rules

- Never invent a number, quotation, citation or result. If you cannot find the idea in the manuscript, say so in the description.
- AMSR-E and MODIS are **sensors** on one satellite (*Aqua*), never "satellites".
- Plain markdown prose. Put any token containing an underscore or math subscript in backticks (`σ_MODIS`, `r_AM`, `c_AM`), because the renderer otherwise eats underscores.
- Do not start a line with `#` except the section headings.
- End your reply with one line: the ids you wrote.
