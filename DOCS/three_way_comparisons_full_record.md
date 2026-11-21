# Three-way comparisons, full record — what has been run, and exactly what each one compares

**Every three-way configuration, in one table, over the whole AMSR-E record.**

**All ten years, 2002–2011.** The natural-neighbour rebuild finished on 2026-09-15 and
this is the first version built on the complete record. 2002 is a half year (AMSR-E opens
in June 2002) and 2011 ends in October, when the instrument stopped. The clip runs over
the **pooled** set. **`DOCS/three_way_comparisons.md` is the same six configurations on
2002 alone** — smaller and faster, but not a basis for conclusions.

**All six are evaluated on one identical row set of N = 2,787,641**, so nothing in the
comparison can be a sampling artefact. Every σ carries a bootstrap interval, and per-year
results are given too — see section 4.

> **On matching the matchups.** Configuration 1 is the only one drawn from the old
> parquet, and its nearest-neighbour AMSR-E column has a value on many rows where the new
> natural-neighbour column is NaN — 114,030 in 2002 alone. Those rows are excluded here, and have
> been since this table first used a shared row set: stage 3 requires *all six*
> configurations to have all three of their inputs, so configuration 1 is evaluated only
> where configuration 2 also has an AMSR-E value. **Nothing below compares a larger
> sample against a smaller one.**

Produced by `ISSUE_ANALYSES/Matlab/three_way_comparison_multiyear.m`; result struct in
`~/Dropbox/Data/MODIS_L2/three-way-analysis/three_way_comparison_multiyear.mat`. The
extracted source vectors are cached per year beside it, so re-analysis needs no parquet
read.

---

## 1. What the six configurations are

Each row of the results table is a triplet of three SST estimates. **Only the fields
change** — cascade, cool-skin correction and clip are identical throughout.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width:8%;">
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
<td>the single <strong>1 km</strong> pixel of <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst</code> nearest the buoy — the URI MR2019 field the convolved value is built from. <strong>Not quality-masked.</strong> Median separation from the buoy <strong>0.60 km</strong>, p99 6.6 km</td>
</tr>
<tr style="background:transparent;">
<td align="left">5</td><td>new</td><td>1 km <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">SST_In_center</code></td>
<td>the single <strong>1 km</strong> pixel of <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code> nearest the buoy, requiring 0 ≤ <code style="background:transparent; padding:0; border:none; border-radius:0;">qual_sst</code> ≤ 1. A <em>different field and a different pixel</em>. Median separation <strong>0.54 km</strong></td>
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
configurations have their three inputs — 2,944,769. Each configuration's own iterative 3σ
clip is then computed and the six masks **intersected**: 2,787,641, 94.7 % of pre-clip.
Individually the six clips would have kept 2,883,766 / 2,883,194 / 2,884,325 / 2,887,519 /
2,894,493 / 2,862,770, so intersecting costs about 3 %.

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
<td align="right">0.3648<br>[0.3644, 0.3652]</td><td align="right">0.2642<br>[0.2637, 0.2646]</td><td align="right">0.2224<br>[0.2220, 0.2230]</td></tr>
<tr style="background:transparent;"><td align="left">2</td><td>new</td><td>AMSR-E<br>natural</td><td>convolved<br>MODIS</td><td>buoy</td>
<td align="right"><strong>0.3617</strong><br>[0.3613, 0.3622]</td><td align="right"><strong>0.2641</strong><br>[0.2636, 0.2645]</td><td align="right"><strong>0.2226</strong><br>[0.2221, 0.2231]</td></tr>
<tr style="background:transparent;"><td align="left">3</td><td>new</td><td>AMSR-E<br>natural</td><td>L2eqa MODIS<br>10 km</td><td>buoy</td>
<td align="right">0.3810<br>[0.3806, 0.3815]</td><td align="right">0.2830<br>[0.2825, 0.2834]</td><td align="right">0.1876<br>[0.1871, 0.1881]</td></tr>
<tr style="background:transparent;"><td align="left">4</td><td>new</td><td>AMSR-E<br>natural</td><td>1 km<br>regridded</td><td>buoy</td>
<td align="right">0.3860<br>[0.3856, 0.3864]</td><td align="right">0.3061<br>[0.3057, 0.3065]</td><td align="right">0.1773<br>[0.1767, 0.1779]</td></tr>
<tr style="background:transparent;"><td align="left">5</td><td>new</td><td>AMSR-E<br>natural</td><td>1 km<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code></td><td>buoy</td>
<td align="right">0.3859<br>[0.3854, 0.3863]</td><td align="right">0.3394<br>[0.3390, 0.3399]</td><td align="right">0.1774<br>[0.1769, 0.1780]</td></tr>
<tr style="background:transparent;"><td align="left">6</td><td>new</td><td>convolved<br>MODIS</td><td>1 km<br>regridded</td><td>buoy</td>
<td align="right"><em>0.1391</em><br>[0.1387, 0.1395]</td><td align="right"><em>0.1587</em><br>[0.1584, 0.1591]</td><td align="right"><em>0.3161</em><br>[0.3157, 0.3165]</td></tr>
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
<tr style="background:transparent;"><td align="left">1</td><td>AMSR-E nearest / convolved</td><td align="right">0.4504</td><td align="right">0.4273</td><td align="right">0.3453</td></tr>
<tr style="background:transparent;"><td align="left">2</td><td>AMSR-E natural / convolved</td><td align="right">0.4479</td><td align="right">0.4247</td><td align="right">0.3453</td></tr>
<tr style="background:transparent;"><td align="left">3</td><td>AMSR-E natural / L2eqa 10 km</td><td align="right">0.4746</td><td align="right">0.4247</td><td align="right">0.3395</td></tr>
<tr style="background:transparent;"><td align="left">4</td><td>AMSR-E natural / 1 km regridded</td><td align="right">0.4926</td><td align="right">0.4247</td><td align="right">0.3537</td></tr>
<tr style="background:transparent;"><td align="left">5</td><td>AMSR-E natural / 1 km <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code></td><td align="right">0.5139</td><td align="right">0.4247</td><td align="right">0.3830</td></tr>
<tr style="background:transparent;"><td align="left">6</td><td>convolved / 1 km regridded</td><td align="right">0.2110</td><td align="right">0.3453</td><td align="right">0.3537</td></tr>
</tbody>
</table>

**Two internal checks pass.** Rows 2–5 share source 1 and the row set, and their
sd(1 − buoy) is **0.4247 in all four**. Row 6's sd(1 − buoy) equals row 2's sd(2 − buoy)
— both are convolved-minus-buoy — at 0.3453.

**The intervals are demonstrably too narrow.** At N ≈ 2.8 × 10⁶ they come out ±0.0004 °C
on `σ_AMSR-E`, while the **year-to-year spread of the same quantity is 0.030 °C** —
seventy times wider (section 6). They are the row-wise i.i.d. bootstrap of §6.5, which
treats every matchup as an independent draw; SST fields and retrieval errors are
spatially autocorrelated well beyond the matchup radius and the same buoy recurs for
months. Read them as a floor on the sampling component, not an uncertainty. This is
exactly the pseudo-replication concern that has D12 under review (Task #2).

---

## 3. Rows 1 → 2: the rebuild

`σ_AMSR-E` **0.3648 → 0.3617** on identical rows, **−0.0031 °C**, with non-overlapping
intervals. `σ_MODIS` and `σ_buoy` move by 0.0003, as they must — neither series changed.
**At the 0.01 °C the manuscript reports σ to, nothing changes.**

This −0.003 is the number quoted elsewhere as "the rebuild's own difference": it is the
effect of replacing the nearest-neighbour AMSR-E column with the natural-neighbour one,
holding the rows fixed. It is *not* the whole gap between this document and the published
0.374 — see section 8.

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
<tr style="background:transparent;"><td>~50 km convolved</td><td align="right">0.3617</td><td align="right">0.2641</td><td align="right">0.2226</td><td align="right">0.3453</td></tr>
<tr style="background:transparent;"><td>~10 km L2eqa cell</td><td align="right">0.3810</td><td align="right">0.2830</td><td align="right">0.1876</td><td align="right"><strong>0.3395</strong></td></tr>
<tr style="background:transparent;"><td>1 km pixel</td><td align="right">0.3860</td><td align="right">0.3061</td><td align="right">0.1773</td><td align="right">0.3537</td></tr>
</tbody>
</table>

**sd(AMSR-E − MODIS) rises monotonically** as MODIS's scale moves away from AMSR-E's:
0.4479 → 0.4746 → 0.4926. That is the scale-mismatch term, and it is what drives
`σ_AMSR-E` and `σ_MODIS` up and `σ_buoy` down through the inversion. **`σ_buoy` falling down this
column is not evidence the buoys improve** — see `DOCS/three_way_algebra.md` §1.

### Is the 10 km minimum real?

**Per year, paired bootstrap on the intersected clip:**

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 12%;"><col style="width: 16%;"><col style="width: 36%;"><col style="width: 36%;"></colgroup>
<thead>
<tr><th align="left">year</th><th align="right">N</th>
<th align="right">10 km − 50 km</th><th align="right">1 km − 50 km</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>2002</td><td align="right">57,644</td><td align="right"><strong>+0.0020 [+0.0004, +0.0035]</strong></td><td align="right">+0.0183 [+0.0165, +0.0200]</td></tr>
<tr style="background:transparent;"><td>2003</td><td align="right">146,362</td><td align="right">−0.0065 [−0.0076, −0.0056]</td><td align="right">+0.0078 [+0.0067, +0.0091]</td></tr>
<tr style="background:transparent;"><td>2004</td><td align="right">174,355</td><td align="right">−0.0024 [−0.0032, −0.0015]</td><td align="right">+0.0120 [+0.0110, +0.0130]</td></tr>
<tr style="background:transparent;"><td>2005</td><td align="right">279,866</td><td align="right"><strong>+0.0001 [−0.0006, +0.0008]</strong></td><td align="right">+0.0161 [+0.0152, +0.0169]</td></tr>
<tr style="background:transparent;"><td>2006</td><td align="right">379,457</td><td align="right">−0.0049 [−0.0055, −0.0043]</td><td align="right">+0.0092 [+0.0086, +0.0100]</td></tr>
<tr style="background:transparent;"><td>2007</td><td align="right">328,159</td><td align="right">−0.0073 [−0.0079, −0.0066]</td><td align="right">+0.0054 [+0.0046, +0.0062]</td></tr>
<tr style="background:transparent;"><td>2008</td><td align="right">343,599</td><td align="right">−0.0068 [−0.0075, −0.0061]</td><td align="right">+0.0070 [+0.0062, +0.0077]</td></tr>
<tr style="background:transparent;"><td>2009</td><td align="right">348,976</td><td align="right">−0.0059 [−0.0065, −0.0053]</td><td align="right">+0.0091 [+0.0084, +0.0098]</td></tr>
<tr style="background:transparent;"><td>2010</td><td align="right">419,264</td><td align="right">−0.0085 [−0.0090, −0.0079]</td><td align="right">+0.0053 [+0.0046, +0.0060]</td></tr>
<tr style="background:transparent;"><td>2011</td><td align="right">309,751</td><td align="right">−0.0087 [−0.0094, −0.0080]</td><td align="right">+0.0049 [+0.0040, +0.0057]</td></tr>
<tr style="background:transparent;"><td><strong>pooled</strong></td><td align="right">2,787,641</td><td align="right"><strong>−0.0058</strong> [−0.0060, −0.0056]</td><td align="right"><strong>+0.0084</strong> [+0.0081, +0.0086]</td></tr>
</tbody>
</table>

**Eight of the ten years are negative.** The exceptions are **2002**, the half year and
much the smallest sample, and **2005** at +0.0001 [−0.0006, +0.0008] — a zero rather than
a reversal.

**Under all three clip conventions**, 10 km − 50 km in °C:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 16%;"><col style="width: 28%;"><col style="width: 28%;"><col style="width: 28%;"></colgroup>
<thead>
<tr><th align="left">year</th>
<th align="right">own clip per config<br>(N differs)</th>
<th align="right">intersected clips<br>(N identical)</th>
<th align="right">config 2's clip<br>applied to all</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>2002</td><td align="right">−0.0049</td><td align="right"><strong>+0.0020</strong></td><td align="right"><strong>+0.0030</strong></td></tr>
<tr style="background:transparent;"><td>2003</td><td align="right">−0.0125</td><td align="right">−0.0065</td><td align="right">−0.0076</td></tr>
<tr style="background:transparent;"><td>2004</td><td align="right">−0.0048</td><td align="right">−0.0024</td><td align="right">−0.0007</td></tr>
<tr style="background:transparent;"><td>2005</td><td align="right">−0.0047</td><td align="right"><strong>+0.0001</strong></td><td align="right"><strong>+0.0005</strong></td></tr>
<tr style="background:transparent;"><td>2006</td><td align="right">−0.0095</td><td align="right">−0.0049</td><td align="right">−0.0053</td></tr>
<tr style="background:transparent;"><td>2007</td><td align="right">−0.0149</td><td align="right">−0.0073</td><td align="right">−0.0083</td></tr>
<tr style="background:transparent;"><td>2008</td><td align="right">−0.0108</td><td align="right">−0.0068</td><td align="right">−0.0043</td></tr>
<tr style="background:transparent;"><td>2009</td><td align="right">−0.0117</td><td align="right">−0.0059</td><td align="right">−0.0054</td></tr>
<tr style="background:transparent;"><td>2010</td><td align="right">−0.0145</td><td align="right">−0.0085</td><td align="right">−0.0068</td></tr>
<tr style="background:transparent;"><td>2011</td><td align="right">−0.0157</td><td align="right">−0.0087</td><td align="right">−0.0081</td></tr>
<tr style="background:transparent;"><td><strong>pooled</strong></td><td align="right">−0.0113</td><td align="right">−0.0058</td><td align="right">−0.0052</td></tr>
</tbody>
</table>

**Under the own-clip convention every one of the ten years is negative**, 2002 and 2005
included, at −0.0047 to −0.0157. It is the two conventions that force an identical N —
both of which clip harder — that turn those two positive. The magnitude roughly doubles
under the own clip, so the *size* of the effect is convention-dependent even where the
sign is not.

### Verdict

- **"1 km is worse than 50 km" is solid**: positive in all ten years under all three
  conventions, +0.005 to +0.031. **Going to 1 km makes the buoy comparison worse.**
- **"10 km beats 50 km" holds in eight of ten years** under the identical-N conventions
  and in **all ten** under the own clip, at −0.002 to −0.016 °C. Pooled it has been
  strikingly stable as years were added: −0.0051 at four years, −0.0061 at seven,
  −0.0058 at ten.
- **The location of the optimum is NOT established.** There are only three scales here.
  All that follows is that the minimum lies between 1 and 50 km and that 10 km beats both
  ends. The test that would locate it has not been run (Task #35) and needs no new
  processing: `l2eqa_modis_3x3` gives a ~30 km average and `regridded_sst_9x9` a ~9 km
  one, which with the existing three make five scales.

### Does a minimum make sense? — yes, it is the expected shape

For a MODIS value averaged over scale L against a point buoy,

```
Var(M_L − B) = R(L) + N(L) + σ_B²
```

with **R(L)** the representativeness variance — zero at L → 0 and **rising** with L as
more real SST structure is averaged in — and **N(L)** the MODIS measurement noise
surviving the average, **falling** with L roughly as 1/`N_eff`. A sum of one rising and one
falling term has an interior minimum whenever the noise falls faster than the
representativeness grows. **A minimum is the generic expectation; a monotonic curve would
have been the surprise.**

The magnitudes are consistent. In variance, pooled: **1 km → 10 km** removes 0.0098 °C²,
implying about **0.099 °C of uncorrelated single-pixel MODIS noise** — in range for MODIS
NEΔT plus retrieval noise. **10 km → 50 km** adds 0.0041 °C², i.e. **0.064 °C** net, and
somewhat more in SST structure once the further noise reduction is netted off — a
reasonable open-ocean structure function over 10–50 km for a drifter-dominated sample.

**Two caveats.** The 10 km and 50 km values are centred on the matched **L2eqa cell**
while the 1 km value is the nearest good pixel to the **buoy** (median 0.60 km), so the
sequence mixes scale with centring. The centring favours the 1 km value, which loses
anyway, so the scale effect is if anything understated — but the buoy-to-L2eqa-cell
distance was not read and is unquantified. And R(L) and N(L) are not separable from three
points; the attribution above is arithmetic plus a plausibility argument, not a
measurement.

---

## 5. Row 6 is a demonstration, not an estimate

It puts **two MODIS-derived values in one triplet**: the convolved value is built by
averaging and convolving the very 1 km pixels the other is drawn from. Their errors share
a large common component, and **triple collocation assumes they do not.** The failure is
visible:

- the shared error **cancels**, so sd(1 − 2) is only **0.2110 °C** against 0.4479 for a
  genuine AMSR-E–MODIS pair;
- the inversion has nowhere to put the rest but the buoy, so `σ_buoy` is **inflated to
  0.3161** against 0.2226 in configuration 2 — **42 % high**;
- both MODIS σ are **deflated**, 0.1391 and 0.1587, far below the 0.2641 the same
  convolved field returns in a valid triplet.

**This is D13's caveat made concrete**, at correlation near one instead of the small
residual the paper worries about. Full treatment in `DOCS/three_way_algebra.md` §2.

**The one number in row 6 worth keeping is sd(1 − 2) = 0.2110 °C** — a direct,
assumption-free measurement of the MODIS scale term between ~50 km and 1 km. Note that
the quadrature identity does *not* reproduce it: `σ_MODIS` rises 0.2641 → 0.3061, which is
√(0.3061² − 0.2641²) = 0.155 °C, **36 % below** the measured 0.211. The scale term is not
cleanly additive in variance, and the agreement to 3 % that appeared on 2002 alone in an
earlier version of this analysis was coincidence. Do not lean on that identity.

---

## 6. Rows 4 → 5: field and mask, not scale

Both are 1 km. `SST_In_center` is the noisier *M* by **0.033 °C** in `σ_MODIS` (0.3394
against 0.3061) and by 0.029 in sd(M − buoy), **despite landing closer to the buoy** —
median 0.54 km against 0.60 km. Geometry does not explain it, so the difference is in the
field or in its quality mask, and those remain confounded (D58). `regridded_sst_center`
is the primary for the manuscript, being the field the convolved value is built from.

---

## 7. Per-year stability, and the real size of the uncertainty

Configurations 2, 3 and 4, σ only, each year on its own intersected-clip row set.

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 8%;"><col style="width: 12%;"><col style="width: 26%;"><col style="width: 27%;"><col style="width: 27%;"></colgroup>
<thead>
<tr><th align="left">year</th><th align="right">N</th>
<th align="right">cfg 2 — convolved<br><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th>
<th align="right">cfg 3 — 10 km<br><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th>
<th align="right">cfg 4 — 1 km<br><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>2002</td><td align="right">57,644</td><td align="right">0.3545 / 0.2745 / 0.2175</td><td align="right">0.3692 / 0.2956 / 0.1917</td><td align="right">0.3731 / 0.3194 / 0.1838</td></tr>
<tr style="background:transparent;"><td>2003</td><td align="right">146,362</td><td align="right">0.3621 / 0.2808 / 0.2222</td><td align="right">0.3806 / 0.2966 / 0.1888</td><td align="right">0.3857 / 0.3197 / 0.1781</td></tr>
<tr style="background:transparent;"><td>2004</td><td align="right">174,355</td><td align="right">0.3476 / 0.2644 / 0.2275</td><td align="right">0.3654 / 0.2846 / 0.1976</td><td align="right">0.3710 / 0.3085 / 0.1870</td></tr>
<tr style="background:transparent;"><td>2005</td><td align="right">279,866</td><td align="right">0.3503 / 0.2541 / 0.2246</td><td align="right">0.3669 / 0.2767 / 0.1964</td><td align="right">0.3707 / 0.3007 / 0.1890</td></tr>
<tr style="background:transparent;"><td>2006</td><td align="right">379,457</td><td align="right">0.3630 / 0.2612 / 0.2211</td><td align="right">0.3825 / 0.2818 / 0.1854</td><td align="right">0.3873 / 0.3047 / 0.1751</td></tr>
<tr style="background:transparent;"><td>2007</td><td align="right">328,159</td><td align="right">0.3774 / 0.2588 / 0.2265</td><td align="right">0.3986 / 0.2801 / 0.1867</td><td align="right">0.4044 / 0.3029 / 0.1739</td></tr>
<tr style="background:transparent;"><td>2008</td><td align="right">343,599</td><td align="right">0.3612 / 0.2595 / 0.2154</td><td align="right">0.3797 / 0.2767 / 0.1807</td><td align="right">0.3844 / 0.2990 / 0.1706</td></tr>
<tr style="background:transparent;"><td>2009</td><td align="right">348,976</td><td align="right">0.3505 / 0.2643 / 0.2148</td><td align="right">0.3693 / 0.2818 / 0.1805</td><td align="right">0.3741 / 0.3053 / 0.1704</td></tr>
<tr style="background:transparent;"><td>2010</td><td align="right">419,264</td><td align="right">0.3626 / 0.2719 / 0.2253</td><td align="right">0.3838 / 0.2896 / 0.1868</td><td align="right">0.3889 / 0.3122 / 0.1759</td></tr>
<tr style="background:transparent;"><td>2011</td><td align="right">309,751</td><td align="right">0.3635 / 0.2621 / 0.2291</td><td align="right">0.3851 / 0.2809 / 0.1905</td><td align="right">0.3906 / 0.3042 / 0.1790</td></tr>
<tr style="background:transparent;"><td><strong>pooled</strong></td><td align="right">2,787,641</td><td align="right"><strong>0.3617 / 0.2641 / 0.2226</strong></td><td align="right">0.3810 / 0.2830 / 0.1876</td><td align="right">0.3860 / 0.3061 / 0.1773</td></tr>
</tbody>
</table>

Year to year, `σ_AMSR-E` spans 0.3476–0.3774 and `σ_MODIS` 0.2541–0.2808 — spreads of
**0.030 and 0.027 °C**, against bootstrap intervals of ±0.0004. **Seventy times wider.**
Until a block bootstrap exists, treat the between-year spread as the honest error bar.

There is no trend with time. `σ_AMSR-E` is highest in 2007 and lowest in 2004; `σ_MODIS` is
highest in 2003 — the second year — and lowest in 2005. Whatever drives the spread, it is
not monotonic ageing of either instrument.

## 8. How these relate to the published σ

The published headline is **0.374 / 0.270 / 0.243 on 2,892,670 matchups**. Three
differences separate it from configuration 2 above, and they are worth keeping apart:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 46%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;"></colgroup>
<thead>
<tr><th align="left"></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>published (old parquet, old cascade)</td><td align="right">0.374</td><td align="right">0.270</td><td align="right">0.243</td></tr>
<tr style="background:transparent;"><td>configuration 2, its own clip and rows</td><td align="right">0.3686</td><td align="right">0.2697</td><td align="right">0.2423</td></tr>
<tr style="background:transparent;"><td>configuration 2, shared row set (table above)</td><td align="right">0.3617</td><td align="right">0.2641</td><td align="right">0.2226</td></tr>
</tbody>
</table>

- **The rebuild itself is worth −0.003 on `σ_AMSR-E`** and essentially nothing on the other
  two. That is the nearest-to-natural regridding change, measured on identical rows in
  section 3 (0.3648 → 0.3617).
- **Running configuration 2 on its own clip and its own rows reproduces the publication**
  — 0.3686 / 0.2697 / 0.2423 against 0.374 / 0.270 / 0.243, the `σ_AMSR-E` gap being the
  −0.003 above plus a small row-set effect. **This is the end-to-end confirmation that
  the rebuilt parquets reproduce the manuscript.**
- **The shared row set costs a further −0.007 on `σ_AMSR-E` and −0.020 on `σ_buoy`.** That is
  the price of requiring all six configurations to be available and all six clips to
  agree, and it is why the headline table above should not be quoted as the manuscript's
  numbers. It is built for comparing configurations, not for publication.

## 9. What these numbers are not

- **Close to the manuscript's, but not identical** — see section 8 for the decomposition.
  The shared row set is built for comparing configurations, not for publication.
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
