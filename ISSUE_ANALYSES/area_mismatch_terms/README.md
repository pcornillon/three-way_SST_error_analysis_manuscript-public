# Area-mismatch terms in the three-way solution

**Functions used:** `plot_wind_matched_day_night` (option `'Buoy'`, §9), `plot_sigma_vs_3x3_spread` (§10). §1–§8 are an analytic derivation. The same derivation in the
paper's notation is `area_mismatch_terms.tex` / `area_mismatch_terms.pdf` in this folder. The code read to establish
how convolved MODIS is formed is `Main_Programs/convolve_MODIS/process_orbit.m` in the
`MODIS_L2` repo (read 2026-11-09, `LOG.md` P805).

`LOG.md` P804–P807 (2026-11-09). Question: which of the three estimated σ picks up the
mismatch between the areas the three observations represent, and why does `σ_buoy` rise
with the 3×3 NaN count (§6.4)?

## 1. How convolved MODIS is formed

From `process_orbit.m`:

- The input is the L2eqa MODIS field (10 km cells).
- Each convolved value is a weighted mean, with the AMSR-E footprint weights, over the
  L2eqa cells of the footprint window — about 75 km × 43 km, roughly 8 × 5 cells, so
  much larger than the 30 km 3×3 neighbourhood.
- Invalid (NaN) cells are left out and the weights are renormalised over the valid ones.
- The value is set to NaN unless at least 30 % of the window's cells are valid
  (`MIN_VALID_FRACTION = 0.30`).

So when cells are invalid, convolved MODIS represents only the valid part of the
footprint, not the whole of it.

## 2. The model with two area terms

Take the AMSR-E footprint as the reference area, as §5.3 does: `T` is the true SST
averaged over the AMSR-E footprint. Biases are left out; they do not affect variances.

```
A = T            + e_A
M = T + delta_AM + e_M
B = T + delta_AB + e_B
```

| Symbol | Meaning |
|---|---|
| `T` | true SST averaged over the AMSR-E footprint |
| `delta_AM` | true SST over the area convolved MODIS actually represents, minus `T`. Zero when the whole footprint window is valid. |
| `delta_AB` | true SST at the buoy, minus `T` — the paper's `delta`. In each subscript the first letter names the reference area (the AMSR-E footprint), the second the source whose area differs from it. Renamed from `mu` / `delta` on 2026-11-09 (P809), because `mu` reads as a mean. |
| `e_A`, `e_M`, `e_B` | instrument errors, variances `sA2`, `sM2`, `sB2` |
| `s_dAM2`, `s_dAB2` | variances of `delta_AM` and `delta_AB` |
| `c_dd` | covariance of `delta_AM` and `delta_AB` |

Assume, as the paper does, that the instrument errors are uncorrelated with each other
(`c_AM` is added back in §5) and with `delta_AM` and `delta_AB`.

## 3. The three pairwise differences

```
A - M = e_A - e_M - delta_AM
A - B = e_A - e_B - delta_AB
M - B = e_M - e_B + delta_AM - delta_AB
```

`delta_AM` appears in `A - M` and `M - B`, not in `A - B`.
`delta_AB` appears in `A - B` and `M - B`, not in `A - M`.

Their variances:

```
V_AM = sA2 + sM2 + s_dAM2
V_AB = sA2 + sB2 + s_dAB2
V_MB = sM2 + sB2 + s_dAM2 + s_dAB2 - 2 c_dd
```

## 4. What the three-way solution returns

Equation (5) of the paper:

```
a = (V_AM + V_AB - V_MB) / 2      estimated sigma_AMSR-E squared
m = (V_AM + V_MB - V_AB) / 2      estimated sigma_MODIS squared
b = (V_AB + V_MB - V_AM) / 2      estimated sigma_buoy squared
```

Substituting:

```
a = sA2                + c_dd
m = sM2 + s_dAM2         - c_dd
b = sB2 + s_dAB2        - c_dd
```

Check of the first line:
`(sA2 + sM2 + s_dAM2) + (sA2 + sB2 + s_dAB2) - (sM2 + sB2 + s_dAM2 + s_dAB2 - 2 c_dd) = 2 sA2 + 2 c_dd`.

**Reading:**

- `s_dAM2` (MODIS area differs from the footprint) goes entirely to **MODIS**.
- `s_dAB2` (buoy point differs from the footprint) goes entirely to the **buoy**.
- The cross term `c_dd` is **added** to AMSR-E and **subtracted** from MODIS and the buoy.
- If `delta_AM = 0` then `s_dAM2 = 0` and `c_dd = 0`, and the buoy term is exactly `sB2 + s_dAB2`, as in
  the paper.

The sign of `c_dd` has not been worked out. It depends on where the buoy lies relative to
the invalid cells.

## 5. Adding the shared satellite error back

With a covariance `c_AM` between `e_A` and `e_M` (Equation (6) of the paper), `V_AM` loses
`2 c_AM` and the solution becomes

```
a = sA2                + c_dd - c_AM
m = sM2 + s_dAM2         - c_dd - c_AM
b = sB2 + s_dAB2        - c_dd + c_AM
```

(Corrected 2026-11-09, P808: the first version had the sign of `c_AM` reversed. A positive
`c_AM` lowers both estimated satellite σ and raises the buoy, as in the paper's Equation (6).)

## 6. Where each process lands

| Process | Enters | Raises / lowers |
|---|---|---|
| cloud contamination the MODIS mask misses | `e_M` | raises MODIS only |
| partial coverage of the footprint window | `s_dAM2` | raises MODIS only |
| buoy point vs footprint | `s_dAB2` | raises buoy only |
| error shared by AMSR-E and MODIS, `c_AM` > 0 | `c_AM` | lowers both satellites, raises buoy |
| correlation of `delta_AM` and `delta_AB` | `c_dd` | raises AMSR-E, lowers MODIS and buoy |

## 7. What this means for the σ_buoy rise with NaN count (§6.4)

`b = sB2 + s_dAB2 - c_dd + c_AM`. Neither missed cloud nor partial coverage enters `b`. A rise
of the estimated `σ_buoy` with the NaN count therefore needs one or more of:

- `s_dAB2` rising — the SST field more variable near cloud (representativeness);
- `c_dd` falling (becoming more negative) as more cells are invalid;
- `c_AM` rising (becoming more positive) near cloud;
- `sB2` rising near cloud, which is not expected for the buoy instrument itself.

The NaN count measures cloud, not SST variability, so it does not separate these. The
stratification on the spread of the nine L2eqa cell means (§7.3, "not shown") is the
direct evidence for the `s_dAB2` term.

## 8. The headline matchups

The 3×3 all-valid screen covers only the central 30 km of a footprint window about
75 × 43 km. A matchup can pass the screen with invalid cells in the outer window, so
`delta_AM` is not necessarily zero in the headline set either. The effect is weaker there,
because the footprint weights are smallest at the window's edges. How often this happens
is unmeasured; the matchup files are not known to carry the window's valid fraction
(not checked).

## 9. Fig. 5 with the buoy added (`LOG.md` P811, 2026-11-09)

`figures/wind_matched_day_night_buoy.pdf`: the manuscript's `fig:wind_matched` (σ against
AMSR-E wind, day and night, all latitudes) with `σ_buoy` added as dotted lines with triangles.
Made with

```
plot_wind_matched_day_night('Generation','pcmask1c','Buoy',true, ...
    'Name','wind_matched_day_night_buoy','OutDir','ISSUE_ANALYSES/area_mismatch_terms/figures')
```

run by Claude in MATLAB R2025b. The AMSR-E and MODIS values reproduce the numbers the
manuscript quotes for the figure (0.31 °C at 0–2 m/s, 0.275 °C at 4–6 m/s, MODIS near 0.29 °C),
so the generation is the installed one. The `'Buoy'` option defaults to off, so the manuscript
figure is unchanged.

`σ_buoy`, from the printed table of that run:

| Wind (m/s) | day | night |
|---|---:|---:|
| 0–2 | — | 0.244 |
| 2–4 | — | 0.231 |
| 4–6 | — | 0.222 |
| 6–8 | 0.218 | 0.221 |
| 8–10 | 0.236 | 0.238 |
| 10–12 | 0.278 | 0.280 |
| 12–14 | 0.305 | 0.303 |
| 14–20 | 0.334 | 0.283 |

Above 6 m/s `σ_buoy` rises as `σ_MODIS` falls, while `sd(M−B)` stays at 0.33–0.37 °C in every
bin above 6 m/s. Since `σ̂²_MODIS + σ̂²_buoy = V_MB`, a flat `V_MB` forces the two to trade; the split is set
by `V_AM − V_AB = σ̂²_MODIS − σ̂²_buoy`, and `V_AB` grows faster with wind than `V_AM`. A positive
`c_AM` growing with wind would produce exactly this trade (§5); so would a real rise of the
buoy-side variance with wind. The figure does not separate them.

## 10. The manuscript appendix and the spread figure (`LOG.md` P812, 2026-11-09)

§2–§6 are now a manuscript appendix, `LATEX/sections/15_appendix_area_terms.tex`
(`sec:app_area_terms`), with the 3×3 spread defined there and plotted in `fig:app_spread`
(`LATEX/figures/sigma_vs_3x3_spread.pdf`, copied from `figures/` here). The Discussion's
"(not shown)" now points to it.

Spread = standard deviation of the nine L2eqa MODIS cell SSTs (the definition of
`sigma_buoy_sources`). `plot_sigma_vs_3x3_spread()`, generation `pcmask1c`, 200 orbit-bootstrap
resamples, run by Claude; log `run_2026-11-09_sigma_vs_3x3_spread.txt`. End deciles, four
decimals (separate run): `σ_AMSR-E` 0.3137 → 0.3361, `σ_MODIS` 0.2352 → 0.3297, `σ_buoy`
0.1477 → 0.4253 °C. The Discussion's 0.15 → 0.43 °C and "less than 0.04" (range 0.027) therefore
hold on `pcmask1c`; they had been measured on `pcmask1b` (`sigma_buoy_sources`, 0.149 → 0.433).
`σ_MODIS` also rises with the spread, which the Discussion did not say.

## 11. The §7.1 L3 sentences, the L3 case, and two calls (`LOG.md` P813, 2026-11-09)

- The two "Comparison with Gentemann et al." sentences that said the L3 area mismatch adds variance
  to A−M "alone" now say "to the extent that it is absent from the differences with the buoy" and
  cite the appendix (`%P813`). Reason: A−M = (A−B) − (M−B), so an area term on A or M also enters
  that satellite's difference with the buoy.
- The appendix gained the L3 case, `eq:app_area_l3`: with `delta_CA`, `delta_CM`, `delta_CB` the
  departures from the cell mean (C = cell), the buoy estimate gains
  `Var(dCB) − Cov(dCA,dCB) − Cov(dCM,dCB) + Cov(dCA,dCM)`. The paper's "half to each satellite,
  half from the buoy" is the special case `Var(dCA) = 2 Cov(dCA,dCB)`, `Var(dCM) = 2 Cov(dCM,dCB)`.
- **Not added (Peter, P813: "opening a can of worms"):** with the area terms, the upper bounds of
  `eq:tc_upper` need `c_dd ≤ sB2 + s_dAB2` rather than only non-negative variances.
- Gentemann (2014, §2–3, read from images.remss.com/papers/rsspubs/Gentemann_jgr_2014.pdf): the AMSR-E
  footprint (74 × 43 km) "is oversampled and gridded onto a 25 km grid"; "in the overlap regions,
  data are only averaged from a single swath"; MODIS was averaged to the 25 km AMSR-E grid. Whether
  several AMSR-E samples are averaged within one cell is not stated there.

## 12. How RSS grids AMSR-E to 0.25° (`LOG.md` P814, 2026-11-09)

Read for the §7.1 sentence "spatial averaging inherent in L3 gridding of L2 AMSR-E samples reduces
the random-error variance". None of the sources read states how samples inside one cell are combined:

- RSS AMSR page (remss.com/missions/amsr): daily files are "orbital data mapped to 0.25 degree grid
  divided into 2 maps based on ascending and descending passes"; where orbits cross, data are
  overwritten (as summarised by the fetch tool, not seen verbatim).
- NOAA AOML ERDDAP metadata for RSS AMSR2 daily: "Data on each of the segment maps are averaged where
  successive orbits cross and are overwritten at the seam" — contradicts the RSS page on crossings,
  and is for AMSR2, not AMSR-E.
- RSS v7 readme (`readme_amsre_amsr2_v7.txt`) and the RSS-bm DOI page: nothing on gridding.
- A search summary attributed "drop in the bucket" averaging (all footprints centred in the cell
  averaged) to an RSS paper; the paper could not be opened, so this is unverified.

Also in P814: the Discussion sentence on the rise of `σ_buoy` with the 3×3 NaN count was cut (Peter).
Results §6.4 still says that rise is "consistent with the representativeness mechanism" of §7.3.

## 13. `σ_buoy` by platform within deciles of the 3×3 spread (`LOG.md` P818, 2026-11-09)

For Peter's restatement of §7.3 (buoy σ is mostly representativeness; platforms differ). Run by
Claude in MATLAB R2025b, generation `pcmask1c` post-clip (495,187), inline `-batch` command (in the
session log), `three_way_sigma` per cell, no bootstrap; log
`run_2026-11-09_sigma_buoy_platform_by_spread.txt`. Spread deciles over all matchups.

| Decile | Spread (°C) | N drifting | `σ_buoy` drifting | N moored | `σ_buoy` moored | `σ_buoy` all |
|---:|---|---:|---:|---:|---:|---:|
| 1 | 0.005–0.051 | 42,162 | 0.159 | 7,356 | 0.077 | 0.148 |
| 2 | 0.051–0.068 | 43,372 | 0.172 | 6,147 | 0.093 | 0.163 |
| 3 | 0.068–0.083 | 43,734 | 0.179 | 5,785 | 0.105 | 0.171 |
| 4 | 0.083–0.098 | 44,013 | 0.187 | 5,506 | 0.108 | 0.180 |
| 5 | 0.098–0.116 | 44,382 | 0.198 | 5,136 | 0.113 | 0.190 |
| 6 | 0.116–0.136 | 44,660 | 0.207 | 4,858 | 0.119 | 0.200 |
| 7 | 0.136–0.163 | 44,967 | 0.227 | 4,553 | 0.134 | 0.220 |
| 8 | 0.163–0.203 | 45,246 | 0.245 | 4,273 | 0.138 | 0.238 |
| 9 | 0.203–0.277 | 45,633 | 0.284 | 3,885 | 0.151 | 0.276 |
| 10 | 0.277–4.331 | 46,748 | 0.435 | 2,771 | 0.164 | 0.425 |

Over all: drifting (iQuam type 2) 0.243, N = 444,917; moored (type 3) 0.112, N = 50,270; all 0.233.
Moored stays below drifting in every decile, so the platform difference is not only the moored
buoys' more uniform water; the spread is a 10 km-cell proxy, so the residual cannot be called
instrument error.

**Next paper (Peter, P821, 2026-11-09):** §7.3 may feature prominently in a follow-on paper on
AMSR-E, 1 km MODIS and buoys. The limitation stated in §7.3, that the spread is built on 10 km
L2eqa cells, is the one a 1 km field addresses.

## 14. The buoy curves go into the manuscript's Figure 5 (`LOG.md` P853, 2026-11-10)

Peter asked for `σ_buoy` in `fig:wind_matched`, because the §7.5 redraft rests on `σ̂_buoy` rising
with wind. `LATEX/figures/wind_matched_day_night.pdf` was regenerated with

```
plot_wind_matched_day_night('Generation','pcmask1c','Buoy',true, ...
    'OutDir','LATEX/figures','Name','wind_matched_day_night')
```

console output in `run_2026-11-10_wind_matched_day_night_buoy.txt`. The AMSR-E and MODIS values
are those of §9 and of the manuscript text. The caption and one Results sentence carry `%P853`.
