# `insitu_wind`

**Functions:** `ISSUE_ANALYSES/Matlab/plot_wind_matched_insitu.m`, `plot_wind_night_insitu_vs_amsre.m` (uses `matchup_source`, `cluster_bootstrap_sigma`).

Task #81 (Peter, 2026-12-05, `LOG.md` P1181): Figure 5 (`fig:wind_matched`, σ per instrument against wind,
day and night) using only in-situ winds. The buoy wind is the `buoy_wind_speed` column already in the ten
`pcmask1c` source files (missing stored as −1); the count of headline matchups that have it was made in the
`jaxa-rss-comparison` repo (`ISSUE_ANALYSES/buoy_wind/`, its `8c32943`).

## Run (2026-12-05, `cornillon-laptop`, R2025b, by Claude)

`run_2026-12-05_wind_matched_insitu.txt`, `wind_matched_insitu.pdf`. Headline set (`cascade_stage` 8), the
46,266 matchups with a buoy wind (9.34 %): 39,417 at tropical moorings (78 % of them have wind), 6,849 drifters
(1.5 %). Day 19,231, night 27,035. Same recipe as Figure 5: 2 m/s bins to 14, then 14–20; daytime from 6 m/s,
applied here to the buoy wind; bins drawn when N ≥ 500; whole-orbit bootstrap, 200 resamples.

- **Only 6–10 m/s has both branches.** Buoy wind on these rows has median 6.4 m/s and 99th percentile 10.8 m/s;
  the bins above 10 m/s hold 46–289 matchups each and are not drawn. 67 rows report more than 20 m/s (max 49.9),
  outside the bins and unchecked.
- **σ̂ by buoy wind (day / night, K):**

| Bin (m/s) | N day / night | AMSR-E | MODIS | buoy |
|---|---|---|---|---|
| 0–2 | — / 1,420 | — / 0.276 | — / 0.342 | — / 0.149 |
| 2–4 | — / 4,724 | — / 0.245 | — / 0.345 | — / 0.145 |
| 4–6 | — / 8,755 | — / 0.255 | — / 0.321 | — / 0.145 |
| 6–8 | 11,725 / 8,931 | 0.282 / 0.275 | 0.283 / 0.287 | 0.122 / 0.131 |
| 8–10 | 3,941 / 2,823 | 0.306 / 0.304 | 0.273 / 0.265 | 0.158 / 0.158 |

- **Binning the same matchups by AMSR-E wind gives nearly the same numbers** (e.g. 6–8 m/s AMSR-E 0.278 / 0.273,
  8–10 m/s 0.311 / 0.296). Buoy − AMSR-E wind on these rows is −0.52 ± 1.43 m/s. So on these matchups the choice
  of wind barely matters; what differs from Figure 5 is the matchups — mostly tropical moorings.
- Buoy winds are as reported, not adjusted to 10 m.

## Night only: buoy wind against AMSR-E wind (2026-12-06, `LOG.md` P1182)

`plot_wind_night_insitu_vs_amsre.m`, `run_2026-12-06_wind_night_insitu_vs_amsre.txt`. Night-time headline
matchups only; blue = binned by buoy wind (the 27,035 with one), red = binned by AMSR-E wind. Same bins,
N ≥ 500, whole-orbit bootstrap.

- **`wind_night_insitu_vs_amsre_all.pdf`** — red on all 297,618 night-time headline matchups (Figure 5's night
  branch). The two samples differ, not just the wind: on the full set σ_buoy is 0.22–0.30 K, on the buoy-wind
  subset 0.13–0.16 K; σ_MODIS at 0–4 m/s is 0.29 K (full) against 0.34 K (subset); σ_AMSR-E is 0.03–0.06 K
  lower on the subset at 0–2 and 4–10 m/s. The full set reaches 20 m/s (σ_AMSR-E 0.481 K at 14–20 m/s); the
  subset stops at 10.
- **`wind_night_insitu_vs_amsre_same.pdf`** — red on the same 27,035 matchups. The two winds give the same
  curves within about 0.01 K (largest: σ_AMSR-E at 4–6 m/s 0.255 buoy vs 0.243 AMSR-E; σ_MODIS at 2–4 m/s 0.345
  vs 0.353), with bin counts shifted by the buoy's 0.5 m/s lower wind.

So on night-time matchups the wind source changes σ by at most about 0.01 K; the difference from Figure 5 is the
sample (tropical moorings, light winds).

Peter, 2026-12-06: no row-matched files of the buoy wind (it stays a column of the source files).
