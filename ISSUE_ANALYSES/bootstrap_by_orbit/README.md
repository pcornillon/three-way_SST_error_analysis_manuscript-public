# bootstrap_by_orbit

**Functions used:** `cluster_bootstrap_sigma.m` (new), `group_bootstrap_halfwidth.m` (optional
cluster argument), `plot_spatial_sigma.m`, `plot_hovmoller.m`, `zonal_sigma_by_season.m`,
`plot_wind_matched_day_night.m`, `thin_matchups_by_distance.m`, `buoy_repeats_in_orbit.m` — all in `ISSUE_ANALYSES/Matlab/`.

Task #63 (opened 2026-11-04, `LOG.md` P706). Every bootstrap in the paper resampled matchups
one at a time. Matchups in one orbit share weather and are not independent, so that
understates the sampling SD: in the 12–18 m/s cells of `fig:sst_wind` the orbit-clustered SD
was 2–2.5× the matchup SD (`../amsre_sigma_sst_vs_wind/run_2026-11-04_zigzag.txt`). From here
on every bootstrap resamples whole orbits (`orbit_number`), keeping all of an orbit's matchups
together.

`cluster_bootstrap_sigma` reduces each cluster to its count and the sums of d and d² of the
three pairwise differences, so a resample is a weighted sum of cluster moments; with one
cluster per row it reproduces the matchup bootstrap. Checked on the SST 14–16 °C × wind
14–16 m/s cell: 0.0284 °C against 0.0272 from the brute-force orbit resampling of the zigzag
test (different random draws, 300 vs 1,000 resamples).

## Runs

- `run_2026-11-04_regen.txt` — `zonal_sigma_by_season('pcmask', <this folder>, 200, [-70 -60 -50
  -40:5:40 50 60 70 80], 'var', 200, 1000)` (rewrites `pcmask/zonal_sigma_var.mat`; the
  matchup-bootstrap version is kept in the session scratchpad), then `plot_spatial_sigma` and
  `plot_hovmoller(..., 'Zonal', …)` on `pcmask5`, both now orbit-clustered by default
  (`'Cluster', true`).
- `run_2026-11-04_global_wind.txt` — global, day and night σ: orbit vs matchup SD and 95 %
  interval width; then `plot_wind_matched_day_night('Generation','pcmask5')`.

## Results (2026-11-04)

- **Global** (`run_2026-11-04_global_wind.txt`, 1,000 resamples, 45,642 orbits): orbit SD 0.00059 /
  0.00065 / 0.00075 °C (A / M / B), 95 % widths 0.0024 / 0.0025 / 0.0029; matchup SD 0.00020 /
  0.00023 / 0.00027, widths 0.0008–0.0010. Ratio ≈ 2.8–3.0. Day and night: orbit SD 0.0009–0.0012 and
  0.0008–0.0009 °C.
- **3° map cells** (`run_2026-11-04_map_check.txt`, 300 random cells, 500 resamples): median 95 %
  half-width of σ_AMSR-E 0.019 °C by matchup, 0.046 °C by orbit; median ratio 2.3–2.4 for all three.
  A cell holds a median 5.5 matchups per orbit (3.5–11), i.e. a buoy contributes several
  near-simultaneous matchups to one pass.
- **Red triangles** (±0.05 °C rule unchanged): map 1,502 / 1,659 / 1,685 of 2,596 cells (was 42 / 275
  / 177); Hovmöller 792 / 976 / 1,092 of 2,012 bins (was 26 / 200 / 112). Figures in this folder;
  **not installed** pending Peter's call on the rule.
- **Latitude-band profiles**: all-month band SD 0.0015–0.019 °C; 70°S–60°S SON ±2 SD 0.105 / 0.160 /
  0.078 °C (was 0.044 / 0.049 / 0.035).
- **Wind figure**: σ values unchanged; error bars now orbit SDs. Installed as
  `LATEX/figures/wind_matched_day_night.pdf`.

## Test: 5° map cells (2026-11-04, `LOG.md` P708)

`plot_spatial_sigma('Generation','pcmask5','Cell',5,'OutDir',<this folder>/test_5deg)`, orbit
bootstrap, ±0.05 °C rule, N ≥ 200. 1,195 cells hold 2,469,637 of 2,484,326 matchups; flagged
397 / 545 / 479 (A / M / B), 33 / 46 / 40 %, against 58 / 64 / 65 % of the 3° cells. Flags sit
poleward of ~35° and along coasts. Not installed. Log `run_2026-11-04_map5deg.txt`.

## Test: flag N < 500 instead (2026-11-04, `LOG.md` P709)

Peter: flag cells with fewer than 500 matchups. New `plot_spatial_sigma` option `'FlagN'` (0 = off).
`test_N500_3deg/` and `test_N500_5deg/`; logs `run_2026-11-04_N500_*deg.txt`.

- 3°: 1,024 of 2,596 cells flagged (39 %). Against the orbit half-width rule (A / M / B): both 976 /
  967 / 978; half-width only 526 / 692 / 707; N only 48 / 57 / 46.
- 5°: 178 of 1,195 (15 %). Both 175 / 166 / 171; half-width only 222 / 379 / 308; N only 3 / 12 / 7.

The N rule misses many cells with N ≥ 500 whose orbit-bootstrap 95 % half-width still exceeds 0.05 °C.

## Test: one matchup per satellite cell (2026-11-04, `LOG.md` P712)

Keep, for each orbit × L2eqa cell, the buoy report nearest in time (median |Δt| 0.48 h).
No re-clip. Log `run_2026-11-04_dedupe.txt`.

- 2,484,326 → 706,398 rows. σ (A / M / B): 0.321 / 0.269 / 0.232 → 0.320 / 0.268 / 0.239 °C.
- Orbit-bootstrap SD **unchanged** (0.0006 / 0.0006 / 0.0008 °C): the repeated rows carried almost no
  extra information. Matchup-bootstrap SD rises to 0.0004–0.0005, still ~1.5× below the orbit SD
  (neighbouring cells of one pass remain correlated).
- Cells with N ≥ 200: 3° map 2,596 → 1,178; 5° map 1,195 → 911; Fig. 9 bins 130 → 114. Smallest
  latitude band 3,823 → 904.

## Test: thin each orbit to a minimum separation (2026-11-05, `LOG.md` P722)

Peter: would requiring matchups to be ≥ 200 km apart lose too much data? `thin_matchups_by_distance.m`
(new) thins the `pcmask1` table (706,326) within each orbit, greedily in latitude order, either
globally or separately within each orbit × bin. Log `run_2026-11-05_thin_distance.txt`.

- Matchups per orbit: median 14, mean 15.5. Distance to the nearest other matchup of the same orbit:
  median 11 km (about one L2eqa cell), p90 998 km; 59.9 % have one within 100 km, 66.0 % within 200 km.
- Kept: 66.5 % (100 km) and 61.2 % (200 km) globally; 62.5–66.9 % per bin at 200 km.
- σ (A / M / B), global thinning: all 0.3197 / 0.2680 / 0.2391; 100 km 0.3182 / 0.2711 / 0.2329;
  200 km 0.3186 / 0.2720 / 0.2330 °C.
- Bootstrap SD (A / M / B): orbit 0.0006 / 0.0006 / 0.0008 (all) → 0.0005 / 0.0006 / 0.0007 (200 km);
  matchup 0.0004 / 0.0004 / 0.0005 → 0.0005 / 0.0006 / 0.0007. After 200 km thinning the two agree.
- Bins with N ≥ 200 (N ≥ 500), all → per-bin 200 km: 5° map 911 (493) → 714 (297); Hovmöller 757 (567)
  → 663 (421); band × season 90 (87) → 90 (84); SST × wind 114 (93) → 106 (84).

## Test: are the ~10 km neighbours the same drifter? (2026-11-05, `LOG.md` P723)

`buoy_repeats_in_orbit.m` (new). No buoy identifier exists, so two matchups of one orbit are
linked as one buoy when they share a platform type, their report times differ by ≥ 0.1 h, and the
buoy positions are within speed × Δt + 2 km. Log `run_2026-11-05_buoy_repeats.txt`.

- Same-type pairs with buoys < 5 km apart: 151,004 at distinct report times against 2,008
  simultaneous (necessarily different buoys); the overall distinct/simultaneous ratio is 7.6, so
  different buoys would account for ~15,000 of the 151,004.
- Linked pairs (1 m/s rule): 199,631; implied drift speed median 0.54 m/s (p10 0.23, p90 1.11);
  buoy separation median 3.3 km; L2eqa cell separation median 10.1 km (adjacent cells). Estimated
  different-buoy links ~11 % (2 m/s rule: ~13 %).
- One matchup per buoy per orbit (report nearest the overpass): 525,043 kept (74.3 %) at 1 m/s,
  505,154 (71.5 %) at 2 m/s. σ (A / M / B) 0.3184 / 0.2714 / 0.2352 and 0.3181 / 0.2713 / 0.2331 °C,
  against 0.3197 / 0.2680 / 0.2391. Orbit-bootstrap SD unchanged (0.0006 / 0.0006 / 0.0007–0.0008).
- Bins N ≥ 200 (N ≥ 500), 1 m/s: map 770 (351), Hovmöller 696 (480), band × season 90 (85),
  SST × wind 109 (85).

## Neighbours within an orbit after one per buoy per orbit (2026-11-05, `LOG.md` P732)

`within_orbit_neighbour_distance.m` on the `pcmask1b` post-clip table
(`run_2026-11-05_nn_pcmask1b.txt`): 524,662 matchups in 45,641 orbits, median 10 per orbit.
Distance to the nearest other matchup of the same orbit: p10 15 km, median 336 km, p90 1,955 km;
12.2 % have one within 25 km, 14.5 % within 50, 20.2 % within 100, 33.0 % within 200. Pairs
within 25 / 100 / 200 km: 34,471 / 66,918 / 131,809. Some of the closest pairs are the same
drifter that the D87 track rule missed (`../buoy_id_iquam/`). Before the buoy filter (`pcmask1`)
59.9 % had a neighbour within 100 km.
