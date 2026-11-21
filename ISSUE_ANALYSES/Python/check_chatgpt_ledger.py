"""Check a ChatGPT batch reply in the per-entry form against the uploaded files (Task #47 run 2, LOG P963).

For every file of the named batches, compares the "## " headings ChatGPT listed with the file's own,
in order, and reports the ledger rows added or changed since a previous reply.

Run from the repo root:
  python3 ISSUE_ANALYSES/Python/check_chatgpt_ledger.py <reply.md> <batch numbers...> [--prev <earlier reply.md>]
e.g. python3 ISSUE_ANALYSES/Python/check_chatgpt_ledger.py \
       DOCS/attribution_comparison/run2/ChatGPT_ledgers/ledger_batch_02-03_reread.md 2 3 \
       --prev DOCS/attribution_comparison/run2/ChatGPT_ledgers/ledger_batch_01_reread.md
"""
import glob
import os
import re
import sys

RUN = 'DOCS/attribution_comparison/run2/'


def norm(h):
    return re.sub(r'\s+', ' ', h.replace('`', '')).strip()


def ledger_rows(text):
    tail = text[text.find('unning ledger'):] if 'unning ledger' in text else text
    # a ledger row starts with its id (K12 — …); a quotation may itself contain an arrow
    return {l.split(' — ')[0].strip(): l.strip() for l in tail.splitlines()
            if re.match(r'\s*[A-Z]\d{2} — ', l)}


def main():
    args = sys.argv[1:]
    prev = None
    if '--prev' in args:
        k = args.index('--prev')
        prev = args[k + 1]
        args = args[:k] + args[k + 2:]
    reply, batches = args[0], [int(b) for b in args[1:]]
    r = open(reply).read()
    files = [f for b in batches for f in sorted(glob.glob(f'{RUN}upload/batch_{b:02d}/*.md'))]
    names = [os.path.basename(f) for f in files]
    bad = 0
    for f, n in zip(files, names):
        real = [norm(l[3:]) for l in open(f) if l.startswith('## ')]
        i = r.find(n)
        if i < 0:
            print(f'{n}: NOT IN REPLY')
            bad += 1
            continue
        ends = [r.find(m, i + 1) for m in names + ['unning ledger']]
        ends = [r.rfind('\n', 0, e) + 1 if e > i else e for e in ends]  # cut at the start of that line
        sec = r[i:min([e for e in ends if e > i] or [len(r)])]
        got = [norm(re.sub(r'\s*→.*$', '', l.strip().strip('`'))[3:])
               for l in sec.splitlines() if l.strip().strip('`').startswith('## ')]
        mism = [(a, b) for a, b in zip(real, got) if not (a.startswith(b[:50]) or b.startswith(a[:50]))]
        flag = '' if len(real) == len(got) and not mism else '   <-- CHECK'
        bad += bool(flag)
        print(f'{n}: file {len(real)}, listed {len(got)}, mismatched {len(mism)}{flag}')
        for a, b in mism:
            print(f'    file: {a[:70]}\n    gpt:  {b[:70]}')
    print('BATCH DONE present' if 'BATCH DONE' in r else 'BATCH DONE MISSING')
    rows = ledger_rows(r)
    print(f'ledger rows: {len(rows)}')
    if prev:
        old = ledger_rows(open(prev).read())
        for k in rows:
            if k not in old:
                print(f'  new:     {rows[k][:160]}')
            elif norm(rows[k]) != norm(old[k]):
                print(f'  changed: {rows[k][:160]}')
        for k in old:
            if k not in rows:
                print(f'  dropped: {old[k][:160]}')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
