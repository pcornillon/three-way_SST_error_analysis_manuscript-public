# `amsre_sigma_sst_vs_wind`

**Functions:** `ISSUE_ANALYSES/Matlab/sigma_sst_wind_grid.m`, `sigma_amsre_wind_sst_attribution.m`, `plot_sigma_amsre_vs_sst_by_wind.m`, `plot_sigma_sst_wind_map.m`, `plot_sst_wind_class_map.m` (uses `grouped_three_way`) (uses `matchup_source`,
`read_matchup_table`, `three_way_sigma`, `save_figure`).

**Question (Peter, 2026-11-02, `LOG.md` P655):** σ_AMSR-E rises poleward, and §7 attributes the
rise to wind and, modestly, to the cold-water loss of 6.9 GHz sensitivity (Gentemann, Meissner &
Wentz 2010). Wind and SST co-vary, so hold SST fixed and look at the wind dependence (and vice
versa). Gentemann et al. 2010 (Fig. 7) found the 7 GHz error against Reynolds SST rises with wind
only above 20 °C.

## Run (2026-11-02)

`sigma_sst_wind_grid('OutDir', <this folder>)` — `pcmask5` filtered table (2,484,326 rows),
cells of buoy SST [-2 5 10 15 20 25 32] °C × AMSR-E wind [0 3 5 7 9 11 13 20] m/s, three-way
solved per cell, N ≥ 1000; all matchups and night only. Log `run_2026-11-02_grid.txt`, figure
`sigma_sst_wind_grid.pdf`. No bootstrap.

- corr(wind, buoy SST) = −0.25 (night −0.24): the expected sign, but weak.
- **At fixed wind, σ_AMSR-E rises strongly as SST falls**: 7–9 m/s, 0.285 °C (25–32 °C) →
  0.439 °C (−2–5 °C); 3–5 m/s, 0.238 → 0.402. That is about the whole poleward rise of the
  zonal profiles (0.26–0.27 → 0.41–0.43).
- **At fixed SST, the wind dependence is steep in warm water and weak in cold**: 25–32 °C,
  0.238 (3–5 m/s) → 0.321 (11–13); 20–25 °C, 0.277 → 0.458 (13–20); −2–5 °C, 0.402 → 0.461.
  Above ~13 m/s every SST bin converges at ≈ 0.46 °C. Qualitatively the pattern Gentemann et al.
  report (wind dependence mainly above 20 °C), though our cold bins still rise by ~0.06.
- Night only is within ~0.02 of all matchups in every cell: not a day-selection effect.
- σ_AMSR-E is higher at 0–3 m/s than at 3–5 m/s in every SST bin above 10 °C (unexplained).
- σ_MODIS falls with wind in most SST bins and is highest in warm water.

## Bootstrap and the σ_AMSR-E figure (2026-11-02, `LOG.md` P656)

`sigma_sst_wind_grid('OutDir', <this folder>, 'NBoot', 200)` — same grid, plus 200 bootstrap
resamples per all-matchup cell. Log `run_2026-11-02_bootstrap.txt`; σ values identical to the
first run. New figure `sigma_amsre_sst_wind.pdf`: σ_AMSR-E (a) against mean cell wind, one line per
SST bin, and (b) against mean cell buoy SST, one line per wind bin; bars ±2 SD. Peter asked for it
here, not in the manuscript.

- Bootstrap SD of σ_AMSR-E is ≤ 0.006 °C in every cell but one (20–25 °C × 13–20 m/s,
  N = 1,666: 0.011). The ~0.15 °C warm-to-cold contrast at fixed wind is 25+ SD.

## One picture: σ_AMSR-E as a 2-D image (2026-11-02, `LOG.md` P657)

`plot_sigma_sst_wind_map('OutDir', <this folder>)` — the same table on 2 °C × 1 m/s bins, one
three-way σ_AMSR-E per bin (no median: there is one σ per bin, not one per matchup), N ≥ 200
(D81); 239 bins hold 2,478,283 of 2,483,346 matchups. Log `run_2026-11-02_map.txt`, figure
`sigma_amsre_sst_wind_map.pdf`. The colour bands run mostly diagonally: σ_AMSR-E rises down
(colder) at any wind, and rises right (windier) mainly in the upper (warm) half.

## Into the manuscript; MODIS beside it (2026-11-02, `LOG.md` P658)

- The one-panel map, drawn without its title (`'Title', false`), is `fig:sst_wind`
  (`LATEX/figures/sigma_sst_wind_map.pdf`) in §7; the interpretation is in §8 (D82).
- `plot_sigma_sst_wind_map('OutDir', <this folder>, 'Instruments', [1 2])` →
  `sigma_sst_wind_map_amsre_modis.pdf`: σ_MODIS on the same bins is set mainly by SST — highest
  (≈ 0.35–0.40 °C) above ≈ 28 °C, lowest (≈ 0.20 °C) between ≈ 5 and 20 °C — with only a weak
  fall with wind (values read off the colour scale, not printed). Log `run_2026-11-02_map_pair.txt`. Not in the manuscript.
- **Correction to the first section above.** Gentemann et al.'s 0.20 → 0.28 °C is for an assumed
  0.1 K of noise, so it is the *ratio*, 1.4 (warm water to −1 °C), that compares with ours, not
  the 0.08 °C difference. Ours is 1.5–1.7 at fixed wind (above 25 °C vs below 5 °C). The
  sensitivity loss can therefore carry a substantial part of the cold-water rise, not the small
  part claimed in P655.

## Two panels in the manuscript, three-panel test (2026-11-02, `LOG.md` P659)

- `fig:sst_wind` is now AMSR-E + MODIS, colour range 0.15–0.5 °C (Peter):
  `plot_sigma_sst_wind_map('Instruments', [1 2], 'CLim', [0.15 0.5])` →
  `sigma_sst_wind_map_amsre_modis.pdf`, copied to `LATEX/figures/sigma_sst_wind_map.pdf`.
- Test only: `'Instruments', [1 2 3]` → `sigma_sst_wind_map_amsre_modis_buoy.pdf`. σ_buoy is
  lowest (≈ 0.15–0.20 °C) in water above ≈ 25 °C and higher (≈ 0.25–0.35 °C) below ≈ 20 °C, with
  little wind dependence; noisier than the satellite panels, with isolated high bins at the
  edges of the populated area (values read off the colour scale). Log `run_2026-11-02_map_clim015.txt`.
- Day and night latitude within the wind bins of `fig:wind_matched` (pcmask5, both branches
  ≥ 6 m/s; run inline, 2026-11-02): mean |lat| day vs night 21.6/21.5, 24.1/24.2, 34.9/35.0,
  43.9/43.5, 47.7/47.1°; mean signed lat day 3.9, 2.8, −0.7, −8.6, −9.8 vs night −0.6, −4.0,
  −12.5, −19.8, −21.4°. Re-running `plot_wind_matched_day_night('Generation','pcmask5')` gives
  day − night σ_AMSR-E of +0.006, +0.001, −0.001, +0.008, −0.006 °C (6–8 … 14–20 m/s), which
  replace the stale 60°S–10°S "−0.03 to +0.01" in the Discussion.

## What sets σ_buoy? (2026-11-02, `LOG.md` P660)

`sigma_buoy_sources('OutDir', <this folder>)` (`ISSUE_ANALYSES/Matlab/sigma_buoy_sources.m`), log
`run_2026-11-02_buoy_sources.txt`, figure `sigma_buoy_sources.pdf`. Peter's candidates: (a)
three-way artefacts of the satellite retrievals, (b) the point-vs-footprint mismatch
(representativeness), (c) atmospheric error. Representativeness proxy: SD of the nine L2eqa MODIS
cell means of the 3 × 3 neighbourhood (~30 km).

- **Platform.** Moored (code 3, 288,115 matchups, all ≥ ~20 °C): σ_buoy 0.116 °C. Drifting
  (code 2, 2,196,211): 0.244 °C. The moored buoys sit in warm water, so part of the low warm-water
  σ_buoy in `fig:sst_wind` is the platform mix; drifters alone (panel a) still show it.
- **Representativeness dominates.** Over deciles of the 3 × 3 spread (0.005 → 4.3 °C) σ_buoy rises
  monotonically from 0.148 to 0.419 °C, while σ_AMSR-E barely moves (0.313–0.339) and σ_MODIS
  rises less (0.235 → 0.328). Panel (c): within any SST row σ_buoy rises with the spread; at fixed
  spread the SST dependence is weak. The SST pattern of σ_buoy is therefore mostly where
  spatially variable water is: little of it in the warm, uniform tropics, much of it in the
  10–20 °C frontal water.
- (c) enters σ_buoy only through a shared AMSR-E–MODIS error, `σ̂_B² = σ_B² + c_AM`; it cannot be
  separated from σ_δ² with three systems (§7, "Three quantities"). The low warm-water σ_buoy at low
  spread (≈ 0.15 °C) leaves little room for a large tropical `c_AM`.

## 2 m/s wind bins (2026-11-04, `LOG.md` P703)

Peter: the 1 m/s wind bins are arbitrary; try 2 m/s (SST was already 2 °C).
`plot_sigma_sst_wind_map('Instruments', [1 2 3], 'CLim', [0.15 0.5], 'Title', false, 'Size', [1150 400], 'FontSize', 18, 'WindEdges', 0:2:20, 'OutDir', <this folder>/wind2)`
→ `wind2/sigma_sst_wind_map_amsre_modis_buoy.pdf`, copied to `LATEX/figures/sigma_sst_wind_map.pdf`
(`fig:sst_wind`). 130 bins with N ≥ 200 hold 2,481,093 of 2,483,346 matchups. Log
`run_2026-11-04_map_wind2.txt`. The §6.5 text still quotes the older pooled classes (3–5, 7–9,
11–13 m/s), which do not align with the new 0–2, 2–4, … edges; it is held until Peter settles the
binning.

## §6.5 text on the 2 m/s bins (2026-11-04, `LOG.md` P704)

Values for the cells quoted in the text, with 1,000-resample bootstrap SDs, are in
`run_2026-11-04_wind2_cells.txt` (inline MATLAB, `pcmask5` filtered table, no per-cell clip, as the
figure). Largest SD among quoted cells 0.0071 °C (SST 2–4 °C, wind 2–4 m/s). On these cells the
cold-water row (2–4 °C) shows no consistent rise with wind (0.42–0.45 °C, 2–14 m/s), where the old
pooled < 5 °C class gave 0.40 → 0.46 °C.

## Zigzag in the 14–16 m/s column (2026-11-04, `LOG.md` P705)

Peter: σ_AMSR-E alternates up/down from one SST cell to the next at 14–16 m/s. Inline test
(script text in the session log; output `run_2026-11-04_zigzag.txt`): wind columns 12–14, 14–16,
16–18 m/s, SST edges at even degrees and shifted by 1 °C, with a matchup bootstrap and an
orbit-clustered bootstrap (resampling whole orbits), 300 resamples each.

- On even edges the 14–16 m/s column reads 0.410, 0.526, 0.455, 0.511, 0.468, 0.508, 0.466, 0.500,
  0.472, 0.462 °C (20–22 down to 2–4 °C). With edges shifted by 1 °C the alternation disappears
  (0.459, 0.537, 0.474, 0.470, 0.491, 0.488, 0.490, 0.497, 0.452, 0.459). It is sampling noise,
  not a property of SST.
- The orbit-clustered bootstrap SD is 2–2.5× the matchup bootstrap SD (14–16 m/s cells:
  0.021–0.037 vs 0.008–0.017 °C), because matchups in one orbit share weather and are not
  independent. The ±0.02–0.03 °C zigzag is the size of the clustered SD.

## Odd-degree SST edges (2026-11-04, `LOG.md` P706)

Peter: SST bands −1–1, 1–3, 3–5 …, wind 0–2, 2–4 … m/s. `plot_sigma_sst_wind_map(..., 'WindEdges', 0:2:20,
'SSTEdges', -1:2:33, 'OutDir', <this folder>/wind2_sstodd)` → `LATEX/figures/sigma_sst_wind_map.pdf`.
130 bins with N ≥ 200 hold 2,481,304 matchups. Values and orbit-clustered bootstrap SDs
(`cluster_bootstrap_sigma`, Task #63) of the cells quoted in §6.5 are in
`run_2026-11-04_map_sstodd.txt`; single cold-water cells (1–5 °C) have orbit SDs of 0.010–0.041 °C.

## Where the SST × wind classes are (2026-11-09, `LOG.md` P816)

`plot_sst_wind_class_map()` plots, at the buoy position, the `pcmask1c` post-clip matchups
(495,187) in three buoy-SST × AMSR-E-wind classes, bounds strict. Run by Claude in MATLAB R2025b;
log `run_2026-11-09_sst_wind_class_map.txt`.

| Class (°C, m/s) | Colour | N |
|---|---|---:|
| SST > 5, ws < 10 | red | 449,097 |
| 10 < SST < 15, ws < 3 | black | 1,544 |
| 15 < SST < 20, 5 < ws < 15 | cyan | 41,328 |

`sst_wind_class_map.png` is as Peter specified. The red class there holds 91 % of the matchups
and contains all of the black class and the cyan matchups with ws < 10, so black and cyan are drawn
over it. `sst_wind_class_map_sstlt5.png` is the same with red as SST < 5 (N = 6,425), in case
"> 5" was meant as "< 5".

**Corrected classes (Peter, P817: the P816 prompt was mistyped).** All three at AMSR-E wind < 4 m/s,
markers 3 pt; `sst_wind_class_map_lowwind.png`, log `run_2026-11-09_sst_wind_class_map_lowwind.txt`.
The two P816 maps above are superseded.

| Class (°C, m/s) | Colour | N |
|---|---|---:|
| SST > 25, ws < 4 | red | 34,916 |
| 10 < SST < 14, ws < 4 | black | 1,932 |
| SST < 10, ws < 4 | cyan | 2,758 |

## The cold, high-wind corner of panel (c) (2026-11-10, `LOG.md` P859)

Peter: in `fig:sst_wind`c the region wind > 10 m/s, SST < 10 °C, and the lone bin on the bottom
row, look odd. Scripts `cold_highwind_bins.m` and `sigma_by_sst_row_wind.m`
(`ISSUE_ANALYSES/Matlab/`), outputs `run_2026-11-10_cold_highwind_bins.txt` and
`run_2026-11-10_sigma_by_sst_row_wind.txt`; `pcmask1c`, run by Claude in R2025b.

- **The lone bottom bin** (SST −1–1 °C, wind 10–12 m/s) is the only bin of its row with N ≥ 200
  (N = 205; its neighbours have 188, 169 and 105). 128 distinct buoys, the largest 2.4 %, all
  drifters; 94 % Southern Hemisphere, median 56.5°S; spread over every year and month. `σ_buoy`
  0.187 °C, 0.193 without its largest buoy. A display effect of the N ≥ 200 floor, not a data fault.
- **The cold, high-wind corner is real.** In every row below 9 °C `σ_buoy` falls with wind, e.g.
  1–3 °C: 0.382 (2–4 m/s) → 0.222 (10–12); 3–5 °C: 0.365 → 0.248. No bin is dominated by one buoy:
  removing the largest moves `σ_buoy` by ≤ 0.007 °C.
- **Fixed SST vs pooled.** Drifters only, wind 4–6 → 10–12 m/s in 4 °C rows: `σ_buoy` falls in
  every row below 15 °C (−1–3: 0.324 → 0.215) and rises in every row above 19 °C (27–31: 0.165 →
  0.223). The median buoy SST of the drifter matchups drops from about 25 °C below 10 m/s to
  18.5, 11.2 and 8.7 °C at 10–12, 12–14 and 14–20 m/s. The pooled rise of `σ_buoy` with wind
  (Figure 5) is therefore largely a shift of the high-wind matchups into cold water, where
  `σ_buoy` is higher than in the tropics.

## Does `σ_AMSR-E` rise with wind "only in warm water"? (2026-11-10, `LOG.md` P861)

`fig9a_rows.m`, output `run_2026-11-10_fig9a_rows.txt` (the manuscript grid recomputed on `pcmask1c`).
Rise of `σ_AMSR-E` from 4–6 m/s to 10–12 m/s: +0.05 to +0.08 °C in every 2 °C row from 13 to
29 °C; +0.01 to +0.035 °C from 5 to 13 °C; about zero at 3–5 °C. To the last populated bin
(12–16 m/s) the 7–13 °C rows also rise by 0.06–0.09 °C, but only in their last one or two (sparse)
bins. §7.5's "rises steeply with wind speed only in warm water" is too strong: the rise is steepest
between about 15 and 25 °C, smaller in cool water, and absent only below about 5 °C.

## σ_AMSR-E on the SST × wind grid, drawn both ways (2026-12-06, `LOG.md` P1191–P1194)

Prompted by Gentemann's comment on the abstract ("that wind also increases poleward and adds error of its own"). `plot_sigma_amsre_vs_sst_by_wind()` on the `pcmask1c` headline set (495,187), bins of
2 °C buoy SST × 2 m/s AMSR-E wind, N ≥ 200, ±1 whole-orbit bootstrap SD (200 resamples; median
0.008 K, largest 0.029 K); figure `sigma_amsre_vs_sst_by_wind.pdf`. (a) against wind, one line per
SST bin; (b) against SST, one line per wind bin. SST is the buoy's: binning on AMSR-E SST would
sort by AMSR-E's own error. The same grid as an image (wind across, SST up, σ printed in each
cell; P1194): `sigma_amsre_sst_wind_image.pdf`. A first version (P1192) had buoy wind in place of (a); Peter replaced it
(P1193): buoy winds exist only in water of 21 °C or warmer, where σ_AMSR-E also rose toward colder
water at fixed wind (4–6 m/s: 0.225 K at 29–31 °C, 0.317 K at 21–23 °C).

- At fixed wind, σ_AMSR-E rises from about 0.22–0.30 K above 27 °C to about 0.41–0.47 K below
  9 °C, flattening below about 9 °C.
- At fixed SST it rises with wind above 4–6 m/s in water warmer than about 12 °C, and changes
  little in colder water; below 4 m/s it falls slightly with wind in warm water.

## How much of the equator-to-pole rise is wind and how much SST (2026-12-06, `LOG.md` P1198)

Peter: from Figure 6a (`fig:sst_wind`a), at the mean wind and SST of the Equator and of the high
latitudes, estimate the rise of σ_AMSR-E due to wind and due to SST, and compare with the actual change.
`sigma_amsre_wind_sst_attribution()`, `pcmask1c` headline set; log
`run_2026-12-06_wind_sst_attribution.txt`. The grid (2 °C buoy SST × 2 m/s AMSR-E wind, N ≥ 200) is
interpolated linearly between bin centres; each part is the change along one variable, averaged over
the equatorial and the polar value of the other, so the two parts sum to the grid's own change.

| | \|lat\| < 10° vs ≥ 50° | 15°S–25°N vs \|lat\| ≥ 40° |
|---|---|---|
| mean AMSR-E wind, equatorial → polar | 6.78 → 8.60 m/s | 6.85 → 8.37 m/s |
| mean buoy SST, equatorial → polar | 27.4 → 6.6 °C | 27.1 → 10.4 °C |
| actual σ_AMSR-E, solved per region | 0.268 → 0.420 K (+0.152) | 0.271 → 0.423 K (+0.151) |
| wind part | +0.017 K (10 %) | +0.007 K (5 %) |
| SST part | +0.153 K (90 %) | +0.143 K (95 %) |
| parts summed / actual change | 1.12 | 0.99 |

The wind part is small because the mean wind differs by under 2 m/s between the regions, and because
σ_AMSR-E depends little on wind in cold water. Means stand in for the regional distributions of wind
and SST, so the split is approximate; no bootstrap.


## Does σ_AMSR-E rise with wind in the coldest water? (2026-12-06, `LOG.md` P1201)

Weighted linear fit of σ_AMSR-E against wind in each 2 °C SST row of the grid, weights 1/err² from the
whole-orbit bootstrap (200 resamples), SE inflated by the reduced χ² when above 1; scratch script, output
`run_2026-12-06_wind_slope_by_sst_row.txt`. The slope is +0.004 to +0.010 K per m/s, 2–5 SE from zero, in every
row from 5–7 °C to 27–29 °C; in 3–5 °C (+0.0009 ± 0.0016) and 1–3 °C (+0.0037 ± 0.0032), and in the warmest
row, 29–31 °C (+0.0014 ± 0.0039, low-wind dip), it is not distinguishable from zero. A straight line
understates the rise above 4–6 m/s in warm water, where σ has its minimum.
