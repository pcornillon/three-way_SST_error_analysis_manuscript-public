# `natural_neighbour_rebuild`

Validation of the D56 matchup rebuild — the parquets in which AMSR-E is the
**natural-neighbour** regridding `L2eqa_AMSR_E_SST` rather than the
nearest-neighbour `l2eqa_amsre_sst` the manuscript's numbers currently rest on.
The rebuild itself runs on `satdat1`; its specification is
`DOCS/matchup_rebuild_spec.md`, and its code lives in the `MODIS_L2` repo.

The question this folder answers is narrow: **do the rebuilt files reproduce the
three-way sigmas closely enough that the rebuild can be trusted?**  Not identical
— the AMSR-E values genuinely change — but close.

**All ten years are now compared.** The per-year results for 2002–2011 are in
`TEN_YEAR_PER_YEAR_COMPARISON.md` beside this file (run 2026-09-26, D59). The answer to
the question above is yes: sigma_AMSR-E falls 0.57–1.23 % on identical rows in every one
of the ten years, sigma_MODIS and sigma_buoy move by <= 0.001 degC, and every shared
cascade input is bit-identical in all ten. The section below is the original 2002-only
validation and still stands.

## Functions this issue uses

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 38%;">
<col style="width: 62%;">
</colgroup>
<thead>
<tr>
<th align="left">Function</th>
<th align="left">What it does here</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">compare_natural_vs_nearest_sigma.m</code></td>
<td>the whole comparison for one year: reads both parquets, checks that every cascade input other than AMSR-E is carried through unchanged, runs the §6.2 cascade on each independently, and reports sigmas for each file alone and for the rows surviving in both</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">three_way_sigma.m</code></td>
<td>the triple-collocation inversion, with the optional iterative clip</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">iterative_clip.m</code></td>
<td>the iterative 3-sigma clip on <em>A</em> − <em>M</em>, called by the above</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">filter_matchups.m</code></td>
<td>not called — the §6.2 cascade is reimplemented inside the comparison as a mask so both files can be filtered identically and the surviving row sets intersected</td>
</tr>
</tbody>
</table>

## Files

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 46%;">
<col style="width: 54%;">
</colgroup>
<thead>
<tr>
<th align="left">Path</th>
<th align="left">What it is</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">/Volumes/<wbr>MODIS_L2_Orbits/<wbr>AQUA/<wbr>matchups_v2/<wbr>matchups_2002.parquet</code></td>
<td>old, nearest-neighbour. The copy actually read was the Dropbox mirror <code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">~/Dropbox/<wbr>Data/<wbr>MODIS_L2/<wbr>matchups_v2/<wbr>matchups_2002.parquet</code>, which matches the share copy in size (85,808,326 bytes) and mtime (2026-06-06 20:01); the contents were not diffed</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">/Volumes/<wbr>MODIS_L2_Orbits/<wbr>AQUA/<wbr>PCC-matchups_natural/<wbr>matchups_2002.parquet</code></td>
<td>new, natural-neighbour</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">~/Dropbox/<wbr>Data/<wbr>MODIS_L2/<wbr>three-way-analysis/<wbr>natural_vs_nearest_sigma_2002.mat</code></td>
<td>saved result struct from the 2002 run</td>
</tr>
</tbody>
</table>

## 2002 — run 2026-09-12, MATLAB R2025b

2002 is a half year: the AMSR-E record opens in June 2002, and the file holds
1,606,530 raw matchups against 4,037,739 for 2003.  **Both files hold exactly the
same 1,606,530 rows, in the same order.**

### Every cascade input except AMSR-E is carried through bit-identically

Checked, not assumed: `buoy_time_unix`, `l2eqa_row`, `l2eqa_col`, `buoy_sst`,
`l2eqa_conv_modis_sst`, `l2eqa_amsre_wind_speed`, `l2eqa_local_hour` and
`buoy_platform_type` are `isequaln`-identical between the two files, and the
9-cell `l2eqa_modis_3x3` all-valid masks agree row for row (233,645 in each).
So *M*, *B*, and stages 1, 2 and 4 of the cascade are untouched by the rebuild,
and every difference below traces to the AMSR-E column alone.

### The AMSR-E column itself

Over the 548,307 rows where both regriddings return a value:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 58%;">
<col style="width: 42%;">
</colgroup>
<tbody>
<tr style="background:transparent;">
<td>mean(natural − nearest)</td>
<td align="right">−0.0000 °C</td>
</tr>
<tr style="background:transparent;">
<td>median(natural − nearest)</td>
<td align="right">+0.0000 °C</td>
</tr>
<tr style="background:transparent;">
<td>sd(natural − nearest)</td>
<td align="right">0.0862 °C</td>
</tr>
<tr style="background:transparent;">
<td>max |natural − nearest|</td>
<td align="right">2.580 °C</td>
</tr>
<tr style="background:transparent;">
<td>values bit-identical</td>
<td align="right">38,819 (7.08 %)</td>
</tr>
</tbody>
</table>

**Unbiased and small**, and the 0.0862 °C spread sits right beside the 0.0756 °C
measured at the field level over orbit 003521 when D56 was written — independent
corroboration that the new column is the natural-neighbour field and that the
rebuild is doing what the spec says.

### Coverage: the new column is NaN more often

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 58%;">
<col style="width: 42%;">
</colgroup>
<tbody>
<tr style="background:transparent;">
<td>non-NaN, old (nearest)</td>
<td align="right">662,337</td>
</tr>
<tr style="background:transparent;">
<td>non-NaN, new (natural)</td>
<td align="right">552,897</td>
</tr>
<tr style="background:transparent;">
<td>old has a value, new does not</td>
<td align="right">114,030</td>
</tr>
<tr style="background:transparent;">
<td>new has a value, old does not</td>
<td align="right">4,590</td>
</tr>
</tbody>
</table>

A 16.5 % net loss of AMSR-E coverage across all raw rows.  It is the expected
sign — natural-neighbour interpolation needs a surrounding set of contributing
observations and declines near coast, ice and swath edge, where nearest-neighbour
will happily reach for a distant single pixel — but it is larger than the sigmas
alone would suggest, and it is **not** a small effect being reported as zero.
It costs the cascade very little only because stage 2 has already removed most of
those rows on other grounds.  **Unanalysed:** where the 114,030 sit
geographically, and whether the 4,590 in the other direction have a benign
explanation.

### Filter cascade, per year

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr>
<th align="left">Stage</th>
<th align="right">old</th>
<th align="right">new</th>
<th align="right">Δ</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>raw</td>
<td align="right">1,606,530</td>
<td align="right">1,606,530</td>
<td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td>1 platform type</td>
<td align="right">799,729</td>
<td align="right">799,729</td>
<td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td>2 3×3 all-valid</td>
<td align="right">115,395</td>
<td align="right">115,395</td>
<td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td>3 missing SST / wind</td>
<td align="right">80,111</td>
<td align="right">79,673</td>
<td align="right">−438</td>
</tr>
<tr style="background:transparent;">
<td>4 diurnal-warming</td>
<td align="right">61,674</td>
<td align="right">61,342</td>
<td align="right">−332</td>
</tr>
</tbody>
</table>

The entire cascade difference is the 438 rows lost at stage 3 — **0.55 %** — which
is all the AMSR-E coverage change amounts to once stage 2 has run.  Post-cascade
the two row sets share 61,269 rows, with 405 old-only and 73 new-only.

### Three-way sigmas, °C

The clip here is **per-year**; the manuscript's headline clips all ten years at
once, so neither column below is the published number.  Both use the same
convention, which is what makes them comparable to each other.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 30%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
</colgroup>
<thead>
<tr>
<th align="left">Case</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th>
<th align="right">N</th>
<th align="right">`Δσ_A`</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>pre-clip, old</td>
<td align="right">0.4787</td>
<td align="right">0.3182</td>
<td align="right">0.2346</td>
<td align="right">61,674</td>
<td align="right">—</td>
</tr>
<tr style="background:transparent;">
<td>pre-clip, new</td>
<td align="right">0.4415</td>
<td align="right">0.3172</td>
<td align="right">0.2350</td>
<td align="right">61,342</td>
<td align="right">−0.0372</td>
</tr>
<tr style="background:transparent;">
<td><strong>iter-3σ, old</strong></td>
<td align="right"><strong>0.3669</strong></td>
<td align="right"><strong>0.2814</strong></td>
<td align="right"><strong>0.2401</strong></td>
<td align="right">60,177</td>
<td align="right">—</td>
</tr>
<tr style="background:transparent;">
<td><strong>iter-3σ, new</strong></td>
<td align="right"><strong>0.3637</strong></td>
<td align="right"><strong>0.2801</strong></td>
<td align="right"><strong>0.2404</strong></td>
<td align="right">60,019</td>
<td align="right">−0.0032</td>
</tr>
<tr style="background:transparent;">
<td>pre-clip, old, common rows</td>
<td align="right">0.4439</td>
<td align="right">0.3174</td>
<td align="right">0.2350</td>
<td align="right">61,269</td>
<td align="right">—</td>
</tr>
<tr style="background:transparent;">
<td>pre-clip, new, common rows</td>
<td align="right">0.4408</td>
<td align="right">0.3173</td>
<td align="right">0.2351</td>
<td align="right">61,269</td>
<td align="right">−0.0031</td>
</tr>
<tr style="background:transparent;">
<td>iter-3σ, old, common rows</td>
<td align="right">0.3654</td>
<td align="right">0.2813</td>
<td align="right">0.2397</td>
<td align="right">59,980</td>
<td align="right">—</td>
</tr>
<tr style="background:transparent;">
<td>iter-3σ, new, common rows</td>
<td align="right">0.3633</td>
<td align="right">0.2803</td>
<td align="right">0.2403</td>
<td align="right">59,960</td>
<td align="right">−0.0021</td>
</tr>
</tbody>
</table>

**The verdict: the rebuild is sound.**  `σ_AMSR-E` falls 0.0032 °C (0.9 %), `σ_MODIS`
0.0013 °C (0.5 %), `σ_buoy` rises 0.0003 °C (0.1 %).  All three are far inside any
reading of "very close", and `σ_AMSR-E` moves **down**, the direction the STATUS.md
estimate predicted.  The predicted magnitude was about 2 %; the measured 0.9 % is
smaller, which is consistent with that estimate having used the field-level
sd(natural − nearest) without allowing for the post-cascade population being the
clear-sky, low-gradient subset where the two regriddings agree best.

The **pre-clip** `σ_AMSR-E` gap of 0.0372 °C is the one number that looks large, and
it is a sampling artefact, not a value effect: restricted to the common rows it
collapses to 0.0031 °C.  405 rows that survive the old cascade but not the new one
carry enough outlying AMSR-E to inflate the old pre-clip variance by 8 %, and the
iterative clip removes them either way.

---

## Why the new AMSR-E column is NaN where the old one had a value — 2026-09-12

Ten cases, one per orbit, drawn evenly across the 2,309 orbits of 2002 that carry a
lost row. Diagnosed by `diagnose_lost_amsre_cases.m`, which reproduces the production
regrid locally from each orbit file's own `/Regrid_to_L2eqa/AMSR_E_{lon,lat,SST}`.

### The two mechanisms, read off the code

`regrid_AMSRE_to_L2eqa.m` (in the `MODIS_L2` repo, `Functions/General_Functions/`)
ends in a single call:

```matlab
L2eqa_AMSR_E_SST(valid_indices) = griddata( AMSR_E_lon_to_use, AMSR_E_lat_to_use, ...
    AMSR_E_SST_to_use, L2eqa_lonmodis_med(valid_indices), L2eqa_latmodis(valid_indices), 'natural');
```

The **full** SST array is handed to `griddata`, NaNs included, so a NaN result has two
possible causes and they mean different things:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 8%;">
<col style="width: 92%;">
</colgroup>
<tbody>
<tr style="background:transparent;">
<td><strong>A</strong></td>
<td>the query point falls <strong>outside the convex hull</strong> of the AMSR-E sample locations, so natural-neighbour interpolation has nothing to interpolate between and returns NaN. Nearest-neighbour always returns the closest cell, however far, so the old field has a value here</td>
</tr>
<tr style="background:transparent;">
<td><strong>B</strong></td>
<td>the query is inside the hull but its natural-neighbour stencil <strong>includes at least one sample whose SST is NaN</strong>, and the NaN propagates through the interpolation weights. This is <em>not enough good surrounding values</em> — the hypothesis under test</td>
</tr>
</tbody>
</table>

The two are separated by interpolating twice: once with every sample, as production
does, and once with the NaN-SST samples removed. A finite second answer means B.

### Result: 8 of 10 are mechanism B — the hypothesis is right

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 10%;">
<col style="width: 8%;">
<col style="width: 11%;">
<col style="width: 12%;">
<col style="width: 12%;">
<col style="width: 17%;">
<col style="width: 15%;">
<col style="width: 15%;">
</colgroup>
<thead>
<tr>
<th align="right">Orbit</th>
<th align="right">col</th>
<th align="right">old A</th>
<th align="right">all samples</th>
<th align="right">good only</th>
<th align="right">good/total<br>within 50 km</th>
<th align="right">nearest, raw<br>frame (km)</th>
<th align="left">Verdict</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td align="right">884</td><td align="right">116</td><td align="right">23.94</td><td align="right">23.92</td><td align="right">23.92</td><td align="right">85 / 85</td><td align="right">13,373.4</td><td align="left"><strong>A</strong> — branch</td>
</tr>
<tr style="background:transparent;">
<td align="right">1153</td><td align="right">36</td><td align="right">24.53</td><td align="right">NaN</td><td align="right">24.49</td><td align="right">14 / 200</td><td align="right">3.9</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">1554</td><td align="right">52</td><td align="right">13.47</td><td align="right">NaN</td><td align="right">13.43</td><td align="right">95 / 134</td><td align="right">4.0</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">1819</td><td align="right">76</td><td align="right">23.99</td><td align="right">NaN</td><td align="right">23.84</td><td align="right">10 / 99</td><td align="right">2.3</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">2195</td><td align="right">125</td><td align="right">9.50</td><td align="right">NaN</td><td align="right">9.49</td><td align="right">61 / 87</td><td align="right">2.7</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">2459</td><td align="right">135</td><td align="right">21.57</td><td align="right">NaN</td><td align="right">21.57</td><td align="right">51 / 86</td><td align="right">2.8</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">2721</td><td align="right">59</td><td align="right">30.37</td><td align="right">NaN</td><td align="right">30.36</td><td align="right">42 / 115</td><td align="right">3.5</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">2993</td><td align="right">78</td><td align="right">7.11</td><td align="right">7.13</td><td align="right">7.13</td><td align="right">95 / 95</td><td align="right">2,972.2</td><td align="left"><strong>A</strong> — branch</td>
</tr>
<tr style="background:transparent;">
<td align="right">3257</td><td align="right">93</td><td align="right">8.36</td><td align="right">NaN</td><td align="right">8.37</td><td align="right">42 / 87</td><td align="right">3.5</td><td align="left">B</td>
</tr>
<tr style="background:transparent;">
<td align="right">3520</td><td align="right">196</td><td align="right">3.93</td><td align="right">NaN</td><td align="right">3.58</td><td align="right">123 / 123</td><td align="right">1.9</td><td align="left">B</td>
</tr>
</tbody>
</table>

The "all samples" column reproduces the stored NaN in all 8 B cases; removing the
NaN-SST samples recovers a value within 0.01–0.15 °C of the old nearest-neighbour one
in every case. **Not one of the ten was outside the hull for want of AMSR-E data**:
good AMSR-E SST existed within 50 km in all ten. The stencil simply straddled bad
cells — cloud, rain, land or sidelobe flagged out of the RSS retrieval — and natural
neighbour refuses to step over them the way nearest neighbour does.

Case 3520 is the one worth noticing: 123 of 123 samples within 50 km are good, yet the
result is still NaN, and the recovered value (3.58) differs from the old one (3.93) by
0.35 °C. The offending NaN sample sits just beyond 50 km.

### The other two cases are a longitude-convention defect, not physics

This was not anticipated and is worth separating from the coverage question.

**`AMSR_E_lon` and `L2eqaLon` are each stored continuously unwrapped, on independent
branches.** Measured ranges, per orbit, from the orbit files themselves:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 16%;">
<col style="width: 28%;">
<col style="width: 28%;">
<col style="width: 28%;">
</colgroup>
<thead>
<tr>
<th align="right">Orbit</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">AMSR_E_lon</code> range</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqaLon</code> range</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqa_AMSR_E_SST</code> finite</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td align="right">884</td><td align="right">−509.58 … 0.00</td><td align="right">−254.82 … 101.47</td><td align="right"><strong>0 of 934,264</strong></td>
</tr>
<tr style="background:transparent;">
<td align="right">2993</td><td align="right">−85.29 … 363.74</td><td align="right">−551.24 … −1.77</td><td align="right">101,481 of 934,264 (10.9 %)</td>
</tr>
<tr style="background:transparent;">
<td align="right">3520</td><td align="right">−152.73 … 296.03</td><td align="right">−257.75 … 290.57</td><td align="right">— (branches overlap here)</td>
</tr>
</tbody>
</table>

At the orbit-2993 case the L2eqa cell reports longitude **−63.685** and the nearest
AMSR-E sample *in the same raw frame* is **2,972 km** away; add 360° and the same
sample is **4.5 km** away, with 95 of 95 samples within 50 km carrying good SST. The
query is thrown outside the convex hull purely by the branch mismatch. `griddata`
knows nothing about longitude periodicity, so nothing catches this.

**The defect is upstream of the matchup rebuild.** It is in the regrid that wrote
`L2eqa_AMSR_E_SST` into the orbit `.nc4` files; `build_natural_matchups.m` only reads
that field, and reads it correctly.

**Scope, measured from the 2002 parquet:** 14 of the 2,309 orbits lose **100 %** of
their AMSR-E matchups — 3,326 rows, 2.9 % of all lost rows. The remaining 2,295 orbits
lose between 0.1 % and 95 %. Orbit 884 is one of the 14, and every cell of its
`L2eqa_AMSR_E_SST` is NaN.

### Where the loss actually falls

The earlier note that loss was zero at the across-track edges was an artefact of using
all rows as the denominator. **The old nearest-neighbour field has no values at all
outside columns 20–199** — the AMSR-E swath (~1,445 km) is narrower than the MODIS
swath (~2,330 km), so only the central 180 of the 232 L2eqa columns ever carry AMSR-E.
Against the right denominator:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr>
<th align="left"><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_col</code></th>
<th align="right">had an old value</th>
<th align="right">lost</th>
<th align="right">lost %</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>0 – 19</td><td align="right">0</td><td align="right">0</td><td align="right">—</td></tr>
<tr style="background:transparent;"><td>20 – 39</td><td align="right">17,516</td><td align="right">4,244</td><td align="right">24.2 %</td></tr>
<tr style="background:transparent;"><td>40 – 59</td><td align="right">81,936</td><td align="right">14,200</td><td align="right">17.3 %</td></tr>
<tr style="background:transparent;"><td>60 – 79</td><td align="right">81,670</td><td align="right">14,228</td><td align="right">17.4 %</td></tr>
<tr style="background:transparent;"><td>80 – 99</td><td align="right">79,918</td><td align="right">13,194</td><td align="right">16.5 %</td></tr>
<tr style="background:transparent;"><td>100 – 119</td><td align="right">81,008</td><td align="right">13,315</td><td align="right">16.4 %</td></tr>
<tr style="background:transparent;"><td>120 – 139</td><td align="right">81,277</td><td align="right">13,325</td><td align="right">16.4 %</td></tr>
<tr style="background:transparent;"><td>140 – 159</td><td align="right">82,442</td><td align="right">12,983</td><td align="right">15.7 %</td></tr>
<tr style="background:transparent;"><td>160 – 179</td><td align="right">82,350</td><td align="right">14,013</td><td align="right">17.0 %</td></tr>
<tr style="background:transparent;"><td>180 – 199</td><td align="right">74,220</td><td align="right">14,528</td><td align="right">19.6 %</td></tr>
<tr style="background:transparent;"><td>200 – 231</td><td align="right">0</td><td align="right">0</td><td align="right">—</td></tr>
</tbody>
</table>

Loss runs 16–17 % through the swath interior and rises at both AMSR-E swath edges
(24.2 % at columns 20–39, 19.6 % at 180–199), which is what mechanism B predicts:
edge cells have fewer good neighbours on one side.

### The values that survive are *better*, not merely different

This is the reassurance the longitude defect makes necessary — a query displaced onto
the wrong branch could in principle land inside the hull somewhere else and return a
value from the wrong part of the orbit. Measured against `native_amsre_sst`, which is
a direct index into the AMSR-E grid and cannot be displaced, over the 548,307 rows
where both regriddings return a value:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 30%;">
<col style="width: 30%;">
</colgroup>
<thead>
<tr>
<th align="left">Against the native AMSR-E value</th>
<th align="right">new (natural)</th>
<th align="right">old (nearest)</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>sd of difference</td><td align="right"><strong>0.1312 °C</strong></td><td align="right">0.1566 °C</td></tr>
<tr style="background:transparent;"><td>p99.9 of |difference|</td><td align="right"><strong>1.24 °C</strong></td><td align="right">1.59 °C</td></tr>
<tr style="background:transparent;"><td>|difference| > 3 °C</td><td align="right"><strong>25 rows</strong></td><td align="right">105 rows</td></tr>
<tr style="background:transparent;"><td>sd against the buoy</td><td align="right"><strong>0.8037 °C</strong></td><td align="right">0.8109 °C</td></tr>
</tbody>
</table>

The natural-neighbour field is closer to the native value than the nearest-neighbour
field is, on every measure including the tails, and closer to the buoy. `max|new−old|`
is 2.58 °C with only 9 rows above 2 °C — nothing resembling a value pulled from
another part of the orbit. **The longitude defect costs coverage, not correctness.**

### What this leaves

- **Peter's hypothesis is confirmed for 8 of 10 cases**: NaN because the
  natural-neighbour stencil straddled AMSR-E cells with no retrieval, while
  nearest-neighbour stepped over them to a good cell further away. This is expected
  behaviour and arguably the more honest answer of the two.
- **2 of 10 are a longitude-convention defect** in the upstream regrid, which is a bug
  and is fixable. It is the whole of the loss in 14 orbits and part of it elsewhere.
### How much of the loss is the defect? — a 50-row sample

Twenty-five lost rows and twenty-five kept rows, drawn at random over rows (not over
orbits), tested only for the branch mismatch: is the nearest AMSR-E sample more than
100 km away in the raw frame while sitting within 25 km once unwrapped by 360°?

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr>
<th align="left">Sample</th>
<th align="right">n</th>
<th align="right">branch mismatch</th>
<th align="right">median raw-frame<br>nearest sample</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>LOST rows</td><td align="right">25</td><td align="right"><strong>7 (28 %)</strong></td><td align="right">4.1 km</td>
</tr>
<tr style="background:transparent;">
<td>KEPT rows (control)</td><td align="right">25</td><td align="right">1 (4 %)</td><td align="right">3.2 km</td>
</tr>
</tbody>
</table>

**So the longitude defect is not a curiosity — it looks like roughly a quarter to a
third of the loss**, far more than the 2.9 % that the 14 all-lost orbits account for,
and more than the 2-of-10 case selection suggested. On 2002 that is order 30,000 of
the 114,030 lost rows. **The estimate is 25 rows wide, though**: the binomial 95 %
interval on 7/25 runs from about 12 % to 49 %, so this bounds the defect as
*significant* without pinning it.

The one kept row that also shows a branch mismatch is the case worth following up: it
means a stored value was produced with no AMSR-E sample within 100 km in the frame
`griddata` actually used, so that value came from somewhere far away. One row in
twenty-five cannot distinguish "rare" from "4 %", and the integrity check above puts a
ceiling on how much damage it can be doing — only 25 rows in 548,307 sit more than
3 °C from the native value, against 105 for the old field. **Not chased further.**

### What this leaves

- **Peter's hypothesis is confirmed as the majority mechanism**, with the caveat that
  the two mechanisms were not separated on the same sample: the 10-case diagnosis put
  8 of 10 on mechanism B, and the 50-row sample puts ~28 % of lost rows on mechanism A.
- **The longitude defect is worth fixing before the rebuild is trusted for coverage.**
  It is upstream, in `regrid_AMSRE_to_L2eqa.m`, and the fix is to bring both longitude
  fields onto a common branch before the `griddata` call — unwrapping `AMSR_E_lon`
  about the median `L2eqa_lonmodis_med`, or reducing both to −180…180 and splitting
  the interpolation at the dateline.
- **Nothing here changes the σ comparison.** Stage 2's 3×3 screen removes most of the
  affected rows on other grounds, the cascade loses only 438 rows to the whole effect,
  and the surviving values are measurably better than the old ones.

---

## Would fixing the longitude defect change the σ, or only the matchup count?

Peter's question, 2026-09-12. **Only the count, to well inside any number the
manuscript reports.** Measured by `lost_rows_sigma_impact.m`, which tests the two ways
a fix could move the σ.

### 1. Rows restored

The rows the natural-neighbour field drops still carry the old nearest-neighbour AMSR-E
value, so their error statistics can be measured directly. Running the old cascade with
the old *A* on each set, post-cascade:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 40%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">Row set (old A throughout)</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>old cascade, all its rows</td><td align="right">0.3669</td><td align="right">0.2814</td><td align="right">0.2401</td><td align="right">60,177</td></tr>
<tr style="background:transparent;"><td>old cascade, rows the new field keeps</td><td align="right">0.3654</td><td align="right">0.2813</td><td align="right">0.2397</td><td align="right">59,980</td></tr>
<tr style="background:transparent;"><td>old cascade, rows the new field drops</td><td align="right"><strong>1.5633</strong></td><td align="right">0.2743</td><td align="right">0.3589</td><td align="right">396</td></tr>
</tbody>
</table>

**Dropping all 405 of them moves `σ_A` by −0.0016 °C, `σ_M` by −0.0001, `σ_B` by −0.0004.**
That is the ceiling on the whole coverage effect, and a longitude fix recovers only the
branch-mismatch share of it — about a quarter on the 50-row sample — so the fix is worth
something like 0.0004 °C in `σ_A`. Against a reported 0.37 °C that is invisible.

### And the dropped rows are emphatically not ordinary

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 46%;">
<col style="width: 18%;">
<col style="width: 18%;">
<col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">Raw pairwise sd, °C (no inversion)</th><th align="right">A − M</th><th align="right">A − B</th><th align="right">M − B</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>rows the new field keeps</td><td align="right">0.5457</td><td align="right">0.5023</td><td align="right">0.3949</td></tr>
<tr style="background:transparent;"><td>rows the new field drops</td><td align="right"><strong>1.9077</strong></td><td align="right"><strong>1.9037</strong></td><td align="right">0.4526</td></tr>
</tbody>
</table>

**The rows the natural-neighbour field refuses are rows where the old nearest-neighbour
AMSR-E value was badly wrong** — sd against the buoy of 1.90 °C against 0.50 °C on the
rows it keeps, while MODIS−buoy is nearly unchanged at 0.45 against 0.39, so the fault
is specifically in *A*. That is exactly what mechanism B predicts: these are the places
where nearest-neighbour reached past missing cells to grab a distant value, and it got
a bad one. **The new field is screening out bad AMSR-E, not losing good AMSR-E** — an
argument for the rebuild independent of the coverage question.

It also means the −0.0016 above is pessimistic as an estimate of what a longitude fix
would do: that number comes from removing rows carrying *bad old* values, whereas a fix
would add back mechanism-A rows carrying *good new* values. Those rows have good AMSR-E
all around them — 95 of 95 samples good within 50 km in the case examined — so they
would be ordinary rows, and ~100 ordinary rows added to 60,000 move nothing.

### 2. Values that might already be wrong

A query displaced onto the wrong branch could in principle land inside the hull
somewhere else and return a value from the wrong part of the orbit. Those rows are
*kept*, so a fix would change them rather than add them. They cannot be identified
without re-reading every orbit, but they can be bounded against `native_amsre_sst`,
which is a direct index and cannot be displaced:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 46%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 12%;">
</colgroup>
<thead>
<tr><th align="left">New cascade (new A)</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B</code></th><th align="right">N</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>as is</td><td align="right">0.3637</td><td align="right">0.2801</td><td align="right">0.2404</td><td align="right">60,019</td></tr>
<tr style="background:transparent;"><td>excluding |new − native| > 1 °C</td><td align="right">0.3637</td><td align="right">0.2801</td><td align="right">0.2403</td><td align="right">60,018</td></tr>
<tr style="background:transparent;"><td>excluding |new − native| > 0.5 °C</td><td align="right">0.3631</td><td align="right">0.2804</td><td align="right">0.2388</td><td align="right">59,977</td></tr>
</tbody>
</table>

Post-cascade there are 104 rows beyond 0.5 °C, 21 beyond 1 °C, 3 beyond 2 °C and
**none beyond 3 °C**, out of 61,342. Throwing out every row whose AMSR-E value is even
mildly inconsistent with the direct-index native value moves `σ_A` by −0.0006 °C.

### Verdict

**Peter's premise holds.** Fixing the longitude defect changes the number of matchups
and not the comparison. Both routes by which it could have moved the σ are bounded
below 0.002 °C, and the realistic figure is nearer 0.0004 °C — two orders of magnitude
under the 0.0032 °C difference the rebuild itself produces, and more than an order of
magnitude below the 0.01 °C the manuscript reports σ to. **No reported σ changes and no
discussion changes.**

The one reported quantity that *does* move is **N**, and N is already moving because of
the rebuild — the fix only makes the new N slightly larger than the unfixed rebuild's.

**D57, 2026-09-12: the rebuild is not restarted.** The fix is applied later, the orbit
regrid and matchups re-run, and the result written to a **new parquet filename** so the
two generations coexist and it stays possible to tell which produced a given number.
Task #33 stays open as a `MODIS_L2` defect to fix on its own merits.

**Measured on 2002 only.** The mechanism is geometric — which 360° branch each field's
unwrapping happens to sit on — so there is no reason to expect a different sign or scale
in the other nine years, but they are unmeasured.
