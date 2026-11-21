# Bounds on the three-way σ that hold for either sign of `c_AM`

`LOG.md` P751–P752 (2026-11-06). Scripts: `plot_cam_vs_ram.m` (the bounds and Figure
`figures/cam_vs_ram.pdf`), `between_bin_error_covariance.m`; run logs
`run_2026-11-06_cam_vs_ram.txt`, `run_2026-11-05_between_bin.txt`. Data: generation `pcmask1c`,
filtered table, N = 495,187. Every number below is read from those run logs.

## 1. The model and what the solution returns

As in Section 5.3 of the paper, for matchup `j`:

```
A_j = T_j + d_A + e_A_j
M_j = T_j + d_M + e_M_j
B_j = T_j + delta_j + d_B + e_B_j
```

Assume, as everywhere in the paper, that the buoy error and `delta` are uncorrelated with both
satellite errors (`c_AB = c_MB = 0`). The variances of the pairwise differences are then

```
V_AM = sigma_A^2 + sigma_M^2 - 2 c_AM
V_AB = sigma_A^2 + beta
V_MB = sigma_M^2 + beta
```

where `beta = sigma_buoy^2 + sigma_delta^2` and `c_AM = Cov(e_A, e_M)`.

The three-way solution (`eq:tc_solution`) returns

```
a = (V_AM + V_AB - V_MB) / 2
m = (V_AM + V_MB - V_AB) / 2
b = (V_AB + V_MB - V_AM) / 2
```

and substituting gives (`eq:tc_bias`)

```
sigma_A^2 = a + c_AM
sigma_M^2 = m + c_AM
beta      = b - c_AM
```

The key point: **the same `c_AM` is added to both satellite variances and subtracted from the
buoy.** The true values move together along a one-parameter family; they cannot move apart.

## 2. What `r_AM` is, and why it lies between −1 and 1

`r_AM` is the Pearson correlation coefficient of the AMSR-E and MODIS errors:

```
r_AM = c_AM / (sigma_A * sigma_M) = Cov(e_A, e_M) / (sd(e_A) * sd(e_M))
```

By the Cauchy–Schwarz inequality `|Cov(X, Y)| <= sd(X) sd(Y)` for any two random variables, so
`-1 <= r_AM <= 1`. `r_AM = -1` means `e_M` is an exact negative multiple of `e_A` (perfectly
anti-correlated errors), `+1` an exact positive multiple. No pair of errors can be more
anti-correlated than that.

## 3. The upper limits (in the paper since P677)

`beta >= 0` (a variance) gives `c_AM <= b`, hence

```
sigma_A^2 <= a + b = V_AB      ->  sigma_A <= sd(A - B)
sigma_M^2 <= m + b = V_MB      ->  sigma_M <= sd(M - B)
```

These do not use `r_AM` at all.

## 4. The lower limits (new, P751)

Write `c = c_AM`. From Section 1, `sigma_A sigma_M = sqrt((a + c)(m + c))`, and `r_AM >= -1`
means `c >= -sqrt((a + c)(m + c))`. For `c < 0` square both sides:

```
c^2 <= (a + c)(m + c) = a m + (a + m) c + c^2
0   <= a m + (a + m) c
c   >= -a m / (a + m)
```

The most negative covariance the data allow is therefore `c_min = -a m / (a + m)`, reached at
`r_AM = -1`. Since `a + m = V_AM` (sum of the first two lines of the solution),

```
sigma_A^2 >= a - a m / (a + m) = a^2 / (a + m)   ->  sigma_A >= a / sd(A - M)
sigma_M^2 >= m - a m / (a + m) = m^2 / (a + m)   ->  sigma_M >= m / sd(A - M)
beta      <= b + a m / (a + m)
```

At that limit `V_AM = (sigma_A + sigma_M)^2`: the A−M differences are as large as two
perfectly anti-correlated errors can make them.

**Why P746 got a weaker answer.** There I used `sd(A - M) <= sigma_A + sigma_M` with each
satellite at its own upper limit, giving `sigma_A >= 0.060` and `sigma_M >= 0.023` °C. That treats
`sigma_A` and `sigma_M` as free to move in opposite directions. They are not: both are fixed by
the one `c_AM`, so the bound in this section is the correct, tighter one.

## 5. The numbers (`pcmask1c`, filtered, N = 495,187)

<table>
<thead>
<tr style="background:transparent;">
<th align="left">Quantity</th>
<th align="right">Lower limit</th>
<th align="right">Recovered (<code>c_AM</code> = 0)</th>
<th align="right">Upper limit</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>σ AMSR-E (°C)</td><td align="right">0.2415</td><td align="right">0.3171</td><td align="right">0.3933</td></tr>
<tr style="background:transparent;"><td>σ MODIS (°C)</td><td align="right">0.1750</td><td align="right">0.2699</td><td align="right">0.3564</td></tr>
<tr style="background:transparent;"><td>(σ<sub>buoy</sub>² + σ<sub>δ</sub>²)<sup>½</sup> (°C)</td><td align="right">0</td><td align="right">0.2327</td><td align="right">0.3105</td></tr>
<tr style="background:transparent;"><td><code>c_AM</code> (°C²)</td><td align="right">−0.0422</td><td align="right">0</td><td align="right">0.0542</td></tr>
<tr style="background:transparent;"><td><code>r_AM</code></td><td align="right">−1</td><td align="right">0</td><td align="right">≈ 0.38–0.39</td></tr>
</tbody>
</table>

The lower limits are reached at `r_AM = -1`, the upper ones where the buoy-plus-representativeness
variance reaches zero. Intermediate values (from the same run):

<table>
<thead>
<tr style="background:transparent;">
<th align="right"><code>r_AM</code></th>
<th align="right"><code>c_AM</code> (°C²)</th>
<th align="right">σ AMSR-E</th>
<th align="right">σ MODIS</th>
<th align="right">(σ<sub>buoy</sub>² + σ<sub>δ</sub>²)<sup>½</sup></th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;"><td align="right">−0.6</td><td align="right">−0.0318</td><td align="right">0.262</td><td align="right">0.203</td><td align="right">0.293</td></tr>
<tr style="background:transparent;"><td align="right">−0.4</td><td align="right">−0.0243</td><td align="right">0.276</td><td align="right">0.220</td><td align="right">0.280</td></tr>
<tr style="background:transparent;"><td align="right">−0.2</td><td align="right">−0.0142</td><td align="right">0.294</td><td align="right">0.242</td><td align="right">0.262</td></tr>
<tr style="background:transparent;"><td align="right">0</td><td align="right">0</td><td align="right">0.317</td><td align="right">0.270</td><td align="right">0.233</td></tr>
<tr style="background:transparent;"><td align="right">+0.2</td><td align="right">+0.0215</td><td align="right">0.349</td><td align="right">0.307</td><td align="right">0.181</td></tr>
</tbody>
</table>

The intervals are asymmetric about the recovered values (AMSR-E −0.076 / +0.076, MODIS −0.095 /
+0.087 °C). The anti-correlated side is capped by `r_AM = -1`; the positive side is capped
earlier, at `r_AM` ≈ 0.39, by the buoy variance.

## 6. What the bracket rests on

- `c_AB = c_MB = 0` and `delta` uncorrelated with the satellite errors: the same assumption as the
  upper limits, and the one the paper calls "the more secure physically" (§5.3).
- The additive model with unit gain (Section 1). A satellite whose SST scales as `(1 + g) T`
  carries `g T` in its error, which these limits do not cover.
- Sampling: each limit is a sample estimate; the bootstrap SD of the headline pairwise SDs,
  redrawing whole orbits, is about 0.0006 °C (`07_results.tex`, "Upper bounds on the headline
  values"), negligible here.
- Nothing about the sign or size of `c_AM` beyond `|r_AM| <= 1`.

## 7. Where the data point within the bracket

Not established. The part of `c_AM` that both satellites share through SST, wind, location,
season, swath position or cloud proximity is at most 0.001 °C², the larger values positive
(`run_2026-11-05_between_bin.txt`), against a full range of −0.042 to +0.054 °C². The
within-stratum part is not identified by three sources. The iterative clip on A−M adds a positive
correlation of its own (§5.4).

## 8. Status in the paper

D89 (P749) removed the reading of the recovered values as lower bounds; that stands. This
bracket was found afterwards (P751, correction note on D89). Peter decided to state it (D90,
P757): `eq:tc_lower` and a new paragraph after the upper-bound paragraph of §5.3, the numbers in
§6.2 (σ(A−M) = 0.4164 °C, `run_2026-11-07_sd_AM.txt`), and the brackets in the highlights,
abstract, Discussion and Conclusions (`%P757`).
