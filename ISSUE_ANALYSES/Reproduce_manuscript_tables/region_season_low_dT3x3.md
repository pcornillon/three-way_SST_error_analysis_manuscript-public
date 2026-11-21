# Does the AMSR-E swath structure survive a spatial-homogeneity cut?

Run 2026-09-01, `region_season_low_dT3x3.m`, MATLAB R2025b, with B = 500 bootstrap
resamples per stratum, as for the published Table 4. The 6-region × 4-season
stratification of Table 4 / Figure 10, recomputed on the most homogeneous decile of
the post-clip table — `dT3x3 < 0.155` °C, where `dT3x3` is the max−min MODIS SST over
the 3×3 L2eqa neighbourhood (30 km) — and set beside the full-table result. Raw
comparison in `region_season_low_dT3x3.csv`.

The clip is not re-run on the subset (D49): `matchups_filtered.parquet` already
carries the global iterative-3σ clip and the decile partitions it, so every stratum
keeps the headline threshold.

## The sample is sufficient

**All 24 strata retain more than 2,400 matchups**, against the hoped-for 1,000. The
thinnest are R5 MAM (2,465), R5 JJA (2,425) and R5 DJF (3,248); the largest is R4 JJA
(27,598). The retained fraction is not uniform across strata — 5.1 % in R3 JJA against
17.4 % in R4 DJF — so homogeneous scenes are distributed unevenly *within* the
stratification as well as between regions. Every comparison below is nevertheless
region-by-region and season-by-season, so it is a sub-sample of the same stratum
rather than a different one.

## The answer: the AMSR-E structure is untouched, and the buoy collapses

Region means over the four seasons:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 20%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
<col style="width: 10%;">
</colgroup>
<thead>
<tr>
<th align="left">Region</th>
<th align="right">σ_A full</th>
<th align="right">σ_A low</th>
<th align="right">σ_M full</th>
<th align="right">σ_M low</th>
<th align="right">σ_B full</th>
<th align="right">σ_B low</th>
<th align="right">f_A full</th>
<th align="right">f_A low</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>R1 southern night</td><td align="right">0.415</td><td align="right">0.419</td>
<td align="right">0.205</td><td align="right">0.157</td><td align="right">0.298</td><td align="right">0.171</td><td align="right">0.80</td><td align="right">0.88</td>
</tr>
<tr style="background:transparent;">
<td>R2 tropical night</td><td align="right">0.299</td><td align="right">0.300</td>
<td align="right">0.293</td><td align="right">0.237</td><td align="right">0.185</td><td align="right">0.130</td><td align="right">0.51</td><td align="right">0.62</td>
</tr>
<tr style="background:transparent;">
<td>R3 northern</td><td align="right">0.416</td><td align="right">0.419</td>
<td align="right">0.262</td><td align="right">0.228</td><td align="right">0.304</td><td align="right">0.193</td><td align="right">0.71</td><td align="right">0.76</td>
</tr>
<tr style="background:transparent;">
<td>R4 tropical day</td><td align="right">0.327</td><td align="right">0.333</td>
<td align="right">0.289</td><td align="right">0.267</td><td align="right">0.188</td><td align="right">0.133</td><td align="right">0.56</td><td align="right">0.61</td>
</tr>
<tr style="background:transparent;">
<td>R5 southern day, left</td><td align="right">0.437</td><td align="right">0.435</td>
<td align="right">0.194</td><td align="right">0.148</td><td align="right">0.290</td><td align="right">0.181</td><td align="right">0.84</td><td align="right">0.89</td>
</tr>
<tr style="background:transparent;">
<td>R6 southern day, right</td><td align="right">0.520</td><td align="right">0.522</td>
<td align="right">0.176</td><td align="right">0.121</td><td align="right">0.286</td><td align="right">0.187</td><td align="right">0.89</td><td align="right">0.93</td>
</tr>
</tbody>
</table>

**σ_AMSR-E barely moves; σ_buoy collapses.** In the region means the largest change
in σ_AMSR-E is +0.006 °C against a between-region spread of 0.299 to 0.520 °C, while
σ_buoy falls by 30 % (R2) to 43 % (R1).

**But at the level of an individual stratum σ_AMSR-E is not statistically
unchanged, and the bootstrap says so.** This corrects the first reading of this run,
which was made before the CIs existed. Comparing each stratum's change against its own
bootstrap standard deviation in the decile — a conservative denominator, since the
decile is a subset of the full table and the two estimates are therefore positively
correlated, making the true SD of the difference smaller:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr>
<th align="left"></th>
<th align="right">σ_AMSR-E</th>
<th align="right">σ_buoy</th>
<th align="right">ratio</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>rms change over 24 strata</td>
<td align="right">0.0137 °C</td><td align="right">0.0975 °C</td><td align="right">7.1×</td>
</tr>
<tr style="background:transparent;">
<td>mean change</td>
<td align="right">+0.0024 °C</td><td align="right">−0.0927 °C</td><td align="right">—</td>
</tr>
<tr style="background:transparent;">
<td>strata with |z| &gt; 2</td>
<td align="right">14 of 24</td><td align="right">24 of 24</td><td align="right">—</td>
</tr>
<tr style="background:transparent;">
<td>sign of the change</td>
<td align="right">13 up, 11 down</td><td align="right">0 up, 24 down</td><td align="right">—</td>
</tr>
</tbody>
</table>

So σ_AMSR-E does shift in individual strata, by up to 0.037 °C and at up to 8.4
bootstrap SD. The distinction that matters is that those shifts are **scattered in
sign and cancel in the mean** (+0.0024 °C over 24 strata), whereas every one of the
24 σ_buoy changes is negative and seven times larger in rms. A homogeneity cut
removes a coherent, one-signed contribution from σ_buoy and leaves σ_AMSR-E with
nothing but noise-like reshuffling — which is the distinction between an effect and
its absence, and is what "unchanged" should be taken to mean here.

**σ_MODIS falls in every region too** (0.176 → 0.121 in R6, 0.293 → 0.237 in R2),
which is why f_A rises everywhere: the AMSR-E share of Var(A−M) goes up not because
AMSR-E got worse but because MODIS got better.

## The two features that matter, individually

**The daytime left–right asymmetry survives and slightly strengthens.**
σ_AMSR-E(R6) − σ_AMSR-E(R5):

| season | full table | dT3x3 < 0.155 |
|---|---:|---:|
| DJF | +0.004 | +0.009 |
| MAM | +0.109 | +0.100 |
| JJA | **+0.181** | **+0.203** |
| SON | +0.039 | +0.036 |

The JJA contrast — the sharpest single feature in the paper — is *larger* on
homogeneous scenes. R6 JJA itself goes 0.628 → 0.648 °C while R5 JJA goes 0.447 →
0.446. Whatever produces it does not care about the local SST gradient.

**The |latitude| dependence survives unchanged.** Tropical R2 and R4 sit at 0.300 and
0.333 °C in the decile against 0.299 and 0.327 on the full table; the four
high-latitude regions sit at 0.419, 0.419, 0.435 and 0.522 against 0.415, 0.416,
0.437 and 0.520. The ordering, the magnitudes and the tropical-to-high-latitude
factor of ~1.5 are all preserved.

## What this settles

Peter's expectation is confirmed on both counts. The right-daytime-southern-hemisphere
bump and the rise of σ_AMSR-E with |latitude| are **not** point-versus-areal
representativeness in disguise: a cut that removes 30–43 % of the recovered buoy error
leaves them entirely intact. They remain candidates for a retrieval or
viewing-geometry mechanism, and the stray-solar-radiation hypothesis of the 2026-08-28
session is untouched by this test — neither supported nor weakened, since it makes no
prediction about SST homogeneity.

The corollary for §7.1 and §8 is that the two signals are separable: the
representativeness contribution lives in σ_buoy and, to a lesser extent, σ_MODIS,
while the swath structure lives in σ_AMSR-E alone.

## Caveats

- **R6 JJA σ_MODIS = 0.067 °C in the decile**, and R5 MAM = 0.110. In those strata
  σ_M² is a small residual of much larger pairwise variances and f_A = 0.99, so the
  MODIS value there is fragile and could go negative on a slightly different subset.
  The AMSR-E value in the same strata is not fragile — it is the dominant term — so
  the conclusion above does not rest on it, but the σ_MODIS numbers in R5 and R6
  should not be quoted.
- **The decile's bootstrap SDs are 3–5× the full table's**, as expected from ten
  times fewer matchups: 0.0018 to 0.0069 °C on σ_AMSR-E against 0.0006 to 0.0015 on
  the full table. That is still one to two orders of magnitude below the
  between-stratum spread, so the stratification itself remains far above sampling
  noise in the decile.
- **The retained fraction varies 5–17 % across strata**, so the decile re-weights the
  composition within each stratum as well as selecting on homogeneity.
- `dT3x3` is built from 10 km L2eqa cells, each already an average of native MODIS
  pixels, so sub-10-km structure that the point buoy sees is averaged out before the
  index is formed. It is a lower bound on the point-versus-areal mismatch.
