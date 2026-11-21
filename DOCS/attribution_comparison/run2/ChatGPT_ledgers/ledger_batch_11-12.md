### (a) Heading inventory

**2026-09-12_0738_CEST_cornillon-laptop_part1of2.md**

## P1 · 2026-09-12 07:38 CEST · Validate the 2002 natural-neighbour parquet → Natural-neighbour versus nearest AMSR-E sampling
## P2 · 2026-09-12 08:29 CEST · Diagnose the lost AMSR-E; 1 km MODIS three-way → Natural-neighbour versus nearest AMSR-E sampling; AMSR-E longitude-branch defect; MODIS representation changes allocation of area mismatch
## P3 · 2026-09-12 13:43 CEST · Does the fix move σ; two 1 km analyses → AMSR-E longitude-branch defect; MODIS representation changes allocation of area mismatch
## P4 · 2026-09-12 15:14 CEST · Confirm N-only; write D57 and D58 → AMSR-E longitude-branch defect; MODIS representation changes allocation of area mismatch
## P5 · 2026-09-12 15:50 CEST · One table for all six three-way comparisons → Natural-neighbour versus nearest AMSR-E sampling; 1 km versus 10 km MODIS–buoy spread; MODIS representation changes allocation of area mismatch; Correlated-error sensitivity simulation
## P6 · 2026-09-13 16:04 CEST · Four years, shared N, bootstrap; the 10 km question → 1 km versus 10 km MODIS–buoy spread; Bootstrap sampling uncertainty versus systematic uncertainty; Clipping-threshold sensitivity; Comparison with Gentemann and reversed sensor ordering; Cloud-neighbourhood invalid count predicts MODIS estimate
## P7 · 2026-09-13 17:20 CEST · Define the terms; the clip conventions → 1 km versus 10 km MODIS–buoy spread; Bootstrap sampling uncertainty versus systematic uncertainty
## P8 · 2026-09-13 17:29 CEST · Would the cleanest AMSR-E cases give truer σ? → Covariance limits interpretation of stratified estimates; Correlated-error sensitivity simulation; Matched-wind explanation of AMSR-E day–night difference; Global three-way error estimates
## ⚙ Background event · 2026-09-13 17:45 CEST · Mount-retry job completed; nothing new → none

**2026-09-12_0738_CEST_cornillon-laptop_part2of2.md**

The supplied text ends during P17’s response. I cannot see whether anything follows; the last visible heading is P17.

## P9 · 2026-09-14 08:22 CEST · Seven years; does AMSR-E error leak into the other σ? → Covariance limits interpretation of stratified estimates; Matched-wind explanation of AMSR-E day–night difference; AMSR-E errors rise toward high latitudes; MODIS errors peak in tropics and tropical Atlantic; 1 km versus 10 km MODIS–buoy spread
## P10 · 2026-09-15 11:51 CEST · Ten years; the cost of a clean-regime headline → Natural-neighbour versus nearest AMSR-E sampling; 1 km versus 10 km MODIS–buoy spread; Satellite ordering under shared error covariance; Comparison with Gentemann and reversed sensor ordering; Data-derived upper error bounds
## P11 · 2026-09-16 09:37 CEST · Cloud-edge in the clean regime; split the docs → Cloud-neighbourhood invalid count predicts MODIS estimate; Natural-neighbour versus nearest AMSR-E sampling; Three-way decomposition and point-to-footprint mismatch; Correlated-error sensitivity simulation; Satellite ordering under shared error covariance
## P12 · 2026-09-16 10:21 CEST · Show every underscore; one equation per line → Three-way decomposition and point-to-footprint mismatch; Correlated-error sensitivity simulation
## P13 · 2026-09-16 10:28 CEST · Earlier docs too; commit and push → none
## P14 · 2026-09-16 11:35 CEST · Derive `σ̂_A²` from the pairwise variances → Covariance-of-differences form of three-way estimates; Three-way decomposition and point-to-footprint mismatch; Explicit buoy–satellite zero-covariance assumptions
## P15 · 2026-09-17 11:53 CEST · Generalise the underscore rule; remove the stray line → Covariance-of-differences form of three-way estimates
## P16 · 2026-09-17 11:58 CEST · Peter takes `claude-config` from here → Covariance-of-differences form of three-way estimates
## P17 · 2026-09-17 12:05 CEST · Commit `main.pdf` and close the session → none

**2026-09-26_0841_EDT_satdat1.md**

## P1 · 2026-09-26 08:40 EDT · Pull, then re-raise the open asks → Natural-neighbour versus nearest AMSR-E sampling
## P2 · 2026-09-26 08:47 EDT · Ask 1 answered: run per year → Natural-neighbour versus nearest AMSR-E sampling
## P3 · 2026-09-26 08:58 EDT · Where are the ten-year results → Natural-neighbour versus nearest AMSR-E sampling
## ⚙ Background event · 2026-09-26 09:00 EDT · The ten-year run finished → Natural-neighbour versus nearest AMSR-E sampling
## P4 · 2026-09-26 09:08 EDT · Run the ten-year pooled; commit and push → Natural-neighbour versus nearest AMSR-E sampling; Global three-way error estimates
## ⚙ Background event · 2026-09-26 09:19 EDT · The pooled run finished → Natural-neighbour versus nearest AMSR-E sampling; Global three-way error estimates

### (b) Complete running ledger

Level-2 global three-way analysis with footprint-convolved MODIS — NA (baseline), pending, pending  
Natural-neighbour versus nearest AMSR-E sampling — 0807_1209 P15, human and assistant; human identified wrong analysis field; assistant tested rebuilt field, p  
AMSR-E longitude-branch defect — 0912_0738 P2, assistant discovered during human-requested investigation, i  
AMSR-E proximity-quality mask and headline correction — 1012_1518 P29, pending, pending  
Platform selection and comparative differences — NA (baseline), pending, pending  
Spatial averaging suppresses small-scale MODIS noise — NA (baseline), pending, pending  
1 km versus 10 km MODIS–buoy spread — 0912_0738 P5, assistant found small reduction with averaging; human requested comparison, i  
Buoy-iterated nearest-cell matchups — NA (baseline), pending, pending  
Matchup tables with 3×3 and 9×9 fields — 0829_1230 P45, human specified fields and later requested std/count additions and seeded search; assistant implemented and checked, p  
One matchup per satellite cell — 1103_1429 P43, pending, pending  
One matchup per buoy per orbit — 1103_1429 P58, pending, pending  
All-valid 3×3 nearby-cloud screen — NA (baseline), pending, pending  
Cool-skin correction — NA (baseline), pending, pending  
Cool-skin correction sensitivity — 1021_1556 P45, pending, pending  
Diurnal-warming exclusion and wind-bias diagnostic — NA (baseline), pending, pending  
Three-way decomposition and point-to-footprint mismatch — NA (baseline), human; assistant explained allocation, p  
Covariance-of-differences form of three-way estimates — 0912_0738 P14, human supplied algebra; assistant factorised and verified, i  
Explicit buoy–satellite zero-covariance assumptions — 0807_1209 P34, human proposed covariance terms; assistant identified undisclosed bound assumptions, i  
Heavy-tailed residuals and iterative clipping — NA (baseline), pending, pending  
Clipping-threshold sensitivity — NA (baseline), humans, E  
Clipping induces sensor-error correlation — 1021_1556 P61, pending, pending  
MAD and unclipped estimator comparison — NA (baseline), humans, p  
Buoy MAD interpretation correction — 0824_1617 P11, assistant identified unsupported baseline interpretation; human selected revision, i  
Bootstrap sampling uncertainty versus systematic uncertainty — NA (baseline), humans, p  
Orbit-level bootstrap — 0829_1230 P1, assistant used orbit clustering and found iid understatement, i  
Correlated-error sensitivity simulation — NA (baseline), humans, p  
Fractional correlation bias depends on input ratios — 0824_1617 P19, assistant derived and added, i  
Negative sensor-error correlation reverses bias — 1103_1429 P78, pending, pending  
Data-derived upper error bounds — 0806_1145 P3, assistant; human supplied pairwise derivation, i  
Sign-free lower error bounds — 1103_1429 P84, pending, pending  
Satellite ordering under shared error covariance — 0912_0738 P10, assistant identified equal covariance shifts and ordering invariance, i  
Global three-way error estimates — NA (baseline), pending, pending  
Day–night global error differences — NA (baseline), humans, E  
Cloud-neighbourhood invalid count predicts MODIS estimate — NA (baseline), pending, pending  
AMSR-E and buoy estimates versus nearby cloud — NA (baseline), pending, pending  
Within-bin clipping for cloud stratification — 1006_2146 P28, pending, pending  
Wind-speed dependence of three error estimates — 0807_1209 P28, human and assistant, i  
Matched-wind explanation of AMSR-E day–night difference — 0807_1209 P26, assistant proposed literature-based correction; human challenged and reshaped tests, i  
AMSR-E errors rise toward high latitudes — NA (baseline), pending, pending  
Cold water versus wind in poleward AMSR-E rise — 1030_2136 P24, pending, pending  
MODIS errors peak in tropics and tropical Atlantic — NA (baseline), pending, pending  
Buoy estimates peak in spatially variable regions — NA (baseline), human; assistant computed supporting diagnostics, p  
Seasonal and hemispheric contrasts — 0723_1615 P3, human-directed stratification; assistant processed and checked, p  
Correct region-boundary description — 0807_1209 P51, human identified discrepancy; assistant checked contour and drafted correction, p  
MODIS error rises away from nadir — 1009_2020 P4, pending, pending  
Comparison with Gentemann and reversed sensor ordering — NA (baseline), humans, E  
Cloud contamination as contributor to Gentemann difference — NA (baseline), pending, pending  
Sensor-area mismatch as contributor to Gentemann difference — NA (baseline), pending, pending  
Correction of Gentemann cloud-screen description — 1012_1518 P24, pending, pending  
Comparison with AATSR-based studies and sampling — 1021_1556 P98, pending, pending  
Buoy estimate increases with neighbourhood SST variability — 0829_1230 P4, human proposed homogeneity stratification; assistant computed range-based result, p  
Drifting versus tropical moored buoy estimates — 1030_2136 P29, pending, pending  
Covariance limits interpretation of stratified estimates — 0807_1209 P12, human and assistant, i  
Wind-dependent covariance as a possible explanation — 1021_1556 P130, pending, pending  
MODIS temperature-dependent retrieval amplification hypothesis — 0806_1502 P6, human; assistant developed presentation, p  
Cold-water microwave sensitivity mechanism — 1030_2136 P24, pending, pending  
Seasonal and hemispheric mechanism hypotheses — NA, pending, pending  
MODIS representation changes allocation of area mismatch — 0912_0738 P2, human requested scale comparison; assistant identified redistribution, i  
Partial-footprint coverage and correlated area terms — NA, pending, pending  
General Level-3 area-mismatch decomposition — NA, pending, pending  
Sample-size limits and sparse-stratum caveats — 0807_1209 P25, human requested audit; assistant found unsupported blanket claim and verified limits, i

The longitude defect, covariance-of-differences form, and ordering-invariance entries are provisional candidates; their presence in the current manuscript still needs checking at MERGE. The session’s stronger claims about covariance and the longitude defect require the qualifications stated in the later logs.

### (c)

BATCH DONE