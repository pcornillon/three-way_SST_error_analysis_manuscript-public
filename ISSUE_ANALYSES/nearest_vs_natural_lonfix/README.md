# nearest_vs_natural_lonfix

**Functions used:** `ISSUE_ANALYSES/Matlab/lonfix_natural_vs_nearest_sigma.m` (calls
`matchup_source`, `three_way_sigma`).

**Question.** How much does the AMSR-E interpolation choice — natural-neighbour (the
manuscript's field) against nearest-neighbour — change the three-way σ, on the `_lonfix`
matchups and D66 period the manuscript now uses? Supplies the numbers in the §5.2
sentence "The effect on the results is small…" (session `1518_cornillon-laptop`, P24,
2026-10-13). Replaces the 2026-09-26 comparison (`pooled_natural_vs_nearest_sigma.m`),
whose natural field predates the longitude fix.

**Design.** Every input from `_lonfix` except the AMSR-E column, which is
`L2eqa_AMSR_E_SST` (natural, `_lonfix`) or `l2eqa_amsre_sst` (nearest, `matchups_v2`);
the two files are row-aligned, checked on buoy time and L2eqa row/col in every year.
Cascade stages 1–4 and the cool-skin correction as in §6.2; iterative 3σ clip.

**Check.** Pooled natural, own rows: σ_A 0.3702, σ_M 0.2696, σ_B 0.2429 °C, N 2,948,911 —
the published headline exactly.

**Result** (common rows, °C). Run log: `run_2026-10-13_2256.txt`; output
`~/Dropbox/Data/MODIS_L2/three-way-analysis/lonfix/natural_vs_nearest_sigma_lonfix.mat`.

| | σ_A natural | σ_A nearest | Δσ_A | Δσ_M | Δσ_B |
|---|---:|---:|---:|---:|---:|
| pooled, one clip | 0.3691 | 0.3723 | +0.87 % | +0.0004 | −0.0002 |
| per year, range | | | +0.61 to +1.21 % | −0.0020 to +0.0009 | −0.0007 to +0.0007 |

Nearest is higher in every year (2002 +0.65, 2003 +0.98, 2004 +1.21, 2005 +0.61,
2006 +1.11, 2007 +0.73, 2008 +1.03, 2009 +0.78, 2010 +0.87, 2011 +0.89 %).
