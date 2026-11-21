"""Apply tagged manuscript edits: python3 tex_tagged_edit.py FILE EDITS.json TAG
EDITS: list of [old, new]. Each old must occur exactly once in the live part of exactly one line
(not in a % comment, not inside \\iffalse ... \\fi). The line gets ' %TAG, was: old1 | old2'
appended, so the old wording is kept beside the new. TAG is e.g. 'P716 (D85, one matchup per
satellite cell)'. Written for Task #64 (P716), generalised for Task #65."""
import json, re, sys
f, ej, tag = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(f).read().split('\n')
edits = json.load(open(ej))
def split(l):
    m = re.search(r'(?<!\\)%', l)
    return (l, '') if not m else (l[:m.start()], l[m.start():])
was = {}
dead = set(); depth = 0
for i, l in enumerate(lines):
    c = split(l)[0]
    if '\\iffalse' in c: depth += 1
    if depth: dead.add(i)
    if '\\fi' in c and depth and not '\\iffalse' in c: depth -= 1
for old, new in edits:
    hits = [i for i, l in enumerate(lines) if i not in dead and split(l)[0].count(old)]
    if len(hits) != 1 or split(lines[hits[0]])[0].count(old) != 1:
        sys.exit(f'FAIL ({len(hits)} lines): {old[:80]}')
    i = hits[0]; code, com = split(lines[i])
    lines[i] = code.replace(old, new) + com
    was.setdefault(i, []).append(old)
for i, olds in was.items():
    lines[i] = lines[i].rstrip() + ' %' + tag + ', was: ' + ' | '.join(o.replace('\n', ' ') for o in olds)
open(f, 'w').write('\n'.join(lines))
print(f'{f}: {len(edits)} edits on {len(was)} lines')
