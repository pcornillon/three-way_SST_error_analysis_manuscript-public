# sign_of_cAM

**Functions used:** `between_bin_error_covariance.m`, `plot_cell_covariance.m`, `plot_cam_vs_ram.m` (in `ISSUE_ANALYSES/Matlab/`); `ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`. Write-up of the either-sign bounds: `bounds_either_sign.md`.

`LOG.md` P745–P746 (2026-11-05). Peter: the paper reads the recovered satellite σ as lower bounds
because `c_AM` ≥ 0 is "expected for two sensors viewing the same atmosphere" (D13), but nothing
establishes the sign; with `c_AM` < 0 they are overestimates. Can the data show a tendency, e.g.
from mean(A−B) and mean(M−B) by stratum, with the dataset means removed?

## Method

By the law of total covariance, `Cov(e_A, e_M) = E[Cov(e_A, e_M | X)] + Cov(E[e_A | X], E[e_M | X])`.
With the buoy mean error and δ not varying with X, the N-weighted covariance over bins of X of
bA = mean(A−B | X) and bM = mean(M−B | X), each relative to the dataset mean, estimates the second
(between-bin) term: the part of `c_AM` that both satellites share through X. A buoy mean error that
varies with X adds a non-negative term. The within-bin term is not identified by these data.

## Result (`run_2026-11-05_between_bin.txt`, filtered `pcmask1c`, N = 495,187, bins with N ≥ 200)

- Pooled Cov(A−B, M−B) = 0.0542 °C² (= `c_AM` + `σ_buoy²` + `σ_δ²`); sd(A−B) 0.3933,
  sd(M−B) 0.3564, sd(A−M) 0.4164 °C.
- Between-bin Cov(bA, bM), °C²: buoy SST +0.00040; AMSR-E wind +0.00008; latitude +0.00025;
  10° cells +0.00075; 3° cells +0.00075; SST × wind +0.00102; across-track −0.00010; month
  +0.00008; day/night +0.00008; local hour −0.00007; latitude × day/night +0.00053; distance 0.00000;
  platform type −0.00012; 3×3 invalid count (cloudbin) −0.00005.
- All are at most 0.001 °C², under 2 % of the pooled 0.054 and about 1 % of σ_A·σ_M; the larger
  ones (SST × wind, geography, SST) are positive. A `c_AM` of ±0.001 °C² moves σ_AMSR-E by about
  ±0.002 °C and σ_MODIS by about ±0.002 °C.
- Bounds valid for either sign of `c_AM` (upper: `c_AB` = `c_MB` = 0; lower: sd(A−M) ≤ σ_A + σ_M):
  σ_AMSR-E in [0.060, 0.393], σ_MODIS in [0.023, 0.356] °C. The lower ends carry no information.

## Reading

The error both satellites share through SST, wind, location, season, swath position or cloud
proximity is small and, where largest, positive. The sign of the remaining, within-stratum part
(matchup-to-matchup atmospheric anomalies) is not determined by three sources. Because
`σ̂_buoy²` = `σ_buoy²` + `σ_δ²` + `c_AM`, an independent estimate of the buoy-plus-representativeness
variance would fix `c_AM`: `c_AM` < 0 exactly when that variance exceeds 0.054 °C² (0.233 °C).

Not checked: the cloudbin table holds invalid counts 0–9 (count 9: 96,917 matchups), where
CLAUDE.md says 0–8.

## Cov(A−B, M−B) per cell of Fig. 7 (`LOG.md` P747, `run_2026-11-05_cell_covariance.txt`)

`plot_cell_covariance.m`, `figures/cell_covariance.pdf`: 5° cells with N ≥ 200, as
`fig:spatial_sigma` (746 cells, 441,021 matchups). Cov(A−B, M−B) = (V_AB + V_MB − V_AM)/2 is the
recovered buoy variance, so the map is Fig. 7c squared; checked cell by cell (largest difference
5.8e-16 °C²). It equals `σ_buoy²` + `σ_δ²` + `c_AM`, so each cell's value is an upper bound on that
cell's `c_AM`.

- No cell is negative; quantiles (min, 10, 50, 90 %, max) 0.0061, 0.0178, 0.0462, 0.109, 0.499 °C²;
  11 cells below 0.01 °C², in the tropical Pacific.
- Largest in the Gulf Stream, the Brazil–Malvinas confluence and off Japan, where `σ_δ` (point vs
  footprint) is expected to be largest.
- It bounds `c_AM` from above (≤ 0.006–0.02 °C² in the quietest cells), not from below: a negative
  `c_AM` would show only if it exceeded `σ_buoy²` + `σ_δ²`, which no cell indicates.

## The paper revised: no lower bounds (D89, Task #66, `LOG.md` P749)

`correlated_error_simulation_fig.py` now sweeps r_AM from −1 to 1; the r_AM ≥ 0 points are drawn
first from the same random streams and are unchanged (`run_2026-11-06_correlated_sim_two_sided.txt`).
At r_AM = −0.2: σ_AMSR-E 0.4279 (+7 %), σ_MODIS 0.3377 (+13 %), σ_buoy 0.1974 (−21 %); the
recovered buoy variance is negative for r_AM < −0.52 (true σ 0.40 / 0.30 / 0.25). The smallest-stratum
sampling ±2 SD is smaller than the shift for r_AM ≥ 0.30 or ≤ −0.40 (set by the AMSR-E curve). 29
tagged edits (`%P749`) replace every live lower-bound statement.

## c_AM against r_AM, and sign-free lower limits after all (`LOG.md` P751, `run_2026-11-06_cam_vs_ram.txt`)

`plot_cam_vs_ram.m`, `figures/cam_vs_ram.pdf`. In the simulation of `fig:correlated_sim` the true σ
are fixed, so c_AM = r_AM · 0.40 · 0.30 (a straight line). For the real data the true σ are
unknown; with the recovered variances a, m, b and Equation `eq:tc_bias`, σ_A² = a + c,
σ_M² = m + c, σ_buoy² + σ_δ² = b − c, and c = r·σ_A·σ_M is solved for c at each r_AM.

Because σ_A² and σ_M² share one c, and |r_AM| ≤ 1, c ≥ −a·m/(a + m) (reached at r_AM = −1);
c ≤ b keeps the buoy variance non-negative. Under the same assumption as the upper limits
(`c_AB` = `c_MB` = 0), for either sign of c_AM:

- σ_AMSR-E ∈ [a/√V_AM, √V_AB] = [0.2415, 0.3933] °C (recovered 0.3171);
- σ_MODIS ∈ [m/√V_AM, √V_MB] = [0.1750, 0.3564] °C (recovered 0.2699);
- (σ_buoy² + σ_δ²)^½ ∈ [0, 0.3105] °C (recovered 0.2327);
- c_AM ∈ [−0.0422, 0.0542] °C²; r_AM ≤ 0.38–0.39.

**This corrects P746 and D89**, which gave σ_A ≥ 0.060 and σ_M ≥ 0.023 from sd(A−M) ≤ σ_A + σ_M
and called the lower ends uninformative. That bound treated σ_A and σ_M as free to move apart;
they cannot, since both move with the same c.

## Lower bounds back in the paper (D90, Task #67, `LOG.md` P757)

The sign-free lower limits are stated in the paper: `eq:tc_lower` (§5.3), numbers in §6.2,
brackets in the highlights, abstract, Discussion and Conclusions (`%P757`). σ(A−M) = 0.4164 °C,
recomputed from the filtered table in `run_2026-11-07_sd_AM.txt` (same N = 495,187).

## Bootstrap and stratum values for the lower bounds (Task #68, `LOG.md` P758)

Functions: `sign_free_bounds_numbers.m` (new), `stratum_bootstrap_bounds.m` (three columns added;
its first 170 output lines are identical to `buoy_id_iquam/run_2026-11-05_stratum_bootstrap.txt`).
Run logs `run_2026-11-07_sign_free_numbers.txt`, `run_2026-11-07_stratum_bootstrap.txt`.

- Global, whole-orbit bootstrap (1000, 45,641 orbits): lower σ_A 0.2415 (SD 0.00064), lower σ_M
  0.1750 (SD 0.00065), buoy term ≤ 0.3105 (SD 0.00053) °C; recovered and upper SDs reproduce the
  paper's.
- Night-time rows of `tab:aatsr_comparison`, lower σ_AMSR-E: all 0.232, north of 35°S 0.214,
  south of 35°S 0.373 °C.
- Latitude-band strata (159, 500 resamples): median SD of the lower bounds 0.0044 (A), 0.0048 (M);
  largest 0.0344 (A, day, 70–60°S, N 232); at most 0.023 °C where N ≥ 500. The largest SD of any
  bound or recovered value is still 0.061 (recovered σ_M, DJF 70–80°N, N 296).
