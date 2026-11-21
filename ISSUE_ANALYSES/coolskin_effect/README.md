# `coolskin_effect`

**Functions used:** `ISSUE_ANALYSES/Matlab/coolskin_sigma_effect.m` (calls `matchup_source`,
`read_matchup_table`, `iterative_clip`, `three_way_sigma`).

**Question** (Task #51, Peter, 2026-10-23). What are the three-way σ after the filter cascade if
convolved MODIS is *not* cool-skin corrected (§5.2, "We correct the convolved MODIS value to the
sub-skin reference frame using the empirical relation of Donlon et al.")?

**Design.** Headline matchups (`pcmask`, D66 period), pre-clip table (cascade stages 1–4,
2,521,372 rows). Convolved MODIS two ways: corrected (`conv_modis_sst_cs`, the headline) and
uncorrected (`l2eqa_conv_modis_sst`). The iterative-3σ clip acts on A − M, so it depends on the
correction; three configurations:

- (a) corrected, clip on its own A − M — the headline;
- (b) uncorrected, clip on its own A − M;
- (c) uncorrected, on exactly the rows (a) keeps.

**Result** (2026-10-23, R2025b, `cornillon-laptop`; log `run_2026-10-23_2027.txt`). (a)
reproduces the printed headline (0.321 / 0.269 / 0.232, N 2,484,326).

| configuration | N | σ_AMSR-E | σ_MODIS | σ_buoy | mean(M − B) | mean(A − M) |
|---|---:|---:|---:|---:|---:|---:|
| (a) corrected, own clip | 2,484,326 | 0.3206 | 0.2685 | 0.2323 | −0.0002 | −0.0305 |
| (b) uncorrected, own clip | 2,484,701 | 0.3207 | 0.2726 | 0.2320 | −0.1995 | +0.1690 |
| (c) uncorrected, rows of (a) | 2,484,326 | 0.3208 | 0.2723 | 0.2320 | −0.1994 | +0.1687 |

The correction −ΔT_cs has mean +0.199 °C and SD 0.047 °C over the pre-clip rows (range
+0.141 to +0.440 °C). The clips of (a) and (b) differ by 1,685 / 2,060 rows.

**Reading.** The correction is mostly a mean shift (≈ 0.2 °C), which the three-way solution
ignores. Its wind-dependent part raises σ_MODIS by 0.004 °C (1.5 %) when left out, and changes
σ_AMSR-E and σ_buoy by ≤ 0.0003 °C. sqrt(0.2726² − 0.2685²) = 0.047 °C, the SD of the correction
itself: the omitted wind-dependent term adds to the MODIS error as if uncorrelated with it.
