# Adjudication brief — Task #47 run 2, stage-2 disagreements

You are proposing, for the human author (Peter), a call on ideas where two models scored the AI
assistant's contribution to a manuscript differently. Peter decides; you propose, with evidence he
can check. Work from the files, not from either model's conclusion: both may be wrong.

Repo root: `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript`. Read only;
write only your own output file (named in your task).

## Definitions — read first

`DOCS/genai_attribution_prompt.md`, section "Stage 2 prompt (run 2)": the definitions of idea
split, work split, analysis/drafting/revision codes and class (`i`, `p`, `R`, `E`, `none`), and
the consistency rule. Apply them exactly. In short: class `i` means the assistant originated part
of the intellectual content (needs idea_c ≥ 5); `p` means the idea was the humans' and the
assistant computed, coded, checked or made a small correction; `E` means its only contribution was
wording. An idea present in the baseline manuscript has idea split 100/0, but a new result the
assistant found about it is a separate idea.

## Inputs

- `DOCS/attribution_comparison/run2/common/common_list.csv` — the idea (id, idea, section, anchor quotation in the current manuscript).
- `DOCS/attribution_comparison/run2/claude_stage2.csv` and `chatgpt_stage2.csv` — the two scores and evidence, one row per id.
- `DOCS/attribution_comparison/run2/upload/1_manuscript/manuscript_2026-07-20.txt` — the baseline manuscript, the day before the logs begin. Check whether the idea is already there.
- `LATEX/sections/*.tex` — the current manuscript.
- `SESSIONS/*.md` — the full session logs. A prompt cited as `1012_1518-P20` is heading `## P20 · …` in `SESSIONS/2026-10-12_1518_*.md` (glob on `_1518_` with the date; a log may span several days). A range `1012_1518-P17-P20` is P17 to P20. Each entry has `### Prompt` (Peter's words, verbatim) and `### Response` (the assistant's).
- `DECISIONS.md` (repo root) — the `D##` decisions, often naming who proposed what.

## Method, per idea

1. Read the idea and its anchor in the current manuscript; check the baseline for it.
2. Read the prompts each model's evidence quotes, then the other prompts both models cite, and as many of the rest as you need to settle who originated what. Prompts both models cite matter most. You need not read every cited prompt; say which you read.
3. Decide: class, idea_h/idea_c, work_h/work_c (multiples of 5), and which model is closer.

## Output

Write `DOCS/attribution_comparison/run2/adjudication/<your file>`, one section per idea:

```
## Kxx — <idea>
- **Proposed:** class <c> · idea <h>/<c> · work <h>/<c>
- **Closer:** Claude | ChatGPT | neither | both equally
- **Why:** two to four sentences: who first raised the idea, what the assistant added, whether that addition is intellectual content or processing or wording.
- **Evidence:** one to three verbatim quotations, each with its citation (`1012_1518 P20`, prompt or response), copied exactly from the log.
- **Read:** the prompts you read.
- **Confidence:** high | medium | low, and what would change it.
```

Quotations must be verbatim; check each against the file before writing it. If you cannot find a
model's quotation where it says, report that. Never invent a quotation, citation or number. End
your reply with a two-line summary: the ids and proposed classes.
