# The 1 km MODIS findings — what we know, and where it goes

**A summary of every result at the 1 km MODIS scale, written to be ported** to a new
1 km three-way paper and, in part, to `MODIS_L2_Manuscript`. Written 2026-10-01 (session
`48e37de8`). D61 moves this work out of the AMSR-E three-way manuscript; D62 gives it its
own repository once that manuscript is ready to submit, with a small evaluation subset
going to `MODIS_L2_Manuscript`. Until then the scripts, caches and issue folders stay in
`three-way_SST_error_analysis_manuscript`.

**Every number here comes from a recorded run.** The source of each is named in the
section it appears in, and section 9 lists the scripts and outputs.

## 1. What was compared, and in what notation

Five SST sources, in the notation of `DOCS/three_way_algebra.md`, each measured value
being the true SST at that source's own scale plus that source's error:

```
T̃_x = T_x + ε_x
```

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 10%;">
<col style="width: 30%;">
<col style="width: 60%;">
</colgroup>
<thead>
<tr><th align="left"><em>x</em></th><th align="left">Matchup variable</th><th align="left">What it is</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">A</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqa_AMSR_E_SST</code></td><td>AMSR-E, natural-neighbour regridding to the L2eqa grid; ~56 × 74 km footprint</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_conv_modis_sst</code></td><td>MODIS averaged to the 10 km L2eqa cell, then convolved with the AMSR-E footprint (~50 km)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_sst</code></td><td>the same 10 km cell average without the convolution</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_center</code></td><td>the single ~1 km pixel of the regridded swath nearest the buoy; median 0.61 km away</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">B</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_sst</code></td><td>iQuam drifting and tropical moored buoys; a point</td></tr>
</tbody>
</table>

A **mismatch** `δ_{x,y}` = `T_x` − `T_y` is a difference in the *true* SST between two
scales; it belongs to the ocean, not to an instrument. Its variance is `s_{x,y}²`.
`c_δ` = Cov(`δ_{B,M_1}`, `δ_{M_1,A}`) is the covariance of the point-to-1 km and
1 km-to-footprint mismatches. MODIS values carry the Donlon cool-skin correction.

**Rows.** Cascade stages 1, 2 and 4 of the manuscript, natural-neighbour parquets, ten
years 2002–2011, every configuration available: **N = 2,944,769 before any clip**. The σ
comparisons of section 2 use the same rows after the six configurations' iterative-3σ
clips are intersected: **N = 2,787,641**.

**These results describe the modified archive, R2019M, not R2019.** In `MODIS_L2`'s
`build_and_fix_orbits.m`, `regridded_sst` and both L2eqa MODIS fields are built from
`SST_In_Masked`, which carries the *corrected* quality mask whenever `fix_mask` is 1 — its
default. That was read in the source; the production job settings were not checked.

## 2. Scale: the three-way σ at 50 km, 10 km and 1 km

From `DOCS/three_way_comparisons_full_record.md` §4, ten years, N = 2,787,641:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 24%;"><col style="width: 15%;"><col style="width: 15%;"><col style="width: 15%;"><col style="width: 15%;"><col style="width: 16%;">
</colgroup>
<thead>
<tr><th align="left">MODIS scale</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B</code></th><th align="right">sd(A − M)</th><th align="right">sd(M − B)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code>, ~50 km</td><td align="right">0.3617</td><td align="right">0.2641</td><td align="right">0.2226</td><td align="right">0.4479</td><td align="right">0.3453</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code>, ~10 km</td><td align="right">0.3810</td><td align="right">0.2830</td><td align="right">0.1876</td><td align="right">0.4746</td><td align="right"><strong>0.3395</strong></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code>, 1 km</td><td align="right">0.3860</td><td align="right">0.3061</td><td align="right">0.1773</td><td align="right">0.4926</td><td align="right">0.3537</td></tr>
</tbody>
</table>

- **Going to 1 km makes the buoy comparison worse.** sd(M − B) at 1 km exceeds the 50 km
  value in all ten years, under all three clip conventions.
- **10 km beats both ends**: in eight of ten years with identical N, all ten with each
  configuration's own clip, by 0.002–0.016 °C. A minimum between 1 and 50 km is the
  expected shape: MODIS noise falls with averaging while representativeness rises.
- **Pooled, 1 km → 10 km removes 0.0098 °C²**, about **0.099 °C of uncorrelated
  single-pixel MODIS noise**. 10 km → 50 km adds 0.0041 °C².
- **Where the optimum lies is not established** — three scales only. Task #35 would add
  the ~30 km (`l2eqa_modis_3x3`) and ~9 km (`regridded_sst_9x9`) averages.
- **Caveat:** the 10 and 50 km values are centred on the L2eqa cell, the 1 km value on
  the buoy, so the sequence mixes scale with centring.

## 3. The inversion moves mismatch between the σ; it does not remove it

From `DOCS/three_way_algebra.md` §1.4 and §3. **`σ̂_B` falls 20 % at 1 km, and the buoys
did not improve**: sd(M − B) got *worse* (0.3453 → 0.3537). What changed is which
mismatch each σ̂ carries:

```
footprint (M_A):   σ̂_A² = σ_A²                       − c_{A,M_A}
                   σ̂_B² = σ_B² + s_{B,A}²            + c_{A,M_A}

1 km (M_1):        σ̂_A² = σ_A² + s_{M_1,A}² + c_δ    − c_{A,M_1}
                   σ̂_B² = σ_B² + s_{B,M_1}² + c_δ    + c_{A,M_1}
```

The 1–50 km band `s_{M_1,A}²` moves from the buoy to AMSR-E. Measured, ten years,
clipped:

```
s_{M_1,A}² + c_δ + (c_{A,M_A} − c_{A,M_1}) = 0.018 °C²
```

Its equal-and-opposite appearance in `σ̂_A²` and `σ̂_B²` is forced (both configurations
share `V_{A,B}`); only its size is informative. **None of the σ̂ at any scale is a pure
instrument error.**

## 4. The distributions are skewed, and most of it is instrument error

`ISSUE_ANALYSES/subfootprint_skewness/`, N = 2,944,769, no clip. Every difference is
small scale minus large scale, so a warm small-scale feature is positive. p1/p99 skewness
= (p99 + p1 − 2·median)/(p99 − p1); κ3 = third cumulant.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 22%;"><col style="width: 42%;"><col style="width: 18%;"><col style="width: 18%;"></colgroup>
<thead>
<tr><th align="left">difference</th><th align="left">contains</th><th align="right">p1/p99</th><th align="right">κ3 (°C³)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code> − A</td><td>1–50 km mismatch + <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_{M_1}</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_A</code></td><td align="right">−0.163</td><td align="right">−0.1669</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td>same mismatch, AMSR-E error removed</td><td align="right">−0.165</td><td align="right">−0.0152</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td>1–10 km mismatch + MODIS errors</td><td align="right">−0.158</td><td align="right">−0.0067</td></tr>
<tr style="background:transparent;"><td>B − A</td><td>point vs footprint + <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_B</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_A</code></td><td align="right">−0.126</td><td align="right">−0.1150</td></tr>
<tr style="background:transparent;"><td>B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td>point vs ~50 km + <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_B</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_{M_A}</code></td><td align="right">+0.085</td><td align="right">+0.0238</td></tr>
<tr style="background:transparent;"><td>B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td>point vs 10 km + <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_B</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_{M_10}</code></td><td align="right">+0.159</td><td align="right">+0.0482</td></tr>
<tr style="background:transparent;"><td>B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code></td><td>point vs 1 km + <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_B</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_{M_1}</code></td><td align="right">+0.201</td><td align="right">+0.0681</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code> − A (control)</td><td>no mismatch in principle; errors only</td><td align="right">−0.154</td><td align="right">−0.1304</td></tr>
</tbody>
</table>

- **Stable**: each p1/p99 keeps its sign in all ten years.
- **The control carries 78 % of the third cumulant of `M_1` − A**, so the skew in that
  difference is mostly instrument error, not sub-footprint structure.
- **B minus MODIS becomes more warm-skewed as the MODIS scale shrinks** (+0.085 → +0.159
  → +0.201): a cold tail in the MODIS value that averaging dilutes.
- Removing the day and night means separately changes no p1/p99 by more than 0.012.

**Skewness has no three-way solution.** Third cumulants add for independent terms, but
the third cumulant of a difference is odd in each source, so the three pairwise equations
have rank 2: only differences of the sources' κ3 are identified. The additivity is still a
test of independence: κ3(B − A) = −0.1150 against (B − `M_A`) + (`M_A` − A) = −0.1066;
κ3(`M_1` − A) = −0.1669 against −0.1456. The residuals are co-skewness — the third-moment
counterpart of `c_{A,M_A}`.

## 5. The 1 km cold tail is cloud

`subfootprint_skewness_9x9.m` counts the invalid pixels among the 81 of the 9×9
`regridded_sst` block around each matchup. Rows per bin (0, 1–4, 5–9, 10–19, 20–39,
40–81): 976,339 / 133,596 / 134,263 / 251,997 / 527,477 / 921,097. p1/p99 skewness, fully
clear block → cloudiest bin, ±1.96 × year-to-year SE:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 19%;"><col style="width: 27%;"><col style="width: 27%;"><col style="width: 27%;"></colgroup>
<thead>
<tr><th align="left">difference</th><th align="left">all</th><th align="left">day</th><th align="left">night</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td>−0.067 → −0.245</td><td>−0.071 → −0.194</td><td>−0.072 → −0.268</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td>−0.046 → −0.180</td><td>−0.043 → −0.153</td><td>−0.050 → −0.190</td></tr>
<tr style="background:transparent;"><td>B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code></td><td>+0.057 → +0.268</td><td>+0.138 → +0.235</td><td><strong>+0.004 ± 0.020</strong> → +0.280</td></tr>
<tr style="background:transparent;"><td>B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td>+0.037 → +0.240</td><td>+0.122 → +0.225</td><td>−0.022 → +0.246</td></tr>
<tr style="background:transparent;"><td>B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td>+0.011 → +0.163</td><td>+0.069 → +0.186</td><td>−0.030 → +0.152</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code> − A</td><td>−0.168 → −0.177</td><td>−0.184 → −0.206</td><td>−0.128 → −0.142</td></tr>
<tr style="background:transparent;"><td>B − A</td><td>−0.140 → −0.110</td><td>−0.155 → −0.150</td><td>−0.111 → −0.044</td></tr>
</tbody>
</table>

- **Every difference that contains MODIS but not AMSR-E grows more skewed as invalid
  pixels are added nearby**; the sd of B − `M_1` rises from 0.338 to 0.461 °C.
  For B − `M_1` the rise, +0.057 → +0.268, is about twenty times its year-to-year SE.
- **At night, in fully clear blocks, B − `M_1` is symmetric**: +0.004 ± 0.020, third
  cumulant +0.0042 °C³. A point against a 1 km area with no cloud nearby shows no preferred
  sign. B − `M_10` and B − `M_A` are likewise near-symmetric there.
- **The mean moves too.** In clear blocks B − `M_1` averages −0.091 °C (night) and
  −0.098 °C (day), against +0.019 °C over all rows: a shift of about 0.11 °C, consistent
  with cloud pulling the all-rows MODIS mean cold.
- **A residual cold skew remains in clear blocks** in `M_1` − `M_A` (−0.07) and `M_1` −
  `M_10` (−0.05): the most that cold-skewed sub-footprint *ocean* structure can
  contribute, and still an upper bound, since a clear 9×9 block can sit in a cloudier
  footprint.
- **Open: by day, clear blocks keep a warm tail in B − `M_1`** (+0.138; section 9.1). Cloud does not
  explain it, and diurnal warming would act the other way. Unexplained.
- **AMSR-E pairs do not follow the cloud count**; their skew is strongest in clear
  blocks, pointing to a **warm tail in AMSR-E in clear sky**. That is an AMSR-E result and
  stays with the three-way manuscript (D61).
- **Confound not controlled:** clear and cloudy blocks sample different regions and
  seasons.

## 6. Bounds on the scale-band covariance `c_δ`

`subfootprint_covariances.m`, fully clear 9×9 blocks, day N = 424,409, night
N = 551,930, ±1.96 × year-to-year SE.

**Raw Cov(B, A) and Cov(B, `M_A`) cannot bound a scale term.** Both equal Var(`T_A`) +
Cov(`T_A`, `δ_{B,A}`) in the model, and Var(`T_A`) is the SST variance across matchups:
they are 53.41 and 53.06 °C² by day, 47.53 and 47.21 by night. Their difference, zero in
the model, is +0.346 ± 0.131 (day) and +0.324 ± 0.057 (night) — about 0.6 % of the SST
variance, a slight difference in how the two satellites respond across the SST range.
Subtracting Cov(A, `M_A`) gives two estimates of Cov(`T_A`, `δ_{B,A}`) − `c_{A,M_A}` that
disagree in sign. This is the failure of `DOCS/three_way_algebra.md` §2.5.

**Differences only, so Var(`T_A`) never enters:**

```
Cov(T̃_B − T̃_{M_1}, T̃_{M_1} − T̃_{M_A}) = c_δ − (σ_{M_1}² − c_{M_1,M_A})        lower bound
σ̂_A²(M_1) − σ̂_A²(M_A) = s_{M_1,A}² + c_δ + (c_{A,M_A} − c_{A,M_1})            upper bound if c_{A,M_1} = c_{A,M_A}
```

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 52%;"><col style="width: 24%;"><col style="width: 24%;"></colgroup>
<thead>
<tr><th align="left">quantity (°C²)</th><th align="right">day</th><th align="right">night</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>lower bound, Cov(B − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code>)</td><td align="right">−0.0106 ± 0.0009</td><td align="right">−0.0198 ± 0.0010</td></tr>
<tr style="background:transparent;"><td>upper bound, the transfer, unclipped</td><td align="right">+0.0360 ± 0.0029</td><td align="right">+0.0382 ± 0.0028</td></tr>
<tr style="background:transparent;"><td>the same transfer with <code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td align="right">+0.0279 ± 0.0019</td><td align="right">+0.0296 ± 0.0019</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code> with <code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td align="right">0.0636</td><td align="right">0.0598</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code> with <code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code></td><td align="right">0.0275</td><td align="right">0.0217</td></tr>
</tbody>
</table>

So **−0.011 ≤ `c_δ` ≤ +0.036 °C² by day and −0.020 ≤ `c_δ` ≤ +0.038 by night**, the upper
bound assuming the AMSR-E/MODIS error covariance is the same at 1 km and at the footprint
(argued in `DOCS/three_way_algebra.md` §3.5 from an atmospheric error correlation length
of ~100 km, itself not yet verified from its source). Neither bound excludes zero, and
the interval is wide next to the 0.022–0.028 °C² of `σ̂_B²` at 1 km. An independent
estimate of `s_{M_1,A}²` from the 1 km MODIS field, with pixel noise removed, would
tighten the upper bound. The unclipped transfer is about twice the clipped all-rows
0.018 of section 3; the two are not comparable.

## 7. Error bars

Matchups are not independent — the same buoy recurs, neighbours share an orbit and its
weather — so a row-wise bootstrap understates the uncertainty. Over the 144 cells of
section 5 (8 differences × 6 bins × 3 strata) the year-to-year SE, sd of the ten per-year
values / √10, is **0.82–5.41 times the bootstrap SE, median 2.44**. The figures carry the
year-to-year bars. A grouped resampling, by buoy or by orbit, would be better; the cached
rows carry neither identifier.

## 8. What goes where

**New 1 km paper** (D61, D62): sections 2–7 — the scale sequence and its optimum, how the
inversion redistributes mismatch, the skewness and its cloud dependence, the `c_δ`
bounds, and the mismatch decomposition of `DOCS/three_way_algebra.md` §3.

**`MODIS_L2_Manuscript`, a small evaluation subset.** That paper is a dataset descriptor
whose "Technical characterisation" section has no measured numbers yet, and its central
missing quantity is the false-recovery rate of the corrected mask: how much cloud
contamination the recovered pixels admit. The buoy-referenced statistics here — sd and
skewness of B − `M_1` by invalid-pixel bin — are an independent measure of exactly that,
**if run twice on the same rows**, once with R2019's `qual_sst` mask and once with the
corrected mask. That comparison is the subset proposed for it.

**It needs work in the matchup generation first** (`MODIS_L2`, where matchups are
built): the R2019 SST and `qual_sst` on a 9×9 neighbourhood. **The R2019 swath is not a
grid of contiguous squares** — the bow-tie overlap means a 9×9 block of the original
array is not the same patch of ocean as a 9×9 block of `regridded_sst` (Peter,
2026-10-01). Two candidate definitions:

- apply `qual_sst` to the regridded geometry, so only the mask changes between the two
  runs — cleaner for a mask evaluation, if `qual_sst` can be carried through the
  regridding;
- select original-swath pixels by distance from the buoy (e.g. within ~4.5 km) — a true
  ground neighbourhood, but with a pixel count that varies with scan angle.

**Stays in the three-way manuscript:** the 3×3 L2eqa cloud-edge index (10 km), Task #39's
sub-cell screen, and the AMSR-E clear-sky warm tail if it holds.

## 9. Two open problems: the daytime warm tail, and SST-dependent MODIS error

### 9.1 Why is daytime B − `M_1` warm-skewed?

Raised by Peter, 2026-10-01. Positive skew in B − `M_1` puts the long tail where the buoy
is **warmer** than MODIS, whereas diurnal warming would make MODIS warmer than a buoy
at depth. Two points from the existing numbers:

- **The typical case does go the expected way.** On daytime clear-block rows the mean of
  B − `M_1` is −0.098 °C, MODIS warmer. It is the rare large disagreements that fall on
  the buoy-warm side. Positive skew is a statement about the tail, not about which sign
  is more common.
- **Most diurnal warming was removed before any of this was measured.** Cascade stage 4
  drops daytime matchups with wind < 6 m/s between 10:00 and 16:00 local time — the
  conditions in which a warm skin layer builds. That warm-MODIS tail would have made
  B − `M_1` *negatively* skewed by day; with it filtered out, whatever pushes the other
  way is left visible. How skewed the distribution is with those rows retained has not
  been measured.

**What the other differences say (inference, not a test).** In daytime clear blocks,
`M_1` − `M_10` (−0.043) and `M_1` − `M_A` (−0.071) are nearly symmetric, yet B − `M_10`
(+0.122) and B − `M_A` (+0.069) carry the same warm tail as B − `M_1` (+0.138). The events
are therefore coherent over 10–50 km, not single-pixel, which rules out an undetected
cloud in one pixel. Candidates:

- **the daytime retrieval** — daytime MODIS SST uses the 11/12 µm split window only;
  split-window retrievals can read cold in very moist atmospheres or under aerosol such
  as Saharan dust (recalled, not checked) [[CITE: daytime split-window SST cold bias in
  high water vapour / dust]];
- **the corrected mask** — the modified archive recovers pixels that R2019's tests
  rejected, using a more flexible reference-field threshold (and, per
  `MODIS_L2_Manuscript`, never re-flagging retrievals warmer than the reference). Any
  recovered pixel that is in fact cloud- or aerosol-affected would read cold and add a
  cold MODIS tail. If that is worse by day, it belongs to the R2019-versus-R2019M
  evaluation of section 8;
- **the buoy** — daytime solar heating of drifter hulls could give occasional warm
  readings (recalled, not checked) [[CITE: drifting-buoy daytime warm bias]].

**Planned, not run (Peter, 2026-10-01: record, do not run yet).** Stratify the daytime
clear-block skewness of B − `M_1` by:

1. **AMSR-E water vapour** — tests the retrieval explanation;
2. **buoy platform**, drifting (~20 cm) against tropical moored (~1 m) — tests the
   buoy explanation;
3. **latitude band**;
4. **wind speed above the 6 m/s cutoff**.

The first two are not in the per-year row caches and need one more read of the matchup
parquets (`l2eqa_amsre_water_vapor` or equivalent, and `buoy_platform_type`).

### 9.2 The R2019 MODIS error grows with SST

Raised by Peter, 2026-10-01: **the scatter of R2019 MODIS SST against in-situ SST
increases with SST, as a consequence of how the retrieval algorithm is constructed.**
[[CITE: R2019 MODIS SST error dependence on SST / retrieval algorithm construction]]
How it bears on these results has not been worked out. Points to consider:

- **It breaks the assumption that the MODIS error is identical everywhere.** The
  three-way algebra needs only that `ε_M` is uncorrelated with the true SST (assumption
  1 of `DOCS/three_way_algebra.md`), not that its variance is constant — so an SST-dependent
  *variance* leaves the σ̂ unbiased as averages over the population, but makes every
  pooled σ̂ a mixture weighted by the sample's SST distribution.
- **A mixture of distributions with different variances is heavy-tailed** (kurtosis
  > 3) even if each component is symmetric. It does not by itself create skewness; that
  needs the error's *mean* or *shape* to change with SST as well.
- **If the error's mean also depends on SST**, the MODIS error is correlated with `T`,
  assumption 1 fails, and the effect is a gain: MODIS responding slightly differently
  from the other sources across the SST range. Section 6 found exactly such a difference
  between AMSR-E and MODIS, about 0.6 % of the SST variance; whether it comes from MODIS,
  AMSR-E or both is not known.
- **It confounds the cloud and day/night strata.** Clear blocks, cloudy blocks, day and
  night sample different SST distributions, so part of any difference between strata
  could be this SST dependence rather than cloud or time of day. Stratifying by SST —
  or by latitude, as a proxy — inside each cloud bin would show it.
- **Evidence added 2026-10-11:** near nadir, sd(B − `M_1`) is ~0.07 °C higher in the warm
  regions than the cool ones while the spread of 1 km pixels within a 9×9 block is the same —
  so the SST-dependent part looks coherent over ≥ 10 km, not pixel noise. See
  `DOCS/across_track_and_averaging_findings.md` §6.
- **It may differ between the R2019 and R2019M masks** only through which pixels each
  mask admits, since the retrieval is the same in both.

## 10. Open before either paper can use this

- the R2019 (`qual_sst`) rerun, and the 9×9 definition it needs — section 8;
- the production `fix_mask` setting, to confirm the matchups carry the corrected mask;
- region and season held fixed across the cloud bins;
- grouped resampling for the error bars;
- the daytime clear-block warm tail in B − `M_1`, and the SST dependence of the R2019
  MODIS error — section 9;
- the MODIS scale optimum (Task #35);
- the matchup AMSR-E field: everything here uses the natural-neighbour field, the
  three-way manuscript still the nearest-neighbour one (Task #38);
- the 100 km atmospheric correlation length behind `c_{A,M_1}` ≈ `c_{A,M_A}`, not yet
  read from its source. [[CITE: verify the 100 km value and its source]]

## 11. Sources

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 60%;">
</colgroup>
<thead>
<tr><th align="left">File</th><th align="left">What it holds</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>Matlab/<wbr>subfootprint_skewness.m</code></td><td>sections 4 and 7: skewness, cumulants, day/night, figures</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>Matlab/<wbr>subfootprint_skewness_9x9.m</code></td><td>section 5: invalid-pixel counts (<code style="background:transparent; padding:0; border:none; border-radius:0;">'cache'</code>), bins (<code style="background:transparent; padding:0; border:none; border-radius:0;">'analyse'</code>), clear-block figures (<code style="background:transparent; padding:0; border:none; border-radius:0;">'clearplots'</code>)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>Matlab/<wbr>subfootprint_covariances.m</code></td><td>section 6: covariances and the <code style="background:transparent; padding:0; border:none; border-radius:0;">c_δ</code> bounds</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>Matlab/<wbr>three_way_comparison_multiyear.m</code></td><td>section 2, and the per-year row caches every other script reads</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>subfootprint_skewness/</code></td><td>README with each run's results; the figures</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>one_km_modis_three_way/</code></td><td>the 2002 test run of the 1 km three-way (Task #34)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">DOCS/<wbr>three_way_comparisons_full_record.md</code></td><td>section 2's ten-year scale comparison</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">DOCS/<wbr>three_way_algebra.md</code></td><td>the notation and the algebra of sections 3 and 6</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">~/Dropbox/<wbr>Data/<wbr>MODIS_L2/<wbr>three-way-analysis/</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_src_v2_YYYY.mat</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">subfootprint_nbad81_YYYY.mat</code> and the result structs</td></tr>
</tbody>
</table>

Tasks: #34, #35 and #41 (paper 2), #42 (scoping the paper). Decisions: D61, D62.
