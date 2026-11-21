# `masked_five_region_headline`

Task #49: the manuscript's numbers and figures on the new headline, the proximity-masked
AMSR-E matchups (D75) with five regions (D76). Revises Task #48
(`../proximity_mask_rerun/`), which compared the masked matchups with the printed ones
under the old six regions.

## Functions this issue uses

- `run_pcmask_all.m` with generation `'pcmask5'` — steps 4–20 and the renaming; steps 1–3
  (the derived tables) and the b → c test are skipped, because `'pcmask5'` reads the
  `'pcmask'` derived tables
- `matchup_source.m` — the `'pcmask5'` case: the `'pcmask'` data and derived tables, caches
  in the `pcmask5/` subfolder of the Dropbox `three-way-analysis` folder, `regions = 'five'`
- `define_sigma_regions.m` — the five-region scheme, read from `scheme` in
  `sigma_regions_fixed_line.mat`, which `run_lonfix_tables.m` writes with a flat line at row 10
- `mask_extra_numbers.m`, `spread_min_count.m` — the ΔT₃ₓ₃ counts and the within-region spread
- `ISSUE_ANALYSES/Python/headline_change_list.py` (with `mask_difference_tables.py`) —
  writes `change_list.md`
- every script of the Task #38 chain, method unchanged; the region-count assumptions
  (`1:6`, lookups of R6 by name, "six"/"24" in titles) were made general

## The five regions

R1–R3 are unchanged. R5 is along-track rows 1–9 in every across-track column; R4 is rows 10–19
in every column. The old boundary arched from row 10 on the swath flanks to row 14 at
across-track bins 18–19, round the high-σ lump in old R6; on the masked matchups that lump is
gone and σ(A−B) is flat across the swath, so the arch bins (0.30–0.38 °C, like R4) now belong to
R4 (D76).

| Region | N | σ(A−B) | Latitude |
|---|---:|---:|---|
| R1 | 286,751 | 0.482 | 68 °S–31 °S, night |
| R2 | 920,706 | 0.325 | 28 °S–25 °N, night |
| R3 | 555,487 | 0.463 | 28 °N–79 °N, both |
| R4 | 578,251 | 0.346 | 29 °S–24 °N, day |
| R5 | 143,131 | 0.505 | 66 °S–32 °S, day |

The five sum to 2,484,326, the pooled N.

## Checks

- The 150 values that do not depend on the regions are identical to the Task #48 masked run
  (`../proximity_mask_rerun/run_2026-10-19_pcmask.txt`); the filter cascade is taken from that run.
- Every step ran; no failures (`run_2026-10-19_pcmask5.txt`). The two region × season map
  figures were redrawn after moving R5's annotation off its ragged lower edge
  (`run_2026-10-19_pcmask5_maps.txt`).

## Findings

- **Table 4 becomes 20 strata.** σ_AMSR-E ranges 0.266–0.422 °C over them (printed: 0.291–0.623),
  σ_MODIS 0.179–0.308, σ_buoy 0.177–0.322.
- **R5 has almost no seasonal cycle in σ_AMSR-E**: 0.402–0.422 °C. The largest seasonal range is now
  R3's (0.088 °C), then R1's (0.052); R2 0.008, R4 0.013. The printed "R6 has a seasonal
  maximum we cannot account for" has nothing left to describe.
- **Wind-matched day − night gap** (Residual diurnal warming subsection): −0.029 to +0.008 °C across the five wind bins;
  there is no R6 curve to draw, and the figure has two curves.
- **Within-region spread at the 200-matchup minimum** (stratification subsection): mean within-region sd 0.046 (printed 0.052), whole
  grid 0.095 (0.108), R3 0.341–0.674, 115 bins excluded holding 0.39 % of matchups.
- **Correlations over the strata:** σ_buoy with σ_AMSR-E +0.93, with σ_MODIS −0.75;
  sd(A−B) with σ_AMSR-E +0.99; sd(M−B) with σ_MODIS +0.01.

## What the manuscript lane has to do

- `change_list.md`: §1 holds the new Tables 2 and 4; §2 has every one of the 452 numbers, printed
  value against headline value, with the section and a quote to search for. 314 change at the
  printed precision; 45 rows refer to R6, 34 to R5 and 30 to R4, which all change meaning; 34 were
  not recomputed (reasons given).
- The 13 figures in `figures/` carry the manuscript's file names and replace those in
  `LATEX/figures/` one for one.
- Prose with no number in it also depends on the six regions and is not in the change list.
  By subsection: "Geo-temporal stratification of the data" ("The six strata", the Table 2
  caption, the half-swath split at bin 14/15 and the arched line); "Residual diurnal warming as a
  function of wind speed" ("Removing the single stratum", and the figure caption's R6 curve);
  "Spatial and spatio-temporal structure" (Table 4 and its text); Discussion, "Reading the
  stratified σ values" and "Finally, R6 shows an austral autumn--winter maximum"; Conclusions,
  "Four results follow from working on the L2 swath"; the across-track appendix's caption; and the
  AI-attribution appendix entries i2 ("R6 is the western half-swath"), i12 ("The daytime western
  half-swath (R6)") and p5 ("Six regions and four seasons").
- Appendix B (`12_appendix_region_season.tex`) is commented out of `main.tex` and was not
  inventoried.

## Not done

- `LATEX/` is not edited: the text is the manuscript lane's.
- The figure readings in the text (the 7 "figure reading" rows of the change list) need checking
  against the new figures.
- `figures/_raw/` (the scripts' own outputs) is not committed.
