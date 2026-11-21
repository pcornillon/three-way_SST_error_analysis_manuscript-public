"""Map session-form prompt citations ('1012_1518-P29') to LOG.md running numbers ('P523').

Task #47 run 2: the stage-2 CSVs cite prompts by session (MMDD_HHMM of the session log's start)
and session prompt; the AI-contribution appendix cites LOG.md running numbers. Read from the
LOG.md rows themselves, which carry both numbers and a link to the session log.

    python3 ISSUE_ANALYSES/Python/attribution_log_numbers.py 1012_1518-P29 1019_1357-P1-P3
"""
import re
import sys

ROW = re.compile(r'\*\*P(\d+)(?:–P(\d+))? \(P(\d+)(?:–P(\d+))?\)\*\* \[`[^`]*`\]\(SESSIONS/\d{4}-(\d\d)-(\d\d)_(\d{4})_')


def table(log='LOG.md'):
    out = {}
    for line in open(log):
        m = ROW.search(line)
        if not m:
            continue
        g0, g1, s0, s1 = int(m[1]), int(m[2] or m[1]), int(m[3]), int(m[4] or m[3])
        key = f'{m[5]}{m[6]}_{m[7]}'
        for k in range(s1 - s0 + 1):
            out[f'{key}-P{s0 + k}'] = g0 + k
    return out


def running(cites, log='LOG.md'):
    sys.path.insert(0, 'ISSUE_ANALYSES/Python')
    from compare_attribution import prompts
    T = table(log)
    keys = set().union(*(prompts(c) for c in cites))
    found = sorted(T[k] for k in keys if k in T)
    return found, sorted(k for k in keys if k not in T)


def compress(ns):
    out, i = [], 0
    while i < len(ns):
        j = i
        while j + 1 < len(ns) and ns[j + 1] == ns[j] + 1:
            j += 1
        out.append(f'P{ns[i]}' if i == j else f'P{ns[i]}--P{ns[j]}')
        i = j + 1
    return ', '.join(out)


if __name__ == '__main__':
    found, missing = running(sys.argv[1:])
    print(compress(found))
    if missing:
        print('not in LOG.md:', ' '.join(missing))
