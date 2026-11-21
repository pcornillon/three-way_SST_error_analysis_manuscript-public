# `correlated_uncertainties`

Diagnostic issue folder for **how a correlation between two of the three instruments'
errors biases the three-way σ estimates**, and for how well the bootstrap measures the
uncertainty on those estimates. Task #14; the end product is an appendix to the
manuscript.

It also holds the complementary question — whether the correlation can be **measured**
from the matchups rather than simulated. That is Task #15, and it lives in
`NOTES_estimating_correlation.md`: the algebra, the magnitudes, and a proposed Monte
Carlo, written before any code. Same physics, so the same folder; split it out if it
grows its own code.

**`NOTES_clean_regime_and_delta_c.md` (2026-09-14) reports the first measurements**, on
seven years and 1,918,702 matchups. Two findings bear directly on the two notes above:
the **direct estimator of eq. (2) is confirmed unusable** — the free consistency check
Cov(A,B) = Cov(M,B) fails by +0.24 °C² against a ceiling on c of 0.059, exactly the
sensitivity-mismatch failure `NOTES_estimating_correlation.md` §3 predicts — while a
**differential estimator** that needs no assumption about sensitivities puts the
night-to-day change at **Δc ≲ 0.002 °C²** once the stage-4 wind confound is removed.
Whether c is large and *constant* is untouched by either.

## Functions this issue uses

All scripts live flat in `../Matlab/` (D22), not in this folder.

| Function | What it does |
|----------|--------------|
| `correlated_sigma_simulation.m` | runs Experiment 1–4 — synthetic triples with prescribed σ and AMSR-E–MODIS error correlation, three-way inversion per realization, bootstrap CIs, empirical scatter across realizations |
| `plot_correlated_sigma_simulation.m` | draws one figure per experiment: recovered σ with bootstrap error bars, and the bootstrap-SD vs empirical-SD comparison |
| `three_way_sigma.m` | the manuscript's own three-way inversion; the simulation's fast inner path is verified against it once per case |
| `three_way_toy_simulation.m` | Task #43 — three co-located sensors A, B, C with independent errors and no mismatch, T uniform; checks the inversion recovers the prescribed σ. Generic sensors, **not** AMSR-E / MODIS / buoy |
| `binned_error_correlation.m` | Task #15's Monte Carlo — whether the error correlation can be *measured* by binning on near-constant SST |

## What the experiments are

Instrument 1/2/3 = AMSR-E / MODIS / buoy. Every sweep is 10 points including both
endpoints; each case draws 100,000 triples; each case runs 500 realizations of which 10
are bootstrapped with B = 1000.

| # | `σ_AMSR-E` | `σ_MODIS` | `σ_buoy` | r | true SST |
|---|---|---|---|---|---|
| 1 | 0.30 → 0.63 | 0.15 | 0.18 | 0 | Gaussian |
| 2 | 0.30 → 0.63 | 0.15 → 0.31 | 0.18 | 0 | Gaussian |
| 3 | 0.30 → 0.63 | 0.15 → 0.31 | 0.18 | 0 | **real buoy SSTs** |
| 4 | 0.42 | 0.33 | 0.18 | 0 → 1 | Gaussian |

Renumbered twice on 2026-08-06 — first to six by interleaving a sampled-true-SST variant
after each of the original three, then to four once those variants were measured to be
exact duplicates. Only one was kept, as Experiment 3.

The σ ranges are close to the measured spread of the three-way σ across the six regions
× four seasons of Task #12, in
`../geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md`. Experiment 4's fixed
values are what §7.1's buoy bound implies at a nominal 0.15 °C drifter accuracy (D21).

**Experiment 3 must return exactly what Experiment 2 returns.** In the manuscript's
additive model with unit sensitivities the true SST cancels *pointwise* from every
pairwise difference (`A − M = e_A − e_M`), and the inversion uses nothing but the
variances of those differences. Measured 2026-08-06 two ways: with one fixed set of
error draws, real buoy SSTs (sd 6.70 °C), a Gaussian field (sd 4.99) and a constant
field (sd 0) give the same σ to 5.6 × 10⁻¹⁷ °C; and the full Experiment 3 reproduces
Experiment 2 to 1.4 × 10⁻⁴ °C, within its 500-realization noise.

**That invariance is conditional on `β_i` = 1.** With a sensitivity mismatch δ between
instruments T does not cancel, and `σ_T²` ≈ 45 °C² amplifies it — δ = 10⁻³ leaks
0.045 °C², larger than the correlated-error covariance itself. See
`NOTES_estimating_correlation.md` §on slope mismatch. So Experiment 3 is a null for the
model as written, not for any plausible model.

## Results (all four run, 2026-08-06)

**The bootstrap is honest.** The ratio of the bootstrap standard deviation to the
empirical spread over 500 independent realizations stays within **0.94–1.06** in every
case, for every instrument, in all four experiments — including under strong correlated
error. Wherever the matchups really are independent, the §6.5 bootstrap is measuring
what it claims to measure, which relocates Task #2's concern onto pseudo-replication,
heavy tails, or correlated errors rather than the resampling scheme.

**Experiment 4 reproduces the analytic bias curve**, with `σ_MODIS` turning negative
beyond r = `σ_M`/`σ_A`. Its panel (b) shows a spike in the MODIS uncertainty at that
crossing, which is real rather than numerical: dσ/dσ² = 1/(2σ) diverges as σ → 0.

## Why the realization design matters

With uncorrelated errors the three-way estimator is **exactly unbiased for any σ
triple**, so the recovered σ in Experiments 1–3 must track the input σ by
construction. The central lines carry no information; the error bars are the entire
content. A single realization per case produces a bootstrap CI with nothing to check
it against.

So each case runs `Realizations` (default 500) independent realizations, of which the
first `BootRealizations` (default 10) also get a full bootstrap. The comparison that
matters is the **bootstrap CI width against the empirical standard deviation of the
estimate across realizations**. If the bootstrap is honest the two coincide; if it is
not, the gap is the measurement. This is what connects the issue to Task #2 — *are
the reported bootstrap uncertainties (≲ 0.002 °C, §6.5 / §7.1) too small?*

## Two things to watch in the results

- **Negative recovered variance.** For correlated satellite errors the recovered MODIS
  variance is `σ_M`(`σ_M` − r `σ_A`), which turns negative for r > `σ_M`/`σ_A`. `three_way_sigma`
  returns NaN there; the simulation keeps the **signed** variance so those cases appear
  in the figure instead of vanishing.
- **The true SST cancels.** The three-way inversion uses only variances of pairwise
  differences, so the simulated true-SST field drops out exactly. It is generated
  anyway, to match the formulation in §6.6, but changing its variance changes nothing.

## Relationship to the manuscript

§6.6 (`sec:methodology_correlated`), §7.6 (`sec:results_correlated`) and Figure 8
already report a correlated-error Monte Carlo (2×10⁵ triples, `r_AM` 0 → 1). Experiment
4 substantially duplicates it, in MATLAB and with bootstrap error bars added. Peter's
ruling (2026-08-06) is to go with the new plots because the body is being rearranged
anyway. Correlated-error sensitivity is contribution 2 of the five, and §2 and §7
mirror each other deliberately (D15) — that has to survive the rearrangement.

## Conventions (same as the other `ISSUE_ANALYSES/<issue>/` folders)

- **Scripts** live flat in `../Matlab/`, never in this folder (D22). This README is the
  link back to them.
- **Notes** — `*.md` files in this folder.
- **Session log** — not here; in the repo-root `SESSIONS/`, one `P##` per prompt, plus a
  line per prompt in the root `LOG.md`.
- **Generated `.mat` outputs** go to `~/Dropbox/Data/MODIS_L2/three-way-analysis/`, not
  the repo; `ISSUE_ANALYSES/**/*.mat` is `.gitignore`d. **PNG figures** are written here,
  following the precedent of `../geo_temporal_sigma_analysis/sigma_regions_map.png`; an
  approved figure is copied into `LATEX/figures/` when the appendix is written.
- **Claude runs MATLAB directly** (`CLAUDE.md`, D31): `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "..."`. The plain `matlab` on `PATH` is an expired R2023a and R2025b needs the arm64 prefix; both parts are load-bearing. Long or interactive jobs are still Peter's.
