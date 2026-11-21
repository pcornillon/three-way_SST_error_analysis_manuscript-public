# `one_km_modis_three_way`

Three-way analysis with the **1 km MODIS pixel nearest the buoy** in place of the
footprint-convolved L2eqa MODIS value, so that *M* and *B* sit on nearly the same
spatial scale and *A* is the odd one out. Test run on 2002 (2026-09-12); the full
version waits on the rest of the natural-neighbour rebuild.

**The two 1 km fields are run as two separate analyses** (Peter, 2026-09-12), not as
two columns of one. They are different measurements *and* different pixels.

## Functions this issue uses

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 66%;">
</colgroup>
<thead>
<tr>
<th align="left">Function</th>
<th align="left">What it does here</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_1km_modis.m</code></td>
<td>one complete analysis per field — availability and separation, the convolved baseline against a distance cut with and without stage 2, and a like-for-like pair on identical rows with the implied pairwise difference sds. <code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_1km_modis(2002,'regridded')</code> or <code style="background:transparent; padding:0; border:none; border-radius:0;">'SST_In'</code> runs one alone</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_modis_separation_hist.m</code></td>
<td>the separation figure — <code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_modis_separation_2002.pdf</code></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_sigma.m</code></td>
<td>the triple-collocation inversion with the iterative 3σ clip</td>
</tr>
</tbody>
</table>

## What is being swapped, and why two analyses

The manuscript's *M* is `l2eqa_conv_modis_sst`: 1 km MODIS averaged onto the 10 km
L2eqa grid, then convolved with the AMSR-E footprint. *M* and *A* therefore share a
scale of roughly 50 km and the buoy — a point measurement — does not.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 24%;">
<col style="width: 76%;">
</colgroup>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_center</code></td>
<td>from <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst</code>, the URI MR2019 field the convolved value is itself built from. <strong>Not quality-masked</strong></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_center</code></td>
<td>from <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code>; the search additionally requires 0 ≤ <code style="background:transparent; padding:0; border:none; border-radius:0;">qual_sst</code> ≤ 1</td>
</tr>
</tbody>
</table>

They are also **different pixels**: the two searches run against different
geolocations, which differ by up to 0.15°, so they generally land somewhere else.

The cool-skin correction is applied to whichever MODIS value is in use — all three are
skin estimates. *A* is the natural-neighbour `L2eqa_AMSR_E_SST`. The clip is per-year,
so none of these is on the manuscript's convention.

## How far is the buoy from the 1 km pixel?

![buoy to 1 km MODIS separation](buoy_modis_separation_2002.pdf)

The figure is `buoy_modis_separation_2002.pdf`. The answer matters, because the claim
that *M* and *B* share a scale is only as good as this distance, and the swath search
accepts anything within 50 km — no closer than the convolved value already is.

**In the population the analysis actually uses, the pixel is essentially on top of the
buoy.** Stage 2's 3×3 all-valid screen does this indirectly: it will not pass a
matchup whose L2eqa neighbourhood is incomplete, which is exactly the situation in
which the nearest good 1 km pixel is far away.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 28%;">
<col style="width: 18%;">
<col style="width: 18%;">
<col style="width: 18%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr>
<th align="left">Separation, km</th>
<th align="right">regridded<br>available</th>
<th align="right">regridded<br>analysed</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code><br>available</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code><br>analysed</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>n</td><td align="right">901,318</td><td align="right">61,909</td><td align="right">980,162</td><td align="right">61,888</td></tr>
<tr style="background:transparent;"><td>median</td><td align="right">7.26</td><td align="right"><strong>0.61</strong></td><td align="right">5.24</td><td align="right"><strong>0.55</strong></td></tr>
<tr style="background:transparent;"><td>p90</td><td align="right">35.88</td><td align="right">3.32</td><td align="right">34.24</td><td align="right">1.75</td></tr>
<tr style="background:transparent;"><td>p99</td><td align="right">48.44</td><td align="right">6.49</td><td align="right">48.18</td><td align="right">4.63</td></tr>
<tr style="background:transparent;"><td>within 1 km</td><td align="right">—</td><td align="right">68.0 %</td><td align="right">—</td><td align="right">81.2 %</td></tr>
<tr style="background:transparent;"><td>within 5 km</td><td align="right">—</td><td align="right">96.6 %</td><td align="right">—</td><td align="right">99.3 %</td></tr>
</tbody>
</table>

Two consequences. First, **the distance cut in the tables below is nearly a no-op under
the full cascade** — going from ≤ 50 km to ≤ 10 km costs 7 matchups out of 60,524.
Second, and more useful: **`SST_In_center` lands closer to the buoy than
`regridded_sst_center` does** (81.2 % against 68.0 % within 1 km), which turns out to
matter for reading the two analyses against each other.

---

# Analysis 1 — `regridded_sst_center`

URI MR2019 `regridded_sst`, not quality-masked. Field non-NaN on 901,318 of 1,606,530
rows (56.1 %).

## Like for like — identical rows, full cascade, separation ≤ 5 km

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 15%;">
<col style="width: 15%;">
<col style="width: 15%;">
<col style="width: 15%;">
</colgroup>
<thead>
<tr><th align="left">M</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved L2eqa (~50 km)</td><td align="right">0.3646</td><td align="right">0.2781</td><td align="right">0.2406</td><td align="right">57,999</td></tr>
<tr style="background:transparent;"><td><strong><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_center</code> (1 km)</strong></td><td align="right"><strong>0.3934</strong></td><td align="right"><strong>0.3410</strong></td><td align="right"><strong>0.1821</strong></td><td align="right">57,984</td></tr>
<tr style="background:transparent;"><td>same, A = nearest-neighbour AMSR-E</td><td align="right">0.3945</td><td align="right">0.3426</td><td align="right">0.1839</td><td align="right">57,942</td></tr>
</tbody>
</table>

### Read the pairwise differences first

The triple-collocation identity gives them exactly from the σ triplet —
`V_AM` = `σ_A²` + `σ_M²`, and so on — and they say what the σ alone hide:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr><th align="left">sd of difference, °C</th><th align="right">convolved</th><th align="right">1 km</th><th align="right">change</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>AMSR-E − MODIS</td><td align="right">0.4586</td><td align="right">0.5206</td><td align="right"><strong>+0.0620</strong></td></tr>
<tr style="background:transparent;"><td>AMSR-E − buoy</td><td align="right">0.4369</td><td align="right">0.4335</td><td align="right">−0.0034</td></tr>
<tr style="background:transparent;"><td>MODIS − buoy</td><td align="right">0.3678</td><td align="right">0.3866</td><td align="right"><strong>+0.0188</strong></td></tr>
</tbody>
</table>

**Putting MODIS on the buoy's scale does not improve the MODIS–buoy agreement — it
makes it slightly worse.** AMSR-E−buoy is flat, as it must be, since neither series
changed; the residual 0.003 is the clip selecting slightly different rows. The whole
of the movement is AMSR-E−MODIS, up 0.062.

**So the `σ_buoy` drop, 0.241 → 0.182, is the inversion redistributing that extra A−M
variance, not evidence the buoys are better than the manuscript says.**
`σ_B` = ½(`V_AB` + `V_MB` − `V_AM`): `V_AB` is flat, `V_MB` rose, and `σ_B` fell only because `V_AM`
rose more. This is the single most misreadable number in the exercise.

The 1 km pixel is 0.6 km from the buoy against a ~50 km footprint, and it still loses:
it carries the full 1 km noise with none of the convolution's averaging, and that
outweighs the representativeness gain.

## Distance sweep

Full cascade — the cut barely bites, because the analysed population is already
sub-kilometre:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">Full cascade</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved baseline</td><td align="right">0.3637</td><td align="right">0.2801</td><td align="right">0.2404</td><td align="right">60,019</td></tr>
<tr style="background:transparent;"><td>≤ 50 km</td><td align="right">0.3940</td><td align="right">0.3446</td><td align="right">0.1839</td><td align="right">60,524</td></tr>
<tr style="background:transparent;"><td>≤ 25 km</td><td align="right">0.3940</td><td align="right">0.3446</td><td align="right">0.1839</td><td align="right">60,524</td></tr>
<tr style="background:transparent;"><td>≤ 10 km</td><td align="right">0.3940</td><td align="right">0.3446</td><td align="right">0.1840</td><td align="right">60,517</td></tr>
<tr style="background:transparent;"><td>≤ 5 km</td><td align="right">0.3950</td><td align="right">0.3417</td><td align="right">0.1824</td><td align="right">58,472</td></tr>
</tbody>
</table>

Without stage 2 the cut bites hard, and `σ_MODIS` falls monotonically as the pixel is
required nearer the buoy — the representativeness term behaving exactly as it should:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">No stage 2</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved baseline</td><td align="right">0.3843</td><td align="right">0.3207</td><td align="right">0.2507</td><td align="right">141,693</td></tr>
<tr style="background:transparent;"><td>≤ 50 km</td><td align="right">0.4331</td><td align="right">0.4510</td><td align="right">0.2467</td><td align="right">202,287</td></tr>
<tr style="background:transparent;"><td>≤ 25 km</td><td align="right">0.4289</td><td align="right">0.4166</td><td align="right">0.2254</td><td align="right">170,128</td></tr>
<tr style="background:transparent;"><td>≤ 10 km</td><td align="right">0.4163</td><td align="right">0.3821</td><td align="right">0.1991</td><td align="right">126,735</td></tr>
<tr style="background:transparent;"><td>≤ 5 km</td><td align="right">0.4090</td><td align="right">0.3638</td><td align="right">0.1872</td><td align="right">96,502</td></tr>
</tbody>
</table>

---

# Analysis 2 — `SST_In_center`

`SST_In` with 0 ≤ `qual_sst` ≤ 1 required of the pixel. Field non-NaN on 980,162 of
1,606,530 rows (61.0 %).

## Like for like — identical rows, full cascade, separation ≤ 5 km

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 15%;">
<col style="width: 15%;">
<col style="width: 15%;">
<col style="width: 15%;">
</colgroup>
<thead>
<tr><th align="left">M</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved L2eqa (~50 km)</td><td align="right">0.3635</td><td align="right">0.2786</td><td align="right">0.2402</td><td align="right">59,651</td></tr>
<tr style="background:transparent;"><td><strong><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_center</code> (1 km)</strong></td><td align="right"><strong>0.3945</strong></td><td align="right"><strong>0.3691</strong></td><td align="right"><strong>0.1838</strong></td><td align="right">59,697</td></tr>
<tr style="background:transparent;"><td>same, A = nearest-neighbour AMSR-E</td><td align="right">0.3963</td><td align="right">0.3697</td><td align="right">0.1841</td><td align="right">59,651</td></tr>
</tbody>
</table>

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr><th align="left">sd of difference, °C</th><th align="right">convolved</th><th align="right">1 km</th><th align="right">change</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>AMSR-E − MODIS</td><td align="right">0.4580</td><td align="right">0.5402</td><td align="right"><strong>+0.0822</strong></td></tr>
<tr style="background:transparent;"><td>AMSR-E − buoy</td><td align="right">0.4357</td><td align="right">0.4353</td><td align="right">−0.0004</td></tr>
<tr style="background:transparent;"><td>MODIS − buoy</td><td align="right">0.3679</td><td align="right">0.4123</td><td align="right"><strong>+0.0444</strong></td></tr>
</tbody>
</table>

Same story, larger. AMSR-E−buoy flat to 0.0004; MODIS−buoy worse by 0.044, more than
twice `regridded_sst_center`'s 0.019.

## Distance sweep

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">Full cascade</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved baseline</td><td align="right">0.3637</td><td align="right">0.2801</td><td align="right">0.2404</td><td align="right">60,019</td></tr>
<tr style="background:transparent;"><td>≤ 50 km</td><td align="right">0.3959</td><td align="right">0.3725</td><td align="right">0.1859</td><td align="right">60,653</td></tr>
<tr style="background:transparent;"><td>≤ 25 km</td><td align="right">0.3962</td><td align="right">0.3721</td><td align="right">0.1842</td><td align="right">60,641</td></tr>
<tr style="background:transparent;"><td>≤ 10 km</td><td align="right">0.3963</td><td align="right">0.3715</td><td align="right">0.1841</td><td align="right">60,614</td></tr>
<tr style="background:transparent;"><td>≤ 5 km</td><td align="right">0.3963</td><td align="right">0.3704</td><td align="right">0.1838</td><td align="right">60,247</td></tr>
</tbody>
</table>

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">No stage 2</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>convolved baseline</td><td align="right">0.3843</td><td align="right">0.3207</td><td align="right">0.2507</td><td align="right">141,693</td></tr>
<tr style="background:transparent;"><td>≤ 50 km</td><td align="right">0.4489</td><td align="right">0.5293</td><td align="right">0.2459</td><td align="right">217,449</td></tr>
<tr style="background:transparent;"><td>≤ 25 km</td><td align="right">0.4431</td><td align="right">0.4845</td><td align="right">0.2249</td><td align="right">188,122</td></tr>
<tr style="background:transparent;"><td>≤ 10 km</td><td align="right">0.4292</td><td align="right">0.4415</td><td align="right">0.2059</td><td align="right">149,718</td></tr>
<tr style="background:transparent;"><td>≤ 5 km</td><td align="right">0.4199</td><td align="right">0.4188</td><td align="right">0.1974</td><td align="right">122,074</td></tr>
</tbody>
</table>

---

## The two analyses against each other

Kept deliberately to the end, since the two were asked for separately.

**`SST_In_center` is the noisier *M*, by 0.028 °C in `σ_MODIS` under the full cascade
(0.3691 against 0.3410) and by far more without stage 2 (0.4188 against 0.3638 at
≤ 5 km).** That is the opposite of what the quality mask would lead you to expect.

**And the separation does not explain it.** This is what the histogram buys: `SST_In`
lands *closer* to the buoy — 81.2 % within 1 km against 68.0 %, median 0.55 km against
0.61 km — and is still noisier. The geometry favours `SST_In` and it loses anyway, so
the difference lives in the field or the mask, not in how far the pixel is.

**What is still confounded:** the field difference and the quality-mask difference.
`regridded_sst` is the URI MR2019 product with no quality mask applied; `SST_In` is a
different field with 0 ≤ `qual_sst` ≤ 1 enforced. Separating them needs `SST_In`
without the mask, or `regridded_sst` with one, and neither is in the parquet.

**For the manuscript's purposes `regridded_sst_center` is the right primary**: it is
the field the convolved value is built from, so the 1 km and convolved numbers differ
only in scale rather than in provenance as well.

## The assumption all of this strains

With *M* at 1 km and *A* at ~50 km the two no longer estimate the same quantity:
sub-footprint SST variability is real signal in *M* and absent from *A*. Triple
collocation books it as random error and splits it between `σ_A` and `σ_M`, which is
exactly the +0.062 (or +0.082) in `V_AM`. **These σ are not directly comparable to the
manuscript's**, and the exercise is better read as a measurement of that scale
mismatch than as a better estimate of anyone's error.

## Not done

- **One year, and a half year at that** — 2002 opens in June. Per-year clip.
- **No stratification at all.** The natural next cut is `σ_MODIS` against the 3×3
  invalid-cell count with the 1 km *M*, since the cloud-edge index is the paper's
  central result and 1 km is the scale at which it should be sharpest. Then day/night
  and latitude.
- **No bootstrap or confidence interval** on any number here.
- **The quality-mask confound**, as above.
