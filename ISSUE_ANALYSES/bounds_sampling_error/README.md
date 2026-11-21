# bounds_sampling_error

**Functions used:** `ISSUE_ANALYSES/Matlab/headline_bootstrap_bounds.m` (calls `three_way_sigma`,
`matchup_source`, `read_matchup_table`); `ISSUE_ANALYSES/Matlab/stratum_bootstrap_bounds.m` (calls
`matchup_source`, `read_matchup_table`).

Peter (Overleaf comments C8, C9, 2026-10-29; `LOG.md` P611): can sampling error carry the
recovered satellite σ below the lower bound, or `σ(A−B)`, `σ(M−B)` above the upper bound of
§6.2? Run 2026-10-29 with `headline_bootstrap_bounds()` — 200 resamples of the post-clip
`pcmask` table (N = 2,484,326), seed 1:

```
sigma_A  0.3206   bootstrap SD 0.00020
sigma_M  0.2685   bootstrap SD 0.00024
sigma_B  0.2323   bootstrap SD 0.00026
sd(A-B)  0.3959   bootstrap SD 0.00023
sd(M-B)  0.3551   bootstrap SD 0.00020
```

Negligible against the `r_AM` bias (≈ 0.026 °C on `σ_AMSR-E` at `r_AM = 0.2`). The bootstrap
treats matchups as independent, which understates the sampling error; a block bootstrap (by
orbit or buoy) has not been run. Quoted in §6.2 as "0.0002–0.0003 °C" and "0.0002 °C".

## Per stratum (2026-11-03, `LOG.md` P676)

Peter: bootstrap `V_AM`, `V_AB`, `V_MB` and see how much sampling moves the bounds.
`stratum_bootstrap_bounds(500, 'pcmask')`: each latitude-band stratum of `fig:hovmoller`
(23 bands; all months × all/day/night, and 4 seasons × day+night pooled; N ≥ 200 → 160 strata,
N = 217 to 187,331) resampled 500 times, seed 1. Each resample recomputes the three pairwise
variances from the same draw, and both bracket ends from them. Full table:
`run_2026-11-03_stratum_bootstrap_bounds.txt`.

```
bootstrap SD over 160 strata     sigA lo  sigA hi  sigM lo  sigM hi  r_max
  median                         0.0016   0.0016   0.0018   0.0017   0.005
  largest (SON, 70°S–60°S, N 217) 0.0223   0.0217   0.0252   0.0115   0.047
```

- The SD falls roughly as 1/√N: 0.022 °C at N = 217, 0.010 at 1,269, 0.005 at 3,823,
  0.0002 for the global set (above).
- In the sparsest stratum the sampling SD of the lower bound is comparable to the bracket
  itself (width 0.062 °C for AMSR-E, i.e. 1.4 × 2 SD); elsewhere the bracket is much wider.
- No stratum has a negative recovered variance in its point estimate.
- **Unmeasured:** the SD of the bracket *width* (the two ends move together within a
  resample, so it is likely smaller than either end's SD), and any block bootstrap — matchups
  are treated as independent, which understates the sampling error.
