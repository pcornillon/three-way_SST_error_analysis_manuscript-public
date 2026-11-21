# `aatsr_three_way_comparison`

**Functions used:** `ISSUE_ANALYSES/Matlab/night_sigma_tsamalis_regions.m` (calls
`matchup_source`, `read_matchup_table`, `three_way_sigma`).

**Question** (Peter, `LOG.md` P584). O'Carroll et al. (2008) and Tsamalis & Saunders (2018)
find `σ_AMSR-E` of 0.42 and ≈ 0.47 K at night, well above our 0.321 °C. If their
AMSR-E–AATSR error correlation `r_AA` is zero, can the difference be used to back out our
`r_AM` and so bound our error?

**Run** (2026-10-28, R2025b, `cornillon-laptop`; log `run_2026-10-28_0153.txt`). Post-clip headline table.

| sample | N | `σ_A` | `σ_M` | `σ_B` | sd(A−B) | mean lat |
|---|---:|---:|---:|---:|---:|---:|
| all | 2,484,326 | 0.3206 | 0.2685 | 0.2323 | 0.3959 | 1.0 |
| night | 1,531,037 | 0.3125 | 0.2702 | 0.2297 | 0.3879 | −0.3 |
| night, north of 35°S | 1,349,152 | 0.2974 | 0.2791 | 0.2161 | 0.3677 | 5.6 |
| night, south of 35°S | 181,885 | 0.4086 | 0.1846 | 0.3101 | 0.5129 | −44.2 |

**Reading.** sd(A−B) bounds `σ_A` whatever `r_AM` (§6.2). Their night values (0.42, 0.47 K)
exceed our night bound (0.388 °C), so the global difference cannot be a shared AMSR-E–MODIS
error. T&S state that their night triples "sample mainly the Southern Hemisphere
mid-latitudes" (Tsamalis 2022 Fig. 8b: mean ≈ 25°S); ours average 0.3°S. Region by region
they report ≈ 0.3 K north of 35°S (ours 0.297) and 0.5–0.6 K south (ours 0.409, bound 0.513).

With `r_AA = 0`, `c = σ_theirs² − σ_ours²`. North of 35°S: c ≈ 0.002 °C² for 0.30 K, and −0.026
to +0.034 for 0.25–0.35 K — `r_AM` ≈ 0.0, at most ≈ 0.3. Their value is quoted to one
figure, so this does not tighten the existing bound (`r_AM` ≤ 0.38) usefully. Their AMSR-E is a
0.25° gridded product matched to an AATSR–buoy pair collocated within 0.05°, so any
mismatch is booked to AMSR-E in their solution, which makes c an upper bound.

South of 35°S at night our solution puts `σ_M` at 0.185 and `σ_B` at 0.310 — the
redistribution of §8, not a physical result.
