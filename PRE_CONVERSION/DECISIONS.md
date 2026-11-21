# DECISIONS.md

Key methodological and scientific decisions in the manuscript, with rationale, so a future
session doesn't relitigate settled choices or misread a deliberate one as an oversight.
Each entry: **the decision → why → where it lives → any live tension.**

---

## Scope & framing

### D1. Analyze at Level-2, not Level-3
- **Decision:** run the three-way analysis on the original L2 swath grid for the full AMSR-E
  record (Jul 2002 – Oct 2011), rather than on gridded L3 composites.
- **Why:** L3 remapping averages and re-samples in ways that mask L2 error structure and, for
  MODIS, blend cloud-edge contamination into otherwise-clear cells. L2 is the basis of all
  higher products and the right level for an instrument-plus-retrieval error budget. No prior
  global AMSR-E–MODIS–buoy three-way study had been done at L2.
- **Where:** §1 Introduction, §2 (contributions framing).
- **Payoff:** this is what makes the 3×3 cloud-edge result possible (D9).

### D2. AMSR-E + MODIS + buoy as the triple
- **Decision:** use the AMSR-E–MODIS–buoy combination.
- **Why:** the two satellites fly on the same platform (*Aqua*) with simultaneous overpasses,
  fixing temporal sampling and isolating random measurement error from inter-platform temporal
  mismatch. Buoys supply the independent third source.
- **Where:** §1, §5.
- **Live tension:** AMSR-E and MODIS view the same atmospheric column → their errors are
  plausibly correlated, which violates the three-way independence assumption (see D10).

---

## Datasets

### D3. MODIS = URI MR2019, footprint-convolved, cool-skin corrected
- **Decision:** use the URI **MR2019** L2 product (Cornillon et al.), take the field that has
  been convolved onto the AMSR-E footprint using the Boussidi et al. empirical footprint, and
  apply a cool-skin correction before comparison.
- **Why:** MR2019 fixes bow-tie geometry and re-does quality flags vs. the NASA R2019 source;
  the footprint convolution matches the spatial support of MODIS to AMSR-E (Gentemann 2014 did
  **not** match the areas — cited as a driver of the σ differences); the cool-skin correction
  (Donlon 2002, wind-dependent) brings MODIS skin temperature into AMSR-E's sub-skin frame.
- **Where:** §5.2, §6.2.3.

### D4. AMSR-E = RSS v7, regridded to L2eqa
- **Decision:** RSS v7 retrieval, high-quality flag only, regridded onto the 10 km L2eqa grid.
- **Where:** §5.1, §5.2.

### D5. In-situ = iQuam v2.10, drifting + tropical moored only
- **Decision:** iQuam v2.10, quality-5 reports, restricted to platform types 2 (drifting) and
  3 (tropical moored). Exclude ships, coastal moorings, Argo.
- **Why:** ships/coastal moorings show much larger pairwise STDs (1.0–2.2 °C vs 0.4–0.6 °C) from
  intake contamination / depth ambiguity / shore proximity; Argo is too sparse at Aqua overpass
  coincidence. Matches Gentemann 2014's platform choice.
- **Where:** §5.3.

### D6. L2eqa grid at 10 km, not co-registered with AMSR-E
- **Decision:** average MODIS pixels onto a 10 km equal-area grid aligned to the nadir track;
  accept that L2eqa and AMSR-E grids are not co-registered.
- **Why:** 10 km ≈ AMSR-E sampling interval → cheap footprint convolution, negligible accuracy
  loss; the two sensor geometries (circular MW arcs vs. straight IR scan lines) make exact
  co-registration impossible anyway.
- **Where:** §5.2.

---

## Matchup & filtering

### D7. Iterate over buoys, one matchup per buoy per orbit
- **Decision:** build matchups by iterating over in-situ observations (nearest L2eqa cell within
  25 km and ±3 h, k-d tree + haversine check), so each buoy contributes at most one matchup per
  orbit.
- **Why:** pairing one buoy with many satellite pixels in an orbit injects cross-matchup
  correlation; iterating over buoys removes it. Empirically ~1.003 matchups per unique buoy obs
  (only ~0.3% matched to >1 orbit).
- **Where:** §6.1.
- **Note for the bootstrap discussion:** this controls *within-orbit* duplication but not
  *across-time* repetition of the same buoy or spatial autocorrelation between nearby matchups —
  relevant to the independence assumption the row-wise bootstrap makes (see STATUS §Active thread).

### D8. Four-step filter cascade
- **Decision:** platform-type → 3×3 all-valid MODIS → missing-SST/wind → diurnal-warming, then
  iterative 3σ clip. 77.98M raw → 2.89M final (Table 1).
- **Why:** screens platform contamination, cloud edges, missing data, and diurnal warming in a
  defined order with per-stage accounting.
- **Where:** §6.2.

### D9. Local 3×3 cloud-edge screen instead of aggregate clear-sky fraction
- **Decision:** require all nine cells of the 3×3 L2eqa neighbourhood around the matchup to carry
  a valid convolved-MODIS value; use the count of invalid cells (0–8) as an ordinal cloud-edge
  index.
- **Why:** Gentemann 2014's window clear-sky-fraction threshold accepts matchups whose centre sits
  on a cloud edge while the wider window averages clear. The local screen is sensitive to
  cloud-edge geometry at the single-matchup scale. σ_MODIS rises monotonically with the invalid
  count (0.29 → 0.38 °C) — the paper's central L2-specific result and the explanation for the L2
  vs L3 satellite-ordering inversion.
- **Where:** §6.2.2, §7.3 (Fig. 5).

### D10. Cool-skin correction via Donlon (2002)
- **Decision:** ΔT_cs = −0.14 − 0.30·exp(−WS/3.7), using AMSR-E RSS wind speed; subtract from
  MODIS to reach the sub-skin frame.
- **Why:** MODIS retrieves skin (~10 µm), AMSR-E sub-skin (~mm), buoys bulk (~0.2–1 m). The mean
  depth mismatch is absorbed by the per-instrument d-terms; only its *variability* enters the σ.
- **Where:** §6.2.3.

---

## Estimation & uncertainty

### D11. Iterative 3σ clipping as the headline estimator
- **Decision:** iteratively recompute μ, σ of A−M and trim |A−M−μ| ≥ 3σ to convergence (13
  iterations, removes 2.3%); report iterative-3σ σ values as headline, with **unclipped** and
  **scaled-MAD** as a cross-estimator audit.
- **Why:** the A−M residual is strongly non-Gaussian (kurtosis ≈ 17; ±3σ excess ≈ 4.5×). A single
  3σ pass leaves a heavy-tailed residual; iterating removes it cleanly. σ is stable for thresholds
  2.5–4.0, contracts below 2.0 (eats the core) → 3σ chosen. Iterative-3σ and MAD agree to within
  0.01 °C for the satellites, showing the satellite σ are set by the Gaussian core, not the tails.
- **Where:** §6.4, §7.1 (Figs. 1, 2).
- **Interpretation choice:** the clipped tail is read as *matchup failures / representativeness
  events*, not instrument noise. The unclipped column is reported so a reader can adopt the
  opposite interpretation (heavy tail = instrument error → higher σ).

### D12. Bootstrap 95% CI for sampling uncertainty — **UNDER ACTIVE REVIEW**
- **Decision (as written):** resample the matchup table with replacement to size N, recompute the
  three-way solution, B = 1000, report [2.5, 97.5] percentiles; bootstrap independently within
  each stratum. Explicitly scoped to **sampling variability only**.
- **Why:** attach an honest sampling-noise interval to every point estimate, kept conceptually
  separate from the systematic uncorrelated-error uncertainty (D13).
- **Where:** §6.5, §7.1.
- **⚠ Live tension — this is the thing Peter wants to reexamine.** The i.i.d. row-wise bootstrap
  assumes ~2.9M independent draws; spatial/temporal autocorrelation and shared error make the
  effective sample size much smaller, so the resulting ≲ 0.002 °C CIs are plausibly too tight. A
  block/cluster bootstrap and an explicit comparison against the (much larger) systematic term are
  on the table. See STATUS.md → "Active thread" for the full list of open questions. **Do not treat
  D12 as settled.**

### D13. Correlated-error handled by simulation, σ reported as bounds
- **Decision:** quantify the effect of violating the independence assumption with a Monte-Carlo
  experiment (synthetic triples, cross-correlation r_AM swept 0→1); report satellite σ as **lower
  bounds** and buoy σ as an **upper bound**.
- **Why:** two co-orbital radiometers viewing the same column almost certainly have r_AM > 0, which
  biases both satellite σ low and the buoy σ high (at r_AM = 0.2: −8% / −14% / +18%). Since r_AM is
  not measured here, one-sided bounds are the honest reporting choice.
- **Where:** §6.6, §7.6 (Fig. 8). Estimating r_AM via a fourth independent source (four-way
  collocation) is named as the natural follow-up.

### D14. Equation form follows Tsamalis (2022)
- **Decision:** use the triple-collocation solution form clarified by Tsamalis (2022) and confirm N
  exceeds his sample-size floor in every reported stratum.
- **Where:** §6.3, §6.5, §7.1.

---

## Presentation

### D15. Contributions ↔ results sections kept parallel
- **Decision:** §2 lists five numbered contributions; §7 results subsections mirror them in order.
- **Note:** if you renumber or reorder one, keep the other in sync (§7's intro paragraph maps them
  explicitly).

### D16. GUM terminology used strictly
- **Decision:** *error* / *bias* / *uncertainty* used in the strict GUM senses fixed in §3.
- **Why:** the whole point of three-way analysis is to stop treating in-situ as truth; precise
  terms keep that clear. Preserve the distinction in any edits.

---

## Tooling & verification

### D17. Independent MATLAB reimplementation as a cross-check of the Python pipeline
- **Decision:** build a small, reusable MATLAB toolset that reproduces the analysis directly
  from the `matchups_yyyy.parquet` files, independent of the student's external Python
  notebook, and use it both to verify the published numbers and as the substrate for
  additional three-way analyses. Core pieces: `three_way_sigma.m` (TC decomposition, std/MAD
  estimators, optional iterative clip), `iterative_clip.m`, `build_preclip_matchups.m`,
  `combine_matchups.m`, `filter_matchups.m`, `replicate_table2.m`.
- **Why:** the manuscript's numbers all traced to one external pipeline with no independent
  check (STATUS "Analysis provenance"). A second implementation in a different language, run
  from the raw matchups, is the cleanest way to confirm them and to make new analyses cheap.
- **Result:** the filter cascade (Table 1) and every computed cell of the three-way σ table
  (Table 2) reproduce exactly (cascade counts to the row; σ to all three printed decimals),
  confirming the Python pipeline. Filter definitions used: platform types {2,3}; 3×3 all-valid
  = all nine `l2eqa_modis_3x3` cells non-NaN; missing = any of buoy/AMSR-E/conv-MODIS SST or
  AMSR-E wind NaN; diurnal exclusion = local hour ∈ [10,16] AND wind < 6 m/s; cool-skin per
  D10; iterative 3σ on A−M (A = `l2eqa_amsre_sst`, M = cool-skin-corrected `conv_modis_sst_cs`).
- **Where:** `Claude_diagnostic_analyses/Reproduce_manuscript_tables/Matlab/` (the six `*.m`
  files, as of 2026-07-20). Claude-driven diagnostic work is organised one folder per issue
  under `Claude_diagnostic_analyses/<issue>/` (each with its own `Matlab/`, `*.md` notes, and
  output). Derived parquet datasets live in the matchup data dir; STATUS.md session log
  (2026-07-18).
- **Note:** the MATLAB toolset and the derived parquet files live outside the manuscript proper;
  they support it but are not part of the submission. `filter_matchups.m` predates
  `build_preclip_matchups.m` and duplicates the cascade logic (both verified identical); a later
  cleanup could route `filter_matchups.m` through the shared builder.
