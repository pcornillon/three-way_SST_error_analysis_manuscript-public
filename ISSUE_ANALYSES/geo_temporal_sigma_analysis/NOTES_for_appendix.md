# Notes for the appendix — the region × season σ figures

Written 2026-08-06 for the appendix being drafted in a **concurrent Claude session**.
Source of every number below: §2 of `RESULTS_region_season_sigma.md`, i.e.
`region_season_three_way.csv`. **No manuscript number is changed by this note.**

## The figures

| File | What it is | Script |
|------|------------|--------|
| `sigma_region_season_maps_all.png` | three 2×2 season quads (AMSR-E, MODIS, buoy) on the orbit-position grid, each region filled by its σ and annotated with N, μ and σ; one colour scale 0.1–0.7 °C for all twelve panels, enclosing all 72 values with no saturation; magenta = Equator at nadir (along-track rows 15.01 ascending/day and 46.19 descending/night) | `../Matlab/plot_region_season_sigma_maps.m` |
| `sigma_scatter_sigA_vs_sigM.png` | the 24 strata as points in (σ_AMSR-E, σ_MODIS); colour = region, marker = season; horizontal lines at each region's annual-mean σ_MODIS | `../Matlab/plot_region_season_sigma_scatter.m` |
| `sigma_scatter_sigA_vs_sigM_isoVAM.png` | the same, with dotted contours of constant sd(A−M) — the constraint made visible (`'IsoVAM',true`) | same |
| `sigma_scatter_sdAMr_vs_shareA.png` | the **de-constrained** view: sd(A−M) against the AMSR-E share σ_A²/(σ_A²+σ_M²) (`'Decompose',true`) | same |
| **`sigma_appendix_pair.png`** | **the two above as one two-panel figure — this is the one the appendix uses** | `../Matlab/plot_sigma_appendix_pair.m` |

## Which scatter the appendix uses — Peter's ruling, 2026-08-06

**`sigma_appendix_pair.png`.** Panel (a) is the σ_MODIS-against-σ_AMSR-E scatter with
contours of constant sd(A−M); panel (b) is the de-constrained view. Peter's reason for
pairing them: *"to really understand the de-constrained one you need the isoVAM one."*
Panel (a) shows what the constraint is and therefore what panel (b) has removed; panel
(b) is where the defensible numbers come from.

**Do not quote r = −0.849 as a result.** It belongs in the text only as the thing being
explained away by panel (a). The number to quote is the AMSR-E share and its ordering
across regions.

Measured on the raw scatter: **Pearson r = −0.849 (p = 1.6 × 10⁻⁷)**, Spearman
**ρ = −0.838**, least-squares slope **−0.51**. Region annual-mean σ_MODIS (plain mean of
the four seasonal values): R1 0.205, R2 0.293, R3 0.262, R4 0.289, R5 0.194, R6 0.176 °C.

On the de-constrained view: **r = +0.746 (p = 2.8 × 10⁻⁵)**. sd(A−M) spans 0.410–0.645 °C
and the AMSR-E share spans 0.496–0.948. The regions separate almost perfectly on the
share axis — R2 ≈ 0.51, R4 ≈ 0.56, R3 ≈ 0.71, R1 ≈ 0.80, R5 ≈ 0.84, R6 ≈ 0.89 — with
season scattering each region only a little around its own level. **That ordering, not
the r = −0.849, is the quantitative statement the appendix can make**: in the tropics
the two satellites contribute about equally to Var(A−M), and in the southern
right-half-swath AMSR-E carries ~90 % of it.

## Peter's reading of the scatter

Recorded verbatim in substance, 2026-08-06. **These are hypotheses to be argued in the
appendix, not results established here.** Where the table can check a claim, the check
is given underneath.

1. **σ_MODIS is high in the equatorial region and low at high latitudes, because of the
   reference-SST term in the retrieval.** The retrieval multiplies a reference SST by a
   brightness-temperature difference, so whatever corrupts that difference is amplified
   where the reference SST is large. **This is a retrieval problem, not a geophysical
   one.**

   **Corrected by Peter, 2026-08-06 — the amplified quantity is not instrument noise.**
   The first version of this argument attributed it to detector noise in the 10–11 µm
   channel. That does not survive: the σ values in this analysis are built from **10 × 10 km
   averages** of the MR2019 product (whose SST values are the 2019R values, the only
   change being that the "1 km" MR2019 fields are regridded averages of several 2019R
   values), and averaging at that scale suppresses uncorrelated detector noise.

   **What the reference term plausibly amplifies instead is atmospheric corruption of
   the brightness-temperature difference**, which is spatially coherent over regions
   large compared with 10 km and therefore survives the averaging that kills detector
   noise. That change of mechanism has a consequence the appendix must state: **the same
   atmosphere corrupts the AMSR-E retrieval**, so the MODIS and AMSR-E errors it
   produces may be *correlated* — which is exactly the assumption the three-way method
   rests on. See the third caveat below for which way that pushes the numbers.

   *Check (measured).* Tropical: R2 0.287–0.298, R4 0.267–0.313. Southern high latitude:
   R1 0.187–0.216, R5 0.183–0.200, R6 0.147–0.200. The contrast is clear.

   **R3 does not fit as cleanly** — it is the northern high-latitude band (25°N–79°N)
   and its σ_MODIS runs 0.227–0.298, overlapping the tropical values. R3 also mixes both
   orbit branches (40 % day), so it is the one region whose "region" is not a single
   latitude band × branch. The appendix should either exclude R3 from this argument or
   explain it.

2. **σ_AMSR-E is *lower* in the equatorial region. Peter: reason unknown.** Flagged
   as unexplained — do not invent a mechanism for it.

   *Check (measured).* Tropical R2 0.296–0.304 and R4 0.311–0.348, against R1
   0.379–0.442, R3 0.370–0.481, R5 0.422–0.447, R6 0.426–0.628. Holds without exception.

3. **Seasonally, at high latitudes, σ_MODIS is high in local summer and low in local
   winter, while σ_AMSR-E does the opposite.** The MODIS behaviour is likely the same
   reference-SST mechanism as (1) — warmer water in local summer, larger multiplier.

   *Check (measured), local summer vs local winter:*

   | reg | hemisphere | σ_MODIS summer → winter | holds? | σ_AMSR-E summer → winter | holds? |
   |-----|------------|-------------------------|--------|--------------------------|--------|
   | R1 | S | 0.2120 → 0.2062 | yes, but by 0.006 | 0.3786 → 0.4415 | yes |
   | R3 | N | 0.2978 → 0.2273 | yes, strongly | 0.3699 → 0.4812 | yes |
   | R5 | S | 0.1959 → 0.2003 | **no — reversed** | 0.4220 → 0.4473 | yes |
   | R6 | S | 0.1998 → 0.1468 | yes, strongly | 0.4260 → 0.6280 | yes |

   So the **AMSR-E half of the claim holds in all four** high-latitude regions. The
   **MODIS half holds in R3 and R6, is within noise in R1, and is reversed in R5.**
   State it as a tendency with R5 named as the exception, not as a rule.

4. **R6 is spread over a long range in σ_AMSR-E, related to the spring–summer bulge in
   high σ. Peter: reason unknown.**

   *Check (measured).* R6 σ_AMSR-E: DJF 0.426, MAM 0.554, JJA 0.628, SON 0.470 — a
   spread of **0.202 °C**, by far the largest of any region (next is R3 at 0.111, and
   R2 is 0.008). The bulge is MAM–JJA, as described.

## Caveats the appendix must carry

- **Most of the anti-correlation is an identity, not a finding.** Adding the two
  three-way solutions,

      σ_A² + σ_M² = ½(V_AM + V_AB − V_MB) + ½(V_AM + V_MB − V_AB) = V_AM = Var(A − M),

  the buoy terms cancel **exactly**. Verified on these 24 strata: the largest
  discrepancy between σ_A² + σ_M² and sd(A−M)² is 8.6 × 10⁻¹⁶ °C². So the two satellite
  variances are constrained to sum to the A−M difference variance, and the only way for
  σ_A² to rise without σ_M² falling is for V_AM to rise by at least as much.

  In these data it does not rise enough. Measured across the 24 strata: σ_A² spans
  0.087–0.394 (spread 0.307) while V_AM spans 0.168–0.416 (spread 0.248), and
  corr(σ_A², V_AM) = **+0.965**. σ_M² = V_AM − σ_A² therefore absorbs the residual with
  the opposite sign, giving corr(σ_A², σ_M²) = **−0.791**. **r = −0.849 on the σ scatter
  is largely this constraint, and is not independent evidence of a physical trade-off.**
  What the appendix can legitimately claim is the *pattern* — which regions and seasons
  sit where — and the mechanisms in (1) and (3); not the correlation coefficient.
- **Correlated MODIS–AMSR-E error pushes both satellite σ the same way, not opposite
  ways.** If the two share error covariance c > 0, then V_AM = σ_A² + σ_M² − 2c, and the
  three-way solution returns σ_A² − c and σ_M² − c while returning σ_B² + c. Both
  satellite σ are biased **down** together and the buoy **up** — which is D13's reason
  for reporting the satellite values as lower bounds and the buoy as an upper bound, and
  what §6.6 / Fig. 8 quantify. Consequence for interpretation (1): if the atmospheric
  mechanism does induce a shared MODIS–AMSR-E error, it moves σ_A and σ_M **together**,
  so it works *against* the observed anti-correlation rather than producing it.
- **R4, R5, R6 are a high-wind subsample.** The diurnal-warming filter removed daytime
  matchups with wind < 6 m/s, so day/night comparisons across those regions are not
  like-for-like.
- **R3 mixes day and night** (40 % day), so its seasonal swing is partly a sampling
  change, not a physical one.
- **These are orbit-position regions, not lat/lon polygons.** Every bin pools all
  longitudes; an along-track row range fixes a latitude band *and* a day/night branch;
  the across-track axis is scan position. See the header of `define_sigma_regions.m`.
- **The regions are not equally populated** — R2 alone holds 1.02 M of the 2.89 M
  matchups, R5 only 118 k. A point on the scatter is one stratum, not one unit of data.

## Settled 2026-08-06

The mechanism behind interpretation (1) was revised: **atmospheric corruption of the
brightness-temperature difference, amplified by the reference-SST multiplier — not
detector noise**, which 10 × 10 km averaging would suppress. Written into (1) above.
The open consequence is whether that atmospheric term is shared with the AMSR-E
retrieval; if it is, the correlated-error caveat above applies and links this appendix
to §6.6 / Task #14 Experiment 3.
