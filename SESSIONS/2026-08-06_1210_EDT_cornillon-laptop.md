# Session 2026-08-06 12:10 EDT — cornillon-laptop
<!-- session: cdf7f9ba-3fed-4207-9937-65824fb5886f -->

Lane: `ISSUE_ANALYSES/geo_temporal_sigma_analysis/` (read-only lookups).

## P1 · 2026-08-06 12:10 EDT · min/max of the 24 three-way σ estimates

Read `ISSUE_ANALYSES/geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md` and
scanned the 24-row table in §2 ("The 24 three-way estimates") for the extremes of each
σ column. Values read directly from the file; nothing recomputed.

| σ | min | where | max | where |
|---|-----|-------|-----|-------|
| σ_AMSR-E | 0.2955 | R2 MAM | 0.6280 | R6 JJA |
| σ_MODIS | 0.1468 | R6 JJA | 0.3129 | R4 JJA |
| σ_buoy | 0.1785 | R2 SON | 0.3226 | R3 MAM |

Consistent with the ranges already stated in §3 of that note (σ_MODIS 0.147–0.313,
σ_AMSR-E 0.30–0.63, σ_buoy 0.18–0.32). No file changed.
