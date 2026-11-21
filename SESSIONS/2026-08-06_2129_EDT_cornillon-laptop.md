# Session 2026-08-06 21:29 EDT — cornillon-laptop
<!-- session: 64dce2bb-3700-419e-a571-09f3d48ee1ee -->

Lane: analysis — Task #15 (estimate the degree of AMSR-E/MODIS error correlation).
File set: `TASKS.md`, `LOG.md`, `ISSUE_ANALYSES/correlated_uncertainties/`,
`ISSUE_ANALYSES/Matlab/`.

## P1 · 2026-08-06 21:29 EDT · Task #15 — read it and give an opinion before starting

Peter asked me to read Task #15 (Monte Carlo of the bin-so-Var(T)-is-small route to
estimating the AMSR-E/MODIS error correlation, from a ChatGPT exchange) and say what I
think before doing anything.

Read: `TASKS.md` in full (Task #15 plus Task #14's correlated-uncertainty context).

**Analysis produced (no code written, no files changed).** Worked the second-moment
algebra of the manuscript's model and computed the magnitudes:

- In the *difference-only* system the true SST already cancels **pointwise** —
  `Cov(A−B, M−B) = σ_B² + c` exactly, no binning. So binning cannot help there: the
  obstruction is that `c` and `σ_B²` are perfectly confounded, which is a rank
  deficiency, not a T-contamination problem.
- The *variance* equations do identify `c`: with `Cov(T, ε_i) = 0` and a clean buoy,
  **`c = Cov(X_A, X_M − X_B)`** exactly, over the whole dataset. Sampling sd at
  N = 2,892,670, iid: **0.00143 °C²**, against `c ≤ σ̂_B² = 0.0590 °C²`
  (`c = 0.0365` if σ_buoy is truly 0.15). SNR ~25.
- What kills it is **sensitivity (slope) mismatch**, amplified by σ_T² = 44.9 °C². A
  β mismatch of 1×10⁻³ leaks 0.045 °C² — larger than `c`. 1×10⁻² leaks 0.449.
- **That is what binning is actually for**: within a bin the leakage is δ·Var(T|bin),
  not δ·σ_T². At Var(T|bin) = 0.09 °C² a δ = 10⁻² mismatch leaks 9×10⁻⁴ °C². Buys a
  factor σ_T²/v ≈ 500.
- **ChatGPT's catch is exactly right and quantitatively fatal for the obvious bins.**
  Binning on X_B leaves `Var(T | X_B) = σ_B²σ_T²/(σ_B²+σ_T²) = 0.0589 °C²`, so the
  estimator returns `c + σ_B² = σ̂_B²` — precisely the number the three-way inversion
  already gives. Binning on a measurement collapses back to what we have.
- Therefore bins must come from **space–time locality**, not from any measured SST.
  Open practical question, answerable only from the real matchups: how many matchups
  fall in a box small enough that std(T) < ~0.3 °C.

Proposed a four-panel Monte Carlo design and asked which of two versions to build
(the as-specified one, or one extended with the β-mismatch term). See the response's
`ASK` block.

## P2 · 2026-08-06 21:44 EDT · "I assume that you have written all this someplace"

Partly true and not good enough: P1 above and the `LOG.md` line carried the findings and
the numbers, but the *derivation* existed only in the response — precisely the failure
the working rules warn about. Wrote it down properly:

- **New** `ISSUE_ANALYSES/correlated_uncertainties/NOTES_estimating_correlation.md` —
  the full argument in seven sections: notation, why T already cancels, the variance
  route `c = Cov(X_A, X_M − X_B)` and its precision, the slope-mismatch amplification
  by σ_T², what binning is really for, the collider floor with its four-line proof, the
  matchups-per-box question, and the proposed four-panel Monte Carlo. Closes with a
  **candidate `D##` held unwritten** and a "Numbers used" block naming every input.
- `ISSUE_ANALYSES/correlated_uncertainties/README.md` — a paragraph under the opening
  saying the folder now also holds Task #15, and why the two share it.
- `TASKS.md` Task #15 — `Notes:`/`Log:` pointers and a four-bullet summary of the
  assessment, plus the pre-MATLAB question about box occupancy. Status stays `todo`;
  no code has been written.

The note is derivation and arithmetic only. Nothing in it has been checked against
`matchups_filtered.parquet`, and the note says so in its own opening.
