"""Build the upload set for the Task #47 attribution comparison (D71, D73).

Writes DOCS/attribution_comparison/:
  idea_list.md                 the 39 ideas under neutral IDs A01..A39, in order of first
                               appearance in the text
  idea_key.csv                 A-ID -> Claude's marker -- NOT uploaded
  claude.csv                   Claude's table in the exact CSV format the prompt asks for
  manuscript_2026-07-20.tex    the manuscript source at commit 4cffce9 (the pre-log baseline)
  upload/                      everything ChatGPT gets, in upload order (git-ignored):
    1_manuscript/              main.pdf (a frozen copy) and the baseline .tex
    2_records/                 DECISIONS.md and LOG.md, attribution work removed
    batch_NN/                  the session logs, attribution work removed, split at entry
                               boundaries into parts of at most MAX_WORDS words and packed
                               into batches of at most BATCH_WORDS words and BATCH_FILES files
    3_idea_list/idea_list.md
    MANIFEST.md                for Peter, NOT uploaded: commit, batches, and each file's first
                               and last entry heading, to check the model's reading report

Run from the repo root:  python3 ISSUE_ANALYSES/Python/attribution_upload_set.py
"""
import csv
import glob
import os
import re
import shutil
import subprocess
import sys

OUT = 'DOCS/attribution_comparison/'
UP = OUT + 'upload/'
TABLE = 'DOCS/genai_contribution_attribution.md'
BASELINE = '4cffce9'
MAX_WORDS = 20000      # per uploaded file
BATCH_WORDS = 22000    # per batch
BATCH_FILES = 10       # ChatGPT accepts about 10 files per message
ATTRIB_SESSION = '2026-10-12_1642_EDT_cornillon-laptop.md'   # this lane's own log
# Entries of the 15:18 session that ran or moved the attribution (its P9, P10, P12, and the
# background turns that received the attribution agents' reports).
LEAKY_1518 = re.compile(r'^## (P9|P10|P12) ·|^## ⚙ Background event · .*[Aa]ttribution')
LEAKY_TEXT = re.compile(r'1642_cornillon-laptop|Task #47|genai|\bD71\b|\bD73\b|'
                        r'contribution attribution|attribution (?:table|lane|agent|into|to a second)|h / h\+c / c')


def table_rows():
    s = open(TABLE).read()
    rows = []
    for r in re.findall(r'<tr style="background:transparent;">(.*?)</tr>', s, re.S):
        rows.append([re.sub('<[^>]+>', '', x).strip()
                     for x in re.findall(r'<td[^>]*>(.*?)</td>', r, re.S)])

    def first_where(t):
        w = t[1].split(',')[0].strip()
        if w.startswith('§'):
            return tuple(int(x) for x in w[1:].split('.'))
        return (90,) if w.startswith('Appendix') else (99,)
    return sorted(rows, key=first_where)   # stable: ties keep table order


def prompt_tokens(cell):
    """'P1–P3, P9; no LOG row: 0829_1230 P43' -> 'P1-P3 P9 0829_1230-P43'"""
    main, _, miss = cell.partition('; no LOG row:')
    toks = [t for t in main.replace('–', '-').replace(',', ' ').split() if t != '—']
    toks += [f'{a}-P{b}' for a, b in re.findall(r'(\d{4}_\d{4}) P(\d+)', miss)]
    return ' '.join(toks)


def write_ideas(rows):
    with open(OUT + 'idea_list.md', 'w') as f:
        f.write('# Idea list for the attribution comparison\n\n'
                "The manuscript's ideas, in order of first appearance in the text. Use the ID "
                'exactly as given. Section numbers refer to the current manuscript '
                '(`main.pdf`).\n\n| ID | Idea | First appears |\n|----|------|---------------|\n')
        for n, t in enumerate(rows, 1):
            f.write(f'| A{n:02d} | {t[0]} | {t[1]} |\n')
    with open(OUT + 'idea_key.csv', 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['id', 'claude_marker', 'idea'])
        for n, t in enumerate(rows, 1):
            w.writerow([f'A{n:02d}', t[2], t[0]])
    with open(OUT + 'claude.csv', 'w', newline='') as f:
        w = csv.writer(f, lineterminator='\n')
        w.writerow(['id', 'class', 'idea_h', 'idea_c', 'work_h', 'work_c',
                    'analysis', 'drafting', 'revision', 'prompts', 'evidence'])
        for n, t in enumerate(rows, 1):
            ih, ic = t[3].split('/')
            wh, wc = t[4].split('/')
            a, d, rv = t[5].replace('–', '-').split()
            w.writerow([f'A{n:02d}', t[2][0], ih, ic, wh, wc, a, d, rv,
                        prompt_tokens(t[6]), t[7]])


def write_baseline():
    main = subprocess.run(['git', 'show', f'{BASELINE}:main.tex'],
                          capture_output=True, text=True, check=True).stdout
    with open(OUT + 'manuscript_2026-07-20.tex', 'w') as f:
        f.write(f'% Manuscript source at commit {BASELINE} (2026-07-20), the day before the '
                'session logs begin.\n% Sections concatenated in \\input order.\n')
        for sec in re.findall(r'^\\input\{(sections/[^}]+)\}', main, re.M):
            body = subprocess.run(['git', 'show', f'{BASELINE}:{sec}.tex'],
                                  capture_output=True, text=True, check=True).stdout
            f.write(f'\n% ===== {sec}.tex =====\n{body}')


def redacted_log():
    """LOG.md without the list items (and their continuation lines) that record the attribution."""
    out, item = [], []

    def flush():
        if item and not LEAKY_TEXT.search(''.join(item)):
            out.extend(item)
        item.clear()
    for line in open('LOG.md'):
        if line.startswith('- '):
            flush()
            item.append(line)
        elif item and line.startswith('  '):
            item.append(line)
        else:
            flush()
            out.append(line)
    flush()
    return ''.join(out)


def redacted_decisions():
    parts = re.split(r'(?m)^(?=### D\d+\.)', open('DECISIONS.md').read())
    return ''.join(p for p in parts if not re.match(r'### D(71|73)\.', p))


def session_parts():
    """Yield (file name, text) for every uploaded session-log file, split at '## ' entries."""
    for f in sorted(glob.glob('SESSIONS/*.md')):
        name = os.path.basename(f)
        if name == ATTRIB_SESSION:
            continue
        entries = re.split(r'(?m)^(?=## )', open(f).read())
        if name.startswith('2026-10-12') and '_1518_' in name:
            entries = [e for e in entries if not LEAKY_1518.match(e)]
        chunks, cur = [], []
        for e in entries:
            if cur and len(''.join(cur + [e]).split()) > MAX_WORDS:
                chunks.append(cur)
                cur = []
            cur.append(e)
        chunks.append(cur)
        stem = name[:-3]
        for k, c in enumerate(chunks, 1):
            if len(chunks) == 1:
                yield name, ''.join(c)
            else:
                yield (f'{stem}_part{k}of{len(chunks)}.md',
                       f'(Part {k} of {len(chunks)} of session log {name}.)\n\n' + ''.join(c))


def headings(text):
    h = re.findall(r'(?m)^## (.*)$', text)
    return (h[0], h[-1]) if h else ('(none)', '(none)')


def main():
    # The frozen main.pdf must predate the AI-contribution markers (D73), or the other model
    # reads Claude's classes straight off the page.
    tex = ''.join(open(f).read() for f in ['LATEX/main.tex'] + glob.glob('LATEX/sections/*.tex'))
    if re.search(r'\\aic\b|sec:app_ai', tex) and '--force' not in sys.argv:
        sys.exit('LATEX/ already contains AI-contribution markers; the existing upload/ is the '
                 'frozen set. Rebuild only with --force, from a PDF built without them.')
    if os.path.isdir(UP):
        shutil.rmtree(UP)
    for d in ('1_manuscript', '2_records', '3_idea_list'):
        os.makedirs(UP + d)
    write_ideas(table_rows())
    write_baseline()
    shutil.copy('LATEX/main.pdf', UP + '1_manuscript/main.pdf')
    shutil.copy(OUT + 'manuscript_2026-07-20.tex', UP + '1_manuscript/')
    open(UP + '2_records/LOG.md', 'w').write(redacted_log())
    open(UP + '2_records/DECISIONS.md', 'w').write(redacted_decisions())
    shutil.copy(OUT + 'idea_list.md', UP + '3_idea_list/')

    batches, cur, cur_words = [], [], 0
    for name, text in session_parts():
        n = len(text.split())
        if cur and (cur_words + n > BATCH_WORDS or len(cur) == BATCH_FILES):
            batches.append(cur)
            cur, cur_words = [], 0
        cur.append((name, text, n))
        cur_words += n
    batches.append(cur)

    commit = subprocess.run(['git', 'rev-parse', '--short', 'HEAD'],
                            capture_output=True, text=True).stdout.strip()
    m = [f'# Upload manifest — attribution comparison\n',
         f'Built from commit `{commit}`; `main.pdf` copied from `LATEX/main.pdf` at that moment. '
         f'{len(batches)} batches. **Not for upload.** The last two columns are what the model '
         'should report as the first and last entry heading of each file.\n']
    for b, files in enumerate(batches, 1):
        d = f'batch_{b:02d}'
        os.makedirs(UP + d)
        m.append(f'\n## {d} — {sum(f[2] for f in files):,} words\n\n'
                 '| File | Words | First heading | Last heading |\n|---|---:|---|---|')
        for name, text, n in files:
            open(f'{UP}{d}/{name}', 'w').write(text)
            first, last = headings(text)
            m.append(f'| `{name}` | {n:,} | {first[:60]} | {last[:60]} |')
    open(UP + 'MANIFEST.md', 'w').write('\n'.join(m) + '\n')
    print(f'wrote {UP}: {len(batches)} batches, '
          f'{sum(len(b) for b in batches)} session files, commit {commit}')


if __name__ == '__main__':
    main()
