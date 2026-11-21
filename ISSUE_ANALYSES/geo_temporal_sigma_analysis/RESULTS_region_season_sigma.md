# Three-way σ in six σ-homogeneous regions × four seasons

Task #12. Written 2026-07-29. Code: `../Matlab/define_sigma_regions.m`,
`../Matlab/region_season_three_way.m`. Figure: `sigma_regions_map.png`.
**No manuscript number is changed by this note.**

---

## 0. First, a correction about the map the regions were drawn on

The regions were specified on the entire-period panel of `plot_annual_std_maps.m`
(`maps{9}`, `k = 2`), described as "σ of AMSR-E SST minus buoy SST averaged in 2°×2°
(lat,lon) squares". **That map is not geographic.** Its axes are **orbit position**
(`matchup_orbit_position_map.m`):

| axis | what it is | extent |
|------|-----------|--------|
| dim 1 (horizontal) | **across-track bin** — scan position | 29 bins × 8 L2eqa pixels = 232 px |
| dim 2 (vertical)   | **along-track bin** — position *within the orbit* | 63 bins × 64 L2eqa rows ≈ 4027 rows |

Three consequences for the region definitions:

1. **There is no longitude constraint at all.** Every bin pools all matchups at that
   scan position and that point in the orbit, over all orbits of the record and hence
   **all longitudes**. Confirmed empirically on the 24 subsets: each of the six regions
   spans −180° to +180° of longitude.
2. **The vertical axis traverses latitude twice.** Rows 3–29 are the **ascending**
   (northbound) branch, rows 32–59 the **descending** one. This is why the y-tick labels
   run 34°S, 12°N, 52°N, 78°N, 35°N, 10°S, 49°S — the labels are the correctly computed
   near-nadir latitude of each along-track bin, but the axis they sit on is orbit
   position, so they are non-monotonic. (Not a bug in the tick values; it is a
   presentation trap. If a monotonic latitude axis is wanted, the two branches have to
   be plotted separately.)
   For *Aqua* (ascending node ≈ 13:30 local) **ascending = day, descending = night**, so
   an along-track row range fixes a latitude band *and* a day/night branch. Verified on
   the subsets from `l2eqa_local_hour`: R1/R2 are 0 % day, R4/R5/R6 are 100 % day, R3 is
   40 % day (it is the one region that spans both branches).
3. **The across-track split is scan position, not longitude.** Splitting R5 (bins 1–14)
   from R6 (bins 15–29) is a **left/right half-swath** split at the *same* latitudes and
   the *same* local times — exactly the discriminant of Tasks #5/#6.

So **Task 1 as literally posed — latitude/longitude polygons — cannot be satisfied**, and
translating the regions into lat/lon boxes would silently change what they select. The
faithful equivalent, and what the code uses, is the exact selector the map itself is built
on: **an `l2eqa_col` range × an `l2eqa_row` range**, with the latitude band and day/night
branch reported as descriptive consequences. Everything below is on that basis. If you do
want genuine geographic regions, that is a different (and easy) analysis — bin the same
filtered matchups by `l2eqa_lat`/`l2eqa_lon` and re-cut the bands from *that* map; say so
and I will build it.

---

## 1. The six regions

Boundaries as specified: R1 rows 52–end, R2 rows 42–51, R3 rows 20–41, R4 from the
"dark-blue line" up to row 19, R5/R6 below that line split at across-track bin 14/15.

The line is column-dependent, as described ("the very dark blue line around 10 … goes
above the region of large sigmas centered on 19,8"). It is detected as the **highest
along-track row in 9–15 whose σ(A−B) ≥ 0.405 °C**:

| across-track bin | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| boundary row | 10 | 10 | 10 | 10 | 11 | 10 | 10 | 10 | 10 | 11 | 11 | 12 | 13 | 14 | 14 | 13 | 12 | 11 | 11 | 10 | 10 |

It sits at row 10 on the flanks and arches to row 14 over the σ lump at (col 19, row 8),
which is what R6 isolates. **Assumption made** (flag if wrong): the line row belongs to
**R4** as its lower bound, and R5/R6 start on the row immediately below — so the six
regions tile the grid with no gap and no overlap. Verified: all **2,892,670** filtered
matchups fall in exactly one region.

| reg | col bins | row bins | `l2eqa_col` | `l2eqa_row` | bins | N | σ(A−B) | latitude | branch (local hour) |
|-----|----------|----------|-------------|-------------|------|---|--------|----------|--------|
| R1 | 5–25 | 52–59 | 32–199 | 3264–3775 | 146 | 304,655 | 0.508 | 68°S–29°S | descending / night (0–2 h) |
| R2 | 5–25 | 42–51 | 32–199 | 2624–3263 | 210 | 1,019,540 | 0.351 | 31°S–28°N | descending / night (1–2 h) |
| R3 | 5–25 | 20–41 | 32–199 | 1216–2623 | 423 | 674,341 | 0.508 | 25°N–79°N | **both** (40 % day) |
| R4 | 5–25 | line–19 | 32–199 | 576–1215 | 187 | 590,339 | 0.377 | 32°S–27°N | ascending / day (13–14 h) |
| R5 | 5–14 | 3–(line−1) | 32–111 | 128–639 | 64 | 117,739 | 0.524 | 66°S–24°S | ascending / day, **left** half |
| R6 | 15–25 | 3–(line−1) | 112–199 | 128–831 | 88 | 186,056 | 0.593 | 67°S–8°S | ascending / day, **right** half |

Across-track bins 1–4 and 26–29 hold no matchups (AMSR-E's swath is narrower than the
MODIS L2eqa grid), so the nominal "1–29" column ranges are occupied only over 5–25.
See `sigma_regions_map.png` for the outlines drawn on the σ(A−B) map.

---

## 2. The 24 three-way estimates

Source: `matchups_filtered.parquet` (post-filter-cascade, post-global-iterative-3σ,
N = 2,892,670 — the headline set). Seasons are calendar-month composites
(DJF = 12,1,2 pooled within each calendar year, per `seasonal_orbit_position_datasets`).
σ from Eq. (tc_solution): σ²_A = ½(V_AM + V_AB − V_MB), etc.

Computed two independent ways — by summing the cached per-bin `sum`/`sumsq`/`count`
accumulators over each region's bins, and by re-reading the parquet and calling
`three_way_sigma` on each subset. **They agree to 3 × 10⁻¹⁵ °C** on all 72 σ values, and
the same machinery over the whole grid returns σ_A = 0.3737, σ_M = 0.2701, σ_B = 0.2429,
i.e. the manuscript's headline 0.37 / 0.27 / 0.24. No recovered variance was negative in
any of the 24 strata.

All values °C.

| reg | season | N | sd(A−M) | sd(A−B) | sd(M−B) | **σ_AMSR-E** | **σ_MODIS** | **σ_buoy** | mean A−M | mean A−B | mean M−B |
|-----|--------|---|---------|---------|---------|--------|--------|--------|----------|----------|----------|
| R1 | DJF | 97,100 | 0.4339 | 0.4718 | 0.3524 | 0.3786 | 0.2120 | 0.2815 | −0.021 | −0.018 | +0.002 |
| R1 | MAM | 88,807 | 0.4657 | 0.5183 | 0.3804 | 0.4128 | 0.2157 | 0.3134 | −0.025 | −0.012 | +0.013 |
| R1 | JJA | 60,627 | 0.4873 | 0.5377 | 0.3698 | 0.4415 | 0.2062 | 0.3069 | −0.129 | −0.102 | +0.027 |
| R1 | SON | 58,121 | 0.4674 | 0.5172 | 0.3447 | 0.4285 | 0.1868 | 0.2897 | −0.002 | +0.040 | +0.042 |
| R2 | DJF | 247,453 | 0.4146 | 0.3525 | 0.3461 | 0.2969 | 0.2893 | 0.1899 | −0.026 | −0.056 | −0.030 |
| R2 | MAM | 263,946 | 0.4194 | 0.3478 | 0.3496 | 0.2955 | 0.2977 | 0.1834 | −0.027 | −0.034 | −0.007 |
| R2 | JJA | 260,238 | 0.4178 | 0.3568 | 0.3429 | 0.3036 | 0.2871 | 0.1875 | −0.057 | −0.063 | −0.006 |
| R2 | SON | 247,903 | 0.4211 | 0.3479 | 0.3464 | 0.2986 | 0.2968 | 0.1785 | +0.009 | −0.008 | −0.017 |
| R3 | DJF | 104,767 | 0.5321 | 0.5769 | 0.3911 | 0.4812 | 0.2273 | 0.3183 | −0.080 | −0.117 | −0.038 |
| R3 | MAM | 144,606 | 0.4933 | 0.5289 | 0.4145 | 0.4191 | 0.2602 | 0.3226 | +0.031 | +0.015 | −0.016 |
| R3 | JJA | 234,503 | 0.4749 | 0.4593 | 0.4035 | 0.3699 | 0.2978 | 0.2722 | +0.101 | +0.033 | −0.068 |
| R3 | SON | 190,465 | 0.4751 | 0.4978 | 0.4015 | 0.3952 | 0.2637 | 0.3027 | +0.063 | +0.003 | −0.060 |
| R4 | DJF | 151,824 | 0.4099 | 0.3665 | 0.3306 | 0.3107 | 0.2674 | 0.1944 | −0.049 | −0.015 | +0.034 |
| R4 | MAM | 134,624 | 0.4430 | 0.3782 | 0.3532 | 0.3275 | 0.2983 | 0.1892 | −0.033 | −0.001 | +0.032 |
| R4 | JJA | 159,080 | 0.4677 | 0.3956 | 0.3656 | 0.3476 | 0.3129 | 0.1890 | +0.033 | +0.019 | −0.015 |
| R4 | SON | 144,811 | 0.4237 | 0.3681 | 0.3311 | 0.3205 | 0.2771 | 0.1811 | −0.037 | −0.029 | +0.008 |
| R5 | DJF | 35,713 | 0.4653 | 0.5052 | 0.3399 | 0.4220 | 0.1959 | 0.2777 | −0.095 | −0.028 | +0.067 |
| R5 | MAM | 30,908 | 0.4864 | 0.5387 | 0.3608 | 0.4453 | 0.1957 | 0.3031 | −0.060 | −0.015 | +0.045 |
| R5 | JJA | 23,795 | 0.4900 | 0.5411 | 0.3646 | 0.4473 | 0.2003 | 0.3046 | −0.207 | −0.174 | +0.034 |
| R5 | SON | 27,323 | 0.4690 | 0.5123 | 0.3307 | 0.4319 | 0.1827 | 0.2756 | −0.079 | +0.004 | +0.083 |
| R6 | DJF | 52,318 | 0.4705 | 0.5037 | 0.3350 | 0.4260 | 0.1998 | 0.2688 | +0.079 | +0.133 | +0.054 |
| R6 | MAM | 47,640 | 0.5830 | 0.6300 | 0.3506 | 0.5540 | 0.1815 | 0.2999 | +0.248 | +0.302 | +0.054 |
| R6 | JJA | 41,512 | 0.6449 | 0.6958 | 0.3337 | **0.6280** | **0.1468** | 0.2997 | +0.219 | +0.255 | +0.037 |
| R6 | SON | 44,586 | 0.5017 | 0.5461 | 0.3277 | 0.4704 | 0.1745 | 0.2774 | +0.188 | +0.252 | +0.064 |

Machine-readable: `~/Dropbox/Data/MODIS_L2/three-way-analysis/region_season_three_way.csv`
(and `.mat`). The 24 matchup subsets themselves are in
`region_season_matchups_c8_r64.mat` (49 MB, struct array `subs` with `region`, `season`,
`N`, `table`).

---

## 3. What stands out (observations, not conclusions)

1. **σ_MODIS is the stable one.** It spans 0.147–0.313 across all 24 strata, and its
   *pattern* is nearly the inverse of σ_AMSR-E's: it is largest (≈ 0.29–0.31) in exactly
   the two low-σ tropical bands (R2, R4) and smallest (0.15–0.22) in the high-σ bands.
   σ_AMSR-E spans 0.30–0.63 and σ_buoy 0.18–0.32.
2. **The strongest single contrast is R5 vs R6 — a left/right half-swath split at the
   same latitudes, same season, same local time.** In JJA, σ_AMSR-E = 0.447 (left) vs
   **0.628** (right), and the mean A−B flips from −0.174 to +0.255 °C. This is the
   Task #5/#6 across-track asymmetry landing directly on a three-way σ, and it is the
   result I would take forward: a deterministic scan-position bias inflates only the σ of
   the instrument carrying it (by Var(b)), so ~0.2 °C of "random error" attributed to
   AMSR-E in that stratum is systematic.
3. **σ_AMSR-E and σ_buoy rise together at high latitude while σ_MODIS falls** (R1, R3, R5,
   R6 vs R2, R4). Both readings need testing before either is believed: it is what a
   genuine high-latitude degradation of AMSR-E *plus* buoy representativeness error
   (point vs 56 km footprint across strong SST gradients) would look like, and also what
   a **violation of the uncorrelated-error assumption** would look like, since a
   variance shared between A and B is exactly what the algebra converts into
   "σ_A + σ_B up, σ_M down".
4. **R3 mixes day and night** (rows 20–41 span the orbit apex, 40 % day) and is the one
   region where the "region" is not a single latitude band × branch. Its seasonal swing in
   σ_AMSR-E (0.481 DJF → 0.370 JJA) is therefore partly a day/night sampling change.
5. R2 and R4 — the same latitude band at night and by day — give nearly the same σ triple
   (0.30/0.29/0.19 vs 0.32/0.29/0.19), i.e. the tropical result is robust to the branch.
   Note R4/R5/R6 are a **high-wind subsample** (the diurnal-warming filter removed day
   matchups with wind < 6 m/s), so day/night comparisons are not like-for-like.

## 4. Reproducing / extending

```matlab
addpath('ISSUE_ANALYSES/Matlab');
R = define_sigma_regions;                                   % regions + figure + save
T = region_season_three_way('Regions', R);                  % 24 σ triples, seconds
% independent path, materialise the 24 subsets, add bootstrap CIs:
T = region_season_three_way('Regions', R, 'Source', 'matchups', ...
                            'SaveSubsets', true, 'Bootstrap', 500);
```

Knobs that matter: `'Bounds'` (the row 52/42/20 band edges), `'SigmaThresh'` and
`'LineRows'` (the R4/R5/R6 boundary line), `'ColSplit'` (the 14/15 half-swath split),
`'MinCount'`. `'Source','matchups'` additionally supports `'Estimator','mad'` and a
per-region `'Clip'`, neither of which the cached sums can give.

Open items: bootstrap CIs on the 24 triples (relevant to Task #2 — the CI will again
measure only sampling noise, not the scan-position term); the σ-impact test of Task #6.3
applied per region; and a genuinely geographic (lat/lon) version of this partition if that
is what is wanted.
