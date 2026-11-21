# Three-way comparisons, 2002 — what has been run, and exactly what each one compares

**Every three-way configuration, in one table, on 2002 alone.**

2002 is a half year — AMSR-E opens in June 2002 — and the clip here is **per year**, so
none of these is on the manuscript's ten-year convention. They are built to be compared
with each other. **`DOCS/three_way_comparisons_full_record.md` is the same six
configurations over all ten years**; read that one for anything that has to stand up.

**All six are evaluated on one identical row set of N = 57,644**, so nothing in the
comparison can be a sampling artefact. Every σ carries a bootstrap interval.

> **On matching the matchups.** Configuration 1 is the only one drawn from the old
> parquet, and its nearest-neighbour AMSR-E column has a value on **114,030 rows of 2002
> where the new natural-neighbour column is NaN**. Those rows are excluded here, and have
> been since this table first used a shared row set: stage 3 requires *all six*
> configurations to have all three of their inputs, so configuration 1 is evaluated only
> where configuration 2 also has an AMSR-E value. **Nothing below compares a larger
> sample against a smaller one.**

Produced by `ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m`; result struct in
`~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_comparison_multiyear.mat`, field
`perYear.y2002`.

---

## 1. What the six configurations are

Each row of the results table is a triplet of three SST estimates. **Only the fields
change** — cascade, cool-skin correction and clip are identical throughout.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 8%;">
<col style="width: 7%;">
<col style="width: 20%;">
<col style="width: 29%;">
<col style="width: 38%;">
</colgroup>
<thead>
<tr>
<th align="left">#</th><th align="left">Parquet</th><th align="left">Short name</th>
<th align="left">Parquet column</th><th align="left">What it is</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td align="left">1</td><td>old</td><td>AMSR-E (nearest)</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">l2eqa_amsre_sst</code></td>
<td>RSS AMSR-E SST on the L2eqa grid by <strong>nearest-neighbour</strong> regridding, from the RSS <code style="background:transparent; padding:0; border:none; border-radius:0;">.mat</code>. Footprint ~56 × 74 km. <strong>What every published σ rests on</strong> (D56)</td>
</tr>
<tr style="background:transparent;">
<td align="left">2–5</td><td>new</td><td>AMSR-E (natural)</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">L2eqa_AMSR_E_SST</code></td>
<td>the same RSS field by <strong>natural-neighbour</strong> regridding, from <code style="background:transparent; padding:0; border:none; border-radius:0;">/Regrid_to_L2eqa/</code> in the orbit <code style="background:transparent; padding:0; border:none; border-radius:0;">.nc4</code>. Same footprint, better interpolation onto the same grid</td>
</tr>
<tr style="background:transparent;">
<td align="left">1, 2, 6</td><td>both</td><td>convolved MODIS</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">l2eqa_conv_modis_sst</code></td>
<td>1 km MODIS averaged to the ~10 km L2eqa cell, <strong>then convolved with the AMSR-E footprint</strong> — effective scale <strong>~50 km</strong>. <strong>The manuscript's M</strong></td>
</tr>
<tr style="background:transparent;">
<td align="left">3</td><td>new</td><td>L2eqa MODIS 10 km</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">l2eqa_modis_sst</code></td>
<td>the same 10 km L2eqa cell average <strong>without</strong> the footprint convolution — scale <strong>~10 km</strong>. The centre cell of <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_3x3</code></td>
</tr>
<tr style="background:transparent;">
<td align="left">4, 6</td><td>new</td><td>1 km regridded</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">regridded_sst_center</code></td>
<td>the single <strong>1 km</strong> pixel of <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst</code> nearest the buoy — the URI MR2019 field the convolved value is built from. <strong>Not quality-masked.</strong> Median separation from the buoy <strong>0.61 km</strong>, p99 6.5 km</td>
</tr>
<tr style="background:transparent;">
<td align="left">5</td><td>new</td><td>1 km <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">SST_In_center</code></td>
<td>the single <strong>1 km</strong> pixel of <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code> nearest the buoy, requiring 0 ≤ <code style="background:transparent; padding:0; border:none; border-radius:0;">qual_sst</code> ≤ 1. A <em>different field and a different pixel</em>. Median separation <strong>0.55 km</strong></td>
</tr>
<tr style="background:transparent;">
<td align="left">all</td><td>both</td><td>buoy</td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">buoy_sst</code></td>
<td>iQuam v2.10 in-situ SST, drifting and tropical-moored only. A <strong>point</strong> measurement, identical in all six</td>
</tr>
</tbody>
</table>

**Held identical across all six:** Section 6.2 cascade stages 1, 2 and 4; the Donlon
(2002) cool-skin correction on whichever MODIS value is in use; and the row set.

**How the identical N is obtained.** Stage 3 keeps only rows where *all six*
configurations have their three inputs — 61,249. Each configuration's own iterative 3σ
clip is then computed and the six masks **intersected**: 57,644, 94.1 % of pre-clip.
Individually the six clips would have kept 59,980 / 59,960 / 59,826 / 59,913 / 60,049 /
59,257, so intersecting costs about 4 %.

---

## 2. The table

σ and pairwise sds in °C, with percentile [2.5, 97.5] bootstrap intervals from B = 1000
resamples, the **same resample indices for every configuration** so differences between
rows are testable. Pairwise sds are **measured**, not derived from the σ triplet.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 4%;"><col style="width: 6%;"><col style="width: 15%;"><col style="width: 13%;">
<col style="width: 6%;"><col style="width: 18%;"><col style="width: 19%;"><col style="width: 19%;">
</colgroup>
<thead>
<tr><th align="left">#</th><th align="left">pq</th>
<th align="left">source 1</th><th align="left">source 2</th><th align="left">src 3</th>
<th align="right">σ₁ [95 %]</th><th align="right">σ₂ [95 %]</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code> [95 %]</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td align="left">1</td><td>old</td><td>AMSR-E<br>nearest</td><td>convolved<br>MODIS</td><td>buoy</td>
<td align="right">0.3570<br>[0.3544, 0.3598]</td><td align="right">0.2747<br>[0.2718, 0.2777]</td><td align="right">0.2173<br>[0.2137, 0.2202]</td></tr>
<tr style="background:transparent;"><td align="left">2</td><td>new</td><td>AMSR-E<br>natural</td><td>convolved<br>MODIS</td><td>buoy</td>
<td align="right"><strong>0.3545</strong><br>[0.3520, 0.3573]</td><td align="right"><strong>0.2745</strong><br>[0.2716, 0.2775]</td><td align="right"><strong>0.2175</strong><br>[0.2140, 0.2205]</td></tr>
<tr style="background:transparent;"><td align="left">3</td><td>new</td><td>AMSR-E<br>natural</td><td>L2eqa MODIS<br>10 km</td><td>buoy</td>
<td align="right">0.3692<br>[0.3665, 0.3720]</td><td align="right">0.2956<br>[0.2926, 0.2987]</td><td align="right">0.1917<br>[0.1879, 0.1948]</td></tr>
<tr style="background:transparent;"><td align="left">4</td><td>new</td><td>AMSR-E<br>natural</td><td>1 km<br>regridded</td><td>buoy</td>
<td align="right">0.3731<br>[0.3704, 0.3760]</td><td align="right">0.3194<br>[0.3165, 0.3225]</td><td align="right">0.1838<br>[0.1799, 0.1872]</td></tr>
<tr style="background:transparent;"><td align="left">5</td><td>new</td><td>AMSR-E<br>natural</td><td>1 km<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code></td><td>buoy</td>
<td align="right">0.3725<br>[0.3696, 0.3754]</td><td align="right">0.3517<br>[0.3486, 0.3546]</td><td align="right">0.1852<br>[0.1811, 0.1888]</td></tr>
<tr style="background:transparent;"><td align="left">6</td><td>new</td><td>convolved<br>MODIS</td><td>1 km<br>regridded</td><td>buoy</td>
<td align="right"><em>0.1183</em><br>[0.1155, 0.1211]</td><td align="right"><em>0.1648</em><br>[0.1625, 0.1668]</td><td align="right"><em>0.3297</em><br>[0.3270, 0.3324]</td></tr>
</tbody>
</table>

Row 6's σ are italicised because **they do not mean what the others' mean** — section 4.
No configuration produced a negative recovered variance.

### Measured pairwise difference sds, same rows, same resamples

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 4%;"><col style="width: 30%;"><col style="width: 22%;"><col style="width: 22%;"><col style="width: 22%;">
</colgroup>
<thead>
<tr><th align="left">#</th><th align="left">triplet</th>
<th align="right">sd(1 − 2)</th><th align="right">sd(1 − buoy)</th><th align="right">sd(2 − buoy)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td align="left">1</td><td>AMSR-E nearest / convolved</td><td align="right">0.4504</td><td align="right">0.4179</td><td align="right">0.3502</td></tr>
<tr style="background:transparent;"><td align="left">2</td><td>AMSR-E natural / convolved</td><td align="right">0.4484</td><td align="right">0.4159</td><td align="right">0.3502</td></tr>
<tr style="background:transparent;"><td align="left">3</td><td>AMSR-E natural / L2eqa 10 km</td><td align="right">0.4729</td><td align="right">0.4159</td><td align="right">0.3523</td></tr>
<tr style="background:transparent;"><td align="left">4</td><td>AMSR-E natural / 1 km regridded</td><td align="right">0.4912</td><td align="right">0.4159</td><td align="right">0.3685</td></tr>
<tr style="background:transparent;"><td align="left">5</td><td>AMSR-E natural / 1 km <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code></td><td align="right">0.5123</td><td align="right">0.4159</td><td align="right">0.3975</td></tr>
<tr style="background:transparent;"><td align="left">6</td><td>convolved / 1 km regridded</td><td align="right">0.2028</td><td align="right">0.3502</td><td align="right">0.3685</td></tr>
</tbody>
</table>

**Two internal checks pass.** Rows 2–5 share source 1 and the row set, and their
sd(1 − buoy) is **0.4159 in all four**. Row 6's sd(1 − buoy) equals row 2's sd(2 − buoy)
— both are convolved-minus-buoy — at 0.3502.

**The intervals are too narrow, and this year shows why less starkly than the full
record does.** At N = 57,644 they are ±0.003 °C, which is at least the right order; over
ten years they shrink to ±0.0004 while the year-to-year spread of `σ_AMSR-E` is 0.030.
See the full-record document.

---

## 3. Rows 1 → 2: the rebuild

`σ_AMSR-E` **0.3570 → 0.3545** on identical rows, **−0.0025 °C**. `σ_MODIS` and `σ_buoy` move
by 0.0002, as they must — neither series changed. The intervals overlap substantially at
this sample size; over ten years the same difference is −0.0031 with non-overlapping
intervals. **At the 0.01 °C the manuscript reports σ to, nothing changes.**

---

## 4. Rows 2 → 3 → 4: the scale sequence

The only thing changing is MODIS's spatial scale: ~50 km, ~10 km, 1 km.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 24%;"><col style="width: 19%;"><col style="width: 19%;"><col style="width: 19%;"><col style="width: 19%;">
</colgroup>
<thead>
<tr><th align="left">MODIS scale</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th><th align="right">sd(MODIS − buoy)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>~50 km convolved</td><td align="right">0.3545</td><td align="right">0.2745</td><td align="right">0.2175</td><td align="right"><strong>0.3502</strong></td></tr>
<tr style="background:transparent;"><td>~10 km L2eqa cell</td><td align="right">0.3692</td><td align="right">0.2956</td><td align="right">0.1917</td><td align="right">0.3523</td></tr>
<tr style="background:transparent;"><td>1 km pixel</td><td align="right">0.3731</td><td align="right">0.3194</td><td align="right">0.1838</td><td align="right">0.3685</td></tr>
</tbody>
</table>

**sd(AMSR-E − MODIS) rises monotonically** as MODIS's scale moves away from AMSR-E's:
0.4484 → 0.4729 → 0.4912. That is the scale-mismatch term, and it is what drives
`σ_AMSR-E` and `σ_MODIS` up and `σ_buoy` down through the inversion. **`σ_buoy` falling down this
column is not evidence the buoys improve** — see `DOCS/three_way_algebra.md` §1.

**2002 is one of the two years that does not show the 10 km minimum.** Here sd(MODIS −
buoy) is *lowest* at 50 km, and 10 km − 50 km is **+0.0020 [+0.0004, +0.0035]**. It is
also the only year whose sign changes with the clip convention:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 28%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">convention</th><th align="right">~50 km</th><th align="right">~10 km</th>
<th align="right">1 km</th><th align="right">10 − 50 km</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>own clip per config</td><td align="right">0.3692</td><td align="right">0.3643</td><td align="right">0.3895</td><td align="right"><strong>−0.0049</strong></td></tr>
<tr style="background:transparent;"><td>intersected clips</td><td align="right">0.3502</td><td align="right">0.3523</td><td align="right">0.3685</td><td align="right">+0.0020</td></tr>
<tr style="background:transparent;"><td>config 2's clip, all</td><td align="right">0.3692</td><td align="right">0.3723</td><td align="right">0.4001</td><td align="right">+0.0030</td></tr>
</tbody>
</table>

**Over all ten years, 8 of 10 are negative and all 10 are negative under the own clip.**
2002 and 2005 are the exceptions. Do not draw the scale conclusion from this document —
draw it from the full-record one.

**1 km is worse than 50 km here too**, +0.0183 [+0.0165, +0.0200], and that result holds
in every year under every convention.

---

## 5. Row 6 is a demonstration, not an estimate

It puts **two MODIS-derived values in one triplet**: the convolved value is built by
averaging and convolving the very 1 km pixels the other is drawn from. Their errors share
a large common component, and **triple collocation assumes they do not.** The failure is
visible:

- the shared error **cancels**, so sd(1 − 2) is only **0.2028 °C** against 0.4484 for a
  genuine AMSR-E–MODIS pair;
- the inversion has nowhere to put the rest but the buoy, so `σ_buoy` is **inflated to
  0.3297** against 0.2175 in configuration 2 — **52 % high**;
- both MODIS σ are **deflated**, 0.1183 and 0.1648, far below the 0.2745 the same
  convolved field returns in a valid triplet.

**This is D13's caveat made concrete**, at correlation near one instead of the small
residual the paper worries about. Full treatment in `DOCS/three_way_algebra.md` §2.

**The one number in row 6 worth keeping is sd(1 − 2) = 0.2028 °C** — a direct,
assumption-free measurement of the MODIS scale term between ~50 km and 1 km. Note that
the quadrature identity does *not* reproduce it: `σ_MODIS` rises 0.2745 → 0.3194, which is
√(0.3194² − 0.2745²) = 0.163 °C, 24 % below the measured 0.203. The scale term is not
cleanly additive in variance.

---

## 6. Rows 4 → 5: field and mask, not scale

Both are 1 km. `SST_In_center` is the noisier *M* by **0.032 °C** in `σ_MODIS` (0.3517
against 0.3194) and by 0.029 in sd(M − buoy), **despite landing closer to the buoy** —
median 0.55 km against 0.61 km. Geometry does not explain it, so the difference is in the
field or in its quality mask, and those remain confounded (D58). `regridded_sst_center`
is the primary for the manuscript, being the field the convolved value is built from.

---

## 7. What these numbers are not

- **Not the manuscript's, and not a basis for any conclusion.** Half a year, per-year
  clip, and a row set restricted to rows where all six configurations are available and
  all six clips agree. This document exists to show the *shape* of the comparison on a
  small fast sample.
- **Not stratified.** No day/night, latitude, season or cloud-edge split.
- **Intervals are optimistic** — the i.i.d. bootstrap treats every matchup as
  independent.
- **Rows 3 to 6 strain or break the common-truth assumption.** Rows 1 and 2 compare three
  sources at broadly one scale; rows 3 to 5 do not, and row 6 breaks the
  uncorrelated-error assumption outright.

## Where the pieces live

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 46%;"><col style="width: 54%;"></colgroup>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">DOCS/<wbr>three_way_comparisons_full_record.md</code></td>
<td><strong>the same six configurations over all ten years</strong> — the version to cite</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">DOCS/<wbr>three_way_algebra.md</code></td>
<td>why the three σ move against each other, and what the covariance term does</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">DOCS/<wbr>headline_sigma_options.md</code></td>
<td>what moving the headline to the cleanest AMSR-E regime would cost</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">ISSUE_ANALYSES/<wbr>Matlab/<wbr>three_way_comparison_multiyear.m</code></td>
<td>produces both comparison documents</td>
</tr>
</tbody>
</table>
