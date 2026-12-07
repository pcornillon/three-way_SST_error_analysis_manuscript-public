"""Build the redacted public snapshot of this repo in a given folder (D97, LOG P1104).

  python3 ISSUE_ANALYSES/Python/public_snapshot.py <out_dir>

Run from the repo root; publish.sh calls it. Steps, in order:
  1. export the committed tree (HEAD) with `git archive`, leaving out EXCLUDE;
  2. cut whole ranges of session-log entries listed in DOCS/public_release/sections.csv
     (from the heading line that starts with `start` up to, not including, the one that
     starts with `end`, or to the end of the file);
  3. apply every row of DOCS/public_release/redactions.csv with decision = redact: in its own
     file always, and in every other text file too when the quote is at least MIN_GLOBAL
     characters (session logs are copied verbatim into DOCS/ and elsewhere);
  4. apply GLOBAL (from DOCS/public_release/patterns.json), the regex replacements of internal addresses, share paths, Overleaf
     project ids and Dropbox share links;
  5. put the public-copy note at the top of README.md;
  6. check: no redacted quote and no FORBIDDEN pattern is left anywhere. Exits 1 if one is.
The private repo is never modified.
"""
import csv
import io
import json
import os
import re
import subprocess
import sys
import tarfile

EXCLUDE = ('LATEX/', 'DOCS/journal_requirements/', 'DOCS/public_release/',
           # Arup's notebooks as he sent them (ISSUE_ANALYSES/Figure_8/README.md): his code, not ours
           'ISSUE_ANALYSES/Figure_8/3wayAnalysis_clean.ipynb',
           'ISSUE_ANALYSES/Figure_8/fig05_cloud_proximity.ipynb',
           # publisher's PDF of Gentemann et al. (2014), Wiley's copyright: not ours to redistribute
           'DOCS/JGR Oceans - 2014 - Gentemann',
           # Peter's own attribution notes (LOG P1156): kept private at his request
           'DOCS/attribution_comparison/run2/peters-attribution.rtf')
MIN_GLOBAL = 20
# regex replacements and must-not-remain patterns; kept in DOCS/public_release/, which is not published
PATTERNS = json.load(open('DOCS/public_release/patterns.json', encoding='utf-8'))
GLOBAL, FORBIDDEN = PATTERNS['global'], PATTERNS['forbidden']
NOTE = """**This is the public copy of a private working repository.** It holds everything in that
repository except the `LATEX/` folder, which contains the manuscript's sources and its
build, and `DOCS/journal_requirements/`, which holds a copy of the journal's template: MDPI's
terms for its LaTeX template do not allow it to be redistributed. The manuscript itself will
be available from the journal once published. Also left out are the lists of what was
redacted (`DOCS/public_release/`), since they quote it, the publisher's PDF of a cited paper, and one file of personal notes on the attribution. Everything else (the spine files,
`SESSIONS/`, `ISSUE_ANALYSES/` and the rest of `DOCS/`) is here, with some
personal remarks, internal network addresses and private links replaced by bracketed
placeholders such as `[redacted: personal]`. Nothing about the paper's ideas, processing or
writing has been removed.

The contents of this public copy are licensed under CC BY 4.0 (`LICENSE`).
"""


def export(out):
    tar = subprocess.run(['git', 'archive', '--format=tar', 'HEAD'], capture_output=True, check=True).stdout
    with tarfile.open(fileobj=io.BytesIO(tar)) as t:
        members = [m for m in t.getmembers() if not m.name.startswith(EXCLUDE)]
        t.extractall(out, members=members)
    return sorted(m.name for m in members if m.isfile())


def text_files(out, names):
    for n in names:
        p = os.path.join(out, n)
        try:
            yield n, p, open(p, encoding='utf-8').read()
        except (UnicodeDecodeError, IsADirectoryError):
            continue


def main(out):
    names = export(out)
    for s in csv.DictReader(open('DOCS/public_release/sections.csv', encoding='utf-8')):
        p = os.path.join(out, s['file'])
        lines = open(p, encoding='utf-8').read().split('\n')
        i = next(k for k, l in enumerate(lines) if l.startswith(s['start']))
        j = next((k for k, l in enumerate(lines[i + 1:], i + 1) if l.startswith(s['end'])), len(lines))
        lines[i:j] = s['replacement'].rstrip('\n').split('\n') + ['']
        open(p, 'w', encoding='utf-8').write('\n'.join(lines))
        print(f"cut {s['file']} lines {i + 1}-{j}")
    red = [r for r in csv.DictReader(open('DOCS/public_release/redactions.csv', encoding='utf-8'))
           if r['decision'] == 'redact']
    hits = 0
    for n, p, txt in text_files(out, names):
        new = txt
        for r in red:
            if r['file'] == n or len(r['quote']) >= MIN_GLOBAL:
                new = new.replace(r['quote'], r['replacement'])
            if len(r['quote']) >= 30:   # the same words re-wrapped or re-quoted with '>'
                words = re.split(r'[\s>]+', r['quote'].strip(' >'))
                rep = r['replacement'].lstrip('> ') if r['quote'].startswith('>') else r['replacement']
                new = re.sub(r'[\s>]+'.join(map(re.escape, words)), lambda m: rep, new)
        for pat, rep in GLOBAL:
            new = re.sub(pat, rep, new)
        if new != txt:
            hits += 1
            open(p, 'w', encoding='utf-8').write(new)
    # licence and Zenodo metadata of the public copy only (Task #84, LOG P1215): the private repo holds MDPI files
    import shutil
    shutil.copy('DOCS/public_release/LICENSE', os.path.join(out, 'LICENSE'))
    shutil.copy('DOCS/public_release/zenodo.json', os.path.join(out, '.zenodo.json'))
    readme = os.path.join(out, 'README.md')
    lines = open(readme, encoding='utf-8').read().split('\n')
    lines[1:1] = [''] + NOTE.rstrip('\n').split('\n')
    open(readme, 'w', encoding='utf-8').write('\n'.join(lines))
    bad = []
    for n, p, txt in text_files(out, names):
        bad += [f'{n}: quote {r["id"]}' for r in red if r['file'] == n and r['quote'] in txt]
        bad += [f'{n}: pattern {pat}' for pat in FORBIDDEN if re.search(pat, txt)]
    # copies of a quote re-wrapped or re-quoted elsewhere (ledgers, briefs): whitespace and '>' ignored
    norm = lambda x: re.sub(r'[\s>]+', ' ', x)
    texts = {n: norm(t) for n, p, t in text_files(out, names)}
    for r in red:
        q = norm(r['quote']).strip()
        if len(q) >= 30:
            bad += [f'{n}: re-wrapped quote {r["id"]}' for n, t in texts.items() if q in t]
    print(f'{len(names)} files, {hits} changed by redaction; {len(red)} redaction rows')
    if bad:
        print('LEFT IN THE SNAPSHOT:\n  ' + '\n  '.join(bad))
        sys.exit(1)
    print('check passed: no redacted quote or forbidden pattern left')


if __name__ == '__main__':
    main(sys.argv[1])
