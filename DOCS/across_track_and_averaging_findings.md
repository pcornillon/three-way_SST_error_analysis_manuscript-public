# Across-track structure, averaging, and regional dependence of the MODIS error

**For the proposed 1 km MODIS three-way paper (D61, D62).** These are the diagnostics run on
2026-10-09 and 2026-10-11, in session `edc1aecf` of `three-way_SST_error_analysis_manuscript`,
started 2026-10-09 20:20 EDT. They extend `DOCS/one_km_modis_findings.md`; read that first for
the notation, and especially its §3, which this file relies on. None of these figures is in the
AMSR-E manuscript.

**Every number here comes from a recorded run.** Its run log is named in the section, and §8
lists the scripts. These are the `_lonfix` matchups. `DOCS/one_km_modis_findings.md` used
`matchups_v2`, so some of its numbers differ from these: the samples differ.

## 1. Data and conventions

- **Matchups.** The filtered `_lonfix` table (D63, D66): Sep 2002 – Aug 2011, N = 2,948,911,
  cascade plus the iterative 3σ clip. **The clip was applied to the convolved A − M.** Swapping
  in another MODIS field below keeps the same matchups and does not re-clip them.
- **Three MODIS fields**, each with the same Donlon cool-skin correction
  (`dT = −0.14 − 0.30 exp(−w/3.7)`, with `w` = `l2eqa_amsre_wind_speed`):

  | Name here | Column | What it is |
  |---|---|---|
  | convolved | `conv_modis_sst_cs` | MODIS convolved onto the AMSR-E footprint, ~50 km (the manuscript's *M*) |
  | L2eqa, `M_10` | `l2eqa_modis_sst` | average of the 1 km pixels in a 10 km L2eqa cell (D6): about 8 × 10 pixels near nadir and about 2.5 across-track at the swath edges |
  | 1 km, `M_1` | `regridded_sst_center` | the 1 km MR2019 pixel nearest the buoy (D58); median distance 0.60 km, p90 3.30 km |

- **Across-track position.** 8-pixel L2eqa column bins, measured from nadir (`l2eqa_col` 115.5).
  The matchups span about ±80 pixels. "Positive" means higher `l2eqa_col`; **I have not checked
  whether that is the geographic right-hand side of the swath.** A bin is drawn only if it holds
  at least 500 matchups.
- **Bias.** A latitude-adjusted across-track profile `b(x)`, from the two-way additive fit
  `d_ij ≈ a_i + s_j` (column term plus along-track term), shown with zero mean. A buoy's error
  cannot depend on its position in the satellite swath. So the across-track shape of A − B is
  AMSR-E's, and that of M − B is MODIS's, each up to a constant. There is no buoy-only bias.
- **σ per column.** The three-way σ and the pairwise sd are computed from raw per-column variances,
  with no latitude adjustment.
- **Regions.** R1–R6 from `define_sigma_regions.m` on the `_lonfix` orbit-position caches (D64).
  They are orbit-position boxes, not latitude–longitude polygons:

  | Region | Branch | Latitudes |
  |---|---|---|
  | R1 | night | southern |
  | R2 | night | tropical |
  | R3 | day and night | northern |
  | R4 | day | tropical |
  | R5 | day | southern, left half-swath |
  | R6 | day | southern, right half-swath |

## 2. Pooled three-way σ by MODIS field

Run logs: `run_2026-10-11_instrument_profiles_l2eqa.txt` and `…_1km.txt`. The convolved row is the
manuscript headline (D66).

| MODIS field | `σ_AMSR-E` | `σ_MODIS` | `σ_buoy` | sd(M − B) |
|---|---|---|---|---|
| convolved | 0.370 | 0.270 | 0.243 | not computed in these runs |
| L2eqa | 0.3980 | 0.3002 | 0.1939 | 0.3574 |
| 1 km | 0.4059 | 0.3399 | 0.1767 | 0.3831 |

The L2eqa and 1 km values agree on average: L2eqa − convolved is +0.008 °C (sd 0.190), and
1 km − convolved is −0.004 °C (sd 0.259).

**Going finer moves variance from `σ_buoy` to `σ_AMSR-E`. It does not make MODIS and the buoys
agree better.** sd(M − B) rises from L2eqa to 1 km while `σ_buoy` falls. This is the mechanism of
`one_km_modis_findings.md` §3: the scale-mismatch band moves from the buoy's σ̂ to AMSR-E's, and
the inversion subtracts a larger `V_AM`. **None of these σ̂ is a pure instrument error.**

## 3. Across-track bias

Figures: `across_track_instrument_profiles_l2eqa`, `…_1km`, and `across_track_regions_{amsre,modis,buoy}[_1km]`.

- **AMSR-E (A − B) has a daytime, one-sided bias.**
  - Day: from about −0.09 °C on the negative side to +0.13 °C near +40 px (read from the figure).
  - Night: flat, within ±0.02 °C.
  - **By region it is almost entirely R6**, where the A − B profile spans 0.39 °C. R4 has a
    monotonic tilt of about ±0.08 °C. R5, the other half of the same southern daytime band, shows
    no hump. So the feature follows scan position, not latitude.
  - It recurs every study year.
  - It is an AMSR-E feature, not a MODIS one: it looks the same whichever MODIS field is used.
- **MODIS (M − B) has a W-shaped, symmetric bias of about ±0.03 °C**, the same day and night, in
  every region, every year, and for both L2eqa and 1 km MODIS.

## 4. Across-track σ

- **`σ_MODIS` is U-shaped** and symmetric about nadir, in every region, for every MODIS field:

  | MODIS field | Near nadir | Swath edges (±80 px) |
  |---|---|---|
  | L2eqa | 0.26 °C | 0.37–0.40 °C |
  | 1 km | 0.31 °C | 0.40–0.43 °C |

  - sd(M − B) has the same U: near nadir 0.32 °C (L2eqa) and 0.35 °C (1 km), rising to
    0.43–0.45 °C (L2eqa) and 0.45–0.48 °C (1 km) at the edges.
  - The U is deepest in the tropical regions R2 and R4. There, sd(1 km M − B) runs from about
    0.37 °C near nadir to about 0.51 °C at the edges.
- **`σ_AMSR-E`** has a daytime peak of about 0.49 °C at about +30 px (L2eqa run). It reaches
  0.57 °C in R6. At night it is flat.
- **`σ_buoy`** is flat across the swath within each region.
- **Removing the bias barely changes any σ.** Here "removing the bias" means subtracting each
  matchup's two-way fitted bias `a(x) + s(row)`; `a(x)` alone is constant within a column and
  would change nothing. Pooled values, raw → bias removed:

  | MODIS field | `σ_AMSR-E` | `σ_MODIS` | `σ_buoy` | sd(M − B) |
  |---|---|---|---|---|
  | L2eqa | 0.3980 → 0.3909 | 0.3002 → 0.2959 | 0.1939 → 0.1925 | 0.3574 → 0.3530 |
  | 1 km | 0.4059 → 0.3990 | 0.3399 → 0.3360 | 0.1767 → 0.1752 | 0.3831 → 0.3789 |

  - The largest drop is `σ_AMSR-E` in R6, 0.5476 → 0.5258 °C (L2eqa).
  - All the across-track shapes survive. **So the MODIS U and the AMSR-E R6 hump are spread, not
    bias variation counted as spread.**

## 5. What averaging 1 km pixels onto 10 km removes

Peter's question (2026-10-11): about 80 pixels are averaged near nadir, so why is L2eqa
`σ_MODIS` only about 0.04 °C below the 1 km value? Script `l2eqa_vs_1km_modis.m`, run log
`run_2026-10-11_l2eqa_vs_1km.txt`. Values per 8-px column bin, near nadir (|x| ≤ 16 px):

| Quantity | Near nadir | Note |
|---|---|---|
| `σ_MODIS`, 1 km vs L2eqa | 0.305–0.309 vs 0.262–0.265 °C | three-way σ̂ |
| sd(M_1 − B) vs sd(M_10 − B) | 0.348–0.352 vs 0.322–0.327 °C | |
| sd(M_1 − M_10) | 0.18–0.19 °C | same matchups |
| rms sd of the 81 pixels in the 9×9 1 km block | 0.17–0.21 °C | 2005 raw rows with a complete block, not restricted to the filtered set |

**Bounds on the pixel-independent 1 km noise near nadir:**

```
lower:  sqrt( sd(M_1 − B)² − sd(M_10 − B)² )  ≈ 0.14 °C   (at x = 0: 0.3506² − 0.3221²)
upper:  rms within-9×9 sd                      ≈ 0.17–0.21 °C
```

- **Why the lower bound is a bound:** going from 1 km to 10 km also adds point-to-cell mismatch
  with the buoy, which offsets part of the noise reduction.
- **Why the upper bound is a bound:** the within-block spread also contains real SST structure
  smaller than 9 km.
- `one_km_modis_findings.md` §2 got 0.099 °C pooled on `matchups_v2`, with its own clip, by the
  lower-bound method. The samples differ, so the two numbers are not a contradiction. The
  difference has not been reconciled.

**What follows from the bounds:**

- **The averaging works, and the pixel noise is small.** Averaging about 80 pixels would bring
  white noise of 0.14–0.21 °C down to about 0.02 °C or less. Near nadir, about 0.32 °C of
  sd(M_10 − B) is left. That residual is error coherent over at least 10 km, plus buoy error, plus
  point-to-cell mismatch.
- **The noise removed is about the same across the swath.** The `σ̂_M²` difference corresponds to
  0.15–0.18 °C in every bin, because even the ~12 pixels of an edge cell average out ~92 % of white
  variance (~99 % for 80 pixels). **The U shape of `σ_MODIS` is therefore in the coherent part, not
  in pixel noise.**
- **Correction to an earlier reading.** In session `edc1aecf` on 2026-10-11 (prompt P8) I treated
  the whole `σ̂_M` difference (≈ 0.16 °C) as noise removed. From that I said ~73 % of the 1 km error
  variance is coherent at ≥ 10 km. That over-reads it: by `one_km_modis_findings.md` §3, the
  `σ̂_M` difference between scales also contains moved mismatch terms. Use the bounds above, not the
  73 %.

## 6. Regional dependence near nadir

Script `region_nadir_1km_modis.m`, run log `run_2026-10-11_region_nadir_1km.txt`, figure
`region_nadir_1km_modis`.
- **Sample:** near nadir means |`l2eqa_col` − 115.5| ≤ 20. That is 867,533 matchups, of which
  867,085 were joined to their raw 9×9 block.
- **The "cell" is a 9×9 stand-in.** The 9×9 block of 1 km `regridded_sst` centred on the buoy's
  pixel stands in for the L2eqa cell nearest the buoy; cell membership is not stored.
- **Per-region σ is an rms:** blocks need at least 41 of 81 valid pixels, and each region's value
  is the rms of the per-block σ.

| Region | mean buoy SST | sd(M_1 − B) | block σ (≥ 41 valid) | block σ (complete) |
|---|---|---|---|---|
| R1 | 14.66 | 0.299 | 0.158 | 0.152 |
| R5 | 14.15 | 0.294 | 0.141 | 0.134 |
| R6 | 16.52 | 0.300 | 0.144 | 0.138 |
| R3 | 19.22 | 0.367 | 0.162 | 0.154 |
| R2 | 26.42 | 0.369 | 0.159 | 0.147 |
| R4 | 26.46 | 0.345 | 0.133 | 0.125 |

All values in °C.

- **sd(M_1 − B) is about 0.30 °C in the cool southern regions and 0.345–0.37 °C in the warm
  regions and R3.**
- **The within-block σ is 0.13–0.16 °C everywhere and does not follow SST.** R1 and R2 have the
  same block σ (0.158, 0.159), but R2's sd(M_1 − B) is 0.07 °C higher.
- **So the extra error in warm water is not spread inside a 10 km cell. It is common to the whole
  cell.** This bears on `one_km_modis_findings.md` §9.2 (R2019 MODIS error grows with SST):
  - it suggests that dependence lives in the coherent part of the error, not in pixel noise;
  - water vapour is a plausible carrier, but that is an inference and has not been tested.
- **SST alone does not order the regions.**
  - R3 (19 °C, northern, day and night) is as high as R2.
  - R4 and R2 have the same mean SST but differ by 0.024 °C. R4 is day, R2 is night.
- **Partly cloudy 1 km blocks are common inside matchups that passed the 3×3 L2eqa valid-cell
  screen.** Only 565,284 of the joined blocks have at least 41 valid pixels, and only 270,272 are
  complete.

## 7. Caveats and open questions for paper 2

- **Re-clip.** The matchup set and its 3σ clip come from the convolved A − M. A paper about 1 km
  MODIS should decide whether to re-clip on its own M.
- **Mask.** Every MODIS field here is built from the corrected mask of the modified archive. So
  these describe R2019M, not R2019 (D61 live tension).
- **9×9 vs L2eqa cell.** The 9×9 block stands in for the L2eqa cell. The block mean differs from
  `l2eqa_modis_sst` by an sd of 0.10–0.13 °C (2005 raw rows), possibly because of the off-centring.
  Not checked.
- **Swath side.** The geographic side of "positive" across-track has not been checked. It matters
  for tying the AMSR-E R6 hump to a cause.
- **Latitude.** The per-column σ is not latitude-adjusted.
- **To do:**
  - Split the near-nadir regional result by day and night and by SST within each region, to
    separate SST from branch and latitude.
  - Repeat the bounds of §5 per region.
  - Extend §5 to the ~30 km `l2eqa_modis_3x3` average (Task #35's scale optimum).

## 8. Sources

All outputs are in `ISSUE_ANALYSES/orbit_position_dependence/` unless stated; scripts are in
`ISSUE_ANALYSES/Matlab/`. The `.mat` caches are in
`~/Dropbox/Data/MODIS_L2/three-way-analysis/lonfix/`.

| Script | Produces |
|---|---|
| `across_track_bias_sigma.m` | `across_track_bias_profiles` — the original A − B / M − B bias profiles, convolved MODIS (Task #6) |
| `across_track_sigma_profiles.m` | `across_track_sigma_profiles` — σ by column, convolved MODIS |
| `across_track_instrument_profiles.m` | `across_track_instrument_profiles_l2eqa` / `_1km` and `across_track_regions_{amsre,modis,buoy}[_1km]`; run logs `run_2026-10-11_instrument_profiles_{l2eqa,1km}.txt` |
| `l2eqa_vs_1km_modis.m` | §5 table; `run_2026-10-11_l2eqa_vs_1km.txt` |
| `region_nadir_1km_modis.m` | `region_nadir_1km_modis`; `run_2026-10-11_region_nadir_1km.txt` |

Commits on `main`: `ab880a9`, `80cfd9f`, `d0207e7`, `f763896`, `5d30cee`, `6da7455`. The
running notes are in the `ISSUE_ANALYSES/orbit_position_dependence/README.md` sections dated
2026-10-09 and 2026-10-11.
