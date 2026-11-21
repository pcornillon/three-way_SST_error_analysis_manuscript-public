# Pairwise difference distributions — the measurement behind Table 3's estimator columns

Run 2026-08-29, `pairwise_estimator_stats.m`, MATLAB R2025b. Every number below is
measured from `matchups_preclip.parquet` (2,959,813 triples, all finite), not
back-solved from Table 3.

## Validation first

The three-way solution built from these measured pairwise scales reproduces every
computed column of Table 3 exactly:

| | σ_AMSR-E | σ_MODIS | σ_buoy |
|---|---|---|---|
| pre-clip, ordinary SD → Table 3 *Unclipped* | 0.471 | 0.312 | 0.235 |
| pre-clip, scaled MAD → Table 3 *MAD-based* | 0.363 | 0.269 | 0.169 |
| post-clip, ordinary SD → Table 3 *Iterative 3σ* | 0.374 | 0.270 | 0.243 |

The clip removes **2.27 %** of the pre-clip sample (2,959,813 → 2,892,670), against
0.27 % for a Gaussian 3σ clip. §6.4's quoted kurtosis ≈ 17 and skewness ≈ 1 for A−M
also reproduce (17.26 and 1.08).

## The measurement

### Pre-clip table, N = 2,959,813

| pair | mean | SD | 1.4826·MAD | MAD/SD | skewness | excess kurtosis |
|------|-----:|---:|-----------:|-------:|---------:|----------------:|
| A−M | 0.0275 | 0.5649 | 0.4521 | 0.800 | +1.08 | 17.26 |
| A−B | 0.0127 | 0.5262 | 0.4003 | **0.761** | **+1.22** | **19.38** |
| M−B | −0.0148 | 0.3908 | 0.3177 | **0.813** | −0.38 | 14.88 |

### Post-clip table, N = 2,892,670

| pair | mean | SD | 1.4826·MAD | MAD/SD | skewness | excess kurtosis |
|------|-----:|---:|-----------:|-------:|---------:|----------------:|
| A−M | 0.0008 | 0.4611 | 0.4396 | 0.953 | +0.12 | 0.13 |
| A−B | −0.0054 | 0.4457 | 0.3855 | 0.865 | +0.23 | 1.45 |
| M−B | −0.0062 | 0.3633 | 0.3143 | 0.865 | −0.08 | 2.01 |

## Five things this settles

**1. There is no buoy signature in the MAD/SD ratios.** On one table the ratios are
0.800 (A−M), 0.761 (A−B), 0.813 (M−B): the two buoy-containing pairs sit at *opposite*
ends, with the satellite pair between them. The 0.98 / 0.90 / 0.88 pattern that appeared
to place the non-Gaussianity in the buoy pairs was an artefact of comparing pre-clip MAD
against post-clip variance. **D42's central finding is confirmed by measurement.**

**2. But the buoy's estimator gap is *not* a table artefact.** On the post-clip table
alone, MAD gives σ_buoy = 0.165 against 0.243 for ordinary SD — a ratio of 0.68, where
MODIS gives 0.99 and AMSR-E 0.93. The gap survives on a single table. So D42 was right
to cut the claim but understated why: the effect is real, it is simply not a property of
the buoy.

**3. The non-Gaussian structure follows AMSR-E, not the buoy.** A−B is the most
non-Gaussian pair on every measure — lowest MAD/SD, highest skewness, highest excess
kurtosis — and A−M is close behind. M−B is the least non-Gaussian of the three and is
the only one that is *negatively* skewed. Both pairs containing AMSR-E carry a positive
skew of ≈ +1.1 to +1.2; the pair without it does not. That is a warm tail in AMSR-E,
and it is consistent with §6.7's finding that essentially all the geo-temporal
variability in this matchup set is AMSR-E's.

**4. The clip Gaussianises A−M by construction and leaves the other two pairs alone.**
Post-clip, A−M has excess kurtosis 0.13 — Gaussian — while A−B and M−B retain 1.45 and
2.01. Equation (11) trims on A−M, so this is expected, but it qualifies §7.1's
"the clip removes the leverage of the tails without eating into the core": that is
demonstrated for A−M and not for the pairs the buoy solution leans on.

**5. The unclipped → MAD change is nearly, but not exactly, a uniform rescaling.** The
three ratios cluster at 0.791 ± 0.026. A perfectly uniform rescale would move every
recovered σ by −20.9 % and carry no information about any instrument. What remains after
that common part is removed is ≈ ±9 %, and it is split equally and oppositely between
σ_MODIS (+8.9 %) and σ_buoy (−9.1 %), because V_AB enters their solutions with opposite
signs. The buoy is one half of a matched pair, not a uniquely sensitive entry.

## Consequence for the manuscript

The §7.1 *Robustness across estimators* paragraph is still wrong, and differently wrong
from what D42 recorded. Its "arithmetic grounds alone" explanation is refuted by point 5;
its implicit attribution of non-Gaussian structure to the buoy is refuted by point 3,
which points the other way. A defensible replacement can now be written from measurement
rather than from back-solving — see the open ASK in the session log for 2026-08-29.
