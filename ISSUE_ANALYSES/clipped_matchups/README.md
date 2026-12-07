# `clipped_matchups`

**Functions:** `ISSUE_ANALYSES/Matlab/clipped_matchups_distribution.m` (uses `matchup_source`,
`read_matchup_table`); `clipped_hotspots.m` (script, the four-region table). See also `clip_tail_cloud_fraction.m` in `../skewed_AMSR-E_MODIS_differences/`.

**Question (Brahim's review, Peter 2026-11-21, `LOG.md` P1107, Task #77):** where and when are the
7,532 matchups (1.50 %) removed by the iterative 3σ clip of A−M? Not for the paper yet.

Run 2026-11-21 by Claude in MATLAB R2025b, generation `pcmask1c` (502,719 pre-clip, 495,187 kept);
log `run_2026-11-21_clipped_matchups_distribution.txt` (the four-region table at its end is from
`clipped_hotspots.m`); figure
`clipped_matchups_distribution.png`. "z" is the departure of a bin's removed share from 1.50 % in
binomial standard errors.

- **Two hotspots, both MODIS cold, both in boreal summer.** Eastern tropical North Atlantic
  (10–25°N, 35–15°W): 8.5 % removed (701 of 8,275), up to 12.9 % in a 5° cell; 75 % of the removed
  in May–Sep against 46 % of all matchups there; 87 % daytime. Arabian Sea (15–25°N, 55–70°E):
  8.6 % (131 of 1,529), up to 15.6 % in a cell; 71 % in May–Sep against 25 %. In both, the removed
  have median M−B −1.6 and −1.3 °C with A−B +0.2 and +0.3 °C; 80–86 % have MODIS more than 0.8 °C
  below the buoy with AMSR-E within 0.8 °C. Place, season and sign match Saharan and Arabian dust
  over infrared retrievals; dust was not measured here.
- **High latitudes, AMSR-E cold.** South of 50°S, 2.7 % removed; north of 40°N, 3.4 %. There the
  removed have median A−B −0.77 and −0.64 °C with M−B near zero; 59–68 % have AMSR-E the odd one out.
- **The subtropics and the southern tropics are nearly clean:** 0.5 % in each band from 40°S to the
  Equator.
- **Conditions:** the removed share rises with wind (1.0 % at 4–6 m/s to 4.4 % above 16 m/s) and as
  buoy SST falls (1.1 % at 24–28 °C, 4.0 % at 0–4 °C); daytime 1.88 % against night 1.24 %;
  drifting 1.56 % against moored 0.94 %.
- **Sign:** 70 % of the removed have A−M above the mean, overall mostly MODIS cold relative to the buoy.
- **Across the swath:** 1.3 % near column 80, rising to 2.0 % at columns 180–199; asymmetric.
- **Time:** the monthly share (median 1.32 %) peaks every boreal summer at 2.4–3.0 %; no trend
  beyond that. Calendar-year shares 1.0–1.6 %, lowest in 2002 and 2005.
- **Clustering:** by orbit, 16.7 % of the removed are in orbits with three or more removed, against
  1.3–2.9 % if removals were independent of orbit (dispersion 1.53); the largest are 10 of 27 and
  9 of 30 matchups in one orbit: scene-scale events. By buoy, the dispersion is 3.52, but the share of
  removals in buoys with three or more (70.2 %) is inside the independent range (68.5–71.8 %): no
  clustering by buoy separable from geography.
- **Not explained by** AMSR-E proximity confidence (all 4 after the cascade).
