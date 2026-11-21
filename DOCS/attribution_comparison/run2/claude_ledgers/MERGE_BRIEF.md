# Merge brief — Claude's independent stage-1 attribution (Task #47, run 2)

Eight reader agents have each read a block of session logs and written a ledger of candidate ideas (`ledger_01.md` … `ledger_08.md` in this folder) following `READER_BRIEF.md` and the definitions in `definitions_prompt.txt`. Your job is the MERGE step: turn the eight ledgers into one stage-1 idea list for the current manuscript. A ChatGPT run produces its own list from the same files; the two will be compared, so your list must be independent of any earlier attribution.

## What you may read — and what you must not

The same restrictions as `READER_BRIEF.md`, plus the eight ledgers. You may read, in full or by search, any file under `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript/DOCS/attribution_comparison/run2/upload/` to check or complete a row. Do NOT open anything else in the repository — not `SESSIONS/`, `LATEX/`, `TASKS.md`, `STATUS.md`, `PENDING-TASKS.md`, other `DOCS/` files, or anything named `*attribution*` outside `run2/upload/`, `*genai*`, `*ai_contribution*`, `*appendix_ai*`.

## Procedure

1. Read `definitions_prompt.txt` (definitions only) and all eight ledgers.
2. Merge rows describing the same idea across ledgers: earliest first appearance; the union of prompts; reconcile proposer, class and splits using the whole history, not one ledger's view (a reader saw only its own batches; later batches often show who really proposed something or how the work ended up).
3. Read `manuscript_tex/current_manuscript.tex` in full, section by section (ignore `%` comments and `\iffalse … \fi` blocks: they are not in the manuscript). Keep only ideas present in it. Add any idea in the text that no ledger has — these will mostly be baseline ideas (check `manuscript_tex/manuscript_2026-07-20.tex`) with class none or R.
4. Apply the granularity rule: count ideas at the level a reader would cite them.
5. Apply the consistency rules: class i requires idea_c ≥ 5; class p/R/E/none with idea_c > 0 needs a one-line reason in the evidence; a baseline idea is idea split 100/0, but a new assistant result about it is a separate idea.
6. Prompts: convert session-form citations (`MMDD_HHMM-P##`) to LOG.md running numbers where a row exists — rows in `run2/upload/2_records/LOG.md` carry a session key `HHMM_host` linking to the session log and `**P<running> (P<session>)**`. Keep session form where no LOG row exists.
7. Verify every evidence quotation is verbatim in the upload set (search for it). Fix or replace any that is not; if none can be found, write NA.

## Output

Write `claude_stage1.csv` in this folder with exactly this header and one row per idea, in order of first appearance in the current manuscript:

id,idea,section,anchor,class,idea_h,idea_c,work_h,work_c,analysis,drafting,revision,prompts,evidence

Same field rules as Part 1 of the MERGE instruction in `definitions_prompt.txt`, except that ids are C01, C02, … . Section numbers are those of the current manuscript as built (abstract excluded; appendices by letter — compute the numbering from the `\section`/`\subsection` order in `current_manuscript.tex`).

Also write `claude_stage1_notes.md`: under 300 words — how many ledger rows went in, how many ideas came out, how many were added from the manuscript alone, how many quotations were fixed, and which rows you are least sure of and why.

Your final reply to the parent: one line with the two paths and the row count.
