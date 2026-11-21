# `geo_vs_orbit_strata`

**Functions used:** `ISSUE_ANALYSES/Matlab/geo_vs_orbit_region_season.m`,
`zonal_sigma_by_season.m`, `plot_zonal_sigma_scatter.m`, `appendix_region_sigma_profiles.m`,
`zonal_sigma_bootstrap.m`, `stratum_size_histogram.m`, `check_zonal_differences.m`
(calls `matchup_source`, `read_matchup_table`, `three_way_sigma`).

**Question** (Peter, 2026-10-26, `LOG.md` P555). The five orbit-position regions (Table 2,
Figure `fig:orbit_sigma_pair`) were drawn on the unmasked AMSR-E. With the proximity mask
applied, is anything gained over plain latitude bands? Compare Table 4 with the same strata
defined geographically, and look at 5° zonal bands over the whole record.

**Design.** Post-clip headline table (`pcmask`, 2,484,326 rows), no further clip, as Table 4.
Three groupings × four seasons (month of year):

- **orbit** — Table 2's regions from the along-track bin, `floor(l2eqa_row/64)+1`: 1–9 R5,
  10–19 R4, 20–41 R3, 42–51 R2, ≥ 52 R1. Reproduces Table 4 exactly (N and σ): the check.
- **geo5** — the same five from `l2eqa_lat` and `is_day`: S < 30°S, T 30°S–26.5°N,
  N ≥ 26.5°N (edges midway between Table 2's band limits); R1 S night, R2 T night, R3 N,
  R4 T day, R5 S day.
- **geo3** — latitude only, day and night pooled.

Plus 5° zonal bands of `l2eqa_lat`, all seasons pooled, all / day / night, bands with ≥ 500
matchups: `zonal_sigma_5deg.pdf`.

**Result** (2026-10-26, R2025b, `cornillon-laptop`; log `run_2026-10-26.txt`).

- 98.30 % of matchups fall in the same region under orbit and geo5.
- geo5 reproduces every one of the 20 Table 4 cells to within 0.003 °C in each σ; 57 of the
  60 differences are ≤ 0.002 °C.
- The day/night split matters for AMSR-E: night/day σ_AMSR-E are 0.266–0.273 / 0.286–0.300
  (R2/R4) and 0.353–0.405 / 0.402–0.422 (R1/R5). geo3 pools them: tropical band
  0.274–0.282, southern band 0.372–0.408.
- The zonal profile resolves structure the five regions average over: σ_buoy runs from
  0.127 °C at 7.5°S to 0.345 at 42.5°S and 0.384 at 42.5°N; σ_MODIS peaks at 0.330 at 2.5°N;
  σ_AMSR-E has a 0.26–0.27 floor from 17.5°S to 22.5°N and rises to 0.41–0.43 poleward of
  40°. AMSR-E day exceeds night by 0.01–0.03 °C in every band from 47.5°S to 7.5°N, the two
  agree within 0.002 °C from 17.5°N to 27.5°N, and poleward of 30°N the difference is mixed
  (−0.007 to +0.054 °C, sparse bands). MODIS night exceeds day by 0.01–0.03 °C from 27.5°S
  to 12.5°N and day exceeds night by 0.03 °C at 17.5–22.5°N.

**Reading.** Table 2 already says its regions are latitude band × branch with no
across-track selection; this confirms it numerically — the orbit-position definition adds
nothing beyond `l2eqa_lat` and `is_day`. Unmeasured: why σ_buoy peaks near 40–45° in both
hemispheres (one candidate is the representativeness term, which Eq. 6 assigns to the buoy,
being largest at the western-boundary-current and Southern Ocean fronts).

## By season (2026-10-26, `LOG.md` P556)

`zonal_sigma_by_season.m`: the same 5° bands × season × branch (all / day / night), bands
with ≥ 500 matchups; figure `zonal_sigma_5deg_season.pdf` (rows all / day / night, columns
σ_AMSR-E / σ_MODIS / σ_buoy, one line per season); log `run_2026-10-26_season.txt`.

- **σ_AMSR-E is larger in local winter.** 32.5°N: DJF 0.394, JJA 0.292; 42.5°N: 0.455 vs
  0.346. 27.5°S: JJA 0.330, DJF 0.275; 32.5°S: 0.366 vs 0.314.
- **σ_MODIS's tropical maximum moves with the season.** Largest band value DJF 0.358 at 2.5°N,
  JJA 0.372 at 12.5°N (JJA at 2.5°N is 0.302) — consistent with the ITCZ's migration, which is
  an interpretation, not tested here.
- **σ_buoy** has little seasonal signal; its 40–45° peaks are present in every season.
- Poleward of 50° the bands hold 1,000–8,000 matchups per season and the lines are noisy.

## Variable bands (2026-10-26, `LOG.md` P558)

`zonal_sigma_by_season([],[],[],[-70 -60 -50 -40:5:40 50 60 70 80],'var')`: 5° bands within
40° of the Equator, 10° poleward. Figures `zonal_sigma_var.pdf` (all months; all / day /
night, grey bars mark each band's extent on the "all" line) and `zonal_sigma_var_season.pdf`;
log `run_2026-10-26_var.txt`.

- The "all" rows are smooth poleward of 40° now; the 10° bands hold 5,000–44,000 matchups per
  season, except 60–70°S (1,451 DJF, 1,978 MAM, < 500 JJA and SON).
- Split by branch as well, the poleward bands hold 1,200–5,000 per season and stay noisy
  (e.g. 60–70°S MAM day σ_AMSR-E 0.558 on 636 matchups; 70–80°N DJF day σ_MODIS 0.102).

## Paper figures (2026-10-26, Task #53, D77)

Same call with the pairwise SDs and f_A added and `minNSeason` = 2000: `zonal_sigma_var.pdf` →
`LATEX/figures/zonal_sigma.pdf` (no band bars, Peter P73) and `zonal_sigma_var_season_all.pdf`
→ `LATEX/figures/zonal_sigma_season.pdf`. `run_2026-10-26_var.txt` now carries every band ×
season × branch with σ, sd(A−M), sd(A−B), sd(M−B) and f_A; the numbers quoted in §5.7, §6.5, §8
and §9 come from it. Across the 88 drawn band–season strata: r(σ_buoy, σ_A) 0.79,
r(σ_buoy, σ_M) −0.63, r(σ_A, σ_M) −0.76, r(σ(A−B), σ_A) 0.96, r(σ(M−B), σ_M) 0.19,
r(σ(A−M), σ_A) 0.84 (0.835 at full precision, `run_2026-10-26_scatter.txt`; 0.83 from the 3-decimal log with numpy, which the text first carried).

## Fig. `sigma_scatter` and Appendix A on latitude bands (2026-10-26, P75)

- `plot_zonal_sigma_scatter('var')` → `LATEX/figures/sigma_scatter_pair.pdf`; log
  `run_2026-10-26_scatter.txt`. 88 strata (day and night pooled, ≥ 2,000 matchups): σ(A−M)
  0.350–0.561, f_A 0.29–0.95, r(σ_A, σ_M) −0.76, r(σ(A−M), σ_A) 0.84, r(f_A, |lat|) 0.81;
  identity residual 1.1e-16 °C².
- `appendix_region_sigma_profiles('Generation','pcmask','Strata','latitude','CloudCheck',false)`
  → `LATEX/figures/latband_sigma_across_track.pdf`; log `run_2026-10-26_appendix_latband.txt`.
  Bands 70–40°S, 40–15°S, 15°S–15°N, 15–40°N, 40–80°N. Convolved σ_MODIS over column bins:
  0.154–0.223, 0.187–0.322, 0.268–0.392, 0.243–0.384, 0.206–0.297 °C; the nadir minimum and
  edge rise are clear in the three bands between 40°S and 40°N, weak and noisy poleward.

## Sampling uncertainty of the band strata (2026-10-27, `LOG.md` P567)

`zonal_sigma_bootstrap(1000)` (logs `run_2026-10-27_bootstrap.txt`, minN 500, and
`run_2026-10-27_bootstrap_min2000.txt`, minN 2000), B = 1000 resamples, each the size of its
stratum. Global 95 % width 0.0010 (σ_A), 0.0009 (σ_M). The 88 drawn band × season strata
(N 2,882–61,325): bootstrap SD median 0.0018 / 0.0020 / 0.0024 (σ_A / σ_M / σ_B), max 0.0063 /
0.0143 / 0.0078; strata with N ≥ 10,000 max 0.0035 / 0.0046 / 0.0060. Band × branch strata
(N ≥ 2,000): max 0.0061 / 0.0081 / 0.0064. So the inherited "differences > 0.01 °C exceed
sampling noise" (measured on the ≥ 143,000-matchup orbit strata) does not hold for the
smallest band strata: a 95 % difference threshold is ≈ 2.8 × SD, ≈ 0.006 °C typical, up to
≈ 0.04 °C for the sparsest.

## Bootstrap bars on the paper figures (2026-10-27, `LOG.md` P570)

`zonal_sigma_by_season('pcmask', [], 500, [-70 -60 -50 -40:5:40 50 60 70 80], 'var', 2000, 1000)`
(log `run_2026-10-27_var_boot.txt`, 149 s): σ tables identical to `run_2026-10-26_var.txt`;
±2 bootstrap SD bars added to `zonal_sigma_var.pdf` and `zonal_sigma_var_season_all.pdf`,
copied to `LATEX/figures/zonal_sigma.pdf` and `zonal_sigma_season.pdf` (D79).

## Stratum sizes and the quoted differences (2026-10-27, `LOG.md` P571)

- `stratum_size_histogram()` → `stratum_size_histogram.pdf/.png` (diagnostic; log
  `run_2026-10-27_stratum_sizes.txt`). Global solution excluded. Band × branch: 69 solutions,
  N 1,269–187,331 (median 61,258); band × season: 88, N 2,882–61,325 (median 27,178);
  Appendix A across-track bins: 103, N 1,787–48,460; 2° cells: 5,452, N 100–8,869 (median 290,
  5,049 below 1,000).
- `check_zonal_differences()` (log `run_2026-10-27_differences.txt`): each day–night and local
  winter–summer difference quoted in §6.5 and §8, z = d / √(sd₁² + sd₂²). All quoted §6.5
  differences have |z| ≥ 4.3; the 15–30°N σ_A day–night differences quoted as "at most 0.002"
  are within noise, as the text implies. One §8 claim failed: σ_MODIS smaller in local winter
  at 60–70°N, d = −0.016, z = −1.4; sentence hedged.
