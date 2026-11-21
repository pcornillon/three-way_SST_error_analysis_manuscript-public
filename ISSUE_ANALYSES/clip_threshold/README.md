# `clip_threshold`

**Functions used:** `ISSUE_ANALYSES/Matlab/matchup_source.m`, `read_matchup_table.m`,
`three_way_sigma.m` (with `'Clip'`), run inline — no script of its own.

**Question** (Peter, 2026-10-26). §5.4 now cites Vogelzang & Stoffelen (2012), whose triple
collocation rejects outliers with a 4σ test; ours uses 3σ. How much does the threshold matter?

**Design.** Headline pre-clip table (`pcmask`, cascade stages 1–4, cool-skin corrected,
2,521,372 rows); iterative clip on A − M at 3, 3.5 and 4σ, as in Figure `fig:iter_clip`.

**Result** (2026-10-26, R2025b, `cornillon-laptop`; log `run_2026-10-26_1707.txt`). Command:

```
S=matchup_source('pcmask'); T=read_matchup_table(S.derived('preclip'),{'buoy_sst','l2eqa_amsre_sst','conv_modis_sst_cs'});
for c=[3 3.5 4], [s,o]=three_way_sigma(A,M,B,'Clip',c); end
```

| clip | N | removed | iterations | σ_AMSR-E | σ_MODIS | σ_buoy |
|---|---:|---:|---:|---:|---:|---:|
| 3.0σ | 2,484,326 | 1.47 % | 9 | 0.3206 | 0.2685 | 0.2323 |
| 3.5σ | 2,503,813 | 0.70 % | 6 | 0.3301 | 0.2811 | 0.2292 |
| 4.0σ | 2,512,305 | 0.36 % | 5 | 0.3353 | 0.2898 | 0.2272 |

At 4σ the satellite σ are 4.6 % (AMSR-E) and 7.9 % (MODIS) higher and σ_buoy 2.2 % lower than
the 3σ headline. MATLAB segfaulted in its licence logger on exit, after the output was printed.

## Full sweep, 1.5–4.0σ (2026-10-26 14:09 EDT, Peter: does a tighter clip lower the satellite σ and raise σ_buoy?)

Same table and call; log `run_2026-10-26_sweep.txt`. The last column is the correlation of
A − B with M − B on the retained rows.

| clip | N | removed | σ_AMSR-E | σ_MODIS | σ_buoy | corr(A−B, M−B) |
|---|---:|---:|---:|---:|---:|---:|
| none | 2,521,372 | 0 | 0.3411 | 0.3169 | 0.2244 | |
| 1.5σ | 212 | 99.99 % | NaN | 0.0005 | 0.2486 | 1.000 |
| 2.0σ | 2,061,287 | 18.25 % | 0.2235 | 0.1783 | 0.2599 | 0.625 |
| 2.5σ | 2,419,401 | 4.04 % | 0.2974 | 0.2441 | 0.2398 | 0.440 |
| 3.0σ | 2,484,326 | 1.47 % | 0.3206 | 0.2685 | 0.2323 | 0.384 |
| 3.5σ | 2,503,813 | 0.70 % | 0.3301 | 0.2811 | 0.2292 | 0.360 |
| 4.0σ | 2,512,305 | 0.36 % | 0.3353 | 0.2898 | 0.2272 | 0.346 |

**Reading.** Monotone in the threshold: tighter → satellite σ down, σ_buoy up. Mechanism
(derived, not measured): the clip selects rows where the AMSR-E and MODIS errors agree, which
induces a positive covariance between them in the retained sample; the three-way solution
assigns that covariance to the buoy, σ_B² estimate = σ_B² + cov(a, m). Same direction as the
correlated-error bias of D13. At 1.5σ the iteration collapses to 212 rows.
