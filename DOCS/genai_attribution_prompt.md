<!-- CONTRACT: Task #47. A project-independent version of the attribution prompt, for running the same exercise through another model (ChatGPT) and comparing tables. Edit the prompt here; do not fork copies. -->
# GenAI attribution prompt (generic) — `three-way_SST_error_analysis_manuscript`

**A project-independent prompt that asks an AI model to attribute a manuscript's ideas between its human authors and an AI assistant, from the working logs, in a format that can be compared row by row with Claude's table.** Task #47, drafted 2026-10-12; rewritten 2026-10-14 for D73 and for direct comparison; run instructions brought into line with the folders on 2026-10-14, after the markers entered `LATEX/`.

## What is where (run 2)

The first run's map and run steps (frozen set at `cd027d5`, 19 batches) are in git history at commit `9ccff80`, and its results in `attribution_comparison/SUMMARY.md`.

Run 2 lives in `DOCS/attribution_comparison/run2/`, built by `ISSUE_ANALYSES/Python/attribution_upload_set_run2.py` from the current tree:

| Path | What it is | Upload? | In git? |
|------|------------|---------|---------|
| `upload/1_manuscript/` | `main.pdf`, rebuilt with the `\aic` markers empty and the AI appendix left out; `manuscript_2026-07-20.txt`, the baseline LaTeX source (commit `4cffce9`), named `.txt` because ChatGPT refuses a `.tex` upload | yes | no |
| `upload/2_records/` | `DECISIONS.md` without D71 and D73; `LOG.md` without the rows that record the attribution; leaking lines redacted | yes | no |
| `upload/batch_01/` … `batch_35/` | the session logs, at most ten files and about 22,000 words per batch | yes | no |
| `MANIFEST.md` | build commit, batches, each file's first and last `## ` heading | **no** | yes |
| `REDACTIONS.md` | every session, entry, row and line removed, and why | **no** | yes |

The session logs leave out three whole sessions (the 2026-10-12 16:42 EDT attribution lane, the 2026-10-14 23:05 EDT ChatGPT run, and this run's 2026-11-12 23:08 EST session) and the attribution-only entries of two others. In the remaining entries, a line or sentence that names the markers, the AI appendix or the attribution files is replaced by a visible "[Line removed …]" or "[Sentence removed …]" note. Rebuild the set by re-running the script; it rewrites `upload/`, `MANIFEST.md` and `REDACTIONS.md`.

## How to run it (run 2)

1. **Start a fresh ChatGPT conversation that cannot see the first run**: not inside a Project holding the October files, and with memory and chat-history reference turned off for the run. Raise the thinking level to the highest, and check that the first reply shows a "Thought for …" line.
2. Paste the prompt (the lines between the two rows of dots below). It replies READY and one line per class; check those against the definitions.
3. Upload the two files in `run2/upload/1_manuscript/`, type `NEXT`; the two in `run2/upload/2_records/`, type `NEXT`.
4. Upload each `run2/upload/batch_NN/` folder's files in turn, `batch_01` to `batch_35`, typing `NEXT` after each. **Check the reported headings against `run2/MANIFEST.md`**; a wrong heading means the model searched instead of reading — re-upload that batch and say so. Save every batch reply (copy it in ChatGPT, then from the repo root `pbpaste > DOCS/attribution_comparison/run2/ChatGPT_ledgers/ledger_batch_NN.md`): the latest ledger is what resumes a broken conversation.
   **Per-entry check (from 2026-11-13, LOG P961–P963).** The first/last-heading check proved too weak in LibreChat: batches 02–11 passed it while ChatGPT's ledger held 11 of the ~33 manuscript ideas Claude's readers found first raised there, and none from `2026-08-24_1617`. LibreChat appears to hand the model retrieved chunks, and a file's first and last headings are easy to retrieve. Since then part (a) of every batch reply lists **every** `## ` heading of every file, each with the ledger idea(s) it bears on or "none"; Claude checks the list against the file. A re-read of `batch_05` in this form listed all 26 entries and added two assistant-originated ideas from `2026-08-24_1617` (`ledger_batch_05_reread.md`). The instruction, sent once with the `batch_05` files (and again at the start of any resumed conversation):
   "Change part (a) of every batch reply from now on. For each file, list EVERY line that begins with "## ", in order, copied exactly, each followed by " → " and either the short name(s) of the ledger idea(s) that entry bears on, or "none". I will check this list against the file line by line. If you cannot see the whole of a file, say so and name the last heading you can see, rather than guessing. Keep (b), the full running ledger, and (c), BATCH DONE, as before. Read every entry in full; ideas are often discussed without the name they have in the manuscript."
5. Before `MERGE`, send `Before MERGE: quote the first sentence of the abstract of the current manuscript, and the first sentence of the abstract of the baseline manuscript.` If either is wrong, re-upload `1_manuscript/` first.
6. Type `MERGE`. Save the CSV block as `run2/chatgpt_stage1.csv` (check that the header's underscores survived the copy) and Part 2 as `run2/chatgpt_stage1_notes.md`.
7. Stop there. The stage-2 instruction is written once Claude's stage-1 list also exists: both lists are merged into one common list, and both models score every idea on it (Peter, LOG P935).

If ChatGPT is cut off mid-CSV, type `CONTINUE FROM X<nn>`. If it loses track, start a fresh conversation, paste the prompt, then the last saved ledger, and continue with the next batch.

## The prompt (second run, from scratch — 2026-11-12)

Rewritten 2026-11-12 (LOG P934) for a fresh run on the finished manuscript, in parallel with a fresh Claude attribution; neither model sees the other's list until both stage-1 lists exist. It covers stage 1 only. The stage-2 instruction (scoring a common idea list) will be sent separately once the stage-1 lists are in. Changes from the 2026-10 prompt, from the findings in `attribution_comparison/SUMMARY.md` ("Major issues"): an explicit instruction to disregard the earlier run; class `R` keeps "only" (Issue 1); corrections inside the humans' ideas are `p` unless they change a headline value or conclusion (Issue 2, Peter's p2/p8 and i10 rulings); class `i` requires a non-zero assistant idea share, and a new assistant result about a baseline idea is a separate idea (Issue 6); guidance on granularity; `none` rows included; stage-1 output is a CSV with an anchor quotation. The 2026-10 prompt is in git history at commit `9ccff80`.

....................

START FROM SCRATCH. You may have done this exercise for this manuscript before, in this or another conversation, or have saved memories about it. Disregard all of that: earlier idea lists, ledgers, classes, splits and conclusions. Do not consult or reuse them. Work only from the files I upload in this conversation. If you notice yourself recalling an earlier result, say so and set it aside.

You are helping the authors of a scientific manuscript disclose, honestly and checkably, how an AI assistant contributed to it. The work was done over many sessions in which a human author directed an AI assistant (a large language model with access to the project's files, code and data). Every session was logged. You will be given: the current manuscript; the manuscript as it stood the day before the logs begin (the "baseline"); the project's decision log; a one-line-per-prompt index (LOG.md); and the full session logs, in which each human prompt is quoted verbatim, followed by the assistant's response. Your result will be compared with an attribution made independently by another model, so follow the output format exactly.

Work only from what the files show. Do not invent a log entry, a quotation, a prompt number or a percentage. Where evidence is missing, write NA.

DEFINITIONS

An "idea" is any element a careful reader would recognise as a contribution of the manuscript: a scientific finding, an interpretation, a method or methodological choice, a test or check that changed a conclusion, a correction to a previously stated result, or a framing that organises the paper. Count ideas at the level at which a reader would cite them: do not split one finding into its separate numbers, and do not merge two findings a reader would cite separately. Only ideas present in the current manuscript count; an idea that was discussed in the logs but is not in the current manuscript is left out of the final list.

For each idea you give two splits, human/assistant, each as two integers that are multiples of 5 and sum to 100. Both are estimates, not measurements.

Idea split — who originated the idea:
1. Measure origination, not effort. If a human asked for a specific analysis and the assistant carried it out, the idea is the human's, however much work it took.
2. A result, interpretation, derivation, defect or correction that the assistant found and proposed, and that the human's request did not anticipate, counts toward the assistant, even though it was found while doing work the human asked for. Rule 2 is not cancelled by rule 1: a human directing the work does not make an unanticipated finding the human's.
3. Asking a question counts in proportion to how much it determined the answer. "Why does this look wrong?" earns less than "check whether X is caused by Y."
4. Human judgement that selected, rejected or reshaped an assistant proposal counts toward the human. Approval alone ("yes") does not.
5. An idea already present in the baseline manuscript is the humans': idea split 100/0. If the assistant later changed its substance, that shows in the work split and the class, not the idea split. But a new result the assistant found about a baseline idea is a separate idea, scored on its own.

Work split — who did the work on the idea: analysis (code written and run), drafting (first text of the manuscript passage) and revision (later changes to it), together. Count human direction, review and checking as work only where the logs show substantive effort — running code, writing equations or text, editing the manuscript — not approval. Wording a human dictated in a prompt is human drafting, even if the assistant typed it into the file. Work done before the logs begin is the humans'.

Analysis, drafting, revision — one code each: h (humans), c (assistant), b (both), - (none, e.g. no computation involved).

Class — the most important kind of contribution the assistant made to the idea, in this order of importance: ideas > processing > writing.
- i: the assistant originated part of the intellectual content — a result, an interpretation, a derivation, a correction of a published result, or a correction of the manuscript's own result that changed a headline value or a conclusion.
- p: the idea was the humans'; the assistant's contribution was computation, code, a check, a small derivation, or a small correction within the humans' idea that changed no headline value or conclusion.
- R: the assistant's ONLY contribution was its part in a manuscript-wide reprocessing (for example, regenerating every number, table and figure), which will be covered by one general statement rather than marked at each idea. If the assistant did anything else for the idea, the class is not R.
- E: the assistant's only contribution was writing — wording, terminology, organisation.
- none: the assistant made no contribution.
An idea gets the highest class that applies. Consistency: class i requires idea_c of at least 5; class p, R, E or none with idea_c above 0 needs a one-line reason in the evidence.

Prompts — every logged prompt whose prompt or response develops, computes, tests, drafts, revises, corrects or debates the idea. Exclude bookkeeping (commit, push, logging, task status) and passing mentions. Identify a prompt by its running number in LOG.md (e.g. P237); consecutive prompts may be written as a range (P237-P240). A prompt that has no row in LOG.md is written as the session log's date and start time from its file name, then its number in that log: 0829_1230-P43 for "## P43" in 2026-08-29_1230_EDT_....md. Do not list background (⚙) entries.

Evidence — at most 40 words: who proposed the idea and where, with one verbatim quotation of at most 25 words in double quotes, cited as MMDD_HHMM P## (e.g. 0807_1209 P55). Cite decision-log entries as D##.

Anchor — a verbatim quotation of at most 15 words from the current manuscript, from the sentence where the idea is first developed (the abstract does not count).

HOW TO WORK

First, reply only with READY and one line per class (i, p, R, E, none) saying in your own words when it applies. Then I will upload the files in steps, typing NEXT after each. The session logs arrive in many batches; long logs are split into parts, and each part says which log it belongs to. Read each batch in full, entry by entry — do not search it; ideas are often discussed without the name they have in the manuscript. After each batch, reply only with: (a) for every file in the batch, its name and the first and last line that begins with "## ", copied exactly — this is checked; (b) your running ledger — one line per idea found so far: a short name, first appearance (MMDD_HHMM P##), proposer, provisional class; (c) BATCH DONE. Keep the ledger complete in every reply, because earlier batches may fall out of your memory and the ledger is what carries forward. If I paste a ledger at the start of a conversation, continue from it.

When I type MERGE (stage 1): check every section of the current manuscript, including the appendices, against your ledger, so that ideas in the text but never discussed in the logs are included (they will mostly be baseline ideas with class none or R). Then reply with exactly two parts.

Part 1 — one CSV code block, with this header line exactly, one line per idea, in order of first appearance in the current manuscript, and nothing else:
id,idea,section,anchor,class,idea_h,idea_c,work_h,work_c,analysis,drafting,revision,prompts,evidence
- id is X01, X02, …
- idea is under 12 words, in double quotes.
- section is the section or appendix number where the idea is first developed (e.g. 6.2, B).
- anchor and evidence are in double quotes; any double quote inside them is doubled ("").
- class is one of i, p, R, E, none.
- idea_h + idea_c = 100 and work_h + work_c = 100, multiples of 5.
- analysis, drafting, revision are each one of h, c, b, -.
- prompts are separated by single spaces, no commas.
- If your reply is cut off, I will type CONTINUE FROM X<nn>; resume the CSV from that ID without repeating the header.

Part 2 — under 200 words: what you read, what you could not read, which rows you are least sure of and why.

Then wait. A second-stage instruction will follow.

....................

## Stage 2 prompt (run 2) — 2026-11-13, LOG P1016–P1018

Draft for the second-read design (§8 of `genai_attribution_procedure.md`): ChatGPT reads the 35 batches again with the fixed common list, keeping one ledger line per idea, and scores at SCORE. It repeats the stage-1 definitions verbatim, so it stands alone in a new conversation. The per-entry check is built in from the start. Upload `run2/upload/stage2/ideas.csv` (id, idea, section, anchor only — no source ids, no log hints).

....................

START FROM SCRATCH. You may have done this exercise for this manuscript before, in this or another conversation, or have saved memories about it. Disregard all of that: earlier idea lists, ledgers, classes, splits and conclusions. Do not consult or reuse them. Work only from the files I upload in this conversation. If you notice yourself recalling an earlier result, say so and set it aside.

You are helping the authors of a scientific manuscript disclose, honestly and checkably, how an AI assistant contributed to it. The work was done over many sessions in which a human author directed an AI assistant (a large language model with access to the project's files, code and data). Every session was logged. You will be given: a fixed list of the manuscript's ideas; the current manuscript; the manuscript as it stood the day before the logs begin (the "baseline"); the project's decision log; a one-line-per-prompt index (LOG.md); and the full session logs, in which each human prompt is quoted verbatim, followed by the assistant's response. Your result will be compared with an attribution made independently by another model, so follow the output format exactly.

Work only from what the files show. Do not invent a log entry, a quotation, a prompt number or a percentage. Where evidence is missing, write NA.

DEFINITIONS

An "idea" is any element a careful reader would recognise as a contribution of the manuscript: a scientific finding, an interpretation, a method or methodological choice, a test or check that changed a conclusion, a correction to a previously stated result, or a framing that organises the paper. Count ideas at the level at which a reader would cite them: do not split one finding into its separate numbers, and do not merge two findings a reader would cite separately. Only ideas present in the current manuscript count; an idea that was discussed in the logs but is not in the current manuscript is left out of the final list.

For each idea you give two splits, human/assistant, each as two integers that are multiples of 5 and sum to 100. Both are estimates, not measurements.

Idea split — who originated the idea:
1. Measure origination, not effort. If a human asked for a specific analysis and the assistant carried it out, the idea is the human's, however much work it took.
2. A result, interpretation, derivation, defect or correction that the assistant found and proposed, and that the human's request did not anticipate, counts toward the assistant, even though it was found while doing work the human asked for. Rule 2 is not cancelled by rule 1: a human directing the work does not make an unanticipated finding the human's.
3. Asking a question counts in proportion to how much it determined the answer. "Why does this look wrong?" earns less than "check whether X is caused by Y."
4. Human judgement that selected, rejected or reshaped an assistant proposal counts toward the human. Approval alone ("yes") does not.
5. An idea already present in the baseline manuscript is the humans': idea split 100/0. If the assistant later changed its substance, that shows in the work split and the class, not the idea split. But a new result the assistant found about a baseline idea is a separate idea, scored on its own.

Work split — who did the work on the idea: analysis (code written and run), drafting (first text of the manuscript passage) and revision (later changes to it), together. Count human direction, review and checking as work only where the logs show substantive effort — running code, writing equations or text, editing the manuscript — not approval. Wording a human dictated in a prompt is human drafting, even if the assistant typed it into the file. Work done before the logs begin is the humans'.

Analysis, drafting, revision — one code each: h (humans), c (assistant), b (both), - (none, e.g. no computation involved).

Class — the most important kind of contribution the assistant made to the idea, in this order of importance: ideas > processing > writing.
- i: the assistant originated part of the intellectual content — a result, an interpretation, a derivation, a correction of a published result, or a correction of the manuscript's own result that changed a headline value or a conclusion.
- p: the idea was the humans'; the assistant's contribution was computation, code, a check, a small derivation, or a small correction within the humans' idea that changed no headline value or conclusion.
- R: the assistant's ONLY contribution was its part in a manuscript-wide reprocessing (for example, regenerating every number, table and figure), which will be covered by one general statement rather than marked at each idea. If the assistant did anything else for the idea, the class is not R.
- E: the assistant's only contribution was writing — wording, terminology, organisation.
- none: the assistant made no contribution.
An idea gets the highest class that applies. Consistency: class i requires idea_c of at least 5; class p, R, E or none with idea_c above 0 needs a one-line reason in the evidence.

Prompts — every logged prompt whose prompt or response develops, computes, tests, drafts, revises, corrects or debates the idea. Exclude bookkeeping (commit, push, logging, task status) and passing mentions. Identify a prompt by its running number in LOG.md (e.g. P237); consecutive prompts may be written as a range (P237-P240). A prompt that has no row in LOG.md is written as the session log's date and start time from its file name, then its number in that log: 0829_1230-P43 for "## P43" in 2026-08-29_1230_EDT_....md. Do not list background (⚙) entries.

Evidence — at most 40 words: who proposed the idea and where, with one verbatim quotation of at most 25 words in double quotes, cited as MMDD_HHMM P## (e.g. 0807_1209 P55). Cite decision-log entries as D##.

Anchor — a verbatim quotation of at most 15 words from the current manuscript, from the sentence where the idea is first developed (the abstract does not count).

THIS IS STAGE 2

The list of ideas is fixed: ideas.csv, one row per idea (id K01…K85, a short name, the section, and an anchor quotation from the manuscript). Do not add, merge, split or drop ideas. Your job is to score every idea on the list from the session logs, using the definitions above. Where the definitions say how to identify a prompt, use in this stage the session form only: MMDD_HHMM-P## (date and start time from the log's file name, then the "## P##" number), e.g. 0829_1230-P43; for a split log (…_part2of4.md) use the original log's name.

HOW TO WORK

First, reply only with READY and one line per class (i, p, R, E, none) saying in your own words when it applies. Then I will upload the files in steps, typing NEXT after each: ideas.csv; the two manuscripts; the two records; then the session logs in batches. Read each batch in full, entry by entry — do not search it; ideas are often discussed without the name they have in the manuscript.

After each batch, reply only with:
(a) for each file in the batch, its name, then EVERY line that begins with "## ", in order, copied exactly, each followed by " → " and either the id(s) of the ideas that entry bears on (e.g. K12 K40) or "none". I will check this list against the file line by line. If you cannot see the whole of a file, say so and name the last heading you can see, rather than guessing.
(b) your running ledger: one line for EVERY idea K01…K85, in order, even those with nothing yet, in this form:
K12 — prompts: <session-form prompts so far> — proposed by: <human / assistant / both / not yet seen> — humans did: <at most 20 words> — assistant did: <at most 20 words> — quote: "<at most 25 words, verbatim>" MMDD_HHMM P##
Write "none yet" for parts with no evidence. Keep the ledger complete in every reply: earlier batches will fall out of your memory, and the ledger is what carries forward.
(c) BATCH DONE.

If I paste a ledger at the start of a conversation, continue from it.

When I type SCORE: I will first attach the two manuscripts again. Then reply with exactly two parts.

Part 1 — one CSV code block, with this header line exactly, one line per idea K01…K85 in order, and nothing else:
id,class,idea_h,idea_c,work_h,work_c,analysis,drafting,revision,prompts,evidence
- class is one of i, p, R, E, none.
- idea_h + idea_c = 100 and work_h + work_c = 100, multiples of 5.
- analysis, drafting, revision are each one of h, c, b, -.
- prompts: session form, separated by single spaces, no commas; NA if none.
- evidence in double quotes; any double quote inside it is doubled ("").
- Score from your ledger and the manuscripts. Every quotation must come from your ledger, verbatim; never write one from memory.
- If your reply is cut off, I will type CONTINUE FROM K<nn>; resume from that ID without repeating the header.

Part 2 — under 200 words: what you could not read, and which rows you are least sure of and why.

....................
