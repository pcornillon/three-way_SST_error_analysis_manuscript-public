"""Reproduce the three-way error estimates of the paper from the matchup tables.

Run in the folder holding matchups_2002.parquet ... matchups_2011.parquet:

    pip install pandas pyarrow
    python example_headline.py

Selects the 495,187 matchups that survived every stage of the filter cascade
(cascade_stage == 8), applies the cool-skin correction to the convolved MODIS SST and solves
the three-way system assuming uncorrelated errors. Expected output:

    N = 495187
    sigma AMSR-E 0.317, MODIS 0.270, buoy 0.233 degC
    bounds AMSR-E [0.241, 0.393], MODIS [0.175, 0.356], buoy [0, 0.310] degC
"""
import numpy as np
import pandas as pd

cols = ['cascade_stage', 'buoy_sst', 'L2eqa_AMSR_E_SST', 'l2eqa_conv_modis_sst',
        'l2eqa_amsre_wind_speed']
T = pd.concat([pd.read_parquet(f'matchups_{yr}.parquet', columns=cols,
                               filters=[('cascade_stage', '==', 8)])
               for yr in range(2002, 2012)], ignore_index=True)

W = T['l2eqa_amsre_wind_speed'].to_numpy(float)
dT = -0.14 - 0.30 * np.exp(-W / 3.7)                 # skin minus sub-skin (cool skin)
A = T['L2eqa_AMSR_E_SST'].to_numpy(float)
M = T['l2eqa_conv_modis_sst'].to_numpy(float) - dT
B = T['buoy_sst'].to_numpy(float)

Vam, Vab, Vmb = (np.var(x, ddof=1) for x in (A - M, A - B, M - B))
a = (Vam + Vab - Vmb) / 2
m = (Vam + Vmb - Vab) / 2
b = (Vab + Vmb - Vam) / 2
print(f'N = {len(A)}')
print(f'sigma AMSR-E {a**.5:.3f}, MODIS {m**.5:.3f}, buoy {b**.5:.3f} degC')
print(f'bounds AMSR-E [{a / Vam**.5:.3f}, {Vab**.5:.3f}], MODIS [{m / Vam**.5:.3f}, '
      f'{Vmb**.5:.3f}], buoy [0, {(b + a * m / Vam)**.5:.3f}] degC')
