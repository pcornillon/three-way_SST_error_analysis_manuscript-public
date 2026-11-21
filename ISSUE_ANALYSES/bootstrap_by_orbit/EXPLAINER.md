# Why the bootstrap changed, and what it does to the figures

Task #63, 2026-11-04. Written for Peter after `LOG.md` P709. Every number here is from a run log
in this folder (or `../amsre_sigma_sst_vs_wind/`), named where it is used.

## 1. What the bootstrap is for

A three-way σ is computed from a sample of matchups. A different sample, drawn from the same
ocean and the same instruments, would give a slightly different σ. The bootstrap estimates
how different: it builds many pretend samples by redrawing from the one we have, computes σ
on each, and reports the spread of those σ values. That spread is the **sampling
uncertainty**: the part of the uncertainty that would shrink if we had more data. It says
nothing about the correlated-error bias (`r_AM`), which no amount of data removes.

## 2. What we were doing, and why it was wrong

Until now every bootstrap in the paper redrew **single matchups**: pick N matchups at random,
with replacement, from the N we have. That is correct only if each matchup is an independent
piece of information.

They are not. **Corrected 2026-11-04 (P711)**: an earlier version of this section blamed
"the same weather along a pass", which is wrong: a pass crosses many weather systems. Measured
(`run_2026-11-04_duplicates.txt`):

- **Buoy observations are not reused.** Of 2,475,343 distinct buoy observations, 8,108
  (0.3 %) appear in more than one matchup.
- **Satellite values are reused.** The 2,484,326 matchups use only 706,398 distinct satellite
  cells (orbit × L2eqa cell), about 3.5 matchups per cell. A drifter reports roughly hourly,
  and every report within the ±3 h window (median |Δt| 1.45 h, maximum 3.00 h) is paired with
  the same AMSR-E and MODIS value from the one overpass. Within a 3° map cell and one orbit the
  matchups span a median 4.7 h of buoy time and a median of 4 distinct buoy positions.
- Those repeated rows carry the *same* satellite error, so they are close to copies on the
  satellite side.

Clustering on the satellite cell alone raises the median 3° half-width of `σ_AMSR-E` from
0.019 to 0.041 °C; clustering on the whole orbit raises it to 0.046 °C. Satellite-cell reuse is
therefore most of the effect; the rest is neighbouring cells of the same pass (the same buoy
seen in adjacent L2eqa cells, and local conditions within a few hundred km).

When matchups come in correlated bundles like this, the sample carries less information than
its size suggests. Redrawing single matchups breaks up the bundles and treats each piece as
new information, so the spread it reports is too small.

## 3. The fix: redraw whole orbits

The **orbit-clustered bootstrap** redraws orbits instead of matchups: pick orbits at random,
with replacement, and keep *every* matchup of each orbit drawn. A bundle then stays together,
as it would in a genuinely new sample. This is the standard remedy for clustered data
(the "block" or "cluster" bootstrap).

Clustering on the orbit does not capture everything. A buoy's own calibration error
persists from one orbit to the next, and the table has no buoy identifier to cluster on, so
that part is still treated as independent. The true sampling uncertainty may therefore be
somewhat larger again.

## 4. How much it matters

The orbit bootstrap gives a larger spread, by a factor that is consistent across every
sample tested:

| Sample | Single matchups | Whole orbits | Factor | Log |
|---|---|---|---|---|
| Global σ, all matchups (SD) | 0.0002–0.0003 °C | 0.0006–0.0008 °C | ≈ 3 | `run_2026-11-04_global_wind.txt` |
| 3° map cell, median 95 % half-width of `σ_AMSR-E` | 0.019 °C | 0.046 °C | ≈ 2.4 | `run_2026-11-04_map_check.txt` |
| Fig. 9 cells at 12–18 m/s (SD) | 0.008–0.017 °C | 0.021–0.037 °C | 2–2.5 | `../amsre_sigma_sst_vs_wind/run_2026-11-04_zigzag.txt` |

Read the factor as: the data hold roughly 6 to 9 times fewer independent pieces of
information than their matchup count (the SD scales as one over the square root of the
count, so a factor of 2.4 to 3 in SD is a factor of 6 to 9 in effective count).

**This does not change any σ value.** The σ values are computed exactly as before. Only the
error bars and intervals around them grow.

## 5. Where it shows in the paper

| Place | What changes | State |
|---|---|---|
| §6.1, headline bootstrap SD | 0.0002–0.0003 → 0.0006–0.0008 °C | done (`%P707`) |
| Bootstrap paragraph after `fig:correlated_sim` | method described; interval ≈ 0.001 → ≈ 0.003 °C | done (`%P707`) |
| §6.5, Fig. 9 sentences | SDs quoted from the orbit bootstrap | done (`%P706`) |
| `fig:wind_matched` error bars | wider; values and conclusions unchanged | done |
| Latitude-band profiles in `fig:hovmoller` | ±2 SD bars wider (70°S–60°S SON: 0.044 → 0.105 °C for AMSR-E) | regenerated, **not installed** |
| Red triangles on `fig:spatial_sigma` and `fig:hovmoller` | many more cells flagged (§6 below) | **waiting on you** |
| `fig:correlated_sim` error bars | still drawn as if matchups were independent (§7 below) | **waiting on you** |

The global conclusions do not move: even at three times the width, the global intervals are
a few thousandths of a degree, far smaller than anything the paper argues from.

## 6. The red triangles

**The rule.** A map cell (or Hovmöller bin) gets a red triangle when the 95 % bootstrap
interval of its σ is wider than ±0.05 °C, half a division of the colour scale. Cells with
fewer than 200 matchups are not drawn at all.

**Why it now flags most of the map.** With single-matchup resampling the typical 3° cell
had a half-width of 0.019 °C, comfortably inside ±0.05, so only a few cells were flagged.
With orbit resampling the typical cell has 0.046 °C, just under the threshold, so a large
share of cells lands on the wrong side of it. Nothing about the map got worse; we are now
seeing how uncertain those cells always were.

**The options, all drawn as test figures in this folder:**

| Option | Cells flagged (A / M / B) | What it says | Folder |
|---|---|---|---|
| 3° cells, ±0.05 °C | 58 / 64 / 65 % | honest, but the triangles bury the map | `spatial_sigma.pdf` (top level) |
| 5° cells, ±0.05 °C | 33 / 46 / 40 % | honest; tropics and subtropics clear, flags poleward of ~35° and on coasts; loses coastal and frontal detail | `test_5deg/` |
| 5° cells, N < 500 | 15 % | simple, but leaves 222–379 cells unflagged whose half-width exceeds ±0.05 °C, mostly in the Southern Ocean | `test_N500_5deg/` |
| 3° cells, N < 500 | 39 % | the pre-30-October rule; misses 526–707 uncertain cells | `test_N500_3deg/` |

Logs: `run_2026-11-04_regen.txt`, `run_2026-11-04_map5deg.txt`, `run_2026-11-04_N500_3deg.txt`,
`run_2026-11-04_N500_5deg.txt`.

**Why a matchup count is a weak guide.** After this finding, a cell's uncertainty is set
mainly by how many *orbits* it holds, not how many matchups: a cell with 600 matchups from 60
passes is less certain than one with 400 from 200 passes. An N < 500 rule therefore flags
nearly every small cell correctly (only 3–57 cells flagged unnecessarily) but misses many
large-but-clustered ones. A count of orbits would track the uncertainty better; it is
untested and would need its own threshold.

**My recommendation** is 5° cells with the ±0.05 °C rule: the triangles then mean what the
caption says, and the large-scale pattern is as clear as at 3°.

## 7. The correlated-error figure (`fig:correlated_sim`)

That figure shows how far the recovered σ drifts from the truth as `r_AM` grows, and beside
each point it draws an error bar: the sampling uncertainty for a sample the size of the
whole matchup set, and for the smallest latitude-band stratum (1,269 matchups). The text
then argues: for the smallest stratum, sampling uncertainty is smaller than the drift once
`r_AM` exceeds about 0.15.

Those bars come from **synthetic** samples whose matchups are independent by construction,
so they show the single-matchup uncertainty, which section 4 shows is 2.3–3 times too small
for real matchups. The comparison in the text therefore flatters the sampling precision:
with realistic bars, the crossover would sit at a larger `r_AM` than 0.15. Two ways to deal
with it:

- **Inflate the bars** by the measured factor for each sample size, and update the
  crossover value in the text.
- **Leave the bars**, and say in the caption and text that they assume independent
  matchups and are therefore lower limits.

The figure's main message, that `r_AM` biases the satellite σ low and the buoy σ high, does
not depend on either choice.

## Terms

- **Sampling uncertainty**: how much σ would change with a different sample of the same
  kind; shrinks with more data.
- **Orbit-clustered bootstrap**: resampling whole orbits, keeping each orbit's matchups
  together.
- **Factor**: orbit-bootstrap SD divided by single-matchup SD.
- **Half-width**: half the width of the 95 % bootstrap interval, (97.5th − 2.5th percentile) / 2.
- **Effective count**: the number of independent matchups that would give the same
  uncertainty; here 6–9 times smaller than the real count.
