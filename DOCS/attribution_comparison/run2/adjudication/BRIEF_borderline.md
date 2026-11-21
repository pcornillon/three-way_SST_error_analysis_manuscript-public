# Borderline brief — Task #47 run 2

Nine ideas were dropped from the AI-attribution list because the assistant's contribution looked
like running an analysis Peter (the human author) had asked for. Peter has now given the test
that decides them. Apply it, from the session logs, and report for each idea which side it falls on.

## Peter's test, in his words (2026-11-16)

> Often, I ask for a plot because something is bothering me or I'm not sure of what the results
> would look like. I might well have done these on my own. You see the results before me
> since you created the plots so you flag the unusual result(s) but I would likely have seen it as
> well. In other cases, you flag results in the data or their plots that I may have missed. These
> should definitely been attributed to you. The first case I would not have attributed to you
> unless the processing was complex and you sorted it out.

So each idea is one of:

- **A — would have seen it.** Peter asked for the analysis or plot; the assistant made it and reported a feature that is plain in the output Peter asked for. Not attributed.
- **A+ — complex processing sorted out.** As A, but getting a trustworthy result needed non-trivial work the assistant worked out itself (a defect found and fixed, a method designed, a confound removed). Attributed.
- **B — might have missed it.** The assistant pointed to something in the data or plots that is not the obvious reading of what Peter asked for: a feature in a different panel or subset, a pattern needing a further cut, a result contrary to what the plot seems to show, a link to another part of the paper. Attributed.

For an idea that is not an analysis Peter requested (a framing, a figure choice, a caveat, a
statistical property), apply the same spirit: would Peter, looking at the same material, most
likely have seen it himself (A), or did the assistant supply something he might well have missed (B)?

## Inputs

Repo root: `/Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript`. Read only;
write only your own output file in `DOCS/attribution_comparison/run2/adjudication/`.

- `DOCS/attribution_comparison/run2/IDEAS.md` — each idea's title, description, and both models' scores.
- `DOCS/attribution_comparison/run2/claude_stage2.csv`, `chatgpt_stage2.csv` — each model's `prompts` column lists the prompts that bear on the idea, and an evidence quotation.
- `DOCS/attribution_comparison/run2/adjudication/proposals_*.md` — earlier proposals (only some ideas).
- `SESSIONS/*.md` — the session logs. `1021_1556 P127` is heading `## P127 · …` in `SESSIONS/2026-10-21_1556_*.md`; each entry has `### Prompt` (Peter, verbatim) and `### Response` (the assistant).
- `DECISIONS.md`, `LATEX/sections/*.tex` as needed.

## Method, per idea

1. Find the prompt where Peter asked for the analysis (or raised the point), and read what he expected or wanted.
2. Read the assistant's response: what it produced, what it pointed to, and whether that was the obvious feature of the requested output or something further.
3. Note any processing difficulty the assistant resolved on the way.
4. Read Peter's next prompt: did he react as to something he had seen, or as to something new?

## Output

Write your file, one section per idea:

```
## Kxx — <title from IDEAS.md>
- **Category:** A | A+ | B
- **Peter asked:** one sentence, with citation.
- **The assistant pointed to:** one or two sentences, with citation.
- **Why this category:** two to four sentences.
- **Evidence:** one to three verbatim quotations with citations, each checked against the log.
- **Confidence:** high | medium | low.
```

Never invent a quotation or citation. End with one line: id and category for each.
