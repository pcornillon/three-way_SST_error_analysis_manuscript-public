# Estimator ratios, outlier attribution, and the Gaussianity of the buoy core

Run 2026-08-29, MATLAB R2025b, on `matchups_preclip.parquet` (2,959,813 finite
triples). Three scripts: `sigma_ratio_bootstrap.m`, `outlier_attribution.m`,
`buoy_clip_gaussianity.m`. Every number below is measured; none is back-solved
from Table 3.

The three questions come from Peter's 2026-08-29 reading of Table 3's estimator
columns, expressed as ratios between them.

## First, a correction to one of the ratios

The MAD-to-clipped ratios quoted in the prompt were 0.971 for AMSR-E and 1.035
for MODIS. The AMSR-E value is right (0.363/0.374). The MODIS value is not:
Table 3's MODIS row is 0.270 (iterative 3σ, **All**), 0.312 (unclipped), 0.269
(MAD-based), so MAD/clipped is 0.269/0.270 = **0.996**. The 1.035 is 0.269/0.260,
where 0.260 is the MODIS **Day** column. The correction runs in the direction of
the argument: the two satellite MAD estimates are even closer to their clipped
values than stated. The other four ratios in the prompt — 1.259, 1.156, 0.967,
0.719 — all check out against the *All* columns.

## 1. Is the MODIS unclipped/clipped ratio of 1.156 different from 1?

`sigma_ratio_bootstrap.m`. Each replicate recomputes **both** σ values on the
same resample — unclipped, and after a fresh iterative-3σ clip on A−M — so the
correlation between numerator and denominator (the clipped set is a subset of
the unclipped one) is carried correctly into the ratio. 500 replicates.

Two resampling schemes are reported. The `iid` scheme resamples individual
triples and assumes matchups are independent; they are not, since matchups from
one orbit share a scene and an atmospheric state. The `orbit` scheme resamples
whole orbits with replacement (46,350 distinct orbits) and is the honest
interval. The iid interval is shown only to demonstrate how much the
independence assumption understates the width — by a factor of 2.5.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 16%;">
<col style="width: 12%;">
<col style="width: 16%;">
<col style="width: 26%;">
<col style="width: 30%;">
</colgroup>
<thead>
<tr>
<th align="left">Source</th>
<th align="right">Ratio</th>
<th align="right">Bootstrap SD</th>
<th align="left">95&nbsp;% CI (orbit&nbsp;cluster)</th>
<th align="right">Distance from 1, in SD</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>AMSR-E</td>
<td align="right">1.2598</td>
<td align="right">0.0054</td>
<td align="left">[1.2506, 1.2707]</td>
<td align="right">+48.2</td>
</tr>
<tr style="background:transparent;">
<td>MODIS</td>
<td align="right">1.1558</td>
<td align="right">0.0052</td>
<td align="left">[1.1461, 1.1669]</td>
<td align="right">+30.1</td>
</tr>
<tr style="background:transparent;">
<td>buoy</td>
<td align="right">0.9679</td>
<td align="right">0.0020</td>
<td align="left">[0.9640, 0.9717]</td>
<td align="right">−16.3</td>
</tr>
</tbody>
</table>

**Answer as asked: yes, overwhelmingly.** 1.156 sits 30 cluster-bootstrap
standard deviations from 1, and the 95 % interval [1.146, 1.167] excludes 1 by a
wide margin. So does the buoy's 0.968, which is *below* 1 — clipping on A−M
*raises* σ_buoy.

**But 1.0 is the wrong null, and this is the more useful result.** Clipping on
A−M truncates the joint distribution of all three sources, so every recovered σ
falls a little even when the three errors are independent and exactly Gaussian.
A Monte-Carlo of that null (three independent Gaussians with the headline σ, the
same N, the same clip, 200 replicates) gives:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 20%;">
<col style="width: 20%;">
<col style="width: 20%;">
<col style="width: 20%;">
<col style="width: 20%;">
</colgroup>
<thead>
<tr>
<th align="left">Source</th>
<th align="right">Measured</th>
<th align="right">Gaussian null</th>
<th align="right">Excess</th>
<th align="right">Excess, in SD</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>AMSR-E</td>
<td align="right">1.2598</td>
<td align="right">1.0154</td>
<td align="right">+0.2444</td>
<td align="right">+45.3</td>
</tr>
<tr style="background:transparent;">
<td>MODIS</td>
<td align="right">1.1558</td>
<td align="right">1.0154</td>
<td align="right">+0.1404</td>
<td align="right">+27.1</td>
</tr>
<tr style="background:transparent;">
<td>buoy</td>
<td align="right">0.9679</td>
<td align="right">0.9880</td>
<td align="right">−0.0202</td>
<td align="right">−10.2</td>
</tr>
</tbody>
</table>

The clip geometry alone accounts for 1.015, not 1.156. The MODIS excess over the
Gaussian null is +0.140, six times the whole geometric effect. Note also that
the null ratio is *identical* for the two satellites (1.0154 each) — under
independence, clipping on A−M is exactly as damaging to σ_MODIS as to
σ_AMSR-E. The measured asymmetry (1.26 vs 1.16) is therefore entirely a
statement about the tails, not about which pair the clip was defined on.

**Where this leaves the premise.** Peter's reading — that the MODIS ratio is
"surprising, since the clipping was done on AMSR-E" — needs one adjustment. A
large A−M value is large because A is anomalous, *or* because M is anomalous, so
the clip was never a clip on AMSR-E alone; it removes both satellites' outliers
by construction, and 1.156 > 1 is expected on those grounds. What is not
explained by the clip's construction is the *size*: 1.156 against a Gaussian
expectation of 1.015. And the corresponding buoy ratio going the *other* way
(0.968 measured, 0.988 null) is the sharpest number in the table — it says the
A−M clip does not remove buoy outliers at all, and question 2 shows why.

## 2. Do anomalous MODIS values coincide with anomalous AMSR-E values?

`outlier_attribution.m`. Each pairwise difference is turned into a robust
*z*-score using the median and scaled MAD of that difference over the whole
pre-clip table, and "anomalous" means |*z*| > 3. Marginal rates: 2.42 % for A−M,
3.00 % for A−B, 2.49 % for M−B.

### The direct answer

Of the **73,538** matchups where MODIS is anomalous relative to the buoy
(|z<sub>MB</sub>| > 3):

- **12.7 %** also have AMSR-E anomalous relative to the buoy, against **3.0 %**
  if the two were independent — an enrichment of **4.2×**.
- Of those co-anomalous cases, **93.6 %** are **same-signed**: both satellites
  depart from the buoy in the same direction.
- And **88.2 %** of them have |z<sub>AM</sub>| ≤ 3 — the two satellites *agree
  with each other* while both disagree with the buoy.

The second of Peter's two hypotheses is the one the data support. When MODIS and
AMSR-E are both anomalous with respect to the buoy, it is almost never two
independent satellite failures; it is the buoy that is the odd measurement out.

### Attribution

A triple in which one source is anomalous shows two large *z*'s and one small
one. That is the whole attribution rule, and it partitions the table:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 15%;">
<col style="width: 13%;">
<col style="width: 11%;">
<col style="width: 16%;">
<col style="width: 15%;">
<col style="width: 15%;">
<col style="width: 15%;">
</colgroup>
<thead>
<tr>
<th align="left">Category</th>
<th align="right">Count</th>
<th align="right">% of N</th>
<th align="right">% removed by<br>the A−M clip</th>
<th align="right">Median 3×3<br>MODIS SD (°C)</th>
<th align="right">Median<br>distance (km)</th>
<th align="right">Median<br>|Δt| (h)</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>clean</td>
<td align="right">2,795,662</td>
<td align="right">94.45</td>
<td align="right">0.0</td>
<td align="right">0.116</td>
<td align="right">4.0</td>
<td align="right">1.44</td>
</tr>
<tr style="background:transparent;">
<td>A odd</td>
<td align="right">41,373</td>
<td align="right">1.40</td>
<td align="right">96.1</td>
<td align="right">0.128</td>
<td align="right">4.1</td>
<td align="right">1.47</td>
</tr>
<tr style="background:transparent;">
<td>M odd</td>
<td align="right">17,945</td>
<td align="right">0.61</td>
<td align="right">94.5</td>
<td align="right">0.171</td>
<td align="right">4.0</td>
<td align="right">1.46</td>
</tr>
<tr style="background:transparent;">
<td>B odd</td>
<td align="right">8,225</td>
<td align="right">0.28</td>
<td align="right"><b>0.0</b></td>
<td align="right"><b>0.431</b></td>
<td align="right">4.0</td>
<td align="right">1.51</td>
</tr>
<tr style="background:transparent;">
<td>all three</td>
<td align="right">1,104</td>
<td align="right">0.04</td>
<td align="right">97.3</td>
<td align="right">0.268</td>
<td align="right">3.9</td>
<td align="right">1.52</td>
</tr>
<tr style="background:transparent;">
<td>single-pair</td>
<td align="right">95,504</td>
<td align="right">3.23</td>
<td align="right">9.8</td>
<td align="right">0.182</td>
<td align="right">4.0</td>
<td align="right">1.47</td>
</tr>
</tbody>
</table>

Two columns carry the argument.

**The `% removed` column is the mechanism behind every ratio in question 1.**
The A−M clip removes 96 % of A-odd matchups and 94 % of M-odd matchups, and — by
construction, since B-odd requires |z<sub>AM</sub>| ≤ 3 — **none** of the B-odd
matchups. That is why σ_AMSR-E and σ_MODIS both fall sharply under clipping
while σ_buoy does not fall at all. The clip is not an AMSR-E clip; it is a
*satellite* clip, blind to the one category where the buoy is the anomalous
measurement.

**The `3×3 MODIS SD` column is Peter's spatial-gradient hypothesis, confirmed.**
The B-odd matchups sit in a local MODIS field whose 3×3 standard deviation is
0.431 °C, against 0.116 °C for clean matchups — 3.7×. Collocation distance and
time offset are flat across every category (4.0 km, 1.5 h), so this is not a
matchup-quality effect. Sorting by that heterogeneity:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 14%;">
<col style="width: 26%;">
<col style="width: 20%;">
<col style="width: 20%;">
<col style="width: 20%;">
</colgroup>
<thead>
<tr>
<th align="left">Decile</th>
<th align="left">3×3 MODIS SD (°C)</th>
<th align="right">A odd</th>
<th align="right">M odd</th>
<th align="right">B odd</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td align="left">1</td><td align="left">0.000 – 0.052</td>
<td align="right">1.291 %</td><td align="right">0.391 %</td><td align="right">0.033 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">2</td><td align="left">0.052 – 0.068</td>
<td align="right">1.217 %</td><td align="right">0.462 %</td><td align="right">0.044 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">3</td><td align="left">0.068 – 0.084</td>
<td align="right">1.205 %</td><td align="right">0.434 %</td><td align="right">0.036 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">4</td><td align="left">0.084 – 0.100</td>
<td align="right">1.345 %</td><td align="right">0.404 %</td><td align="right">0.067 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">5</td><td align="left">0.100 – 0.117</td>
<td align="right">1.301 %</td><td align="right">0.454 %</td><td align="right">0.051 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">6</td><td align="left">0.117 – 0.139</td>
<td align="right">1.308 %</td><td align="right">0.404 %</td><td align="right">0.093 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">7</td><td align="left">0.139 – 0.166</td>
<td align="right">1.365 %</td><td align="right">0.430 %</td><td align="right">0.111 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">8</td><td align="left">0.166 – 0.207</td>
<td align="right">1.470 %</td><td align="right">0.544 %</td><td align="right">0.164 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">9</td><td align="left">0.207 – 0.284</td>
<td align="right">1.592 %</td><td align="right">0.788 %</td><td align="right">0.291 %</td>
</tr>
<tr style="background:transparent;">
<td align="left">10</td><td align="left">0.284 – ∞</td>
<td align="right">1.883 %</td><td align="right">1.751 %</td><td align="right"><b>1.888 %</b></td>
</tr>
</tbody>
</table>

Across the deciles the B-odd rate rises **57-fold** (0.033 % → 1.888 %), the
M-odd rate 4.5-fold, and the A-odd rate only 1.5-fold. In the most homogeneous
decile the buoy is essentially never the odd measurement out; in the least
homogeneous it is as likely to be as AMSR-E. Whatever "anomalous buoy" means
here, it is overwhelmingly a property of the *scene*, not of the instrument —
which is exactly the representativeness argument §7.1 already makes, now
measured at the level of the individual matchup.

### Where they are

Geography sharpens this. All co-anomalous matchups (9,329 of them) are exported
with lat/lon, time, the three SSTs, the three *z*-scores and the local 3×3 SD to
`~/Dropbox/Data/MODIS_L2/three-way-analysis/coanomalous_matchups.csv`;
2°×2° rate maps are in `outlier_attribution_maps.pdf` in this folder.

The ten hottest 2° cells for each category (cells with ≥ 200 matchups):

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 20%;">
<col style="width: 44%;">
<col style="width: 36%;">
</colgroup>
<thead>
<tr>
<th align="left">Category</th>
<th align="left">Where the hottest cells are</th>
<th align="left">Peak cell rate</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>B odd</td>
<td>Grand Banks and the Gulf Stream north wall (43°N 49°W, 45°N 57°W, 41°N 69°W, 43°N 47°W, 45°N 45°W, 41°N 65°W); Brazil–Malvinas confluence (39°S 55°W)</td>
<td>17.4 % at 43°N 49°W (62 of 356)</td>
</tr>
<tr style="background:transparent;">
<td>M odd</td>
<td>Arabian Sea (21°N 63°E, 23°N 65°E); Gulf of Aden (13°N 47°E); the Mauritania–Cape Verde upwelling and the tropical Atlantic dust corridor (19°N 17°W, and 13–19°N between 21°W and 33°W)</td>
<td>28.1 % at 21°N 63°E (89 of 317)</td>
</tr>
<tr style="background:transparent;">
<td>all three</td>
<td>Eastern Mediterranean (33°N 35°E, 35°N 33°E, 27°N 35°E); Gulf of Mexico (29°N 89°W); Gulf of California (27°N 111°W); Ningaloo (23°S 113°E)</td>
<td>4.5 % at 33°N 35°E (15 of 334)</td>
</tr>
</tbody>
</table>

The B-odd hotspots are, without exception, western-boundary-current fronts — the
sharpest SST gradients in the ocean. The M-odd hotspots are a different physical
story and not a gradient story: the Arabian Sea and the 13–19°N tropical
Atlantic band are the two strongest dust-aerosol regions in the AMSR-E record,
which is the classic infrared-retrieval failure mode. Neither pattern is
consistent with random instrument noise.

## 3. Clip the buoy pairs — is the core Gaussian?

`buoy_clip_gaussianity.m`.

**On what is actually being clipped.** Buoy SST values cannot be 3σ-clipped in
any meaningful way: their spread is the spread of ocean temperature, not of
error, and a 3σ cut on buoy SST would just delete the tropics and the
sub-polar ocean. The only error-like quantities available are the pairwise
differences, so the clip is applied to the buoy-containing differences instead
of to A−M. Four clip definitions were run, and for each, all three pairwise
differences were re-described and the three-way solution recomputed under both
estimators.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 12%;">
<col style="width: 13%;">
<col style="width: 25%;">
<col style="width: 25%;">
<col style="width: 25%;">
</colgroup>
<thead>
<tr>
<th align="left">Clip on</th>
<th align="right">% removed</th>
<th align="left">σ, variance estimator<br>(A, M, B)</th>
<th align="left">σ, MAD estimator<br>(A, M, B)</th>
<th align="left">σ<sub>MAD</sub>/σ<sub>SD</sub><br>(A, M, B)</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>none</td>
<td align="right">0.00</td>
<td align="left">0.471, 0.312, 0.235</td>
<td align="left">0.363, 0.269, 0.169</td>
<td align="left">0.771, 0.863, 0.717</td>
</tr>
<tr style="background:transparent;">
<td>A−M</td>
<td align="right">2.27</td>
<td align="left">0.374, 0.270, 0.243</td>
<td align="left">0.349, 0.268, 0.165</td>
<td align="left">0.933, 0.991, 0.678</td>
</tr>
<tr style="background:transparent;">
<td>M−B</td>
<td align="right">2.16</td>
<td align="left">0.473, 0.255, 0.211</td>
<td align="left">0.361, 0.257, 0.172</td>
<td align="left">0.765, 1.008, 0.817</td>
</tr>
<tr style="background:transparent;">
<td>A−B</td>
<td align="right">2.71</td>
<td align="left">0.360, 0.323, 0.206</td>
<td align="left">0.348, 0.267, 0.166</td>
<td align="left">0.965, 0.827, 0.808</td>
</tr>
<tr style="background:transparent;">
<td>all three</td>
<td align="right">4.98</td>
<td align="left">0.357, 0.259, 0.199</td>
<td align="left">0.345, 0.253, 0.171</td>
<td align="left">0.967, 0.978, 0.861</td>
</tr>
</tbody>
</table>

Clipping on a buoy pair does to σ_buoy what clipping on A−M did to the satellite
values: it falls from 0.243 to 0.211 (M−B), 0.206 (A−B) or 0.199 (all three).
The manuscript's headline 0.243 is high **only** because the clip used never
looked at the buoy.

### Is the retained core Gaussian?

The benchmark is not MAD/SD = 1. Truncating a Gaussian at 3σ removes variance
but almost no MAD, so a perfectly Gaussian sample put through this *same*
iterative clip lands above 1. Measured, not assumed: N = 2,959,813 standard
normals through `iterative_clip(·,3)` keep 99.68 % and give MAD/SD = **1.0120**,
skewness −0.00, excess kurtosis −0.186.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 12%;">
<col style="width: 13%;">
<col style="width: 15%;">
<col style="width: 12%;">
<col style="width: 15%;">
<col style="width: 16%;">
<col style="width: 17%;">
</colgroup>
<thead>
<tr>
<th align="left">Pair</th>
<th align="right">% kept</th>
<th align="right">MAD/SD<br>(bench 1.012)</th>
<th align="right">Skew</th>
<th align="right">Excess<br>kurtosis</th>
<th align="right">Central 99 %<br>span / Gaussian</th>
<th align="right">Central 99.9 %<br>span / Gaussian</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>M−B</td>
<td align="right">97.84</td>
<td align="right">0.935</td>
<td align="right">−0.02</td>
<td align="right">+0.18</td>
<td align="right">1.041</td>
<td align="right">0.900</td>
</tr>
<tr style="background:transparent;">
<td>A−B</td>
<td align="right">97.29</td>
<td align="right">0.929</td>
<td align="right">+0.11</td>
<td align="right">+0.21</td>
<td align="right">1.048</td>
<td align="right">0.901</td>
</tr>
<tr style="background:transparent;">
<td>A−M</td>
<td align="right">97.73</td>
<td align="right">0.953</td>
<td align="right">+0.12</td>
<td align="right">+0.13</td>
<td align="right">1.034</td>
<td align="right">0.898</td>
</tr>
</tbody>
</table>

(Each pair clipped on itself. Q–Q plots in `buoy_clip_qq.pdf` in this folder.)

**Answer: the core is close to Gaussian, and the buoy pair is the most Gaussian
of the three.** M−B goes from skewness −0.38 and excess kurtosis 14.88 on the
full table to −0.02 and +0.18 on its own clipped core, and its central 99 % span
is within 4 % of the Gaussian value. Not perfectly Gaussian — MAD/SD is 0.935
against the 1.012 benchmark, a 7.6 % shortfall that says a modest excess of
moderate-sized residuals survives inside the clip — but the enormous
non-Gaussianity of the unclipped table lives essentially entirely in the tails,
and cutting 2 % of the sample removes it. On skewness the buoy pair is the
*cleanest* core of the three; both AMSR-E-containing pairs retain +0.11 to +0.12.

### The estimator gap does not close, and that is informative

Even on the symmetrically clipped table (`all three`), σ_MAD/σ_SD is 0.967 for
AMSR-E, 0.978 for MODIS and **0.861** for the buoy, while the three *pairwise*
MAD/SD ratios are tightly clustered at 0.971, 0.943, 0.936. So on this table the
buoy σ does deviate more than the common pairwise change — the amplification the
manuscript invokes is real here, where the pre-clip table gave no such signature
(D44, point 5). Quantified as elasticities ∂ln σ²/∂ln V summed over the three
pairwise variances, on the `all three` table:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 25%;">
<col style="width: 25%;">
<col style="width: 25%;">
<col style="width: 25%;">
</colgroup>
<thead>
<tr>
<th align="left">Source</th>
<th align="right">∂ln σ²/∂ln V<sub>AM</sub></th>
<th align="right">∂ln σ²/∂ln V<sub>AB</sub></th>
<th align="right">∂ln σ²/∂ln V<sub>MB</sub></th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>AMSR-E</td><td align="right">+0.76</td><td align="right">+0.66</td><td align="right">−0.42</td>
</tr>
<tr style="background:transparent;">
<td>MODIS</td><td align="right">+1.45</td><td align="right">−1.25</td><td align="right">+0.80</td>
</tr>
<tr style="background:transparent;">
<td>buoy</td><td align="right">−2.45</td><td align="right">+2.11</td><td align="right">+1.35</td>
</tr>
</tbody>
</table>

Summed in absolute value: 1.84, 3.49, 5.90. The buoy variance is about **3.2×**
as sensitive to a differential change in the pairwise scales as the AMSR-E
variance, and MODIS about **1.9×**. The manuscript's "the buoy entry is the most
estimator-sensitive on arithmetic grounds" is therefore directionally right, and
incomplete in one respect worth stating: MODIS is nearly twice as sensitive as
AMSR-E, which is why the residual after removing the common rescale splits
equally and oppositely between MODIS and buoy rather than landing on the buoy
alone.

## What this leaves for §7.1

Recorded here, not yet written into the manuscript.

1. The clip is a **satellite** clip, not an AMSR-E clip — it removes ~95 % of
   both A-odd and M-odd matchups and 0 % of B-odd ones. That single fact
   explains the whole pattern of Table 3's ratios, including why σ_buoy *rises*
   under clipping.
2. The unclipped-to-clipped ratios are 8–16× larger than the Gaussian-null
   expectation of 1.015, so they are a statement about tails, not about the
   choice of clip variable.
3. Anomalous MODIS and anomalous AMSR-E co-occur 4.2× more often than chance,
   and when they do, they agree with each other 88 % of the time and disagree
   with the buoy in the same direction 94 % of the time.
4. Those events are a scene property, not an instrument property: 57-fold
   enrichment across deciles of local 3×3 SST heterogeneity, geographically
   concentrated on western-boundary-current fronts. This is the
   representativeness argument, now measured per matchup.
5. The buoy-pair core is Gaussian to within a few percent once its own tails are
   cut, so the estimator spread in Table 3's buoy row is not evidence of a
   non-Gaussian buoy error distribution.
6. The amplification argument holds on a symmetrically clipped table (buoy 3.2×
   AMSR-E) but should not be stated as though MODIS were unaffected (1.9×).

## Caveats

- "Anomalous" is a robust-|z| > 3 threshold on pairwise differences. The
  attribution rule is deterministic, not probabilistic; a matchup where two
  sources are simultaneously and independently anomalous will be misattributed
  to the third. At these rates that is a sub-percent contamination of the
  categories, but it is not zero.
- The `single-pair` category (3.2 % of N, exactly one |z| > 3) is a threshold
  artefact of a source sitting just inside the cut on one pair and just outside
  on the other. It is not interpreted here.
- The 3×3 MODIS standard deviation is a proxy for the local SST gradient, not a
  gradient. It is computed on the same MODIS field that enters the M-odd
  category, so the M-odd column of the decile table is not fully independent of
  its predictor. The B-odd column does not have that problem.
- The Gaussian null of question 1 assumes independent errors with the headline
  σ. It quantifies the clip geometry only; it is not a model of the data.
