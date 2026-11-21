# Ten-year comparison — natural vs nearest AMSR-E

**All ten years of the D56 natural-neighbour rebuild, compared against their
`matchups_v2` nearest-neighbour predecessors — once year by year, and once pooled with a
single ten-year clip.**

The pooled section comes first because it is the one whose clip matches the manuscript's.
The per-year sections after it are what show how the effect varies across the record.

Two runs, both on `satdat1`, 2026-09-26, both over all ten years with **no failures**:

- **Per year** (D59), 08:45–09:00 EDT, ~9 min — ten independent comparisons, each with its
  own iterative-3σ clip. 0.2 min (2002) to 1.4 min (2010).
- **Pooled**, 09:12–09:21 EDT, 8.4 min — one iterative-3σ clip over the whole ten-year
  sample, which **is** the manuscript's convention.

Functions this analysis uses:

- `compare_natural_vs_nearest_sigma.m` — one year per call, its own clip; the per-year
  sections below.
- `pooled_natural_vs_nearest_sigma.m` — all ten years, one clip; the pooled section below.
  It streams year by year and collapses `l2eqa_modis_3x3` to a logical valid-mask before
  discarding it, so peak memory is one year's columns rather than the ~40 GB a pooled table
  would need.
- `three_way_sigma.m` — the σ solver both call.

Invocation, on `satdat1` (Intel, so **no** `arch -arm64`; see the open ask on `CLAUDE.md`
D31):

```
/Applications/MATLAB_R2025b.app/bin/matlab -batch \
  "addpath('ISSUE_ANALYSES/Matlab'); \
   for yr=2002:2011, compare_natural_vs_nearest_sigma(yr); end"
```

Output structs are in `~/Dropbox/Data/MODIS_L2/three-way-analysis/` —
`natural_vs_nearest_sigma_<yyyy>.mat` per year, and `natural_vs_nearest_sigma_pooled.mat`
for the pooled run. Every number below is read from those runs' console output.

Inputs: `matchups_v2/matchups_<yyyy>.parquet` (old, nearest-neighbour) against
`/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural/matchups_<yyyy>.parquet` (new,
natural-neighbour). Row counts match exactly in all ten years, **77,980,509** rows in
total, and `ALL SHARED INPUTS IDENTICAL: 1` in all ten — every cascade input other than
AMSR-E is bit-identical, checked rather than assumed.

## Pooled — one ten-year clip, the manuscript's convention

The cascade run over all ten years, the survivors pooled, and **one** iterative-3σ clip
applied to the pooled sample. These are the only numbers here directly comparable to the
published σ. °C.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;">
<col style="width: 11%;">
<col style="width: 11%;">
<col style="width: 11%;">
<col style="width: 19%;">
<col style="width: 14%;">
</colgroup>
<thead>
<tr>
<th align="left">Case</th>
<th align="right">σ_A</th>
<th align="right">σ_M</th>
<th align="right">σ_B</th>
<th align="right">N</th>
<th align="right">clip iters</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>pre-clip, old (nearest)</td><td align="right">0.4708</td><td align="right">0.3122</td><td align="right">0.2351</td><td align="right">2,959,813</td><td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td>pre-clip, new (natural)</td><td align="right">0.4433</td><td align="right">0.3121</td><td align="right">0.2349</td><td align="right">2,964,022</td><td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td><b>iter-3σ, old (nearest)</b></td><td align="right"><b>0.3737</b></td><td align="right"><b>0.2701</b></td><td align="right"><b>0.2429</b></td><td align="right"><b>2,892,670</b></td><td align="right">14</td>
</tr>
<tr style="background:transparent;">
<td><b>iter-3σ, new (natural)</b></td><td align="right"><b>0.3697</b></td><td align="right"><b>0.2699</b></td><td align="right"><b>0.2428</b></td><td align="right"><b>2,900,766</b></td><td align="right">11</td>
</tr>
<tr style="background:transparent;">
<td>pre-clip, old, common rows</td><td align="right">0.4464</td><td align="right">0.3120</td><td align="right">0.2345</td><td align="right">2,945,866</td><td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td>pre-clip, new, common rows</td><td align="right">0.4422</td><td align="right">0.3118</td><td align="right">0.2348</td><td align="right">2,945,866</td><td align="right">0</td>
</tr>
<tr style="background:transparent;">
<td>iter-3σ, old, common rows</td><td align="right">0.3718</td><td align="right">0.2702</td><td align="right">0.2422</td><td align="right">2,883,809</td><td align="right">10</td>
</tr>
<tr style="background:transparent;">
<td>iter-3σ, new, common rows</td><td align="right">0.3686</td><td align="right">0.2698</td><td align="right">0.2424</td><td align="right">2,883,234</td><td align="right">9</td>
</tr>
</tbody>
</table>

### The nearest-neighbour column reproduces the published pipeline exactly

This was not the purpose of the run and is the most useful thing in it. The old-file
pooled cascade gives **2,959,813** surviving rows — the exact row count of
`matchups_preclip.parquet` — and after the iterative-3σ clip **2,892,670**, the exact row
count of `matchups_filtered.parquet` and the manuscript's headline N. The σ triplet at that
N is **0.3737 / 0.2701 / 0.2429**, against the published ≈ 0.37 / 0.27 / 0.24.

So this MATLAB path reproduces the external Python pipeline's headline dataset row-for-row
and its σ to the quoted precision, independently. That is a stronger statement than
anything in the per-year tables, and it is what licenses reading the "new" row of this
table as the replacement for the published numbers.

### What the rebuild would do to the published σ

Taking each file on its own surviving rows, which is what replacing the parquet would mean:

- **σ_AMSR-E 0.3737 → 0.3697 °C**, a fall of **1.07 %**.
- **σ_MODIS 0.2701 → 0.2699 °C** and **σ_buoy 0.2429 → 0.2428 °C** — both changes at the
  fourth decimal, which is far inside the bootstrap intervals.
- N rises from 2,892,670 to 2,900,766, a gain of 8,096 triples, because the late-record
  coverage gain outweighs the early-record loss once pooled.

On common rows, where sampling is held fixed and only the AMSR-E value differs, the fall is
**0.3718 → 0.3686 °C, −0.86 %** — so about four fifths of the 1.07 % is the value change
and the remaining fifth is sampling.

**None of this moves the paper's conclusions.** The satellite ordering is unchanged,
σ_AMSR-E stays near 0.37 °C at the reported precision, and σ_MODIS and σ_buoy do not move
at all. The change is real, consistent and small.

### The pooled AMSR-E difference

Over the 2,945,866 pooled common rows: mean **+0.0001 °C**, median +0.0000, sd **0.0488 °C**,
max |Δ| 2.580 °C.

**The 0.0488 °C does not conflict with the 0.080–0.098 °C in the per-year table below** —
the two are over different row sets. The per-year figure covers every row where both fields
have a value; this one covers only rows that survive the cascade, and stage 2's 3×3 screen
has already removed the cloud-edge rows where the two interpolations disagree most. The
difference between the two numbers is itself a measure of how much of the natural-vs-nearest
disagreement lives in exactly the rows the cascade throws away.

## Per year — σ on common rows, where only the AMSR-E value differs

Iterative-3σ, per-year clip, restricted to rows surviving the cascade in **both** files,
so the row set is identical and the AMSR-E value is the only thing that changed. °C.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 8%;">
<col style="width: 11%;">
<col style="width: 11%;">
<col style="width: 10%;">
<col style="width: 11%;">
<col style="width: 11%;">
<col style="width: 11%;">
<col style="width: 11%;">
<col style="width: 16%;">
</colgroup>
<thead>
<tr>
<th align="left">Year</th>
<th align="right">σ_A<br>nearest</th>
<th align="right">σ_A<br>natural</th>
<th align="right">Δσ_A</th>
<th align="right">σ_M<br>nearest</th>
<th align="right">σ_M<br>natural</th>
<th align="right">σ_B<br>nearest</th>
<th align="right">σ_B<br>natural</th>
<th align="right">N common</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>2002</td><td align="right">0.3654</td><td align="right">0.3633</td><td align="right">−0.57 %</td>
<td align="right">0.2813</td><td align="right">0.2803</td><td align="right">0.2397</td><td align="right">0.2403</td><td align="right">61,269</td>
</tr>
<tr style="background:transparent;">
<td>2003</td><td align="right">0.3721</td><td align="right">0.3692</td><td align="right">−0.78 %</td>
<td align="right">0.2865</td><td align="right">0.2863</td><td align="right">0.2471</td><td align="right">0.2474</td><td align="right">155,400</td>
</tr>
<tr style="background:transparent;">
<td>2004</td><td align="right">0.3577</td><td align="right">0.3533</td><td align="right">−1.23 %</td>
<td align="right">0.2714</td><td align="right">0.2704</td><td align="right">0.2442</td><td align="right">0.2446</td><td align="right">184,646</td>
</tr>
<tr style="background:transparent;">
<td>2005</td><td align="right">0.3606</td><td align="right">0.3581</td><td align="right">−0.69 %</td>
<td align="right">0.2598</td><td align="right">0.2599</td><td align="right">0.2420</td><td align="right">0.2422</td><td align="right">295,956</td>
</tr>
<tr style="background:transparent;">
<td>2006</td><td align="right">0.3734</td><td align="right">0.3693</td><td align="right">−1.10 %</td>
<td align="right">0.2671</td><td align="right">0.2669</td><td align="right">0.2391</td><td align="right">0.2393</td><td align="right">400,682</td>
</tr>
<tr style="background:transparent;">
<td>2007</td><td align="right">0.3875</td><td align="right">0.3846</td><td align="right">−0.75 %</td>
<td align="right">0.2640</td><td align="right">0.2633</td><td align="right">0.2508</td><td align="right">0.2512</td><td align="right">346,575</td>
</tr>
<tr style="background:transparent;">
<td>2008</td><td align="right">0.3715</td><td align="right">0.3677</td><td align="right">−1.02 %</td>
<td align="right">0.2648</td><td align="right">0.2647</td><td align="right">0.2309</td><td align="right">0.2315</td><td align="right">362,533</td>
</tr>
<tr style="background:transparent;">
<td>2009</td><td align="right">0.3601</td><td align="right">0.3571</td><td align="right">−0.83 %</td>
<td align="right">0.2705</td><td align="right">0.2703</td><td align="right">0.2343</td><td align="right">0.2344</td><td align="right">368,779</td>
</tr>
<tr style="background:transparent;">
<td>2010</td><td align="right">0.3721</td><td align="right">0.3692</td><td align="right">−0.78 %</td>
<td align="right">0.2782</td><td align="right">0.2781</td><td align="right">0.2444</td><td align="right">0.2446</td><td align="right">441,966</td>
</tr>
<tr style="background:transparent;">
<td>2011</td><td align="right">0.3740</td><td align="right">0.3706</td><td align="right">−0.91 %</td>
<td align="right">0.2683</td><td align="right">0.2682</td><td align="right">0.2505</td><td align="right">0.2503</td><td align="right">319,952</td>
</tr>
</tbody>
</table>

`N common` is the post-cascade common row count; the 3σ clip then removes ~2 % of it, and
removes slightly different rows in the two columns (2002: 59,980 old against 59,960 new),
which is why it is quoted pre-clip. Total post-cascade common rows across the ten years:
**2,945,866**, against the manuscript's pooled pre-clip 2,959,813.

**σ_AMSR-E falls in every one of the ten years.** The drop ranges from 0.57 % (2002) to
1.23 % (2004), mean **−0.87 %**, and never changes sign. σ_MODIS and σ_buoy move by
**≤ 0.001 °C** in every year — that is the result that matters for trusting the rebuild,
because the natural-neighbour change is supposed to touch AMSR-E and nothing else, and on
identical rows it does.

## Per year — σ on each file's own surviving rows

The same clip, but each file keeps whatever rows its own cascade passes — so this mixes
the value change with the sampling change, and is the pair that would be quoted if the
rebuild replaced the old parquet outright.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 10%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 12%;">
<col style="width: 25%;">
<col style="width: 25%;">
</colgroup>
<thead>
<tr>
<th align="left">Year</th>
<th align="right">σ_A nearest</th>
<th align="right">σ_A natural</th>
<th align="right">Δσ_A</th>
<th align="right">N nearest</th>
<th align="right">N natural</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>2002</td><td align="right">0.3669</td><td align="right">0.3637</td><td align="right">−0.87 %</td><td align="right">60,177</td><td align="right">60,019</td>
</tr>
<tr style="background:transparent;">
<td>2003</td><td align="right">0.3755</td><td align="right">0.3693</td><td align="right">−1.65 %</td><td align="right">152,473</td><td align="right">151,993</td>
</tr>
<tr style="background:transparent;">
<td>2004</td><td align="right">0.3599</td><td align="right">0.3536</td><td align="right">−1.75 %</td><td align="right">180,998</td><td align="right">180,563</td>
</tr>
<tr style="background:transparent;">
<td>2005</td><td align="right">0.3626</td><td align="right">0.3584</td><td align="right">−1.16 %</td><td align="right">290,571</td><td align="right">290,177</td>
</tr>
<tr style="background:transparent;">
<td>2006</td><td align="right">0.3753</td><td align="right">0.3695</td><td align="right">−1.55 %</td><td align="right">393,742</td><td align="right">392,784</td>
</tr>
<tr style="background:transparent;">
<td>2007</td><td align="right">0.3888</td><td align="right">0.3851</td><td align="right">−0.95 %</td><td align="right">340,651</td><td align="right">340,948</td>
</tr>
<tr style="background:transparent;">
<td>2008</td><td align="right">0.3729</td><td align="right">0.3703</td><td align="right">−0.70 %</td><td align="right">355,646</td><td align="right">358,680</td>
</tr>
<tr style="background:transparent;">
<td>2009</td><td align="right">0.3623</td><td align="right">0.3601</td><td align="right">−0.61 %</td><td align="right">362,154</td><td align="right">365,509</td>
</tr>
<tr style="background:transparent;">
<td>2010</td><td align="right">0.3742</td><td align="right">0.3700</td><td align="right">−1.12 %</td><td align="right">434,713</td><td align="right">437,125</td>
</tr>
<tr style="background:transparent;">
<td>2011</td><td align="right">0.3758</td><td align="right">0.3723</td><td align="right">−0.93 %</td><td align="right">320,934</td><td align="right">322,480</td>
</tr>
</tbody>
</table>

Mean Δσ_A on own rows is **−1.13 %**, larger than the −0.87 % on common rows, and in the
later years the natural file ends up with **more** surviving rows than the old one — see
the coverage section.

**2010 reproduces the earlier single-year run exactly** — 0.3742 → 0.3700 own rows,
0.3721 → 0.3692 common, `sd(new − old)` 0.0825 °C, mean +0.0004 — which is an independent
reproduction of the number that was on the record before this run.

## Per year — the AMSR-E column itself

`new − old` over rows where both fields have a value.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 10%;">
<col style="width: 18%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 30%;">
</colgroup>
<thead>
<tr>
<th align="left">Year</th>
<th align="right">N both</th>
<th align="right">mean</th>
<th align="right">sd</th>
<th align="right">max abs</th>
<th align="right">identical values</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>2002</td><td align="right">548,307</td><td align="right">−0.0000</td><td align="right">0.0862</td><td align="right">2.580</td><td align="right">7.08 %</td>
</tr>
<tr style="background:transparent;">
<td>2003</td><td align="right">1,449,072</td><td align="right">+0.0003</td><td align="right">0.0975</td><td align="right">4.265</td><td align="right">6.79 %</td>
</tr>
<tr style="background:transparent;">
<td>2004</td><td align="right">1,692,413</td><td align="right">+0.0004</td><td align="right">0.0938</td><td align="right">4.175</td><td align="right">7.13 %</td>
</tr>
<tr style="background:transparent;">
<td>2005</td><td align="right">2,331,900</td><td align="right">+0.0002</td><td align="right">0.0870</td><td align="right">3.780</td><td align="right">7.33 %</td>
</tr>
<tr style="background:transparent;">
<td>2006</td><td align="right">3,004,444</td><td align="right">+0.0003</td><td align="right">0.0811</td><td align="right">5.795</td><td align="right">7.13 %</td>
</tr>
<tr style="background:transparent;">
<td>2007</td><td align="right">3,106,428</td><td align="right">+0.0002</td><td align="right">0.0810</td><td align="right">3.295</td><td align="right">6.90 %</td>
</tr>
<tr style="background:transparent;">
<td>2008</td><td align="right">3,633,058</td><td align="right">+0.0002</td><td align="right">0.0796</td><td align="right">3.665</td><td align="right">7.00 %</td>
</tr>
<tr style="background:transparent;">
<td>2009</td><td align="right">3,669,820</td><td align="right">+0.0004</td><td align="right">0.0839</td><td align="right">3.150</td><td align="right">7.07 %</td>
</tr>
<tr style="background:transparent;">
<td>2010</td><td align="right">4,132,972</td><td align="right">+0.0004</td><td align="right">0.0825</td><td align="right">4.170</td><td align="right">7.08 %</td>
</tr>
<tr style="background:transparent;">
<td>2011</td><td align="right">2,931,741</td><td align="right">+0.0004</td><td align="right">0.0836</td><td align="right">3.700</td><td align="right">6.87 %</td>
</tr>
</tbody>
</table>

The change is **unbiased in every year** — |mean| ≤ 0.0004 °C — with a spread of
0.080–0.098 °C that is remarkably flat across the record, and sits beside the 0.0756 °C
measured at field level for orbit 003521 in D56. About **7 % of rows are bit-identical**
in every year, which is the fraction where the natural-neighbour interpolation happens to
land on the same source cell the nearest-neighbour lookup picked.

## Coverage — the one thing that is *not* stable across the record

Raw AMSR-E coverage: rows where the field has a value, before the cascade.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 8%;">
<col style="width: 16%;">
<col style="width: 16%;">
<col style="width: 14%;">
<col style="width: 14%;">
<col style="width: 10%;">
<col style="width: 22%;">
</colgroup>
<thead>
<tr>
<th align="left">Year</th>
<th align="right">old non-NaN</th>
<th align="right">new non-NaN</th>
<th align="right">lost</th>
<th align="right">gained</th>
<th align="right">net</th>
<th align="right">gained / all rows</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>2002</td><td align="right">662,337</td><td align="right">552,897</td><td align="right">114,030</td><td align="right">4,590</td><td align="right">−16.5 %</td><td align="right">0.29 %</td>
</tr>
<tr style="background:transparent;">
<td>2003</td><td align="right">1,727,247</td><td align="right">1,460,235</td><td align="right">278,175</td><td align="right">11,163</td><td align="right">−15.5 %</td><td align="right">0.28 %</td>
</tr>
<tr style="background:transparent;">
<td>2004</td><td align="right">2,030,759</td><td align="right">1,704,589</td><td align="right">338,346</td><td align="right">12,176</td><td align="right">−16.1 %</td><td align="right">0.26 %</td>
</tr>
<tr style="background:transparent;">
<td>2005</td><td align="right">2,798,596</td><td align="right">2,346,782</td><td align="right">466,696</td><td align="right">14,882</td><td align="right">−16.1 %</td><td align="right">0.22 %</td>
</tr>
<tr style="background:transparent;">
<td>2006</td><td align="right">3,540,038</td><td align="right">3,025,041</td><td align="right">535,594</td><td align="right">20,597</td><td align="right">−14.5 %</td><td align="right">0.25 %</td>
</tr>
<tr style="background:transparent;">
<td>2007</td><td align="right">3,649,821</td><td align="right">3,188,982</td><td align="right">543,393</td><td align="right">82,554</td><td align="right">−12.6 %</td><td align="right">0.95 %</td>
</tr>
<tr style="background:transparent;">
<td>2008</td><td align="right">4,254,667</td><td align="right">3,829,657</td><td align="right">621,609</td><td align="right">196,599</td><td align="right">−10.0 %</td><td align="right">1.88 %</td>
</tr>
<tr style="background:transparent;">
<td>2009</td><td align="right">4,317,583</td><td align="right">3,858,447</td><td align="right">647,763</td><td align="right">188,627</td><td align="right">−10.6 %</td><td align="right">1.69 %</td>
</tr>
<tr style="background:transparent;">
<td>2010</td><td align="right">4,831,280</td><td align="right">4,353,763</td><td align="right">698,308</td><td align="right">220,791</td><td align="right">−9.9 %</td><td align="right">1.80 %</td>
</tr>
<tr style="background:transparent;">
<td>2011</td><td align="right">3,433,742</td><td align="right">3,030,111</td><td align="right">502,001</td><td align="right">98,370</td><td align="right">−11.8 %</td><td align="right">0.97 %</td>
</tr>
</tbody>
</table>

2002's −16.5 % and 2010's −9.9 % reproduce the figures already on the record.

**The *loss* is a stable fraction; the *gain* is not.** Rows lost run 14.5–17.2 % of the
old field's coverage in every year, drifting down only slowly — consistent with the
"insufficient good surrounding values" mechanism of Task #32, which should scale with how
much cloudy/missing AMSR-E there is and nothing else. But rows **gained** — where natural
neighbour has a value and nearest neighbour does not — **step up by roughly seven-fold
between 2006 and 2008**, from 0.22–0.29 % of all rows in 2002–2006 to 1.69–1.88 % in
2008–2010, then fall back to 0.97 % in 2011 (a partial year, ending in October). That is a
step change, not a trend, and **nothing in Task #32 or Task #33 predicts it** — Task #33's
longitude defect explains *losses* in 2002, and says nothing about a growing gain.

Post-cascade, this **reverses the sign of the sampling effect after 2007**:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 14%;">
<col style="width: 30%;">
<col style="width: 28%;">
<col style="width: 28%;">
</colgroup>
<thead>
<tr>
<th align="left">Year</th>
<th align="right">common</th>
<th align="right">old only</th>
<th align="right">new only</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td>2002</td><td align="right">61,269</td><td align="right">405</td><td align="right">73</td>
</tr>
<tr style="background:transparent;">
<td>2003</td><td align="right">155,400</td><td align="right">1,056</td><td align="right">233</td>
</tr>
<tr style="background:transparent;">
<td>2004</td><td align="right">184,646</td><td align="right">942</td><td align="right">304</td>
</tr>
<tr style="background:transparent;">
<td>2005</td><td align="right">295,956</td><td align="right">1,410</td><td align="right">405</td>
</tr>
<tr style="background:transparent;">
<td>2006</td><td align="right">400,682</td><td align="right">1,964</td><td align="right">565</td>
</tr>
<tr style="background:transparent;">
<td>2007</td><td align="right">346,575</td><td align="right">1,334</td><td align="right">1,222</td>
</tr>
<tr style="background:transparent;">
<td>2008</td><td align="right">362,533</td><td align="right">1,440</td><td align="right">4,279</td>
</tr>
<tr style="background:transparent;">
<td>2009</td><td align="right">368,779</td><td align="right">1,718</td><td align="right">4,542</td>
</tr>
<tr style="background:transparent;">
<td>2010</td><td align="right">441,966</td><td align="right">2,107</td><td align="right">3,914</td>
</tr>
<tr style="background:transparent;">
<td>2011</td><td align="right">328,060</td><td align="right">1,571</td><td align="right">2,619</td>
</tr>
</tbody>
</table>

2002 loses 405 matchups and gains 73; 2009 loses 1,718 and gains 4,542. The rebuild costs
matchups in the early record and *wins* them in the late record.

## What this settles, and what it does not

**Settled.** The rebuild is consistent across all ten years: shared inputs bit-identical
everywhere, the AMSR-E change unbiased everywhere, σ_AMSR-E down by 0.57–1.23 % on
identical rows everywhere, and σ_MODIS and σ_buoy untouched at ≤ 0.001 °C. There is no
year that behaves anomalously in σ.

The pooled run adds two things the per-year tables could not give: the MATLAB path
reproduces the published headline dataset and σ exactly on the old parquet, and the
replacement σ under the manuscript's own clip is σ_AMSR-E 0.3737 → 0.3697 °C with σ_MODIS
and σ_buoy unmoved.

**Not settled, and not attempted here:**

- **The gain step-change between 2006 and 2008 is undiagnosed.** It is a larger change
  than the σ shift this run was built to measure, and it has no mechanism attached to it.
  Candidates not checked: an AMSR-E orbit-coverage or RSS-version change in that window,
  a change in the buoy population reaching higher latitudes, or something in the rebuild's
  own seeding. **Unmeasured.**
- **Nothing in the manuscript has been changed.** The numbers above are what a switch to
  the natural-neighbour parquet would cost; whether to make that switch is not decided, and
  no §7 value, table or figure has been touched.
- **Bootstrap intervals for the new σ have not been computed**, so "far inside the
  bootstrap intervals" above rests on the intervals published for the old σ, not on new
  ones. **Unmeasured.**
- **`DOCS/three_way_comparisons.md`** is still 2002-only with a per-year clip and has not
  been regenerated.
