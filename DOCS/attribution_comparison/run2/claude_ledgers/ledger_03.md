# Ledger 03 — reader group 03 (batch_11–batch_14)

## Files read

- `batch_11/2026-09-12_0738_CEST_cornillon-laptop_part1of2.md`
  - first: `## P1 · 2026-09-12 07:38 CEST · Validate the 2002 natural-neighbour parquet`
  - last: `## ⚙ Background event · 2026-09-13 17:45 CEST · Mount-retry job completed; nothing new`
- `batch_12/2026-09-12_0738_CEST_cornillon-laptop_part2of2.md`
  - first: `## P9 · 2026-09-14 08:22 CEST · Seven years; does AMSR-E error leak into the other σ?`
  - last: ``## P17 · 2026-09-17 12:05 CEST · Commit `main.pdf` and close the session``
- `batch_12/2026-09-26_0841_EDT_satdat1.md`
  - first: `## P1 · 2026-09-26 08:40 EDT · Pull, then re-raise the open asks`
  - last: `## ⚙ Background event · 2026-09-26 09:19 EDT · The pooled run finished`
- `batch_13/2026-09-26_1031_CEST_cornillon-laptop.md`
  - first: `## P1 · 2026-09-26 10:30 CEST · Where does the project stand`
  - last: ``## P3 · 2026-09-26 14:36 CEST · Commit and push; Peter moves to `satdat1` ``
- `batch_13/2026-09-26_1723_CEST_cornillon-laptop.md`
  - first: `## P1 · 2026-09-26 17:23 CEST · Pull`
  - last: `## P31 · 2026-09-27 00:00 CEST · Must claude-config be committed separately?`
- `batch_13/2026-09-26_1801_EDT_satdat1.md`
  - first: `## What changed in this repo`
  - last: `## What happened elsewhere, in one paragraph`
- `batch_14/2026-09-27_1138_CEST_cornillon-laptop_part1of2.md`
  - first: `## P1 · 2026-09-27 11:39 CEST · Watch MODIS_L2 for the Task #14 commit`
  - last: `## P28 · 2026-09-28 17:31 CEST · Hand over to MODIS_L2_Manuscript as a file`
- `batch_14/2026-09-27_1138_CEST_cornillon-laptop_part2of2.md`
  - first: `## P29 · 2026-09-29 22:13 CEST · Show the algebra in §3.2–§3.3`
  - last: `## P31 · 2026-09-29 23:13 CEST · d + e = B − A for perfect instruments`

Also consulted: `2_records/DECISIONS.md` (D13, D56–D61), `current_manuscript.tex`, `manuscript_2026-07-20.tex`.

## Ledger

| name (≤12 words) | first appearance | proposer | in current ms? | in baseline? | class | idea_c | work_c | a d r | prompts | evidence |
|---|---|---|---|---|---|---|---|---|---|---|
| Natural-neighbour AMSR-E lowers σ_AMSR-E by about 1%, others unchanged | 0912_0738-P1 | human (D56 rebuild predates batch); assistant validated | yes (§3.2, Table 3 "Nearest") | no | p | 0 | 85 | c - - | 0912_0738-P1, P10, P11; 0926_0841-P2–P4; 0926_1723-P2, P3, P5 | Peter asked for validation and the switch (0926_1723 P5); assistant measured per-year drops. "σ_AMSR-E falls in every year, and nothing else moves." (0926_0841 P3) |
| Natural-neighbour regridding screens out bad AMSR-E rows | 0912_0738-P3 | assistant | no (not stated as a finding) | no | i | 60 | 95 | c - - | 0912_0738-P3 | Unanticipated finding from a check Peter requested: dropped rows have AMSR-E−buoy sd 1.90 °C. "Natural-neighbour is **screening out bad AMSR-E**, not losing good AMSR-E" (0912_0738 P3) |
| AMSR-E longitude-branch mismatch in regridding, and its fix (lonfix) | 0912_0738-P2 | assistant (diagnosis); human (fix in archive) | only as the lonfix data generation | no | R | 0 | 90 | c - - | 0912_0738-P2; 0926_1723-P6–P30; 0926_1801 | Data-pipeline defect, not a manuscript idea; idea_c 0 because it enters only as data. "Found it — and it is not what either of us assumed." (0912_0738 P2) |
| 1 km MODIS three-way: σ_buoy drop transfers mismatch to AMSR-E | 0912_0738-P2 | human (asked for it); assistant interpretation | no (moved to second paper) | no | i | 40 | 90 | c - - | 0912_0738-P2, P3, P5; 0927_1138-P14, P15, P17 | Peter proposed the configuration; assistant supplied the transfer interpretation. "Your "second three-way" is Task #34, already started." (0927_1138 P14) |
| sd(MODIS − buoy) has a minimum at ~10 km scale | 0912_0738-P5 | assistant | no | no | i | 70 | 95 | c - - | 0912_0738-P5, P6; 0912_0738-P9, P10 | Peter asked for a comparison table; the minimum was an unrequested result. "**sd(MODIS − buoy) has a minimum at ~10 km.**" (0912_0738 P5) |
| Two MODIS-derived sources violate the independence assumption | 0912_0738-P5 | human (requested config); assistant (diagnosis) | no | no | p | 30 | 95 | c - - | 0912_0738-P5 | Assistant explained the collapse of sd(1−2). "Two MODIS-derived sources break the uncorrelated-error assumption outright" (0912_0738 P5) |
| Bootstrap interval far narrower than year-to-year spread (pseudo-replication) | 0912_0738-P6 | human (D12 concern); assistant measured | yes (orbit-block bootstrap, factor 1.1–1.2) | yes (sampling-only caveat) | p | 10 | 90 | c - - | 0912_0738-P6; 0912_0738-P9 | Concern pre-existed (D12); assistant supplied measured evidence. "The year-to-year spread is an order of magnitude wider than the bootstrap interval." (0912_0738 P6) |
| Keep full-dataset headline rather than clean low-latitude night regime | 0912_0738-P8 | human proposed clean regime; assistant argued against | yes (full-dataset headline kept) | yes (full headline) | p | 20 | 80 | c - - | 0912_0738-P6, P8; 0912_0738-P9, P10, P11 | Peter's argument (P8) tested and declined; framing outcome partly assistant's. "This is a sharper argument than the one I answered before, and it's testable." (0912_0738 P8) |
| Covariance c biases both satellite σ low and σ_buoy high | 0912_0738-P8 | assistant (algebra); D13 idea predates | yes (eq:tc_bias with c_AM) | partly (Monte Carlo, no algebra) | i | 30 | 90 | c c - | 0912_0738-P8; 0912_0738-P14 | Assistant wrote out D13's channel analytically. "It is D13, written out: both satellite σ biased low, σ_buoy biased high, all by the same c." (0912_0738 P8) |
| Wind-matched differential estimator Δc; direct estimator fails | 0912_0738-P9 | assistant | no | no | i | 50 | 95 | c - - | 0912_0738-P9 | Assistant designed wind matching to avoid stage-4 confound. "stage 4 removes daytime low-wind matchups, so an unmatched day/night contrast also compares high-wind against all-wind" (0912_0738 P9) |
| σ_AMSR-E and σ_MODIS anti-correlated across latitude | 0912_0738-P9 | assistant | yes (§6.4, eq:tc_identity explanation, later) | no | i | 50 | 90 | c - - | 0912_0738-P9; 0912_0738-P11 | Measured in answer to Peter's leakage question; ms later attributes it largely to the identity. "**σ_AMSR-E and σ_MODIS are anti-correlated, −0.93.**" (0912_0738 P9) |
| Satellite ordering exactly immune to correlated error c | 0912_0738-P10 | assistant | NA (no explicit statement found) | no | i | 80 | 95 | c - - | 0912_0738-P10 | Unrequested result offered alongside a framing ask. "the satellite ordering is **exactly immune to c**." (0912_0738 P10) |
| Upper bracket c ≤ σ̂_buoy² on correlated error | NA (predates batches) | NA | yes (eq:tc_upper) | NA | none | 0 | NA | - - - | 0912_0738-P10 | Used, not originated, in these batches; origin outside my batches. Quote: NA |
| Cloud-edge index survives and strengthens in tropics-night subset | 0912_0738-P10 | assistant (proposed test) | no | no | p | 30 | 95 | c - - | 0912_0738-P10, P11 | Assistant flagged the gap and ran it after approval. "The index **survives and is stronger** in tropics-night — that changes the Task #37 verdict." (0912_0738 P11) |
| Inversion as change of variables: pair variance raises two σ², lowers third | 0912_0738-P11 | assistant | partly (eq:tc_identity, variance redistribution §5.5/§6.4) | no | i | 60 | 95 | c c - | 0912_0738-P11; 0927_1138-P17; 0927_1138-P29 | Written into the algebra document unprompted. "each pairwise variance raises the σ² of the two sources forming it and lowers the third" (0912_0738 P11) |
| Recovered σ̂_A² equals Cov(A − M, A − B) | 0912_0738-P14 | human (asked derivation); assistant form | no | no | i | 50 | 95 | c c - | 0912_0738-P14 | Peter asked to derive σ̂_A²; covariance form is assistant's. "**`σ̂_A²` = Cov(A − M, A − B)** — each recovered variance is the covariance of the two" (0912_0738 P14) |
| σ_M² + σ_B² = Var(M − B) is an identity, not a finding | 0927_1138-P17 | human noticed; assistant identified identity | yes (eq:tc_identity analogue for A,M) | no | p | 40 | 70 | c - - | 0927_1138-P17, P19 | Peter's numeric observation; assistant reframed it. "Your arithmetic is right, but the equality isn't a finding: it holds exactly for any three sources and any data." (0927_1138 P17) |
| MATLAB reproduction of the published headline σ and N | 0912_0738-P10 | assistant | no (provenance only) | no | R | 0 | 95 | c - - | 0912_0738-P10, P11; 0926_0841 background event | Reprocessing check; no new idea. "your published headline and its exact matchup count, by an independent path." (0912_0738 P11) |
| Sub-cell clear fraction and std: low coverage biases MODIS cold | 0927_1138-P7 | human (Task #39); assistant tests | no (fields listed only, line 169) | no | p | 20 | 85 | c - - | 0927_1138-P3, P7–P12 | Peter proposed stratifying; assistant ran sign test and day/night split. "**The cold bias at low coverage is stronger at night**, as expected" (0927_1138 P12) |
| Winner's curse in picking smallest-σ bin as clear-sky floor | 0927_1138-P12 | assistant | no | no | p | 50 | 90 | c - - | 0927_1138-P12 | Methodological caution raised unprompted; reason for p: a check, not content. "**Picking the smallest of ~100 noisy bins biases the number low.**" (0927_1138 P12) |
| σ_buoy dominated by point-to-footprint representativeness | 0912_0738-P9 | human (baseline idea) | yes (§6.3 deciles) | yes | p | 0 | 85 | c - - | 0912_0738-P9; 0927_1138-P11 | Baseline idea (100/0); assistant added supporting numbers. Quote: NA |
| Scale algebra: s²(L), e², Cov(d,e); area terms land on differing source | 0927_1138-P14 | assistant; Peter's questions shaped it | partly (appendix sec:app_area_terms) | no | i | 50 | 90 | c c - | 0927_1138-P14, P18–P22; 0927_1138-P29–P31 | Peter raised correlation (P20) and sign (P30). "A term that appears in both pairs containing one source, and not in the third pair, lands entirely on that source." (0927_1138 P29) |
| Atmospheric error correlation length ~100 km implies c1 ≈ c50 | 0927_1138-P20 | human (question); assistant (literature number) | no | no | p | 30 | 90 | c - - | 0927_1138-P20 | Peter suspected atmospheric correlation; assistant separated ocean and atmospheric terms. "**3. The atmospheric correlation length is about 100 km, which supports `c1 ≈ c50`.**" (0927_1138 P20) |
| Paper stays three-way of all sources, AMSR-E as emphasis (D60) | 0927_1138-P13 | human | NA (framing) | no | none | 0 | 30 | - - - | 0927_1138-P13, P14 | Peter's framing decision; assistant recorded it. "my subtext would be that the focus is on AMSR-E with one possible caveat" (0927_1138 P14) |

## Notes

Not judged: 0926_1031 P1–P3 and much of 0926_1723 are status, logging and commit turns; I found no ideas in them. 0926_1801 is a cross-repo summary, with no prompt numbers. The manuscript text was checked by grep plus targeted reads, not read in full. So "in current ms?" = no can miss an idea worded differently.

Least sure:
- the ordering-immune row: NA, because I could not find it stated explicitly;
- the inversion change-of-variables row: whether the manuscript's identity discussion descends from it;
- the c-bias algebra row: the split against D13 and the baseline Monte Carlo;
- the 1 km three-way row: Task #34 originated before my batches;
- the scale-algebra row: whether the appendix's area terms are this derivation.

For the D60 framing row, work_c is a guess. The proposer of Task #39 comes from 0927_1138 P7 alone.
