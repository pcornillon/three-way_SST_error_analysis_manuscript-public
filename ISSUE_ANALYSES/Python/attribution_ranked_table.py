"""Rank the run-2 attribution ideas for Peter's review (Task #47, D94).

Reads, under DOCS/attribution_comparison/run2/:
  common/common_list.csv                 ideas K01-K85
  claude_stage2.csv, chatgpt_stage2.csv  the two stage-2 scores
  significance.csv                       significance 1-5 of each idea to the paper (Claude's
                                         scoring, rubric in RANKED.md)
  adjudication/proposals_*.md            proposed calls on disputed ideas, from the log readers
  rerank.csv                             per idea: kind of contribution, keep or drop, new
                                         significance 3-5 and its basis (Peter's rule, LOG P1082)
  calls.csv                              Peter's review of each kept idea: approved, modified or
                                         rejected, any share or significance he set, his words
                                         (LOG P1090)
and writes run2/RANKED.md.

Three passes, all recorded in RANKED.md: wording removed (first significance 1, both models E or
none, or proposed call E); the significance-2 ideas dropped except K05 and K55 (Peter, LOG P1082);
then every remaining idea dropped or kept by the kind of contribution, and the kept ones re-scored
by what the contribution changed (rerank.csv).

Run from the repo root:  python3 ISSUE_ANALYSES/Python/attribution_ranked_table.py
"""
import csv
import glob
import html
import os
import re

RUN = 'DOCS/attribution_comparison/run2'
WORDING = {'E', 'none'}
SPLIT_GAP = 25
RUBRIC = [  # first scoring, by where the idea is stated (significance.csv)
    (5, 'a headline result or method stated in the Abstract'),
    (4, 'stated in the Conclusions but not the Abstract, or a method every headline number depends on'),
    (3, 'a result or method with its own figure, table, equation or subsection, not in the Abstract or Conclusions'),
    (2, 'a supporting check, caveat or design detail inside a section'),
    (1, 'terminology, notation or presentation'),
]
RERANK = [  # Peter's rule, LOG P1082: what the assistant's contribution changed
    (5, 'it changed or created something stated in the Conclusions'),
    (4, 'it changed a value by more than one bootstrap standard deviation, in a result not in the Conclusions'),
    (3, 'it changed no value beyond one bootstrap standard deviation, and nothing in the Conclusions'),
]
KINDS = [
    ('a', 'caught a mistake or overstatement in the text'),
    ('b', 'checked or confirmed something Peter asked about'),
    ('c', 'ran an analysis Peter specified, including when the result surprised him'),
    ('w', 'wording or organisation'),
    ('d', 'found an error in the data or processing that changed results'),
    ('e', 'proposed a method choice that sets reported values'),
    ('f', 'originated a result, derivation or interpretation nobody asked for'),
    ('A / A+ / B', "Peter's test for a result of an analysis he asked for: would have seen it / complex processing sorted out / might have missed it (LOG P1083)"),
]
SIG2_KEPT = {'K05', 'K55'}


def load(p):
    return {r['id']: r for r in csv.DictReader(open(os.path.join(RUN, p), newline=''))}


def proposals():
    out = {}
    pat = re.compile(r'^## (K\d\d)\b.*?\n- \*\*Proposed:\*\*\s*class\s+(\S+)\s*·\s*idea\s+(\d+)/(\d+)'
                     r'\s*·\s*work\s+(\d+)/(\d+).*?\n- \*\*Closer:\*\*\s*([^\n]+)', re.M | re.S)
    for f in sorted(glob.glob(os.path.join(RUN, 'adjudication', 'proposals_*.md'))):
        txt = open(f).read()
        for m in pat.finditer(txt):
            out[m[1]] = dict(cls=m[2].strip('`'), idea_c=int(m[4]), work_c=int(m[6]),
                             closer=m[7].strip(), file=os.path.basename(f))
    return out


def descriptions():
    """Title and description of each idea, from run2/ideas/desc_*.md (empty if none yet)."""
    out = {}
    for f in sorted(glob.glob(os.path.join(RUN, 'ideas', 'desc_*.md'))):
        parts = re.split(r'^## (K\d\d) — (.+)$', open(f).read(), flags=re.M)
        for k in range(1, len(parts), 3):
            body = parts[k + 2].strip()
            # drop a trailing line that only lists ids (some agents end their file with one)
            body = re.sub(r'\n+(?:Ids written:\s*)?(?:K\d\d[ ,]*)+\s*$', '', body)
            out[parts[k]] = (parts[k + 1].strip(), body)
    return out


def r5(x):
    return int(5 * round(x / 5))


def main():
    K, A, B = load('common/common_list.csv'), load('claude_stage2.csv'), load('chatgpt_stage2.csv')
    S = {k: int(v['significance']) for k, v in load('significance.csv').items()}
    RR = load('rerank.csv')
    P, D = proposals(), descriptions()
    CALL = load('calls.csv')
    title = lambda i: D[i][0] if i in D else K[i]['idea']
    wording, sig2, dropped, rows = [], [], [], []
    for i in sorted(K):
        ca, cb = A[i]['class'], B[i]['class']
        ia, ib = int(A[i]['idea_c']), int(B[i]['idea_c'])
        p = P.get(i)
        if S[i] == 1:
            wording.append((i, 'significance 1 (presentation)'))
            continue
        if ca in WORDING and cb in WORDING:
            wording.append((i, f'both models: wording ({ca}, {cb})'))
            continue
        if p and p['cls'] in WORDING:
            wording.append((i, f"proposed call: {p['cls']} ({p['file']})"))
            continue
        if S[i] == 2 and i not in SIG2_KEPT:
            sig2.append(i)
            continue
        r = RR[i]
        if r['keep'] != 'yes':
            dropped.append((i, r['kind'], r['basis']))
            continue
        disputed = ca != cb or abs(ia - ib) >= SPLIT_GAP
        if not disputed:
            cls, share = ca, f'≈{r5((ia + ib) / 2)}'
        elif p:
            cls, share = p['cls'], str(p['idea_c'])
        else:
            cls, share = f'{ca} / {cb}', f'{ia} / {ib}'
        sig, verdict = int(r['significance']), ''
        if i in CALL:
            c = CALL[i]
            verdict = 'Reject' if c['call'] == 'rejected' else 'Include'
            if c['idea_c']:
                verdict += f"; idea share {c['idea_c']}%"
                share = f"{c['idea_c']} (Peter)"
            if c['work_c']:
                verdict += f"; work share {c['work_c']}%"
            if c['significance']:
                verdict += f"; significance {c['significance']} (was {sig})"
                sig = int(c['significance'])
            if c['label']:
                verdict += f"; marker {c['label']}"
        rows.append((sig, i, r['kind'], cls, share, r['basis'], verdict))
    rows.sort(key=lambda r: (-r[0], r[1]))
    C = '<code style="background:transparent; padding:0; border:none; border-radius:0;">'
    t = ['<table style="width: 100%; table-layout: fixed;">', '<colgroup>',
         '<col style="width: 5%;">', '<col style="width: 6%;">', '<col style="width: 28%;">',
         '<col style="width: 6%;">', '<col style="width: 7%;">', '<col style="width: 7%;">',
         '<col style="width: 29%;">', '<col style="width: 12%;">', '</colgroup>', '<thead>', '<tr>',
         '<th align="center">Sig.</th>', '<th align="left">Id</th>', '<th align="left">Idea (section)</th>',
         '<th align="center">Kind</th>', '<th align="center">Class</th>', '<th align="right">AI idea %</th>',
         '<th align="left">What the assistant did, and why this score</th>',
         '<th align="left">Peter\'s call</th>', '</tr>', '</thead>', '<tbody>']
    for s, i, kind, cls, share, basis, verdict in rows:
        t += ['<tr style="background:transparent;">', f'<td align="center">{s}</td>', f'<td>{i}</td>',
              f"<td>{html.escape(title(i))} (§{K[i]['section']})</td>", f'<td align="center">{kind}</td>',
              f'<td align="center">{C}{cls}</code></td>', f'<td align="right">{share}</td>',
              f'<td>{html.escape(basis)}</td>', f'<td>{html.escape(verdict)}</td>', '</tr>']
    t += ['</tbody>', '</table>']
    bullets = lambda xs: '\n'.join(xs)
    md = f"""<!-- Generated by ISSUE_ANALYSES/Python/attribution_ranked_table.py — rerun it rather than editing. -->
# Ranked attribution list, run 2 — `three-way_SST_error_analysis_manuscript`

**Task #47, run 2: the ideas whose AI contribution warrants attribution, ranked by what that contribution changed, and every idea dropped on the way, with the reason.**

**Kind of contribution** (Peter's first three, LOG P1081; the rest Claude's). An idea is kept only if the assistant's contribution includes `d`, `e`, `f`, `A+` or `B`:

{bullets(f'- **{k}** — {d}.' for k, d in KINDS)}

**Significance of the contribution** (Peter's rule, LOG P1082). One bootstrap standard deviation of a headline σ is 0.0005–0.0007 °C (Results), so level 3 in practice means the contribution changed no reported value:

{bullets(f'- **{s}** — {d}.' for s, d in RERANK)}

**Peter's call** is his review of the idea (`run2/calls.csv`, his own words there): **Include** or **Reject**, with any share or significance he set; the description and the AI idea % follow his call. An approved idea gets the marker named (`i` idea, `p` processing) and an entry in the AI appendix of the manuscript.

**Class** is the assistant's contribution as the two models scored it: `i` originated part of the idea, `p` processing. **AI idea %** is the assistant's share of the idea: the mean of the two models' shares for an agreed idea (≈, rounded to 5), the proposed value for a disputed one. What each idea is: `run2/IDEAS.md`. Proposed calls and their quotations: `run2/adjudication/`.

## Kept — {len(rows)} ideas

{chr(10).join(t)}

## Dropped by kind of contribution — {len(dropped)} ideas

The assistant's contribution was only `a`, `b`, `c` or `w`. Every drop of kind `c`, and every drop where a model had given class `i`, was then sorted by Peter's test (LOG P1083–P1084; `adjudication/borderline_1–6.md`): **A**, a result Peter asked for and would likely have seen himself, stays dropped; **A+**, the same but with complex processing the assistant sorted out, and **B**, something he might have missed, are kept. A flag (the assistant noticing that a figure or number contradicts the text) counts as B, but is kept only if it scores 4 or 5: one of minor importance is not worth the reader's attention (Peter, LOG P1085).

{bullets(f'- **{i}** — {html.escape(title(i))}: `{kind}`; {html.escape(basis)}.' for i, kind, basis in dropped)}

## Dropped at significance 2 — {len(sig2)} ideas (Peter, LOG P1082)

{bullets(f'- **{i}** — {html.escape(title(i))}.' for i in sig2)}

## Removed as wording — {len(wording)} ideas

{bullets(f'- **{i}** — {html.escape(title(i))}: {why}.' for i, why in wording)}
"""
    open(os.path.join(RUN, 'RANKED.md'), 'w').write(md)
    print(f'{len(rows)} kept, {len(dropped)} dropped by kind, {len(sig2)} dropped at sig 2, '
          f'{len(wording)} wording; wrote {RUN}/RANKED.md')


if __name__ == '__main__':
    main()
