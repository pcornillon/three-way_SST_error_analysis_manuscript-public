# DECISIONS.md — `three-way_SST_error_analysis_manuscript`

Key methodological and scientific decisions, with rationale, so a future session does
not relitigate a settled choice or misread a deliberate one as an oversight.
Appended, numbered, never renumbered. Cite them from tasks, status and code comments
by number.

Format per entry: **the decision → why → where it lives → any live tension.**

**D1–D17 are carried forward verbatim from the pre-migration `DECISIONS.md`**
(`PRE_CONVERSION/DECISIONS.md`). They were already in the standard's format and are
cited by number in the manuscript notes, so renumbering them would have broken every
citation. D18–D20 were added by the migration itself.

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

**Superseded in part by D89 (2026-11-06):** the simulation stands; the lower/upper-bound reading does not.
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

### D15. Contributions ↔ results sections kept parallel — RETIRED, see D41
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
- **Where:** `ISSUE_ANALYSES/Matlab/` (the six `*.m`
  files, as of 2026-07-20). Claude-driven diagnostic work is organised one folder per issue
  under `ISSUE_ANALYSES/<issue>/` (each with its own `Matlab/`, `*.md` notes, and
  output). Derived parquet datasets live in the matchup data dir; STATUS.md session log
  (2026-07-18).
- **Note:** the MATLAB toolset and the derived parquet files live outside the manuscript proper;
  they support it but are not part of the submission. `filter_matchups.m` predates
  `build_preclip_matchups.m` and duplicates the cascade logic (both verified identical); a later
  cleanup could route `filter_matchups.m` through the shared builder.

---

## Orbit-position analysis

> D18–D20 were made on 2026-07-23 while writing the annual and seasonal dataset
> generators (Task #9 of the old numbering; see `SESSIONS/2026-07-23_1615_EDT.md`,
> section "Key decisions"). They were recorded only in that transcript, where a later
> session would not have looked, and were promoted here by the 2026-07-31 migration.
> **Two of the three are still awaiting Peter's confirmation** — that is stated in the
> entry rather than quietly dropped.

### D18. The dataset generators drive `matchup_orbit_position_map`, not `orbit_diff_position_map`
- **Decision:** both `annual_orbit_position_datasets.m` and
  `seasonal_orbit_position_datasets.m` bin the **filtered matchup table**
  (`matchups_filtered.parquet`, the headline N = 2,892,670) through
  `matchup_orbit_position_map`. They do **not** use the dense full-orbit script
  `orbit_diff_position_map`, despite the task text having named it.
- **Why:** `matchup_orbit_position_map` is the only script that produces both Figure 1
  (mean A−M / A−B / M−B) and Figure 3 (std of the same), including the buoy pairs —
  which are the two figures being studied. `orbit_diff_position_map` averages dense
  pre-clip fields and has no buoy. Peter settled it directly: *"I want a function that
  will generate the dataset necessary to produce those figures, the function that bins
  the data from the orbits."* Using the dense script would also change what is being
  measured, from the headline dataset to the pre-clip one.
- **Where:** `ISSUE_ANALYSES/Matlab/` —
  `annual_orbit_position_datasets.m`, `seasonal_orbit_position_datasets.m`,
  `matchup_orbit_position_map.m`.
- **Confirmed:** Peter, 2026-07-23, in the clarification exchange quoted above.

### D19. No orbit sub-sampling — every stratum uses all its matchups
- **Decision:** ignore the task's "1000 orbits per year" and "5000 orbits over the
  period". The parquet is read once and filtered per stratum, so each year and each
  season is binned from **all** of its matchups.
- **Why:** sub-sampling to a fixed orbit count would only discard data and inflate
  per-bin noise. There is no cost it avoids — the read happens once either way — and
  the per-bin `count` map already records how well each bin was sampled, which is the
  thing sub-sampling would otherwise have to be reasoned about. The rejected
  alternative is the literal reading of the task, which is why this needs recording:
  someone comparing the code to the task text will think the code is wrong.
- **Where:** `annual_orbit_position_datasets.m`,
  `seasonal_orbit_position_datasets.m`.
- **Live tension — not yet confirmed by Peter.** It was flagged to him on 2026-07-23
  and again in the old `TASKS.md`, and no answer was recorded. Treat it as Claude's
  reading of intent until he says otherwise.

### D20. Seasons are month-of-year composites, so DJF pools December with the *same* year's Jan–Feb
- **Decision:** seasons are selected on the parquet's `month` column —
  DJF `[12 1 2]`, MAM `[3 4 5]`, JJA `[6 7 8]`, SON `[9 10 11]`. DJF therefore pools
  December of year Y with January and February **of that same calendar year Y**, not
  the meteorological winter Dec(Y) + Jan/Feb(Y+1).
- **Why:** month-of-year compositing is the simpler selection and needs no
  year-straddling bookkeeping when a stratum is pooled over the whole record, which is
  how the seasonal generator is used. Over a nine-year record the difference between
  the two groupings is one December's worth of matchups at each end.
- **Where:** `seasonal_orbit_position_datasets.m` (the season → months map), noted in
  its help text.
- **Live tension — not yet confirmed by Peter, and it is a real choice.** For anything
  that reads as a *winter* signal rather than a *December-plus-January-plus-February*
  signal, the meteorological grouping is the defensible one. The switch is a
  one-function change and was deliberately kept easy. **Do not report a seasonal result
  as "winter" until this is settled.**

### D21. Report a two-sided bracket on the satellite $\sigma$, bounded above by the recovered buoy variance

- **Decision:** §7.1 now carries an upper bound alongside the existing "lower bounds"
  hedge. Because a single covariance $c = \mathrm{Cov}(\epsilon^A,\epsilon^M)$ deflates
  both satellite variances and **inflates** the buoy variance by the same amount, the
  recovered $\hat\sigma_{\mathrm{buoy}}$ is itself a meter for $c$. Requiring
  $\sigma_{\mathrm{buoy}}^2 = \hat\sigma_{\mathrm{buoy}}^2 - c \ge 0$ gives
  $c \le 0.059\,^{\circ}\mathrm{C}^2$, hence $\sigma_{\mathrm{AMSR\text{-}E}} \le 0.45$,
  $\sigma_{\mathrm{MODIS}} \le 0.36\,^{\circ}$C and $r_{AM} \le 0.36$. The reported
  bracket is $\sigma_{\mathrm{AMSR\text{-}E}} \in [0.37, 0.45]$ and
  $\sigma_{\mathrm{MODIS}} \in [0.27, 0.36]\,^{\circ}$C.
- **Why:** the paper's hedging was one-sided — it said the satellite values were lower
  bounds without saying how far the truth could lie above them, which leaves a reader
  no way to judge whether the correlated-error caveat is a rounding-level concern or a
  fatal one. It is neither: the bias is capped at about 19 % in $\sigma_{\mathrm{AMSR\text{-}E}}$
  and 34 % in $\sigma_{\mathrm{MODIS}}$. The bound needs no new data and no simulation —
  it follows from the three numbers already in Table~2 — and it is a **hard** limit,
  since exceeding it requires a physically impossible buoy. It also constrains
  §6.6/§7.6, which sweep $r_{AM}$ from 0 to 1: everything above $\approx 0.36$ is
  excluded by the data.
- **Where:** `LATEX/sections/07_results.tex`, the paragraph "A companion upper bound
  from the buoy variance" and Equation~(\ref{eq:tc_bias}); the derivation and its
  numerical verification are in `TASKS.md` Task #14 and
  `ISSUE_ANALYSES/Matlab/binned_error_correlation.m`, whose synthetic population is
  built from exactly this relation and reproduces the headline $\sigma$ to three
  decimals.
- **Live tension:** the bound assumes the correlation is non-negative ($c \ge 0$) and
  that only the AMSR-E/MODIS pair is correlated. A correlated buoy error — a shared
  representativeness term with one satellite, say — would break the second assumption
  and is not covered. The 0.15\,$^{\circ}$C drifter accuracy used for the tighter
  variant is a nominal literature value, not a measurement made here, and the
  representativeness paragraph that follows argues $\hat\sigma_{\mathrm{buoy}}$ is not a
  pure buoy uncertainty at all — which tightens the bound but makes the "true buoy
  variance" being bounded a composite quantity rather than an instrument property.

### D22. Exclude R3 from the reference-SST argument rather than accommodate it

- **Decision:** Appendix A.4 argues that the tropical maximum in $\sigma_{\modis}$ is a
  retrieval effect — atmospheric corruption of the brightness-temperature difference,
  amplified by the reference-SST multiplier. R3 (25$^{\circ}$N–79$^{\circ}$N) does not
  fit: its $\sigma_{\modis}$ runs 0.227–0.298 $^{\circ}$C, overlapping the tropical
  range. The appendix names R3 and excludes it from that argument, rather than
  proposing a mechanism that would rescue it.
- **Why:** `NOTES_for_appendix.md` left the choice open — "exclude R3 from this argument
  or explain it". R3 is the one region that spans both orbit branches (40 % day), so its
  behaviour confounds a latitude effect with a change in day/night sampling, and any
  explanation offered would be unfalsifiable from these data. Excluding it costs one
  region out of six and keeps the argument honest; accommodating it would mean inventing
  a mechanism, which the "never fabricate a rationale" rule forbids.
- **Where:** `LATEX/sections/11_appendix_region_season.tex`, Appendix A.4, the paragraph
  "$\sigma_{\modis}$ is largest in the tropics and smallest at high latitude".
- **Live tension:** R3 holds 674,341 matchups, roughly a quarter of the record, so this
  is not a small exclusion. If the day/night confound were removed by re-cutting R3 into
  its two branches, the argument might be testable rather than dropped — that would be a
  new analysis, not a change to this appendix.

### D23. The appendix goes after the backmatter, and its figures carry no file extension

- **Decision:** `\input{sections/11_appendix_region_season}` sits after
  `10_acronyms` and before the bibliography in `LATEX/main.tex`, matching MDPI's own
  ordering (Abbreviations, then Appendix, then References). The appendix file itself
  carries the `\appendixtitles{yes}` and `\appendix` declarations, so `main.tex` stays a
  bare list of `\input`s. The three appendix figures are included **without a file
  extension** — `\includegraphics{figures/figA1_sigma_regions_map}` — with PNG in place
  today and vector PDF to be dropped in beside them.
- **Why:** the `mdpi.cls` `\appendix` macro resets the figure and table counters and
  re-letters them A1, A2, …, so the appendix must come after everything that numbers
  figures normally. The extensionless include is what makes the raster-to-vector swap
  free: pdflatex resolves `.pdf` before `.png`, so the moment
  `export_appendix_figures` writes the PDFs the manuscript picks them up, with no LaTeX
  edit and no need to delete the PNGs. Converting the existing PNGs was rejected —
  wrapping raster in a PDF container adds no resolution.
- **Where:** `LATEX/main.tex`, the `\input` block; `LATEX/sections/11_appendix_region_season.tex`,
  the three `\includegraphics` calls; `ISSUE_ANALYSES/Matlab/export_appendix_figures.m`.
- **Update, same day:** Peter rendered two of the three himself at 14:48--14:50 EDT.
  `figA1_sigma_regions_map.pdf` and `figA2_sigma_region_season_maps.pdf` are installed
  and the manuscript picked them up with no LaTeX edit, exactly as the extensionless
  include was meant to do; their superseded PNGs were deleted. **`figA3_sigma_scatter_pair`
  is still PNG.** Both new PDFs carry image XObjects (3 and 25) because the underlying
  plots are `image`/`pcolor` --- axes, text and outlines are vector, the coloured fields
  are not, which is the most `exportgraphics` can do for these figure types.
- **Live tension:** `matlab -batch` still fails on this machine with License Manager
  Error \minus 10 (R2023a), so `export_appendix_figures.m` and the `'Format','pdf'`
  branches remain **written but never executed** --- the two PDFs that exist were
  produced by Peter, not by that code. Treat it as unverified until a run confirms it.

### D24. Delete the stale MATLAB-project records, not just the folders they recreate

- **Decision:** the six leftover top-level folders (`bib`, `Claude_diagnostic_analyses`
  and its subtree, `Definitions`, `figures`, `MATLAB_scripts`, `sections`) were removed
  **together with their entries in the MATLAB project store** under
  `resources/project/`: 12 collection-record directories, the 6 Root-`Files` index entry
  pairs in `qaw0eS1zuuY1ar9TdPn1GMfrjbQ/`, and 5 stale `ProjectPath` entry pairs in
  `EEtUlUb-dLAdf0KpMVivaUlztwA/`. `Ref="ISSUE_ANALYSES/Matlab"` is the only search-path
  entry left, which is correct.
- **Why:** deleting the folders alone does not work, and this had already failed twice.
  They were removed on 2026-08-03 and came back; removed again at 14:31 on 2026-08-07
  and were recreated at **14:44:55**, all six in the same second — the signature of the
  MATLAB project restoring its own file list on open. `CLAUDE.md` and `STATUS.md` had
  both recorded "the MATLAB project still lists both" as a known loose end since
  2026-08-03 without connecting it to the recurrence. The records are stale in the
  literal sense: they describe the **pre-2026-08-03 layout**, where `sections/`,
  `figures/`, `bib/` and `Definitions/` sat at the repo root instead of under `LATEX/`.
- **Where:** `resources/project/`. The removal set was verified closed before deleting:
  a walk from each of the six root records collected 12 collection directories, and the
  only references to any of them from outside that set were the 6 index pairs that were
  themselves removed. Afterwards, all 16 surviving collection directories are still
  reachable from `resources/project/root/`, with zero orphans.
- **Live tension:** the MATLAB project store is an undocumented hashed format, and this
  edit was made by reverse-engineering it — **MATLAB could not be used to make the change
  properly, or to confirm the project still opens, because its license has expired on
  this machine (D23)**. If the project misbehaves when it next opens, revert the commit
  that made this change and the store returns intact; the folders will come back with
  it. Two entries left deliberately untouched because they were not asked about and
  cannot recreate anything: `location="main.tex"` and `location="main.pdf"` still point
  at the repo root, where those files no longer live.

### D25. Split "Discussion and Conclusions" into §8 Discussion and §9 Conclusions

- **Decision:** the former combined section is now two. **§8 Discussion**
  (`08_discussion.tex`) keeps the interpretation — the {\Ltwo}--{\Lthree} divergence,
  "where the L2 framework earns its place", and Limitations. **§9 Conclusions**
  (`09_conclusions.tex`) takes the summary of what was done and found, and Future work.
  The `sec:conclusion` label stayed with §9 so existing cross-references still resolve;
  §8 is the new `sec:discussion`. `09_backmatter` → `10_`, `10_acronyms` → `11_`,
  `11_appendix_region_season` → `12_`.
- **Why:** Peter's call, 2026-08-07, asked for while planning Task #20. The immediate
  reason is that Appendix A.3 (the σ_A² + σ_M² ≡ Var(A−M) identity) and A.4 (the
  interpretation of the 24 strata) are being moved out of the appendix and need a home,
  and A.4's four mechanisms would roughly double a section that was written as a tight
  four-paragraph summary. Keeping interpretation and summary in one section made that
  section carry two jobs at once; splitting gives the interpretation room to grow without
  the conclusions growing with it.
- **Where:** `LATEX/main.tex` `\input` block; `LATEX/sections/08_discussion.tex` and
  `09_conclusions.tex`. The roadmap sentence in `01_introduction.tex` was updated in the
  same pass — it described a single section that no longer exists.
- **Live tension:** the paragraph allocation is Claude's reading of "interpretation vs
  summary", not Peter's instruction. In particular **Limitations** could reasonably sit
  in either, and *Future work* is sometimes read as discussion rather than conclusion.
  Move them if the split reads wrong.

### D26. D20 is moot for the whole-record strata: the two DJF definitions select identical data

- **Decision:** keep the month-of-year selection of D20 (DJF = months 12, 1, 2) and keep
  the community-standard **DJF / MAM / JJA / SON** grouping. D20's live tension —
  "do not report a seasonal result as *winter* until this is settled" — is **resolved for
  every result pooled over the full record**, because there the two definitions are not
  merely similar, they are *the same data*.
- **Why:** the record runs July 2002 – October 2011. Enumerating the months each
  definition collects, pooled over the whole record: month-of-year DJF takes
  Dec 2002–Dec 2010, Jan 2003–Jan 2011, Feb 2003–Feb 2011 — **27 months**. Meteorological
  DJF, Dec(Y) + Jan(Y+1) + Feb(Y+1) for Y = 2002…2010, takes exactly the same 27 months.
  The symmetric difference is **empty**. D20 guessed the gap was "one December's worth of
  matchups at each end"; in fact it is zero, because the record begins in July and ends in
  October, so neither end has a partial DJF that the two definitions would split
  differently. The distinction is real only for **per-year** seasonal strata, which the
  24-stratum analysis does not use.
- **Where:** the 24 region × season strata of Task #12
  (`region_season_three_way.m`, `seasonal_orbit_position_datasets.m`) and everything
  downstream of them — Appendix A, and the §6.7 / §7.4 material of Task #20. Verified by
  enumeration, not by argument.
- **Live tension:** this settles the *grouping*, not the *interpretation*. The seasonal
  signal is still hemisphere-dependent — R1, R5 and R6 are southern (68°S–8°S), R3 is
  northern (25°N–79°N) — so a calendar season is local summer in some regions and local
  winter in others, and "JJA" must not be glossed as "summer" without naming the region.
  Task #13 (per-year seasonal trends) **does** use per-year strata, and D20 bites there.

### D27. Split the identity across §7.4 and §8 rather than putting all of A.3 in the Discussion

- **Decision:** Equation~(\ref{eq:tc_identity}) and the bare statement that
  $\sigma_A^2 + \sigma_M^2 \equiv \mathrm{Var}(A-M)$ sit in **§7.4**, immediately before
  Table~\ref{tab:region_season}. The *interpretation* that follows from it — the
  de-constrained $f_A$ coordinates, the region ordering, and the scatter figure — sits in
  **§8 Discussion**.
- **Why:** Peter's instruction was that Appendix A.3 and A.4 go to the Discussion. Taken
  literally that would leave the 24-value table in §7.4 with nothing to stop a reader
  taking the $\sigma_{\amsre}$/$\sigma_{\modis}$ anti-correlation as a physical
  trade-off — the single most likely misreading of the table, and one the appendix
  existed partly to prevent. Splitting keeps the guard adjacent to the thing it guards
  while honouring the instruction for everything interpretive. The §7.4 text is three
  sentences and an equation; it makes no claim, it only removes one.
- **Where:** `LATEX/sections/07_results.tex`, the paragraph "A constraint that must be
  removed before the table is read"; `LATEX/sections/08_discussion.tex`, "Reading the
  stratified $\sigma$ values" and Figure~\ref{fig:sigma_scatter}.
- **Live tension:** this is a deviation from a literal reading of Peter's instruction and
  he may prefer the identity moved wholesale into §8. If so the §7.4 paragraph deletes
  cleanly — nothing later depends on it except the forward reference in
  Table~\ref{tab:region_season}'s caption.

### D28. The two-sided bracket has an elementary derivation: the upper bounds *are* sd(A−B) and sd(M−B)

- **Decision:** §7.1 now gives the second derivation alongside D21's. Under the same
  model $\mathrm{Var}(A-B) = \sigma_A^2 + \sigma_B^2 \ge \sigma_A^2$, so
  $\mathrm{sd}(A-B)$ is an upper bound on $\sigma_{\amsre}$ and $\mathrm{sd}(M-B)$ on
  $\sigma_{\modis}$. These are **identically** D21's limits, not approximately: adding the
  first and third expressions of Equation~(\ref{eq:tc_solution}) gives
  $\hat\sigma_A^2 + \hat\sigma_B^2 = V_{AB}$ exactly, so
  $\sqrt{\hat\sigma_A^2 + \hat\sigma_B^2}$ — D21's bound evaluated at $c=\hat\sigma_B^2$
  — *is* $\mathrm{sd}(A-B)$. Verified numerically: both give 0.4460100896 and
  0.3632478493 °C.
- **Why:** Peter's suggestion, 2026-08-09. It matters because the two derivations rest on
  very different assumptions. D21's needs $c \ge 0$, needs the buoy uncorrelated with
  **both** satellites, and needs the non-negativity argument. The pairwise one needs only
  that the buoy error is not *positively* correlated with the satellite error, and
  **nothing whatever about $r_{AM}$**. The bracket is therefore far more robust than
  D21's route makes it look, and the check is one line of algebra rather than a
  simulation. It also confirms D21 arithmetically from a completely independent
  direction.
- **Where:** `LATEX/sections/07_results.tex`, the closing sentences of the paragraph "A
  companion upper bound from the buoy variance". No existing number or sentence was
  changed; the text is additive.
- **Live tension:** the buoy analogue is much weaker —
  $\sigma_{\textrm{buoy}} \le \min\{\mathrm{sd}(A-B), \mathrm{sd}(M-B)\} = 0.363$ °C
  against the recovered $\hat\sigma_{\textrm{buoy}} = 0.243$ °C, which is already an
  upper bound by Equation~(\ref{eq:tc_bias}). So the pairwise route helps the satellites
  and not the buoy, and §7.1 says so rather than implying a uniform improvement.

### D29. Figure 3 is generated by a Python twin, because MATLAB cannot be run from this shell

- **Decision:** the manuscript's Figure 3 (§6.7, the two-panel
  sd(M−B) / sd(A−B) orbit-position map) is produced by
  `ISSUE_ANALYSES/Python/plot_orbit_sigma_pair.py`, not by the MATLAB function of the
  same name. Both are kept; the MATLAB one's header says plainly which produced the
  committed figure, and their defaults are held in step.
- **Why:** `matlab -batch` fails on `cornillon-laptop` with License Manager Error −10
  even though the interactive licence works, so no MATLAB script Claude writes can be
  run here. §6.7 had been drafted around a "FIGURE PENDING" box and Peter asked for it
  unpended. The cached accumulator
  `matchups_filtered_orbitpos_all_allyr_c8_r64.mat` is v7.3, hence HDF5, hence readable
  with h5py — it holds plain numeric arrays, unlike the region×season matchup cache whose
  MATLAB `table` objects are not readable this way.
- **Verification, not assertion:** the Python twin's pooled standard deviations are
  **0.363** (MODIS−buoy) and **0.446** (AMSR-E−buoy), which reproduce both the
  annotations on the existing `Figure3.png` and the values implied by Table 2's
  three-way solution — `sqrt(0.270² + 0.243²) = 0.3632` and
  `sqrt(0.374² + 0.243²) = 0.4460`. Three independent routes to the same two numbers.
- **Where:** `ISSUE_ANALYSES/Python/plot_orbit_sigma_pair.py`;
  `LATEX/figures/fig09_orbit_sigma_pair.pdf`; `LATEX/sections/06_methodology.tex`.
- **Live tension:** two implementations of one figure can drift. The MATLAB header now
  carries an explicit instruction to keep the defaults in step, but the real fix is to
  retire one of them once MATLAB can be driven from the shell. **Do not assume the
  MATLAB version has ever been executed — it has not.**

### D30. The blanking threshold and colour range for Figure 3 were set on statistical grounds

- **Decision:** `MinCount = 300` and `CLim = [0.25, 0.70]` °C, replacing the 30 and
  [0.3, 0.7] first written.
- **Why:** this figure exists to make a contrast — MODIS flat, AMSR-E structured — and a
  threshold or a colour range chosen by eye could manufacture that contrast, the same
  selection-on-the-outcome trap rejected for the season definition in Task #21. So both
  were fixed by measurement. The relative precision of a standard deviation from *n*
  samples is ≈ 1/√(2n), giving 4.1 % per bin at 300 against 13 % at 30; the median
  occupied bin holds 2250 matchups, so little is lost. The 1st and 99th percentiles of
  the pooled two-panel distribution at that threshold are 0.261 and 0.674, so
  [0.25, 0.70] is that interval rounded outward and saturates 14 of 1960 bins, 0.7 %.
- **Where:** `ISSUE_ANALYSES/Python/plot_orbit_sigma_pair.py` and its MATLAB twin, both
  carrying the reasoning in comments; stated in the Figure 3 caption in
  `LATEX/sections/06_methodology.tex`.
- **Live tension:** `Figure3.png` in `ISSUE_ANALYSES/orbit_position_dependence/` still uses
  [0.3, 0.7] with a **per-panel** percentile stretch. That is fine there, where each panel
  has its own scale, but it clips about a hundred genuinely low MODIS bins once the scale
  is shared — so the two figures are not directly comparable by colour.

### D31. MATLAB can be driven from the shell after all — `arch -arm64` plus R2025b

- **Decision:** the working invocation is
  `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "..."`. Claude can now
  run MATLAB directly, which supersedes the standing convention in `CLAUDE.md` that
  "MATLAB is run by Peter. Claude writes the scripts; Peter runs them and reports back."
- **Why:** the failure was never a licence. Two things stacked. `PATH` in the
  non-interactive shell resolved `matlab` to **R2023a**, whose licence really has
  expired, because `~/.zshrc` — where Peter puts R2025b first — is read only by
  *interactive* shells. Peter moved that line to `~/.zshenv`, which did not help either,
  because this tool's shell does not pick it up. Invoking R2025b by absolute path then
  failed differently: `No MATLAB bin directory for this machine architecture, ARCH =
  maci64`. R2025b ships only `maca64`, and although `uname -m` reports `arm64` the
  MATLAB launcher resolved `x86_64`, so it has to be forced with `arch -arm64`.
- **Where:** used to produce every figure and the bootstrap columns on 2026-08-09.
- **Live tension:** **`CLAUDE.md`'s "MATLAB is run by Peter" line is now wrong and should
  be updated** — proposed, not edited, since `CLAUDE.md` is Peter's. Note also that
  R2025b, not R2023a, is now the version behind every generated result, and that the
  plain `matlab` on `PATH` still resolves to the expired R2023a, so the `arch -arm64` and
  the absolute path are both load-bearing.

### D32. The Python twin of Figure 3 is validated, not merely plausible

- **Decision:** D29's live tension — two implementations of one figure drifting — is
  resolved by measurement rather than by discipline. Running the MATLAB
  `plot_orbit_sigma_pair` under D31's invocation returns
  **exactly** what the Python twin returned: MODIS−buoy range 0.221–0.531 pooled 0.363,
  AMSR-E−buoy range 0.260–0.783 pooled 0.446, and 7 of 980 bins saturating in each panel.
  The committed Figure 3 is now the **MATLAB** output, since MATLAB is the documented
  implementation and the rest of the figure family comes from it.
- **Why:** a reimplementation that cannot be diffed against its original is a liability;
  one that reproduces it to the printed precision on every reported statistic is not.
- **Where:** `LATEX/figures/fig09_orbit_sigma_pair.pdf`, now from
  `ISSUE_ANALYSES/Matlab/plot_orbit_sigma_pair.m`.
- **Live tension:** the Python twin is kept because it is the only route to these figures
  if the MATLAB licence lapses again, but it is now the *secondary* implementation and
  its header should say so.

### D38. Equation (7) carries the three covariance terms, which are then set to zero

- **Decision:** Equation~(\ref{eq:pair_var}) is now written in its general form,
  $V_{AM} = \sigma_A^2 + \sigma_M^2 - 2c_{AM}$ and correspondingly for the other two
  pairs, with $c_{AM} = \mathrm{Cov}(\epsilon^{A},\epsilon^{M})$ and $c_{AB}$, $c_{MB}$
  defined likewise. The text then sets all three to zero to obtain
  Equation~(\ref{eq:tc_solution}), and names which one the paper later relaxes and where.
- **Why:** Peter's call, 2026-08-20. Three of the paper's arguments already depended on
  those terms and each had to reconstruct them after the fact — §7.1 literally instructed
  the reader to *retain a term in Equation (7)* that Equation (7) did not contain, and
  §6.6 and §7.6 sweep an $r_{AM}$ that the equation never named. **The decisive gain is
  that it makes visible an assumption the paper previously relied on silently:** the
  two-sided bracket of §7.1 requires $c_{AB} = c_{MB} = 0$, and that requirement appeared
  nowhere in the manuscript. It is now stated where the assumption is made, together with
  the note that it is not tested here.
- **Where:** `LATEX/sections/06_methodology.tex`, §6.3 — Equation~(\ref{eq:pair_var}), the
  paragraph following Equation~(\ref{eq:tc_solution}), and §6.6's opening sentence, which
  had asserted the same assumption in prose and now refers to the covariances by name.
  `LATEX/sections/07_results.tex`, §7.1 — "retaining that term in Equation~(7)" becomes
  "restoring the covariance $c_{AM}$ that was set to zero in Equation~(7), and keeping
  $c_{AB} = c_{MB} = 0$".
- **Live tension:** it front-loads a complication into the Methodology, and a reader who
  wants the standard triple-collocation form meets the general one first. That is
  defensible here because the uncorrelated-error assumption is this paper's headline
  caveat — it appears in the abstract, §2, §7.1 and §8 — so the one equation where it
  actually lives is the wrong place to hide it. **No number changed**, and
  Equations~(8)--(10) are untouched, Equation~(8) being the solution *under* the
  assumption.

### D39. Symbols in mathematics, words in prose — retire the `SST_{X}` form

- **Decision:** the twelve live uses of `$SST_{AMSR-E}$` and its siblings are replaced by
  the symbols `A`, `M`, `B` defined in Equation~(\ref{eq:tc_model}). The iterative-clip
  display becomes $|A - M - \mu| \ge 3\sigma$ and gains a number,
  Equation~(\ref{eq:iter_clip}); §6.7's prose uses become $\sigma(A-B)$ and $\sigma(M-B)$.
  The long subscripts on $\sigma_{\amsre}$, $\sigma_{\modis}$, $\sigma_{\textrm{buoy}}$ are
  **deliberately kept**.
- **Why:** Peter's call, 2026-08-20, revisiting a change he had made in the other
  direction. `$SST_{AMSR-E}$` is the worst of the available forms — as long as words but
  typeset as mathematics, so it gives neither the compactness of a symbol nor the
  readability of prose. Inside $|\,\cdot\,|$ with a subtraction and a $\mu$ already
  present, and the subscripts set two sizes down, it was materially harder to parse than
  the symbols. `A`, `M` and `B` are not abbreviations here: they are defined in
  Equation~(\ref{eq:tc_model}), two subsections earlier. The document had already settled
  on this convention — 58 live uses of the symbols against 12 of the long form, all twelve
  confined to §6.4 and §6.7.
- **Where:** `LATEX/sections/06_methodology.tex`, §6.4's display and its lead-in, and three
  places in §6.7.
- **Live tension:** the σ subscripts are the deliberate exception, 139 live uses. There the
  subscript is a **label rather than an operand** — nothing is being read off inside an
  expression — and those symbols carry the headline results, where a reader benefits from
  seeing the instrument named. The case for shortening applies to symbols being operated
  on, which is why it stops at the σ subscripts.
- **Numbering:** adding a number to the clip display makes it Equation~(9) and shifts
  `eq:tc_bias` to (10) and `eq:tc_identity` to (11). Verified that **no equation number is
  hard-coded anywhere** — every reference goes through `\ref` — so nothing else needed
  changing. It was also the only unnumbered display left in the manuscript.

### D40. Multi-part display equations get one line per equation, and the acronym macros

- **Decision:** Equations~(\ref{eq:tc_solution}) and~(\ref{eq:tc_bias}), each three separate
  equations previously set on one line, are now `aligned` with one equation per line, in the
  style Equation~(\ref{eq:pair_var}) already used. Equation~(\ref{eq:tc_identity}) is a
  *chain* rather than three statements, so it stays one statement but is broken at the
  second `=` and aligned on both. All literal `\sigma_{AMSR-E}`-style subscripts in §7 are
  replaced by the `\amsre`, `\modis` and buoy macros.
- **Why:** Peter's call, 2026-08-23, "both for consistency and for clarity". The literal
  subscripts were not merely inconsistent but **typographically wrong**: `$\sigma_{AMSR-E}$`
  sets AMSR-E in math italic and renders the hyphen as a **minus sign**, so the subscript
  read as *AMSR minus E*. The macro form sets it upright. Fifteen instances were affected,
  all in `07_results.tex`.
- **Where:** `LATEX/sections/06_methodology.tex` (Equation~8),
  `LATEX/sections/07_results.tex` (Equations~10 and~11 and surrounding prose).
- **Also corrected in passing:** Equation~(\ref{eq:tc_bias}) used a bare $c$ where D38 had
  since given the three covariances names. It now reads $c_{AM}$, matching
  Equation~(\ref{eq:pair_var}) and making explicit that it is the satellite–satellite
  covariance being restored and not one of the other two.
- **Live tension:** three lines cost vertical space, and a reader who wants to compare the
  three solutions side by side now scans down rather than across. That is the right trade
  here because the three differ only by which pairwise variance is subtracted, and stacking
  puts those differences in a column where they can be read off.

### D41. Section 2 splits into scientific and methodological contributions; D15 retired
- **Decision:** §2 is now two subsections — **2.1 Scientific contributions (S1--S4)** and
  **2.2 Methodological contributions (M1--M6)** — replacing the former flat list of five.
  The scientific items are S1 the L2 closure and the L2/L3 satellite-ordering inversion,
  S2 cloud-edge control of `sigma_MODIS` at the single-matchup scale, S3 the across-swath
  structure of the AMSR-E error field and its daytime left--right asymmetry, and S4 the
  latitudinal and seasonal behaviour of `sigma_AMSR-E`. The methodological items are the
  former five plus **M2, the convolution of the MODIS field onto the AMSR-E footprint**,
  which was described in §5.2 and §6.2 but never claimed. Items carry `\label`s and are
  cited as `contribution~\ref{con:...}`, which renders as "contribution S3" / "contribution
  M2", so a renumbering cannot silently desynchronise the text again.

  **This retires D15**, which required §7's subsections to mirror §2's contributions in
  order. That mirroring had already lapsed: of five §7 subsections only two corresponded to
  a contribution, and at positions 3 and 5 rather than 1 and 5. In its place, each §2 item
  names the section that substantiates it, and §7's intro cites the items by label.
- **Why:** the former list presented the *methods* as the paper's contributions, which
  inverts their scientific weight. The characterization of the AMSR-E error field — above
  all the left--right swath asymmetry, which no L3 analysis can see — is the result a reader
  should take away, and it was not in the list of contributions at all. Splitting the list
  also stops the two kinds of claim from competing for the same numbering, which is what
  produced the duplicate "contribution 2" corrected earlier the same day.
- **Where:** `LATEX/sections/02_contribution.tex` (rewritten),
  `LATEX/sections/07_results.tex` (intro paragraph, now citing `\ref{con:...}`),
  `DECISIONS.md` D15 (superseded).
- **Live tension:** §8's "Where the L2 framework earns its place" still calls the cloud-edge
  result "the genuinely L2-specific contribution" and the rest "supporting methodological
  choices". Under D41 the swath asymmetry has an equal claim, and that paragraph has not
  been rewritten — see Task #27.

### D42. The MAD column stays; the buoy reading of it goes

- **Decision:** keep the MAD-based column in Table~3 and the estimator-robustness
  argument built on it for the satellites, but delete the claim that the buoy's
  larger between-estimator spread evidences non-Gaussian structure in the
  buoy-versus-footprint differences. Replace it with the arithmetic explanation:
  $\sigma_{\textrm{buoy}}^{2}$ is a small residual of much larger pairwise
  variances, so it is the most estimator-sensitive entry in the table on
  structural grounds alone. The same claim is deleted where it had propagated
  into §8's Limitations paragraph.
- **Why:** the claim rested on reading a derived residual as if it were a measured
  distribution. Two facts kill it. The MAD estimator is applied to the *pairwise*
  differences (Table 3's caption), so no buoy-specific distribution is ever
  estimated; and the iterative clip is defined on $A-M$ alone (Equation~11), so
  the iterative and MAD columns differ in which variable the robustness acts on
  as well as in estimator. **The rescue considered and rejected:** relocating the
  claim to the pairwise scales, where MAD/iterative ratios of 0.98 (A--M), 0.90
  (A--B), 0.88 (M--B) look like the non-Gaussianity entering through the two
  buoy-containing pairs. That pattern compares MAD on the pre-clip table against
  variance on the post-clip table. Like for like on the pre-clip table the ratios
  are 0.800 (A--M), **0.761** (A--B), **0.813** (M--B) — the two buoy pairs at
  opposite ends of the range, with the satellite pair between them. There is no
  buoy signature; the apparent one is the clip, which bites hardest on $A-M$
  because that is what Equation~(11) trims. Do not re-attempt this argument from
  Table~3 alone.
- **Where:** `LATEX/sections/07_results.tex` (Robustness across estimators),
  `LATEX/sections/08_discussion.tex` (Limitations),
  `LATEX/sections/06_methodology.tex` (§6.4, where the MAD estimator is now
  defined — it previously appeared nowhere in the methodology).
- **Live tension:** a demonstrable claim about non-Gaussian structure is still
  available, but it needs per-pair skewness, kurtosis, SD and 1.4826·MAD computed
  on one table from `matchups_preclip.parquet`. Not done.

### D43. The correlated-error simulation moves from §7.5 into §6.6

- **Decision:** §7.5 *Correlated-error sensitivity* — one paragraph and
  Figure~8 — is merged into §6.6, which already described the simulation. §7
  drops from five subsections to four. The §7 intro and §2's `con:corr` are
  re-cut accordingly.
- **Why:** the simulation is a synthetic sensitivity study, not a result of the
  matchup data, and it has no dependence on §7 at all — Figure~8's caption states
  its inputs (0.40/0.30/0.25 °C) are illustrative and *not* the recovered values.
  Splitting the setup from its result across ten pages cost the reader without
  buying anything. The merge also turns §7.1's forward references to §7.5 into
  backward references. **What it rules out:** the strict mirroring of §2's
  contributions against §7's subsection order (D15, retired by D41) no longer
  holds for `con:corr`, which now points only into §6.
- **Where:** `LATEX/sections/06_methodology.tex` §6.6,
  `LATEX/sections/07_results.tex` (§7.5 deleted, intro re-cut),
  `LATEX/sections/02_contribution.tex`, `LATEX/sections/08_discussion.tex`,
  `LATEX/sections/12_appendix_region_season.tex`.
- **Live tension:** Peter's red note in §2 `con:corr` proposes removing the
  simulation altogether and letting the bracket of §7.1 carry the argument. That
  remains open; the merge was chosen over deletion for now. Equation~(12) and the
  data-driven ceiling $r_{AM} \le 0.36$ are exact where the simulation is
  illustrative, so if length pressure returns, this is the paragraph to cut.

### D44. Correction to D42 — the buoy estimator gap is real, but it is AMSR-E's

- **Decision:** D42's ruling stands — the buoy claim comes out of §7.1 — but two of its
  supporting statements are corrected by direct measurement of the pairwise
  distributions (`ISSUE_ANALYSES/Reproduce_manuscript_tables/pairwise_estimator_stats.md`,
  2026-08-29).
- **What was wrong.** (a) D42 implied the buoy's estimator gap was an artefact of
  comparing pre-clip MAD against post-clip variance. The *pairwise ratio pattern* was;
  the gap is not. On the post-clip table alone MAD gives σ_buoy = 0.165 against 0.243
  for ordinary SD, a ratio of 0.68 where MODIS gives 0.99 and AMSR-E 0.93. (b) The
  replacement text D42 endorsed — σ_buoy is "the most estimator-sensitive number in
  Table 3 on arithmetic grounds alone" — is refuted. The unclipped → MAD change is
  nearly a uniform rescaling of all three pairwise scales (ratios 0.791 ± 0.026), and a
  uniform rescale is exactly the case Equation~(8) does *not* amplify. Removing the
  common part leaves ≈ ±9 %, split equally and oppositely between σ_MODIS (+8.9 %) and
  σ_buoy (−9.1 %). The buoy is one half of a matched pair.
- **What is true instead, and it is the useful part:** the non-Gaussian structure sits in
  the AMSR-E-containing pairs, not the buoy. A−B is the most non-Gaussian difference on
  every measure (MAD/SD 0.761, skewness +1.22, excess kurtosis 19.38) with A−M close
  behind (0.800, +1.08, 17.26); M−B is the least non-Gaussian and the only negatively
  skewed one (0.813, −0.38, 14.88). Both pairs containing AMSR-E carry a positive skew of
  ≈ +1.1; the pair without it does not. That is a warm tail in AMSR-E, and it agrees with
  §6.7's finding that essentially all the geo-temporal variability here is AMSR-E's.
- **A second finding with manuscript exposure.** Equation~(11) clips on A−M alone, and
  post-clip A−M has excess kurtosis 0.13 — Gaussian — while A−B and M−B retain 1.45 and
  2.01. §7.1's "the clip removes the leverage of the tails without eating into the core"
  is therefore demonstrated for A−M only, not for the two pairs the buoy solution leans
  on. That sentence needs qualifying.
- **Where:** `ISSUE_ANALYSES/Matlab/pairwise_estimator_stats.m`,
  `ISSUE_ANALYSES/Reproduce_manuscript_tables/pairwise_estimator_stats.md`,
  `LATEX/sections/07_results.tex` (paragraph still unfixed, held at Peter's instruction).
- **Live tension:** the warm-tail-in-AMSR-E result is new and unclaimed anywhere in the
  manuscript. It may belong in §2 or §8 rather than in the robustness paragraph.

### D45. The iterative-3σ clip is a satellite clip, not an AMSR-E clip

- **Decision:** Table 3's estimator ratios are explained by the fact that the
  Equation-(11) clip on A−M removes ≈95 % of matchups in which *either* satellite
  is the anomalous source and, by construction, 0 % of those in which the buoy
  is. §7.1's *Robustness across estimators* paragraph will be rewritten from
  that mechanism rather than from the amplification argument alone. The
  supporting measurement is
  `ISSUE_ANALYSES/Reproduce_manuscript_tables/estimator_ratio_diagnostics.md`.
- **Why:** measured on the pre-clip table (2,959,813 triples), attributing each
  anomaly to a source from the pattern of robust *z*-scores across the three
  pairwise differences: A-odd 96.1 % clipped, M-odd 94.5 % clipped, B-odd 0.0 %
  clipped. This rules out the reading that the ratios reflect which pair the clip
  was defined on — a Gaussian-null Monte Carlo gives an identical clip-geometry
  ratio of 1.0154 for *both* satellites, against measured 1.2598 and 1.1558, so
  the asymmetry is a statement about the tails. It also rules out reading σ_buoy
  = 0.243 as an estimator-independent value: clipping on M−B instead gives 0.211,
  on A−B 0.206, and on all three pairs 0.199.
- **Where:** `LATEX/sections/07_results.tex` §7.1 *Robustness across estimators*;
  Table 3's caption, which describes the clip without saying what it selects on;
  `ISSUE_ANALYSES/Matlab/{sigma_ratio_bootstrap,outlier_attribution,buoy_clip_gaussianity}.m`.
- **Live tension:** the manuscript reports σ_buoy = 0.243 as the headline. D45
  does not change that number — the headline clip is still the A−M clip — but it
  makes the number harder to defend as *the* buoy value, since three equally
  defensible clip definitions put it 13–18 % lower. Whether §7.1 should say so
  explicitly is Peter's call.

### D46. Anomalous buoy matchups are a scene property, not an instrument property

- **Decision:** the matchups in which the buoy is the odd measurement out are
  attributed to spatial representativeness, not to buoy error, and §7.1's
  representativeness paragraph now has a per-matchup measurement behind it.
- **Why:** the B-odd rate rises 57-fold across deciles of the local 3×3 MODIS
  standard deviation (0.033 % → 1.888 %), against 1.5-fold for A-odd; median 3×3
  SD is 0.431 °C for B-odd against 0.116 °C for clean matchups; collocation
  distance (4.0 km) and time offset (1.5 h) are flat across every category, so
  it is not a matchup-quality effect; and the 2°×2° hotspots are without
  exception western-boundary-current fronts (Grand Banks, Gulf Stream north wall,
  Brazil–Malvinas). Separately, the M-odd hotspots are the Arabian Sea and the
  13–19°N tropical Atlantic dust corridor, which is an aerosol story rather than
  a gradient story and is left unpursued here.
- **Where:** `LATEX/sections/07_results.tex` §7.1 *Representativeness
  contribution to σ_buoy*; `ISSUE_ANALYSES/Matlab/outlier_attribution.m`.
- **Live tension:** the 3×3 MODIS SD is a proxy for the SST gradient, not a
  gradient, and it is computed from the same MODIS field that defines the M-odd
  category — so the M-odd column of the decile table is not independent of its
  predictor. The B-odd column, which carries the argument, is.

### D47. The buoy-pair core is Gaussian; the estimator spread is amplification, not shape

- **Decision:** the spread across estimators in Table 3's buoy row is not read as
  evidence of a non-Gaussian buoy error distribution. D44's correction stands —
  the non-Gaussian structure follows AMSR-E — and this adds that once its own
  tails are cut the buoy pair has the *cleanest* core of the three.
- **Why:** clipped on itself, M−B has skewness −0.02 and excess kurtosis +0.18
  (from −0.38 and 14.88 unclipped), and its central 99 % span is within 4 % of a
  Gaussian of the same SD; both AMSR-E-containing pairs retain skewness +0.11 to
  +0.12. The benchmark is measured rather than assumed: 2,959,813 standard
  normals through the same iterative clip give MAD/SD = 1.0120, not 1. The
  residual estimator gap on the symmetrically clipped table (σ_MAD/σ_SD = 0.861
  for the buoy against 0.967 and 0.978 for the satellites) is accounted for by
  amplification, quantified as summed elasticities ∂ln σ²/∂ln V of 5.90 (buoy),
  3.49 (MODIS), 1.84 (AMSR-E).
- **Where:** `LATEX/sections/07_results.tex` §7.1; `DECISIONS.md` D42, D44;
  `ISSUE_ANALYSES/Matlab/buoy_clip_gaussianity.m`.
- **Live tension:** §7.1 currently says the buoy is "the most estimator-sensitive
  number on arithmetic grounds alone". That is directionally right but omits that
  MODIS is itself 1.9× as sensitive as AMSR-E, which is why D44's point 5 found
  the residual splitting equally and oppositely between MODIS and buoy rather
  than landing on the buoy. The two findings are consistent once the elasticities
  are stated; the word "alone" is what has to go.

### D48. MODIS L2eqa SST is quantized at 0.005 °C; bin widths must be multiples of it

- **Decision:** any histogram of MODIS SST or of a difference built from it uses a
  bin width that is an exact multiple of 0.005 °C, with edges offset by half a
  quantum so no value lands on a boundary.
- **Why:** measured — every value of max−min over the 3×3 L2eqa neighbourhood is
  an exact multiple of 0.005 °C (2,892,670 of 2,892,670; the smallest non-zero
  value is 0.015). A bin width that is not a multiple aliases against that
  lattice and produces a regular comb of spurious peaks. The first version of
  `modis_3x3_range_hist.pdf` used 0.01 °C bins on `linspace` edges and showed
  exactly that comb, which reads as physical structure and is not. This is a
  property of the archive, so it applies to every future histogram of these
  fields, not only to this one.
- **Where:** `ISSUE_ANALYSES/Matlab/modis_3x3_range_hist.m` (`'BinWidth'`
  argument and the `q = 0.005` guard in `draw`); any future binning of
  `l2eqa_modis_3x3`, `l2eqa_modis_sst` or `l2eqa_conv_modis_sst`.
- **Live tension:** none known. The quantum was inferred from the data rather
  than from archive documentation, so if a future product changes the scale
  factor the guard has to be re-measured, not assumed.

### D49. Stratified three-way analyses clip globally, then bin

- **Decision:** when the three-way solution is computed in bins of some index,
  the Equation-(11) iterative-3σ clip is run **once on A−M over the whole
  pre-clip table** and the bins partition the surviving 2,892,670 rows. The clip
  is not re-run inside each bin.
- **Why:** the bins then sum exactly to Table 3's sample and every bin shares one
  clip threshold, so a σ that varies across bins is a property of the bin and not
  of a threshold that moved with it. Re-clipping per bin lets the threshold
  follow each bin's own width, which in a stratification designed to span a wide
  range of widths would remove part of the very signal being measured. The
  reference block of `three_way_by_3x3_range.m` reproduces Table 3 to three
  decimals under this choice (0.374 / 0.407 / 0.349, 0.270 / 0.260 / 0.278,
  0.243 / 0.249 / 0.236 at N = 2,892,670 / 1,162,690 / 1,729,980), which is the
  check that the stratification is a partition of the headline table.
- **Where:** `ISSUE_ANALYSES/Matlab/three_way_by_3x3_range.m` (`'ReClip'`
  argument, default false); any future binned three-way analysis.
- **Live tension:** Figure 5's NaN-count stratification in the manuscript was
  produced by the external Python pipeline, and it is not established here which
  of the two conventions it used. If it re-clipped per bin, Figure 5 and any new
  binned figure are not on the same footing, and that has to be resolved before
  the two are shown together.

### D50. The AMSR-E swath structure is not a point-versus-areal artefact — do not re-test

- **Decision:** the southern daytime right-half-swath excess in σ_AMSR-E and the
  rise of σ_AMSR-E with |latitude| are treated as retrieval or viewing-geometry
  effects, not as spatial-representativeness artefacts. The alternative has been
  measured and is excluded.
- **Why:** the 24-stratum analysis of Table 4 was recomputed on the most
  homogeneous decile of the post-clip table (`dT3x3 < 0.155` °C). That cut removes
  30–43 % of the recovered σ_buoy in every region — so it does bite on
  representativeness — and leaves σ_AMSR-E unmoved: the largest change in any
  region mean is +0.006 °C against a between-region spread of 0.299 to 0.520 °C.
  The R6−R5 JJA contrast, the sharpest feature in the paper, *strengthens* from
  +0.181 to +0.203 °C. The tropical-to-high-latitude ratio is preserved. All 24
  strata retain more than 2,400 matchups, so this is not a sample-size null.
- **Where:** `LATEX/sections/07_results.tex` §7.4 and §8; `DECISIONS.md` D46;
  `ISSUE_ANALYSES/Matlab/region_season_low_dT3x3.m`;
  `ISSUE_ANALYSES/Reproduce_manuscript_tables/region_season_low_dT3x3.md`.
- **Amended 2026-09-01, after the bootstrap was run.** The decile run now carries
  B = 500 CIs, and they refine the claim rather than confirming the loose version
  of it. σ_AMSR-E is *not* statistically unchanged stratum by stratum: 14 of the
  24 strata move by more than two bootstrap SD, up to 0.037 °C and 8.4 SD. What
  distinguishes it from σ_buoy is coherence, not size alone — the σ_AMSR-E changes
  are scattered in sign (13 up, 11 down) and cancel to a mean of +0.0024 °C,
  whereas all 24 σ_buoy changes are negative, every one exceeds 2 SD, and the rms
  is 7.1× larger (0.0975 against 0.0137 °C). The decision stands; the wording it
  licenses is "the homogeneity cut removes a coherent one-signed contribution from
  σ_buoy and leaves σ_AMSR-E reshuffled within noise", not "σ_AMSR-E is unchanged".
- **Live tension:** none outstanding on the sampling side. The remaining one is
  compositional: the retained fraction varies 5.1 % to 17.4 % across strata, so
  the decile re-weights each stratum internally as well as selecting on
  homogeneity.

### D51. The top dT3x3 decile is the other end of the lever, and it strengthens D50

- **Decision:** D50's conclusion is reported with **both** tails of the
  homogeneity distribution, not only the homogeneous one. The evidence is that
  σ_AMSR-E is invariant across the whole range while σ_buoy nearly triples.
- **Why:** the 24 strata were recomputed on the least homogeneous decile as well
  (`dT3x3 ≥ 0.835` °C, N = 289,470, smallest stratum 3,352, B = 500). Region
  means of σ_AMSR-E across the three tables — all matchups, bottom decile, top
  decile — are 0.415/0.419/0.414 (R1), 0.299/0.300/0.291 (R2),
  0.416/0.419/0.423 (R3), 0.327/0.333/0.337 (R4), 0.437/0.435/0.456 (R5) and
  0.520/0.522/0.527 (R6): the largest excursion in any region is 0.021 °C, over
  a 5.4-fold change in the local SST range. σ_buoy over the same three tables
  goes 0.171/0.298/0.482 (R1) and 0.130/0.185/0.290 (R2) — a factor of 2.8 from
  bottom decile to top — and σ_MODIS about 1.5 to 1.9. A one-tailed test could
  be read as a cut that merely removed noise; a two-tailed one cannot.
- **Where:** `ISSUE_ANALYSES/Matlab/region_season_dT3x3_subset.m`;
  `plot_sigma_vs_latitude.m` `'Dataset','all3'`;
  `ISSUE_ANALYSES/Reproduce_manuscript_tables/sigma_vs_season_R6thread_all3.pdf`;
  amends D50.
- **Live tension:** in the top decile σ_buoy becomes the *largest* of the three
  in R1, R3, R5 and R6 — larger than σ_AMSR-E. Under the three-way model that is
  a legitimate result, but it is a strong claim about a drifting buoy and is
  better read as representativeness dominating the residual than as buoy error.
  §7.1's existing hedge covers it; any new text must not drop that hedge.

### D52. σ_buoy is linear in the 3×3 SST range, and the intercept tightens §7.1's upper bound

- **Decision:** the recovered σ_buoy is reported as a linear function of the local
  SST range, σ_buoy ≈ 0.13 + 0.23·ΔT₃ₓ₃ °C, and its intercept is used as a
  **tighter upper bound on the buoy instrument error** than the headline
  σ_buoy ≤ 0.24 °C of §7.1.
- **Why:** applying the three-way solution to each ΔT₃ₓ₃ decile **as its own
  exclusive bin** — not cumulatively — and plotting σ_buoy against the median
  ΔT₃ₓ₃ of the decile gives a straight line. Over deciles 1–9 the fit is
  σ_buoy = 0.1264 + 0.2287·ΔT₃ₓ₃ with R² = 0.9983; including decile 10, which has
  heavy leverage at a median of 1.075 °C, it is 0.1091 + 0.2835·ΔT₃ₓ₃ with
  R² = 0.9774. The intercept is therefore 0.11–0.13 °C depending on that one
  point, against the headline 0.243 °C. Meanwhile σ_AMSR-E over the same ten
  deciles moves only 0.366 to 0.391 °C and σ_MODIS 0.235 to 0.336 °C.
- **Where:** `ISSUE_ANALYSES/Matlab/three_way_by_3x3_range.m` (`'Fit'`, `'Show'`,
  `'XScale'`); `ISSUE_ANALYSES/Reproduce_manuscript_tables/sigma_vs_dT3x3_decile.pdf`;
  §7.1's *Representativeness contribution to σ_buoy* paragraph and its companion
  §6.8. Extends D46 and D51.
- **Amended 2026-09-02, and the linear reading is withdrawn.** Peter objected that
  the curve is visibly convex, and he is right. The consecutive slopes
  dσ_buoy/dΔT₃ₓ₃ across the ten deciles are 0.277, 0.169, 0.181, 0.240, 0.215,
  0.244, 0.240, 0.241, 0.394 — flat near 0.24 through the middle and rising
  sharply at the top. R² = 0.998 was high because the abscissa spans a factor of
  nine, not because the relation is a line; a wide range lets a line score well
  while missing both ends. Splitting the first decile into five equal-count
  sub-bins (N ≈ 38,000–70,000 each) sharpens it further: σ_buoy keeps rising all
  the way down, 0.167 → 0.162 → 0.155 → 0.151 → **0.137** °C at median ΔT₃ₓ₃ of
  0.150 → 0.080, with local slopes of 0.570, 0.183, 0.484 and 0.528 — *steeper*
  than the decile-scale 0.23, not flatter. **There is no flattening anywhere in
  the sampled range**, and extrapolating the local low-end slope from 0.080 °C
  gives an intercept near 0.10 rather than 0.126. The line is therefore kept only
  as a drawn reference; the quantity to report is the measured σ_buoy in the
  lowest bin, 0.137 °C, with the intercept quoted as a range of roughly
  0.10–0.13 °C.
- **Live tension:** the intercept is an **upper** bound on buoy instrument error,
  not an estimate of it and not a lower bound on anything. ΔT₃ₓ₃ is built from
  10 km L2eqa averages, so ΔT₃ₓ₃ = 0 still leaves whatever sub-10 km structure a
  point buoy sees, and that residual representativeness remains inside the
  intercept. The extrapolation also runs below the smallest decile median
  observed, 0.120 °C, so the intercept is not measured — it is read off a line.
  Whether the manuscript should quote a range (0.11–0.13) or only the
  leverage-robust deciles 1–9 value is Peter's call.

### D53. The convexity was an aggregation artefact in decile 10, and it biases upward

- **Decision:** σ_buoy against ΔT₃ₓ₃ is reported on **fixed-width bins**, not on
  equal-count deciles. On fixed 0.05 °C bins the relation is a straight line,
  σ_buoy = 0.118 + 0.244·ΔT₃ₓ₃ over 0.055 to 1.79 °C, R² = 0.9946, rms residual
  0.009 °C and a quadratic term of +0.009 — indistinguishable from linear. D52's
  linear reading is reinstated on that basis and its 2026-09-02 amendment, which
  withdrew it after the deciles looked convex, is itself superseded.
- **Why:** an equal-count bin reports one σ for a range of ΔT₃ₓ₃, and that σ is
  an average of σ² over the bin's own ΔT₃ₓ₃ distribution. Where the bin is wide
  and right-skewed this average sits **above** the σ belonging to the bin's
  median, for two reasons acting the same way: the bin mean exceeds its median,
  and σ² is convex in ΔT₃ₓ₃ so Jensen's inequality adds more. Plotting the result
  at the median then places the point too high. Measured: deciles 1–9 have a
  mean-minus-median of at most 0.005 °C and are immune, while decile 10 spans
  0.835 to 10.285 °C with mean 1.240 against median 1.075. Decile 10 plots
  σ_buoy = 0.435 at 1.075 where the fixed bins give 0.376 at 1.090 — the decile
  point is **0.056–0.059 °C too high**, which is the whole of the apparent
  convexity.
- **Where:** `ISSUE_ANALYSES/Matlab/three_way_by_3x3_range.m` (`'FineWidth'`,
  `'FineMinN'`, `draw_fine`);
  `ISSUE_ANALYSES/Reproduce_manuscript_tables/sigma_vs_dT3x3_fixedbins.pdf`;
  amends D52.
- **Live tension:** the same argument applies to every equal-count stratification
  in this project whose bins are wide in the stratifying variable, including the
  `dT3x3 ≥ 0.835` column of D51, whose bin is decile 10. That column's σ_buoy is
  therefore biased high by roughly the same amount; its σ_AMSR-E, being nearly
  independent of ΔT₃ₓ₃ (fitted slope +0.018 against +0.244 for the buoy), is not
  materially affected, so D50 and D51's conclusions stand.

### D54. Most of the σ_buoy slope is the sampling geometry of a point against nine cells

- **Decision:** the slope of σ_buoy against ΔT₃ₓ₃ is interpreted as
  representativeness — the difference between one point and an areal average —
  and not as anything about the buoy. Roughly three quarters of it is predicted
  by the sampling geometry alone, with no free parameters.
- **Why:** for nine independent draws from a Gaussian of standard deviation *s*,
  the expected range is 2.9700·*s* (measured by Monte Carlo over 2×10⁶ patches;
  it is the control-chart constant *d*₂ for *n* = 9). A patch whose observed
  max−min is ΔT₃ₓ₃ therefore has *s* = ΔT₃ₓ₃/2.970 = **0.337·ΔT₃ₓ₃**, its
  nine-cell mean scatters about the true patch mean with *s*/3 =
  0.112·ΔT₃ₓ₃, and one element differs from that mean with standard deviation
  √(8/9)·*s* = **0.317·ΔT₃ₓ₃**. The measured slope of σ_buoy on fixed-width
  bins is **0.239**, i.e. 0.75 of the prediction. At the top of the range the
  agreement is close to exact: at ΔT₃ₓ₃ = 1.79 °C the geometry predicts 0.568 °C
  and the measured σ_buoy is 0.586 °C, so representativeness accounts for
  essentially all of it. At the bottom it accounts for almost none: at 0.055 °C
  the prediction is 0.017 °C against a measured 0.112 °C.
- **Where:** `ISSUE_ANALYSES/Matlab/three_way_by_3x3_range.m`; the fixed-bin fit
  of D53; §7.1's *Representativeness contribution to σ_buoy*.
- **Live tension:** the 0.75 ratio is not explained, and the two obvious
  corrections pull opposite ways. The nine cells are spatially correlated rather
  than independent, so their range understates *s* and the true prediction is
  *larger* than 0.317 — which makes the gap worse. Against that, the satellite
  value is a footprint-weighted average centred on the matchup cell rather than
  the plain mean of nine, and the buoy lies inside that central cell, so the
  point-minus-areal difference is smaller than √(8/9)·*s* — which is the right
  direction and is the likelier explanation. A two-term quadrature model,
  σ_buoy² = c² + (k·ΔT₃ₓ₃)², was tested and **rejected**: it fits worse than the
  linear form (R² 0.984 against 0.995) and its c = 0.178 °C overpredicts the
  smallest bin by 60 % (0.179 against a measured 0.112). So the constant part
  does not add in quadrature, and why it does not is open.

### D55. Keep an exact-on-gradients interpolant for AMSR-E→L2eqa; the choice costs 0.6 %

- **Decision:** `regrid_AMSRE_to_L2eqa.m` should keep a scattered interpolant that
  is exact on a linear field — `'linear'` for preference, `'natural'` (what it
  uses now) being equally acceptable — and should **not** be changed to nearest
  neighbour. `'cubic'` and `'v4'` are rejected.
- **Why:** two things were measured rather than argued.

  *What each method does to independent noise and to a gradient*, from a source
  field on a unit grid queried at random interior points (12 realisations):

  | method | noise variance retained | σ retained | gradient error |
  |---|---:|---:|---|
  | nearest | 0.993 | 0.996 | 0.291·G per sample spacing |
  | linear | 0.491 | 0.700 | 0 |
  | natural | 0.419 | 0.647 | 0 |
  | cubic | 0.681 | 0.825 | 0 |
  | v4 | 0.634 | 0.796 | 0 |

  On white noise, `'natural'` would report σ_AMSR-E 35 % low. *It does not*, and
  that is the second measurement: the matchup table carries `native_amsre_sst`
  beside `l2eqa_amsre_sst`, and solving the three-way system with each gives
  σ_AMSR-E = **0.3760** native against **0.3737** regridded — a difference of
  **0.6 %**. sd(native − L2eqa) is 0.081 °C. The white-noise penalty does not
  apply because AMSR-E is sampled on a ~10 km grid with ~56 km footprints, so
  adjacent values overlap heavily, their errors are strongly correlated, and an
  interpolant has almost nothing independent to average away.

  So the choice is not decided by noise suppression, which is negligible, but by
  robustness. `'nearest'` introduces an error proportional to the local gradient
  (0.291·G per sample spacing, ≈ 0.10 °C in the top ΔT₃ₓ₃ decile) and would make
  σ_AMSR-E rise with ΔT₃ₓ₃ — destroying the flat-σ_AMSR-E control that D50, D51
  and D54 all rest on. It would also extrapolate across rain-flagged and land
  gaps, which `'linear'` and `'natural'` leave as NaN. `'cubic'` and `'v4'`
  overshoot near sharp fronts, manufacturing extrema in exactly the scenes the
  cloud-edge analysis cares about.
- **Where:** `MODIS_L2/Functions/General_Functions/regrid_AMSRE_to_L2eqa.m`:128;
  `three-way_SST_error_analysis_manuscript` Task #22.
- **CORRECTED TWICE; the original reading was right.** An intermediate amendment
  concluded from the matchup table that the field was nearest neighbour. It is
  not. `verify_amsre_regrid_method.m` settles it at the field level, on the
  operation's own inputs: the group `/Regrid_to_L2eqa` in each URI swath orbit
  file holds `AMSR_E_lon`, `AMSR_E_lat` and `AMSR_E_SST` beside `L2eqaLon`,
  `L2eqaLat` and the stored `L2eqa_AMSR_E_SST`, so the regridding can simply be
  redone. Over six orbits spanning 2006, `'natural'` reproduces the stored field
  to sd **0.0016 °C** every time, against 0.056–0.072 for `'nearest'` and
  0.009–0.022 for `'linear'`. **The archive uses `griddata(...,'natural')`, as
  `regrid_AMSRE_to_L2eqa.m` says it does.**
- **Why the matchup table misled, which is worth remembering.** There,
  `l2eqa_amsre_sst` sits on a 0.01 °C lattice for every row and equals
  `native_amsre_sst` for 53 % of them. Neither is evidence: the matchup file
  quantises on write, and natural-neighbour interpolation evaluated at a cell
  lying close to an AMSR-E sample returns essentially that sample's value, so
  after rounding they agree. The difference distribution is a spike at zero —
  median |d| = 0.0000 — with heavy tails to 0.2 °C, not the smooth spread the
  coincidence argument assumed. **The archive was inspected only after the
  inference had been drawn and reported; it should have been inspected first.**
- **What it costs, now measured rather than bounded.** `amsre_regrid_noise_split.m`:
  var(native − regridded) = 0.00475 + 0.00526·ΔT₃ₓ₃², so the gradient-free part
  is 0.069 °C and the independent per-sample AMSR-E noise is at most 0.049 °C —
  **1.7 %** of σ_AMSR-E's variance, the rest being spatially correlated as 56 km
  footprints on a 10 km grid imply. Solving the three-way system on each column
  gives σ_AMSR-E = 0.3760 raw against **0.3737** regridded: the interpolation
  costs **0.6 %**, consistent with that 1.7 %.
- **Superseded text, kept for the record.** Peter asked
  whether the matchups are in fact using a nearest-neighbour AMSR-E value; the
  answer given at the time was that they are, and it was wrong. Two tests on `matchups_preclip.parquet`: `l2eqa_amsre_sst` lies on
  the archive's 0.01 °C lattice for **100.0 %** of 2,959,813 rows — a natural-
  neighbour interpolation forms weighted averages and would essentially never
  land on that lattice — and it is **exactly equal** to `native_amsre_sst` for
  **53.0 %** of rows, against a chance coincidence rate of order 4 % given
  sd(difference) = 0.093 °C. So the field is a *copy* of an AMSR-E sample, not an
  interpolation. `regrid_AMSRE_to_L2eqa.m` exists and uses `'natural'`, but it is
  not what produced the matchup field.
- **Two consequences.** First, the 0.6 % figure above does **not** measure
  interpolation smoothing — it compares two nearest-neighbour copies that
  sometimes pick different samples, so the white-noise penalty in the table
  remains untested on this archive rather than shown to be negligible. Second,
  the small but real rise of σ_AMSR-E with ΔT₃ₓ₃ is now explained: nearest
  neighbour carries a positional error of 0.291·G per sample spacing, which at
  decile 10 predicts σ_AMSR-E rising from 0.367 to 0.381 against a measured
  0.379 to 0.391. The recommendation therefore **strengthens rather than
  reverses**: moving to `'linear'` would remove a gradient-proportional term that
  is currently inside σ_AMSR-E and conflated with instrument error.
- **Live tension:** the trade is now real rather than free. `'linear'` removes
  the positional term but smooths, and how much it would suppress AMSR-E's own
  noise cannot be measured from the matchup table — it needs the AMSR-E swath.
  Task #22 is answered on provenance (nearest neighbour) but its consequence is
  not settled.

### D56. The three-way analysis uses the nearest-neighbour AMSR-E field, not the natural one

- **Decision:** the AMSR-E value in `matchups_v2` — and therefore in every number
  this manuscript reports — is `amsreSST_on_modis` from the RSS `.mat` file, which
  is a **nearest-neighbour** regridding. It is *not* the natural-neighbour field
  `/Regrid_to_L2eqa/L2eqa_AMSR_E_SST` that the same orbit's `.nc4` carries and
  that `regrid_AMSRE_to_L2eqa.m` produces. The manuscript must say which field it
  used, and the discrepancy has to be resolved before submission.
- **Why:** Peter's `MODIS_L2/ISSUE_ANALYSES/Matlab/regridding_of_AMSR_E.m`, run
  here and reproduced exactly, shows at one point that
  `l2eqa_amsre_sst` = 25.1100 = `amsreSST_on_modis` (`.mat`, nearest) while the
  `.nc4` `L2eqa_AMSR_E_SST` = 25.1250 and a recomputed natural-neighbour value is
  25.1251. Checked at scale over all 780 matchups of orbit 003521, indexing the
  L2eqa grid by (`l2eqa_col`+1, `l2eqa_row`+1): sd(parquet − `.mat`) = **0.0000**
  against sd(parquet − `.nc`) = 0.0756 °C.
- **Where:** `matchups_v2/*.parquet` column `l2eqa_amsre_sst`; every σ in this
  manuscript; `LATEX/sections/05_datasets.tex`, whose description of "the {\rss}
  {\amsre} {\sst} field regridded to the {\ac{L2eqa}} grid" reads more naturally
  as the `.nc` field than as the one actually used. Supersedes the second
  amendment of D55; D55's *first* reading was right about the analysis input and
  its correction verified the wrong field.
- **Live tension:** how much this matters, and what it would cost to change.
  **Cost is low** — the natural-neighbour field already exists in every `.nc4`, so
  nothing needs regridding; the matchup extraction has to read
  `/Regrid_to_L2eqa/L2eqa_AMSR_E_SST` instead of the `.mat` variable, and the
  matchups have to be rebuilt. **Effect is bounded**: sd(natural − nearest) =
  0.076 °C at the field level, so at most 0.076²/0.374² = 4 % of σ_AMSR-E's
  variance, about 2 % in σ, and in the direction of lowering it. The more
  consequential change is that σ_AMSR-E's slope against ΔT₃ₓ₃, currently +0.018,
  should go to about zero — which would strengthen rather than weaken the flat-
  σ_AMSR-E control that D50, D51 and D54 rest on. Also unchecked: whether
  `l2eqa_amsre_wind_speed`, used by the cool-skin and diurnal-warming filters,
  came from the same `.mat` source.

### D57. Do not restart the rebuild for the longitude defect; fix it into a new parquet generation later

- **Decision:** the natural-neighbour rebuild running on `satdat1` **continues
  unchanged**. The longitude-convention defect in `regrid_AMSRE_to_L2eqa.m`
  (Task #33) is not fixed now and the run is not restarted. Peter keeps writing
  against the current numbers; the fix is applied later, the orbit regrid and the
  matchups re-run, and the result written **to a new parquet filename** rather
  than over `PCC-matchups_natural/`. The two generations then coexist and the
  manuscript's numbers are swapped in when the second one exists.
- **Why:** because the defect costs matchups and not σ, measured rather than
  assumed (`lost_rows_sigma_impact.m`, 2002). Two routes by which a fix could have
  moved the estimates, both bounded far below the reported precision:
  removing **all 405** post-cascade rows the natural-neighbour field drops moves
  σ_AMSR-E by **−0.0016 °C** (σ_MODIS −0.0001, σ_buoy −0.0004), and the
  branch-mismatch share of those rows is about a quarter, so a fix is worth
  ≈**0.0004 °C**; separately, excluding every post-cascade row whose AMSR-E value
  sits more than 0.5 °C from the direct-index `native_amsre_sst` — 104 rows of
  61,342, with none beyond 3 °C — moves σ_AMSR-E by **−0.0006 °C**. The
  manuscript reports σ to 0.01 °C, so both are more than an order of magnitude
  below the last reported digit, and two orders below the 0.0032 °C that the
  nearest→natural change itself produces. **No reported σ and no discussion
  changes.** What *does* change is N, and N is already changing because of the
  rebuild, so the fix only makes the new N slightly larger than the unfixed
  rebuild's.
  The new filename is what makes this safe: overwriting would leave no way to tell
  which generation a given result came from, and the two differ in N.
- **Where:** `DOCS/matchup_rebuild_spec.md`; the output directory
  `PCC-matchups_natural/` on the `MODIS_L2_Orbits` share; Task #33 (the defect,
  deferred not closed) and Task #32 (the all-years validation, which will run on
  whichever generation exists); the filter-cascade table and every `\num{}` N in
  `LATEX/sections/06_methodology.tex`. The fix itself is in the `MODIS_L2` repo,
  not this one.
- **Live tension:** the σ bound is measured on **2002 only**, a half year. The
  mechanism is geometric — which 360° branch each field's unwrapping happens to
  sit on — so there is no reason to expect a different sign or scale elsewhere,
  but the other nine years are unmeasured. Also unresolved: 1 of 25 sampled *kept*
  rows showed a branch mismatch, meaning a stored value was produced with no
  AMSR-E sample within 100 km of the query in the frame `griddata` used. One row
  cannot distinguish "rare" from "4 %"; the |new − native| ceiling above is what
  bounds the damage, not a direct count.

### D58. The stratified 1 km MODIS work uses `regridded_sst_center` only

- **Decision:** the 1 km three-way analysis (Task #34) carries
  **`regridded_sst_center`** alone through every stratification — cloud-edge
  index, day/night, latitude, season. `SST_In_center` was run once, at 2002, for
  comparison and is kept in the issue README as a reference point, but it is not
  carried forward.
- **Why:** `regridded_sst_center` comes from `regridded_sst`, the URI MR2019 field
  that the manuscript's footprint-convolved *M* is itself built from, so the 1 km
  and convolved numbers differ **only in spatial scale** — which is the whole
  point of the exercise. `SST_In_center` differs in provenance *and* in quality
  masking (the search requires 0 ≤ `qual_sst` ≤ 1) *and* lands on a different
  pixel, its search running against a geolocation up to 0.15° away, so any
  difference it shows is three things at once. It is also measurably the noisier
  *M* — σ_MODIS 0.3691 against 0.3410 °C under the full cascade at 2002, and
  0.4188 against 0.3638 without stage 2 — despite landing **closer** to the buoy
  (81.2 % within 1 km against 68.0 %, median 0.55 km against 0.61 km), so the
  geometry cannot explain the gap and the confound cannot be resolved with what
  the parquet carries. Running both through every stratum would double the work to
  produce a second number nobody could interpret.
- **Where:** `ISSUE_ANALYSES/Matlab/three_way_1km_modis.m`, whose second argument
  selects the field — `three_way_1km_modis(yr,'regridded')` is the form to use;
  `ISSUE_ANALYSES/one_km_modis_three_way/README.md`, which keeps both analyses and
  the cross-comparison; Task #34.
- **Live tension:** the field-versus-mask confound is recorded, not settled.
  Separating them needs `SST_In` without its quality mask or `regridded_sst` with
  one, and neither is in the parquet — so if the quality masking ever becomes the
  question rather than an aside, this decision is the thing to revisit.

### D59. The ten-year natural-vs-nearest comparison is run per year, not pooled
- **Decision:** Peter's answer to the ask carried from `satdat1` on 2026-09-26: run
  `compare_natural_vs_nearest_sigma.m` once per year for 2002–2011 — ten independent
  comparisons, each with its own per-year iterative-3σ clip. The pooled form, with a
  single ten-year clip matching the manuscript's published convention, is **not** run
  now and is not ruled out later.
- **Why:** the per-year form already exists and takes ~10 minutes, against a modified
  script and ~40 GB of memory for the pooled clip. It is also the only form that shows
  how the nearest→natural change varies across the record, which is what the 2002-vs-2010
  coverage divergence (16.5 % net loss against 9.9 %, with the *gained* count two orders
  of magnitude larger in 2010) makes worth seeing. What it rules out is using these
  numbers as a replacement for the published σ: the clip is per-year, so
  Task #32's remaining pooled item stands open.
- **Where:** `ISSUE_ANALYSES/Matlab/compare_natural_vs_nearest_sigma.m` (its header
  already flags the per-year clip); Task #32's "Remaining" section; the ten
  `three-way-analysis/natural_vs_nearest_sigma_<yyyy>.mat` outputs.

### D60. Keep the paper a three-way of all three sources; AMSR-E is the emphasis, not the frame
- **Decision:** the manuscript stays a three-way comparison reporting error estimates for
  AMSR-E, L2eqa MODIS and the buoys alike. AMSR-E is the paper's focus by subtext and
  emphasis, not by restructuring (Peter, 2026-09-27, session `3c925aba`).
- **Why:** proposed in the same session was an AMSR-E-first reframe, with the MODIS
  cloud-edge result demoted to method and buoy–satellite mismatch promoted to a scientific
  contribution. Peter declined it. What it rules out is rewriting §2, §8 and §9 around
  AMSR-E alone; D41's S1–S4 / M1–M6 split stands.
- **Where:** `LATEX/sections/02_contribution.tex`, `08_discussion.tex`,
  `09_conclusions.tex`; Task #27.
- **Live tension:** `CLAUDE.md` still calls the MODIS cloud-edge result "the one idea
  that makes this tractable", and §8 calls it "the genuinely L2-specific contribution" —
  a stronger MODIS emphasis than "focus on AMSR-E" implies.

### D61. Move the 1 km MODIS error analysis to a second manuscript
- **Decision:** the analyses that work at the 1 km MODIS scale leave this manuscript and
  become a separate paper (Peter, 2026-10-01, session `48e37de8`, P13). Paper 2 takes the
  1 km three-way (Task #34), the MODIS scale optimum (Task #35), the sub-footprint
  skewness and its cloud stratification (Task #41) and the scale-mismatch decomposition
  of `DOCS/three_way_algebra.md` §3. **This paper keeps** the 3×3 L2eqa cloud-edge index,
  which works at 10 km, and anything found about AMSR-E itself (the clear-sky warm tail,
  if it holds).
- **Why:** D60 keeps this paper a three-way of AMSR-E, L2eqa MODIS and buoys. The 1 km
  results are about MODIS at pixel scale: at night, in fully clear 9×9 blocks, buoy minus
  1 km MODIS is symmetric (p1/p99 +0.004 ± 0.020), and its cold tail grows steadily with
  the number of invalid pixels nearby (to +0.280). That is strong enough to lead a paper
  and too much to sit inside this one. Rejected: folding it into this paper as a section,
  and folding it into `MODIS_L2_Manuscript`, a dataset-descriptor paper whose evaluation
  only has to show the modifications did no harm.
- **Where:** `PENDING-TASKS.md` rows for #34, #35, #41; Task #42; 
  `ISSUE_ANALYSES/subfootprint_skewness/`, `ISSUE_ANALYSES/one_km_modis_three_way/`.
- **Live tension:** the two papers' cloud results must not read as the same claim — this
  one says cloud edges raise `σ_MODIS` at 10 km; paper 2 says why, at 1 km. Paper 2's home
  (new repository or `MODIS_L2_Manuscript`) is not decided. And every MODIS field in the
  matchups is built from the *corrected* mask of the modified archive
  (`build_and_fix_orbits.m`, `fix_mask` defaults to 1, verified in source but not
  against the production job settings), so the 1 km results describe R2019M, not R2019,
  until they are rerun with the original `qual_sst` mask.

### D62. Paper 2 gets its own repository when this paper is ready; MODIS_L2 gets a small evaluation subset
- **Decision:** the 1 km MODIS error paper of D61 will be a new three-way 1 km project in
  its own repository, created **when this manuscript is ready to submit**. Until then its
  analyses stay in this repository's `ISSUE_ANALYSES/`. `MODIS_L2_Manuscript` takes a
  small subset of them as an evaluation of the modified archive (R2019M) against R2019
  (Peter, 2026-10-01, session `48e37de8`, P14).
- **Why:** a repository with no text would be one more place to keep in sync while the
  scripts and caches live here. The dataset paper still needs an evaluation, not just a
  description, and the matchups are the natural instrument for it. Rejected: putting the
  1 km paper inside `MODIS_L2_Manuscript`, which is a dataset descriptor and already long.
- **Where:** Task #42; `PENDING-TASKS.md` #42 row.
- **Live tension:** the evaluation needs the original R2019 SST and `qual_sst` on a 9×9
  neighbourhood in the matchups. R2019 swath pixels are not contiguous squares on the
  ground because of the bow-tie overlap, so a 9×9 array block in the original swath is not
  the same patch of ocean as the 9×9 block of `regridded_sst`. How to define a
  comparable neighbourhood has to be worked out before the matchups are extended.

### D63. Regenerate the manuscript's numbers and figures in MATLAB, from the `_lonfix` matchups

- **Decision:** Peter, 2026-10-07 (session `8c9efa46`, P13): Task #38's swap to the
  natural-neighbour field is done by regenerating every number, table and figure in
  MATLAB (D31) from `PCC-matchups_natural_lonfix/`, building on the D17 cross-check code.
  The external Python pipeline is **not** re-run. The 2006–2008 coverage step left open
  in Task #32 is diagnosed in parallel, not first. The work runs on `cornillon-laptop`
  (128 GiB, enough for the ~40 GB pooled clip), started on Peter's word.
- **Why:** D17 already reproduces Table 1 and Table 2 exactly from the raw parquets, so
  the MATLAB path is validated, and Claude can run it directly; the Python pipeline is
  outside this repo and would leave the swap waiting on someone else. The coverage step
  touches about 1.7 % of rows in 2008–2010, too few to hold up the swap.
- **What it rules out:** the published numbers having the Python pipeline as their
  source. After the swap, MATLAB scripts in `ISSUE_ANALYSES/Matlab/` are the provenance of
  every reported number, so `CLAUDE.md`'s "the σ values … come from an external Python
  pipeline" stops being true.
- **Where:** Task #38; Task #32 "Remaining"; `ISSUE_ANALYSES/Reproduce_manuscript_tables/`;
  `CLAUDE.md` "Layout".
- **Live tension:** whether every figure 1–8 has a MATLAB plotting equivalent is
  unchecked; any that does not has to be written, and Arup should know the provenance
  changed.

### D64. Keep the six orbit-position strata exactly as drawn; recompute only what falls inside them

- **Decision:** Peter, 2026-10-08 (session `8c9efa46`, P21): under Task #38 the six
  region boundaries of Table 2 (`tab:strata`) stay exactly as they are — the across-track
  split at bin 14/15, the along-track rows 52, 42, 20, and R4's column-dependent lower
  contour. Only N, σ(A−B) and everything computed within the strata are recomputed on
  the `_lonfix` matchups.
- **Why:** the boundaries were drawn by eye on the nearest-neighbour σ(A−B) map. Redrawing
  them on the natural-neighbour map would re-fit the stratification to the data it is
  then used to describe, and would make the before/after comparison of Table 4
  impossible to read as a change in the AMSR-E field alone.
- **What it rules out:** redrawing the regions on the `_lonfix` σ(A−B) map; any text
  saying the boundaries were placed on the map shown in Figure 4 must be checked once
  that figure is regenerated, since it will then show the natural-neighbour field.
- **Where:** `define_sigma_regions.m`, `sigma_regions_c8_r64.mat`; §6.7 of
  `06_methodology.tex`; Tables 2 and 4; Figures 4, 11, 12.

### D65. Table 2 and everything pooled over the record use all ten years, 2002–2011

- **Decision:** Peter, 2026-10-08 (session `8c9efa46`, P23): the regenerated Table 2
  (`tab:strata`) takes both N and σ(A−B) over all ten years. The published table took
  σ(A−B) from `define_sigma_regions.m`'s default pool of 2003–2010 and N from all years.
- **Why:** one table should describe one set of matchups, and Table 4 already uses all ten
  years. The partial years were checked (2026-10-08): 2002 and 2011 supply 10–16 % of each
  season's matchups, and dropping them moves no σ in Table 4 by more than 0.008 °C, against
  differences between strata of 0.1–0.3 °C; Table 2's σ(A−B) moves by at most 0.005 °C.
- **What it rules out:** the 2003–2010 pool for any reported number; whoever runs
  `define_sigma_regions.m` for the manuscript passes `'Years', 2002:2011`.
- **Where:** `define_sigma_regions.m`, `run_lonfix_tables.m`, Table 2 and §6.7 of
  `06_methodology.tex`; `ISSUE_ANALYSES/lonfix_regeneration/README.md`.

### D66. The study period is Sep 2002 – Aug 2011: nine complete years of whole seasons

- **Decision:** Peter, 2026-10-08 (session `8c9efa46`, P25): every regenerated number,
  table and figure uses matchups from September 2002 through August 2011, SON 2002 through
  JJA 2011. This supersedes D65's period (all of Jul 2002 – Oct 2011); D65's other rule, one
  pool for N and σ(A−B) in Table 2, stands.
- **Why:** seasons are pooled by calendar month, so the full record counts July, August,
  September and October ten times and every other month nine, which over-weights those
  months inside JJA and SON. Trimming gives every season 27 months, nine of each. Measured
  before deciding (2026-10-08, `season_trim_check.m`): Table 4 moved by at most 0.0042 °C and
  Table 3 by at most 0.0002 °C, at the noise floor, for 62,821 matchups (2.1 %).
- **What it rules out:** "the full AMSR-E record" as the study period in the text; Jul–Aug
  2002 and Sep–Oct 2011 in any reported number. It does not balance years: the per-year
  count still varies about sevenfold.
- **Where:** `matchup_source.m` (`period`), `read_matchup_year.m`, `run_lonfix_all.m`;
  §6.1 and §6.7 of `06_methodology.tex`, the abstract, the Hovmöller caption.

### D67. Figure 8 (`cloud_proximity`) clips within each bin, pending Arup's check

- **Decision:** Peter, 2026-10-09 (session `8c9efa46`, P28): Figure 8 (`cloud_proximity`)
  and the numbers taken from it use the iterative 3σ clip on A−M applied separately within
  each 3×3 invalid-cell bin (`plot_cloud_proximity.m`). Arup is recreating the figure from
  the `_lonfix` parquets independently; Peter will compare the two.
- **Why:** the published values could not be reproduced on v2 under 12 combinations of
  diurnal cut, cool-skin correction and clip mode (`cloud_proximity_hypotheses.m`), and the
  Python code that made them is not available. The within-bin clip makes the bin with no
  invalid cells equal the headline Table 3 sample exactly.
- **What it rules out:** carrying over the published 0.287 → 0.379 °C; a single clip pooled
  over all bins.
- **Where:** `plot_cloud_proximity.m`, Figure 8 and the abstract's cloud-edge numbers.
- **Live tension:** Arup's independent figure may disagree; if it does, this is revisited.

### D68. §6.7's within-region spread uses bins with at least 200 matchups, and says so

- **Decision:** Peter, 2026-10-09 (session `8c9efa46`, P36): the §6.7 statement of how much
  the six strata reduce the spread of per-bin σ(A−B) is computed over orbit-grid bins holding
  at least 200 matchups, and the text states the threshold. On `_lonfix` (D66): 0.052 within
  regions against 0.108 °C over the occupied grid; R3 0.375–0.823 °C.
- **Why:** with the 10-matchup minimum that defines the regions, the sampling sd of a per-bin
  sd (≈ σ/√(2(n−1)), about 0.11 °C at n = 10) is as large as the effect being described. At 200
  it is about 0.023 °C. The threshold drops 104 bins holding 0.30 % of matchups, all at the
  polar turn-arounds and grid ends, and touches nothing but this statistic. The published
  values are reproduced on v2 to within 0.003 °C at this threshold, so it is very likely what
  was used.
- **What it rules out:** quoting the spread with sparse bins included.
- **Where:** `unscripted_text_numbers.m` (part `spread`, needs a `MinCount` option), §6.7 of
  `06_methodology.tex`.
- **Live tension:** Peter's view is that the reference on three-way sample size also supports
  it. Tsamalis's recommended minimum, quoted in §7.1, is 500 triplets for a three-way solution,
  which is higher than 200 and is for a different quantity (this is a pairwise sd). Cite the
  sampling-error argument rather than Tsamalis, or reconcile the two, when the sentence is
  written.

### D69. §5's platform comparison uses the traced, recomputed values

- **Decision:** Peter, 2026-10-09 (P36): §5's "1.0–2.2 °C" (ships, coastal moorings) and
  "0.4–0.6 °C" (drifters, tropical moorings) are replaced by values recomputed on the
  `_lonfix` matchups with every cascade stage except the platform filter, no clip, and the
  base is named. AMSR-E − buoy: ships and coastal moorings 1.06–1.11 °C against 0.32–0.52 °C;
  MODIS − buoy 0.60–0.78 against 0.35–0.40 °C. Peter will ask Arup where the published range
  came from.
- **Why:** no matchup base reproduces 1.0–2.2 on v2 (largest value 1.53; four nested bases,
  `platform_sd_variants.m`); the recomputed values are traceable and support the same
  exclusion argument.
- **What it rules out:** keeping the untraced range.
- **Where:** §5 of `05_datasets.tex`; `unscripted_text_numbers.m` (part `platform`).

### D70. The published Figure 8 used a one-pass clip; it is not reproduced, and the text's iterative clip stands

- **Decision:** the published Figure 8 (`cloud_proximity`) values are not to be reproduced.
  Arup's notebook `ISSUE_ANALYSES/Figure_8/fig05_cloud_proximity.ipynb`, run on v2, gives
  them exactly (bin 0 0.4001 / 0.2866 / 0.2392, bin 8 0.4229 / 0.3795 / 0.2790), and the
  only difference from our MATLAB is the clip: **a single pass** of |A−M − mean| < 3 sd,
  with mean and sd pooled over all 7.22 M rows of bins 0–9. The manuscript says iterative
  in three places (§6.4, §7.3, the Figure 8 caption), and §6.4 rejects the single pass
  explicitly, so the text is right and the published figure was not made by the method it
  describes. D67's within-bin iterative clip stays until Peter decides the open question below.
- **Why:** measured 2026-10-09 by `ISSUE_ANALYSES/Python/fig8_clip_variants.py` on the v2
  cloudbin table, which is row-for-row Arup's population. Bin 0 σ_AMSR-E: one pass pooled
  0.400; iterative pooled 0.382; iterative per bin 0.374. `cloud_proximity_hypotheses.m`
  missed it because all 12 of its combinations iterate. Write-up:
  `ISSUE_ANALYSES/Figure_8/README.md`.
- **What it rules out:** the one-pass clip for any reported number;
  `plot_cloud_proximity.m`'s new `'ClipMode','onepass'` exists only to reproduce Arup.
- **Where:** `plot_cloud_proximity.m`; Figure 8 and its caption; §7.3; the abstract and §2
  cloud-edge numbers (0.27 → 0.37 °C under D67).
- **Live tension:** pooled against per-bin iterative clipping is a science choice and is
  Peter's. Pooled applies one threshold to every bin; per bin adapts it to each bin's
  spread and may trim cloud-edge tails that are the signal. On v2 it moves bin 8 σ_MODIS
  from 0.354 (pooled) to 0.373 (per bin); the pooled iterative clip has not been run on
  `_lonfix`.


### D71. Attribute each idea twice: who originated it, and who did the work

- **Decision:** Peter, 2026-10-12 (session `598b5e5a`, P2): the Task #47 attribution gives
  every idea two estimated h/c splits — the *idea* (origination; asking for an analysis
  counts toward the asker, a result Claude found and proposed counts toward Claude) and
  the *work* (analysis, drafting, revision). Each row also says who did each of the three,
  and the appendix carries one overall CRediT statement for Claude.
- **Why:** either split alone misleads. Idea-only hides that after 2026-07-21 most code,
  analysis runs and first-draft prose were Claude's, which is what a GenAI disclosure
  exists to show. Work-only puts nearly every post-log row near 5/95 and erases the
  difference between Peter designing an analysis and Claude deriving a result unprompted.
  CRediT already separates Conceptualization from Software, Formal analysis and Writing.
- **What it rules out:** a single h/c number per idea; the method note's earlier rule
  ("what the split measures: the share of the idea, not of the labour") as the whole
  story.
- **Where:** `DOCS/genai_contribution_attribution.md`; `DOCS/genai_attribution_prompt.md`
  (Part B is no longer optional); the planned appendix.
- **Live tension:** the work split counts commits and log turns, which favour whoever
  typed the text. Wording Peter dictated in a prompt and Claude committed shows up as
  Claude's work unless the log is read row by row.

### D72. Drop the contributions section; findings go to the Conclusions
- **Decision:** §2 ("Contributions of this study", S1–S4 and M1–M6) is removed from the
  build (`\input` commented out in `LATEX/main.tex`, `02_contribution.tex` kept). S1–S4 are
  summarised as a paragraph in §9; M1–M6 are folded into one sentence closing §1; the
  `con:` references in §7's opening are removed.
- **Why:** §2 was about 1,300 words (7 % of the built text) restating results before their
  evidence, while §9 stated none of the scientific findings (cloud dependence, swath
  asymmetry, latitude/season). M1–M6 repeated §6 and the three gaps §1 already names. Rules
  out a standalone contributions list, and supersedes the §2/§7 mirroring of D15 and D41.
- **Where:** `LATEX/main.tex`, `sections/01_introduction.tex` (last paragraph),
  `sections/07_results.tex` (opening paragraph), `sections/09_conclusions.tex`,
  `tab:strata` caption (swath-side note moved from S3). Task #45.
- **Live tension:** MDPI readers often look for an explicit contributions list; the §1
  sentence is now the only place the methods are claimed as contributions.


### D73. Mark Claude's contributions in the text as i*n* (ideas) and p*n* (processing); cover writing and the regeneration in the appendix
- **Decision:** Peter, 2026-10-14 (session `598b5e5a`, P7): Claude's contributions fall in three
  groups, in falling importance — ideas, processing (code written and run), writing. Each idea in
  `DOCS/genai_contribution_attribution.md` is classed by the most important group Claude
  contributed to: **i*n*** (16 rows) or **p*n*** (8 rows), each sequence numbered by first
  development in the text (D72 build). Writing, and the Task #38 regeneration of every number
  (R, 11 rows), get one statement each in an AI-contribution appendix, not markers. Markers are
  a linked superscript (`\aic{i3}`), with one real footnote at the first; the appendix entry
  gives the two estimated splits, every prompt involved, and a description, and points to the
  public repo. Labels carry no hyphen (a superscript i-3 reads as i minus 3).
- **Why:** markers on every row would scatter a dozen identical "regenerated by Claude" notes;
  writing is too pervasive to mark. Twenty-four real footnotes would clutter the page bottoms,
  and the manuscript has none to collide with.
- **What it rules out:** h / h-c labels in the text; describing Claude's writing role as
  "organization and grammar" only — Claude first-drafted the passage in 22 of 24 post-log rows.
- **Where:** `DOCS/genai_contribution_attribution.md`; `DOCS/ai_contribution_markers.md`; the
  appendix and `main.tex` macro (manuscript lane).
- **Live tension:** i11 (cloud-edge index) is i because Claude's finding changed a headline
  value, though the idea was the authors'; p3 and p7 contain small Claude corrections. Peter
  accepted all three as borderline.
- **Amended 2026-10-14 (Peter, session `598b5e5a`, P9):** the correlated-error Monte Carlo
  moves from E to p (now p4; former p4–p8 become p5–p9), consistent with p8: Claude's
  contribution to §5.6 includes a derivation (the fractional biases depend only on the σ
  ratios), not wording alone. Counts are now i 16, p 9, R 11, E 3.
- **Amended 2026-10-14 (session `598b5e5a`, P12):** first locations checked against the text
  for all 25 marked rows. The Tsamalis comparison is first developed in §6.1, not §6.3, and
  the whole-season period first stated in §5.7, not §5.1. Renumbered by first development:
  i4 Tsamalis (former i10), i5–i10 the former i4–i9; p2 covariance, p3 Monte Carlo, p4
  two-panel figure, p5 six regions, p6 whole seasons.

### D74. Compare matchup generations by rerunning all of them through one code path, into their own folders
- **Decision:** Task #48's three columns are produced by the same driver
  (`run_pcmask_all.m`) on three generations: `'v2rerun'` (a), `'lonfixrerun'` (b) and
  `'pcmask'` (c). A rerun generation reads an existing set of matchups but writes its
  derived tables to `~/Data/three-way/<name>_derived/` and its caches to
  `three-way-analysis/<name>/`. Column (a) is the value printed before Task #38 where
  `tex_change_list.md` gives one, else the v2 rerun; (b) is the rerun, not the printed
  value, so that b → c isolates the mask.
- **Why:** rerunning `'v2'` or `'lonfix'` in place would overwrite the headline derived
  tables and the caches the manuscript's numbers came from. Comparing (c) with the printed
  (b) would mix the mask with any code change since 2026-10-09; the rerun reproduces every
  printed (b) value but four (`ISSUE_ANALYSES/proximity_mask_rerun/README.md`). Rejected:
  comparing against the printed (b) values alone.
- **Where:** `ISSUE_ANALYSES/Matlab/matchup_source.m` (the `'pcmask'`, `'lonfixrerun'` and
  `'v2rerun'` cases), `run_pcmask_all.m`, `mask_sigma_significance.m`,
  `ISSUE_ANALYSES/Python/mask_difference_tables.py`.
- **Live tension:** (a) is the full record and (b), (c) the D66 period, so a → b is three
  changes at once (nearest → natural, the wind longitude fix, the trim).

### D75. The headline uses the proximity-masked AMSR-E matchups
- **Decision:** Peter, 2026-10-19 (session `1357_cornillon-laptop`, P3): every number and
  figure in the manuscript moves to `PCC-matchups_natural_pcmask/` (`MODIS_L2` Task #16):
  AMSR-E values whose natural-neighbour regrid contains any sample with
  `proximity_confidence` below 4 are dropped. "RSS says that the masked values are suspect at
  best, we should not be using them … I see no reason to include any results based on AMSR-E
  with values clearly flagged as suspect."
- **Why:** RSS flags those values as suspect. Task #48 measured the effect: σ_AMSR-E 0.370 →
  0.321 °C (z −112 to −311), N 2,948,911 → 2,484,326, the R6 excess and the wind-matched
  daytime excess both gone, the cloud-edge result unchanged. Rejected: a sensitivity section
  beside an unmasked headline, and waiting for an explanation of what the flag encodes.
- **Where:** `matchup_source.m` (`'pcmask'`, `'pcmask5'`); Task #49; every table and figure.
- **Live tension:** why the flag removes 80–87 % of R6 in MAM/JJA is not established.

### D76. Five regions: R5 and R6 become one full-swath R5 with a flat boundary at row 10
- **Decision:** Peter, 2026-10-19 (P3): "define a new R5 region with the same latitudinal
  range as the old R5 but that spans the entire swath width." Read as: R5 = along-track rows
  1–9 in every across-track column, and R4's lower bound becomes row 10 in every column (near-
  nadir latitude about 28 °S); R1–R3 unchanged. Supersedes D64's six strata and its arched
  boundary for the headline.
- **Why:** the arch (row 14 at across-track bins 18–19, row 10 on the flanks) was drawn round
  the high-σ lump in old R6, and the mask removes the lump. On the masked matchups σ(A−B)
  is flat across the swath (checked per bin, 2002–2011, `pcmask` cache): row 10 is 0.38–0.42 in
  every column, rows 11–13 in the arch columns are 0.30–0.38, like R4. So the arch bins go to
  R4. Rejected: R5 = old R5 ∪ old R6 (would keep the arch, putting R4-like bins up to 11 °S in
  R5); keeping old R5's own line, which steps to row 11 in two columns.
- **Where:** `define_sigma_regions.m` (scheme read from `sigma_regions_fixed_line.mat`),
  `run_lonfix_tables.m`, the `'pcmask5'` generation; Tables 2 and 4; the region figures.
- **Live tension:** the boundary is still placed with the masked data in view, which D64 was
  written to avoid; it is a flat row now rather than a fitted contour.


### D77. Stratify by latitude band, day/night and season — not by orbit position
- **Decision:** the stratified results use 23 latitude bands of the L2eqa matchup latitude —
  5° between 40°S and 40°N, 10° poleward — split by season (DJF/MAM/JJA/SON) and by orbit
  branch (`is_day`). The five orbit-position regions (Table 2, D76), Table 4, the two region ×
  season map figures and the orbit-position figure are taken out of the manuscript (kept in the
  source inside `\iffalse`). Seasonal band strata with fewer than 2,000 matchups are not drawn.
  (Peter, 2026-10-26, `LOG.md` P555–P560; Task #53.)
- **Why:** on the proximity-masked matchups the orbit regions carry no across-track selection
  and reduce to latitude band × day/night: defined geographically they reproduce all 60 Table 4
  σ values to ≤ 0.003 °C (`ISSUE_ANALYSES/geo_vs_orbit_strata/`). The bands are easier to read,
  shorten the paper (37 → 32 pages) and resolve structure the regions averaged over (the
  equatorial σ_buoy minimum, the seasonal shift of the σ_MODIS maximum). 5° bands resolve the
  tropics; 10° poleward keeps the sparse high latitudes from being noise.
- **Where:** `ISSUE_ANALYSES/Matlab/zonal_sigma_by_season.m` (tag `'var'`); §5.7, §5.5, §6.5,
  §8, §9, the abstract, Appendix A; figures `zonal_sigma.pdf`, `zonal_sigma_season.pdf`.
- **Live tension:** with band strata σ(A−M) rises with σ_AMSR-E (r = 0.84), so the
  `Var(A−M)` identity no longer explains most of the σ_AMSR-E/σ_MODIS anti-correlation as it
  did over the 20 orbit strata. (Fig. `sigma_scatter` and Appendix A were redrawn on latitude
  bands on 2026-10-26, `LOG.md` P561.) Supersedes the stratification part of D76.

### D78. Do not report bootstrap confidence intervals; one paragraph says why
- **Decision:** the bootstrap section (former §5.5) is removed. One paragraph at the end of §5.4
  gives the interval size (< 0.001 °C global; strata differences above about 0.01 °C exceed
  sampling noise) and says the intervals are not reported further. The Tsamalis sample-size
  check moved to the end of §5.7 as "Sample size". Bootstrap mentions in the §5 introduction,
  the §6 opening, §6.1 and §9 were removed (kept as comments).
- **Why:** Peter, `LOG.md` P564–P566. The intervals measure sampling uncertainty only, which
  would be the whole uncertainty if the three errors were uncorrelated. The AMSR-E and MODIS
  errors almost certainly are correlated, and the resulting shift of the recovered σ (unknown
  size, known sign; bracket of §6.2) dwarfs a 0.001 °C interval. Rules out reporting intervals
  per σ value or as whiskers on figures.
- **Where:** `LATEX/sections/06_methodology.tex` (§5.4 end, §5.7 "Sample size"),
  `07_results.tex`, `08_discussion.tex` ("What the stratified values do and do not measure"
  now cites §5.4), `09_conclusions.tex`.

### D79. Show bootstrap intervals on the stratified figures, not on the global values
- **Decision:** Figs. `zonal_sigma` and `zonal_sigma_season` carry ±2 bootstrap SD bars
  (1000 resamples per stratum). The global σ values carry none. The paragraph that says so sits
  at the end of the correlated-error subsection (now §5.5), after Fig. 3. Fig. 3 carries ±2 SD
  sampling bars for N = 2,484,326 and for N = 1,269, the smallest drawn stratum.
- **Why:** Peter, `LOG.md` P569–P570. The correlated-error shift swamps sampling noise in a
  single σ (Fig. 3), but a shift common to all strata cancels in a between-stratum difference,
  so for comparisons sampling noise is again the measure. Supersedes D78's "rules out ... as
  whiskers on figures"; the rest of D78 stands.
- **Where:** `ISSUE_ANALYSES/Matlab/zonal_sigma_by_season.m` (`nBoot`),
  `ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`, §5.5, Figs. 3, 10, 11.
- **Live tension:** if `r_AM` varies between strata, part of a between-stratum difference is that
  variation; §8 says so, and nothing here can separate it.

### D80. Sync Overleaf through its own git remote, with snapshots of `LATEX/`
- **Decision:** the Overleaf project (`<old-overleaf-git-url>`) holds only
  the contents of `LATEX/`, kept in step by `overleaf.sh`: `push` adds a commit on top of Overleaf's
  head whose tree is `HEAD:LATEX` ("From GitHub <sha>"); `pull` applies Overleaf's edits since the
  last such commit to `LATEX/` and commits them ("LATEX/: Overleaf edits up to <sha>"). GitHub sync
  is no longer used. Run `pull` before manuscript edits and `push` after committing them.
- **Why:** GitHub sync imports the whole repo, which passed Overleaf's 7 MB editable-text limit
  around 2026-10-24 (7.40 MB on 2026-10-28; `LATEX/` is 0.40 MB of it), and the session logs keep
  growing. `git subtree` was rejected: the `LATEX/`-only history is 474 MB, almost all old
  `main.pdf` copies, far over Overleaf's recommended 100 MB. Overleaf refuses force-pushes, so the
  overwrite of 2026-10-28 was an ordinary commit on top of its history.
- **Where:** `overleaf.sh`; the Overleaf project's git token, stored locally.
- **Live tension:** Overleaf edits reach GitHub only when someone runs `pull`; the `pull` path is
  untested against a real Overleaf edit.
- **2026-10-28 update:** Overleaf cannot unlink a project from GitHub, so the project above was
  replaced by a new blank one, `three-way_SST_error_manuscript`
  (`<overleaf-git-url>`), which `overleaf.sh` now targets; Peter
  deletes the old one once the new one compiles.

### D81. One matchup floor, 200, for both the Hovmöller bins and the latitude-band strata
- **Decision:** a latitude-band × season (and band × branch) stratum is solved and drawn when it
  holds at least 200 matchups, the same floor as the Hovmöller bins and the map cells. This
  replaces D77's 2,000 for the seasonal profiles. (Peter, 2026-11-02, `LOG.md` P648–P649.)
- **Why:** D77 gave no reason for 2,000, and two floors in one figure invite the question of why
  they differ. The ±2 bootstrap SD bars already show the cost of a small stratum. The change
  adds three strata, all at 70°S–60°S (DJF N = 1,451, MAM 1,978, SON 217); JJA there has
  fewer than 200 and stays out. 88 → 91 strata; the σ ranges are unchanged, but the
  coefficients quoted over the strata move (§7 coupling paragraph r 0.79 → 0.72, −0.63 → −0.57,
  −0.76 → −0.78, 0.84 → 0.85, 0.19 → 0.30; §8 r(f_A, |lat|) 0.81 → 0.83) and the southern
  σ_AMSR-E seasonal spread maximum goes from 0.055 to 0.057 °C.
- **Where:** `zonal_sigma_by_season.m` (`minN`, `minNSeason` both 200 for the paper cache
  `pcmask/zonal_sigma_var.mat`), `plot_zonal_sigma_scatter.m` (default `minN` 200),
  `fig:hovmoller`, `fig:sigma_scatter`, §7 and §8. Run log
  `ISSUE_ANALYSES/spatial_sigma_min500/run_2026-11-02_profiles_minN200.txt`.
- **Live tension:** `run_jaxa_figures.m` (the jaxa lane, Task #60) still passes 500 and 2,000
  explicitly; left for that lane. Supersedes the floor in D77.

### D82. Results report, Discussion explains: keep the two sections separate
- **Decision:** §7 Results states what was measured, with only the reading needed to follow
  it; mechanisms, attributions and comparisons with earlier studies go to §8 Discussion, and
  supporting detail a reader of the main argument can skip goes to an appendix. Peter,
  2026-11-02 (`LOG.md` P658), on the MDPI *Remote Sensing* Instructions for Authors, which he
  read: "Original research manuscripts, which should comprise at least 18 pages with results and
  discussion separately in two sections."
- **Why:** the journal requires the split. Peter would rather explain results where they are
  reported, and that is what has crept into §7; a combined "Results and Discussion" is ruled
  out by the quoted rule.
- **Where:** `07_results.tex`, `08_discussion.tex`; first applied to the σ_AMSR-E poleward rise
  (the SST × wind result `fig:sst_wind` in §7, its interpretation in §8). The remaining moves
  are proposed in `DOCS/results_discussion_review_2026-11-02.md`.

### D83. Build on MDPI's June 2025 LaTeX template, in submission mode, with Highlights
- **Decision:** `LATEX/Definitions/` is replaced by the `Definitions/` of MDPI's official template
  (`mdpi.cls` dated 18 June 2025, from `https://mdpi-res.com/data/MDPI_template.zip`, downloaded
  2026-11-02); it replaces the February 2019 class. `main.tex` follows the 2025 `template.tex`:
  class option `submit` (was `accept`; adds MDPI's own line numbering and the submission front
  page), `\TitleCitation`, `\AuthorNames`, `\AuthorCitation` (ACS style), the `\datereceived` …
  `\datepublished` fields in place of `\history`, numeric `\pubvolume`/`\issuenum`/`\articlenumber`,
  and a Highlights block (`\addhighlights`) in the template's two-question form, because the
  Remote Sensing Instructions for Authors list Highlights in the front matter (Peter,
  `LOG.md` P660). The back matter uses `\conflictsofinterest`.
- **Why:** MDPI asks for the current class at submission; the 2019 class has no Highlights and
  lacks commands the editorial office now uses. Changes forced by the new class: `subfigure`
  dropped (unused; clashes with the class's `subcaption`), our own `hyperref` loads dropped (the
  class loads it last, at `\begin{document}`), and the placeholders `xx`/`x` made numeric.
- **Where:** `LATEX/main.tex`, `LATEX/Definitions/`, `LATEX/sections/10_backmatter.tex`. The build
  went from 32 to 35 pages.
- **Live tension:** the abstract is about 300 words against the template's "about 200 words
  maximum"; not changed (Peter's call). The template's Highlights wording is written for other
  journals; the Remote Sensing format of the questions is unverified.

### D84. Keep the 3×3 NaN count as the nearby-cloud screen; do not adopt a footprint-weighted measure
- **Decision:** the screen stays "all nine 3×3 L2eqa cells valid", and every σ, count and
  Figure `fig:cloud_proximity` stays as it is. The footprint-weighted measures of Task #61 are
  reported in one paragraph at the end of Section 6.4 (`sec:results_cloud`), with no figure, and
  the remaining 16,566 orbits are not processed (Peter, `LOG.md` P687).
- **Why:** on 29,440 of 46,006 orbits, the footprint-weighted invalid 1 km fraction (`ffp`), like
  the 3×3 `f1km` and the centre-cell fraction before it, does not order sd(MODIS − buoy) below 0.8.
  The footprint-weighted share of empty cells (`fnanfp`) does, and at equal N lowers all three
  pairwise sd by 0.008–0.009 °C and each σ by at most 0.007 °C, in every latitude zone. That is
  below 0.01 °C, it is not known which screen gives σ closer to the true values, and adopting it
  would mean regenerating every headline number. Do not re-attempt the 1 km fraction (`f1km`,
  `fc`, `ffp`) as a screen: it has been measured three ways and none helps.
- **Where:** `LATEX/sections/07_results.tex` (the `%P687` paragraph);
  `ISSUE_ANALYSES/cloud_fraction_1km/`; `footprint_cloud_fraction.m`, `footprint_cloud_compare.m`.
- **Live tension:** `fnanfp` is the better screen by the pairwise-sd test; if the headline numbers
  are ever regenerated for another reason, it could be adopted then at little extra cost.

### D85. Keep one matchup per satellite cell: the buoy report nearest in time

- **Decision:** the analysis table keeps one row per satellite cell (orbit × L2eqa cell), the
  buoy report nearest in time to the overpass (ties: nearest in distance). New generation
  `pcmask1` (`ONE_PER_SATELLITE_CELL`), applied after cascade stages 1–4 and before the
  iterative clip. Every number and figure in the paper is regenerated from it (Task #64).
  Bootstraps still resample whole orbits (Task #63), because neighbouring cells of one pass
  remain correlated (single-matchup SD still ~1.5× too small after the dedupe).
- **Why:** the builder pairs every buoy report within ±3 h with the same overpass, so a
  satellite value appeared ~3.5 times (5.4 for moored buoys, 3.4 for drifters). Buoy values
  are not reused (0.3 %), satellite values are. The repeats carry no extra information
  (orbit-bootstrap SD of the global σ unchanged at 0.0006/0.0006/0.0008 °C), but they made the
  single-matchup bootstrap 2.3–3× too narrow and over-weighted moored buoys (11.6 % of rows
  vs 7.5 % after). Peter (P713): "a lot cleaner … the cleaner it is the easier to explain".
  Rules out: keeping all rows and relying on the clustered bootstrap alone (P712 recommendation,
  rejected).
- **Where:** `one_per_satellite_cell.m`, `matchup_source.m` ('pcmask1', `onePerCell`),
  `filter_matchups.m`, `build_preclip_matchups.m`, `build_cloudbin_matchups.m`;
  `ISSUE_ANALYSES/one_per_satellite_cell/`, `ISSUE_ANALYSES/bootstrap_by_orbit/`.
- **Live tension:** N falls from 2.48 M to ~0.71 M, so the 200-matchup floor removes more
  cells (3° map 2,596 → 1,178; Hovmöller bins 2,012 → 1,403); σ_buoy rises by ~0.007 °C.

### D86. Apply the missing-data filter before the 3×3 screen
- **Decision:** the filter cascade runs platform type → missing data (the three SSTs and the
  AMSR-E wind) → 3×3 all-valid L2eqa MODIS → diurnal warming → one matchup per satellite cell
  (D85) → iterative 3σ clip. Supersedes the stage order of D8, which put the 3×3 screen before
  the missing-data filter. Missing SST and missing wind are tested in code as separate stages
  but reported as one row, because once the three SSTs are present the wind is never missing
  (both 7,534,587).
- **Why:** Peter (2026-11-05, `LOG.md` P720): a matchup should carry every required field
  before any screen is applied to it, and the old order invites a reviewer to ask why. All four
  per-row stages are fixed rules, so the order changes only the intermediate counts. Checked:
  the rebuilt filtered (706,326) and preclip (716,948) tables are identical to the old ones in
  all 51 columns and in row order, and σ (A / M / B) is unchanged at 0.3197 / 0.2680 / 0.2391 °C
  (`ISSUE_ANALYSES/one_per_satellite_cell/run_2026-11-05_cascade_reorder.txt`).
- **Where:** `filter_matchups.m`, `build_preclip_matchups.m`; the cascade table and
  "Platform-type and missing-data filters" in §5.2. `build_cloudbin_matchups.m` skips the 3×3
  stage, so its order is unaffected.

### D87. Keep one matchup per buoy per orbit, after one per satellite cell
- **Decision:** after ONE_PER_SATELLITE_CELL (D85) and before the iterative clip, link matchups
  of one orbit that are the same buoy at different report times (same platform type, report
  times ≥ 0.1 h apart, buoy positions within 1 m/s × Δt + 2 km), and keep only the report nearest
  the overpass. New generation `pcmask1b`; every number and figure of the paper is regenerated
  from it (Task #65).
- **Why:** a drifter reporting about hourly crosses into the adjacent L2eqa cell within the ±3 h
  window, so after D85 it can still give two or three matchups in one pass. They share most of
  the AMSR-E footprint and the buoy's own error, so they are not independent samples (Peter,
  `LOG.md` P724). Measured on `pcmask1` (`ISSUE_ANALYSES/bootstrap_by_orbit/`, P723): close pairs
  at distinct report times outnumber simultaneous ones 151,004 to 2,008 within 5 km; linked pairs
  drift at a median 0.54 m/s and sit in adjacent cells (median 10.1 km); removing them keeps
  74.3 % of matchups with the orbit-bootstrap SD unchanged, and moves σ (A / M / B) from
  0.3197 / 0.2680 / 0.2391 to 0.3184 / 0.2714 / 0.2352 °C. Rules out: the 2 m/s link rule (more
  false links, ~13 % against ~11 %); a fixed 200 km separation (keeps 61 %, removes independent
  neighbours too).
- **Where:** `one_per_buoy_per_orbit.m`, `matchup_source.m` ('pcmask1b', `onePerBuoy`),
  `filter_matchups.m`, `build_preclip_matchups.m`, `build_cloudbin_matchups.m`,
  `plot_wind_speed_bias.m`, `unscripted_text_numbers.m`, `lonfix_natural_vs_nearest_sigma.m`;
  `ISSUE_ANALYSES/one_per_buoy_per_orbit/`.
- **Live tension:** the buoy is inferred from its track (no identifier in the tables); about one
  link in nine may join two different buoys and discard an independent matchup.

### D88. Identify "same buoy" by its iQuam platform_id, not by its track
- **Decision:** the one-per-buoy-per-orbit filter (D87) groups matchups of one orbit by the iQuam
  v2.10 `platform_id` of their buoy report, recovered by joining each report to the iQuam monthly
  files on exact time (s), latitude and longitude (1e-3°). New generation `pcmask1c`
  (`'Rule','id'`); `pcmask1b` keeps the D87 track rule and stays reproducible. Peter's call
  (`LOG.md` P730): get the IDs rather than finesse the wording.
- **Why:** measured on `pcmask1b`, September 2005 (`iquam_join_test.m`, `iquam_same_id_pairs.m`):
  all 5,246 matchups found their iQuam record (platform type and SST agree exactly; 8 keys match
  two IDs), and 355 orbit × ID groups — 378 matchups, 7 % — are still the same drifter in the
  same pass. The track rule missed them because a drifter's reported position is often stale and
  then jumps: the implied speed of those pairs is a median 2.5 m/s, above the 1 m/s limit. The ID
  makes the link exact and removes the 1 m/s / 2 km parameters from the paper.
- **Where:** `build_buoy_id_lookup.m`, `buoy_id_of.m`, `one_per_buoy_per_orbit.m` (`'Rule'`; with
  `'id'` it adds the `buoy_id` column, the iQuam `platform_id`, to every `pcmask1c` table, P737),
  `add_buoy_id_to_matchups.m` (the same column written into the ten source matchup files, P738),
  `matchup_source.m` (`'pcmask1c'`, `buoyRule`), the six callers of the filter,
  `run_pcmask1_figures.m`; `ISSUE_ANALYSES/buoy_id_iquam/`; the manuscript lines tagged `%P734`;
  `correlated_error_simulation_fig.py` (`N_FULL, N_SMALL`).
- **Live tension:** iQuam must be downloaded (112 monthly files, ≈ 17 GB) to
  `~/Data/three-way/iQuam_v2.10/`. The matchups are only on `cornillon-laptop`, so the join is split
  (P733): the laptop exports the distinct report keys (time, lat, lon, platform type; 66.5 M, 315 MB)
  to `~/Dropbox/Data/MODIS_L2/three-way-analysis/iquam_buoy_id/`, `satdat1` matches them against
  iQuam and writes the ID tables back there (`build_buoy_id_lookup` 'Mode' 'export' / 'match').
  That premise turned out wrong (P734, `satdat1`): the matchups are also on the orbit share, whose per-year key counts equal the
  laptop's export exactly; the lookup and the whole `pcmask1c` run were done on `satdat1` from it.
  2011 matches 92 % of keys: every unmatched report is in November–December 2011, after the iQuam
  download and the D66 period; within the period every type-2/3 report matched.

### D89. Report no lower bounds: the sign of `c_AM` is not established

- **Decision:** Peter, 2026-11-06 (`LOG.md` P748–P749): the recovered three-way σ are correct to
  the extent that the error-independence assumptions hold. The satellite values are bounded above
  by sd(A−B) and sd(M−B) (and the buoy by their minimum), which needs only `c_AB` = `c_MB` = 0 and
  holds for either sign of `c_AM`. The recovered satellite values are no longer called lower bounds,
  nor the recovered buoy value an upper bound. `fig:correlated_sim` covers r_AM from −1 to 1.
  Supersedes D13's lower/upper-bound reading; D13's simulation stands.
- **Why:** D13 rested on "two co-orbital radiometers viewing the same column almost certainly have
  r_AM > 0". A shared atmosphere makes the errors correlated, not positively correlated: the
  infrared and microwave retrievals respond differently to the same anomaly, and three sources
  cannot measure `c_AM`. The data give little: the part of `c_AM` shared through SST, wind,
  location, season, swath position or cloud proximity is at most 0.001 °C², mostly positive, and the
  within-stratum part is unidentified (`ISSUE_ANALYSES/sign_of_cAM/`, P746–P747). Bounds valid for
  either sign are σ_AMSR-E ∈ [0.060, 0.393] and σ_MODIS ∈ [0.023, 0.356] °C; the lower ends carry no
  information. A lower bound is only worth stating if `c_AM` > 0 is likely, and that is not shown.
- **What it rules out:** "lower bound" for the recovered satellite σ, "upper bound" for the
  recovered buoy σ, and "positive correlation is expected/likely", anywhere in the paper, unless
  `c_AM` is measured (a fourth independent source, or a trusted external estimate of the buoy plus
  representativeness variance: `c_AM` < 0 exactly when that exceeds 0.054 °C²).
- **Where:** `%P749` comments in `LATEX/main.tex` (highlights), `00_abstract.tex`,
  `06_methodology.tex`, `07_results.tex`, `08_discussion.tex`, `09_conclusions.tex`,
  `12_appendix_region_season.tex`; `ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`;
  `LATEX/figures/correlated_error_simulation.pdf`.
- **Live tension:** the iterative clip on A−M induces a positive error correlation of its own, so
  the clip alone pushes the satellite estimates down; it does not fix the sign of the physical
  `c_AM`. The AI-contribution appendix entry i11 still says "the bracket", as a record of history.
- **Correction (2026-11-06, `LOG.md` P751):** the either-sign lower limits quoted under Why
  (0.060, 0.023 °C) are too loose. Since σ_A² and σ_M² share one `c_AM` and |r_AM| ≤ 1, the data
  give σ_AMSR-E ≥ 0.24 and σ_MODIS ≥ 0.175 °C for either sign, under the same assumption as the upper
  bounds (`ISSUE_ANALYSES/sign_of_cAM/README.md`). Whether the paper should state them is open (P751). Stated, D90 (P757).

### D90. State the sign-free lower bounds from `r_AM` ≥ −1

- **Decision:** Peter, 2026-11-07 (`LOG.md` P753–P757): the paper states lower bounds on the
  satellite σ again, but the sign-free ones: since σ_A² = σ̂_A² + `c_AM` and σ_M² = σ̂_M² + `c_AM`
  share one `c_AM`, and `r_AM` ≥ −1 (Cauchy–Schwarz), `c_AM` ≥ −σ̂_A²σ̂_M²/σ²(A−M), so
  σ_A ≥ σ̂_A²/σ(A−M) and σ_M ≥ σ̂_M²/σ(A−M) (new `eq:tc_lower`, §5.3), and
  (σ_buoy² + σ_δ²)^½ ≤ 0.31 °C. Headline brackets: σ_AMSR-E ∈ [0.24, 0.39], σ_MODIS ∈ [0.175, 0.36] °C.
  Amends D89; D89's ruling that the *recovered* values are not bounds stands.
- **Why:** the bracket needs only the assumptions the upper bounds already need (`c_AB` = `c_MB` = 0),
  nothing about the sign of `c_AM`. Squaring in the derivation is safe because both sides are
  non-negative when `c_AM` < 0, and the condition is automatic when `c_AM` ≥ 0 (P754). The limit is
  one continuous formula, σ_min = (σ̂² + c_lower)^½: were `c_AM` ≥ 0 established it would rise to the
  recovered values (P755–P756).
- **What it rules out:** calling the recovered satellite σ lower bounds (still D89); the P746
  limits 0.060/0.023 °C.
- **Where:** `%P757` comments in `LATEX/main.tex` (highlights), `00_abstract.tex`,
  `06_methodology.tex` (new paragraph and `eq:tc_lower` after `eq:tc_upper`), `07_results.tex`
  (§6.2, retitled "Bounds on the headline values"), `08_discussion.tex`, `09_conclusions.tex`;
  `ISSUE_ANALYSES/sign_of_cAM/bounds_either_sign.md`, `run_2026-11-07_sd_AM.txt`.
- **Live tension:** none left from P757: the bootstrap SD (0.0006 °C), the latitude-band values and
  the night-time table's lower bounds were added in P758 (Task #68).

### D91. Call the three-way values "estimated", not "recovered"

- **Decision:** Peter, 2026-11-07 (`LOG.md` P767–P769): the hatted values of `eq:tc_solution` are
  the three-way *estimates* of the true σ (and variances); the paper says "estimated" wherever it
  said "recovered" (57 places), and the caret is defined as "the estimate of the true value:
  σ̂² of the variance and σ̂ of the standard deviation".
- **Why:** "recovered" was a proxy for "estimated" that Peter kept stumbling over; a biased
  estimate is still an estimate, and `eq:tc_bias` and the bounds say how good it is. The legend of
  `fig:correlated_sim` already said "Estimated σ".
- **What it rules out:** "recovered" for these values in new prose. D89 still holds under the new
  word: the estimated values are not bounds.
- **Where:** `%P769` comments in `LATEX/main.tex` (highlights), `00_abstract.tex`,
  `01_introduction.tex`, `06_methodology.tex`, `07_results.tex`, `08_discussion.tex` (incl.
  `tab:aatsr_comparison` header), `09_conclusions.tex`. Spine files and earlier `D##` keep "recovered".

### D92. Read stratified changes through `c_AM`, not through the sum identity

- **Decision:** Peter, 2026-11-10 (`LOG.md` P842–P844): `σ̂_A² + σ̂_M² = V_AM` holds within a
  stratum but does not constrain how the two estimates change between strata, because `V_AM` is
  itself free to change. §7.4 and Appendix C (`sec:app_coupling`) no longer say that opposite
  changes are "a single change" or "not independent results". What they say instead: `c_AM` sits
  entirely in the sum and cancels from the difference `σ̂_A² − σ̂_M² = V_AB − V_MB`, so a change in
  the difference between strata is independent of `c_AM`, and a common change cannot be told from
  a change in `c_AM`.
- **Why:** under the uncorrelated-error model a true change in one sensor's error variance moves
  only that sensor's estimate, so the identity forces no anti-correlation. The `c_AM` point is kept
  because `c_AM` is not small: the headline limits allow about −0.045 to +0.054 °C², the same size
  as the stratified changes (0.02–0.16 °C²).
- **What it rules out:** the "the solution couples the estimates" framing, and the `f_A` /
  "constraint removed" readings kept inside `\iffalse` in §7.4 and in `12_appendix_region_season.tex`.
- **Where:** `%P844` / `%P847` in `08_discussion.tex` (§7.4); Appendix C (`16_appendix_coupling.tex`) dropped from the build at P847, its point stated in §7.4 directly through `σ̂² = σ² − c_AM`; `%P843`
  caveat in §7.5. Attribution entry i10 (`14_appendix_ai.tex`) reworded to match (`%P845`).

### D93. Write estimated sigmas with a hat, true sigmas without
- **Decision:** every value returned by the three-way solution is written `\hat{\sigma}` (Abstract, §5–§8, Appendices A and B text and captions); `\sigma` without a hat is the true error SD, used in the model equations, the bounds and brackets (`eq:tc_upper`, `eq:tc_lower` and the statements of them), the simulation's "true" inputs and Appendix B's algebra. Peter, 2026-11-12 (`LOG.md` P888): "it is really important to keep the distinction between the true sigmas and our estimates of them."
- **Why:** the paper turns on the gap between the two (Equation 6, `c_AM`, D89, D90); the Results and Discussion had used `\sigma` for estimates about 160 times, which blurred it. Rules out plain `\sigma` for an estimate in new text.
- **Where:** `00_abstract.tex`, `06_methodology.tex`, `07_results.tex`, `08_discussion.tex`, `09_conclusions.tex`, `13_appendix_across_track.tex`, `15_appendix_area_terms.tex` (tag `%P888`, 144 symbols). Figure labels: the nine figures showing three-way σ redrawn with σ̂ (Unicode, in the figures' own font; `run_hat_label_figures.m`, `LOG.md` P889), the simulation's "true σ" lines left unhatted. Not done: the out-of-build appendices `12_` and `16_`; the AI appendix, to be redone.

### D94. Redo the GenAI attribution as two independent stage-1 lists, then score a common list
- **Decision:** Peter, 2026-11-12 (LOG P935): the Task #47 attribution is redone from scratch. Claude
  and ChatGPT each build their own stage-1 idea list from the same stripped upload set, without seeing
  the other's or the first run's; the two lists are then merged into one common list, and both models
  score every idea on it (stage 2). The upload set is rebuilt from the current tree by
  `attribution_upload_set_run2.py`, with the markers, the AI appendix and every session, entry, row
  and line about the attribution removed, each removal listed in `run2/REDACTIONS.md`.
- **Why:** the first run scored only Claude's 39 ideas at stage 2, so ChatGPT's idea-finding (159
  ideas) was never tested against Claude's, and its stage-2 scores rested on Claude's choice of ideas
  (`attribution_comparison/SUMMARY.md`, Issue 7). Rules out reusing the first run's table, idea list
  or frozen set, and scoring one model's list only.
- **Where:** `DOCS/genai_attribution_prompt.md` (stage-1 prompt, run steps);
  `ISSUE_ANALYSES/Python/attribution_upload_set_run2.py`; `DOCS/attribution_comparison/run2/`.
- **Live tension:** the session that merges Claude's stage-1 ledgers has seen fragments of the first
  run's table while building the set; the ledgers themselves come from reader agents barred from it.

### D95. Build on MDPI's v6.5e LaTeX class (2026-11-09), superseding D83's June 2025 template
- **Decision:** Peter, 2026-11-20 (LOG P1093): `LATEX/Definitions/` takes the class and style files of the template he downloaded (`DOCS/journal_requirements/MDPI_template_ACS/`, `mdpi.cls` v6.5e of 2026-11-09, layout v6.0 of December 2025). Three front-matter commands the new class no longer defines are commented out in `main.tex`: `\hreflink`, `\TitleCitation`, `\AuthorCitation`.
- **Why:** the June 2025 class (layout v5.0) predates the journal's current layout. The manuscript builds clean with the new class (36 pages); page 1, §3.1, §5.7 and the back matter were checked by eye.
- **Where:** `LATEX/Definitions/`, `LATEX/main.tex` (class line, the three retired commands).

### D96. GenAI contributions are marked by footnotes that point into Appendix C
- **Decision:** Peter, 2026-11-20 (LOG P1093): *Remote Sensing*'s Instructions for Authors (captured in `DOCS/journal_requirements/remote_sensing_instructions_for_authors.md`) say nothing about footnotes, internal links or appendices, so each attributed contribution is a footnote naming its label (i*n*, p*n*) and linking to its Appendix C entry; the entry's label links back. The first footnote also explains the labels. The journal's two required disclosures are added: a Materials and Methods subsection (§5.7, `sec:methodology_genai`) and the Acknowledgments sentence.
- **Why:** the superscript-label scheme (D73) was devised on the premise that the journal does not accept footnotes, which the instructions do not support. A footnote explains itself wherever a reader starts.
- **Where:** `\aic`, `\aicentry` in `LATEX/main.tex`; `06_methodology.tex` §5.7; `10_backmatter.tex` Acknowledgments; `14_appendix_ai.tex`.
- **Live tension:** MDPI production converts to XML; whether the footnote links survive it is unknown.

### D97. The public copy is a redacted snapshot; the private repo keeps everything
- **Decision:** Peter, 2026-11-20 (LOG P1100–P1101): the repo is published as a snapshot pushed to a separate public repo (`three-way_SST_error_analysis_manuscript-public`), never by making this one public. The snapshot leaves out `LATEX/`, `DOCS/journal_requirements/` and `DOCS/public_release/`, and applies the redactions listed in `DOCS/public_release/redactions.csv` (exact-text replacements, each with a `decision`) plus global replacements of internal addresses, share paths and Overleaf project ids. Nothing is redacted in this repo.
- **Why:** making this repo public would expose its history, including every committed MDPI-formatted `main.pdf`, which MDPI's template terms forbid posting. Redacting at publish time leaves the private record complete and survives `session-transcript.sh` rebuilds, since the quotes match the rebuilt text. Ideas, processing, writing decisions and who did what are never redacted: they are what Appendix C cites the logs for.
- **Where:** `DOCS/public_release/` (`redactions.csv`, `REVIEW.md`), `ISSUE_ANALYSES/Python/public_redaction_review.py`; the publish script is still to be written.
- **Live tension:** every new session adds text the list has not seen, so each publish needs a fresh read of the logs added since the last one.

### D98. What the first public snapshot leaves out, and how it is published
- **Decision:** Peter, 2026-11-21 (LOG P1103–P1104): every proposed call in `DOCS/public_release/redactions.csv` stands, except the 28 rows that bear directly on the results (`DOCS/public_release/RESULTS_ROWS.md`), which are kept; two of those (R061, R063) are reworded instead of kept as they were. `DOCS/public_release/sections.csv` cuts two whole spans of the 2026-11-14 session log: the verbatim MDPI Instructions for Authors, and the prompts that prepared the public copy (P24–P27), which quote the passages removed. Arup's two notebooks, kept as he sent them in `ISSUE_ANALYSES/Figure_8/`, are left out: they are his code. `./publish.sh` builds the snapshot with `ISSUE_ANALYSES/Python/public_snapshot.py` and pushes it as one commit, never this repo's history.
- **Why:** Peter's rule was to redact everything proposed unless it bears on the results. Redactions apply to re-wrapped and re-quoted copies too (ledgers, briefs), and the build refuses to publish if a redacted quote or a forbidden pattern (internal addresses, Overleaf ids, Dropbox share keys, the personal email) is still present.
- **Where:** `publish.sh`, `ISSUE_ANALYSES/Python/public_snapshot.py`, `DOCS/public_release/`.
- **Live tension:** the build checks only what is on the lists; new log text needs reading before each publish (D97). Arup's agreement to publishing the logs, Peter's own condition in `STATUS.md`, was not recorded before the first publish.

### D99. Treat the RSS AMSR-E v7 SST as not carrying Gentemann's low-vapour correction
- **Decision:** Peter, 2026-11-21 (`LOG.md` P1107): the AMSR-E SST used here is taken to be without the correction of Gentemann (2014, Eqs. 2–3), both in RSS's production and in this project. Nothing on remss.com (the AMSR, SST and FAQ pages and the publications list, read 2026-11-21) says a v7 release includes it, and nothing in this project applies it.
- **Why:** Gentemann found a coding error in the post-hoc vapour correction of the v7 processing, gave a replacement for vapour below 12 mm, and wrote that "all AMSR-E v7 users" should "apply this correction prior to performing any analysis", which places it with the user, not in the product. Rules out treating the v7 SST as already corrected.
- **Where:** Task #75; `ISSUE_ANALYSES/amsre_water_vapour/`; `05_datasets.tex` (AMSR-E paragraph), which does not yet say so.
- **Live tension:** not confirmed with RSS, and the paper says "v7" while Peter refers to v7.2; a v7.2 release note, if one exists off remss.com (NSIDC), could overturn this.

### D100. Apply the Gentemann correction, regridded from the native samples, as columns in the matchup files
- **Decision:** Peter, 2026-11-22 (`LOG.md` P1108): the AMSR-E SST of the paper is corrected with Gentemann (2014) Eqs. 2–3, and the manuscript says so. The correction is computed on the native AMSR-E samples from the native vapour, natural-neighbour regridded to the L2eqa cell exactly as the other AMSR-E fields were (`MODIS_L2` Task #14), and stored as an additive column, `l2eqa_amsre_vapor_correction`, beside `L2eqa_AMSR_E_SST`, not folded into it. The same file gains the L2eqa vapour and cloud water, and the nearest-sample correction for `L2eqa_AMSR_E_SST_nearest`. The orbit `.nc4` files are not changed.
- **Why:** the correction is nonlinear in vapour, so regridding it is not the same as correcting with regridded vapour; Peter's rule is that ancillary fields are regridded from the native grid. An additive column keeps the uncorrected SST, so either can be used and the effect measured.
- **Where:** `extract_amsre_vapor.m`, `gentemann_vapor_correction.m`, `add_vapor_to_matchups.m`; the per-year source files and their `pre_vapor/`; Task #75.
- **Live tension:** every number in the paper changes once the correction is applied, so the clause cannot go in until they are regenerated. If the L2P files turn out to carry a corrected ("v7a") SST, the correction would be applied twice; the `satdat1` run checks their attributes first (D99).

### D101. Differences in K, water temperature in °C
- **Decision:** Peter, 2026-11-22 (LOG P1118): every σ, bias, difference, bound, variance (K²) and bin width in the manuscript and its figures is in K; a temperature of the water itself (e.g. "above about 5 °C", "SST falls to −1 °C", the SST axis of `fig:sst_wind`) stays in °C.
- **Why:** the SST-error literature the paper compares with (Gentemann et al., Tsamalis et al., GHRSST) reports errors in K, and the text had mixed the two in single sentences ("≈ 0.3 K against 0.295 °C"). MDPI asks only for SI units, which both are (P1113), so this is for consistency, not compliance. No number changes: a difference is the same in K and °C.
- **Where:** `LATEX/main.tex` (Highlights) and the section files in the build: 135 °C instances were changed to K (131 in the sections, 4 in the Highlights) and 7 water temperatures were kept, with commented lines and `\iffalse` blocks left as they were. The 11 data figures and their plotting functions (`ISSUE_ANALYSES/figure_label_typesetting/`, `run_kelvin_label_figures.m`).
- **Live tension:** text that is commented out, inside `\iffalse` or in section files outside the build still says °C; it must be converted if it is brought back.
