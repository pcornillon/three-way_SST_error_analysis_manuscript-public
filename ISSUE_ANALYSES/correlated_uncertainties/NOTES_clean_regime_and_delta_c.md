# Does an AMSR-E problem leak into `σ_MODIS` and `σ_buoy`? — measured, seven years

**Companion to `NOTES_estimating_correlation.md`.** That file works out, before any
code, whether the AMSR-E/MODIS error covariance *c* can be estimated from the matchups.
This one reports what the data say, on 2002–2004, 2006, 2007, 2009 and 2010 —
**1,918,702 matchups** after the manuscript's own cascade and clip.

Produced by `ISSUE_ANALYSES/Matlab/amsre_clean_regime_test.m`; result struct in
`~/Dropbox/Data/MODIS_L2/three-way-analysis/amsre_clean_regime_test.mat`.

## The question

Peter, 2026-09-13: the headline σ should come from the cleanest AMSR-E regime — low
latitude, night — because there "whatever is wrong with AMSR-E doesn't flow into the
other comparisons", so those σ sit closest to the true values.

## The algebra says only one channel can carry it

With A = T + a, M = T + m, B = T + b and c = Cov(a, m), the recovered values are

```
σ̂_A² = σ_A² − c
σ̂_M² = σ_M² − c
σ̂_B² = σ_B² + c
```

Give AMSR-E an extra **uncorrelated** error of variance v: `V_AM` and `V_AB` each rise by v,
`V_MB` is untouched, and all of it lands on `σ̂_A`. **`σ̂_M` and `σ̂_B` do not move.** So *c* is
the only route by which an AMSR-E problem can reach the other two, and the question is
how big *c* is and whether it changes between regimes.

## Two estimators, and why the second is the one that works here

**Direct (eq. 2 of `NOTES_estimating_correlation.md`):** ĉ = Cov(A,M) − Cov(A,B), which
identifies *c* from the full 3×3 covariance matrix given unit sensitivities and a clean
buoy. That file predicts it is defeated by sensitivity mismatch amplified by `σ_T²`. **It
is, and now by measurement rather than by argument.** The free consistency check that
file points out — Cov(A,B) and Cov(M,B) must agree — fails badly:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 28%;"><col style="width: 13%;"><col style="width: 15%;">
<col style="width: 15%;"><col style="width: 15%;"><col style="width: 14%;">
</colgroup>
<thead>
<tr><th align="left">subset</th><th align="right">n</th><th align="right">Cov(A,M)</th>
<th align="right">ĉ = Cov(A,M)<br>− Cov(A,B)</th>
<th align="right">mismatch<br>Cov(A,B) − Cov(M,B)</th>
<th align="right">ceiling on c<br>(<code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code>)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>all</td><td align="right">1,918,702</td><td align="right">44.7381</td><td align="right">−0.2086</td><td align="right"><strong>+0.2402</strong></td><td align="right">0.0588</td></tr>
<tr style="background:transparent;"><td>night</td><td align="right">1,147,255</td><td align="right">41.6601</td><td align="right">−0.1967</td><td align="right">+0.2737</td><td align="right">0.0554</td></tr>
<tr style="background:transparent;"><td>day</td><td align="right">771,447</td><td align="right">48.5727</td><td align="right">−0.2005</td><td align="right">+0.2066</td><td align="right">0.0626</td></tr>
<tr style="background:transparent;"><td>&lt; 15°, night</td><td align="right">343,983</td><td align="right">2.8574</td><td align="right">−0.0225</td><td align="right">+0.1164</td><td align="right">0.0222</td></tr>
<tr style="background:transparent;"><td>≥ 30°, day</td><td align="right">300,995</td><td align="right">45.5584</td><td align="right">−0.2926</td><td align="right">+0.5413</td><td align="right">0.0939</td></tr>
</tbody>
</table>

The mismatch that **must be zero** is +0.24 °C² over the whole set, against a physical
ceiling on *c* of 0.059 °C². It is **four times the entire range c is allowed to
occupy**, and the two ways of forming ĉ disagree in sign (−0.209 against +0.032).
Restricting to the cleanest regime does not rescue it: +0.116 against a ceiling of
0.022, still five times too large. **The direct estimator is unusable on this data**,
exactly as predicted. Var(B) = 44.97 °C² is the `σ_T²` doing the amplifying.

**Differential.** Since `σ̂_M²` + `σ̂_B²` = `V_MB` *exactly*, whatever c is, the sum carries no
information about c — but the split does:

```
σ̂_M² − σ̂_B² = (σ_M² − σ_B²) − 2c
```

So between two sub-populations in which the **true** `σ_M` and `σ_B` are the same, the
change in (`σ̂_M²` − `σ̂_B²`) is −2 Δc. This needs no assumption about sensitivities, only
that they be the same in both sub-populations — which is why it survives where the
direct estimator does not. It buys Δc, not c.

## The confound that has to go first

**Cascade stage 4 drops daytime matchups with AMSR-E wind < 6 m/s and keeps every
nighttime one**, so a bare day/night contrast is also a high-wind/all-wind contrast.
Measured: night median wind 6.20 m/s, day median 8.00 m/s, and only 0.14 % of surviving
daytime rows have wind < 6. This is the trap Task #26 fell into. Both versions are
reported; **the wind-matched one is the answer**.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 14%;"><col style="width: 21%;"><col style="width: 21%;">
<col style="width: 22%;"><col style="width: 22%;">
</colgroup>
<thead>
<tr><th align="left">|lat| band</th>
<th align="right">Δc, unmatched</th><th align="right">Δc, wind-matched</th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">V_MB</code> night</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">V_MB</code> day</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>0–15°</td><td align="right">−0.00710<br>[−0.00782, −0.00641]</td><td align="right"><strong>+0.00025</strong><br>[−0.00050, +0.00097]</td><td align="right">0.1077</td><td align="right">0.1096</td></tr>
<tr style="background:transparent;"><td>15–30°</td><td align="right">−0.00658<br>[−0.00737, −0.00584]</td><td align="right">−0.00110<br>[−0.00199, −0.00018]</td><td align="right">0.1217</td><td align="right">0.1338</td></tr>
<tr style="background:transparent;"><td>30–45°</td><td align="right">−0.00747<br>[−0.00870, −0.00625]</td><td align="right">−0.00103<br>[−0.00244, +0.00063]</td><td align="right">0.1598</td><td align="right">0.1518</td></tr>
<tr style="background:transparent;"><td>45–90°</td><td align="right">−0.00015<br>[−0.00201, +0.00196]</td><td align="right">−0.00165<br>[−0.00376, +0.00035]</td><td align="right">0.1239</td><td align="right">0.1313</td></tr>
</tbody>
</table>

**The apparent day/night change in c is almost entirely the wind confound.** Unmatched
it looks like a firm −0.007 °C² in three bands; wind-matched it collapses by a factor of
five to fifty, and only the 15–30° band excludes zero at all. **Δc ≲ 0.002 °C²**, which
moves `σ_MODIS` by under 0.004 °C. In the band where the invariance assumption is best
supported — 0–15°, where `V_MB` differs by 2 % between night and day — Δc is
**+0.00025 [−0.0005, +0.0010]**, indistinguishable from zero.

**What this does and does not establish.** It says *c* does not change appreciably
between night and day once wind is matched. It says nothing about whether *c* is large
and **constant**; the differential estimator is blind to that by construction, and the
direct estimator that could see it is defeated above. The latitude direction cannot be
tested this way either: `V_MB` runs 0.108 to 0.160 across the bands, so the invariance
assumption is plainly false there.

**Caveat added 2026-10-01 (session `48e37de8`, P8): the invariance assumption also covers
the buoy's point-versus-footprint mismatch.** This note writes the buoy term as `σ_B`, as
if it were instrument error alone. In the scale-explicit notation of
`DOCS/three_way_algebra.md` (§1.2, §2.6) the buoy's recovered variance is
`σ_B²` + `s_{B,A}²` + `c_{A,M_A}`, where `s_{B,A}²` is the variance of the true SST at the
buoy's point minus the true SST over the AMSR-E footprint. The quantity measured here as Δc
is therefore, with `σ_{M_A}` and `σ_B` unchanged between night and day,

```
Δc_{A,M_A} + ½ Δs_{B,A}²
```

It equals Δc only if `s_{B,A}²` is the same by night and by day. Nothing here tests that:
daytime near-surface structure at sub-footprint scales could differ from nighttime even
after wind matching, and a near-zero result could then be a cancellation between Δc and
½ `Δs_{B,A}²` rather than an absence of both.

## The latitude pattern is physics, not leakage

Wind-matched, configuration 2 (natural AMSR-E / convolved MODIS / buoy):

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 20%;"><col style="width: 14%;"><col style="width: 14%;">
<col style="width: 14%;"><col style="width: 14%;"><col style="width: 12%;"><col style="width: 12%;">
</colgroup>
<thead>
<tr><th align="left">stratum</th><th align="right">N</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th>
<th align="right">sd(A−M)</th><th align="right">sd(M−B)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>0–15° night</td><td align="right">185,137</td><td align="right"><strong>0.2896</strong></td><td align="right"><strong>0.2936</strong></td><td align="right">0.1466</td><td align="right">0.4124</td><td align="right">0.3282</td></tr>
<tr style="background:transparent;"><td>15–30° night</td><td align="right">179,543</td><td align="right">0.3179</td><td align="right">0.2626</td><td align="right">0.2296</td><td align="right">0.4124</td><td align="right">0.3488</td></tr>
<tr style="background:transparent;"><td>30–45° night</td><td align="right">150,735</td><td align="right">0.4329</td><td align="right">0.2449</td><td align="right">0.3160</td><td align="right">0.4974</td><td align="right">0.3998</td></tr>
<tr style="background:transparent;"><td>45–90° night</td><td align="right">64,187</td><td align="right">0.4706</td><td align="right">0.2017</td><td align="right">0.2885</td><td align="right">0.5120</td><td align="right">0.3520</td></tr>
<tr style="background:transparent;"><td>0–15° day</td><td align="right">234,549</td><td align="right">0.3315</td><td align="right">0.2956</td><td align="right">0.1490</td><td align="right">0.4441</td><td align="right">0.3310</td></tr>
<tr style="background:transparent;"><td>15–30° day</td><td align="right">235,903</td><td align="right">0.3627</td><td align="right">0.2719</td><td align="right">0.2447</td><td align="right">0.4533</td><td align="right">0.3658</td></tr>
<tr style="background:transparent;"><td>30–45° day</td><td align="right">208,772</td><td align="right">0.4567</td><td align="right">0.2344</td><td align="right">0.3113</td><td align="right">0.5133</td><td align="right">0.3896</td></tr>
<tr style="background:transparent;"><td>45–90° day</td><td align="right">91,105</td><td align="right"><strong>0.4966</strong></td><td align="right"><strong>0.2067</strong></td><td align="right">0.2976</td><td align="right">0.5379</td><td align="right">0.3623</td></tr>
</tbody>
</table>

**`σ_MODIS` and `σ_AMSR-E` move in opposite directions**, corr = **−0.93** across the eight
strata. `σ_AMSR-E` nearly doubles from tropical night (0.290) to high-latitude day
(0.497); `σ_MODIS` *falls* by a third over the same span (0.294 → 0.207).

That is not leakage — leakage through *c* would push `σ̂_A` and `σ̂_M` the **same** way, both
down as c rises. It is three independent pieces of instrument physics:

- **AMSR-E degrades poleward.** Microwave SST retrieval loses sensitivity at cold SST,
  and midlatitude wind and cloud liquid water are higher. Well known for AMSR-E.
- **MODIS improves poleward.** Infrared atmospheric correction is hardest in the warm,
  humid tropics and easiest in cold dry air. `σ_MODIS` is at its **worst** in the tropics.
- **`σ_buoy` tracks SST structure**, 0.147 in the tropics against 0.316 at 30–45°, and
  correlates +0.87 with sd(M−B). It is dominated by representativeness — the mismatch
  between a point buoy and a ~50 km footprint — not by buoy instrument error. That is a
  result worth §7.1's attention in its own right.

## The consequence for the headline — it inverts the paper's central ordering

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 32%;"><col style="width: 14%;"><col style="width: 18%;">
<col style="width: 18%;"><col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">population</th><th align="right">N</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>all matchups</td><td align="right">1,918,702</td><td align="right">0.3689<br>[0.3684, 0.3694]</td><td align="right">0.2727<br>[0.2721, 0.2732]</td><td align="right">0.2426<br>[0.2419, 0.2433]</td></tr>
<tr style="background:transparent;"><td><strong>&lt; 15°, night</strong></td><td align="right">343,983</td><td align="right"><strong>0.2814</strong><br>[0.2804, 0.2824]</td><td align="right"><strong>0.3188</strong><br>[0.3177, 0.3199]</td><td align="right"><strong>0.1490</strong><br>[0.1476, 0.1505]</td></tr>
<tr style="background:transparent;"><td>&lt; 15°, night, wind ≥ 6</td><td align="right">185,137</td><td align="right">0.2896</td><td align="right">0.2936</td><td align="right">0.1466</td></tr>
<tr style="background:transparent;"><td>everything else</td><td align="right">1,574,719</td><td align="right">0.3845</td><td align="right">0.2620</td><td align="right">0.2579</td></tr>
</tbody>
</table>

Over all matchups **`σ_AMSR-E` (0.369) > `σ_MODIS` (0.273)**. In the cleanest AMSR-E regime
**`σ_AMSR-E` (0.281) < `σ_MODIS` (0.319)**. Moving the headline there **flips the satellite
ordering** — and that ordering, and its inversion relative to L3, is the manuscript's
central result.

The reason is now plain: low-latitude night is the best regime for AMSR-E *and the
worst for MODIS*. It is not a cleaner view of the same quantities; it is an
AMSR-E-favourable corner of a strong and genuine latitude dependence.

## Conclusion

- **The premise does not hold.** Uncorrelated AMSR-E error cannot reach `σ_MODIS` or
  `σ_buoy`; only *c* can, and Δc between night and day is ≲0.002 °C² once wind is matched
  — under 0.004 °C on `σ_MODIS`.
- **The observed regime dependence is real physics in all three sources**, running in
  *opposite* directions for AMSR-E and MODIS, which is the signature of independent
  retrieval physics and not of leakage.
- **Selecting on it would invert the paper's headline ordering.** Whatever else is
  decided, that consequence has to be faced first.
- **Whether c is large and constant remains open** — Task #15's question, unresolved,
  and the four-way collocation is still the route to it.

## Not done

- Δc in the **latitude** direction. The invariance assumption fails there (`V_MB` varies
  by 48 % across bands), so a different identification is needed.
- Any attempt to bound **constant** c beyond the `σ̂_B²` ≥ 0 ceiling of Task #14.
- Stratifying on the cloud-edge index, which is where MODIS's own error structure lives.
- Matching on anything but wind — SST, water vapour and latitude are all still free to
  differ between the day and night samples within a band.
