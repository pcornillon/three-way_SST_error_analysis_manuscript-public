# Session 2026-10-05 21:23 EDT — `cornillon-laptop`
<!-- session: 011ba28c-c74c-491a-a088-b35cb795061d -->

Lane: `DOCS/three_way_algebra.md` notation, plus this log and `LOG.md`.

## P1 · 2026-10-05 21:23 EDT · should s_{x,y}² become Var(δ_{x,y})

### Prompt

> Would it make sense to simply rewrite s_{x,y}² as Var(δ_{x,y}) with the appropriate terms for x and y as we did for c_? As an aside, I'm OK wih σ_x² = Var(ε_x) since σ is the main object of this.

### Response

Reading **DOCS/three_way_algebra.md** to see how `s` is defined and used.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; wc -l DOCS/…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; sed -n 10,2…]_

#### Findings

Yes. The argument for it is the same one that removed `c_`. Verified in **DOCS/three_way_algebra.md**:

- **Scale of the change.** `s` occurs 139 times in five forms: `s_{B,A}²` (79), `s_{M_1,A}²` (30), `s_{B,M_1}²` (27), and `s_{B,M_10}²` and `s_{M_10,A}²` once each. There is also the generic `s_{x,y}²` in the definitions table. Each one maps mechanically onto `Var(δ_{B,A})` and so on, as `c_` did.
- **The manuscript doesn't use it.** A grep of **LATEX/sections/** finds no `s_{…}` mismatch notation. The only `s_` there is the bootstrap `s_{σ_AMSR-E}` in the caption of Table `tab:region_season`, which is unrelated. So the change stays inside the algebra note.
- **Your split between σ and Var holds up.** `σ_x² = Var(ε_x)` stays as a symbol because σ is what the inversion reports. `Var(δ_{B,A})` is a nuisance term, and writing it out shows that. The headline line `σ̂_B² = σ_B² + Var(δ_{B,A})` then says in plain terms that the buoy estimate carries a mismatch variance.

Two costs, neither serious:

- **The coefficient-bookkeeping blocks get wider.** These are the aligned lines such as `s_{B,A}² :    +1 −1     =  0` under the three inversion steps, and the four-term `Cov` expansions in the covariance-form section (the block starting `σ̂_B² = Cov(ε_B + δ_{B,A} − ε_A, …`). `Var(δ_{M_1,A})` is 15 characters against `s_{M_1,A}²`'s 10, so I would re-align those columns by hand, not just substitute.
- **One definitions-table row goes.** The `s_{x,y}²` row would only repeat the `δ_{x,y}` row once it becomes `Var(δ_{x,y})`, so I'd fold it into the `δ` row. The dated note under the title ("Covariances written in full, 2026-10-05") would gain a sentence saying the mismatch variances were written out too.

I have not edited anything, because you asked whether, not asked me to. I also haven't opened a session log or added a **LOG.md** line for this question. I'll do both with the edit.

#### DECISIONS

- If you say go, I'll also rebuild **DOCS/three_way_algebra.pdf**, since it's tracked beside the .md as of commit `e2c9879`.

**ASK #1:** Shall I rewrite every `s_{x,y}²` as `Var(δ_{x,y})` in **DOCS/three_way_algebra.md**, re-align the bookkeeping blocks, fold the `s` row into the `δ` row, and rebuild the PDF?

#### Definitions

- **`δ_{x,y}`**: the difference between the true SST as sampled at scale x and at scale y (for example, buoy point vs AMSR-E footprint). It's called the scale mismatch.
- **`s_{x,y}²`**: the doc's current shorthand for `Var(δ_{x,y})`, the one that would be retired.
- **Coefficient-bookkeeping blocks**: the aligned lines under each inversion step that tally how many times each term enters and cancels (`+1 −1 = 0`).

RESPONSE COMPLETE

## P2 · 2026-10-05 21:34 EDT · write every s_{x,y}² as Var(δ_{x,y})

### Prompt

> Ask 1: Yes

### Response

Opening the session log first, then doing the substitution.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; ls SESSIONS…]_

_[Bash: J=~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-manus…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; cat > SESSI…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; sed -n 86,1…]_

Substituting, then re-aligning the code blocks.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; cp DOCS/thr…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; f=DOCS/thre…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 - <…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 - <…]_

Updating the dated note, then finding how the PDF was built.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 - <…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 -c …]_

The PDF is a MacDown export, which I can't reproduce from the shell. Regenerating the session log.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; CONFIG=$(di…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; f=SESSIONS/…]_

#### Findings

In **DOCS/three_way_algebra.md**, every `s_{x,y}²` is now written as `Var(δ_{x,y})`. That was 137 replacements, and none are left.

- **Notation table.** The `s_{x,y}²` row is now a `Var(δ_{x,y})` row with the same meaning. I kept it as its own row rather than folding it into the `δ` row, so it sits like the existing `Cov(ε_x, ε_y)` row.
- **Model section.** "With `σ_x²` = Var(`ε_x`) and `s_{B,A}²` = Var(`δ_{B,A}`):" now ends after the `σ` part, since the second definition would only restate itself.
- **Re-alignment.** The longer term pushed some columns out of line. I fixed by hand:
  - all the tally blocks (the `+1 −1 = 0` lines);
  - the four-term expansion under "σ̂_B² = Cov(ε_B + δ_{B,A} − ε_A, …", which was already slightly misaligned from the `c_` pass;
  - the three **Result:** blocks for `M_A`, `M_1` and `M_10`.
- **Dated note.** The "Covariances written in full, 2026-10-05" paragraph now also says the mismatch variances were written out.
- **I did not rebuild DOCS/three_way_algebra.pdf**, even though I said I would. The PDF was exported from MacDown, and I can't drive that from the shell. Making a different-looking PDF some other way would swap your tracked file for something you didn't make. So it is now one revision stale, and it was already stale from the `c_` change. Re-export it from MacDown when convenient.
- **Nothing is committed.** The modified files are **DOCS/three_way_algebra.md** and **LOG.md**, plus the new log **SESSIONS/2026-10-05_2123_EDT_cornillon-laptop.md**.

RESPONSE COMPLETE

### Notes

137 substitutions; the `s` row of the notation table became a `Var(δ_{x,y})` row. Tally blocks, the σ̂_B² covariance expansion and three Result blocks re-aligned by hand. `DOCS/three_way_algebra.pdf` **not** rebuilt: its producer is MacDown, which cannot be driven from the shell.

### Prompt

> Ask 1: Yes

### Response

Opening the session log first, then doing the substitution.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; ls SESSIONS…]_

_[Bash: J=~/.claude/projects/-Users-petercornillon-Git-Repos-three-way-SST-error-analysis-manus…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; cat > SESSI…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; sed -n 86,1…]_

Substituting, then re-aligning the code blocks.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; cp DOCS/thr…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; f=DOCS/thre…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 - <…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 - <…]_

Updating the dated note, then finding how the PDF was built.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 - <…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; python3 -c …]_

## P3 · 2026-10-05 22:22 EDT · Var(δ_{M_1,M_9}) for a 3×3 MODIS array

### Prompt

> Write what the equation would be for Var(δ_{M_1,M_9}), a new hypothetical quantity, where M_1 is the SST of the center pixel of a 3x3 array MODIS array. I'm interested in the form of the original equation, which terms and what the final equation is.

### Response

Reading the doc's `M_1` expansions so the new equation follows the same form.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; f=DOCS/thre…]_

Logging the prompt.

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; printf '\n#…]_

#### Findings

I'm assuming `M_9` is the equal-weight mean of all nine pixels, centre included, and that `M_1` is the centre pixel. The symbols follow **DOCS/three_way_algebra.md**: `T̃_x = T_x + ε_x` and `δ_{x,y} = T_x − T_y`.

**The definition.** This is the doc's `Var(x − y)` rule with x = `T_{M_1}` and y = `T_{M_9}`:

```
δ_{M_1,M_9} = T_{M_1} − T_{M_9}

Var(δ_{M_1,M_9}) = Var(T_{M_1}) + Var(T_{M_9}) − 2 Cov(T_{M_1}, T_{M_9})
```

Unlike every mismatch in the doc, the two terms are not independent scales. `T_{M_9}` contains `T_{M_1}`, so the difference partly cancels itself:

```
T_{M_9}     = (1/9) Σ_{k=1..9} T_k              (k = 1 is the centre pixel)
δ_{M_1,M_9} = (8/9) T_1 − (1/9) Σ_{k≠1} T_k
```

**Written as a structure function.** Expanding the variance over every pair of pixels gives the general form. Here `D_{jk}` = Var(`T_j − T_k`):

```
Var(δ_{M_1,M_9}) = (1/9) Σ_k D_{1k}  −  (1/162) Σ_j Σ_k D_{jk}
```

On a regular grid with an isotropic field, D depends only on separation, measured in pixel units. The nine pixels form 36 pairs at five separations:

- 1: 12 pairs, 4 of them involving the centre
- √2: 8 pairs, 4 involving the centre
- 2: 6 pairs
- √5: 8 pairs
- 2√2: 2 pairs

Collecting terms gives the final equation:

```
Var(δ_{M_1,M_9}) = (1/81) [ 24 D(1) + 28 D(√2) − 6 D(2) − 8 D(√5) − 2 D(2√2) ]
```

The centre-pixel separations, 1 and √2, enter with positive weight. The longer separations enter negatively, because they make up the variance of the mean and cancel against it. As a check on the counts: if the field were uncorrelated between pixels (D = 2s² at every separation), the result is (8/9)s². That matches a direct calculation for nine independent values.

**What would actually be measured.** This follows the doc's Step 1 and Step 2:

```
T̃_{M_1} − T̃_{M_9} = δ_{M_1,M_9} + ε_{M_1} − ε_{M_9}

V_{M_1,M_9} = Var(δ_{M_1,M_9}) + σ_{M_1}² + σ_{M_9}²
              + 2 Cov(ε_{M_1}, δ_{M_1,M_9}) − 2 Cov(ε_{M_9}, δ_{M_1,M_9}) − 2 Cov(ε_{M_1}, ε_{M_9})
```

- **Assumption 1** removes the two error–mismatch covariances.
- **`Cov(ε_{M_1}, ε_{M_9})` cannot be removed by assumption.** `ε_{M_9}` contains `ε_{M_1}/9` by construction. If the nine pixel errors were independent with equal variance:

  ```
  σ_{M_9}²              = σ_{M_1}² / 9
  Cov(ε_{M_1}, ε_{M_9}) = σ_{M_1}² / 9

  V_{M_1,M_9} = Var(δ_{M_1,M_9}) + (8/9) σ_{M_1}²
  ```

  Spatially correlated pixel errors (shared atmosphere, cloud) would reduce the 8/9 factor.
- **Assumption 1 is weakest exactly here.** Inside a 3×3 array, cloud-edge error is most likely to correlate with SST structure. The doc's `ΔT_3x3` index exists because of that.

All of this is algebra I did by hand and checked against the uncorrelated case; no number comes from data. I did not add it to **DOCS/three_way_algebra.md**; it is in this reply only.

#### Definitions

- **`M_9`**: my reading of your label, the equal-weight 3×3 mean. In the doc, `M_10` means a 10 km cell, so `M_9` could be misread as "9 km". If you add this to the doc, a label like `M_{3×3}` would avoid that.
- **Structure function `D_{jk}`**: the variance of the true-SST difference between pixels j and k. For an isotropic field it depends only on their separation.

RESPONSE COMPLETE

## P4 · 2026-10-05 22:29 EDT · what δ_{M_1,M_3x3} means, mismatch only

### Prompt

> I'm only interested in a δ_{M_1,M_(3x3)} term--the mismatch term between the two regions, M_1-M(3x3). M_1 is the true temperature of the central pixel of a 3x3 pixel array with true temperature of M_(3x3). I'm still trying to get a handle on the δ_{x,y} terms.

### Response

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; printf '\n#…]_

#### Findings

Setting the instrument errors aside, the mismatch is only about the ocean.

**The definition.** It is a difference of two true temperatures for one matchup:

```
δ_{M_1,M_3x3} = T_{M_1} − T_{M_3x3}
```

That is how far the true SST of the centre pixel sits from the true SST of the 3×3 area around it. Perfect instruments would see exactly the same value, so it carries no error.

**Why the centre pixel only partly cancels.** The 3×3 mean includes the centre pixel, so it can be rewritten with `T_ring`, the mean of the eight surrounding pixels:

```
T_{M_3x3}     = (1/9) T_{M_1} + (8/9) T_ring

δ_{M_1,M_3x3} = (8/9) (T_{M_1} − T_ring)
```

So the mismatch is the centre minus its neighbours, scaled by 8/9.

**What makes it zero and what doesn't:**

- **Uniform SST:** it is zero.
- **A straight-line gradient across the array, such as a smooth large-scale slope:** it is also zero. The neighbours on one side are as much warmer as those on the other are cooler, so their mean equals the centre. This is the less obvious case.
- **A hot or cold spot at the centre, a front bending through the array, or any curvature:** it is nonzero. To leading order the mismatch measures the curvature of the field at the pixel, not its slope.

**What enters the equations.** No single matchup's δ appears in the three-way equations. What appears is its variance across all N matchups:

```
Var(δ_{M_1,M_3x3}) = Var(T_{M_1}) + Var(T_{M_3x3}) − 2 Cov(T_{M_1}, T_{M_3x3})
```

Both `T` vary by tens of °C² across the globe, but they vary together. The covariance cancels almost all of that, and what remains is only the pixel-to-neighbourhood difference. That is why `Var(T_A)` ≈ 45 °C² drops out of every difference in the doc while a `Var(δ)` does not.

**How mismatches chain.** Any mismatch splits through an intermediate scale, because the middle `T` cancels:

```
δ_{x,z} = δ_{x,y} + δ_{y,z}

δ_{M_1,A} = δ_{M_1,M_3x3} + δ_{M_3x3,A}
```

That is the same move as the doc's `δ_{B,A}` = `δ_{B,M_1}` + `δ_{M_1,A}`. Each piece is the structure in one band of scales. Here `δ_{M_1,M_3x3}` is roughly the 1–3 km band.

#### Definitions

- **`T_ring`**: the mean true SST of the eight pixels around the centre. I introduced it here; it is not in the doc.
- **Curvature**: how much the field bends, as opposed to slopes. A field can slope steeply and have zero curvature.

RESPONSE COMPLETE

## P5 · 2026-10-06 12:40 EDT · commit and push

### Prompt

> commit and push

### Response

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; printf '\n#…]_

#### Findings

I committed and pushed `c138e8b` to `main`, and the working tree is clean. The commit contains:

- **DOCS/three_way_algebra.md**: every `s_{x,y}²` is now written as `Var(δ_{x,y})`.
- **LOG.md**: lines P1–P5 for this session.
- **SESSIONS/2026-10-05_2123_EDT_cornillon-laptop.md**: the log for session `011ba28c` in `three-way_SST_error_analysis_manuscript`, started 21:23 EDT on 2026-10-05.

Not done:

- **DOCS/three_way_algebra.pdf** is still the old MacDown export. It predates both the `c_` change and this one, so re-export it from MacDown when you can.
- **STATUS.md** is not in the commit, and the handoff guard flagged that. I left it alone because a notation change in a DOCS note doesn't change where the project stands. If you're leaving for the day, tell me and I'll refresh its active thread.
- The `δ_{M_1,M_3x3}` explanations from P3 and P4 are in the session log only, not in the algebra doc.

RESPONSE COMPLETE

## P6 · 2026-10-06 12:50 EDT · is δ of |T_1 − T_3x3| > 0?

### Prompt

> Just to be sure that I understand, \delta(|T_{1} - T_{3x3}|) > 0

### Response

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_

#### Findings

Not quite. δ isn't an operation applied to the difference. δ is the difference, and it carries a sign.

```
δ_{M_1,M_3x3} = T_1 − T_3x3
```

For one matchup, it can be any of three things:

- **Positive:** the centre pixel is warmer than its 3×3 mean.
- **Negative:** the centre pixel is cooler.
- **Zero:** the field is uniform, or a straight-line gradient across the array.

So `δ > 0` is not generally true. The statements that are always true are about its size and its spread:

```
|δ_{M_1,M_3x3}|    ≥ 0
Var(δ_{M_1,M_3x3}) ≥ 0
```

- **The magnitude** `|δ|` is zero only when the centre equals the 3×3 mean, as in the uniform and straight-gradient cases.
- **The variance** `Var(δ)` across the N matchups is zero only if δ is identical in every matchup. Over a real ocean, with eddies, fronts and curvature, it is greater than 0.

**`Var(δ)` is the only form that enters the three-way equations**, and it is what makes a mismatch an unavoidable positive addition to some `σ̂²`.

**In the doc's terms:** the δ's are the signed differences in true SST between two scales, and each one appears in the equations only through `Var(δ)`.

RESPONSE COMPLETE

## P7 · 2026-10-06 12:53 EDT · mean |δ| > 0 because averaging smooths spikes

### Prompt

> The case I was giving is delta of the absolute value of the temperature at two different spatial scales. The larger scale tends to average out individual high and low values so if the absolute value is averaged over a large area spikes will be smoothed out...

### Response

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_

#### Findings

Yes, with one adjustment to where the absolute value goes.

**What you're describing is the average of |δ|, and it is greater than 0.**

```
⟨ |T_1 − T_3x3| ⟩ > 0
```

The angle brackets mean the average over the N matchups. A single pixel keeps its warm and cold spikes, and the 3×3 mean smooths them, so across many matchups the two usually disagree by some amount. The average of that disagreement is zero only if the ocean has no structure finer than about 3 km anywhere, which it does.

**The absolute value has to be taken of the difference, not of each temperature.** Applying it to each temperature first, `|T_1| − |T_3x3|`, changes nothing, because SST in kelvin is always positive. That expression is just `δ` again, and it still carries a sign.

**The signed mean is about zero.** Spikes are warm about as often as cold, so the centre pixel is not systematically warmer than its neighbourhood. Positive and negative values of `δ` largely cancel:

```
⟨ δ_{M_1,M_3x3} ⟩ ≈ 0
⟨ |δ_{M_1,M_3x3}| ⟩ > 0
Var(δ_{M_1,M_3x3}) > 0
```

That cancellation is why the three-way equations use `Var(δ)`, the squared counterpart of your average |δ|. The mean of `δ` would hide the effect.

**Your smoothing intuition, as an equation.** Averaging can only reduce the spread, so the 3×3 temperature varies less across matchups than the single pixel:

```
Var(T_3x3) ≤ Var(T_1)
```

If the mismatch is also uncorrelated with the 3×3 temperature, the mismatch variance is exactly what the averaging removed:

```
Var(δ_{M_1,M_3x3}) = Var(T_1) − Var(T_3x3)
```

That condition is the analogue of the doc's assumption 4 for `δ_{B,A}` and `T_A`. I'm stating it here as a condition, not as something I have tested.

#### Definitions

- **⟨ … ⟩**: the mean over the N matchups, as in the doc's notation table.

RESPONSE COMPLETE

## P8 · 2026-10-06 12:55 EDT · commit and push

### Prompt

> commit and push

### Response

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_

I committed and pushed `13a3c2f` to `main`, and the working tree is clean. It contains **LOG.md** and **SESSIONS/2026-10-05_2123_EDT_cornillon-laptop.md**: the log for session `011ba28c` in `three-way_SST_error_analysis_manuscript`, now covering P1–P8.

No other files changed since the last push. **STATUS.md** is still untouched and **DOCS/three_way_algebra.pdf** is still the old MacDown export, for the same reasons as before.

RESPONSE COMPLETE

## P9 · 2026-10-06 20:45 EDT · git pull

### Prompt

> git pull

### Response

Login expired · Please run /login

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; git pull 2>…]_

_[Bash: cd /Users/petercornillon/Git_Repos/three-way_SST_error_analysis_manuscript; J=~/.claude…]_
