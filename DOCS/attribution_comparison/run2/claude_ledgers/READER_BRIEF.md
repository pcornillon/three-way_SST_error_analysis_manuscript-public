# Reader brief — Claude's independent stage-1 attribution (Task #47, run 2)

You are one of eight readers. Together you are building, independently of any earlier attempt, a list of the ideas in a scientific manuscript and of how an AI assistant (Claude) contributed to each. A separate ChatGPT run does the same thing from the same files; the two will be compared, so independence matters more than speed.

## What you may read — and what you must not

READ ONLY these:
- `definitions_prompt.txt` in this folder: the definitions (idea, idea split, work split, classes i/p/R/E/none, prompts, evidence). Apply them exactly. Ignore its "HOW TO WORK" section, which is for the ChatGPT run; your procedure is below.
- Your assigned batch folders under `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/DOCS/attribution_comparison/run2/upload/` (and only those).
- `.../run2/upload/2_records/DECISIONS.md` and `.../run2/upload/2_records/LOG.md`, to look things up.
- `manuscript_tex/current_manuscript.tex` and `manuscript_tex/manuscript_2026-07-20.tex` in this folder: the current manuscript and the pre-log baseline, to check whether an idea is in the current text and whether it was already in the baseline.

DO NOT open, grep or list anything else in the repository — in particular not `SESSIONS/`, `LATEX/`, `TASKS.md`, `STATUS.md`, `PENDING-TASKS.md`, any file in `DOCS/` outside `run2/upload/`, or anything named `*attribution*`, `*genai*`, `*ai_contribution*`, `*appendix_ai*`. Those hold an earlier attribution, and seeing it would destroy the independence this exercise exists to provide. Lines reading "[Line removed …]" or "[Sentence removed …]" were deliberately redacted; do not try to recover them.

## Procedure

1. Read every file of your batches in full, entry by entry, in order. Do not search them for keywords instead of reading: ideas are often discussed under names other than the manuscript's.
2. For every candidate idea you meet (see the definition of "idea"), record or update one ledger row. Also record ideas that may since have left the manuscript; mark whether it is in the current manuscript (check `current_manuscript.tex`) and whether it is already in the baseline.
3. When the same idea appears in several prompts, keep one row and add the prompts.

## Output

Write your ledger to `ledger_GG.md` in this folder (GG = your group number, given in your task), as a markdown table with these columns, one row per idea:

| name (≤12 words) | first appearance | proposer | in current ms? | in baseline? | class | idea_c | work_c | a d r | prompts | evidence |

- first appearance and prompts use session form: `MMDD_HHMM-P##` (date and start time of the session log file name, then the `## P##` number in that log); for a split log (`…_part2of4.md`) use the original log's name. Ranges allowed (`0829_1230-P43–P47`).
- class, idea_c (assistant share of origination, multiple of 5), work_c (assistant share of work), a d r (h/c/b/- for analysis, drafting, revision) are provisional, from your batches alone.
- evidence: ≤40 words including one verbatim quotation ≤25 words, cited as `MMDD_HHMM P##`.

Above the table, list each file you read with its first and last `## ` heading, copied exactly. Below the table, under 150 words: what you could not read or judge, and which rows you are least sure of.

Your final reply to the parent should be one line: the ledger path and its row count. Work only from what the files show; never invent a quotation, a prompt number or a percentage — write NA instead.
