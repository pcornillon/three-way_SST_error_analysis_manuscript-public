2026-08-24_1617_MDT_cornillon-laptop.md

## P1 · 2026-08-24 15:16 PDT · read the rewritten §7.1 paragraphs → Day–night global error differences; Comparison with Gentemann and reversed sensor ordering; MAD and unclipped estimator comparison
## P2 · 2026-08-24 15:32 PDT · apply the §7.1 fixes → Day–night global error differences; Comparison with Gentemann and reversed sensor ordering; MAD and unclipped estimator comparison
## P3 · 2026-08-24 15:39 PDT · Gentemann 2014 is single-authored → Comparison with Gentemann and reversed sensor ordering
## P4 · 2026-08-24 15:41 PDT · commit and push → none
## P5 · 2026-08-24 15:46 PDT · is it safe to exit? → none
## P6 · 2026-08-24 15:50 PDT · TeXShop was what rebuilt the PDF → none
## P7 · 2026-08-24 15:52 PDT · keep manuscript and bookkeeping commits together → none
## P8 · 2026-08-24 15:58 PDT · where the colon belongs in the §7.1 opener → MAD and unclipped estimator comparison
## P9 · 2026-08-24 16:01 PDT · reorder the sentence, gloss in parentheses → MAD and unclipped estimator comparison
## P10 · 2026-08-24 16:02 PDT · commit and push → none
## P11 · 2026-08-24 19:15 PDT · fix the "Robustness across estimators" paragraph → MAD and unclipped estimator comparison; Buoy MAD interpretation correction
## P12 · 2026-08-24 19:41 PDT · how load-bearing are MAD and the Monte Carlo? → MAD and unclipped estimator comparison; Buoy MAD interpretation correction; Correlated-error sensitivity simulation
## P13 · 2026-08-24 20:12 PDT · cut MAD, merge §7.5, find citations → Correlated-error sensitivity simulation; Buoy MAD interpretation correction
## P14 · 2026-08-25 10:56 PDT · same prompt resent — execute it → MAD and unclipped estimator comparison; Buoy MAD interpretation correction; Correlated-error sensitivity simulation
## P15 · 2026-08-25 20:03 PDT · commit and push → none
## P16 · 2026-08-27 07:11 PDT · refresh STATUS.md's prose thread → none
## P17 · 2026-08-27 07:22 PDT · "can be compared" or "are compared"? → Matched-wind explanation of AMSR-E day–night difference
## P18 · 2026-08-27 07:25 PDT · drop the relative clause entirely → Matched-wind explanation of AMSR-E day–night difference
## P19 · 2026-08-27 07:36 PDT · the simulation's input sigmas are never stated → Correlated-error sensitivity simulation; Fractional correlation bias depends on input ratios
## P20 · 2026-08-27 07:43 PDT · are the values still needed in the caption? → Correlated-error sensitivity simulation
## P21 · 2026-08-27 09:48 PDT · commit and push → none

2026-08-25_2303_EDT_cornillon-laptop.md

## P1 · 2026-08-25 23:03 EDT · classify how criticism was handled → none
## P2 · 2026-08-26 12:09 EDT · name the repo; include Peter’s own criticisms → none
## P3 · 2026-08-27 13:07 EDT · two answers on the scope of the coding → none
## P4 · 2026-08-27 13:10 EDT · redo the summary as class and count → MODIS temperature-dependent retrieval amplification hypothesis
## P5 · 2026-08-27 13:33 EDT · how many of the extra issues are significant → Natural-neighbour versus nearest AMSR-E sampling; Buoy MAD interpretation correction

**Running ledger**

Level-2 global three-way analysis with footprint-convolved MODIS — NA (baseline), pending, pending  
Natural-neighbour versus nearest AMSR-E sampling — 0807_1209 P15, human and assistant; human identified wrong analysis field, p  
AMSR-E proximity-quality mask and headline correction — 1012_1518 P29, pending, pending  
Platform selection and comparative differences — NA (baseline), pending, pending  
Spatial averaging suppresses small-scale MODIS noise — NA (baseline), pending, pending  
1 km versus 10 km MODIS–buoy spread — 0912_0738 P5, assistant found small reduction with averaging; human requested comparison, i  
Buoy-iterated nearest-cell matchups — NA (baseline), pending, pending  
Matchup tables with 3×3 and 9×9 fields — 0829_1230 P45, human specified fields; assistant implemented and checked, p  
One matchup per satellite cell — 1103_1429 P43, pending, pending  
One matchup per buoy per orbit — 1103_1429 P58, pending, pending  
All-valid 3×3 nearby-cloud screen — NA (baseline), pending, pending  
Cool-skin correction — NA (baseline), pending, pending  
Cool-skin correction sensitivity — 1021_1556 P45, pending, pending  
Diurnal-warming exclusion and wind-bias diagnostic — NA (baseline), pending, pending  
Three-way decomposition and point-to-footprint mismatch — NA (baseline), pending, pending  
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
Buoy estimates peak in spatially variable regions — NA (baseline), pending, pending  
Seasonal and hemispheric contrasts — 0723_1615 P3, human-directed stratification; assistant processed and checked, p  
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

BATCH DONE