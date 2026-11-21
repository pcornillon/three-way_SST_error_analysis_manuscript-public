"""fig8_clip_variants.py -- where Arup's Figure 8 (cloud_proximity) departs from ours.

Rebuilds the population of Arup's Figure 5 cell (3wayAnalysis_clean.ipynb cell 11,
fig05_cloud_proximity.ipynb cell 5) from the per-year v2 parquets with his exact code,
then solves bins 0-8 under six clip variants:

  onepass_pooled_all   Arup: ONE pass, |d - mean| < 3*std over all rows incl. bin 9
  onepass_pooled_0to8  one pass, pooled over bins 0-8 only
  onepass_perbin       one pass within each bin
  iter_pooled_all      iterative to convergence, pooled incl. bin 9 (MATLAB 'pooled')
  iter_pooled_0to8     iterative, pooled over bins 0-8
  iter_perbin          iterative within each bin (MATLAB 'perbin', D67)

and cross-checks the population against matchups_cloudbin.parquet.

Usage:  python fig8_clip_variants.py <dir with matchups_2002..2011.parquet> <cloudbin.parquet> <out.csv>
Std is population (ddof=0) throughout, as in Arup's code.
"""
import os
import sys
import numpy as np
import pandas as pd

ydir, cloudbin, outcsv = sys.argv[1:4]
COLS = ['buoy_platform_type', 'buoy_sst', 'l2eqa_amsre_sst', 'l2eqa_conv_modis_sst',
        'l2eqa_amsre_wind_speed', 'l2eqa_local_hour', 'l2eqa_modis_3x3']
files = [os.path.join(ydir, f'matchups_{y}.parquet') for y in range(2002, 2012)]
df = pd.concat([pd.read_parquet(f, columns=COLS) for f in files], ignore_index=True)

# --- Arup's population, verbatim logic ---
df = df[df['buoy_platform_type'].isin([2, 3])]
df = df.dropna(subset=['buoy_sst', 'l2eqa_amsre_sst', 'l2eqa_conv_modis_sst', 'l2eqa_amsre_wind_speed'])
dT = -0.14 - 0.30 * np.exp(-df['l2eqa_amsre_wind_speed'] / 3.7)
df = df.assign(modis_cs=df['l2eqa_conv_modis_sst'] - dT)
dw = (df['l2eqa_local_hour'] >= 10) & (df['l2eqa_local_hour'] <= 16) & (df['l2eqa_amsre_wind_speed'] < 6)
df = df[~dw]
nn = df['l2eqa_modis_3x3'].apply(
    lambda v: np.sum(np.isnan(v)) if hasattr(v, '__len__') and len(v) == 9 else 9).to_numpy()
A = df['l2eqa_amsre_sst'].to_numpy(); M = df['modis_cs'].to_numpy(); B = df['buoy_sst'].to_numpy()
d = A - M
print(f'population N {len(d):,}; bin counts 0..9: {np.bincount(nn, minlength=10).tolist()}')

# --- cross-check against our cloudbin table ---
cb = pd.read_parquet(cloudbin, columns=['l2eqa_amsre_sst', 'conv_modis_sst_cs', 'buoy_sst', 'n3x3_nan'])
print(f'cloudbin N {len(cb):,}; bin counts 0..9: {np.bincount(cb.n3x3_nan.to_numpy(), minlength=10).tolist()}')
same = (len(cb) == len(d) and np.array_equal(cb.n3x3_nan.to_numpy(), nn)
        and np.allclose(cb.conv_modis_sst_cs.to_numpy(), M) and np.array_equal(cb.l2eqa_amsre_sst.to_numpy(), A))
print(f'cloudbin row-for-row identical to Arup population (A, M_cs, n3x3): {same}')


def three_way(a, m, b):
    vam, vab, vmb = np.var(a - m), np.var(a - b), np.var(m - b)
    return tuple(np.sqrt(max(v, 0)) for v in ((vam + vab - vmb) / 2, (vam + vmb - vab) / 2, (vab + vmb - vam) / 2))


def clip(x, iterate):
    keep = np.ones(len(x), bool); thr = []
    while True:
        mu, sd = x[keep].mean(), x[keep].std()
        new = np.abs(x - mu) < 3 * sd
        thr.append((mu, sd))
        if not iterate or new.sum() == keep.sum():
            return new, thr
        keep = new


rows = []
for name, iterate, pool in [('onepass_pooled_all', False, 'all'), ('onepass_pooled_0to8', False, '0to8'),
                            ('onepass_perbin', False, 'bin'), ('iter_pooled_all', True, 'all'),
                            ('iter_pooled_0to8', True, '0to8'), ('iter_perbin', True, 'bin')]:
    keep = np.zeros(len(d), bool)
    if pool == 'bin':
        for b in range(10):
            k = nn == b
            keep[k] = clip(d[k], iterate)[0]
        info = ''
    else:
        k = np.ones(len(d), bool) if pool == 'all' else nn <= 8
        kk, thr = clip(d[k], iterate); keep[k] = kk
        info = f'  iterations {len(thr)}, final mean {thr[-1][0]:.4f}, sd {thr[-1][1]:.4f}, cut +/-{3*thr[-1][1]:.3f}'
    print(f'\n{name}:{info}')
    for b in range(9):
        k = keep & (nn == b)
        sa, sm, sb = three_way(A[k], M[k], B[k])
        rows.append((name, b, int(k.sum()), sa, sm, sb))
        if b in (0, 8):
            print(f'  bin {b}: N {k.sum():>9,}  {sa:.4f} {sm:.4f} {sb:.4f}')

pd.DataFrame(rows, columns=['variant', 'n_nan_3x3', 'N', 'sigma_AMSRE', 'sigma_MODIS', 'sigma_buoy']) \
  .to_csv(outcsv, index=False, float_format='%.4f')
print(f'\nwrote {outcsv}')
