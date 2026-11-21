<!-- CONTRACT: Task #47. The step-by-step procedure for a GenAI-contribution attribution run: who does what, in what order, with the exact prompts. Written after run 2 (2026-11-12/13). The prompt ChatGPT gets lives in genai_attribution_prompt.md; this file says how to run it. Update this file when a run teaches something; do not fork copies. -->
# GenAI attribution procedure — `three-way_SST_error_analysis_manuscript`

**Step by step: what Claude does and what Peter does to attribute the manuscript's ideas between the authors and the AI assistant, with Claude and ChatGPT working independently from the same logs.** Written 2026-11-13 from run 2 (Task #47, LOG P934–P1014), so that the next run starts without the false starts of this one.

## Contents

1. Overview
2. Before you start (Peter)
3. The first prompt to Claude (Peter)
4. Part A — Claude builds the ChatGPT upload set
5. Part B — Claude's own stage 1
6. Part C — ChatGPT's stage 1 (Peter, with Claude checking)
7. Part D — the common list
8. Part E — stage 2 and after (not yet written)
9. What went wrong in run 2, and what this procedure does about it
10. Files

## 1. Overview

| Step | Who | Produces |
|------|-----|----------|
| A. Upload set | Claude | `run2/upload/` (git-ignored), `MANIFEST.md`, `REDACTIONS.md` |
| B. Claude's stage 1 | Claude (agents) | `claude_stage1.csv`: every idea, with class, splits, prompts, evidence |
| C. ChatGPT's stage 1 | Peter runs it, Claude checks | `chatgpt_stage1.csv`: every idea, with class and proposer |
| D. Common list | Claude (fresh agent) | `common/common_list.csv` |
| E. Stage 2 | both models | both score every idea on the common list |
| F. Markers and appendix | Claude, via the manuscript lane | `\aic` markers, `14_appendix_ai.tex` |
| G. Before the repo goes public | Peter | log review for anything not to publish; A.M.'s agreement |

A and B run at the same time; C can start as soon as A is done. In run 2, C ran from 2026-11-12 23:58 EST to 2026-11-13 17:52 EST (LOG P940–P1010), most of it between 14:45 and 17:52 on the second day, including a re-read of ten batches.

**Independence is the point of the exercise.** Neither model sees an earlier attribution, the other model's list, or the `\aic` markers. Everything below that looks like fuss — the stripped PDF, the redactions, the read restrictions on Claude's agents, the fresh agent for each merge — exists to protect that. Claude never tells ChatGPT which ideas it missed.

"run2" in the paths below becomes "run3" (and so on) in a later run.

## 2. Before you start (Peter)

1. The manuscript is finished, or close enough that the idea list will not change. The run reads the current `LATEX/`.
2. **ChatGPT.** Run 2 used GPT-6.1 Terra in LibreChat on the URI account.
   - **Clear LibreChat's saved memory** (run 2's first reply said "Updated saved memory", so memory was on), and turn memory and chat-history reference off for the run.
   - Start a **new conversation**, outside any project or folder holding earlier attribution files.
   - Set the thinking level to the highest, and check that the first reply shows a "Thought for …" line.
3. Be at the machine that holds the repo (`cornillon-laptop` in run 2): the upload set is git-ignored and exists only where Claude built it.

## 3. The first prompt to Claude (Peter)

Start a fresh Claude session in `three-way_SST_error_analysis_manuscript` and paste the lines between the two rows of dots, changing the run number:

....................
Task #47: run the GenAI attribution again from scratch, as run 3, following DOCS/genai_attribution_procedure.md. Do not use or look at the results of any earlier run. Do Part A (upload set) and Part B (your own stage 1, with agents) now, give me the ChatGPT prompt on the clipboard when Part A is done, and tell me when I can start Part C.
....................

That one prompt replaces the first five exchanges of run 2 (LOG P934–P939), in which the two-list design, the upload set, the fresh merge agent and the browser question were settled one at a time.

## 4. Part A — Claude builds the ChatGPT upload set

1. `git pull`, then `./overleaf.sh pull`, and check `git status` for conflicts, so the set is built from the manuscript as it really is.
2. Copy `ISSUE_ANALYSES/Python/attribution_upload_set_run2.py` to `…_run3.py` and update it:
   - `OUT` → `DOCS/attribution_comparison/run3/`.
   - `DROP_SESSIONS`: add every session since run 2 that was about the attribution only — including run 2's own sessions and **this run's session** — so no log shows an earlier answer.
   - `DROP_ENTRIES`: add attribution-only entries inside otherwise scientific sessions.
   - `redacted_decisions`: add every new `D##` about the attribution (run 2 dropped D71, D73, D94).
   - Run it; it rebuilds `main.pdf` in a scratch copy with `\aic` and `\aicentry` defined empty and `14_appendix_ai` left out, and stops if the build fails or still links markers.
3. Check for leaks: grep the upload set for "attribution", `aic`, "AI contribution", "genai", `i\d`/`p\d` marker names, and read every hit. Only the scientific sense of "attribution" may survive. Every removal is listed in `REDACTIONS.md`, and every removed line is replaced by a visible "[Line removed …]" note, never silently.
4. **Rebuild the set only before readers start, or check afterwards that the batch contents did not change** (run 2 rebuilt it under running readers to drop D94; the batches were unchanged).
5. Update "What is where" and "How to run it" in `DOCS/genai_attribution_prompt.md` for the new folder, and put the prompt (the text between its dots) on Peter's clipboard with `pbcopy`.
6. The baseline manuscript goes in as `.txt`: ChatGPT refuses a `.tex` upload (LOG P941). The builder already does this.

## 5. Part B — Claude's own stage 1

Claude's half is done by agents, never by the session itself, because the session has seen the earlier attribution while building the upload set.

1. **Reader folder** in the session scratchpad (`<scratchpad>/claude_stage1/`):
   - `definitions_prompt.txt`: the prompt text between the dots of `genai_attribution_prompt.md` (`awk '/^\.{20}$/{n++; next} n==1'`).
   - `manuscript_tex/current_manuscript.tex`: every `\input{sections/…}` of `LATEX/main.tex` except `14_appendix_ai`, in build order, with `\aic{…}` removed and `%` comment lines that mention the disclosure dropped. Readers get LaTeX, not the PDF, so they can search it.
   - `manuscript_tex/manuscript_2026-07-20.tex`: the baseline.
2. **Reader brief**: copy `run2/claude_ledgers/READER_BRIEF.md`. Its read restrictions are the important part: the readers may open only their batches, the two records, the definitions and the two manuscripts — not `SESSIONS/`, `LATEX/`, the spine files, or anything named `*attribution*`, `*genai*`, `*ai_contribution*`, `*appendix_ai*`.
3. **Eight reader agents in parallel**, each with four or five consecutive batches (run 2: 01–05, 06–10, 11–14, 15–19, 20–23, 24–27, 28–31, 32–35). Each writes `ledger_GG.md`: every file's first and last `## ` heading, then one row per candidate idea.
4. **Check each ledger** as it arrives: the reported headings against `MANIFEST.md`, mechanically; and its token count against the words it had to read (about 1.3 tokens per word). A reader that used far fewer tokens than its batches contain may have skimmed; spot-check its prompt citations against the logs.
5. **Merge in a fresh agent** with `run2/claude_ledgers/MERGE_BRIEF.md`: it merges the eight ledgers, reads the whole current manuscript to add ideas no ledger found, applies the granularity and consistency rules, converts prompt citations to LOG.md running numbers, and verifies every quotation. Output: `claude_stage1.csv` (C01…) and `claude_stage1_notes.md`.
6. Copy the briefs, ledgers and outputs from the scratchpad into `run2/claude_ledgers/` and `run2/`, and commit. **The scratchpad is temporary**; anything not copied is lost when the session ends.

## 6. Part C — ChatGPT's stage 1 (Peter, with Claude checking)

**Peter does steps 1–8 in LibreChat; after each save, Claude checks the reply and commits it.** Claude says which files to upload next.

1. **Paste the prompt** that Claude put on the clipboard (it begins "START FROM SCRATCH"). ChatGPT replies READY and one line per class. Paste that reply to Claude, who checks it against the definitions.
2. **Send the per-entry instruction, before any upload.** In run 2 it was added after batch 11, when skimming was found, and ten batches had to be re-read. Paste the lines between the two rows of dots:

   ....................
   Change part (a) of every batch reply from now on. For each file, list EVERY line that begins with "## ", in order, copied exactly, each followed by " → " and either the short name(s) of the ledger idea(s) that entry bears on, or "none". I will check this list against the file line by line. If you cannot see the whole of a file, say so and name the last heading you can see, rather than guessing. Keep (b), the full running ledger, and (c), BATCH DONE, as before. Read every entry in full; ideas are often discussed without the name they have in the manuscript.
   ....................

3. **Upload the manuscripts**: the two files in `run2/upload/1_manuscript/`, then type `NEXT`.
4. **Upload the records**: the two files in `run2/upload/2_records/`, then type `NEXT`.
5. **Upload the batches**, `batch_01` to `batch_35`, one or two folders per message, typing `NEXT` with each. Attach the files and type `NEXT` in the same message.
6. **Save every reply.** In ChatGPT, click the reply's copy button; then, in Claude's prompt, type (with the `!`, which runs it in Claude's shell and logs it):

   ```
   ! pbpaste > DOCS/attribution_comparison/run2/ChatGPT_ledgers/ledger_batch_01-02.md
   ```

   - Name the file for the batches in that reply, two-digit numbers joined by a hyphen (`ledger_batch_35.md` for one).
   - **`>` overwrites.** A re-read gets its own name (`ledger_batch_04_reread.md`), never the original's.
   - Without the `!`, the line is a message to Claude, not a command.
7. **Claude checks each saved reply** with

   ```
   python3 ISSUE_ANALYSES/Python/check_chatgpt_ledger.py <reply.md> <batch numbers> --prev <previous reply.md>
   ```

   which compares every listed heading with the file, in order, and reports the ledger rows added, changed or dropped since the previous reply. A file marked `<-- CHECK`, a missing BATCH DONE, or a reply that says it cannot see a file means: upload that batch again and say it was not read in full. Peter does not check headings himself.
8. **Before MERGE, re-attach the manuscripts.** By batch 35 they had dropped out of ChatGPT's view in run 2. Upload the two `1_manuscript/` files again with the lines between the two rows of dots:

   ....................
   Before MERGE: quote the first sentence of the abstract of the current manuscript, and the first sentence of the abstract of the baseline manuscript.
   ....................

   Paste the reply to Claude, who checks both sentences against the sources.
9. **MERGE, narrowed.** The prompt's own MERGE asks for splits, prompts and evidence from every log, which ChatGPT can no longer see at this point; in run 2 it returned two rows. Send instead the lines between the two rows of dots:

   ....................
   Do a MERGE, narrowed as follows. Do not reconstruct prompt histories, quotations or effort splits now; those will be scored in a second stage, with the relevant logs attached again.

   1. Go through the current manuscript (main.pdf, attached above) section by section, including the appendices, and add any idea in the text that is missing from your running ledger. Most will be baseline ideas.
   2. Reply with one CSV code block, with this header line exactly, and nothing else in the block:
   id,idea,section,anchor,first_appearance,proposer,class
   - One row for every idea in your final running ledger, plus those added in step 1, in order of first appearance in the current manuscript. Merge rows only if they are the same idea, and drop none silently.
   - id is X01, X02, …; idea is under 12 words, in double quotes; section is the section number or appendix letter where the idea is first developed; anchor is a short quotation from main.pdf where it appears, in double quotes; first_appearance is as in your ledger (MMDD_HHMM P##) or NA; proposer is as in your ledger, in double quotes; class is i, p, R, E or none, your best provisional call, never "pending".
   - If you are cut off, I will type CONTINUE FROM X<nn>; resume from that ID without repeating the header.
   3. Then, under 150 words: which sections of main.pdf you could see in full and which not, and which ledger rows you merged or dropped, and why.
   ....................

10. **Save the reply in two pieces.** The copy button takes the CSV block only.
    - Copy the reply and run `! pbpaste > DOCS/attribution_comparison/run2/chatgpt_stage1_reply.md`.
    - Then select the text below the CSV block by hand, copy it, and run `! pbpaste > DOCS/attribution_comparison/run2/chatgpt_stage1_notes.md`.
    - Claude checks the CSV (columns, header underscores, every ledger row present, anchors in the source) and writes `chatgpt_stage1.csv`.

If the conversation breaks: start a new one, paste the prompt, then the per-entry instruction, then the last saved ledger, and continue with the next batch.

## 7. Part D — the common list

Claude gives it to a fresh agent with `run2/common/COMMON_BRIEF.md`. The agent matches the two stage-1 lists by content, settles granularity (one broad row against several fine ones), drops ideas not in the current manuscript, and writes `common/common_list.csv` (K01…) with the source C and X ids and the session logs each idea is discussed in. **The common list carries no class, split, proposer or evidence from either model**, so that stage 2 scores each idea afresh. Peter has nothing to do in Part D.

## 8. Part E — stage 2 and after (not yet written)

Stage 2, in which both models score every idea on the common list, was being designed when this file was written. What is settled:

- ChatGPT scores in **small groups of ideas, each sent with the session logs that group needs** (the `logs` column of the common list), because uploads drop out of its view over a long conversation.
- Every group reply carries a check Claude can run, in the spirit of the per-entry headings.
- Peter clears LibreChat's memory and starts a new conversation for it.

**Measured 2026-11-13 (LOG P1016): stage 2 cannot be cut down to the entries the lists cite.** The two stage-1 lists cite 533 of the 890 log entries, about 406,000 of the 627,000 words, and one idea's entries overlap another's, so per-idea packs would upload more than the logs themselves. The draft design is therefore **a second read in order**: ChatGPT gets `upload/stage2/ideas.csv` (id, idea, section, anchor only), reads the 35 batches again with the per-entry check from the start, keeps one ledger line per idea (prompts, proposer, what the assistant did, one quotation), and scores all 85 at `SCORE`, with the manuscripts re-attached. Claude's side runs the same way: eight readers with the same idea file, then a fresh scoring agent. The draft prompt is the last section of `genai_attribution_prompt.md`.

Chosen by Peter 2026-11-13 (LOG P1018). **Peter's steps** (ChatGPT, LibreChat):

1. In Memories, delete every memory from the run's dates and untick **Use memory**. Start a new conversation; highest thinking level.
2. Paste the stage-2 prompt (last section of `genai_attribution_prompt.md`; Claude puts it on the clipboard). Paste the READY reply to Claude.
3. Upload `run2/upload/stage2/ideas.csv`, `NEXT`; the two `1_manuscript/` files, `NEXT`; the two `2_records/` files, `NEXT`.
4. Upload `batch_01` … `batch_35`, one or two per message, with `NEXT`. After each reply: copy it, then `! pbpaste > DOCS/attribution_comparison/run2/ChatGPT_stage2/ledger_batch_01-02.md` (named for the batches in it; re-reads get `_reread`). Claude checks each with `check_chatgpt_ledger.py` (headings, and all 85 ledger lines present) and says what to upload next.
5. Re-attach the two `1_manuscript/` files, then type `SCORE`. Copy the reply: `! pbpaste > DOCS/attribution_comparison/run2/chatgpt_stage2_reply.md`; select the text below the CSV and `! pbpaste > DOCS/attribution_comparison/run2/chatgpt_stage2_notes.md`.

**Claude's side:** eight readers with `run2/claude_stage2/READER_BRIEF.md` on the stage-1 groups, ledger in the same per-entry form (checked with the same script); then a fresh scoring agent merges the ledgers and writes `claude_stage2.csv` in the SCORE format.

[[WHY: comparison and Peter's adjudication — to be added after both stage-2 lists exist]]

Then: the `\aic` markers and `14_appendix_ai.tex` are rewritten from the stage-2 result through the manuscript lane, and before the repo goes public Peter reads the logs for anything not to publish and gets A.M.'s agreement (STATUS.md).

## 9. What went wrong in run 2, and what this procedure does about it

| What happened | Cost | Now |
|---|---|---|
| Design settled one question at a time (two lists or one, who merges, browser or not) | five exchanges before any work | §3: one first prompt |
| ChatGPT refused the baseline as `.tex` | one rebuild | builder writes `.txt` |
| ChatGPT skimmed batches 02–11: LibreChat hands the model retrieved chunks, and first/last headings are easy to retrieve | ten batches re-read | §6 step 2: per-entry headings from the start, checked by script |
| `pbpaste` typed without `!`; a re-read saved over the original; typos in file names | a few repairs each | §6 step 6: naming rule, `>` warning |
| Manuscripts and logs dropped out of ChatGPT's view before MERGE | first MERGE returned 2 rows | §6 steps 8–9: re-attach, narrowed MERGE |
| Copy button took only the CSV, not the notes | one extra save | §6 step 10 |
| LibreChat memory was on | unknown; stage 1 started with "Updated saved memory" | §2: clear it first |

## 10. Files

| Path | What it is |
|------|------------|
| `DOCS/genai_attribution_prompt.md` | the stage-1 prompt ChatGPT gets, and the per-run "What is where" |
| `ISSUE_ANALYSES/Python/attribution_upload_set_run2.py` | builds the upload set |
| `ISSUE_ANALYSES/Python/check_chatgpt_ledger.py` | checks a ChatGPT batch reply against the files |
| `DOCS/attribution_comparison/run2/MANIFEST.md`, `REDACTIONS.md` | what is in each batch; what was removed (never uploaded) |
| `DOCS/attribution_comparison/run2/claude_ledgers/` | reader and merge briefs, the eight reader ledgers |
| `DOCS/attribution_comparison/run2/ChatGPT_ledgers/` | every saved ChatGPT batch reply |
| `DOCS/attribution_comparison/run2/claude_stage1.csv`, `chatgpt_stage1.csv` | the two stage-1 lists |
| `DOCS/attribution_comparison/run2/common/` | the common-list brief and output |
| `DOCS/attribution_comparison/SUMMARY.md` | run 1 (October 2026) and its issues |
