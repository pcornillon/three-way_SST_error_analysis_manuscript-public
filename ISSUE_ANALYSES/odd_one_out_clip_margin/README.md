# `odd_one_out_clip_margin`

**Functions used:** `ISSUE_ANALYSES/Matlab/odd_one_out_clip_margin.m` (calls `matchup_source`,
`read_matchup_table`, `iterative_clip`).

**Question** (Peter, `LOG.md` P604). §6.1 says the `A−M` clip removes 96.0 % of the matchups in which
AMSR-E is the odd one out and 97.4 % of those in which MODIS is. Why not 100 %?

**Run** (R2025b, `cornillon-laptop`; log `run_2026-10-29_0223.txt`). Headline (pcmask) pre-clip table, 2,521,372 rows.
Reproduces 96.0 % and 97.4 %.

**Answer.** The two use slightly different thresholds on `A−M`. The classification calls `|A−M|`
large beyond 3 scaled MADs of the pre-clip table about its median (1.241 °C, i.e. outside
−1.273…1.210 °C). The clip keeps values within 3 standard deviations of the clipped data about
their mean (1.255 °C, i.e. −1.285…1.224 °C). Every odd-one-out matchup the clip keeps — 374 for
AMSR-E, 507 for MODIS — has `|z_AM|` between 3.00 and 3.03: it sits in the sliver between the two
bounds. The clip misses no clear satellite outlier.
