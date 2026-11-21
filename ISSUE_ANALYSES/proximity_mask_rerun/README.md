# `proximity_mask_rerun`

Task #48: every number and figure in the manuscript recomputed on the AMSR-E
proximity-masked matchups (`MODIS_L2` Task #16, D25–D28), with the manuscript's method
unchanged, and compared three ways:

- **(a)** nearest-neighbour `matchups_v2`, full record (July 2002 – October 2011) — the
  values printed before Task #38's update of 2026-10-09, read from
  `../lonfix_regeneration/tex_change_list.md` (the "Old" text);
- **(b)** natural-neighbour `PCC-matchups_natural_lonfix/`, D66 period (September 2002 –
  August 2011) — the values printed now;
- **(c)** `PCC-matchups_natural_pcmask/`, D66 period — new here.

b → c is the effect of the mask alone: same rows, same period, same code. a → b is the
Task #38 change, and it is **three changes at once**: nearest → natural-neighbour AMSR-E,
the longitude-fixed wind field, and the D66 trim of the period.

## Functions this issue uses

- `run_pcmask_all.m` — the driver: every step below with `'Generation','pcmask'`
- `matchup_source.m` — the `'pcmask'` generation (local copy
  `~/Data/three-way/PCC-matchups_natural_pcmask/`, derived tables in
  `~/Data/three-way/pcmask_derived/`, caches in the `pcmask/` subfolder of the Dropbox
  `three-way-analysis` folder)
- `mask_sigma_significance.m` — b vs c headline triplet: §6.5 bootstrap, paired iid and
  paired orbit bootstraps
- the Task #38 chain, unchanged in method: `filter_matchups.m`, `build_preclip_matchups.m`,
  `build_cloudbin_matchups.m`, `run_lonfix_tables.m` (Tables 2–4, ΔT₃ₓ₃),
  `run_lonfix_missing_figures.m`, `plot_orbit_sigma_pair.m`, `wind_matched_day_night.m`,
  `plot_wind_matched_day_night.m`, `plot_region_season_sigma_maps.m`,
  `plot_sigma_appendix_pair.m`, `plot_wind_speed_bias.m`, `unscripted_text_numbers.m`,
  `outlier_attribution.m`, `buoy_clip_gaussianity.m`, `sigma_ratio_bootstrap.m`,
  `extra_text_numbers_20261009.m`, `across_track_bias_sigma.m`,
  `appendix_region_sigma_profiles.m`

## The masked files, checked on 2002 (R2025b, `cornillon-laptop`)

- Same 1,606,530 rows as `_lonfix`, same keys in the same order.
- Where `l2eqa_amsre_proximity_mask` = 1, `L2eqa_AMSR_E_SST` is bit-identical to `_lonfix`;
  where it is 0, AMSR-E SST and wind are NaN.
- 29.1 % of the 2002 `_lonfix` AMSR-E values are masked (586,946 → 416,183).
- **The mask is 0, not −1, where there is nothing to read**: 1,190,347 rows are 0, of which
  only 170,763 had an AMSR-E value in `_lonfix`; no row is −1. The `MODIS_L2` description
  says −1. Nothing here depends on it, since matchups are kept on a finite AMSR-E value.
- `native_amsre_proximity_confidence` takes −1, 1, 2 and 4 in 2002; no 3.

## How the three columns were computed (2026-10-19, R2025b, `cornillon-laptop`)

All three columns were recomputed in one session with the same code, by
`run_pcmask_all([], <generation>)`:

- `'v2rerun'` reads `matchups_v2` like `'v2'` but writes its derived tables to
  `~/Data/three-way/v2rerun_derived/` and its caches to `three-way-analysis/v2rerun/`, so
  the v2 headline files are never overwritten. It reproduces the old Table 1 and Table 3
  exactly (`run_2026-10-19_v2rerun.txt`). Appendix A cannot run on v2, which has no 1 km
  MODIS column.
- `'lonfixrerun'` does the same for `_lonfix`: column (b) recomputed with the code that
  makes (c), so b → c is the mask and nothing else. Of the printed (b) values it reproduces
  all but the four listed below.
- `'pcmask'` is (c) (`run_2026-10-19_pcmask.txt`).
- `mask_extra_numbers.m` (`run_2026-10-19_extra.txt`) gives the §6.8 lowest-decile count and
  the share above 3 °C, and the §6.7 spread at the 200-matchup minimum (`spread_min_count.m`),
  which no Task #38 script reproduced (it was computed in session then). On `'lonfix'` it
  reproduces the printed 0.052 / 0.108 / 0.375–0.823 / 104 bins / 0.3 % exactly.
- `ISSUE_ANALYSES/Python/mask_difference_tables.py` reads the logs, the per-generation
  `region_season_three_way.csv` and `inventory.csv`, and writes `difference_tables.md`.

`inventory.csv` lists all 452 data numbers in the built manuscript (comments and `\iffalse`
stripped), each with its file, section, a searchable quote, the printed value, the
pre-Task-#38 value where `tex_change_list.md` gives one, and its source script. 418 are
recomputed; the other 34 are synthetic (10), the §5.2 nearest-vs-natural comparison (5),
readings of a figure (7), of unknown source (3) or not recomputed (9).

## Findings

**The mask lowers σ_AMSR-E by 0.050 °C, from 0.370 to 0.321, and the change is far outside
any sampling uncertainty.** Pooled, iterative 3σ, D66 period:

| | (a) v2 | (b) lonfix | (c) masked | c − b |
|---|---:|---:|---:|---:|
| σ_AMSR-E | 0.3737 | 0.3702 | 0.3206 | −0.0496 |
| σ_MODIS | 0.2701 | 0.2696 | 0.2685 | −0.0011 |
| σ_buoy | 0.2429 | 0.2429 | 0.2323 | −0.0106 |
| N | 2,892,670 | 2,948,911 | 2,484,326 | −464,585 |

- **Significance, three ways** (`mask_sigma_significance.m`, B = 1000). §6.5's own method,
  each table bootstrapped independently: 95 % intervals 0.3697–0.3706 (b) and 0.3202–0.3210
  (c), z = −168. Paired, resampling the union of the two tables so shared rows are drawn once
  for both: −0.0498 to −0.0492, z = −311. Paired by whole orbits, which allows for matchups
  in one orbit sharing a scene: −0.0504 to −0.0487, z = −112. The buoy change (−0.0106) is
  also significant on every method (z −27 to −68); the MODIS change (−0.0011) is small but
  outside the intervals too (z −3.1 to −8.5).
- **It is the removed rows, not a re-converged clip.** (b) restricted to the rows (c) keeps,
  without re-clipping, gives 0.3206 / 0.2685 / 0.2324, the same as (c). Every (c) row is in
  (b) with an identical AMSR-E value. The clip takes 9 iterations instead of 13 and removes
  1.5 % instead of 2.1 %; the pre-clip A − M skewness falls from 0.75 to 0.15 and the
  unclipped/clipped ratio from 1.20 to 1.06. The mask removes much of the heavy tail the clip
  was removing.
- **It is not only a change of geography.** σ_AMSR-E falls in every one of the 24
  region × season strata. In the tropical strata, where the mask removes only 8–21 % of
  matchups, it falls by 0.018–0.058 °C (R2: −0.022 to −0.026; R4: −0.018 to −0.058); the
  inversion-free sd(A − B) falls with it (R2 DJF 0.350 → 0.328). So the masked matchups carry
  larger AMSR-E errors wherever they occur.
- **R6 is where it acts most, and the paper's R6 story largely goes away.** The mask removes
  87 % of R6 JJA and 80 % of R6 MAM. σ_AMSR-E in R6 JJA falls from 0.623 to 0.420; R6's
  seasonal range from 0.201 to 0.062 °C; the 24-stratum σ_AMSR-E range from 0.291–0.623 to
  0.266–0.420. The wind-matched day − night gap (§7.3) falls from +0.044…+0.113 to
  −0.029…+0.008 °C: at matched wind there is essentially no daytime excess left, so the
  "roughly 80 % of the excess is R6" number has no meaning on (c) (the table shows 140 %).
  The across-track daytime correction (§7.1) falls from 0.007 to 0.001 °C. **Why the mask
  removes R6 so selectively is not established.** That R6 is the southern daytime
  right half-swath in austral autumn and winter suggests a viewing-geometry flag such as sun
  glint rather than land or ice proximity, but I have not checked what RSS's
  `proximity_confidence` encodes.
- **What does not change:** the cloud-edge result. σ_MODIS still rises from 0.27 (0 invalid
  cells) to 0.37 °C (8 invalid), and the clear-sky floor stays at 0.27. ΔT₃ₓ₃ statistics
  move by at most 0.005 °C.
- **Bounds (§7.2):** σ_AMSR-E ≤ 0.40 (was 0.44), c ≤ 0.054 °C² (was 0.059), r_AM ≤ 0.38 (was
  0.37). The headline bracket becomes 0.32–0.40 °C.
- **The cascade:** the mask acts only at stage 3 (missing SST and wind), which keeps 3,279,605
  of 5,490,449 instead of 4,001,742 (stage removal 40.3 % instead of 27.1 %). Wind adds no loss
  of its own, because the mask blanks SST and wind together.

### Printed (b) values the rerun does not reproduce

- **§7.1, the stale paragraph** beginning "We adopt the iterative-$3\sigma$ headline…"
  (`07_results.tex`, after "Robustness across estimators") still gives σ_buoy MAD = 0.169,
  the v2 value; Table 3 has 0.174. It repeats the previous paragraph's first sentence and
  renders. Found by the inventory pass.
- **§7.1, "by $0.003$\,$^{\circ}$C when the daytime and night-time branches are fitted
  separately"**: the rerun gives 0.0038, which rounds to 0.004.
- **§7.3, "roughly $80\%$ of that excess comes from a single region"**: the three bins give
  79, 91 and 79 % (mean 83 %); "roughly 80 %" holds.
- **§6.1, 0.4 % of buoy observations on more than one orbit**: rerun 0.41 %, holds.

### Not done

- **The manuscript is not edited** (Task #48's instruction). How to bring the tables and
  `_masked` figures in is Peter's call.
- The v2 rerun for (a) is the **full record**, as the old printed values were; (a) is the
  printed value wherever the change list gives one, and the rerun (†) otherwise. a → b
  therefore mixes three changes (nearest → natural, the wind longitude fix, the D66 trim).
- Not recomputed: `season_trim_check.m`'s 0.004 (Appendix B), the 8.6×10⁻¹⁶ identity
  check, and the qualitative readings of Figures 2, 6 and 10 — the `_masked` figures need
  reading for those.
- **`_raw*/` under `figures/` is not committed**: about 16 MB of the scripts' own outputs for
  all three generations. The thirteen `*_masked.pdf` are.
