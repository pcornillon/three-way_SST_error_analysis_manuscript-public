# Moving the headline σ to the cleanest AMSR-E regime — what it would cost

**What §2, §7 and the abstract would have to say if the headline σ came from low
latitude at night instead of the whole record.** Written 2026-09-15 at Peter's request,
from the ten-year measurements in
`ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md`.

This document does **not** recommend. It sets out the two options side by side and names
every claim in the manuscript that would have to change.

## The two candidate headlines

Both on all ten years, configuration 2 (natural-neighbour AMSR-E, footprint-convolved
MODIS, buoy), the manuscript's own cascade and iterative 3σ clip.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 30%;"><col style="width: 16%;"><col style="width: 18%;">
<col style="width: 18%;"><col style="width: 18%;">
</colgroup>
<thead>
<tr><th align="left">population</th><th align="right">N</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_buoy</code></th></tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><strong>A — whole record</strong> (current)</td><td align="right">2,883,194</td>
<td align="right">0.3686</td><td align="right">0.2697</td><td align="right">0.2423</td>
</tr>
<tr style="background:transparent;">
<td><strong>B — &lt; 15°, night</strong></td><td align="right">505,798</td>
<td align="right"><strong>0.2838</strong></td><td align="right"><strong>0.3149</strong></td><td align="right"><strong>0.1475</strong></td>
</tr>
</tbody>
</table>

Option A reproduces the published 0.374 / 0.270 / 0.243 to within the rebuild's own
−0.003 on `σ_AMSR-E`. **Option B keeps 17.5 % of the matchups.**

## What B would gain

**One real thing, and it is not nothing.** The correlated-error bracket of §7 is
driven by the recovered buoy variance, since c ≤ `σ̂_buoy²`. Option B's much smaller
`σ̂_buoy` tightens every bound in that paragraph:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 22%;"><col style="width: 20%;"><col style="width: 20%;">
<col style="width: 19%;"><col style="width: 19%;">
</colgroup>
<thead>
<tr><th align="left">option</th><th align="right">c ≤</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_AMSR-E</code></th>
<th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_MODIS</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">r_AM</code> ≤</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>A — whole record</td><td align="right">0.0587 °C²</td><td align="right">[0.369, 0.441]</td><td align="right">[0.270, 0.363]</td><td align="right">0.367</td></tr>
<tr style="background:transparent;"><td>B — &lt; 15°, night</td><td align="right"><strong>0.0218 °C²</strong></td><td align="right"><strong>[0.284, 0.320]</strong></td><td align="right"><strong>[0.315, 0.348]</strong></td><td align="right"><strong>0.196</strong></td></tr>
</tbody>
</table>

The satellite σ go from being known to within roughly 0.07–0.09 °C to within 0.03 °C,
and the admissible cross-correlation halves. **That is the strongest argument for B**,
and it is a genuine improvement in what the data can be made to say.

**What B does not gain.** It does not reduce leakage from AMSR-E into the other two σ,
because there is none to reduce. An *uncorrelated* AMSR-E error lands entirely on
`σ_AMSR-E`; only c can reach the others, and the measured night-to-day change in c is
≲0.002 °C² once wind is matched — under 0.004 °C on `σ_MODIS`. The motivating premise does
not survive measurement.

## What B would cost — three of the four scientific contributions

### S1, the ordering inversion, reverses

§2 contribution 1 and §7 ¶3 both turn on it. Currently:

> *"the present {\Ltwo} analysis finding `σ_MODIS` < `σ_AMSR-E` and the {\Lthree} analysis
> finding `σ_MODIS` > `σ_AMSR-E`"*

Under B, `σ_AMSR-E` = 0.284 and `σ_MODIS` = 0.315, so **`σ_MODIS` > `σ_AMSR-E` — the same
ordering Gentemann et al. report at L3.** The inversion that S1 is built on disappears,
and with it the contrast the paper opens with.

Worse for the argument: B's numbers land close to Gentemann's own (`σ_AMSR-E` 0.28,
`σ_MODIS` 0.38). A reader would reasonably conclude the L2/L3 difference was never about
processing level at all.

**And the ordering cannot be rescued by appeal to c.** Because c enters both satellite
variances identically, `σ_A`² − `σ_M`² = `σ̂_A`² − `σ̂_M`² exactly, whatever c is: **+0.0631 °C²
under A, −0.0186 °C² under B.** The ordering is completely immune to the correlated-error
assumption in both options. That immunity is worth stating in the paper either way — it
strengthens S1 as it stands — but it also means B's reversal is real and cannot be
argued away.

### S3 and S4 are deleted outright

- **S3** is the swath structure: `σ_AMSR`-E spanning 0.296–0.628 across 24 strata, and the
  R5/R6 left–right asymmetry in the southern daytime swath. Both R5 and R6 are
  high-latitude and daytime. **Under B they do not exist.**
- **S4** is that `σ_AMSR-E` rises with latitude and `σ_MODIS` falls. **Under B there is one
  latitude band and no night/day contrast**, so the contribution has no domain left.

**S4 also already predicts the trap.** It states that `σ_MODIS` "is largest in the
tropics". Option B selects precisely the tropics at night — the best regime for AMSR-E
*and, by the paper's own finding, the worst for MODIS*. Adopting B means taking the
headline from the corner the paper itself identifies as MODIS's worst.

### S2 is untested under B

The cloud-edge index — the paper's "genuinely L2-specific result", rising from a
≈0.29 °C clear-sky floor to a ≈0.38 °C cloud-edge ceiling — has **not** been recomputed
on the tropics-night subset. Two reasons to expect trouble, neither measured:

- `σ_MODIS` in that subset is already 0.315, **above the 0.29 floor the index is anchored
  on**. The floor would have to be restated.
- The ceiling's numerical coincidence with Gentemann's L3 `σ_MODIS` is offered as a
  mechanism for the S1 inversion. If S1 has no inversion to explain, that argument loses
  its purpose even if the index itself survives.

### Sample size and the stratified tables

N falls 2.89 × 10⁶ → 5.06 × 10⁵. The Tsamalis 500-triplet threshold is still cleared by
three orders of magnitude for the global number, so §7's sample-size sentence survives.
The 24-stratum table of §7.3 does not: **fifteen of the twenty-four strata are outside
the B domain**, and the four-season structure within the tropics is all that remains.

### The buoy paragraph changes direction

§7 currently explains the gap between its `σ_buoy` = 0.24 and Gentemann's 0.20 as
representativeness that L3 averaging absorbs. Under B, `σ_buoy` = 0.1475 — **below**
Gentemann's 0.20 — so the explanation has to be re-argued in the opposite direction.
The underlying physics is unchanged and in fact clearer: `σ_buoy` tracks SST structure,
0.147 in the tropics against 0.316 at 30–45°, correlating +0.87 with sd(MODIS − buoy).
That is strong support for §7's representativeness reading; it just no longer explains
the same gap.

## The shape of the choice

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 34%;"><col style="width: 33%;"><col style="width: 33%;">
</colgroup>
<thead>
<tr><th align="left"></th><th align="left">A — whole record</th><th align="left">B — &lt; 15°, night</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>σ bracket width</td><td>0.07–0.09 °C</td><td><strong>0.03 °C</strong></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">r_AM</code> bound</td><td>≤ 0.37</td><td><strong>≤ 0.20</strong></td></tr>
<tr style="background:transparent;"><td>N</td><td><strong>2.88 × 10⁶</strong></td><td>5.06 × 10⁵</td></tr>
<tr style="background:transparent;"><td>S1 ordering inversion</td><td><strong>holds</strong></td><td>reverses</td></tr>
<tr style="background:transparent;"><td>S2 cloud-edge index</td><td><strong>as published</strong></td><td>untested; floor moves</td></tr>
<tr style="background:transparent;"><td>S3 swath structure</td><td><strong>holds</strong></td><td>domain removed</td></tr>
<tr style="background:transparent;"><td>S4 latitude dependence</td><td><strong>holds</strong></td><td>domain removed</td></tr>
<tr style="background:transparent;"><td>describes the product a user gets</td><td><strong>yes</strong></td><td>in one regime only</td></tr>
</tbody>
</table>

**B buys a sharper number about a smaller thing.** It halves the correlated-error
bracket, which is the paper's largest acknowledged uncertainty, and it does so honestly.
It pays with three of the four scientific contributions and with the contrast the paper
is built around.

## A third option, if the appeal of B is the tighter bracket

The bracket tightens because `σ̂_buoy` is smaller, and `σ̂_buoy` is smaller because
representativeness error is smaller in the tropics — not because AMSR-E is cleaner. That
suggests keeping A as the headline and **reporting the tightened bracket as a stratified
result**: "in the most homogeneous regime the data bound `r_AM` ≤ 0.20 and
`σ_AMSR-E` ∈ [0.284, 0.320] °C", cited in §7's correlated-error paragraph as evidence that
the global bracket is conservative. That keeps S1–S4 intact, adds the one thing B is
genuinely good for, and makes the latitude dependence of the bracket a finding rather
than a choice of sample.

It also sits naturally beside the existing §7 sentence that the strict screen is
"appropriate for a study targeting the cleanest possible `σ_MODIS` estimate" — the same
distinction, applied to the AMSR-E side.

## Unmeasured

- **The cloud-edge index within the tropics-night subset.** The single biggest gap; S2
  is the paper's principal L2-specific claim and nothing here tests it under B.
- **Where the tropics/night boundary should fall.** 15° and the day/night split were
  chosen to match the existing stratification, not optimised. A different cut changes
  every number in the B column.
- **Seasonal structure within the tropics at night**, which is what would remain of the
  24-stratum table.
- **Whether c is large and constant.** Both options inherit that, and the four-way
  collocation remains the only route to it.
