"""Compare Claude's and another model's attribution tables, row by row (Task #47, D73).

Both files must be in the CSV format of DOCS/attribution_comparison/claude.csv:
  id,class,idea_h,idea_c,work_h,work_c,analysis,drafting,revision,prompts,evidence

Run from the repo root:
  python3 ISSUE_ANALYSES/Python/compare_attribution.py \
      DOCS/attribution_comparison/claude.csv DOCS/attribution_comparison/chatgpt.csv

Prints a summary and writes DOCS/attribution_comparison/comparison.csv (or the optional third
argument), one row per idea.
"""
import csv
import re
import sys
from collections import Counter

CLASSES = ['i', 'p', 'R', 'E', 'none']


def load(path):
    rows = {r['id'].strip(): r for r in csv.DictReader(open(path, newline=''))}
    return rows


def prompts(cell):
    """Expand 'P10-P12 P40 0829_1230-P43 0829_1230-P43-P45' into a set of prompt keys.

    The session-form range (run 2, ChatGPT) expands to 0829_1230-P43 ... 0829_1230-P45.
    'NA' is no prompt.
    """
    out = set()
    for tok in (cell or '').split():
        if tok == 'NA':
            continue
        m = re.fullmatch(r'(?:(\d{4}_\d{4})-)?P(\d+)-P(\d+)', tok)
        if m:
            pre = f'{m[1]}-' if m[1] else ''
            out.update(f'{pre}P{n}' for n in range(int(m[2]), int(m[3]) + 1))
        else:
            out.add(tok)
    return out


def num(x):
    try:
        return int(x)
    except (TypeError, ValueError):
        return None


def kappa(pairs):
    n = len(pairs)
    po = sum(a == b for a, b in pairs) / n
    ca, cb = Counter(a for a, _ in pairs), Counter(b for _, b in pairs)
    pe = sum(ca[k] * cb[k] for k in set(ca) | set(cb)) / n ** 2
    return (po - pe) / (1 - pe) if pe < 1 else float('nan')


def main(a_path, b_path, out_path='DOCS/attribution_comparison/comparison.csv'):
    A, B = load(a_path), load(b_path)
    ids = sorted(set(A) | set(B))
    missing_a = [i for i in ids if i not in A]
    missing_b = [i for i in ids if i not in B]
    both = [i for i in ids if i in A and i in B]
    out, cls, d_idea, d_work, adr, jac = [], [], [], [], [], []
    for i in both:
        a, b = A[i], B[i]
        ca, cb = a['class'].strip(), b['class'].strip()
        cls.append((ca, cb))
        di = (abs(num(a['idea_c']) - num(b['idea_c']))
              if None not in (num(a['idea_c']), num(b['idea_c'])) else None)
        dw = (abs(num(a['work_c']) - num(b['work_c']))
              if None not in (num(a['work_c']), num(b['work_c'])) else None)
        if di is not None:
            d_idea.append(di)
        if dw is not None:
            d_work.append(dw)
        agree = sum(a[k].strip() == b[k].strip() for k in ('analysis', 'drafting', 'revision'))
        adr.append(agree)
        pa, pb = prompts(a['prompts']), prompts(b['prompts'])
        j = len(pa & pb) / len(pa | pb) if pa | pb else float('nan')
        jac.append(j)
        out.append([i, ca, cb, a['idea_c'], b['idea_c'], di, a['work_c'], b['work_c'], dw,
                    agree, len(pa), len(pb), len(pa & pb), f'{j:.2f}'])
    with open(out_path, 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['id', 'class_a', 'class_b', 'idea_c_a', 'idea_c_b', 'abs_diff_idea',
                    'work_c_a', 'work_c_b', 'abs_diff_work', 'adr_agree_of_3',
                    'n_prompts_a', 'n_prompts_b', 'n_prompts_shared', 'prompt_jaccard'])
        w.writerows(out)
    mean = lambda xs: sum(xs) / len(xs) if xs else float('nan')
    print(f'ideas compared: {len(both)}   only in {a_path}: {missing_b}   only in {b_path}: {missing_a}')
    print(f'class agreement: {sum(x == y for x, y in cls)}/{len(cls)}   Cohen kappa {kappa(cls):.2f}')
    print('class confusion (rows: A, columns: B):')
    print('      ' + ''.join(f'{c:>6}' for c in CLASSES))
    for ca in CLASSES:
        print(f'{ca:>6}' + ''.join(f'{sum(1 for x in cls if x == (ca, cb)):>6}' for cb in CLASSES))
    print(f'idea_c: mean |diff| {mean(d_idea):.1f} pts, within 10 pts on {sum(d <= 10 for d in d_idea)}/{len(d_idea)}')
    print(f'work_c: mean |diff| {mean(d_work):.1f} pts, within 10 pts on {sum(d <= 10 for d in d_work)}/{len(d_work)}')
    print(f'analysis/drafting/revision: {sum(adr)}/{3 * len(adr)} cells agree')
    print(f'prompts: mean Jaccard {mean([j for j in jac if j == j]):.2f}')
    print(f'wrote {out_path}')


if __name__ == '__main__':
    main(*sys.argv[1:4])
