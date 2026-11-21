"""Task #48: difference tables (a) nearest v2 / (b) natural lonfix / (c) proximity-masked.

Reads, from ISSUE_ANALYSES/proximity_mask_rerun/:
  inventory.csv                      every number in the built manuscript (id, where, printed b, printed a)
  run_2026-10-19_<gen>.txt           RUN_PCMASK_ALL logs for v2rerun, lonfixrerun, pcmask
  run_2026-10-19_extra.txt           MASK_EXTRA_NUMBERS output
and the region x season CSV of each generation from the Dropbox three-way-analysis folder.
Writes difference_tables.md there.

Column (a) is the value printed before Task #38 where the change list gives one, else the
v2 rerun (marked with a dagger). Column (b) is the lonfix rerun -- the same code as (c) --
and a double dagger marks a row whose rerun differs from the printed value at the printed
precision. c - b uses the reruns at full precision; c - a uses (a) as shown.
"""
import csv
import math
import re
import statistics as st
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ISSUE = ROOT / 'ISSUE_ANALYSES' / 'proximity_mask_rerun'
MAT = Path.home() / 'Dropbox' / 'Data' / 'MODIS_L2' / 'three-way-analysis'
GENS = ('v2rerun', 'lonfixrerun', 'pcmask')
NUM = r'[-+]?\d+(?:\.\d+)?(?:e[-+]?\d+)?'


# ------------------------------------------------------------------ parsing one log
def section(text, title):
    """Text of the driver step whose banner contains TITLE, up to the next banner."""
    m = re.search(r'################ \d+\. ' + re.escape(title) + r'.*?\n(.*?)(?=\n################ \d+\. |\Z)',
                  text, re.S)
    return m.group(1) if m else ''


def nums(s):
    return [float(x) for x in re.findall(NUM, s)]


def parse_log(gen):
    t = (ISSUE / f'run_2026-10-19_{gen}.txt').read_text()
    v = {}
    # Table 1 cascade
    for k in ('raw', 'platform', '3x3valid', 'missing', 'diurnal', 'iter3sig'):
        m = re.search(rf'^{k}\s+(\d+)', t, re.M)
        if m:
            v[f'casc.{k}'] = int(m.group(1))
    m = re.search(r'iter3sig\s+\d+\s+\d+\s+\((\d+) iterations\)', t)
    if m:
        v['casc.iter'] = int(m.group(1))
    # Table 3
    for lab, key in (('Iter3s-All', 'all'), ('Iter3s-Day', 'day'), ('Iter3s-Ngt', 'night'),
                     ('Unclipped', 'unc'), ('MAD-based', 'mad')):
        m = re.search(rf'^{lab}\s*\|(.*)$', t, re.M)
        if m:
            cells = m.group(1).split('|')
            for j, s in enumerate(('A', 'M', 'B')):
                v[f't3.{key}.{s}'] = nums(cells[j])[0]
            v[f't3.{key}.N'] = int(nums(cells[3])[0])
    # 4-dp headline and pairwise sd (bounds part)
    m = re.search(r'recovered sigma A (\S+)\s+M (\S+)\s+B (\S+);\s+sd\(A-B\) (\S+)\s+sd\(M-B\) (\S+)', t)
    if m:
        v['hl.A'], v['hl.M'], v['hl.B'], v['sdAB'], v['sdMB'] = map(float, m.groups())
    m = re.search(r'c <= (\S+) degC\^2: sigma_A <= (\S+)\s+sigma_M <= (\S+)\s+r_AM <= (\S+)', t)
    if m:
        v['bnd.c'], v['bnd.A'], v['bnd.M'], v['bnd.r'] = map(float, m.groups())
    m = re.search(r'buoy 0.15 degC: c <= (\S+): sigma_A <= (\S+)\s+sigma_M <= (\S+)\s+r_AM <= (\S+)', t)
    if m:
        v['bnd15.c'], v['bnd15.A'], v['bnd15.M'], v['bnd15.r'] = map(float, m.groups())
    # Table 2
    m = re.search(r'R\s+N\s+sd\(A-B\)\s+lat range\n((?:R\d.*\n){6})', t)
    if m:
        for line in m.group(1).splitlines():
            p = line.split()
            r = p[0]
            v[f't2.{r}.N'] = int(p[1]); v[f't2.{r}.sdAB'] = float(p[2])
            v[f't2.{r}.lat'] = (float(p[3]), float(p[4]))
    # Delta T_3x3
    s = section(t, 'Tables 2, 3, 4')
    m = re.search(r'mean (\S+)\s+median (\S+)\s+sd (\S+)\s+min (\S+)\s+max (\S+)', s)
    if m:
        v['dT.mean'], v['dT.median'], _, v['dT.min'], v['dT.max'] = map(float, m.groups())
    m = re.search(r'1\s+5\s+10\s+25\s+50\s+75\s+90\s+95\s+99\s+99\.9\n\s*(.*)', s)
    if m:
        p = nums(m.group(1))
        v['dT.q25'], v['dT.q75'], v['dT.p99'] = p[3], p[5], p[8]
    m = re.search(r'decile edges for the binned three-way analysis:\n\s*(.*)', s)
    if m:
        p = nums(m.group(1).replace('Inf', ''))
        for i in range(1, 10):
            v[f'dT.dec{i}'] = p[i]
    # wind-matched, both branches >= 6 m/s
    s = section(t, 'wind_matched numbers')
    for line in s.splitlines():
        m = re.match(r'\s*(\d+)-(\d+)\s+m/s\s+(\d+)\s+(\d+)\s+(\S+)\s+(\S+)\s+(\S+)\s+\| dayNoR6 (\S+) \(n=(\d+)\)\s+gap (\S+)\s+R6 share (\S+)%', line)
        if m:
            b = f'{m.group(1)}-{m.group(2)}'
            v[f'wm.{b}.Nd'], v[f'wm.{b}.Nn'] = int(m.group(3)), int(m.group(4))
            v[f'wm.{b}.day'], v[f'wm.{b}.night'], v[f'wm.{b}.gap'] = map(float, m.group(5, 6, 7))
            v[f'wm.{b}.NnoR6'] = int(m.group(9)); v[f'wm.{b}.gapNoR6'] = float(m.group(10))
            v[f'wm.{b}.R6share'] = float(m.group(11))
    # cloud proximity, within-bin clip
    s = section(t, 'six formerly unscripted figures')
    for line in s.splitlines():
        m = re.match(r'\s+(\d)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)\s+\S+\s+\S+\s+\S+\s+\S+\s*$', line)
        if m and 'cloud' not in line:
            k = int(m.group(1))
            v[f'cp.{k}.N'] = float(m.group(3))
            v[f'cp.{k}.A'], v[f'cp.{k}.M'], v[f'cp.{k}.B'] = map(float, m.group(4, 5, 6))
    m = re.search(r'residual A-M \(\S+\): N (\d+)\s+mean (\S+)\s+sd (\S+)\s+skew (\S+)\s+excess kurtosis (\S+)\n\s+beyond 3 sd: \d+ vs Gaussian \d+ \(x(\S+)\)', t)
    if m:
        v['res.N'] = int(m.group(1)); v['res.skew'] = float(m.group(4))
        v['res.exk'] = float(m.group(5)); v['res.tail'] = float(m.group(6))
    m = re.search(r'cells with N >= 100: (\d+) .*?matchups in them (\d+) of (\d+)', t)
    if m:
        v['sp.cells'] = int(m.group(1))
    m = re.search(r'median cell sigma: A (\S+)\s+M (\S+)\s+B (\S+)', t)
    if m:
        v['sp.medA'], v['sp.medM'], v['sp.medB'] = map(float, m.groups())
    # unscripted
    s = section(t, 'unscripted text numbers')
    for line in s.splitlines():
        m = re.match(r'\s+([1-7])\s+(\d+)\s+(\S+)\s+(\S+)\s+\|', line)
        if m:
            v[f'pl.{m.group(1)}.AB'], v[f'pl.{m.group(1)}.MB'] = float(m.group(3)), float(m.group(4))
    m = re.search(r'filtered:\s+\d+ rows, \d+ buoy observations, (\S+) per observation, (\S+) % on >1 orbit', s)
    if m:
        v['uq.per'], v['uq.multi'] = map(float, m.groups())
    m = re.search(r'95% CI width: A (\S+)\s+M (\S+)\s+B (\S+)', s)
    if m:
        v['bs.wA'], v['bs.wM'], v['bs.wB'] = map(float, m.groups())
    m = re.search(r'NaN <= 4: pre-clip \d+, post-clip (\d+) \(\d+ iterations\); sigma (\S+)\s+(\S+)\s+(\S+)', s)
    if m:
        v['len.N'] = int(m.group(1)); v['len.A'], v['len.M'], v['len.B'] = map(float, m.group(2, 3, 4))
    m = re.search(r'R6 holds (\S+) % of them', s)
    if m:
        v['wmx.R6share'] = float(m.group(1))
    m = re.search(r'mean wind day - night: (\S+) m/s overall', s)
    if m:
        v['wmx.dW'] = float(m.group(1))
    # outlier attribution
    s = section(t, 'outlier attribution')
    for lab, key in (('A odd', 'A'), ('M odd', 'M'), ('B odd', 'B')):
        m = re.search(rf'^\s+{lab}\s+\d+\s+\S+\s+(\S+)', s, re.M)
        if m:
            v[f'oa.clip{key}'] = float(m.group(1))
    m = re.search(r'^\s+1\s+\S+ - \S+\s+\d+\s+\S+%\s+\S+%\s+(\S+)%', s, re.M)
    if m:
        v['oa.Bodd.d1'] = float(m.group(1))
    m = re.search(r'^\s+10\s+\S+ -\s+Inf\s+\d+\s+\S+%\s+\S+%\s+(\S+)%', s, re.M)
    if m:
        v['oa.Bodd.d10'] = float(m.group(1))
    # buoy clip gaussianity
    s = section(t, 'buoy clip gaussianity')
    for lab, key in (('M-B', 'MB'), ('A-B', 'AB'), ('all', 'all'), ('A-M', 'AM')):
        m = re.search(rf'clip on {re.escape(lab)}\s+N = (\d+).*?\n(.*?)\n  sigma  SD  (\S+) (\S+) (\S+)', s, re.S)
        if m:
            v[f'bc.{key}.B'] = float(m.group(5))
            sd = {}
            for line in m.group(2).splitlines():
                p = line.split()
                if p and p[0] in ('AM', 'AB', 'MB'):
                    sd[p[0]] = float(p[2])
            if key == 'AM' and len(sd) == 3:
                VAM, VAB, VMB = sd['AM'] ** 2, sd['AB'] ** 2, sd['MB'] ** 2
                tot = VAM + VAB + VMB
                v['el.B'] = tot / (VAB + VMB - VAM); v['el.M'] = tot / (VAM + VMB - VAB)
                v['el.A'] = tot / (VAM + VAB - VMB)
    m = re.search(r'^\s+M-B\s+\S+\s+\S+\s+\S+\s+\S+\s+(\S+)\s+(\S+)\s+\S+\s+\S+', s, re.M)
    if m:
        v['bc.core.skew'], v['bc.core.exk'] = map(float, m.groups())
    # sigma ratio bootstrap
    s = section(t, 'sigma ratio bootstrap')
    m = re.search(r'ratio unc/clip\s+A (\S+)\s+M (\S+)\s+B (\S+)', s)
    if m:
        v['sr.A'], v['sr.M'], v['sr.B'] = map(float, m.groups())
    m = re.search(r'Gaussian null\n\s+AMSR-E\s+ratio \S+\s+boot mean (\S+)', s)
    if m:
        v['sr.null'] = float(m.group(1))
    # extra numbers
    s = section(t, 'R3 day share')
    m = re.search(r'R3 N \d+ day share (\S+)', s)
    if m:
        v['x.R3day'] = float(m.group(1))
    m = re.search(r'skew (\S+) exkurt (\S+)', s)
    if m:
        v['x.skew'], v['x.exk'] = map(float, m.groups())
    m = re.search(r'factor (\S+)', s)
    if m:
        v['x.tail'] = float(m.group(1))
    # across-track
    s = section(t, 'across-track')
    for var in ('adj_col', 'adj_col_dn'):
        m = re.search(rf'^{var}\s+\S+\s+\S+\s+\S+\s+(\S+)\s+(\S+)\s+(\S+)', s, re.M)
        if m:
            v[f'at.{var}.dA'], v[f'at.{var}.dM'], v[f'at.{var}.dB'] = map(float, m.groups())
    m = re.search(r'-- all .*?\n\s+AM .*?\n\s+AB .*?odd (\d+)%\n\s+MB .*?odd (\d+)%', s)
    if m:
        v['at.ABodd'] = float(m.group(1)); v['at.MBeven'] = 100 - float(m.group(2))
    m = re.search(r'^day\s+pooled .*\| d (\S+)', s, re.M)
    if m:
        v['at.day.dA'] = float(m.group(1))
    m = re.search(r'^JJA-day\s+\d+ \|.*\|\s+(\S+)\s+\S+\s+\S+\s*$', s, re.M)
    if m:
        v['at.JJAday.dA'] = float(m.group(1))
    m = re.search(r'year-year profile correlation AB: \d+ pairs, min (\S+) median \S+ max (\S+)', s)
    if m:
        v['at.yy'] = (float(m.group(1)), float(m.group(2)))
    # Appendix A
    s = section(t, 'Appendix A')
    m = re.search(r'matchups with all of A, B, Mc, Me finite: (\d+); of those, 1 km M1 not finite: (\d+)', s)
    if m:
        v['ap.N'] = int(m.group(1)) - int(m.group(2)); v['ap.no1km'] = int(m.group(2))
    m = re.search(r'^R2 N .*sigM conv (\S+)-(\S+) L2eqa', s, re.M)
    if m:
        v['ap.R2conv'] = (float(m.group(1)), float(m.group(2)))
    return v


def parse_extra():
    out = {g: {} for g in GENS}
    f = ISSUE / 'run_2026-10-19_extra.txt'
    if not f.exists():
        return out
    for line in f.read_text().splitlines():
        p = line.split()
        if len(p) < 3 or p[0] != 'EXTRA' or p[1] not in out:
            continue
        g, k, x = p[1], p[2], [float(y) for y in p[3:]]
        if k == 'dT_below_0155':
            out[g]['dT.low.N'], out[g]['dT.low.frac'] = int(x[0]), 100 * x[1]
        elif k == 'dT_above_3':
            out[g]['dT.above3'] = 100 * x[0]
        elif k == 'spread200':
            out[g].update({'spr.within': x[0], 'spr.whole': x[1], 'spr.R3': (x[2], x[3]),
                           'spr.nbins': int(x[4]), 'spr.frac': 100 * x[6]})
    return out


def pearson(x, y):
    mx, my = st.mean(x), st.mean(y)
    sxy = sum((a - mx) * (b - my) for a, b in zip(x, y))
    return sxy / math.sqrt(sum((a - mx) ** 2 for a in x) * sum((b - my) ** 2 for b in y))


def region_season(gen):
    rows = list(csv.DictReader(open(MAT / gen / 'region_season_three_way.csv')))
    v = {}
    for r in rows:
        k = f"t4.{r['region']}.{r['season']}"
        v[k + '.N'] = int(float(r['N']))
        for c in ('sdAM', 'sdAB', 'sdMB', 'sigA', 'sigM', 'sigB', 'sigA_sd'):
            v[f'{k}.{c}'] = float(r[c])
        v[k + '.fA'] = float(r['sigA']) ** 2 / float(r['sdAM']) ** 2
    get = lambda c: [float(r[c]) for r in rows]
    fA = [float(r['sigA']) ** 2 / float(r['sdAM']) ** 2 for r in rows]
    v['t4.rng.sigA'] = (min(get('sigA')), max(get('sigA')))
    v['t4.rng.sigM'] = (min(get('sigM')), max(get('sigM')))
    v['t4.rng.sigB'] = (min(get('sigB')), max(get('sigB')))
    v['t4.rng.sdAM'] = (min(get('sdAM')), max(get('sdAM')))
    v['t4.rng.sdAB'] = (min(get('sdAB')), max(get('sdAB')))
    v['t4.rng.sdMB'] = (min(get('sdMB')), max(get('sdMB')))
    v['t4.rng.fA'] = (min(fA), max(fA))
    v['t4.minN'] = min(int(float(r['N'])) for r in rows)
    v['r.sigB.sigA'] = pearson(get('sigB'), get('sigA'))
    v['r.sigB.sigM'] = pearson(get('sigB'), get('sigM'))
    v['r.sdAB.sigA'] = pearson(get('sdAB'), get('sigA'))
    v['r.sdMB.sigM'] = pearson(get('sdMB'), get('sigM'))
    regs = sorted({r['region'] for r in rows})               # five under D76, six otherwise
    for reg in regs:
        sub = [r for r in rows if r['region'] == reg]
        for c in ('sigA', 'sigM'):
            x = [float(r[c]) for r in sub]
            v[f't4.{reg}.rng.{c}'] = (min(x), max(x))
            v[f't4.{reg}.amp.{c}'] = max(x) - min(x)
        v[f't4.{reg}.fAmean'] = st.mean(float(r['sigA']) ** 2 / float(r['sdAM']) ** 2 for r in sub)
    amps = sorted(((v[f't4.{r}.amp.sigA'], r) for r in regs), reverse=True)
    v['t4.amp.second'] = amps[1][0]
    return v


def significance():
    t = (ISSUE / 'run_2026-10-19_pcmask.txt').read_text()
    s = section(t, 'significance of b -> c')
    out = {}
    for line in s.splitlines():
        m = re.match(r'(AMSR-E|MODIS|buoy)\s+(.*)', line)
        if m and '|' in line:
            p = nums(re.sub(r'(\d)-(\d)', r'\1 \2', m.group(2).replace('..', ' ')))
            out[m.group(1)] = p
        m = re.match(r'\(b\) N (\d+), \(c\) N (\d+); \(c\) rows found in \(b\) (\d+), not found (\d+)', line)
        if m:
            out['N'] = tuple(int(x) for x in m.groups())
        m = re.match(r'(day|night)\s+N b (\d+) c (\d+) \| b (\S+) (\S+) (\S+) \| c (\S+) (\S+) (\S+)', line)
        if m:
            out[m.group(1)] = [float(x) for x in m.groups()[1:]]
        m = re.match(r'AMSR-E identical on shared rows: (\d)', line)
        if m:
            out['identical'] = m.group(1) == '1'
    return out


# ------------------------------------------------------------ inventory id -> value key
def key_for(r):
    """Map one inventory row to (key, kind). kind: 'v' value, 'r' (lo, hi) range, 'pct',
    or None when the number is not recomputed (with the reason as key)."""
    q, i = r['quantity'], int(r['id'])
    SEAS = ('DJF', 'MAM', 'JJA', 'SON')
    m = re.match(r'Table 4 (N|sigma\(A-M\)|sigma_AMSR-E|sigma_MODIS|sigma_buoy|s_sigma_AMSR-E).*?, (R\d) (\w{3})', q)
    if m:
        c = {'N': 'N', 'sigma(A-M)': 'sdAM', 'sigma_AMSR-E': 'sigA', 'sigma_MODIS': 'sigM',
             'sigma_buoy': 'sigB', 's_sigma_AMSR-E': 'sigA_sd'}[m.group(1)]
        return f't4.{m.group(2)}.{m.group(3)}.{c}', 'v'
    m = re.match(r'Table 2 (N|sigma\(A-B\)|latitude band).*?(R\d)', q)
    if m:
        c = {'N': 'N', 'sigma(A-B)': 'sdAB', 'latitude band': 'lat'}[m.group(1)]
        return f't2.{m.group(2)}.{c}', ('lat' if c == 'lat' else 'v')
    m = re.match(r'Table 3 (N|sigma_AMSR-E|sigma_MODIS|sigma_buoy), (?:iterative 3sigma )?(All|Day|Night|Unclipped|MAD-based)', q)
    if m:
        col = {'All': 'all', 'Day': 'day', 'Night': 'night', 'Unclipped': 'unc', 'MAD-based': 'mad'}[m.group(2)]
        s = {'N': 'N', 'sigma_AMSR-E': 'A', 'sigma_MODIS': 'M', 'sigma_buoy': 'B'}[m.group(1)]
        return f't3.{col}.{s}', 'v'
    table = {
        1: ('casc.iter3sig', 'v'), 2: ('t3.all.A', 'v'), 3: ('t3.all.M', 'v'), 4: ('t3.all.B', 'v'),
        14: ('uq.per', 'v'), 15: ('uq.multi', 'v'),
        16: ('casc.raw', 'v'), 17: ('casc.platform', 'v'), 18: ('pct.platform', 'v'), 19: ('cum.platform', 'v'),
        20: ('casc.3x3valid', 'v'), 21: ('pct.3x3valid', 'v'), 22: ('cum.3x3valid', 'v'),
        23: ('casc.missing', 'v'), 24: ('pct.missing', 'v'), 25: ('cum.missing', 'v'),
        26: ('casc.diurnal', 'v'), 27: ('pct.diurnal', 'v'), 28: ('cum.diurnal', 'v'),
        29: ('casc.iter3sig', 'v'), 30: ('pct.iter3sig', 'v'), 31: ('cum.iter3sig', 'v'),
        32: ('casc.diurnal', 'v'), 33: ('x.exk', 'v'), 34: ('x.tail', 'v'), 35: ('x.exk', 'v'),
        36: ('x.skew', 'v'), 37: ('x.tail', 'v'), 38: ('casc.iter', 'v'), 39: ('pct.iter3sig', 'v'),
        42: ('t4.minN', 'v'), 43: ('spr.within', 'v'), 44: ('spr.whole', 'v'), 46: ('spr.nbins', 'v'),
        47: ('spr.frac', 'v'), 48: ('spr.R3', 'r'), 52: ('casc.iter3sig', 'v'),
        71: ('x.R3day100', 'v'), 72: ('t2.R2.N', 'v'), 73: ('t2.R5.N', 'v'), 74: ('x.R3day100', 'v'),
        75: ('casc.iter3sig', 'v'), 76: ('dT.median', 'v'), 77: ('dT.q25', 'v'), 78: ('dT.q75', 'v'),
        79: ('dT.mean', 'v'), 80: ('dT.p99', 'v'), 81: ('dT.max', 'v'), 82: ('dT.above3', 'v'),
        83: ('dT.min', 'v'), 93: ('dT.dec1', 'v'), 94: ('dT.low.N', 'v'), 95: ('dT.low.frac', 'v'),
        96: ('casc.iter3sig', 'v'), 97: ('dT.dec1', 'v'),
        122: ('t3.all.N', 'v'), 123: ('t3.day.N', 'v'), 124: ('t3.night.N', 'v'),
        125: ('dn.A', 'v'), 126: ('dn.MBmax', 'v'), 127: ('wm.gaprng', 'r'), 128: ('wm.R6share3', 'v'),
        129: ('bs.wmax', 'v'), 131: ('at.adj_col.dA', 'v'), 132: ('at.adj_col_dn.dA', 'v'),
        133: ('at.dMmax', 'v'), 134: ('at.ABodd', 'v'), 135: ('at.MBeven', 'v'), 136: ('at.yy', 'r'),
        137: ('at.day.dA', 'v'), 138: ('at.JJAday.dA', 'v'), 139: ('madgap', 'v'),
        140: ('t3.mad.A', 'v'), 141: ('t3.all.A', 'v'), 142: ('t3.mad.M', 'v'), 143: ('t3.all.M', 'v'),
        144: ('t3.unc.A', 'v'), 145: ('t3.unc.M', 'v'), 146: ('oa.clipA', 'v'), 147: ('oa.clipM', 'v'),
        148: ('oa.clipB', 'v'), 149: ('sr.A', 'v'), 150: ('sr.M', 'v'), 151: ('sr.null', 'v'),
        152: ('t3.all.B', 'v'), 153: ('t3.unc.B', 'v'), 154: ('t3.mad.B', 'v'),
        155: ('bc.core.skew', 'v'), 156: ('bc.core.exk', 'v'), 157: ('el.B', 'v'), 158: ('el.M', 'v'),
        159: ('el.A', 'v'), 160: ('t3.all.B', 'v'), 161: ('bc.MB.B', 'v'), 162: ('bc.AB.B', 'v'),
        163: ('bc.all.B', 'v'), 164: ('bc.redrng', 'r'), 165: ('oa.Bodd.d1', 'v'), 166: ('oa.Bodd.d10', 'v'),
        167: ('t3.all.B', 'v'), 168: ('t3.unc.B', 'v'), 169: ('t3.mad.B', 'v'),
        174: ('bnd.c', 'v'), 175: ('bnd.A', 'v'), 176: ('bnd.M', 'v'), 177: ('bnd.r', 'v'),
        178: ('bnd15.c', 'v'), 179: ('bnd15.A', 'v'), 180: ('bnd15.M', 'v'), 181: ('bnd15.r', 'v'),
        182: ('brA', 'r'), 183: ('brM', 'r'), 184: ('sdAB', 'v'), 185: ('sdMB', 'v'), 186: ('sdMB', 'v'),
        187: ('t3.all.B', 'v'), 188: ('t3.all.B', 'v'), 189: ('t3.all.B', 'v'),
        192: ('wmx.dW', 'v'), 193: ('wm.6-8.night', 'v'), 194: ('wm.14-20.night', 'v'),
        195: ('wm.nightrise', 'v'), 196: ('wm.gapmin', 'v'), 197: ('wm.gapmax', 'v'),
        198: ('wm.6-8.gap', 'v'), 199: ('wm.6-8.gapNoR6', 'v'), 200: ('wm.8-10.gap', 'v'),
        201: ('wm.8-10.gapNoR6', 'v'), 202: ('wm.10-12.gap', 'v'), 203: ('wm.10-12.gapNoR6', 'v'),
        204: ('wm.R6share3', 'v'), 205: ('wmx.R6share', 'v'), 206: ('wm.Nmin', 'v'), 207: ('wm.Nmax', 'v'),
        208: ('cp.0.M', 'v'), 209: ('cp.8.M', 'v'), 210: ('cp.0.M', 'v'), 211: ('cp.8.M', 'v'),
        212: ('cp.0.M', 'v'), 213: ('cp.riseM', 'v'), 214: ('cp.riseA', 'v'), 216: ('cp.0.B', 'v'),
        217: ('cp.8.B', 'v'), 218: ('casc.iter3sig', 'v'), 219: ('len.N', 'v'), 220: ('len.ratio', 'v'),
        221: ('t3.all.M', 'v'), 222: ('len.M', 'v'), 223: ('len.dM', 'v'), 224: ('t3.all.A', 'v'),
        225: ('len.A', 'v'), 226: ('len.dA', 'v'), 227: ('t3.all.B', 'v'), 228: ('len.B', 'v'),
        229: ('len.dB', 'v'), 230: ('cp.M14', 'r'), 237: ('hl.A', 'v'), 238: ('hl.M', 'v'), 239: ('hl.B', 'v'),
        240: ('t4.rng.sigA', 'r'), 241: ('t4.rng.sigM', 'r'), 242: ('t4.rng.sigB', 'r'),
        243: ('t4.R6.JJA.sigA', 'v'), 244: ('t4.R5.JJA.sigA', 'v'), 245: ('ap.R2conv', 'r'),
        246: ('r.sigB.sigA', 'v'), 247: ('r.sigB.sigM', 'v'), 248: ('r.sdAB.sigA', 'v'),
        249: ('t4.rng.sdAB', 'r'), 250: ('t4.rng.sdMB', 'r'), 251: ('r.sdMB.sigM', 'v'),
        252: ('t4.R5.JJA.sdAB', 'v'), 253: ('t4.R6.JJA.sdAB', 'v'), 254: ('t4.R5.JJA.sdMB', 'v'),
        255: ('t4.R6.JJA.sdMB', 'v'), 401: ('cp.0.M', 'v'), 402: ('cp.8.M', 'v'),
        403: ('t4.rng.sdAM', 'r'), 404: ('t4.rng.fA', 'r'), 405: ('t4.R2.fAmean', 'v'),
        406: ('t4.R4.fAmean', 'v'), 407: ('t4.R3.fAmean', 'v'), 408: ('t4.R1.fAmean', 'v'),
        409: ('t4.R5.fAmean', 'v'), 410: ('t4.R6.fAmean', 'v'), 411: ('t4.R6.fAmean', 'v'),
        412: ('casc.iter3sig', 'v'), 419: ('t2.R3.lat', 'lat'),
        426: ('t4.R6.DJF.sigA', 'v'), 427: ('t4.R6.MAM.sigA', 'v'), 428: ('t4.R6.JJA.sigA', 'v'),
        429: ('t4.R6.SON.sigA', 'v'), 430: ('t4.R6.amp.sigA', 'v'), 431: ('t4.amp.second', 'v'),
        432: ('t4.R2.amp.sigA', 'v'), 436: ('casc.iter3sig', 'v'), 437: ('x.exk', 'v'),
        438: ('t3.all.A', 'v'), 439: ('t3.all.M', 'v'), 440: ('t3.all.B', 'v'), 441: ('madgap', 'v'),
        442: ('uncgap.A', 'v'), 443: ('uncgap.M', 'v'), 444: ('bs.wmax', 'v'), 445: ('cp.M08', 'r'),
        446: ('t4.rng.sigA', 'r'), 447: ('t4.rng.sigM', 'r'), 448: ('t4.rng.sdMB', 'r'),
        449: ('ap.N', 'v'), 450: ('ap.no1km', 'v'), 451: ('cp.M08', 'r'),
        10: ('pl.shipcoastAB', 'r'), 11: ('pl.driftropAB', 'r'), 12: ('pl.shipcoastMB', 'r'),
        13: ('pl.driftropMB', 'r'),
        84: ('dT.dec1', 'v'), 85: ('dT.dec2', 'v'), 86: ('dT.dec3', 'v'), 87: ('dT.dec4', 'v'),
        88: ('dT.dec5', 'v'), 89: ('dT.dec6', 'v'), 90: ('dT.dec7', 'v'), 91: ('dT.dec8', 'v'),
        92: ('dT.dec9', 'v'),
    }
    m = re.match(r'sigma_(MODIS|AMSR-E) seasonal range, (R\d)', q)
    if m:
        return f"t4.{m.group(2)}.rng.{'sigM' if m.group(1) == 'MODIS' else 'sigA'}", 'r'
    if i in table:
        return table[i]
    if r['source'].startswith('synthetic'):
        return 'synthetic: no data enters it', None
    if r['source'].startswith('lonfix_natural_vs_nearest'):
        return 'a-vs-b comparison by construction', None
    if 'reading' in q or r['source'].startswith('plot_hovmoller'):
        return 'figure reading: check the _masked figure', None
    if r['source'] == 'UNKNOWN':
        return 'source unknown', None
    return 'not recomputed', None


def derive(v):
    """Values that are arithmetic on parsed ones."""
    if 'casc.raw' in v:
        seq = ['raw', 'platform', '3x3valid', 'missing', 'diurnal', 'iter3sig']
        for a, b in zip(seq, seq[1:]):
            v[f'pct.{b}'] = 100 * (1 - v[f'casc.{b}'] / v[f'casc.{a}'])
            v[f'cum.{b}'] = 100 * (1 - v[f'casc.{b}'] / v['casc.raw'])
    if 't3.day.A' in v:
        v['dn.A'] = v['t3.day.A'] - v['t3.night.A']
        v['dn.MBmax'] = max(abs(v['t3.day.M'] - v['t3.night.M']), abs(v['t3.day.B'] - v['t3.night.B']))
        v['madgap'] = max(abs(v['t3.mad.A'] - v['t3.all.A']), abs(v['t3.mad.M'] - v['t3.all.M']))
        v['uncgap.A'] = v['t3.unc.A'] - v['t3.all.A']; v['uncgap.M'] = v['t3.unc.M'] - v['t3.all.M']
    bins = ['6-8', '8-10', '10-12', '12-14', '14-20']
    if all(f'wm.{b}.gap' in v for b in bins):
        g = [v[f'wm.{b}.gap'] for b in bins]
        v['wm.gapmin'], v['wm.gapmax'] = min(g), max(g); v['wm.gaprng'] = (min(g), max(g))
        v['wm.nightrise'] = 100 * (v['wm.14-20.night'] / v['wm.6-8.night'] - 1)
        v['wm.R6share3'] = st.mean(v[f'wm.{b}.R6share'] for b in bins[:3])
        ns = [v[f'wm.{b}.{k}'] for b in bins for k in ('Nd', 'Nn', 'NnoR6')]
        v['wm.Nmin'], v['wm.Nmax'] = min(ns), max(ns)
    if 'cp.0.M' in v:
        v['cp.riseM'] = v['cp.8.M'] - v['cp.0.M']; v['cp.riseA'] = v['cp.8.A'] - v['cp.0.A']
        v['cp.M14'] = (min(v[f'cp.{k}.M'] for k in range(1, 5)), max(v[f'cp.{k}.M'] for k in range(1, 5)))
        v['cp.M08'] = (v['cp.0.M'], v['cp.8.M'])
    if 'len.N' in v and 'casc.iter3sig' in v:
        v['len.ratio'] = v['len.N'] / v['casc.iter3sig']
        v['len.dM'] = v['len.M'] - v['hl.M']; v['len.dA'] = v['len.A'] - v['hl.A']; v['len.dB'] = v['len.B'] - v['hl.B']
    if 'bnd.A' in v:
        v['brA'] = (v['hl.A'], v['bnd.A']); v['brM'] = (v['hl.M'], v['bnd.M'])
    if 'bs.wA' in v:
        v['bs.wmax'] = max(v['bs.wA'], v['bs.wM'], v['bs.wB'])
    if 'at.adj_col.dM' in v:
        v['at.dMmax'] = max(abs(v['at.adj_col.dM']), abs(v['at.adj_col_dn.dM']))
        for k in ('at.adj_col.dA', 'at.adj_col_dn.dA', 'at.day.dA', 'at.JJAday.dA'):
            v[k] = -v[k]
    if 'bc.MB.B' in v and 'hl.B' in v:
        red = [100 * (1 - v[f'bc.{k}.B'] / v['hl.B']) for k in ('MB', 'AB', 'all')]
        v['bc.redrng'] = (min(red), max(red))
    if 'x.R3day' in v:
        v['x.R3day100'] = 100 * v['x.R3day']
    if 'pl.1.AB' in v:
        for name, ty in (('shipcoast', ('1', '4')), ('driftrop', ('2', '3'))):
            for p in ('AB', 'MB'):
                x = [v[f'pl.{t}.{p}'] for t in ty]
                v[f'pl.{name}{p}'] = (min(x), max(x))
    return v


# ------------------------------------------------------------------ formatting
def decimals(s):
    """Decimal places of the last number in a printed value ('0.4 %' -> 1, '0.375-0.823' -> 3)."""
    found = re.findall(r'\d+(?:\.\d+)?(?:e[-+]?\d+)?', s.replace(',', ''))
    if not found or 'e' in found[-1].lower():
        return None
    return len(found[-1].split('.')[1]) if '.' in found[-1] else 0


def fmt(x, d, kind):
    if x is None:
        return 'n.a.'
    if kind in ('r', 'lat'):
        if kind == 'lat':
            f = lambda y: f"{abs(round(y))}{'S' if y < 0 else 'N'}"
            return f'{f(x[0])}–{f(x[1])}'
        return f'{x[0]:.{d}f}–{x[1]:.{d}f}'
    if d is None:
        return f'{x:.3g}'
    return f'{x:,.{d}f}' if abs(x) >= 1000 and d == 0 else f'{x:.{d}f}'


def first_num(s):
    m = re.search(NUM, s.replace(',', ''))
    return float(m.group(0)) if m else None


CODE = '<code style="background:transparent; padding:0; border:none; border-radius:0;">'


def esc(s):
    return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


def table(cols, widths, rows):
    out = ['<table style="width: 100%; table-layout: fixed;">', '<colgroup>']
    out += [f'<col style="width: {w}%;">' for w in widths]
    out += ['</colgroup>', '<thead>', '<tr>']
    out += [f'<th align="{a}">{c}</th>' for c, a in cols]
    out += ['</tr>', '</thead>', '<tbody>']
    for r in rows:
        out.append('<tr style="background:transparent;">')
        out += [f'<td align="{a}">{x}</td>' for x, (_, a) in zip(r, cols)]
        out.append('</tr>')
    out += ['</tbody>', '</table>']
    return '\n'.join(out)


def main():
    V = {g: derive({**parse_log(g), **parse_extra()[g], **region_season(g)}) for g in GENS}
    S = significance()
    inv = list(csv.DictReader(open(ISSUE / 'inventory.csv')))
    md = ['# Task #48 — difference tables', '',
          '**Generated by `ISSUE_ANALYSES/Python/mask_difference_tables.py`; do not edit by hand.**', '']

    # ---- 1. headline and significance
    md += ['## 1. The three sigmas, and whether the mask changes σ_AMSR-E', '']
    hdr = [('', 'left'), ('(a) v2', 'right'), ('(b) lonfix', 'right'), ('(c) masked', 'right'),
           ('c − a', 'right'), ('c − b', 'right')]
    rows = []
    for s, lab in (('A', 'σ_AMSR-E'), ('M', 'σ_MODIS'), ('B', 'σ_buoy')):
        a, b, c = (V[g][f'hl.{s}'] for g in GENS)
        rows.append([lab, f'{a:.4f}', f'{b:.4f}', f'{c:.4f}', f'{c - a:+.4f}', f'{c - b:+.4f}'])
    rows.append(['N', f"{V['v2rerun']['casc.iter3sig']:,}", f"{V['lonfixrerun']['casc.iter3sig']:,}",
                 f"{V['pcmask']['casc.iter3sig']:,}",
                 f"{V['pcmask']['casc.iter3sig'] - V['v2rerun']['casc.iter3sig']:+,}",
                 f"{V['pcmask']['casc.iter3sig'] - V['lonfixrerun']['casc.iter3sig']:+,}"])
    md += [table(hdr, [22, 14, 14, 14, 18, 18], rows), '']
    if S:
        md += ['Uncertainty of c − b (°C), B = 1000; z = (c − b) / sd:', '']
        hdr = [('', 'left'), ('c − b', 'right'), ('§6.5 CI (b)', 'right'), ('§6.5 CI (c)', 'right'),
               ('z, §6.5', 'right'), ('paired iid 95 %', 'right'), ('z', 'right'),
               ('paired orbit 95 %', 'right'), ('z', 'right'), ('(b) on (c) rows', 'right')]
        rows = []
        for lab in ('AMSR-E', 'MODIS', 'buoy'):
            p = S.get(lab)
            if not p:
                continue
            rows.append([lab, f'{p[2]:+.4f}', f'{p[3]:.4f}–{p[4]:.4f}', f'{p[5]:.4f}–{p[6]:.4f}',
                         f'{p[7]:.1f}', f'{p[8]:+.4f} to {p[9]:+.4f}', f'{p[10]:.1f}',
                         f'{p[11]:+.4f} to {p[12]:+.4f}', f'{p[13]:.1f}', f'{p[14]:.4f}'])
        md += [table(hdr, [9, 9, 12, 12, 7, 15, 6, 15, 6, 9], rows), '']
        for br in ('day', 'night'):
            if br in S:
                p = S[br]
                md.append(f'- **{br.capitalize()}:** N {int(p[0]):,} → {int(p[1]):,}; σ_AMSR-E '
                          f'{p[2]:.4f} → {p[5]:.4f} ({p[5] - p[2]:+.4f}), σ_MODIS {p[3]:.4f} → {p[6]:.4f}, '
                          f'σ_buoy {p[4]:.4f} → {p[7]:.4f}.')
        md.append('')

    # ---- 2. cascade
    md += ['## 2. N at every stage of the filter cascade (Table 1)', '']
    hdr = [('Stage', 'left'), ('(a) v2', 'right'), ('(b) lonfix', 'right'), ('(c) masked', 'right'),
           ('c − a', 'right'), ('c − b', 'right'), ('c / b', 'right')]
    rows = []
    for k, lab in (('raw', 'All raw matchups'), ('platform', 'Platform type'), ('3x3valid', '3×3 all-valid MODIS'),
                   ('missing', 'Missing SST and wind'), ('diurnal', 'Diurnal warming'), ('iter3sig', 'Iterative 3σ clip')):
        a, b, c = (V[g][f'casc.{k}'] for g in GENS)
        rows.append([lab, f'{a:,}', f'{b:,}', f'{c:,}', f'{c - a:+,}', f'{c - b:+,}', f'{c / b:.3f}'])
    rows.append(['Clip iterations', *(str(V[g]['casc.iter']) for g in GENS), '', '', ''])
    md += [table(hdr, [26, 13, 13, 13, 12, 13, 10], rows), '',
           '(a) here is the v2 rerun: full record, July 2002 – October 2011; (b) and (c) are the D66 '
           'period, September 2002 – August 2011.', '']

    # ---- 3. every number
    md += ['## 3. Every number in the manuscript', '',
           '(a): † = v2 rerun (no pre-Task-#38 printed value). (b): the lonfix rerun; ‡ = differs from the '
           'printed value at its printed precision, printed value in brackets. "n.r." = not recomputed, reason '
           'in the last column. Shown at the printed precision.', '']
    hdr = [('#', 'right'), ('Where', 'left'), ('Quantity', 'left'), ('(a)', 'right'), ('(b)', 'right'),
           ('(c)', 'right'), ('c − a', 'right'), ('c − b', 'right'), ('Note', 'left')]
    rows = []
    for r in inv:
        key, kind = key_for(r)
        d = decimals(r['value_b'])
        where = f"{esc(r['section'][:40])} · “{esc(r['quote'][:60])}”"
        if kind is None:
            rows.append([r['id'], where, esc(r['quantity']), esc(r['value_a']) or '—', esc(r['value_b']),
                         'n.r.', '', '', key])
            continue
        vals = [V[g].get(key) for g in GENS]
        note = ''
        a_txt = r['value_a'].strip()
        if a_txt and first_num(a_txt) is not None and kind == 'v':
            a_val = first_num(a_txt)
        else:
            a_val, a_txt = vals[0], fmt(vals[0], d, kind) + ('†' if vals[0] is not None else '')
        b_txt = fmt(vals[1], d, kind)
        bp = r['value_b'].strip()
        if kind == 'v' and vals[1] is not None and first_num(bp) is not None and d is not None \
                and not bp.startswith(('<', '>', '~')):
            if abs(abs(vals[1]) - abs(first_num(bp))) > 0.5 * 10 ** -d + 1e-9:
                b_txt += f"‡ [{esc(r['value_b'])}]"
        c_txt = fmt(vals[2], d, kind)
        ca = cb = ''
        if kind == 'v' and None not in (vals[1], vals[2]):
            dd = d if d is not None else 4
            cb = f'{vals[2] - vals[1]:+.{dd}f}' if not isinstance(vals[2], int) else f'{vals[2] - vals[1]:+,}'
            if a_val is not None:
                ca = f'{vals[2] - a_val:+.{dd}f}' if not isinstance(vals[2], int) else f'{int(vals[2] - a_val):+,}'
        rows.append([r['id'], where, esc(r['quantity']), a_txt, b_txt, c_txt, ca, cb, note])
    md += [table(hdr, [4, 20, 20, 9, 11, 9, 8, 8, 11], rows), '']
    (ISSUE / 'difference_tables.md').write_text('\n'.join(md) + '\n')
    print('wrote', ISSUE / 'difference_tables.md', len(rows), 'rows')


if __name__ == '__main__':
    main()
