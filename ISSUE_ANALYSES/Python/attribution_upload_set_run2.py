"""Build the upload set for the second (from-scratch) attribution run, Task #47 (LOG P934-P935).

The first run's builder, attribution_upload_set.py, froze its set at cd027d5, before the
AI-contribution markers entered LATEX/. This one builds from the current tree and strips
every trace of the attribution itself, so that neither model sees an earlier answer:

  1_manuscript/main.pdf        the current manuscript, rebuilt in a scratch copy of LATEX/ with
                               \\aic and \\aicentry defined empty and Appendix 14_appendix_ai
                               left out
  1_manuscript/manuscript_2026-07-20.txt   the pre-log baseline (commit 4cffce9) as LaTeX source, renamed .txt
  2_records/DECISIONS.md       without D71, D73 and D94, and with leaking lines redacted
  2_records/LOG.md             without the rows that record the attribution
  batch_NN/                    the session logs: attribution-only sessions and entries dropped,
                               leaking lines in mixed entries replaced by a visible note
  MANIFEST.md                  NOT uploaded: commit, batches, first and last heading per file
  REDACTIONS.md                NOT uploaded: every entry dropped and every line redacted

Writes DOCS/attribution_comparison/run2/ (upload/ is git-ignored).
Run from the repo root:  python3 ISSUE_ANALYSES/Python/attribution_upload_set_run2.py
"""
import glob
import os
import re
import shutil
import subprocess
import sys
import tempfile

OUT = 'DOCS/attribution_comparison/run2/'
UP = OUT + 'upload/'
BASELINE_TEX = 'DOCS/attribution_comparison/manuscript_2026-07-20.tex'
MAX_WORDS = 20000      # per uploaded file
BATCH_WORDS = 22000    # per batch
BATCH_FILES = 10       # ChatGPT accepts about 10 files per message
NOTE = '[Line removed from this copy: it concerned the AI-contribution disclosure.]'
SNOTE = '[Sentence removed: AI-contribution disclosure.]'

# Sessions that were about the attribution and nothing else.
DROP_SESSIONS = {
    '2026-10-12_1642_EDT_cornillon-laptop.md',   # the attribution lane
    '2026-10-14_2305_EDT_cornillon-laptop.md',   # the first ChatGPT run
    '2026-11-12_2308_EST_cornillon-laptop.md',   # this run
}
# Entries, in otherwise scientific sessions, that were about the attribution and nothing else.
DROP_ENTRIES = {
    '2026-10-12_1518_EDT_cornillon-laptop.md':
        re.compile(r'^## (P9|P10|P12|P28|P40|P41|P42) ·|^## ⚙ Background event · .*[Aa]ttribution'),
    '2026-10-21_1556_EDT_cornillon-laptop.md': re.compile(r'^## P120 ·'),
}
# A line that names the attribution, its markers, its appendix or its files.
_MARK = r'[ip]\d{1,2}'
LEAK = re.compile(
    r'\\aic\b|\\aicentry|aic\{|14_appendix_ai|sec:app_ai|ai_appendix|attribution_comparison|'
    r'attribution_upload|compare_attribution|genai|GenAI|Task #47|\bD7[13]\b|'
    r'AI[- ](contribution|use|entry|entries|appendix|marker)|AI contributions?|'
    r'[Aa]ttribution (entr|marker|table|session|files?|lane|agent|exercise|comparison|prompt|work)|'
    r'\b[Aa]ttribuions?\b|renumber the attribution|'
    r'i-markers?|i-entries|\bh-c\b|idea split|work split|'
    r'\b(entry|entries|marker|markers)\s+' + _MARK + r'\b|'
    r'\b' + _MARK + r'\b(?=,? (and|still|sits|credits|lost|has|now|described|moved|became|'
    r'commented|reworded|entry|marker|to|in the)\b)|'
    r'\^\{' + _MARK + r'\}|[.)]' + _MARK + r'\b|\*\*' + _MARK + r'\*\*|'
    r'old ' + _MARK + r'\b|\b' + _MARK + r'[–-]' + _MARK + r'\b')
# A heading phrase that names the attribution; replaced, not dropped, so the heading survives.
HEAD_LEAK = re.compile(r';?\s*(first AI marker reads "i11"|[Aa]ttribution i10 reworded|i12(?=,))')


def redact_lines(text, where, log):
    out = []
    for n, line in enumerate(text.split('\n')):
        if line.startswith('## '):
            new = HEAD_LEAK.sub('', line)
            if new != line:
                log.append(f'| `{where}` | heading | {line[3:90]} |')
            out.append(new)
        elif LEAK.search(line) and len(line.split()) > 40:
            # A long paragraph-line: remove only the sentences that leak.
            sents = re.split(r'(?<=[.!?;])\s+', line)
            bad = [s for s in sents if LEAK.search(s)]
            kept = [s if not LEAK.search(s) else SNOTE for s in sents]
            for s in bad:
                log.append(f'| `{where}` | sentence | {s.strip()[:110].replace("|", "/")} |')
            out.append(' '.join(kept))
        elif LEAK.search(line):
            log.append(f'| `{where}` | line | {line.strip()[:110].replace("|", "/")} |')
            out.append(NOTE)
        else:
            out.append(line)
    return '\n'.join(out)


def build_pdf(dest):
    tmp = tempfile.mkdtemp(prefix='attrib_pdf_')
    shutil.copytree('LATEX', tmp + '/LATEX',
                    ignore=shutil.ignore_patterns('*.aux', '*.log', '*.out', 'main.pdf'))
    d = tmp + '/LATEX/'
    s = open(d + 'main.tex').read()
    a = s.index('% AI-contribution markers (Task #47')
    b = s.index('\\newcommand{\\aicentry}')
    b = s.index('\n', b) + 1
    s = s[:a] + '\\newcommand{\\aic}[1]{}\n\\newcommand{\\aicentry}[1]{}\n' + s[b:]
    if '\\input{sections/14_appendix_ai}' not in s:
        sys.exit('main.tex no longer inputs 14_appendix_ai; check how the AI appendix enters the build')
    s = s.replace('\\input{sections/14_appendix_ai}', '% AI appendix removed for the upload set')
    open(d + 'main.tex', 'w').write(s)
    for cmd in (['pdflatex', '-interaction=nonstopmode', 'main'], ['bibtex', 'main'],
                ['pdflatex', '-interaction=nonstopmode', 'main'],
                ['pdflatex', '-interaction=nonstopmode', 'main']):
        subprocess.run(cmd, cwd=d, capture_output=True)
    logtxt = open(d + 'main.log', errors='replace').read()
    if re.search(r'(?m)^!', logtxt) or 'aic:' in open(d + 'main.out', errors='replace').read():
        sys.exit(f'stripped build failed or still links markers; see {d}main.log')
    shutil.copy(d + 'main.pdf', dest)


def redacted_log(log):
    out, item = [], []

    def flush():
        if item:
            t = ''.join(item)
            link = re.search(r'\(SESSIONS/([^)]+)\)', t)
            sess = re.search(r'\*\*P[\d–-]+ \((P\d+)', t)
            dropped = link and (link.group(1) in DROP_SESSIONS or (
                link.group(1) in DROP_ENTRIES and sess and
                DROP_ENTRIES[link.group(1)].match(f'## {sess.group(1)} ·')))
            if dropped or LEAK.search(t) or re.search(r'[Aa]ttribution', t) and re.search(
                    r'ChatGPT|ledger|batch|marker|idea|i\d|p\d', t):
                log.append(f'| `LOG.md` | row | {item[0].strip()[:110].replace("|", "/")} |')
            else:
                out.extend(item)
        item.clear()
    skip = False
    for line in open('LOG.md'):
        if line.startswith('## '):
            flush()
            skip = bool(re.search(r'[Aa]ttribution (run|comparison)|GenAI attribution|AI-contribution', line))
            if skip:
                log.append(f'| `LOG.md` | section | {line.strip()} |')
                continue
        if skip:
            continue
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


def redacted_decisions(log):
    parts = re.split(r'(?m)^(?=### D\d+\.)', open('DECISIONS.md').read())
    keep = []
    for p in parts:
        if re.match(r'### D(71|73|94)\.', p):
            log.append(f'| `DECISIONS.md` | entry | {p.splitlines()[0]} |')
            continue
        keep.append(redact_lines(p, 'DECISIONS.md', log))
    return ''.join(keep)


def session_parts(log):
    for f in sorted(glob.glob('SESSIONS/*.md')):
        name = os.path.basename(f)
        if name in DROP_SESSIONS:
            log.append(f'| `{name}` | whole session | |')
            continue
        entries = re.split(r'(?m)^(?=## )', open(f).read())
        if name in DROP_ENTRIES:
            kept = []
            for e in entries:
                if DROP_ENTRIES[name].match(e):
                    log.append(f'| `{name}` | entry | {e.splitlines()[0][3:90]} |')
                else:
                    kept.append(e)
            entries = kept
        entries = [redact_lines(e, name, log) for e in entries]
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
    if os.path.isdir(UP):
        shutil.rmtree(UP)
    for d in ('1_manuscript', '2_records'):
        os.makedirs(UP + d)
    log = []
    build_pdf(UP + '1_manuscript/main.pdf')
    # .txt, not .tex: ChatGPT refuses a .tex upload (Peter, 2026-11-13, LOG P941).
    shutil.copy(BASELINE_TEX, UP + '1_manuscript/manuscript_2026-07-20.txt')
    open(UP + '2_records/DECISIONS.md', 'w').write(redacted_decisions(log))
    open(UP + '2_records/LOG.md', 'w').write(redacted_log(log))

    batches, cur, cur_words = [], [], 0
    for name, text in session_parts(log):
        n = len(text.split())
        if cur and (cur_words + n > BATCH_WORDS or len(cur) == BATCH_FILES):
            batches.append(cur)
            cur, cur_words = [], 0
        cur.append((name, text, n))
        cur_words += n
    batches.append(cur)

    commit = subprocess.run(['git', 'rev-parse', '--short', 'HEAD'],
                            capture_output=True, text=True).stdout.strip()
    m = ['# Upload manifest — attribution run 2\n',
         f'Built from commit `{commit}`; `main.pdf` rebuilt from `LATEX/` with the markers and the AI '
         f'appendix removed. {len(batches)} batches. **Not for upload.** The last two columns are what '
         'the model should report as the first and last entry heading of each file.\n']
    for b, files in enumerate(batches, 1):
        d = f'batch_{b:02d}'
        os.makedirs(UP + d)
        m.append(f'\n## {d} — {sum(f[2] for f in files):,} words\n\n'
                 '| File | Words | First heading | Last heading |\n|---|---:|---|---|')
        for name, text, n in files:
            open(f'{UP}{d}/{name}', 'w').write(text)
            first, last = headings(text)
            m.append(f'| `{name}` | {n:,} | {first[:60]} | {last[:60]} |')
    open(OUT + 'MANIFEST.md', 'w').write('\n'.join(m) + '\n')
    open(OUT + 'REDACTIONS.md', 'w').write(
        '# Redactions — attribution run 2\n\nWhat `attribution_upload_set_run2.py` removed from the '
        f'upload set at commit `{commit}`. **Not for upload.** {len(log)} items.\n\n'
        '| File | What | Text |\n|---|---|---|\n' + '\n'.join(log) + '\n')
    print(f'wrote {UP}: {len(batches)} batches, {sum(len(b) for b in batches)} session files, '
          f'{len(log)} redactions, commit {commit}')


if __name__ == '__main__':
    main()
