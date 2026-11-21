# Estimating the AMSR-E/MODIS error correlation — the algebra before the simulation

Task #15. Written 2026-08-06 21:29 EDT, before any code, in answer to Peter's question
of whether the "bin so that Var(T) is negligible, then correlate the residuals" route
makes sense.

Task #14, in this same folder, asks what a correlation `c = Cov(ε_A, ε_M)` **does** to
the three-way σ. This note asks the complementary question: whether `c` can be
**measured** from the matchups. They share the physics, so they share the folder.

Nothing here is a measurement of the real data. Every number below is either algebra or
an arithmetic evaluation of that algebra at the manuscript's headline σ; the evaluations
were computed, not recalled, and the inputs are named in "Numbers used" at the end.

## Notation

    X_i = α_i + β_i T + ε_i,      i = A (AMSR-E), M (MODIS), B (buoy)

`σ_i² = Var(ε_i)`, `σ_T² = Var(T)`, `c = Cov(ε_A, ε_M)`, and `r = c/(σ_A σ_M)`. The
manuscript sets `β_i = 1` and `c = 0` (D13). Buoy errors are taken uncorrelated with
both satellites throughout — that assumption is *not* relaxed anywhere in this note,
and everything below fails if it is wrong.

## 1. The true SST already cancels exactly, so binning cannot help with it

With `β_i = 1`, T cancels **pointwise** from every pairwise difference — not
approximately, not in the mean, pointwise:

    A − B = ε_A − ε_B,     M − B = ε_M − ε_B

hence, exactly and over the full sample with no binning at all,

    Cov(A−B, M−B) = c + σ_B²                                   (1)

This is not a new estimator. Equation (1) **is** the three-way estimate of the buoy
variance: `σ̂_B² = σ_B² + c`, which is what Task #14's instrument/retrieval
decomposition already records.

So the obstruction to measuring `c` is *not* that the true SST contaminates the
residuals. It is that `c` and `σ_B²` are perfectly confounded: three difference
variances, four unknowns. **That is a rank deficiency, and no amount of binning repairs
a rank deficiency.** Any estimator built only from the three differences returns
`c + σ_B²` however narrow the bins are.

This is the first thing wrong with the premise of the question. Making Var(T) small
solves a problem that is already solved.

## 2. The variance equations *do* identify c

The three differences are only three of the six second moments of `(X_A, X_M, X_B)`.
Using all six, with `β_i = 1` and a clean buoy:

    Cov(A,B) = σ_T²
    Cov(M,B) = σ_T²            ← over-identifying: these two must agree
    Cov(A,M) = σ_T² + c
    Var(A)   = σ_T² + σ_A²
    Var(M)   = σ_T² + σ_M²
    Var(B)   = σ_T² + σ_B²

Six equations, five unknowns. `c` is identified, and by a one-liner:

    c = Cov(A,M) − Cov(A,B) = Cov(X_A, X_M − X_B)               (2)

`Cov(A,B)` and `Cov(M,B)` must agree if the assumptions hold, which makes the
disagreement between them a free diagnostic.

**Precision is not the problem.** The iid sampling sd of (2) is
`sqrt(Var(X_A)·Var(X_M−X_B)/N)`:

    Var(X_A)       = σ_T² + σ_A²  = 44.89 + 0.14 = 45.03 °C²
    Var(X_M − X_B) = σ_M² + σ_B²  = 0.0729 + 0.0590 = 0.132 °C²
    N              = 2,892,670
    sd(ĉ)          = 0.00143 °C²

against a physical ceiling of `c ≤ σ̂_B² = 0.0590 °C²` (Task #14: `σ_B² ≥ 0` forces it),
or `c = 0.0365 °C²` if drifter accuracy is really 0.15 °C. That is an SNR of 25–40.
Autocorrelation between matchups inflates the sd, but not by a factor of 25.

## 3. What actually defeats it: sensitivity mismatch amplified by σ_T²

Equation (2) assumed `β_i = 1`. Restore the slopes:

    Cov(X_A, X_M − X_B) = β_A(β_M − β_B)·σ_T² + c               (3)

with `σ_T² = 44.89 °C²` multiplying the mismatch. Writing `δ = β_M − β_B` and
`β_A ≈ 1`, the leakage term `δ·σ_T²` is:

| δ | leakage, °C² | vs c ≈ 0.037 °C² |
|---|---|---|
| 1×10⁻⁴ | 0.0045 | 12 % |
| 1×10⁻³ | 0.0449 | 120 % |
| 1×10⁻² | 0.449 | 1200 % |
| 5×10⁻² | 2.244 | 6100 % |

A retrieval slope that differs from the buoy's by one part in a thousand already swamps
`c`. Slope mismatches of 10⁻² are ordinary when a satellite SST is regressed against
drifters. **Equation (2) is unusable on the global sample.**

## 4. This is what binning is for — a better justification than the one in the question

Inside a bin, (3) becomes `δ·Var(T|bin) + c`. The leakage scales with the *within-bin*
true variance, not with σ_T², so binning buys a factor `σ_T²/v`:

    v = Var(T|bin) = 0.09 °C²  (std 0.3 °C):   factor 500
    δ = 1×10⁻²  →  leakage 9×10⁻⁴ °C²  =  2.5 % of c

**The binning is not there to make the errors visible; it is there to suppress the
slope-mismatch leakage.** Neither Peter's question nor ChatGPT's answer identifies this,
and it changes the design requirement:

- the requirement in the question was `Var(T|bin) ≪ min σ_i²`, i.e. std(T|bin) ≪ 0.24 °C
- the requirement that actually binds is `δ·Var(T|bin) ≪ c`, i.e. std(T|bin) ≲ 0.3–0.5 °C
  for δ ~ 10⁻², tightening to ~0.25 °C for δ ~ 5×10⁻²

Looser than assumed, but set by a quantity (δ) nobody has measured here. Pinning down
that trade is the one thing a Monte Carlo genuinely adds.

## 5. ChatGPT's catch is correct, and quantitatively fatal for the obvious bins

The warning — "the bins have to be defined by the unknown true SST, not by one of the
measurements" — is right, and the size of the violation is computable. Bin tightly on
buoy SST; the residual true variance inside a bin is

    Var(T | X_B) = σ_B²σ_T²/(σ_B² + σ_T²) = 0.0589 °C²          (4)

which is `σ_B²` to three figures, because `σ_T² ≫ σ_B²`. Feed that through (3) with
δ = 0 and the estimator returns

    ĉ = c + σ_B² = σ̂_B²

**— bit for bit the number the three-way inversion already gives** (equation 1).
Binning on the buoy is a long way round to a quantity we have. Binning on MODIS is
worse: the floor is `σ_M² = 0.073 °C²`.

The general statement: **the bias floor equals the error variance of whatever variable
the bins are cut on**, and for every variable available here that floor is the same
order as, or larger than, `c` itself.

The external-analysis-field escape ChatGPT offers is worse here, not better. OISST, CMC
and the rest assimilate AMSR-E and MODIS, so their errors correlate with both — that
puts a term of unknown sign directly into the estimate of `c`.

**What is left is space–time locality**: bins cut on where and when the matchup happened,
which is independent of all three error terms. There is no floor; `v` is real ocean
variability and shrinks with the box.

## 6. The question the Monte Carlo cannot answer

How many matchups fall in a box small enough that std(T) < 0.3 °C? Demeaning needs at
least two per bin and the within-bin covariance is worthless at two. Drifters give one
matchup per overpass at one place; tropical moorings repeat, but they are a minority of
the record and they sit in the least variable water. **If most boxes hold one matchup,
the approach is unavailable in this dataset regardless of what a simulation says.**
This is a query against `matchups_filtered.parquet`, and it should come before any
MATLAB.

## 7. Proposed Monte Carlo — not yet approved

Four panels, MATLAB, generator and plotter flat in `../Matlab/` (D22), figure written to
this folder. True `r` swept 0 → 0.67, which is Task #14's physical ceiling from the
instrument/retrieval dilution argument, not 0 → 1.

| Panel | Sweep | What it establishes |
|-------|-------|---------------------|
| a | ĉ vs Var(T\|bin), bins cut on true T | control: bias floor is zero, recovery exact |
| b | ĉ vs Var(T\|bin), bins cut on X_B and on X_M | the collider bias of §5, to scale: flat at c + σ_B², c + σ_M² |
| c | ĉ vs δ at three bin widths | the σ_T²-vs-v amplification of §3–§4 — the binding design constraint |
| d | ĉ vs matchups-per-bin at fixed v | variance cost of demeaning few points per bin — §6's problem, simulated |

Panels a and b are the experiment as Task #15 specifies it, and they reproduce results
this note already derives in closed form. Panel c is the one that is not known in
advance.

## Candidate decision, held

**Not yet written to `DECISIONS.md`.** The statement that would be recorded is: *the
residual-correlation-after-binning route cannot estimate `c` when the bins are cut on
any of the three measurements, because the bias floor equals the binning variable's own
error variance; only space–time bins avoid it, and only the slope-mismatch term makes
binning worth doing at all.* It is derivation plus arithmetic at this point, not a
measurement. It becomes a `D##` when either the Monte Carlo confirms it or the §6 query
shows the approach is unavailable — Peter's call which.

## Numbers used

All from the manuscript headline and Task #14, none re-derived here:

    σ_AMSR-E = 0.3737 °C     σ_MODIS = 0.2701 °C     σ_buoy = 0.2429 °C
    σ_T      = 6.70 °C       (sd of the real buoy SSTs, measured in Task #14)
    N        = 2,892,670     (matchups_filtered.parquet)
