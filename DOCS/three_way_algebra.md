# The three-way algebra — why the σ move against each other, and what the covariance does

**The two structural facts that explain most of what the analyses in this project turn
up, collected in one place.** Section 1 is why the three recovered σ are not independent
and why one falls when another rises. Section 2 is the AMSR-E–MODIS error covariance
`Cov(ε_A, ε_{M_A})`: what it does to each σ, what it cannot do, and what is and is not measurable
about it. Section 3 adds the other MODIS scales — the 1 km pixel and the 10 km L2eqa cell
— and shows where each scale's mismatch lands.

**Notation rewritten 2026-10-01** (session `48e37de8`, Task #40). The earlier version wrote
A = T + a, M = T + m, B = T + b with one *T* for all three, which hid the fact that each
instrument samples a different true SST. Every equation below now says which one.

**Covariances written in full, 2026-10-05.** The shorthands `c_{x,y}` for Cov(`ε_x`, `ε_y`),
`c_δ` for the scale-band covariance and `ĉ` for its estimate have been replaced by the
covariances they stood for. The mismatch variances `s_{x,y}²` have likewise been written as
Var(`δ_{x,y}`). Nothing else changed.

## The model

Each measured SST is the true SST **as that source samples it**, plus that source's error:

```
T̃_x = T_x + ε_x
```

- `T̃_x` — the **measured** SST from source *x*;
- `T_x` — the **true** SST averaged over what *x* samples, with *x*'s own spatial weighting
  (a point for the buoy, a 1 km pixel, a 10 km cell, the ~50 km AMSR-E footprint);
- `ε_x` — the **error** of source *x*: retrieval, calibration, cloud contamination, noise.

The sources, *x*:

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 14%;">
<col style="width: 86%;">
</colgroup>
<thead>
<tr><th align="left"><em>x</em></th><th align="left">Source, and the variable it is in the matchup files</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">A</code></td><td>AMSR-E (RSS v7) on the L2eqa grid, <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_amsre_sst</code>; samples the ~56 × 74 km AMSR-E footprint</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code></td><td>MODIS averaged to the 10 km L2eqa cell and then convolved with the AMSR-E footprint, <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_conv_modis_sst</code>, cool-skin corrected — <strong>the manuscript's MODIS</strong>; scale ~50 km</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_10</code></td><td>the same 10 km L2eqa cell average without the convolution, <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_sst</code>; scale ~10 km</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code></td><td>the single ~1 km MODIS pixel nearest the buoy on the modified original swath grid, <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_center</code>, cool-skin corrected; median 0.61 km from the buoy</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">B</code></td><td>buoy (iQuam v2.10, drifting and tropical moored); a point</td></tr>
</tbody>
</table>

**`T_A` = `T_{M_A}` in principle**, because the convolution is designed to reproduce the
AMSR-E footprint. This document takes it as exact. Any departure would be a mismatch
`δ_{M_A,A}` behaving like `δ_{M_1,A}` in §3.3 — landing on `σ̂_A` — and it is not
estimated here.

**Every other pair of sources samples a different true SST**, and the difference is
carried explicitly as a **mismatch**:

```
δ_{x,y} = T_x − T_y
```

A mismatch belongs to the ocean alone: it would be the same for perfect instruments.
**Errors and mismatches must not be confused** — `ε_x` is a property of an instrument,
`δ_{x,y}` of the SST field between two scales.

**Assumptions** used throughout, all standard and all stated rather than tested:

1. every error `ε_x` is uncorrelated with every true SST `T_y` and every mismatch `δ_{x,y}`;
2. the buoy error `ε_B` is uncorrelated with every satellite error;
3. the only error covariances kept are AMSR-E/MODIS ones — `Cov(ε_A, ε_{M_A})`, `Cov(ε_A, ε_{M_1})`,
   `Cov(ε_A, ε_{M_10})`;
4. (§2.5 only) the mismatch `δ_{B,A}` is uncorrelated with the footprint SST `T_A`;
5. (§1.1, end of Step 5 only) `Cov(ε_A, ε_{M_A})` = 0 — the standard triple-collocation
   assumption that the AMSR-E and MODIS errors are uncorrelated. §1.1 carries
   `Cov(ε_A, ε_{M_A})` up to that point, and §1.2 onward keeps it and shows what it does.

## Terms used in this document

Every symbol, in one place.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 24%;">
<col style="width: 76%;">
</colgroup>
<thead>
<tr><th align="left">Term</th><th align="left">Meaning</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td colspan="2"><strong>Measured and true SST</strong></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_x</code></td><td>the SST measured by source <em>x</em> (table above)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">T_x</code></td><td>the true SST over what source <em>x</em> samples. <code style="background:transparent; padding:0; border:none; border-radius:0;">T_A</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">T_{M_A}</code></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Var(T_A)</code></td><td>the variance of the true SST across the matchups (≈ 45 °C²); cancels from every difference</td></tr>
<tr style="background:transparent;"><td colspan="2"><strong>Errors</strong> — belong to an instrument and its retrieval</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">ε_x</code></td><td>the error of source <em>x</em>: <code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_x</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">T_x</code>. <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_{M_1}</code> carries the full single-pixel noise; <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_{M_A}</code> has most of it averaged away</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_x²</code></td><td>Var(<code style="background:transparent; padding:0; border:none; border-radius:0;">ε_x</code>): the true error variance the inversion is trying to estimate (no hat)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_x, ε_y)</code></td><td>the covariance of two sources' errors. The ones that matter are AMSR-E with each MODIS: <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_10})</code> and <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_1})</code>; every one involving <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_B</code> is zero by assumption 2</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">r_{x,y}</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_x, ε_y)</code> / (<code style="background:transparent; padding:0; border:none; border-radius:0;">σ_x</code> <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_y</code>): the corresponding error correlation</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">v</code></td><td>(§2.2 only) the variance of an extra, uncorrelated error component added to one instrument</td></tr>
<tr style="background:transparent;"><td colspan="2"><strong>Mismatches</strong> — differences in the <em>true</em> SST; no instrument error in them</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{x,y}</code></td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">T_x</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">T_y</code>. The three used: <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{B,A}</code> (point vs ~50 km), <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{B,M_1}</code> (point vs 1 km, sub-kilometre structure) and <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{M_1,A}</code> (1 km vs ~50 km, structure between 1 and 50 km). <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{B,A}</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{B,M_1}</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{M_1,A}</code></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{x,y})</code></td><td>the mismatch variance between the two scales</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(δ_{B,M_1}, δ_{M_1,A})</code></td><td>the covariance of the two scale bands. Small if they are well separated, but not zero: a pixel or footprint average is not a sharp spectral filter</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_x, δ_{y,z})</code></td><td>an error–mismatch covariance. Written out in the expansions and then set to zero by assumption 1</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Ĉov(ε_A, ε_{M_A})</code></td><td>(§2.5 only) the covariance-matrix <em>estimate</em> of <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code>; the hat on Cov means an estimate, as it does on <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂</code></td></tr>
<tr style="background:transparent;"><td colspan="2"><strong>What is measured, and what the inversion returns</strong></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">⟨ … ⟩</code></td><td>the mean over the N matchups, (1/N) Σ_i. A product such as <code style="background:transparent; padding:0; border:none; border-radius:0;">⟨T̃_A T̃_{M_A}⟩</code> pairs the two values <em>from the same matchup</em> — never every <code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_A</code> with every <code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_{M_A}</code>. In §1.2 the series are mean-removed first, so <code style="background:transparent; padding:0; border:none; border-radius:0;">⟨(T̃_A − T̃_{M_A})²⟩</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">V_{A,M_A}</code></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">V_{x,y}</code></td><td>Var(<code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_x</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_y</code>), normalised by 1/N (the population variance, so that it pairs exactly with ⟨ … ⟩). In any one configuration, the three V are the only numbers measured</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_x²</code></td><td>what the three-way inversion returns for source <em>x</em> (the hat). Equals <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_x²</code> only when every assumption holds and no mismatch lands on <em>x</em>; §2 and §3 say what else lands in it</td></tr>
</tbody>
</table>

---

# 1. The three σ are one measurement, not three

§1 and §2 work in the manuscript's configuration, **(A, `M_A`, B)**. Because
`T_A` = `T_{M_A}`, it has exactly one mismatch, `δ_{B,A}`, between the buoy's point and the
footprint.

## 1.1 From the three measured variances to the three σ̂

Only three numbers are ever measured: the variances of the three pairwise differences.

```
V_{A,M_A} = Var(T̃_A − T̃_{M_A})
V_{A,B}   = Var(T̃_A − T̃_B)
V_{M_A,B} = Var(T̃_{M_A} − T̃_B)
```

The rest of this subsection derives the three-way solution from them in five steps:
write each difference in terms of the model, expand its variance, apply assumptions 1 and 2,
combine them, and define the estimator — applying assumption 5 only at the very end.

### The variance rule used in every expansion

The variance of a sum of terms is the sum of their variances plus twice the covariance of
**every pair**, each covariance carrying the product of the two terms' signs. For two and
three terms:

```
Var(x − y)     = Var(x) + Var(y) − 2·Cov(x,y)

Var(x − y − z) = Var(x) + Var(y) + Var(z) − 2·Cov(x,y) − 2·Cov(x,z) + 2·Cov(y,z)
```

x and −y give −; −y and −z give +. Every covariance is written out below and then set to
zero only where an assumption says so.

### Step 1 — each difference in terms of the model

Substitute `T̃_x` = `T_x` + `ε_x`, with `T_{M_A}` = `T_A` and `T_B` = `T_A` + `δ_{B,A}`:

```
T̃_A     − T̃_{M_A} = (T_A + ε_A)     − (T_A + ε_{M_A})          = ε_A − ε_{M_A}
T̃_A     − T̃_B     = (T_A + ε_A)     − (T_A + δ_{B,A} + ε_B)    = ε_A − ε_B − δ_{B,A}
T̃_{M_A} − T̃_B     = (T_A + ε_{M_A}) − (T_A + δ_{B,A} + ε_B)    = ε_{M_A} − ε_B − δ_{B,A}
```

**The footprint SST `T_A` cancels from all three**, which is why the method never needs
the true SST. The buoy's mismatch `δ_{B,A}` does **not** cancel: it is in both differences
that contain the buoy.

### Step 2 — expand each variance, every term written out

With `σ_x²` = Var(`ε_x`):

```
V_{A,M_A} = Var(ε_A − ε_{M_A})
          = σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})
```

```
V_{A,B} = Var(ε_A − ε_B − δ_{B,A})
        = σ_A² + σ_B² + Var(δ_{B,A}) − 2 Cov(ε_A, ε_B) − 2 Cov(ε_A, δ_{B,A}) + 2 Cov(ε_B, δ_{B,A})
```

```
V_{M_A,B} = Var(ε_{M_A} − ε_B − δ_{B,A})
          = σ_{M_A}² + σ_B² + Var(δ_{B,A}) − 2 Cov(ε_{M_A}, ε_B) − 2 Cov(ε_{M_A}, δ_{B,A}) + 2 Cov(ε_B, δ_{B,A})
```

### Step 3 — apply assumptions 1 and 2

- **Assumption 1** (errors uncorrelated with mismatches) sets
  Cov(`ε_A`, `δ_{B,A}`), Cov(`ε_{M_A}`, `δ_{B,A}`) and Cov(`ε_B`, `δ_{B,A}`) to 0.
- **Assumption 2** (buoy error uncorrelated with satellite errors) sets `Cov(ε_A, ε_B)` and
  `Cov(ε_{M_A}, ε_B)` to 0.

Assumption 5 is **not** applied yet. What is left:

```
V_{A,M_A} = σ_A²     + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})      <-- the only one Cov(ε_A, ε_{M_A}) enters
V_{A,B}   = σ_A²     + σ_B²     + Var(δ_{B,A})
V_{M_A,B} = σ_{M_A}² + σ_B²     + Var(δ_{B,A})
```

**Three equations, five unknowns** (`σ_A²`, `σ_{M_A}²`, `σ_B²`, `Var(δ_{B,A})`, `Cov(ε_A, ε_{M_A})`),
and it cannot be solved as it stands. Standard triple collocation closes it with two more
steps, and it is important to see that they are different in kind:

- **`σ_B²` and `Var(δ_{B,A})` are treated as one unknown.** This is not an assumption: they
  appear only as the sum `σ_B²` + `Var(δ_{B,A})`, in both equations that contain either, so
  no combination of the three V can ever separate them. The method recovers the sum.
- **Assumption 5 — `Cov(ε_A, ε_{M_A})` = 0.** An assumption about the instruments, and the one
  most likely to be wrong (D13). It is applied only at the end of Step 5, so that Steps 4
  and 5 show where `Cov(ε_A, ε_{M_A})` goes.

The first leaves three equations in four unknowns:

```
V_{A,M_A} = σ_A²     + σ_{M_A}²                       − 2 Cov(ε_A, ε_{M_A})
V_{A,B}   = σ_A²                + (σ_B² + Var(δ_{B,A}))
V_{M_A,B} =            σ_{M_A}² + (σ_B² + Var(δ_{B,A}))
```

### Step 4 — combine, carrying `Cov(ε_A, ε_{M_A})`

Each σ² is isolated by adding the two equations that contain it and subtracting the one
that does not. `Cov(ε_A, ε_{M_A})` does not cancel in any of the three, so each combination
returns its σ² **plus or minus** `Cov(ε_A, ε_{M_A})`. For AMSR-E:

```
V_{A,M_A} + V_{A,B} − V_{M_A,B}
  = (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) + (σ_A² + σ_B² + Var(δ_{B,A})) − (σ_{M_A}² + σ_B² + Var(δ_{B,A}))

       σ_A²              : +1 +1        =  2σ_A²
       σ_{M_A}²          : +1    −1     =  0
       σ_B²              :    +1 −1     =  0
       Var(δ_{B,A})      :    +1 −1     =  0
       Cov(ε_A, ε_{M_A}) : −2           = −2 Cov(ε_A, ε_{M_A})

  = 2 σ_A² − 2 Cov(ε_A, ε_{M_A})

  ⇒  σ_A² − Cov(ε_A, ε_{M_A}) = ½ (V_{A,M_A} + V_{A,B} − V_{M_A,B})
```

For MODIS:

```
V_{A,M_A} + V_{M_A,B} − V_{A,B}
  = (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) + (σ_{M_A}² + σ_B² + Var(δ_{B,A})) − (σ_A² + σ_B² + Var(δ_{B,A}))

       σ_A²              : +1    −1     =  0
       σ_{M_A}²          : +1 +1        =  2σ_{M_A}²
       σ_B²              :    +1 −1     =  0
       Var(δ_{B,A})      :    +1 −1     =  0
       Cov(ε_A, ε_{M_A}) : −2           = −2 Cov(ε_A, ε_{M_A})

  = 2 σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})

  ⇒  σ_{M_A}² − Cov(ε_A, ε_{M_A}) = ½ (V_{A,M_A} + V_{M_A,B} − V_{A,B})
```

For the buoy:

```
V_{A,B} + V_{M_A,B} − V_{A,M_A}
  = (σ_A² + σ_B² + Var(δ_{B,A})) + (σ_{M_A}² + σ_B² + Var(δ_{B,A})) − (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A}))

       σ_A²              : +1    −1     =  0
       σ_{M_A}²          :    +1 −1     =  0
       σ_B²              : +1 +1        =  2σ_B²
       Var(δ_{B,A})      : +1 +1        =  2 Var(δ_{B,A})
       Cov(ε_A, ε_{M_A}) :       +2     = +2 Cov(ε_A, ε_{M_A})     [minus a minus]

  = 2 (σ_B² + Var(δ_{B,A})) + 2 Cov(ε_A, ε_{M_A})

  ⇒  σ_B² + Var(δ_{B,A}) + Cov(ε_A, ε_{M_A}) = ½ (V_{A,B} + V_{M_A,B} − V_{A,M_A})
```

`Cov(ε_A, ε_{M_A})` enters only through `V_{A,M_A}`, with coefficient −2. That term is
added in the two satellite combinations and subtracted in the buoy's, and the ½ turns −2
into −1 and +1.

### Step 5 — the estimator

The three right-hand sides use only measured quantities. **They are taken as the
definition of the three-way estimates**, the hats:

```
σ̂_A²     = ½ (V_{A,M_A} + V_{A,B}   − V_{M_A,B})
σ̂_{M_A}² = ½ (V_{A,M_A} + V_{M_A,B} − V_{A,B})
σ̂_B²     = ½ (V_{A,B}   + V_{M_A,B} − V_{A,M_A})
```

and Step 4 says what each estimates **when assumptions 1 and 2 hold**:

```
σ̂_A²     = σ_A²     − Cov(ε_A, ε_{M_A})
σ̂_{M_A}² = σ_{M_A}² − Cov(ε_A, ε_{M_A})
σ̂_B²     = σ_B²     + Var(δ_{B,A}) + Cov(ε_A, ε_{M_A})
```

**Now apply assumption 5**, `Cov(ε_A, ε_{M_A})` = 0, and these become the standard
triple-collocation result:

```
σ̂_A²     = σ_A²
σ̂_{M_A}² = σ_{M_A}²
σ̂_B²     = σ_B² + Var(δ_{B,A})
```

The hat matters: the definitions are fixed, but what they equal depends on the
assumptions. Assumption 5 changes nothing in the definitions; it only removes the
`Cov(ε_A, ε_{M_A})` term from what they equal. If it fails with `Cov(ε_A, ε_{M_A})` > 0, the
two satellite σ̂² are low by `Cov(ε_A, ε_{M_A})` and the buoy σ̂² high by the same amount —
§2.1 takes this up. **Note the buoy line even when every assumption
holds: `σ̂_B` is the buoy's error *plus* the point-versus-footprint mismatch**, and the
three V cannot tell the two apart.

### Nothing is added by the inversion

Step 5 is an invertible rearrangement of the same three measurements, and it runs the
other way just as cleanly. Add two of the definitions:

```
σ̂_A² + σ̂_{M_A}² = ½ (V_{A,M_A} + V_{A,B} − V_{M_A,B}) + ½ (V_{A,M_A} + V_{M_A,B} − V_{A,B})
                = ½ (2 V_{A,M_A})
                = V_{A,M_A}
```

and likewise for the other two pairs:

```
V_{A,M_A} = σ̂_A²     + σ̂_{M_A}²
V_{A,B}   = σ̂_A²     + σ̂_B²
V_{M_A,B} = σ̂_{M_A}² + σ̂_B²
```

**Those three identities are the source of everything in this section.** Each *pair* of
recovered variances sums to a directly measured quantity. So the three σ̂ are not three
independent estimates: they are three coordinates on the same three-dimensional
measurement, and any constraint on the measurements is a constraint on them. These
identities hold whatever the assumptions — they are algebra on the definitions in Step 5.

**A practical consequence used repeatedly in this project.** Quote a σ triplet and you
have quoted the pairwise sds too, exactly. That is why the comparison documents report
measured pairwise sds beside the σ — where the two disagree, an assumption has failed,
and the disagreement is a free diagnostic rather than a rounding error.

## 1.2 Where ½(`V_{A,M_A}` + `V_{A,B}` − `V_{M_A,B}`) comes from

The formula looks arbitrary. It is not: it is a covariance in disguise, and the
derivation is four lines of algebra with one cancellation and one factorisation.

Take variances as mean-removed second moments and expand:

```
V_{A,M_A} + V_{A,B} − V_{M_A,B}
  =  ⟨ (T̃_A − T̃_{M_A})² ⟩  +  ⟨ (T̃_A − T̃_B)² ⟩  −  ⟨ (T̃_{M_A} − T̃_B)² ⟩

  =  ⟨ T̃_A²     − 2 T̃_A T̃_{M_A} + T̃_{M_A}² ⟩
   + ⟨ T̃_A²     − 2 T̃_A T̃_B     + T̃_B²     ⟩
   − ⟨ T̃_{M_A}² − 2 T̃_{M_A} T̃_B + T̃_B²     ⟩
```

**The `T̃_{M_A}²` and `T̃_B²` terms cancel** — that is the whole trick, and it is why
exactly this combination and no other is taken:

```
  =  ⟨ 2 T̃_A² − 2 T̃_A T̃_{M_A} − 2 T̃_A T̃_B + 2 T̃_{M_A} T̃_B ⟩

  =  2 ⟨ T̃_A² − T̃_A T̃_{M_A} − T̃_A T̃_B + T̃_{M_A} T̃_B ⟩
```

And the bracket **factorises**:

```
T̃_A² − T̃_A T̃_{M_A} − T̃_A T̃_B + T̃_{M_A} T̃_B
   =  T̃_A (T̃_A − T̃_{M_A}) − T̃_B (T̃_A − T̃_{M_A})
   =  (T̃_A − T̃_{M_A}) (T̃_A − T̃_B)
```

so that

```
V_{A,M_A} + V_{A,B} − V_{M_A,B} = 2 ⟨ (T̃_A − T̃_{M_A}) (T̃_A − T̃_B) ⟩
```

and therefore

```
σ̂_A² = ½ (V_{A,M_A} + V_{A,B} − V_{M_A,B}) = Cov(T̃_A − T̃_{M_A}, T̃_A − T̃_B)
```

**Each recovered variance is the covariance of the two differences taken from that
source's point of view.** The other two follow by relabelling:

```
σ̂_A²     = Cov(T̃_A − T̃_{M_A},  T̃_A − T̃_B)
σ̂_{M_A}² = Cov(T̃_{M_A} − T̃_A,  T̃_{M_A} − T̃_B)
σ̂_B²     = Cov(T̃_B − T̃_A,      T̃_B − T̃_{M_A})
```

**What that estimates.** Replace each difference by its components from §1.1 Step 1.
A covariance of two sums expands into the covariance of **every term on the left with
every term on the right**, each carrying the product of the two signs:

```
Cov(x − y,  x − z − w) = Cov(x,x) − Cov(x,z) − Cov(x,w) − Cov(y,x) + Cov(y,z) + Cov(y,w)
```

and Cov(x,x) = Var(x). For AMSR-E, x = `ε_A`, y = `ε_{M_A}`, z = `ε_B`, w = `δ_{B,A}`:

```
σ̂_A² = Cov(ε_A − ε_{M_A},  ε_A − ε_B − δ_{B,A})

     = Cov(ε_A, ε_A)      − Cov(ε_A, ε_B)      − Cov(ε_A, δ_{B,A})
     − Cov(ε_{M_A}, ε_A)  + Cov(ε_{M_A}, ε_B)  + Cov(ε_{M_A}, δ_{B,A})

     = σ_A²               − Cov(ε_A, ε_B)            − Cov(ε_A, δ_{B,A})
     − Cov(ε_A, ε_{M_A})          + Cov(ε_{M_A}, ε_B)          + Cov(ε_{M_A}, δ_{B,A})

       Cov(ε_A, ε_B), Cov(ε_{M_A}, ε_B)                   → 0   (assumption 2)
       Cov(ε_A, δ_{B,A}), Cov(ε_{M_A}, δ_{B,A}) → 0   (assumption 1)

     = σ_A² − Cov(ε_A, ε_{M_A})
```

For the buoy the two differences are taken from the buoy's side, so each is the negative
of its Step 1 form: `T̃_B` − `T̃_A` = `ε_B` + `δ_{B,A}` − `ε_A`, and
`T̃_B` − `T̃_{M_A}` = `ε_B` + `δ_{B,A}` − `ε_{M_A}`. Three terms on each side give nine
covariances:

```
σ̂_B² = Cov(ε_B + δ_{B,A} − ε_A,  ε_B + δ_{B,A} − ε_{M_A})

     = Cov(ε_B, ε_B)        + Cov(ε_B, δ_{B,A})        − Cov(ε_B, ε_{M_A})
     + Cov(δ_{B,A}, ε_B)    + Cov(δ_{B,A}, δ_{B,A})    − Cov(δ_{B,A}, ε_{M_A})
     − Cov(ε_A, ε_B)        − Cov(ε_A, δ_{B,A})        + Cov(ε_A, ε_{M_A})

     = σ_B²                 + Cov(ε_B, δ_{B,A})        − Cov(ε_{M_A}, ε_B)
     + Cov(ε_B, δ_{B,A})    + Var(δ_{B,A})             − Cov(ε_{M_A}, δ_{B,A})
     − Cov(ε_A, ε_B)        − Cov(ε_A, δ_{B,A})        + Cov(ε_A, ε_{M_A})

       Cov(ε_{M_A}, ε_B), Cov(ε_A, ε_B)              → 0   (assumption 2)
       Cov(ε_B, δ_{B,A}) (twice), Cov(ε_{M_A}, δ_{B,A}),
       Cov(ε_A, δ_{B,A})                             → 0   (assumption 1)

     = σ_B² + Var(δ_{B,A}) + Cov(ε_A, ε_{M_A})
```

`σ̂_{M_A}²` follows the AMSR-E pattern with A and `M_A` swapped: `σ_{M_A}²` − `Cov(ε_A, ε_{M_A})`.

**Every cross-term that is set to zero is one of the method's assumptions**, and they are
visible in one line rather than buried in the inversion. Keeping `Cov(ε_A, ε_{M_A})` gives §2.1's
result immediately. And the buoy line shows the point §3 develops: **`σ̂_B²` is not the
buoy's error variance — it carries the whole point-versus-footprint mismatch
`Var(δ_{B,A})` as well**, because `δ_{B,A}` appears in both differences containing the buoy and not in
`T̃_A` − `T̃_{M_A}`.

**Verified numerically** on 2009 (N = 360,990): the textbook form and the covariance form
agree to 4 × 10⁻¹⁶ for all three sources.

### One caveat on writing it with sums rather than variances

Written as Σ(`T̃_x` − `T̃_y`)²/N rather than as a variance, the expansion above still goes
through algebraically, but the quantity it produces is not the same:

```
Σ (T̃_x − T̃_y)² / N  =  V_{x,y}  +  [ (1/N) Σ (T̃_x − T̃_y) ]²
mean of the square    =  variance +  square of the mean (the bias²)
```

The last term is the mean difference — the bias between the two sources — squared; it is
not the mean of the squared difference, which is the left-hand side. The identity is exact
with `V_{x,y}` normalised by 1/N; with 1/(N−1) the two sides differ by a factor N/(N−1),
negligible at these N. So the sum-of-squares version carries the **squared biases** as well. On 2009 the three
differences have means +0.0389, +0.0163 and −0.0226 °C, and the sum form gives
½(…) = 0.12813 against the variance form's 0.12750 — a gap of 0.00064, which is exactly
⟨`T̃_A` − `T̃_{M_A}`⟩ × ⟨`T̃_A` − `T̃_B`⟩ = 0.0389 × 0.0163. Small here, but it is why the
manuscript's §6.3 works with variances: **the mean removal is what makes the recovered σ
independent of any constant offset between the three instruments.**

## 1.3 Each pairwise variance pushes two σ up and one down

Differentiate the three definitions of §1.1 Step 5. Every derivative is ±½, with no
exceptions:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 34%;"><col style="width: 22%;"><col style="width: 22%;"><col style="width: 22%;"></colgroup>
<thead>
<tr><th align="left">if this rises…</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_{M_A}²</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code></th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">V_{A,M_A}</code></td><td align="right">+½</td><td align="right">+½</td><td align="right"><strong>−½</strong></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">V_{A,B}</code></td><td align="right">+½</td><td align="right"><strong>−½</strong></td><td align="right">+½</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">V_{M_A,B}</code></td><td align="right"><strong>−½</strong></td><td align="right">+½</td><td align="right">+½</td></tr>
</tbody>
</table>

**Read the rule off the table: each pairwise variance raises the σ² of the two sources
that form it and lowers the third by the same amount.** Two sources disagreeing more with each other
makes both of them look worse and the source not involved look *better* — because the
third source's σ² is inferred as what is left over after the other two are accounted
for. The rule holds for any triplet, not only (A, `M_A`, B).

**The rule is mechanical; whether it misleads depends on how many pair variances a term
enters.** An instrument's own uncorrelated error enters *two* of them — a larger `σ_A`
raises both `V_{A,M_A}` and `V_{A,B}` — and applying the table to each gives `σ̂_A²` +½ +½,
`σ̂_{M_A}²` +½ −½, `σ̂_B²` −½ +½: the two "lowers the third" effects cancel and the whole
change lands correctly on A (§2.2). Only a term confined to **one** pair variance shows
the two-up-one-down pattern in full and is misattributed. In (A, `M_A`, B), under
assumptions 1 and 2, the only such term is `Cov(ε_A, ε_{M_A})`, which is in `V_{A,M_A}`
alone; in other configurations there are others, such as `Cov(δ_{B,M_1}, δ_{M_1,A})`, in
`V_{A,B}` alone (§3.3).

That is the single most useful fact in this document. **It is not a subtlety of the
method; it is the method.** With three sources and three measurements there is no spare
information, so any variance that appears somewhere has to be taken from somewhere else.

## 1.4 Where this has actually bitten

**The 1 km MODIS analysis.** Replacing `T̃_{M_A}` with `T̃_{M_1}`, the single 1 km pixel
nearest the buoy, gives over ten years:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 20%;"><col style="width: 20%;"><col style="width: 20%;"><col style="width: 20%;"><col style="width: 20%;"></colgroup>
<thead>
<tr><th align="left">MODIS</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_M</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B</code></th><th align="right">sd(<code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_A − T̃_M</code>)</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_A</code>, ~50 km</td><td align="right">0.3617</td><td align="right">0.2641</td><td align="right">0.2226</td><td align="right">0.4479</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code>, 1 km</td><td align="right">0.3860</td><td align="right">0.3061</td><td align="right"><strong>0.1773</strong></td><td align="right"><strong>0.4926</strong></td></tr>
</tbody>
</table>

(`M` in the headers is whichever MODIS value the row uses.)

`σ̂_B` falls by 20 %, which reads as the buoys suddenly being better. **They are not.**
The change is almost all in the AMSR-E–MODIS pair: AMSR-E at ~50 km and MODIS at 1 km
disagree more than AMSR-E and MODIS at the same scale do. By the table in §1.3 that
raises `σ̂_A²` and `σ̂_M²` and lowers `σ̂_B²`, which is exactly what happened. Checking the
pairwise sds confirms it — **sd(`T̃_M` − `T̃_B`) got slightly *worse*, 0.3453 → 0.3537** —
so nothing about the buoy comparison improved.

**What did change is which mismatch `σ̂_B²` carries.** The buoy is the same in both rows,
but with `M_A` it carries the point-versus-footprint mismatch `Var(δ_{B,A})`, and with `M_1`
only the point-versus-pixel mismatch `Var(δ_{B,M_1})`; the rest has moved to `σ̂_A²`. §3 works
this through term by term.

**The two-MODIS triplet.** Put `T̃_{M_A}` and `T̃_{M_1}` in one triplet with the buoy and
sd(`T̃_{M_A}` − `T̃_{M_1}`) collapses to 0.2110 °C, because the two share most of their
error. By the same rule `σ̂_B` is pushed *up*, to 0.3161 against 0.2226 — 42 % high — and
both MODIS σ are pushed down, to 0.139 and 0.159. Same arithmetic, opposite direction.

**The cloud-edge index.** `σ̂_{M_A}` rises from 0.270 to 0.373 across the 3×3 invalid-cell
bins. `σ̂_B` rises too, 0.243 → 0.280, and the manuscript reads that as representativeness
— a larger `Var(δ_{B,A})` — rather than buoy error. §1.3 says why both can rise together: the
cloud-edge bins raise `V_{A,M_A}` *and* `V_{M_A,B}`, and `V_{M_A,B}` raises `σ̂_{M_A}²` and
`σ̂_B²` together.

## 1.5 `σ̂_B` is the fragile one, and arithmetic says so

`σ̂_B²` is a small difference of large numbers. Over ten years:

```
V_{A,M_A} = 0.2006
V_{A,B}   = 0.1804
V_{M_A,B} = 0.1192

   →   σ̂_B² = 0.0495
```

— about a quarter of `V_{A,M_A}`, the largest term it is assembled from. Relative
sensitivities to a change in `V_{A,M_A}` follow directly:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 46%;"><col style="width: 27%;"><col style="width: 27%;"></colgroup>
<thead>
<tr><th align="left">a 1 % rise in <code style="background:transparent; padding:0; border:none; border-radius:0;">V_{A,M_A}</code> changes…</th><th align="right">the variance by</th><th align="right">the σ by</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code></td><td align="right">+0.77 %</td><td align="right">+0.38 %</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_{M_A}²</code></td><td align="right">+1.44 %</td><td align="right">+0.72 %</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code></td><td align="right"><strong>−2.03 %</strong></td><td align="right"><strong>−1.01 %</strong></td></tr>
</tbody>
</table>

**`σ̂_B` is about 2.6 times as sensitive as `σ̂_A` to the same perturbation**, and it is the
only one that moves in the opposite direction. That is why it is the number that swings
most between estimators in the manuscript's Table 2 (0.243, 0.235, 0.169), why it moves
most between latitude bands, and why it should be the last of the three to be read as an
instrument property — on top of the fact (§1.2) that it contains `Var(δ_{B,A})`.

---

# 2. The covariance term `Cov(ε_A, ε_{M_A})`

## 2.1 What it is and what it does

Triple collocation assumes the three errors are mutually uncorrelated. For two radiometers
on the same platform looking through the same atmosphere that is the assumption most
likely to fail. Write

```
Cov(ε_A, ε_{M_A})                                the AMSR-E/MODIS error covariance
r_{A,M_A} = Cov(ε_A, ε_{M_A}) / (σ_A σ_{M_A})    the corresponding correlation
```

and keep assumptions 1 and 2 but **drop assumption 5**. The three variances are then
§1.1's Step 3, where `Cov(ε_A, ε_{M_A})` is carried rather than set to zero:

```
V_{A,M_A} = σ_A²     + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})      <-- the only one Cov(ε_A, ε_{M_A}) enters
V_{A,B}   = σ_A²     + σ_B²     + Var(δ_{B,A})
V_{M_A,B} = σ_{M_A}² + σ_B²     + Var(δ_{B,A})
```

Substitute these into the estimator definitions of §1.1 Step 5 and collect terms — §1.1
Step 4 again, repeated here so that §2 can be read on its own:

```
σ̂_A² = ½ (V_{A,M_A} + V_{A,B} − V_{M_A,B})
     = ½ [ (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) + (σ_A² + σ_B² + Var(δ_{B,A})) − (σ_{M_A}² + σ_B² + Var(δ_{B,A})) ]

       σ_A²              : +1 +1        =  2σ_A²
       σ_{M_A}²          : +1    −1     =  0
       σ_B²              :    +1 −1     =  0
       Var(δ_{B,A})      :    +1 −1     =  0
       Cov(ε_A, ε_{M_A}) : −2           = −2 Cov(ε_A, ε_{M_A})

     = σ_A² − Cov(ε_A, ε_{M_A})
```

```
σ̂_{M_A}² = ½ (V_{A,M_A} + V_{M_A,B} − V_{A,B})
         = ½ [ (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) + (σ_{M_A}² + σ_B² + Var(δ_{B,A})) − (σ_A² + σ_B² + Var(δ_{B,A})) ]

       σ_A²              : +1    −1     =  0
       σ_{M_A}²          : +1 +1        =  2σ_{M_A}²
       σ_B²              :    +1 −1     =  0
       Var(δ_{B,A})      :    +1 −1     =  0
       Cov(ε_A, ε_{M_A}) : −2           = −2 Cov(ε_A, ε_{M_A})

         = σ_{M_A}² − Cov(ε_A, ε_{M_A})
```

```
σ̂_B² = ½ (V_{A,B} + V_{M_A,B} − V_{A,M_A})
     = ½ [ (σ_A² + σ_B² + Var(δ_{B,A})) + (σ_{M_A}² + σ_B² + Var(δ_{B,A})) − (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) ]

       σ_A²              : +1    −1     =  0
       σ_{M_A}²          :    +1 −1     =  0
       σ_B²              : +1 +1        =  2σ_B²
       Var(δ_{B,A})      : +1 +1        =  2 Var(δ_{B,A})
       Cov(ε_A, ε_{M_A}) :       +2     = +2 Cov(ε_A, ε_{M_A})     [minus a minus]

     = σ_B² + Var(δ_{B,A}) + Cov(ε_A, ε_{M_A})
```

These are the three results the project leans on constantly:

```
σ̂_A²     = σ_A²     − Cov(ε_A, ε_{M_A})
σ̂_{M_A}² = σ_{M_A}² − Cov(ε_A, ε_{M_A})
σ̂_B²     = σ_B²     + Var(δ_{B,A}) + Cov(ε_A, ε_{M_A})
```

**Both satellite variances are biased low by `Cov(ε_A, ε_{M_A})` and the buoy variance high by it
— the same amount, in variance units.** This is D13, and it is why the manuscript reports
the satellite σ as **lower bounds** and the buoy σ as an **upper bound**. The buoy's bound
is looser still by `Var(δ_{B,A})`, which is always ≥ 0.

Note the mechanism in §1.3 terms: positive `Cov(ε_A, ε_{M_A})` makes `T̃_A` and `T̃_{M_A}` agree
*better* than their errors warrant, so `V_{A,M_A}` is deflated, so `σ̂_A²` and `σ̂_{M_A}²` are
deflated and `σ̂_B²` inflated.

## 2.2 An uncorrelated problem in one instrument stays there

This is the other half, and it is the part most easily got wrong. Give AMSR-E an extra
error component `η`, with Var(`η`) = *v*, uncorrelated with every other error and
mismatch. AMSR-E's error becomes `ε_A` + `η`, so the two differences containing A each gain
an `η` and the third does not:

```
T̃_A     − T̃_{M_A} = ε_A + η − ε_{M_A}
T̃_A     − T̃_B     = ε_A + η − ε_B − δ_{B,A}
T̃_{M_A} − T̃_B     = ε_{M_A} − ε_B − δ_{B,A}          (no η)
```

By the variance rule of §1.1, `η` adds Var(`η`) = *v* to each variance it appears in, plus
twice its covariance with each other term — all zero by construction:

```
V_{A,M_A} → V_{A,M_A} + v
V_{A,B}   → V_{A,B}   + v
V_{M_A,B} → V_{M_A,B}
```

Substitute into the three estimator definitions of §1.1 Step 5:

```
σ̂_A²     → ½ [ (V_{A,M_A} + v) + (V_{A,B} + v) − V_{M_A,B} ]   =  σ̂_A² + v
σ̂_{M_A}² → ½ [ (V_{A,M_A} + v) + V_{M_A,B} − (V_{A,B} + v) ]   =  σ̂_{M_A}²   (the two v cancel)
σ̂_B²     → ½ [ (V_{A,B} + v) + V_{M_A,B} − (V_{A,M_A} + v) ]   =  σ̂_B²       (the two v cancel)
```

**All of it lands on AMSR-E.** A noisier AMSR-E — at high latitude, in daylight, in rain —
does *not* contaminate `σ̂_{M_A}` or `σ̂_B`. That insensitivity is the entire reason the
method is worth using, and it means **`Cov(ε_A, ε_{M_A})` is the only channel by which an
instrument problem in one source can move another's σ.** (A mismatch is not an instrument
problem; §3 shows how mismatches move between σ.)

## 2.3 The ceiling on `Cov(ε_A, ε_{M_A})`, and the bracket it gives

Neither `σ_B²` nor `Var(δ_{B,A})` can be negative, so §2.1's buoy line gives immediately

```
Cov(ε_A, ε_{M_A})  =  σ̂_B² − σ_B² − Var(δ_{B,A})  ≤  σ̂_B²
```

The bound needs nothing about the buoy or the mismatch. A larger covariance would
require a buoy of negative variance and is excluded by the data themselves. That converts
each lower bound into a bracket:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 28%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;"><col style="width: 18%;"></colgroup>
<thead>
<tr><th align="left">population</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> ≤</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_{M_A}</code></th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">r_{A,M_A}</code> ≤</th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>whole record</td><td align="right">0.0587 °C²</td><td align="right">[0.369, 0.441]</td><td align="right">[0.270, 0.363]</td><td align="right">0.367</td></tr>
<tr style="background:transparent;"><td>&lt; 15°, night</td><td align="right">0.0218 °C²</td><td align="right">[0.284, 0.320]</td><td align="right">[0.315, 0.348]</td><td align="right">0.196</td></tr>
</tbody>
</table>

**The bracket is driven entirely by `σ̂_B`**, which is why the tropical-night regime —
where `Var(δ_{B,A})` is small, so `σ̂_B` is small — gives a much tighter one. That is the single
real argument for a clean-regime headline (`DOCS/headline_sigma_options.md`). Any
independent estimate of `σ_B²` + `Var(δ_{B,A})` would tighten it further.

The manuscript also gives the same upper limits by an even weaker route: since
`σ̂_A²` + `σ̂_B²` = `V_{A,B}` exactly (§1.1), sd(`T̃_A` − `T̃_B`) is itself an upper bound
on `σ_A`, assuming nothing at all about `r_{A,M_A}`.

## 2.4 What `Cov(ε_A, ε_{M_A})` cannot do: the satellite ordering is immune to it

Because `Cov(ε_A, ε_{M_A})` enters both satellite variances **identically**,

```
σ_A² − σ_{M_A}² = (σ̂_A² + Cov(ε_A, ε_{M_A})) − (σ̂_{M_A}² + Cov(ε_A, ε_{M_A})) = σ̂_A² − σ̂_{M_A}²
```

**exactly, whatever `Cov(ε_A, ε_{M_A})` is.** Over the whole record that difference is
+0.0631 °C²; in the < 15° night regime it is −0.0186 °C².

**This rests on `T_A` = `T_{M_A}`.** With MODIS at any other scale the AMSR-E line picks up
a mismatch that the MODIS line does not (§3.3), and the difference is no longer clean.

Two consequences, both worth stating in the paper:

- **Contribution S1's ordering claim cannot be attacked through the correlated-error
  assumption.** `σ_A` > `σ_{M_A}` at L2 is robust to any `r_{A,M_A}`, and §7 does not
  currently say so.
- **Equally, the reversal in the tropical-night regime is real** and cannot be explained
  away as a correlation artefact.

## 2.5 Is `Cov(ε_A, ε_{M_A})` measurable? — three answers

**From the three pairwise differences alone: no.** Three equations, five unknowns
(`σ_A²`, `σ_{M_A}²`, `σ_B²`, `Var(δ_{B,A})`, `Cov(ε_A, ε_{M_A})`) — and `σ_B²` and `Var(δ_{B,A})` only ever
appear as their sum, so effectively four. Standard triple collocation cannot see
`Cov(ε_A, ε_{M_A})`, which is why it has to be assumed away.

**From the full covariance matrix: yes in principle.** Using all six second moments of
(`T̃_A`, `T̃_{M_A}`, `T̃_B`), with assumptions 1–2,

```
Cov(T̃_A,     T̃_B) = Var(T_A) + Cov(T_A, δ_{B,A})
Cov(T̃_{M_A}, T̃_B) = Var(T_A) + Cov(T_A, δ_{B,A})
Cov(T̃_A, T̃_{M_A}) = Var(T_A) + Cov(ε_A, ε_{M_A})

   Ĉov(ε_A, ε_{M_A}) = Cov(T̃_A, T̃_{M_A}) − Cov(T̃_A, T̃_B)
                     = Cov(ε_A, ε_{M_A}) − Cov(T_A, δ_{B,A})
```

**So `Ĉov(ε_A, ε_{M_A})` recovers `Cov(ε_A, ε_{M_A})` only under assumption 4** — that the point-versus-
footprint mismatch is uncorrelated with the footprint SST itself. The single-*T* version
of this document could not show that term. Six equations, five unknowns — `Cov(ε_A, ε_{M_A})` is
identified, and the redundancy between the first two lines is a **free consistency check**
that holds whether or not assumption 4 does. The algebra is worked out in
`ISSUE_ANALYSES/correlated_uncertainties/NOTES_estimating_correlation.md` (in the
single-*T* notation).

**In practice on this data: no.** That file predicts the estimator is destroyed by any
sensitivity mismatch between instruments, amplified by `Var(T_A)` ≈ 45 °C². Measured on all
ten years, it is:

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 28%;"><col style="width: 20%;"><col style="width: 32%;"><col style="width: 20%;"></colgroup>
<thead>
<tr><th align="left">subset</th><th align="right"><code style="background:transparent; padding:0; border:none; border-radius:0;">Ĉov(ε_A, ε_{M_A})</code></th>
<th align="right">inconsistency<br><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(T̃_A,T̃_B)</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(T̃_{M_A},T̃_B)</code></th><th align="right">ceiling on <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code></th></tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>all</td><td align="right">−0.209</td><td align="right"><strong>+0.240</strong></td><td align="right">0.059</td></tr>
<tr style="background:transparent;"><td>&lt; 15°, night</td><td align="right">−0.023</td><td align="right">+0.116</td><td align="right">0.022</td></tr>
</tbody>
</table>

The quantity that **must be zero** is four times the entire range `Cov(ε_A, ε_{M_A})` is allowed
to occupy, and the two ways of forming `Ĉov(ε_A, ε_{M_A})` disagree in sign. **Unusable.**

## 2.6 What *is* measurable: changes in `Cov(ε_A, ε_{M_A})`

The sum `σ̂_{M_A}²` + `σ̂_B²` = `V_{M_A,B}` carries no information about `Cov(ε_A, ε_{M_A})` — the
two biases cancel. The **difference** does:

```
σ̂_{M_A}² − σ̂_B² = (σ_{M_A}² − σ_B² − Var(δ_{B,A})) − 2 Cov(ε_A, ε_{M_A})
```

So between two sub-populations, the change in (`σ̂_{M_A}²` − `σ̂_B²`) is

```
Δ(σ̂_{M_A}² − σ̂_B²) = Δσ_{M_A}² − Δσ_B² − ΔVar(δ_{B,A}) − 2 ΔCov(ε_A, ε_{M_A})
```

and it is **−2 `ΔCov(ε_A, ε_{M_A})`** only where `σ_{M_A}`, `σ_B` **and `Var(δ_{B,A})`** are the same
in both. This needs no assumption about sensitivities, which is why it survives where
§2.5's estimator does not. It buys `ΔCov(ε_A, ε_{M_A})`, never `Cov(ε_A, ε_{M_A})`.

**Measured, night against day, wind-matched:** `ΔCov(ε_A, ε_{M_A})` ≲ 0.002 °C², and +0.00025
[−0.0005, +0.0010] in the 0–15° band where the invariance assumption is best supported —
indistinguishable from zero. **The wind matching is essential**: cascade stage 4 drops
daytime matchups with wind < 6 m/s and keeps every nighttime one, so an unmatched
day/night contrast is also a high-wind/all-wind contrast, and it inflates the apparent
`ΔCov(ε_A, ε_{M_A})` five- to fiftyfold. Full write-up in
`ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md`.

**What the measured number strictly is**, once the mismatch is written out: with
`σ_{M_A}` and `σ_B` unchanged, it is `ΔCov(ε_A, ε_{M_A})` + ½ `ΔVar(δ_{B,A})`. A day/night difference
in near-surface structure at sub-footprint scales would enter it at half weight, and a
zero could be a cancellation. The single-*T* notation folded `Var(δ_{B,A})` into "`σ_B`", so
this was inside the invariance assumption rather than visible.

**Whether `Cov(ε_A, ε_{M_A})` is large and constant remains open**, and neither estimator can
close it. The four-way collocation of Gruber et al., using a fourth independent SST
source, is still the route — as contribution M6 already says. §3.6 describes a second
possible route, through the change of MODIS scale.

---

# 3. Scale: a point, a 1 km pixel and a ~50 km footprint

Added 2026-09-28 (session `3c925aba`, P17–P21); notation rewritten 2026-10-01. §1–§2 use
only the manuscript's MODIS, `M_A`, which shares AMSR-E's footprint. This section adds
`M_1`, which does not, and applies both to the two MODIS configurations run over ten years
(`DOCS/three_way_comparisons_full_record.md`). `M_10` behaves exactly like `M_1` with the
1 km scale replaced by 10 km (§3.3, end).

## 3.1 The model

Three true SSTs are involved — `T_B` at the point, `T_{M_1}` over the pixel, `T_A` =
`T_{M_A}` over the footprint — and two mismatches link them:

```
δ_{B,M_1} = T_B     − T_{M_1}      point vs 1 km
δ_{M_1,A} = T_{M_1} − T_A          1 km vs ~50 km

δ_{B,A}   = T_B − T_A  =  δ_{B,M_1} + δ_{M_1,A}
```

The point-versus-footprint mismatch variance then splits at 1 km:

```
Var(δ_{B,A}) = Var(δ_{B,M_1} + δ_{M_1,A}) = Var(δ_{B,M_1}) + Var(δ_{M_1,A}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A})
```

Each measurement is the true SST **at its own scale** plus that source's error:

```
T̃_B     = T_B     + ε_B
T̃_{M_1} = T_{M_1} + ε_{M_1}
T̃_{M_A} = T_A     + ε_{M_A}
T̃_A     = T_A     + ε_A
```

The assumptions are 1–3 of the model section; assumption 5 is not used — the AMSR-E/MODIS
covariances are kept throughout.

§3.2 and §3.3 use the variance rule of §1.1 for every expansion. For four terms, as in
§3.3's `V_{A,B}`, it gives four variances and six covariances — one for every pair.

## 3.2 Footprint configuration — A, `M_A`, B (the manuscript's)

`T̃_A` and `T̃_{M_A}` share the footprint; only the buoy differs, by the whole of
`δ_{B,A}`.

**Step 1 — each difference in terms of its components.** Write each source's **departure
from the footprint SST `T_A`**:

```
T̃_A     − T_A = ε_A
T̃_{M_A} − T_A = ε_{M_A}
T̃_B     − T_A = ε_B + (T_B − T_A) = ε_B + δ_{B,A}
```

The buoy's departure has two parts: its own error `ε_B`, and the fact that it samples a
point rather than the footprint. **This is not a correction to the buoy** — it is what
the buoy's reading actually differs from `T_A` by. (A *corrected* buoy would subtract
`δ_{B,A}`, and the mismatch would then vanish from the comparison; that cannot be done
because `δ_{B,A}` is unknown at any single matchup, which is why it survives into the
variances.) Each pair difference is then one departure minus the other:

```
T̃_A     − T̃_{M_A} = ε_A − ε_{M_A}
T̃_A     − T̃_B     = ε_A − ε_B − δ_{B,A}
T̃_{M_A} − T̃_B     = ε_{M_A} − ε_B − δ_{B,A}
```

The footprint SST `T_A` has cancelled in all three.

**Step 2 — the three variances.**

```
V_{A,M_A} = Var(ε_A − ε_{M_A})
          = σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})
```

```
V_{A,B} = Var(ε_A − ε_B − δ_{B,A})
        = σ_A² + σ_B² + Var(δ_{B,A}) − 2 Cov(ε_A, ε_B) − 2 Cov(ε_A, δ_{B,A}) + 2 Cov(ε_B, δ_{B,A})
        = σ_A² + σ_B² + Var(δ_{B,A})            [all three covariances are 0 by assumption]
```

```
V_{M_A,B} = Var(ε_{M_A} − ε_B − δ_{B,A})
          = σ_{M_A}² + σ_B² + Var(δ_{B,A}) − 2 Cov(ε_{M_A}, ε_B) − 2 Cov(ε_{M_A}, δ_{B,A}) + 2 Cov(ε_B, δ_{B,A})
          = σ_{M_A}² + σ_B² + Var(δ_{B,A})      [all three covariances are 0 by assumption]
```

**Step 3 — invert, as in §1.1.** Substitute the three V's and collect each term.

```
σ̂_A² = ½ (V_{A,M_A} + V_{A,B} − V_{M_A,B})
     = ½ [ (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) + (σ_A² + σ_B² + Var(δ_{B,A})) − (σ_{M_A}² + σ_B² + Var(δ_{B,A})) ]

       σ_A²              : +1 +1        =  2σ_A²
       σ_{M_A}²          : +1    −1     =  0
       σ_B²              :    +1 −1     =  0
       Var(δ_{B,A})      :    +1 −1     =  0
       Cov(ε_A, ε_{M_A}) : −2           = −2 Cov(ε_A, ε_{M_A})

     = ½ [ 2σ_A² − 2 Cov(ε_A, ε_{M_A}) ]
     = σ_A² − Cov(ε_A, ε_{M_A})
```

```
σ̂_{M_A}² = ½ (V_{A,M_A} + V_{M_A,B} − V_{A,B})
         = ½ [ (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) + (σ_{M_A}² + σ_B² + Var(δ_{B,A})) − (σ_A² + σ_B² + Var(δ_{B,A})) ]

       σ_A²              : +1    −1     =  0
       σ_{M_A}²          : +1 +1        =  2σ_{M_A}²
       σ_B²              :    +1 −1     =  0
       Var(δ_{B,A})      :    +1 −1     =  0
       Cov(ε_A, ε_{M_A}) : −2           = −2 Cov(ε_A, ε_{M_A})

         = ½ [ 2σ_{M_A}² − 2 Cov(ε_A, ε_{M_A}) ]
         = σ_{M_A}² − Cov(ε_A, ε_{M_A})
```

```
σ̂_B² = ½ (V_{A,B} + V_{M_A,B} − V_{A,M_A})
     = ½ [ (σ_A² + σ_B² + Var(δ_{B,A})) + (σ_{M_A}² + σ_B² + Var(δ_{B,A})) − (σ_A² + σ_{M_A}² − 2 Cov(ε_A, ε_{M_A})) ]

       σ_A²              : +1    −1     =  0
       σ_{M_A}²          :    +1 −1     =  0
       σ_B²              : +1 +1        =  2σ_B²
       Var(δ_{B,A})      : +1 +1        =  2 Var(δ_{B,A})
       Cov(ε_A, ε_{M_A}) :       +2     = +2 Cov(ε_A, ε_{M_A})     [minus a minus]

     = ½ [ 2σ_B² + 2 Var(δ_{B,A}) + 2 Cov(ε_A, ε_{M_A}) ]
     = σ_B² + Var(δ_{B,A}) + Cov(ε_A, ε_{M_A})
```

**Result:**

```
σ̂_A²     = σ_A²                     − Cov(ε_A, ε_{M_A})
σ̂_{M_A}² = σ_{M_A}²                 − Cov(ε_A, ε_{M_A})
σ̂_B²     = σ_B²     + Var(δ_{B,A})  + Cov(ε_A, ε_{M_A})
```

**The whole point-versus-footprint mismatch lands on the buoy**, because `δ_{B,A}` appears
in the two pairs that contain B (`V_{A,B}`, `V_{M_A,B}`) and not in the pair that does not
(`V_{A,M_A}`). This is the manuscript's "representativeness contribution to `σ_buoy`"
(§7.1), in symbols.

## 3.3 1 km configuration — A, `M_1`, B

Now the buoy and the 1 km pixel share the scale band `δ_{M_1,A}` that AMSR-E cannot see.

**Step 1 — each difference in terms of its components.** Each source's **departure from
the 1 km SST `T_{M_1}`**:

```
T̃_A     − T_{M_1} = ε_A + (T_A − T_{M_1}) = ε_A − δ_{M_1,A}
T̃_{M_1} − T_{M_1} = ε_{M_1}
T̃_B     − T_{M_1} = ε_B + (T_B − T_{M_1}) = ε_B + δ_{B,M_1}
```

Now AMSR-E, not the buoy, is the one carrying the 1–50 km band: it sees the footprint, not
the pixel. Each pair difference is one departure minus the other:

```
T̃_A     − T̃_{M_1} = ε_A − δ_{M_1,A} − ε_{M_1}
T̃_A     − T̃_B     = ε_A − δ_{M_1,A} − ε_B − δ_{B,M_1}
T̃_{M_1} − T̃_B     = ε_{M_1} − ε_B − δ_{B,M_1}
```

The pixel SST `T_{M_1}` has cancelled in all three. Note which mismatches appear where:
`δ_{M_1,A}` is in the two pairs containing A; `δ_{B,M_1}` is in the two pairs containing B.

**Step 2 — the three variances.** Here the two mismatches enter separately, so `Cov(δ_{B,M_1}, δ_{M_1,A})` has
to be carried.

```
V_{A,M_1} = Var(ε_A − δ_{M_1,A} − ε_{M_1})
          = σ_A² + Var(δ_{M_1,A}) + σ_{M_1}² − 2 Cov(ε_A, δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1}) + 2 Cov(δ_{M_1,A}, ε_{M_1})
          = σ_A² + σ_{M_1}² + Var(δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1})      [the two Cov(…) are 0 by assumption]
```

```
V_{A,B} = Var(ε_A − δ_{M_1,A} − ε_B − δ_{B,M_1})
        = σ_A² + Var(δ_{M_1,A}) + σ_B² + Var(δ_{B,M_1})
          − 2 Cov(ε_A, δ_{M_1,A}) − 2 Cov(ε_A, ε_B) − 2 Cov(ε_A, δ_{B,M_1})
          + 2 Cov(δ_{M_1,A}, ε_B) + 2 Cov(δ_{B,M_1}, δ_{M_1,A}) + 2 Cov(ε_B, δ_{B,M_1})
        = σ_A² + σ_B² + Var(δ_{M_1,A}) + Var(δ_{B,M_1}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A})
                                              [only Cov(δ_{B,M_1}, δ_{M_1,A}) survives]
```

```
V_{M_1,B} = Var(ε_{M_1} − ε_B − δ_{B,M_1})
          = σ_{M_1}² + σ_B² + Var(δ_{B,M_1}) − 2 Cov(ε_{M_1}, ε_B) − 2 Cov(ε_{M_1}, δ_{B,M_1}) + 2 Cov(ε_B, δ_{B,M_1})
          = σ_{M_1}² + σ_B² + Var(δ_{B,M_1})    [all three covariances are 0 by assumption]
```

**Step 3 — invert.** Substitute and collect each term.

```
σ̂_A² = ½ (V_{A,M_1} + V_{A,B} − V_{M_1,B})
     = ½ [ (σ_A² + σ_{M_1}² + Var(δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1}))
         + (σ_A² + σ_B² + Var(δ_{M_1,A}) + Var(δ_{B,M_1}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A}))
         − (σ_{M_1}² + σ_B² + Var(δ_{B,M_1})) ]

       σ_A²                      : +1 +1        =  2σ_A²
       σ_{M_1}²                  : +1    −1     =  0
       σ_B²                      :    +1 −1     =  0
       Var(δ_{M_1,A})            : +1 +1        =  2 Var(δ_{M_1,A})
       Var(δ_{B,M_1})            :    +1 −1     =  0
       Cov(δ_{B,M_1}, δ_{M_1,A}) :    +2        = +2 Cov(δ_{B,M_1}, δ_{M_1,A})
       Cov(ε_A, ε_{M_1})         : −2           = −2 Cov(ε_A, ε_{M_1})

     = ½ [ 2σ_A² + 2 Var(δ_{M_1,A}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1}) ]
     = σ_A² + Var(δ_{M_1,A}) + Cov(δ_{B,M_1}, δ_{M_1,A}) − Cov(ε_A, ε_{M_1})
```

```
σ̂_{M_1}² = ½ (V_{A,M_1} + V_{M_1,B} − V_{A,B})
         = ½ [ (σ_A² + σ_{M_1}² + Var(δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1}))
             + (σ_{M_1}² + σ_B² + Var(δ_{B,M_1}))
             − (σ_A² + σ_B² + Var(δ_{M_1,A}) + Var(δ_{B,M_1}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A})) ]

       σ_A²                      : +1    −1     =  0
       σ_{M_1}²                  : +1 +1        =  2σ_{M_1}²
       σ_B²                      :    +1 −1     =  0
       Var(δ_{M_1,A})            : +1    −1     =  0
       Var(δ_{B,M_1})            :    +1 −1     =  0
       Cov(δ_{B,M_1}, δ_{M_1,A}) :       −2     = −2 Cov(δ_{B,M_1}, δ_{M_1,A})
       Cov(ε_A, ε_{M_1})         : −2           = −2 Cov(ε_A, ε_{M_1})

         = ½ [ 2σ_{M_1}² − 2 Cov(δ_{B,M_1}, δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1}) ]
         = σ_{M_1}² − Cov(δ_{B,M_1}, δ_{M_1,A}) − Cov(ε_A, ε_{M_1})
```

```
σ̂_B² = ½ (V_{A,B} + V_{M_1,B} − V_{A,M_1})
     = ½ [ (σ_A² + σ_B² + Var(δ_{M_1,A}) + Var(δ_{B,M_1}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A}))
         + (σ_{M_1}² + σ_B² + Var(δ_{B,M_1}))
         − (σ_A² + σ_{M_1}² + Var(δ_{M_1,A}) − 2 Cov(ε_A, ε_{M_1})) ]

       σ_A²                      : +1    −1     =  0
       σ_{M_1}²                  :    +1 −1     =  0
       σ_B²                      : +1 +1        =  2σ_B²
       Var(δ_{M_1,A})            : +1    −1     =  0
       Var(δ_{B,M_1})            : +1 +1        =  2 Var(δ_{B,M_1})
       Cov(δ_{B,M_1}, δ_{M_1,A}) : +2           = +2 Cov(δ_{B,M_1}, δ_{M_1,A})
       Cov(ε_A, ε_{M_1})         :       +2     = +2 Cov(ε_A, ε_{M_1})     [minus a minus]

     = ½ [ 2σ_B² + 2 Var(δ_{B,M_1}) + 2 Cov(δ_{B,M_1}, δ_{M_1,A}) + 2 Cov(ε_A, ε_{M_1}) ]
     = σ_B² + Var(δ_{B,M_1}) + Cov(δ_{B,M_1}, δ_{M_1,A}) + Cov(ε_A, ε_{M_1})
```

**Result:**

```
σ̂_A²     = σ_A²     + Var(δ_{M_1,A}) + Cov(δ_{B,M_1}, δ_{M_1,A}) − Cov(ε_A, ε_{M_1})
σ̂_{M_1}² = σ_{M_1}²                  − Cov(δ_{B,M_1}, δ_{M_1,A}) − Cov(ε_A, ε_{M_1})
σ̂_B²     = σ_B²     + Var(δ_{B,M_1}) + Cov(δ_{B,M_1}, δ_{M_1,A}) + Cov(ε_A, ε_{M_1})
```

**The pattern, read off Step 1:** a term that appears in both pairs containing one source,
and not in the third pair, lands wholly on that source. `δ_{M_1,A}` is in both A pairs, so
`Var(δ_{M_1,A})` lands on A. `δ_{B,M_1}` is in both B pairs, so `Var(δ_{B,M_1})` lands on B. `Cov(δ_{B,M_1}, δ_{M_1,A})`
appears only in `V_{A,B}`, the pair containing A and B, so by §1.3's rule it raises `σ̂_A²`
and `σ̂_B²` by half of `2 Cov(δ_{B,M_1}, δ_{M_1,A})` each and lowers `σ̂_{M_1}²` by the same.

**Three things move compared with §3.2:**

- **The 1–50 km band `Var(δ_{M_1,A})` moves from the buoy to AMSR-E.** AMSR-E is the odd one
  out for structure that the buoy and the 1 km pixel both see.
- **Only the point-versus-pixel mismatch `Var(δ_{B,M_1})` stays with the buoy**, entirely —
  none of it goes to MODIS.
- **`Cov(δ_{B,M_1}, δ_{M_1,A})` appears once in each**, with the sign shown.

**The 10 km configuration, A, `M_10`, B,** is the same derivation with `M_1` replaced by
`M_10` throughout — `δ_{B,M_10}` = `T_B` − `T_{M_10}`, `δ_{M_10,A}` = `T_{M_10}` − `T_A`,
Cov(`δ_{B,M_10}`, `δ_{M_10,A}`) in place of Cov(`δ_{B,M_1}`, `δ_{M_1,A}`), and
Cov(`ε_A`, `ε_{M_10}`) in place of Cov(`ε_A`, `ε_{M_1}`):

```
σ̂_A²      = σ_A²      + Var(δ_{M_10,A}) + Cov(δ_{B,M_10}, δ_{M_10,A}) − Cov(ε_A, ε_{M_10})
σ̂_{M_10}² = σ_{M_10}²                   − Cov(δ_{B,M_10}, δ_{M_10,A}) − Cov(ε_A, ε_{M_10})
σ̂_B²      = σ_B²      + Var(δ_{B,M_10}) + Cov(δ_{B,M_10}, δ_{M_10,A}) + Cov(ε_A, ε_{M_10})
```

Not worked further here.

## 3.4 What the ten-year numbers show — and what they do not

Ten years, one shared row set, N = 2,787,641 (`DOCS/three_way_comparisons_full_record.md`):

```
                      σ̂_A      σ̂_M      σ̂_B
footprint (M_A)      0.3617   0.2641   0.2226
1 km      (M_1)      0.3860   0.3061   0.1773
```

Subtracting §3.2 from §3.3:

```
σ̂_A²(M_1)     − σ̂_A²(M_A)
    = Var(δ_{M_1,A}) + Cov(δ_{B,M_1}, δ_{M_1,A}) + (Cov(ε_A, ε_{M_A}) − Cov(ε_A, ε_{M_1}))     = +0.0182 °C²

σ̂_B²(M_A)     − σ̂_B²(M_1)
    = Var(δ_{M_1,A}) + Cov(δ_{B,M_1}, δ_{M_1,A}) + (Cov(ε_A, ε_{M_A}) − Cov(ε_A, ε_{M_1}))     = +0.0181 °C²

σ̂_{M_1}²(M_1) − σ̂_{M_A}²(M_A)
    = σ_{M_1}² − σ_{M_A}² − Cov(δ_{B,M_1}, δ_{M_1,A}) − (Cov(ε_A, ε_{M_1}) − Cov(ε_A, ε_{M_A}))   = +0.0239 °C²
```

(The buoy line uses `Var(δ_{B,A})` − `Var(δ_{B,M_1})` = `Var(δ_{M_1,A})` + `2 Cov(δ_{B,M_1}, δ_{M_1,A})`, from §3.1.)

**The first two being equal is not evidence for the model.** It is forced: `T̃_A`, `T̃_B`
and the rows are identical in both configurations, so `V_{A,B}` is identical, and
`σ̂_A²` + `σ̂_B²` = `V_{A,B}` (§1.1). Checked: 0.18038 °C² from the footprint σ, 0.18043
from the 1 km σ, 0.18037 measured. Whatever one gains the other must lose. **What is
informative is the size:**

```
Var(δ_{M_1,A}) + Cov(δ_{B,M_1}, δ_{M_1,A}) + (Cov(ε_A, ε_{M_A}) − Cov(ε_A, ε_{M_1})) = 0.018 °C²
```

The same identity explains why `σ̂_{M_1}²` + `σ̂_B²` reproduces sd(`T̃_{M_1}` − `T̃_B`)² =
0.3537² = 0.1251 exactly: it is `V_{M_1,B}`, and AMSR-E contributes the **split** between
MODIS and buoy, never the sum.

## 3.5 Is `Cov(ε_A, ε_{M_1})` ≈ `Cov(ε_A, ε_{M_A})`? — the atmospheric correlation length

Cov(`ε_A`, `ε_{M_x}`) is a covariance of *errors*, so the question is how MODIS's error at 1 km,
`ε_{M_1}`, relates to its error at the footprint, `ε_{M_A}`. Retrieval error has two parts
that behave very differently:

- **independent pixel noise** — different in every 1 km pixel, averaged down in `T̃_{M_A}`,
  and uncorrelated with AMSR-E. It contributes to `σ_{M_1}²` − `σ_{M_A}²` and not to any
  AMSR-E/MODIS error covariance;
- **atmospheric error** — from a mis-specified atmospheric state (water vapour above all),
  correlated over synoptic scales. This is the part that can correlate with AMSR-E, since
  water vapour affects both retrievals.

**The ESA SST CCI uncertainty model gives the atmospheric ("synoptically correlated")
component a correlation length of 100 km** — per a search summary of
[the OSTIA uncertainty-inflation paper](https://mdpi.com/2072-4292/12/7/1083/htm), not yet
read directly, and for the CCI sensors (AVHRR/ATSR), not MODIS MR2019. [[CITE: verify the
100 km value and its source]]

**What 100 km implies** (calculated here, not from the literature). With an exponential
correlation and a 50 km disk standing in for AMSR-E's ~56 × 74 km elliptical footprint,
the atmospheric error in a 1 km pixel at the footprint centre correlates with its
footprint average at:

```
correlation length   50 km  →  0.90
                    100 km  →  0.95
                    300 km  →  0.98
```

So the atmospheric component is nearly the same in `ε_{M_1}` and `ε_{M_A}`, and **if the
AMSR-E/MODIS covariance comes through the atmosphere, `Cov(ε_A, ε_{M_1})` ≈ `Cov(ε_A, ε_{M_A})`.**
Caveats: the exponential form, the disk, and a length scale from other sensors.

## 3.6 A possible route to `Cov(ε_A, ε_{M_A})` (objective 4) — not a result

**If `Cov(ε_A, ε_{M_1})` = `Cov(ε_A, ε_{M_A})`**, §3.4's transfer is a property of the ocean alone:

```
Var(δ_{M_1,A}) + Cov(δ_{B,M_1}, δ_{M_1,A}) = 0.018 °C²
```

`Var(δ_{M_1,A})` and `Cov(δ_{B,M_1}, δ_{M_1,A})` describe the true SST field, so they can in principle be estimated
from the 1 km MODIS field itself — the variance between the pixel at the buoy and the
footprint average around it. **That is a test of `Cov(ε_A, ε_{M_1})` = `Cov(ε_A, ε_{M_A})`, not a value of
`Cov(ε_A, ε_{M_A})`.** The catch: any estimate from MODIS sees the true structure *plus* MODIS
error, and the pixel noise has to be removed first. The obvious raw number,
sd(`T̃_{M_A}` − `T̃_{M_1}`)² = 0.2110² = 0.0445 °C², is more than twice 0.018, because it
still contains that noise.

**To get `Cov(ε_A, ε_{M_A})` itself**, rearrange §3.2's buoy line, with `Var(δ_{B,A})` split as in
§3.1:

```
Cov(ε_A, ε_{M_A}) = σ̂_B²(M_A) − σ_B² − Var(δ_{B,M_1}) − Var(δ_{M_1,A}) − 2 Cov(δ_{B,M_1}, δ_{M_1,A})
```

That needs, beyond the above, the buoy's own error `σ_B²` from outside this analysis
(literature) and the point-versus-pixel mismatch `Var(δ_{B,M_1})`. The 1 km configuration
supplies only their combination with `Cov(ε_A, ε_{M_1})`:

```
σ̂_B²(M_1) = σ_B² + Var(δ_{B,M_1}) + Cov(δ_{B,M_1}, δ_{M_1,A}) + Cov(ε_A, ε_{M_1}) = 0.1773² = 0.0314 °C²
```

## 3.7 Two MODIS values at once is four sources, and does not fix this

Using `T̃_{M_1}` and `T̃_{M_A}` *together* with `T̃_A` and `T̃_B` gives four sources and six
pair variances, which in principle can solve for more unknowns (four-way collocation). But
`ε_{M_1}` and `ε_{M_A}` carry nearly the same atmospheric error (§3.5), so `Cov(ε_{M_A}, ε_{M_1})` is
large — and the plain three-way inversion of (`M_A`, `M_1`, B) returns σ that "do not mean
what the others mean" (configuration 6 in the comparison document, `σ̂_B` 0.316 against
0.223). Done deliberately, with `Cov(ε_{M_A}, ε_{M_1})` as an unknown rather than assumed zero, it is
another possible objective-4 route. Not attempted.

---

## Quick reference

<table style="width: 100%; table-layout: fixed;">
<colgroup><col style="width: 50%;"><col style="width: 50%;"></colgroup>
<tbody>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_x</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">T_x</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">ε_x</code>; <code style="background:transparent; padding:0; border:none; border-radius:0;">T_A</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">T_{M_A}</code></td><td>each source measures the true SST at its own scale; only AMSR-E and convolved MODIS share one</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_{M_A}²</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">V_{A,M_A}</code>, and the other two pairs</td><td>the inversion is a change of variables, not new information</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code> = Cov(<code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_A − T̃_{M_A}</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">T̃_A − T̃_B</code>)</td><td>each σ̂² is the covariance of that source's two differences; the assumptions are the cross-terms that must vanish</td></tr>
<tr style="background:transparent;"><td>each V pushes two σ̂² up, the third down, by ½</td><td>a bigger disagreement between two sources makes the third look better</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code> is ~¼ of the terms forming it</td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B</code> is ~2.6× as sensitive as <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A</code> and moves the other way</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_{M_A}²</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_{M_A}²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B²</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{B,A})</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code></td><td>satellites are lower bounds, buoy an upper bound (D13); the buoy also carries the whole point-versus-footprint mismatch</td></tr>
<tr style="background:transparent;"><td>uncorrelated extra error in A → <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A</code> only</td><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> is the <em>only</em> channel for an instrument problem to cross over</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> ≤ <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code></td><td>the bracket, and why a small <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B</code> tightens it</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ_A²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_{M_A}²</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_{M_A}²</code></td><td>the satellite ordering is exactly immune to <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> — given <code style="background:transparent; padding:0; border:none; border-radius:0;">T_A</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">T_{M_A}</code></td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Ĉov(ε_A, ε_{M_A})</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> − Cov(<code style="background:transparent; padding:0; border:none; border-radius:0;">T_A</code>, <code style="background:transparent; padding:0; border:none; border-radius:0;">δ_{B,A}</code>)</td><td>the covariance-matrix estimator needs assumption 4 as well (§2.5)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_{M_A}²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code> = (<code style="background:transparent; padding:0; border:none; border-radius:0;">σ_{M_A}²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">σ_B²</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{B,A})</code>) − 2<code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code></td><td>Δ<code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> is measurable between sub-populations with the same <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{B,A})</code>; <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> is not</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{B,A})</code> = <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{B,M_1})</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{M_1,A})</code> + 2<code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(δ_{B,M_1}, δ_{M_1,A})</code></td><td>the point-versus-footprint mismatch, split at 1 km (§3.1)</td></tr>
<tr style="background:transparent;"><td>with <code style="background:transparent; padding:0; border:none; border-radius:0;">M_1</code>: <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{M_1,A})</code> moves to <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_A²</code>; <code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{B,M_1})</code> stays on <code style="background:transparent; padding:0; border:none; border-radius:0;">σ̂_B²</code></td><td>the buoy and the pixel share what AMSR-E cannot see (§3.3)</td></tr>
<tr style="background:transparent;"><td><code style="background:transparent; padding:0; border:none; border-radius:0;">Var(δ_{M_1,A})</code> + <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(δ_{B,M_1}, δ_{M_1,A})</code> + (<code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code> − <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_1})</code>) = 0.018 °C²</td><td>the measured transfer; its equal-and-opposite form is forced by <code style="background:transparent; padding:0; border:none; border-radius:0;">V_{A,B}</code>, only its size is informative (§3.4)</td></tr>
<tr style="background:transparent;"><td>atmospheric error correlation ~100 km ⇒ <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_1})</code> ≈ <code style="background:transparent; padding:0; border:none; border-radius:0;">Cov(ε_A, ε_{M_A})</code></td><td>pixel-to-footprint correlation ≈ 0.95; makes the transfer an ocean quantity, testable from MODIS (§3.5–3.6)</td></tr>
</tbody>
</table>
