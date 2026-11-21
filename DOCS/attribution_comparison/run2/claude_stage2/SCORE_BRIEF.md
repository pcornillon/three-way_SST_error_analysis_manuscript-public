# Score brief — Claude's independent stage-2 scoring (Task #47, run 2)

Eight reader agents have each read a block of session logs and written a ledger of evidence (`ledger_01.md` … `ledger_08.md` in this folder) for a fixed list of 85 ideas (`ideas.csv`), following `READER_BRIEF.md` and the definitions in `definitions_prompt.txt`. Your job is the SCORE step: score every idea K01–K85. A ChatGPT run scores the same list from the same files; the two will be compared, so your scores must be independent of any earlier attribution.

## What you may read — and what you must not

The same restrictions as `READER_BRIEF.md`, plus the eight ledgers and this brief. You may read, in full or by search, any file under `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/DOCS/attribution_comparison/run2/upload/` to check or complete a row. Do NOT open anything else in the repository — not `SESSIONS/`, `LATEX/`, `TASKS.md`, `STATUS.md`, `PENDING-TASKS.md`, other `DOCS/` files, the `claude_stage1/` folder in the scratchpad except its `manuscript_tex/`, or anything named `*stage1*`, `*common*`, `*genai*`, `*ai_contribution*`, `*appendix_ai*`, or `*attribution*` outside `run2/upload/`.

## Procedure

1. Read `definitions_prompt.txt` (definitions only), `ideas.csv` and all eight ledgers.
2. For each idea, combine the ledger lines across readers: the union of prompts; proposer, humans' work and assistant's work judged from the whole history, not one reader's view (a reader saw only its batches; later batches often show who really proposed something or how the work ended up).
3. An idea with thin evidence (e.g. "quote: none yet", or no ledger line at all) — look it up in the logs the ledgers point to and in `current_manuscript.tex` and the baseline, before scoring. An idea in the baseline manuscript and never developed in the logs is idea split 100/0, class none (or R if its only change was the manuscript-wide reprocessing).
4. Score with the definitions exactly: class order i > p > R > E > none; class i requires idea_c ≥ 5; class p/R/E/none with idea_c > 0 needs a one-line reason in the evidence; a baseline idea is idea split 100/0; wording a human dictated is human drafting.
5. Verify every quotation you use is verbatim in the cited entry (search the upload files). A quotation with "…" may be used only if each piece is verbatim. If none can be found, write the evidence without a quotation.

## Output

Write `claude_stage2.csv` in this folder with exactly this header and one row per idea K01…K85, in order:

id,class,idea_h,idea_c,work_h,work_c,analysis,drafting,revision,prompts,evidence

Field rules as in Part 1 of the SCORE instruction in `definitions_prompt.txt`: prompts in session form (`MMDD_HHMM-P##`), space-separated, NA if none; evidence at most 40 words in double quotes, internal double quotes doubled, with one verbatim quotation of at most 25 words cited as `MMDD_HHMM P##` where one exists.

Also write `claude_stage2_notes.md`: under 300 words — class counts; how many quotations you fixed or dropped; which ideas you looked up beyond the ledgers; the rows you are least sure of and why.

Final reply to the parent: one line with the two paths and the row count.
