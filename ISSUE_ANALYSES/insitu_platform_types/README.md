# insitu_platform_types

**Functions:** `ISSUE_ANALYSES/Matlab/platform_sd_by_type.m`, `ISSUE_ANALYSES/Matlab/platform_stage_counts.m` (both use `matchup_source`,
`read_matchup_year`, `one_per_satellite_cell`, `one_per_buoy_per_orbit`).

Per iQuam platform type, `sd(A-B)` and `sd(M-B)` on the matchups that pass every stage of the
filter cascade except the platform filter, before outlier rejection, generation `pcmask1c`; and the
number of matchups of each type per year. Opened 2026-11-10 (`LOG.md` P872) for Peter's review
answers A14 and A21 (`DOCS/manuscript_review_2026-11-10.md`).

Run: `platform_sd_by_type('pcmask1c')` → `run_2026-11-11_0435.txt` (R2025b, by Claude).

Findings:
- The §3.3 ranges are pooled over the whole record and span the two platform types:
  `sd(A-B)` ships 0.864, coastal moorings 0.589, drifters 0.415, tropical moorings 0.295 °C;
  `sd(M-B)` 0.863, 0.541, 0.395, 0.353 °C. Year by year, ships run 0.830–0.907 and coastal
  moorings 0.505–0.660 for `sd(A-B)`.
- High-resolution drifters are platform code 7 in these files (there is no code 6). They appear
  only from 2008 and leave 440 matchups after the cascade (82–133 a year), against 451,753 for
  drifting buoys, although their raw matchup counts are 0.8–1.3 million a year. Why so few
  survive the cascade was not investigated here; see below.

## Why so few high-resolution drifters survive (`LOG.md` P873, 2026-11-11)

Run: `platform_stage_counts('pcmask1c')` → `run_stage_counts.txt` (R2025b, by Claude). Not for this
paper (Peter, P873); kept for a possible 1 km follow-on study.

Matchups kept at each stage, as a fraction of the previous stage, for drifters (code 2) and
high-resolution drifters (code 7):

| Stage | Code 2 | Code 7 |
|---|---:|---:|
| raw | 41,323,920 | 4,297,653 |
| AMSR-E SST valid | 0.378 | 0.074 |
| convolved MODIS SST valid | 0.437 | 0.431 |
| 3×3 complete | 0.425 | 0.390 |
| diurnal-warming exclusion | 0.769 | 0.732 |
| one per satellite cell | 0.297 | 0.059 |
| one per buoy per orbit | 0.682 | 0.193 |
| **left** | **451,753** | **440** |

Two stages do it:

- **AMSR-E SST is missing for 93 % of the code-7 raw rows**, against 62 % for drifters — a fraction
  like that of ships (89 %) and coastal moorings (89 %). Where these drifters were is not
  measured; proximity to land or ice is a guess.
- **The two thinning steps keep 1.1 % of what reaches them**, against 20 % for drifters. That is
  what a platform reporting far more often than the ~hourly drifters would do: many reports of one
  buoy fall in one satellite cell, or in neighbouring cells of one orbit, and are reduced to one.
  The reporting interval itself was not measured.

So the code-7 raw count is mostly repeat reports, not independent matchups: about 2,300 cells survive
one-per-cell, and 440 buoy-orbits.
