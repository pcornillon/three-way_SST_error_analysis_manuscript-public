# Common-list brief — Task #47, run 2 (LOG P1014)

Two models independently listed the ideas in a scientific manuscript and how an AI assistant contributed to each: Claude (`claude_stage1.csv`, ids C01–C80) and ChatGPT (`chatgpt_stage1.csv`, ids X01–X91). Your job is to build **one common idea list** from the two, which both models will then score afresh in stage 2. You are not scoring anything.

## What you may read — and what you must not

READ ONLY:
- `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/DOCS/attribution_comparison/run2/claude_stage1.csv` and `chatgpt_stage1.csv` (same folder), and `claude_stage1_notes.md`, `chatgpt_stage1_notes.md`.
- The definitions in `/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-manuscript/4b800cc4-ac19-4e29-b913-759791d276ab/scratchpad/claude_stage1/definitions_prompt.txt` (ignore its HOW TO WORK section).
- The current manuscript and the pre-log baseline, in that scratchpad folder: `manuscript_tex/current_manuscript.tex` and `manuscript_tex/manuscript_2026-07-20.tex`. Ignore `%` comments and `\iffalse … \fi` blocks: they are not in the manuscript.
- Files under `.../run2/upload/` if you need to check where an idea was discussed.

DO NOT open anything else in the repository — not `SESSIONS/`, `LATEX/`, `TASKS.md`, `STATUS.md`, other `DOCS/` files, the ledgers, or anything named `*genai*`, `*ai_contribution*`, `*appendix_ai*`, or `*attribution*` outside `run2/`. They hold an earlier attribution.

## Procedure

1. Match rows across the two lists that describe the same idea. Matching is by content — the idea, its section and its anchor — not by name.
2. **Granularity.** Where one list has one broad row and the other several finer rows, choose the level at which a reader would cite the idea (the definitions' rule): do not split one finding into its separate numbers, and do not merge two findings a reader would cite separately. Record every such call.
3. **Only ideas in the current manuscript.** Check each unmatched row, and every row with section NA (ChatGPT's X77–X91), against `current_manuscript.tex`. Keep it if the idea is there, with its section and an anchor; otherwise drop it and list it under "dropped".
4. Keep every idea that either list has and the manuscript contains, even if only one model found it. Do not judge whether it deserved a row beyond the granularity rule.
5. Do not carry over either model's class, splits, proposer or evidence. The common list must not show how either model scored an idea.

## Output (write into `.../run2/common/`)

`common_list.csv`, one row per idea, in order of first appearance in the current manuscript, header exactly:

id,idea,section,anchor,claude_ids,chatgpt_ids,logs

- id: K01, K02, …
- idea: under 12 words, in double quotes, neutral wording (neither model's name verbatim if they differ).
- section: as numbered in the current manuscript (appendices by letter).
- anchor: verbatim, at most 15 words, from the sentence where the idea is first developed (not the abstract); check it is verbatim in `current_manuscript.tex` (LaTeX macros may be expanded to their text). Double quotes inside are doubled.
- claude_ids, chatgpt_ids: the source rows, space-separated, or NA.
- logs: the session-log files (as named in `run2/upload/batch_NN/`, e.g. `2026-08-24_1617_EDT_cornillon-laptop.md`) where either list places the idea's first appearance or prompts, space-separated, or NA. Convert LOG.md running numbers (P237) via `run2/upload/2_records/LOG.md`, whose rows link to their session log. This column is for building stage-2 upload groups; it is not shown to either model.

`common_notes.md`, under 400 words: counts (matched, Claude-only, ChatGPT-only, merged, split, dropped); every granularity call, one line each, naming the C and X ids; the dropped rows with one-line reasons; the rows you are least sure of.

Final reply to the parent: one line with the two paths and the row count. Never invent an anchor or a source id; write NA instead.
