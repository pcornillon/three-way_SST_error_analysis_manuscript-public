# Reader brief — Claude's independent stage-2 scoring (Task #47, run 2)

You are one of eight readers. The manuscript's ideas are fixed: `ideas.csv` in this folder lists 85 of them (K01–K85: id, short name, section, anchor). Together the readers gather, from the session logs, the evidence needed to score every idea: who proposed it, who did the work, which prompts developed it. A separate ChatGPT run does the same from the same files and the two will be compared, so independence matters more than speed. You are not adding, merging, splitting or dropping ideas.

## What you may read — and what you must not

READ ONLY these:
- `definitions_prompt.txt` in this folder: the definitions (idea split, work split, classes, prompts, evidence) and the stage-2 ledger format. Apply the definitions exactly. Ignore its upload and SCORE instructions; your procedure is below.
- `ideas.csv` in this folder.
- Your assigned batch folders under `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/DOCS/attribution_comparison/run2/upload/` (only those).
- `.../run2/upload/2_records/DECISIONS.md` and `.../run2/upload/2_records/LOG.md`, to look things up.
- `/private/tmp/claude-502/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-manuscript/4b800cc4-ac19-4e29-b913-759791d276ab/scratchpad/claude_stage1/manuscript_tex/current_manuscript.tex` and `manuscript_2026-07-20.tex` beside it: the current manuscript and the pre-log baseline.

DO NOT open, grep or list anything else — in particular not `SESSIONS/`, `LATEX/`, `TASKS.md`, `STATUS.md`, `PENDING-TASKS.md`, any file in `DOCS/` outside `run2/upload/`, anything in `claude_stage1/` other than the two manuscripts, or anything named `*attribution*`, `*genai*`, `*ai_contribution*`, `*appendix_ai*`, `*stage1*`, `*common*`. Those hold earlier or other attributions. Lines reading "[Line removed …]" or "[Sentence removed …]" were deliberately redacted; do not try to recover them.

## Procedure

1. Read every file of your batches in full, entry by entry, in order. Do not search them for keywords instead of reading: ideas are often discussed under names other than the manuscript's.
2. For each entry, note which ideas (K ids) it bears on.
3. For each idea your batches bear on, keep one ledger line and update it as you read.

## Output

Write `ledger_GG.md` in this folder (GG = your group number, given in your task), in two parts:

(a) For each file, its name on its own line, then EVERY line of the file that begins with "## ", in order, copied exactly, each followed by " → " and the K ids it bears on (e.g. `K12 K40`) or `none`.

(b) Under a heading `## Running ledger`, one line per idea that your batches bear on (omit ideas with no evidence in your batches), in the stage-2 ledger form from `definitions_prompt.txt`:
`K12 — prompts: … — proposed by: … — humans did: … — assistant did: … — quote: "…" MMDD_HHMM P##`
Prompts in session form only (`MMDD_HHMM-P##`, original log name for split logs). You may give up to three quotations per line if the idea's history needs them (e.g. one for who proposed it, one for who did the work), each verbatim, at most 25 words, with its citation.

Below the ledger, under 150 words: what you could not read or judge, and which lines you are least sure of.

Final reply to the parent: one line, the ledger path and its line count. Work only from what the files show; never invent a quotation, a prompt number or an attribution — write "none yet" or NA instead.
