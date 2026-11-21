# `dT3x3_quantization`

**Functions used:** `ISSUE_ANALYSES/Matlab/dt3x3_smallest_ranges.m` (calls `matchup_source`,
`read_matchup_table`).

**Question** (Peter, 2026-10-27, `LOG.md` P575). §5.7 (ΔT_3x3 distribution) said the smallest
non-zero range, 0.015 °C, is "set by the 0.005 °C lattice" on which MODIS SST is stored. A
0.005 °C step permits ranges of 0, 0.005 and 0.010 °C, so how can it set 0.015?

**Result** (R2025b, `cornillon-laptop`; log `run_2026-10-27.txt`). Every L2eqa MODIS 3×3 value
is a multiple of 0.005 °C (residual 4.55e-13). Of 2,484,326 post-clip matchups, none has a range
of 0, 0.005 or 0.010 °C; 6 have 0.015, 26 have 0.020, 27 have 0.025. The step sets the
resolution of the index, not its minimum; the minimum is a property of the data. The sentence
was corrected (old wording kept as a comment).
