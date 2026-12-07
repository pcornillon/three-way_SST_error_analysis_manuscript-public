# STATUS.md — `three-way_SST_error_analysis_manuscript`

Living snapshot of where the manuscript stands and what is actively in play.
Rewritten when the state changes, not appended to.
Last updated: **2026-10-01 22:05 CEST** (`cornillon-laptop`) — **the 1 km MODIS work is
splitting off into a second paper** (D61, D62): its own repository once this paper is ready
to submit, with a small R2019-vs-R2019M evaluation subset goingthe within-bin clip to `MODIS_L2_Manuscript`.
Task #41 found the 1 km MODIS cold tail is cloud: at night in fully clear 9×9 blocks buoy
minus 1 km MODIS is symmetric. `DOCS/three_way_algebra.md` is rewritten in scale-explicit
notation (Task #40). No manuscript text or reported number changed. See the first
subsection of the analysis thread.
Before that: **2026-09-30 23:30 CEST** (`cornillon-laptop`) — **Task #33 is done**
(`PCC-matchups_natural_lonfix/` exists; Task #38 is next, held only on how figures 1–8
are regenerated), and **Task #39's sub-cell screen is measured but not in the
manuscript**. Figure files are now named by content, not number; `PENDING-TASKS.md`
maps every open task to objectives O1–O4; D60 keeps the paper a three-way of all three
sources. See the first subsection of the analysis thread. No reported number changed.
Before that: **2026-09-26 09:25 EDT** (`satdat1`) — **the ten-year comparison is done
both ways, per year and pooled.** The pooled run under the manuscript's own single
ten-year clip gives **σ_AMSR-E 0.3737 → 0.3697 °C (−1.07 %)** with σ_MODIS and σ_buoy
unmoved at the fourth decimal, and — the more valuable result — **its nearest-neighbour
column reproduces the published pipeline exactly**: 2,959,813 pre-clip and **2,892,670**
post-clip rows, the headline N, at 0.3737 / 0.2701 / 0.2429 against the published
≈ 0.37 / 0.27 / 0.24. So the MATLAB path independently reproduces the external Python
pipeline's headline dataset row-for-row. **Nothing in the manuscript has been changed.**
Before that, the same morning: **ask 1 answered and executed: the per-year comparison, all
ten years, none failed** (D59). σ_AMSR-E falls 0.57–1.23 % on identical rows in every year; σ_MODIS and σ_buoy move
≤ 0.001 °C; shared inputs bit-identical in all ten. Results in
`ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.md`. **Two asks
remain open — 2 and 3 in the D56 section below; Peter is thinking about both.** One new
unexplained result: the AMSR-E rows the natural field gains step up ~7× between 2006 and
2008, which nothing in Task #32 or #33 predicts, and which is now a bullet under Task #32.
Before that: **2026-09-26 11:20 CEST** (`cornillon-laptop`) — read-only re-entry; the
three OPEN ASKS were re-raised and **none was answered**. Ask 1 gained two measurements
taken on `cornillon-laptop` and recorded in the D56 section: 128 GB RAM here, so the
pooled clip is not memory-bound, but the share reads at 3.7 MB/s, so the run belongs on
`satdat1`. Peter is picking the work up there. No analysis was run and no number changed.
Before that: **2026-09-26 09:10 EDT** (`satdat1`) — the D56 rebuild is **complete**:
ten years, 77,980,509 matchups, 14.4 GB in `PCC-matchups_natural/`, verified. Nothing in
flight. **Three open asks for the next session are in the D56 section of the active
thread, under OPEN ASKS**; Peter asked that they be carried here and re-raised from
`cornillon-laptop`.
Before that: **2026-08-06 12:40 EDT** (`cornillon-laptop`) — Task #14 opened and its
Experiment 1 run; see thread 3 of the active thread, and the addition to thread 1.
Before that: **2026-08-03 16:05 EDT** (`satdat1`) — the spine-folder restructure
(`claude-config` Task #19, D21–D30). Before that: the 2026-07-31 migration to the
shared project standard and a merge that brought in Task #12 from `cornillon-laptop`.
Nothing about the science changed in either; no reported number has been touched.

---

## Equation (7) now carries the covariance terms (D38, 2026-08-20)

Equation~(7) is written in its general form with $c_{AM}$, $c_{AB}$, $c_{MB}$ and the text
then sets all three to zero to reach Equation~(8). This was Peter's call and its real gain
is disclosure: **the two-sided bracket of §7.1 requires $c_{AB} = c_{MB} = 0$, and that
requirement previously appeared nowhere in the manuscript.** It is now stated where the
assumption is made, together with the note that it is untested. §6.6's opening no longer
restates the assumption in prose, and §7.1 no longer asks the reader to retain a term
Equation~(7) did not contain. No number changed; Equations~(8)–(10) untouched; numbering
unchanged. Build clean at **29 pages**.

**Note against D11 (2026-08-23).** No live text now claims all three σ are stable over
[2.5, 4.0]: §6.4 says σ_AMSR-E decreases markedly while σ_MODIS and especially σ_buoy are
far less sensitive, and Figure 2's caption no longer carries the blanket claim, that
sentence having been analysis rather than description. **D11's choice of 3σ still holds** —
it rests on the collapse below 2.0, which remains in the body — but D11's one-line summary
is now a simplification of what the manuscript says.

**Equation layout and subscripts settled (D40, 2026-08-23).** Equations~8 and~10 are now one
equation per line, matching Equation~7; Equation~11 stays a single statement because it is a
chain rather than three equations. **Fifteen literal `\sigma_{AMSR-E}`-style subscripts in §7
were typographically wrong** — math italic with the hyphen rendering as a *minus sign*, so
the subscript read as "AMSR minus E" — and now use the acronym macros. Equation~10's bare
$c$ became $c_{AM}$, a leftover from before D38.

**"Platform" disambiguated (D40).** §6.4's "the platform … filters" meant the **in-situ
platform type**; the word is used in two senses in the paper and the bare form was the
outlier. Fixing that clause exposed two further errors in it: the cool-skin *correction* was
listed as a filter, and the missing-SST/wind filter was omitted. The clause now matches
Table 1's four filter rows. "-type" was added to the two in-situ uses and **withheld from
seven others** where the sense is the spacecraft or a compound.

**Notation settled (2026-08-20), in two steps.** The `SST_{AMSR-E}` form is retired (D39):
all 12 live uses became the symbols `A`, `M`, `B` of Equation~(6), the document having
already chosen that convention 58 uses to 12. The σ subscripts are the deliberate exception
— 139 uses, where the subscript is a label rather than an operand. The iterative-clip
display, previously the only unnumbered one in the manuscript, is now **Equation~(9)**,
which shifts `tc_bias` to (10) and `tc_identity` to (11); verified that no equation number
is hard-coded anywhere, so nothing else moved.

**Table 2's header settled earlier the same day:** Table 2's `σ(A−B)` header stays as it is. Counting live
uses gives **15** short-form against **3** long-form, all three of the latter in §6.7, so
the table matches the document's convention and the shorthand is already defined in §6.3.
Peter's decision: leave it entirely alone.

**Access:** co-author invited with **read** permission on
2026-08-14, id 329210545, pending acceptance.

## Manuscript state

- **In progress: Task #38, the swap to the natural-neighbour `_lonfix` matchups (D63).**
  Every number, table and figure is regenerated in MATLAB on `cornillon-laptop`, from the
  local copy in `~/Data/three-way/`; the Task #32 coverage step is diagnosed in parallel.
  Step 1, the inventory, is done (2026-10-08):
  `ISSUE_ANALYSES/lonfix_regeneration/README.md` lists what has a script and what does not.
  Step 2 is done: the filtered, preclip and cloudbin tables are built from `_lonfix` in
  `~/Data/three-way/lonfix_derived/`. Post-clip N is 3,011,919 against 2,892,670; the gain
  enters at the missing-value stage through the wind column, which the longitude fix
  restored (diagnosed 2026-10-08; legitimate). Step 3, Tables 2, 3, 4 and ΔT_3x3 on
  `_lonfix`, is run: headline 0.370 / 0.270 / 0.243 °C. Table 2 uses all ten years (D65).
  All twelve rendered figures now have a MATLAB script and are regenerated in
  `ISSUE_ANALYSES/lonfix_regeneration/figures/` (not installed). Figure 8 (cloud proximity)
  does not reproduce the published values even on v2, and its abstract-level numbers move
  (≈ 0.29 → 0.38 becomes ≈ 0.27 → 0.37 °C); Figure 1's kurtosis goes from 17 to 12. The published Figure 6 was drawn after the diurnal cut, so it does
  not show the warming the cut removes; a pre-cut version is made.
  D66 (2026-10-08): the study period is now Sep 2002 – Aug 2011; everything has been
  re-run on it with `run_lonfix_all.m` (README "Step 5"; the earlier `_lonfix` numbers there
  are for the full record). Open: Table 2 vs Table 4 N differ by a few matchups per region;
  Figure 6 (`wind_speed`) goes to the before-cut version; Figure 8 (`cloud_proximity`) uses
  the within-bin clip (D67) until Arup's code for the published figure arrives (Peter asked
  him, 2026-10-09); Claude then runs it on v2 and finds where it departs. The unscripted text numbers are computed
  and settled (D68 for §6.7, D69 for §5). Next: the `.tex` update, section by section with
  an old → new change list. **Done 2026-10-09** (session `edc1aecf`): the manuscript
  is on `_lonfix`, D66 period; change list in `ISSUE_ANALYSES/lonfix_regeneration/tex_change_list.md`.

- **Stage:** complete working draft. All eight body sections (`LATEX/sections/01`–`08`),
  backmatter and acronyms are written; all eight figures are present and referenced;
  `LATEX/bib/refs.bib` is populated; `LATEX/main.pdf` builds clean (exit 0, no errors)
  and is committed, with citations resolved as of 2026-08-03.
- **§6.3 now carries the representativeness term (Task #44, 2026-10-07).** `eq:tc_model`
  gives the buoy its own true SST, `T_j + δ_j`; `eq:pair_var` holds `c_AM` and `σ_δ²`
  under two stated assumptions; `eq:tc_solution` defines the hatted estimates; and
  `eq:tc_bias`, moved from §7.1, now reads `σ̂_buoy² = σ_buoy² + σ_δ² + c_AM`. §7.1's
  bound paragraph and representativeness paragraph and §8's "only through their sum"
  were brought into line the same day; the 0.15 °C buoy case is now `c ≤ 0.037`.
- **Git:** branch `main`, remote `origin` on GitHub
  (`pcornillon/three-way_SST_error_analysis_manuscript`).
- **Analysis provenance.** The σ values, the Table 1 filter-cascade counts, the
  cloud-edge bins and the correlated-error percentages all come from an **external
  Python notebook that is not in this repo**. Any request to re-derive or change one of
  those numbers has to go back to that source.
- **Loose ends before submission**, all deliberate rather than forgotten:
  - superseded prose blocks remain commented out (`%`) beside the current wording in
    `06_methodology.tex` and `07_results.tex`;
  - a few `\sout{}` struck fragments remain, e.g. the "beyond ±5σ" clause in 6.4 —
    these now *render* as struck, since `ulem` is loaded (2026-08-03);
  - journal metadata is still placeholder (`\doinum{10.3390/------}`,
    `\pubvolume{xx}`, dates "date") — normal pre-submission;
  - `LATEX/main.pdf` is committed but should be regenerated before anything relies on a
    cross-reference.

## Headline numbers

`_lonfix`, D66 period (Sep 2002 – Aug 2011), as in the manuscript since 2026-10-09.

| Estimator | σ_AMSR-E | σ_MODIS | σ_buoy | N |
|-----------|---------:|--------:|-------:|--:|
| Iterative-3σ (headline) | 0.370 | 0.270 | 0.243 | 2,948,911 |
| Unclipped | 0.444 | 0.312 | 0.235 | 3,012,727 |
| MAD-based | 0.360 | 0.266 | 0.174 | 3,012,727 |
| Gentemann 2014 (L3) | 0.28 | 0.38 | 0.20 | 178,353 |

Bootstrap 95% CIs are currently reported as **width ≲ 0.002 °C** (§6.5 / §7.1).
Correlated-error bias at r_AM = 0.2: σ_AMSR-E −8%, σ_MODIS −14%, σ_buoy +18%
(§6.6 / §7.6).

## Verified — the independent MATLAB cross-check

The Python pipeline has been reproduced independently in MATLAB (D17), from the raw
matchup parquet files, and it holds:

- **The filter cascade (Table 1) reproduces exactly at every stage** —
  45,472,832 / 5,684,548 / 3,899,026 / 2,959,813 / 2,892,670.
- **Table 2 reproduces exactly to all three printed decimals** for every computed
  column — Iterative-3σ All/Day/Night, Unclipped, MAD: σ_AMSR-E
  0.374/0.407/0.349/0.471/0.363; σ_MODIS 0.270/0.260/0.278/0.312/0.269; σ_buoy
  0.243/0.249/0.236/0.235/0.169. The Gentemann column is literature, not recomputed.
- **One discrepancy was found and corrected: the day/night counts.** The draft's
  ≈1,167,000 / ≈1,725,000 were not a rounding of the real split and could not be
  reproduced by any day/night boundary — the local-hour distribution is bimodal with
  an empty gap, so the boundary is irrelevant to within a few hundred. The day/night
  **σ values** pin the method down exactly: global iterative-3σ clip, then split on
  `is_day` (local hour ∈ [6,18)). The true split is **1,162,690 day / 1,729,980
  night**, summing exactly to 2,892,670. Table 2's headers and the surrounding text in
  `07_results.tex` were corrected, with a red note asking Arup to trace the origin of
  the old figures in the Python pipeline. An alternative "split-then-clip-each-stratum"
  method gives 1,169,935 / 1,724,893 but different σ, so it is *not* what produced the
  reported values.

The reusable toolset is in `ISSUE_ANALYSES/Matlab/` (flat, per D22), indexed by
`ISSUE_ANALYSES/Reproduce_manuscript_tables/README.md`: `three_way_sigma.m`,
`iterative_clip.m`, `build_preclip_matchups.m`, `combine_matchups.m`,
`filter_matchups.m`, `replicate_table2.m`.

## What the orbit-position work has established

A genuinely new finding, not yet in the manuscript and not yet proposed for it:

- **The AMSR-E − MODIS difference depends on where in the orbit a pixel sits.**
  Averaging A − M over all pixels of 100 random 2004 orbits shows an across-track
  (scan-position) bias gradient plus along-track/latitude structure, strongest on the
  **ascending (day) pass, ~70°S–10°S** (Task #5). Aqua is an afternoon satellite
  (ascending-node crossing ≈ 13:30 local), so ascending is daytime — which points at a
  solar/thermal cause: residual diurnal warming, cool-skin, sun-glint geometry across
  scan, or MODIS solar-geometry atmospheric correction. **Not yet confirmed against the
  matchup local-solar-time column.**
- **The two instruments separate almost cleanly** in the filtered matchups (Task #6.2).
  Decomposing the latitude-adjusted across-track profile about nadir: **A−B is 92%
  odd** (antisymmetric, zero at nadir — a conical-scan signature, so AMSR-E) and
  **M−B is 97% even** (symmetric in |scan angle| — path length / view zenith, so
  MODIS).
- **And it lands on the three-way σ itself (Task #12, 2026-07-29/30).** Partitioning the
  orbit-position grid into six σ-homogeneous regions and cutting the filtered matchups
  into 6 × 4 = 24 region × season subsets gives the sharpest statement of the effect so
  far: **R5 vs R6 — same latitudes, same season, same local time, opposite half-swath —
  gives σ_AMSR-E 0.447 vs 0.628 in JJA**, with mean A−B flipping from −0.174 to
  +0.255 °C. σ_MODIS is the stable member (0.147–0.313) and varies inversely to
  σ_AMSR-E. Two independent computations (pooled per-bin accumulators, and re-reading
  `matchups_filtered.parquet`) agree to 3 × 10⁻¹⁵ °C, and the same machinery over the
  whole grid returns 0.3737 / 0.2701 / 0.2429 — the manuscript headline. No stratum
  produced a negative recovered variance.
  **Read the caveat in `RESULTS_region_season_sigma.md` before quoting any of it:** the
  map those regions were drawn on has **orbit-position axes, not lat/lon**, so they are
  latitude-band × day/night-branch × scan-position boxes with no longitude constraint
  at all. **And the seasonal cut inherits D20** — DJF is a month-of-year composite, so
  the season labels are not meteorological seasons until that is settled.
- **Why this bears on the bootstrap.** With `σ_A² = ½(V_AM + V_AB − V_MB)`, a
  deterministic across-track bias `b(x)` carried by one instrument inflates **only that
  instrument's** σ, by `Var(b)`, leaving the other two unchanged — a systematic error
  reported as random. The measured Var(b) (A−B 0.00085 °C², M−B 0.00018 °C²) imply
  σ_AMSR-E 0.37 → 0.3689 and σ_MODIS 0.27 → 0.2697. Those shifts are **comparable to
  the entire quoted bootstrap CI width**, which is exactly Task #2's point — while
  being, in absolute terms, an order-10⁻³ effect.

## Wind is not sufficient for Figure 8's southern cycle — Task #25 (2026-08-14)

Peter asked whether Figure 8's top panel would keep its seasonal shape without R6.
Measured over 60°S–10°S, σ_AMSR-E by month of year (R6 is 6.4 % of all matchups but
**17.1 %** of this band):

| subset | amplitude |
|--------|----------:|
| all | 0.107 |
| no R6 | 0.062 |
| night only | 0.050 |
| day only | 0.158 |
| day, no R6 | 0.096 |

**Answer: no, but the cycle survives.** Removing R6 flattens the amplitude by **42 %**,
yet the winter maximum stays, in phase, and is present **at night** where R6 cannot
contribute at all. It is not an R6 artefact.

**And wind alone does not account for it — established properly in Task #26.** The earlier
argument here ("wind is day/night symmetric") was **wrong on its premise** and Peter caught
it. Our two branches differ by ≈2.2 m/s in mean wind, but that is our own §6.2 filter: 45 %
of night matchups sit below 6 m/s against 0 % of day matchups, and flooring both at 6 m/s
closes the gap to 0.05–0.10 m/s.

**This is now Figure 6 in §7.2** (`fig06_wind_matched_day_night.pdf`, from
`plot_wind_matched_day_night.m`), placed in the wind-speed section because that is where
the diurnal-warming argument already lives. The mechanism is deliberately not named there;
the text points forward to §7.4 and §8.

**The correct test holds wind fixed, and the difference persists**: at every matched wind
bin, daytime σ_AMSR-E exceeds night-time by **+0.032 to +0.113 °C**. No wind dependence of
any shape can produce that. σ rises with wind on both branches, confirming Tsamalis.

**But the excess is almost entirely R6** (2026-08-14, answering Peter). Removing that one
stratum drops the gap to **+0.014 / +0.010 / +0.025 °C** in the three well-populated bins
and reverses its sign in the two sparsest — **R6 carries ~80 % of the gap while holding
17 % of the band's matchups.** This **contradicts Task #25's** "the daytime excess is
broader than R6", which compared a wind-floored day series against an *unfloored* night
series and so was still contaminated by the wind confound. **Do not cite that amplitude
comparison.** The corrected result is the stronger one: the daytime penalty is concentrated
in one corner of the swath, which is what makes viewing geometry plausible and geophysics
not.

Three components, only the first of which Tsamalis covers: a day/night-symmetric seasonal
cycle (≈0.050) consistent with wind; a daytime-specific seasonal excess roughly doubling it
outside R6; and a left–right asymmetry within that excess, concentrated in R6.

## Tsamalis: thresholds verified, manuscript corrected, and one live question — Tasks #23, #24

**Task #23 closed.** Peter supplied the PDF; text extracted with `gs -sDEVICE=txtwrite`.
The thresholds, verbatim from the abstract: **ideal ≥ 500 triplets; below 200 the random
uncertainty is underestimated on average; at about 100 or fewer the solution becomes
numerically unstable.** §6.5 and §7.1 now state the limits instead of asserting compliance,
and §7.4 carries a caveat that Figure 6's sparsest cells sit at the instability limit and
are likely underestimates. **Floor left at 100 per Peter.**

**Task #24 open, and it touches a claim Peter already distrusted.** Tsamalis attributes
AMSR-E's day/night σ difference to **wind-speed dependence, not diurnal warming** —
"AMSR-E increases by up to 50 % between low and high wind speeds", while AATSR *decreases*
slightly. §7.1 currently attributes the same difference to residual diurnal warming, with
Peter's own red comment above it saying he does not believe that argument. Tsamalis
resolves it, explains why a 6 m/s cut cannot help (it selects the high-wind cases where
AMSR-E is worst), and independently explains both the IR/MW contrast of Task #19 and the
day/night-*symmetric* part of the southern anomaly. It does **not** explain the day-only
left–right asymmetry, which remains geometric. **Suggested edit drafted, not made** — it
changes a scientific attribution.

## Superseded — the pre-verification note

## Open question with manuscript exposure — Task #23

**The Tsamalis (2022) sample-size citation may not cover Figure 6.** §6.5 claims our data
are "well above the required threshold in **every stratum reported**", and §7.1 says the
requirements are "comfortably exceeded" — **neither states the threshold**. The smallest N
by analysis: 2,892,670 global; **23,795** for the 24 region × season strata; **100** for
Figure 6's 2°×2° cells, stated as the display floor in both text and caption; and **no
floor stated at all** for the §7.3 cloud-edge bins or the §7.5 Hovmöller.

The threshold **could not be verified** — ScienceDirect 403s, and Crossref, OpenAlex,
Semantic Scholar and the author's Zenodo deposit carry no abstract. A search summariser
gives ≥500 ideal / <200 underestimates / ≤100 numerically unstable, **uncorroborated and
not to be written into the manuscript**. If those figures are right, Figure 6's floor sits
exactly at the instability threshold and cells between 100 and 200 underestimate σ — the
direction that matters, since those maps are used to say where each instrument is worst.
**Needs Peter's journal access.**

## Active thread — shared state

**Latest (2026-12-05 15:10 EST, session `53e9bf11`, `cornillon-laptop`, P1181).** Task #81 opened: Figure 5 with
buoy winds only (`ISSUE_ANALYSES/insitu_wind/wind_matched_insitu.pdf`). Only 46,266 headline matchups have a buoy
wind, mostly tropical moorings, so only 6–10 m/s has both branches. 2026-12-06 (P1182): no
row-matched files (Peter); night-only comparisons with AMSR-E wind done — on the same matchups the two winds give
σ within about 0.01 K. **Resume here:** the 2002 rounding test on satdat1; #81 open until Peter moves on.

**Latest (2026-12-02 20:48 EST, session `53e9bf11`, `cornillon-laptop`, P1178).** #80 done: all ten 63-column
files are on the share, each `cmp`-identical to the laptop copy; the old ones are in the share's
`pre_selfcontained/`. **Resume here:** the 2002 cloud-water rounding test (#79) runs on satdat1 — Peter starts
that session (`clw_unrounded.m`, `MatchupDir` option if satdat1 has no local 2002).

**Latest (2026-12-02 14:00 EST, session `53e9bf11`, `cornillon-laptop`, P1173).** The share mounts again from
.13. #80: the share's 60-column files moved to its `pre_selfcontained/`; the 63-column laptop files are being
copied and `cmp`-checked (`~/Data/three-way/pcmask1c_derived/copy_share_selfcontained_2026-12-02.txt`). 2002–2010
are copied and `cmp`-verified (2010 at 22:18 UTC). **2011 failed**: the share dropped during the copy
(`fchmod failed`), so the share has no `matchups_2011.parquet` at all — only the 60-column one in
`pre_selfcontained/`. Rerun 2011 alone (cp + cmp from `~/Data/three-way/PCC-matchups_natural_pcmask/`). #79: MODIS − buoy by vapour and cloud water done (`modis_buoy_by_vapor_clw.pdf`:
M − B cools to about −0.18 K above 0.04 mm cloud water). The 2002 rounding test (`clw_unrounded.m`) is verified
on 20 orbits but too slow over the VPN. **Resume here:** check the copy log for ten OKs and update
`ISSUE_ANALYSES/selfcontained_matchups/README.md`; run the 2002 rounding test where Peter says.

**Latest (2026-11-29 22:39 EST, session `eaac935a`, `cornillon-laptop`, P1163).** #79: σ per stored cloud-water value
(σ_AMSR-E falls from 0.35 to about 0.25 K as cloud water rises; `sigma_by_clw_per_value.pdf`) and σ by vapour within
15° latitude bands (`sigma_by_vapor_lat.pdf`: σ_AMSR-E falls and σ_MODIS rises with vapour inside every band). Notes
in `ISSUE_ANALYSES/amsre_water_vapour/README.md`, "Task #79". **Resume here:** when the share mounts, copy the
63-column files (#80) and run the 2002 cloud-water rounding test (#79, Peter said yes); MODIS − buoy by vapour and
cloud water (#79).

**Latest (2026-11-29 19:30 EST, session `eaac935a`, `cornillon-laptop`, P1162).** #80: the ten laptop source
files are now self-contained, with 63 columns (`conv_modis_sst_cs`, `n3x3_nan`, `in_cloudbin`), verified against
the cached tables. The share copy is still 60 columns: it would not mount; copy and `cmp` when it does.
#79: three-way σ by vapour done (σ_AMSR-E 0.42 → 0.26 K, σ_MODIS 0.21 → 0.35 K, σ_buoy 0.32 → 0.18 K across the
vapour deciles; confounded with SST and latitude). **Resume here:** the share copy (#80); Peter's cloud-water grouping
(#79); Peter's call on a cloud-water rounding test of 2002 (needs the share).

**Latest (2026-11-29 10:50 EST, session `eaac935a`, `cornillon-laptop`, P1155–P1160).** "The current version" now
has a name, `pcmask1c`, defined in `CLAUDE.md` "The matchup dataset": the ten `PCC-matchups_natural_pcmask` files and
the manuscript built from them, without the vapour correction. #78 waits on Peter's talk with Chelle Gentemann.
Task #79 opened: AMSR-E − buoy by vapour (done, 20.2 M rows; lowest decile +0.21 K) and the cloud-water histogram
(done). **Resume here:** Peter picks a cloud-water grouping from `ISSUE_ANALYSES/amsre_water_vapour/clw_histogram.pdf`;
then A − B by cloud water, MODIS − buoy, and the three-way σ by vapour and cloud water (#79). Also open: making the ten
files self-contained (three more columns; about 45 min of runs, not started).

**Latest (2026-11-23 18:49 EST, session `eaac935a`, `cornillon-laptop`, P1148–P1149). Task #75 data in place.**
The laptop's ten `PCC-matchups_natural_pcmask/matchups_yyyy.parquet` now match the share byte for byte
(originals in `pre_vapor/`), with all four vapour columns and unchanged row counts. The correction is non-zero
for 9.9 % of the headline set (mean −0.0055 K), concentrated poleward of 40° (91 % of 60–50°S, mean −0.11 K);
every row with an AMSR-E SST has one. Numbers in `ISSUE_ANALYSES/amsre_water_vapour/README.md`.
**Then (P1152):** #78 started: generation `pcmask1v` built and the headline rerun (σ 0.319 / 0.271 / 0.232 K,
was 0.317 / 0.270 / 0.233). The correction makes AMSR-E 0.12–0.22 K cold against buoys and MODIS below 9 mm,
where it was within 0.1 K. **Resume here:** #78 is `blocked` on Peter's call (apply, drop, or check Gentemann's
Eq. 3 first); `ISSUE_ANALYSES/vapor_corrected_regeneration/README.md`. Nothing in the manuscript has changed.
#75 item (2) is held until #78 settles.

**Latest (2026-11-23 15:28 EST, session `b8c3a886`, `satdat1`). Task #75 extraction and merge done.** The share's ten
`PCC-matchups_natural_pcmask/matchups_yyyy.parquet` now carry `l2eqa_amsre_water_vapor`,
`l2eqa_amsre_cloud_liquid_water`, `l2eqa_amsre_vapor_correction` and `l2eqa_amsre_vapor_correction_nearest`
(originals in `pre_vapor/`; every original column verified identical, row counts unchanged). Split run:
`satdat1` 2002–2005 and 2008–2009, the laptop 2006–2007 and 2010–2011; every year 0 failed orbits (laptop
2011 aside: after AMSR-E ended) and checks at the half-step limits. Numbers in
`ISSUE_ANALYSES/amsre_water_vapour/README.md`, "Run on satdat1". Laptop copies refreshed 2026-11-23 (entry above).

**Latest (2026-11-21 18:19 EST, session `3eea003d`, `cornillon-laptop`, P1107). Brahim's review.**
The Gentemann (2014) low-vapour correction is applied neither by RSS nor here (D99). Trend paragraph
added to §6.5 (`%P1107`, #76 `blocked` on Peter's reread). Clipped matchups analysed, not for the
paper (#77, `ISSUE_ANALYSES/clipped_matchups/`). P1108 (2026-11-22): the correction is to be applied,
regridded from the native samples, as columns in the matchup files (D100). **Resume here:** the `satdat1`
run of `extract_amsre_vapor` + `add_vapor_to_matchups` (#75); then #78 (P1110, Peter's go-ahead): a new
generation in `matchup_source.m`, refresh the laptop copies, regenerate every number with the correction,
and an old-vs-new headline table; then the clause and the σ-by-vapour analysis.

**Latest (2026-11-05 21:54 EST, session `466d9cfa`, `cornillon-laptop`, P739).** The laptop's
ten source files are also trimmed to the AMSR-E record (Jul 2002 – Oct 2011; 808,552 Nov–Dec 2011
rows, without satellite values, moved out; untrimmed file in `pre_trim/`); no paper number changes
(D66). P740: the laptop files were copied to the orbit share, all ten SHA-1 identical (share originals
in its `pre_buoy_id/`; `run_2026-11-05_copy_to_share.txt`), so both copies match. No footnote on
the SST-scaled MODIS error (P744). P749 (2026-11-06): every lower-bound claim
withdrawn (D89, Task #66): the σ are correct to the extent the assumptions hold, and the satellite
values are bounded above only; `fig:correlated_sim` now spans r_AM −1 to 1. P751: the data do give
sign-free lower limits after all (σ_A ≥ 0.24, σ_M ≥ 0.175 °C; D89 correction note). P757 (2026-11-07):
they are in the paper (D90, #67 `done`; `eq:tc_lower`, `%P757`); P758 added their bootstrap SD, the
stratum values and a lower-bound column in the night-time table (#68 `done`, `%P758`). P769: the paper says "estimated", not "recovered", for the three-way
values (D91, `%P769`). **Resume here:** Peter's reread of
the `%P757`/`%P758` passages and Peter's
reread of the `%P749` passages (#66 `blocked`) and of the regenerated text (#65 `blocked`).

**Earlier (P738).** The ten source
matchup files on the laptop now carry `buoy_id` (iQuam `platform_id`; originals in `pre_buoy_id/`);
the `satdat1` orbit-share copy does not yet. §6.1 now says only that each matchup carries the ID;
the `σ_MODIS` local-winter sentence is limited to 30°N–60°N; the Hovmöller figure is redrawn.

**Latest (2026-11-05 night, session `466d9cfa`, `cornillon-laptop`). Overleaf is synced (400ddad).
Peter answered the `satdat1` asks (P737):** σ_buoy ≈ 0.23 and the 0.39 bound kept; the
bootstrap sentence reworded; every `pcmask1c` table now carries a `buoy_id` column (iQuam
`platform_id`), rebuilt on the laptop with counts identical to `satdat1`; §6.1 sentence redrafted
to say so; Hovmöller figure redrawn (wider profiles, 25° lines). **Resume here:** Peter decides
the 60°N–70°N / 70°N–80°N `σ_MODIS` winter sentence (differences 0.8 and 1.5 SD, not
significant) and accepts or edits the §6.1 draft; then his reread. #65 stays `blocked` on that.

**Latest (2026-11-05 evening, session `7decf036`, `satdat1`). Task #65 rerun as `pcmask1c` (D88) is
done on `satdat1`, and the manuscript is regenerated on it (`%P734`).** The matchup files were on
`satdat1` after all, on the orbit share (symlinked to `~/Data/three-way/PCC-matchups_natural_pcmask`;
key counts equal the laptop's export). One per buoy per orbit by iQuam ID removes 29.9 % (was 25.7 %):
495,187 triples; σ 0.317 / 0.270 / 0.233 °C; upper `σ_AMSR-E` 0.39; orbit/matchup bootstrap factor
1.15–1.17 global, ≈ 1.0 for map cells; crossover `r_AM` ≳ 0.30 unchanged. Change list in
`ISSUE_ANALYSES/buoy_id_iquam/README.md` "Done on `satdat1`". **Not pushed to Overleaf**: `satdat1`
has no Overleaf token, so `./overleaf.sh pull` was not run before editing either. **Resume here:**
on a machine with the token, `./overleaf.sh pull` then `./overleaf.sh push`; Peter rereads and
answers the P734 claim asks (σ_buoy ≈ 0.23, upper bound 0.39, the bootstrap-factor sentence, the
60°N–70°N winter difference).

**Latest (2026-11-05 late afternoon, session `466d9cfa`, `cornillon-laptop`). Task #65 is
reopened in substance by D88: "same buoy" becomes the iQuam `platform_id`, recovered by an exact
join (tested on September 2005: every matchup matched; 7 % of `pcmask1b` matchups are same-ID
repeats the 1 m/s track rule missed). Code for generation `pcmask1c` is written but unrun.
**Resume here (superseded by the paragraph above):** `satdat1` downloads iQuam and matches the buoy-report keys the laptop exported
to Dropbox (P733); then the laptop runs `pcmask1c` — `ISSUE_ANALYSES/buoy_id_iquam/README.md`
"Full run — split between `satdat1` and the laptop". The manuscript is still on `pcmask1b`.

**Latest (2026-11-05 afternoon, session `466d9cfa`, `cornillon-laptop`). Task #65 (D87) is done
here — `satdat1` asked for a login — and the manuscript is regenerated on `pcmask1b`: one matchup
per buoy per orbit after one per satellite cell.** 524,662 triples; σ 0.318 / 0.271 / 0.235 °C;
kurtosis ≈ 12; orbit/matchup bootstrap factor 1.2; correlated-error crossover `r_AM` ≳ 0.30; both
70°S–60°S branches and five band–season strata below 500. Change list in
`ISSUE_ANALYSES/one_per_buoy_per_orbit/README.md`. **Resume here:** Peter rereads the revised
text and answers the P727 asks; #65 is `blocked` on that, #64 still `doing`.

**Latest (2026-11-05 midday, session `466d9cfa`, `cornillon-laptop`). Task #65 (D87) is handed
to `satdat1`: one matchup per buoy per orbit, after one per satellite cell, then every figure and
number regenerated again.** A drifter's hourly reports cross into the adjacent L2eqa cell within
the ±3 h window, so after D85 one buoy still gave 2–3 correlated matchups per pass. On `pcmask1`
the filter keeps 525,043 of 706,326 (σ 0.3184 / 0.2714 / 0.2352 °C against 0.3197 / 0.2680 /
0.2391; orbit-bootstrap SD unchanged). The filter, generation `pcmask1b` and every hook are
written and committed; the build and everything after it are not run. **Resume here:** the step
list in `ISSUE_ANALYSES/one_per_buoy_per_orbit/README.md`. Also this morning: the cascade puts
missing data before the 3×3 screen (D86; tables and σ unchanged), and the Discussion says our buoy
σ is "close to" the AATSR studies' (P717). Task #64 stays `doing` until Peter has read the text.

**Latest (2026-11-05 early, session `466d9cfa`). The headline is now one matchup per satellite
cell (D85, Task #64), and the manuscript has been regenerated on it.** Generation `pcmask1`:
706,326 triples (was 2,484,326); σ 0.320 / 0.268 / 0.239 °C (A / M / B; was 0.321 / 0.269 /
0.232); bracket unchanged at two decimals; `r_max` 0.40. Every data figure is redrawn and
installed (map 5° cells, Hovmöller 5° × 3 months, no red triangles); every number in the text and
tables is re-derived and revised in place with `%P716` comments; PDF rebuilt. Bootstraps resample
whole orbits (Task #63); the orbit/matchup factor is now ≈ 1.5. Runs and change list:
`ISSUE_ANALYSES/one_per_satellite_cell/README.md`. **Next:** Peter reads the revised text,
especially the claims whose substance moved (σ_buoy 0.23 → 0.24 against Gentemann's 0.20 and the
AATSR buoy values; the `fig:correlated_sim` crossover 0.15 → 0.25; the sample-size paragraph, where
the daytime 70°S–60°S band now holds 361). Task #63 stays blocked on the triangle rule.

**Latest (2026-11-03, session `466d9cfa`).** Tables 1–3 are back inside the text column (Table 2
at `\footnotesize`). Figures 1–4, 6–8, 10 and A11 are redrawn on smaller canvases with larger
type, about 7.5–8.5 pt in print; no data changed. Four passages that report results moved from the
Discussion to Results (the `σ(A−M)`/`f_A` band values, Figure 10 and its numbers, the local
winter/summer contrasts, the MODIS band ranges), stubs left behind (LOG P669). **Peter is
rereading Results and Discussion end to end** and will judge placement there. The text below this
paragraph predates all of this and still needs folding into one current section (item 6).

**Later the same session (2026-11-03/04).** "Cloud edge" is gone from the build in favour of
nearby cloud / the vicinity of clouds; Section 6.4 now opens with the test, not the result, and
5.2.2 says the 3×3 screen does not remove all cloud-contaminated matchups (LOG P681). Task #61
asks whether the invalid 1 km fraction measures nearby cloud better than the 3×3 NaN count: on
the 3×3 and on the centre cell it does not (the observed sd(MODIS − buoy) is flat in it below
0.8, while it rises 0.355 → 0.458 °C with the NaN count; `ISSUE_ANALYSES/cloud_fraction_1km/`).
The footprint-weighted run (`footprint_cloud_fraction.m`) finished 2026-11-04 08:24 EST on
29,440 of 46,006 orbits: the footprint-weighted 1 km fraction (`ffp`) is no better, but the
footprint-weighted share of cells with no valid pixel (`fnanfp`) lowers sd(MODIS − buoy) by about
0.007 °C against the 3×3 count at equal N, in every zone. **Waiting on Peter:** whether to run the
remaining 16,566 orbits (~5 h) and consider `fnanfp` as the screen. Peter decided (D84): keep the 3×3
screen, one paragraph on the footprint measures at the end of §6.4, no more orbits. Task #61 is
done; Task #62 (cohesion of the 1 km cloud pattern) was coded and tested on 20 orbits, then dropped by
Peter (P692); work returns to the manuscript as is.

**Where things stand (2026-10-09 evening, session `edc1aecf`).** The Task #38 `.tex` update is
applied: every number, table and figure in the manuscript is now `_lonfix`, D66 period, and
`LATEX/main.pdf` is rebuilt. Peter compares it with his `LATEX/main copy.pdf`; every edit is
listed old → new in `ISSUE_ANALYSES/lonfix_regeneration/tex_change_list.md`.

**Since then (2026-10-11/12, same session):** Appendix A added (`13_appendix_across_track.tex`,
`fig:app_region_sigma_profiles`): three-way σ against across-track position by region, with
MODIS convolved, L2eqa and 1 km; one sentence on it at the end of §7.4's "The dominant feature
is the contrast between the instruments" paragraph. R5/R6 renamed east/west
(right-/left-of-track) half-swath throughout, with a flight-direction parenthetical at first
use in §2. The 1 km findings are in `DOCS/across_track_and_averaging_findings.md` for the
proposed 1 km paper. **Peter is now reading the whole draft end to end and will decide cuts
(§6.8, Task #45) as he goes — keep everything until then.** Cross-session prompt numbering
("P27 (P4)") for all projects was approved and handed to a `claude-config` session.

Peter's calls on the six held tasks (P2): #29 drafted by Claude, **awaiting his read**; #2
kept for now, may be pulled after he reads the whole draft; #20 done (it had already been
moved); #24 done, with the reason our result differs from Tsamalis added to §7.1; #18 done,
now Figure 12 in §7.4, his to pull; #6 done, a passage in §7.1.

**Next, in order:**

1. Peter's end-to-end read of the draft (started 2026-10-12), including the #29 paragraph
   and the new Appendix A; act on his comments.
2. **Figure 8's clip (D70).** Arup's notebooks reproduce the published values exactly with a
   one-pass clip, which the text rejects. Pooled vs per-bin iterative is open; Peter expects
   per-bin (D67, current) and has the comparison,
   `ISSUE_ANALYSES/Figure_8/cloud_proximity_clip_compare_lonfix.png`, to decide from.
3. §7.4's "step in early 2005" in the Hovmöller matchup count is unchecked against the
   regenerated figure. (§8's "spring–summer" is now "austral autumn–winter", P3.)
4. Before submission: the red editorial note in §2 (`con:corr`); "the notebook's second
   robustness cell" in §7.3; no Data Availability statement
   [redacted: author-contribution statement to revise]

5. **Task #45, length.** About 925 numbered body lines against Peter's 300–500 norm. Orange
   text (`\superfluous{}`, defined in `LATEX/main.tex`) marks about 11 % for cutting; the
   bigger structural cuts are Peter's call. §7.1 was split (P4): bounds and
   representativeness are now §7.2, `sec:results_bounds`.
6. Fold the old prose and analysis lanes below into one section (housekeeping).

**The concurrent lanes ended on 2026-08-06 at Peter's instruction** — the prose/Task #15
session was exited and a single session took ownership of the whole tree, after the two
collided on `TASKS.md`, `LOG.md`, `STATUS.md` and
`ISSUE_ANALYSES/correlated_uncertainties/`. The `## Active thread — prose` and
`— analysis` sections below are kept as written; **fold them back into one when next
convenient.** If two sessions are ever run on this checkout again, each rewrites only
its own section, and each commits only the paths its lane touched — never `git add -A`
or `git commit -a`.

**Layout changed on 2026-08-03 and nothing about the science did.** The repo was
restructured onto the five shared spine folders (`claude-config` Task #19, D21–D30):
`main.tex`, `main.pdf`, `sections/`, `figures/` and `bib/` are now under **`LATEX/`**,
so **the build runs from `LATEX/`, not the repo root**; the four issue folders are
under **`ISSUE_ANALYSES/`** with all 19 `.m` files flattened into
`ISSUE_ANALYSES/Matlab/` (D22); `sessions/` → `SESSIONS/`, `pre_conversion/` →
`PRE_CONVERSION/`. The `\input{}`, `\includegraphics{}` and `\bibliography{}`
arguments inside the LaTeX source are unchanged — only the directory you build from
moved. Verified by building at both layouts and diffing the logs: identical apart from
a one-line offset caused by an added comment.

**The build works, and an earlier claim here that it did not was wrong.** The
documented four-step sequence was run from `LATEX/` in a throwaway `git worktree` at
`HEAD` and produced a complete 1.66 MB `main.pdf`, bibtex included. The earlier
"cannot be regenerated" came from running `pdflatex` with `-halt-on-error`, which the
documented command does not use.

**The `\sout` is fixed, by Peter, 2026-08-03.** There was exactly one, in
`LATEX/sections/06_methodology.tex` line 98, and `\sout` belongs to `ulem`, which
nothing in the tree loaded — `main.tex` line 16 loads `soul`, and `soul` has never
defined `\sout` (verified against the installed `soul.sty` and `soul-ori.sty`: zero
occurrences in either, and a minimal test document errors identically). pdflatex was
reporting the undefined control sequence, **skipping the command, and typesetting its
argument as ordinary text** — so a struck clause was rendering as live prose in an
ungrammatical sentence, in the committed PDF as well.

Peter added `\usepackage[normalem]{ulem}` at `main.tex` line 37 and rebuilt.
**Verified here, not assumed:** a fresh `pdflatex` over the current tree exits **0**
with **zero** `!` errors, `ulem.sty` in the load list, and a PDF byte-size identical to
the committed one.

**The rebuilt `LATEX/main.pdf` also resolves the citations.** The previous committed
copy rendered `[? ]` throughout — it had been committed without a successful bibtex
pass. The current one has **no** `[? ]` and fourteen `[1]`-style references
(extracted with `gs -sDEVICE=txtwrite`; `pdftotext` is not installed on this machine).

**Also removed 2026-08-03, at Peter's instruction:** the empty untracked
`MATLAB_scripts/` and the unrelated `onenote_cli.py` (a OneNote/Graph API draft). The
MATLAB project still lists both — see below.

## Active thread — prose

Owned by the concurrent appendix session; the analysis lane does not write here.
(Lane names are D12's: `prose` for `LATEX/sections/**`, `analysis` for
`ISSUE_ANALYSES/**`.)

### Chelle Gentemann's comments; public repo updated — Tasks #83 and #84 `doing` (2026-12-06)

Task #82 (σ_AMSR-E against wind and SST: ≈90 % of the poleward rise goes with colder water) is `done`;
the checkpoint before it is git tag `ea34fb4`, still to be labelled in Overleaf's History by Peter.
Task #83, from the 30 Nov discussion with Chelle Gentemann: Figure 1 now stops at 10 m/s (high-wind
sentence removed); Figure 4 at full width; Hovmöller side panels ticked −60…60; Figure 6 is 2 × 2 with
a matchup-count panel; the Conclusions end with a paragraph on the 1 km MODIS problems. Task #84: the
public repo `three-way_SST_error_analysis_manuscript-public` was re-published from `c8bad80` with rows
R313–R361 and six new cuts in `DOCS/public_release/`; borderline calls were redacted, not kept, because
Peter was offline. **Resume here:** Peter answers P1211's asks (licence, Zenodo authors, release timing)
and switches on the Zenodo integration for the public repo (only he can, as its owner); then
`.zenodo.json`, the release, and the DOI in the §5 software statement.

### Manuscript review, Round 2 — Task #70 `doing`; Task #71 drafted (2026-11-11)

Session `21f6fdbb` (`1341_cornillon-laptop`, P871–P880): the review is in
`DOCS/manuscript_review_2026-11-10.md`, with Peter's calls recorded under "Round 2 — flagged for
Peter". Every main-text item is decided and applied (tags `%P872`–`%P880`). P880 rewrote the Abstract
(195 words as printed; MDPI template limit "about 200 words maximum") and §8 Conclusions from the
paper as it now stands; the old versions are commented out in `00_abstract.tex` and
`09_conclusions.tex`. **Resume here:** Peter reads the new Abstract and Conclusions in the PDF (#71);
all review D items are decided (last ones `LOG.md` P886; the red-line file, now empty, was
`DOCS/round2_D_items/round2_D_items.pdf`); the Highlights were brought in line with the new Abstract
(495,187 matchups, `LOG.md` P881); B1 (Zenodo DOI) is pending; the AI appendix is to be redone later.

### §7.4 and Appendix C reframed around `c_AM` (D92, 2026-11-10)

Session `21f6fdbb` (`1341_cornillon-laptop`, P5): the sum identity no longer "couples" the
estimates; §7.4 and Appendix C now say which stratified changes are independent of `c_AM` (the
difference) and which are not (the common part). §7.5 has a one-line `c_AM` caveat; "satellite" →
"sensor" in §7 and Appendix C. **Open:** Peter to review the new §7.4 (P847: rewritten through `σ̂² = σ² − c_AM`, Appendix C dropped from the build) and §7.5's second hypothesis (P854: the fall of `σ̂_MODIS` with wind attributed mainly to a rising `c_AM`, mixing kept as a high-latitude contributor acting on `σ̂_buoy`; `σ_buoy` added to Figure 5, P853); **but P859 found the pooled rise of `σ_buoy` with wind is largely a shift of high-wind matchups into cold water — at fixed SST it falls below 15 °C and rises above 19 °C — so §7.5's second paragraph (P854, P858) needs revisiting;**
attribution entry i10 reworded (P845).

### Task #49 applied — the masked, five-region headline is in `LATEX/` (2026-10-19)

Session `1ff01496` (`1518_cornillon-laptop`, P35) applied
`ISSUE_ANALYSES/masked_five_region_headline/change_list.md` (D75, D76): every changed number,
new Tables 2 and 4 (five regions, 20 strata), the 13 figures, and the R6 / six-region prose
rewritten or removed. Headline now σ_AMSR-E 0.321, σ_MODIS 0.269, σ_buoy 0.232 °C, N 2,484,326.
The day–night and R6 arguments are gone: at matched wind the day–night gap is −0.03 to
+0.01 °C, so §6.1 now agrees with Tsamalis. The stale σ_buoy MAD 0.169 paragraph is deleted.
Builds to 36 pages, clean. **Open:** attribution entries i2 and i12 still describe R6; the
paper does not yet say the proximity mask is applied (§3.1 still claims the RSS quality flag
is used — the pending P30 question); Peter's read-through.

### §7.1 and the correlated-error merge — done 2026-08-24/25, at `6e64a63`

Peter rewrote §7.1's first two paragraphs himself (`86b3e9e`); the session that followed
tightened them and then took apart the *Robustness across estimators* paragraph. Four
commits, all pushed, manuscript building at **29 pages** with no undefined references or
citations.

- **§7.1's opening sentence now names the three estimators** and the colon points at
  them rather than at "the same filtered matchup set", which had made the list read as a
  definition of the matchup set. The `headline` gloss sits in parentheses so it stops
  reading as a fourth list item. *This closes what was question 1 below.*
- **The matched-wind numbers in §7.1's day/night paragraph are scoped to 60°S–10°S**, so
  the 0.03–0.11 °C residual no longer reads as larger than the 0.06 °C global gap it is a
  residual of, and the claim strengthens from "explains only a small fraction" to "does
  not account for the difference", matching §7.2.
- **D42 — the buoy MAD claim is cut** from §7.1 and from §8's *Limitations*. It read a
  derived residual as a measured distribution. Do not re-attempt it from Table 3 alone;
  the entry records why, including the pairwise rescue that fails.
- **The MAD estimator is now defined in §6.4.** It previously appeared nowhere in the
  methodology — only in Table 3's caption and the paragraph that used it, which is very
  likely why the paragraph read as opaque.
- **D43 — §7.5 is merged into §6.6.** §7 is down to **four** subsections. Five
  cross-references were repointed, in §7's intro, §7.1's two bound paragraphs, §8's
  *Limitations* and the region–season appendix.
- **Three citations added and cited** — Zwieback et al. (2012), Yilmaz & Crow (2014),
  Gruber et al. (2016). Yilmaz & Crow is the load-bearing one: it states that error
  cross-correlation makes collocation estimates *underestimate* the true random error,
  which is this manuscript's lower-bound claim and was previously uncited. O'Carroll
  (2008) and Saha (2020) were already in `refs.bib` and cited in §1.

**Two things this left open, both needing Peter.**

- **§2's `con:corr` still carries Peter's red note** proposing that the Monte-Carlo
  simulation be removed outright and replaced by the lower-to-upper-bound bracket. That
  replacement is *already written* — §7.1's "companion upper bound from the buoy
  variance" paragraph — so the simulation is now the third and weakest of three
  treatments of the same issue. D43 merged it rather than deleting it; the note was left
  in place because removing it would decide the question it asks.
- **A demonstrable non-Gaussianity claim is still available but uncomputed.** It needs
  per-pair skewness, kurtosis, SD and 1.4826·MAD on one table from
  `matchups_preclip.parquet`. Nothing in the manuscript now depends on it.

**Three questions are still waiting on Peter as of 2026-08-27**, and no manuscript work
should start ahead of them:

1. **The "broad daytime effect" sweep** — §7.4, §8's mechanism paragraphs and Task #19's
   summary still describe a broad effect, superseded by the ~80 %-is-R6 measurement. Raised
   29 times at Peter's instruction; still open.
2. **§8's "Where the L2 framework earns its place"** contradicts D41: it calls the cloud-edge
   result *the* genuinely L2-specific contribution and everything else supporting.
3. **§9 and §1's roadmap** have not been read against the new S1--S4 / M1--M6 split.

**A numbering trap worth knowing.** The three-way summary table is **Table 3**, not Table 2 —
the strata table took number 2. The whole 2026-08-24 exchange called it Table 2. Source is
fine, since everything goes through `\ref{tab:three_way_summary}`.

**No Python here can read the parquet files.** Neither the system `python3` nor the
Anaconda in `~/opt/anaconda3` has `pyarrow`. Use MATLAB R2025b (`parquetread`) with the
invocation in `CLAUDE.md`, and note that a multi-line string passed to `-batch` fails —
put the code in a script under `ISSUE_ANALYSES/Matlab/` and call it by name.

**Section 2 was reframed on 2026-08-23 (Task #27, D41), and it changes what the paper
claims.** §2 is now two subsections — **2.1 Scientific contributions S1–S4** and **2.2
Methodological contributions M1–M6** — replacing a flat list of five that presented the
*methods* as the contributions. Peter's ruling: the methodological items are the minor
contributions scientifically, and the substance is the characterization of the AMSR-E
error field, above all the daytime left–right swath asymmetry (S3) and the latitude and
season behaviour (S4). Neither had been claimed anywhere in §2. The footprint convolution
of MODIS onto the AMSR-E footprint is claimed for the first time as **M2**. Items carry
`\label{con:...}` and are cited as `contribution~\ref{con:swath}`, so a bare number can
no longer drift out of sync — which is what had happened, "contribution 2" naming two
different things in §7's intro. **D41 retires D15**, whose requirement that §7 mirror §2
in order had already lapsed.

**Three places have not been swept to match, and all three need Peter.** §8's "Where the
L2 framework earns its place" still calls the cloud-edge result *the* genuinely
L2-specific contribution and everything else a supporting methodological choice — which
D41 contradicts, since a half-swath contrast is invisible at L3 by construction. §9 has
not been read against S1–S4. §1's roadmap sentence does not mention that §2 now has two
kinds of contribution. Listed under Task #27, which is `doing`.

**Appendix A is drafted (2026-08-07, Task #16) and the manuscript builds at 26 pages
with it in.** `LATEX/sections/11_appendix_region_season.tex`, `\input` from `main.tex`
after `10_acronyms` and before the bibliography (D23). Four subsections — A.1 the six
regions on the orbit-position grid (Figure A1, Table A1); A.2 the 24 region × season
solutions (Table A2, Figure A2); A.3 the `σ_A² + σ_M² = Var(A−M)` identity and the
de-constrained view (Figure A3); A.4 interpretation. Scope was Peter's, 2026-08-07: all
four elements, region map and 24-row table included alongside the two figures already
settled. **No number in the body of the manuscript was changed.**

**Two of the three appendix figures are vector; figA3 is not.** Peter rendered
`sigma_regions_map.pdf` and `sigma_region_season_maps_all.pdf` on 2026-08-07 at
14:48–14:50; both are installed as `figA1`/`figA2` and their superseded PNGs deleted.
The appendix's `\includegraphics` calls carry **no file extension** and pdflatex prefers
`.pdf` over `.png`, so they were picked up with no `.tex` edit — the build log confirms
`figA1…pdf`, `figA2…pdf`, `figA3…png`.

**Outstanding: `figA3_sigma_scatter_pair` is still raster.** To finish it:

```
matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); export_appendix_figures"
cd LATEX && pdflatex main && bibtex main && pdflatex main && pdflatex main
```

then delete `LATEX/figures/figA3_sigma_scatter_pair.png`. Note that `matlab -batch`
**still fails on this machine** with License Manager Error −10 (R2023a) even though the
GUI evidently works, so `ISSUE_ANALYSES/Matlab/export_appendix_figures.m` and the
`'Format','pdf'` branches remain **written but never executed** — the two PDFs that
exist did not come from them. Treat that code as unverified (D23). Rendering
`plot_sigma_appendix_pair('Format','pdf')` by hand from the GUI is the shorter route.

**The region × season figure was relaid out and Peter has rendered it (Task #17).**
`plot_region_season_sigma_maps.m` defaults to `'Layout','stacked'` — three rows (buoy,
MODIS, AMSR-E) of four season panels, portrait — with the old three-quads form kept as
`'Layout','quads'` under its own filename, a default `CLim` of `[0.1 0.6]` that clips
R6/JJA σ_AMSR-E = 0.628 on purpose, and `'BranchLabels'` writing day/night up the right
edge of each SON panel. Peter's verdict on the layout: *"the figure is perfect, it
really highlights the AMSR-E issues."*

**A second figure was added the same afternoon (Task #18), and Peter has rendered it:**
`'Quantity','pairwise'` draws two rows, **sd(MODIS − buoy) over sd(AMSR-E − buoy)**
(his order, set after seeing the first render), writing
`sd_pairwise_region_season_maps_all`. It exists because the three-way σ are inverted
rather than measured — `σ_A² + σ_M² ≡ Var(A−M)` pushes whatever the difference variance
does not account for onto the buoy, and measured over the 24 strata
**corr(σ_buoy, σ_AMSR-E) = +0.785**, with σ_buoy's seasonal spread 0.029–0.050 °C at
high latitude against 0.011–0.013 °C in the tropics. Peter's reading — the buoy's
seasonality is partly AMSR-E leaking through — is supported. **But the pairwise rows are
not per-instrument either:** `sd(X−B)² = σ_X² + σ_buoy²`, and while sd(A−B) tracks
σ_AMSR-E at +0.982, sd(M−B) tracks σ_MODIS at only +0.272. Not run yet.

His verdict on it: the plot *"supports the idea that the buoy values are pretty stable
across seasons and geographic range."* The committed
`sd_pairwise_region_season_maps_all.png` is his 16:18 run, **which predates the row
swap**, so it still has AMSR-E on top.

**Open question out of that figure — Task #19.** R6/JJA has the largest sd(A−B) of all
24 strata (0.696) and a slightly *lower* sd(M−B) than R4/R5. The precise pattern is that
R4 and R5 both peak in JJA and R6 does not; R6's sd(M−B) spread is 0.023 across the year
against sd(A−B)'s 0.192. Peter suspects a shared summer process, possibly diurnal
warming. **Three things argue against that** (all in Task #19): JJA is austral *winter*
at 67°S–8°S, since the season labels are boreal (D20); MODIS is shallower than AMSR-E so
should be *more* diurnal-sensitive, yet it swings 0.02 °C against AMSR-E's 0.19; and the
§6.2 filter already removed sub-6 m/s daytime matchups. The competing explanation —
an AMSR-E conical-scan azimuth effect worsening with wind — is consistent with Task
#6.2's measured **A−B 92% odd / M−B 97% even** about nadir, and with R5 and R6 differing
only by half-swath at the same latitudes and local times. **Task #19a** (wind-speed
comparison, cheap, tests that directly) and **#19b** (Peter's day/night pairing) are both
designed and neither is built, pending his choice.

**One change is not yet in any render.** The committed
`sigma_region_season_maps_all.png` is his 16:01 run — stacked, with the day/night labels
at 25% / 75% of the y range (1935 × 2479 px; the 34 px of extra width over the
label-less render is the labels themselves). The later tweak **centring each label on
its magenta Equator line** has not been rendered. Everything else in Task #17 has.

**Superseded 2026-08-09 (D31):** Claude can now run MATLAB —
`arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch`. The earlier failures were
an expired R2023a on `PATH` plus an architecture mismatch, not a licence problem. MATLAB
changes are no longer written blind, but **anything still unrun is marked as such.**

**When that figure is re-rendered, Appendix A needs three edits** (all listed in
Task #17, all deliberately not yet made because the committed `figA2` is still the old
layout): the Figure A2 caption's "one $2\times 2$ array of season panels per
instrument"; its claim that 0.1–0.7 °C "encloses all 72 values without saturation",
which becomes 71 of 72; and the same 2×2 phrasing in §A.2's lead sentence.

**RESTRUCTURING DRAFTED (Task #20, 2026-08-07) — awaiting Peter's read.** §6.7
"Geo-temporal stratification of the data" is written into `06_methodology.tex`; the
24-panel figure, the 24-row table and the identity that guards it are in §7.4; the
de-constrained reading, the three-quantities paragraph and the four mechanisms are in §8;
**the appendix is retired** (unhooked from `main.tex`, file kept with a header recording
where each part went). Builds clean, **25 pages**, all cross-references resolved bar the
pre-existing `tab:matchup_counts`. **Checkpoint before the restructure: git tag
`pre-restructure-2026-08-07`** (commit `db2675b`), pushed.

**Figure 9 corrected 2026-08-09.** The committed `figA2_...pdf` was the *landscape quads*
layout — copied from the 14:50 render, which predates the stacked layout — under a caption
describing rows. Peter caught it. Replaced with his 16:01 stacked render (rows buoy /
MODIS / AMSR-E). It still carries the day/night labels at 25 % / 75 % rather than centred
on the Equator lines.

**The two-sided bracket now has an elementary derivation (D28).** sd(A−B) and sd(M−B)
**are** D21's upper bounds — identically, since `σ̂_A² + σ̂_B² = V_AB` exactly — both giving
0.446 and 0.363 °C. The point is the assumptions: the pairwise route needs nothing at all
about r_AM, so the bracket is far more robust than D21's derivation suggests. In §7.1,
additive.

**The regridding objection is now a measurement, not an argument (Task #22, 2026-08-09).**
The matchup parquet already carries **`native_amsre_sst`** alongside `l2eqa_amsre_sst` —
in `matchups_filtered` as well as the per-year files — so nothing needs rebuilding.
`ISSUE_ANALYSES/Matlab/compare_native_vs_l2eqa_amsre.m` recomputes sd(A−B) and the full
three-way solution from each field on identical matchups; **unrun**.

**Two inequivalent AMSR-E regriddings exist in `~/Git_Repos/MODIS_L2`**, and §5.2 must not
name a method until it is known which one fed the matchups:
`Functions/General_Functions/regrid_AMSRE_to_L2eqa.m:128` uses
`griddata(...,'natural')` (Sibson, **averages**), while the `AQUA_RSS_orbit_*.mat` files
are written by `Main_Programs/convolve_MODIS/process_orbit.m`, whose local
`remap_amsre_to_modis` is **nearest neighbour** via `knnsearch` (**no averaging**). The
matchup builder is the external Python pipeline, so this repo cannot settle it.

**Figure 3 is no longer pending (2026-08-09).** §6.7's two-panel map is live at
`LATEX/figures/fig09_orbit_sigma_pair.pdf`, generated by
`ISSUE_ANALYSES/Python/plot_orbit_sigma_pair.py` — a Python twin of the MATLAB script,
written because `matlab -batch` still fails here (**D29**). It reads the same v7.3
accumulator through h5py and reproduces the pooled σ of 0.363 and 0.446 that both
`Figure3.png` and Table 2 imply. Blanking (300 matchups) and colour range ([0.25, 0.70])
were set by measurement rather than by eye (**D30**).

**No placeholders left (2026-08-09).** MATLAB turned out to be usable after all — the
working invocation is `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch` (the
plain `matlab` on PATH resolves to an expired R2023a, and R2025b is Apple-Silicon-only
while the launcher resolves `x86_64` without the `arch` prefix; **D31**). With that:

- the **bootstrap σ-of-σ column is filled**, from `'Source','matchups','Bootstrap',500`,
  35 s. Values run 0.0006 °C (R2) to 0.0023 °C (R5/JJA) — two to three orders of magnitude
  below the 0.296–0.628 spread across strata;
- **every figure is now vector and freshly generated**, including `figA2` with the
  centred day/night labels;
- the Python twin of Figure 3 is **validated** against the MATLAB original, which
  reproduces it exactly (**D32**).

**`CLAUDE.md` updated 2026-08-09** at Peter's instruction: the convention is now that
Claude runs MATLAB directly, with the exact invocation and both of its non-obvious parts
recorded there. The four issue `README.md` files that repeated the old convention were
updated to match.

**Superseded plan text below.**

**RESTRUCTURING IN FLIGHT (Task #20, Peter 2026-08-07).** The 24 three-way σ values are
to come **out of Appendix A and into the body**: a new **§6.7 "Geo-temporal
stratification of the data"** introducing the idea with a two-panel σ(M−B) / σ(A−B)
figure that also shows the orbit segmentation, and the **24-panel figure and 24-row
table moving to the end of §7.4**, the table gaining bootstrap σ-of-σ. The §6.7 figure
script exists (`ISSUE_ANALYSES/Matlab/plot_orbit_sigma_pair.m`, unrun); no prose is
drafted. **Two of the three blockers were answered on 2026-08-07** (Task #20, "Answers"):

- **DONE — §8 split (D25).** `08_conclusion.tex` became **§8 Discussion** (L2–L3
  divergence, where L2 earns its place, Limitations) and **§9 Conclusions** (summary,
  Future work); backmatter/acronyms/appendix renumbered 10/11/12; the intro roadmap
  sentence updated. Builds clean at 26 pages. **A.3 and A.4 land in §8.** The paragraph
  allocation is a judgment call — see D25's live tension.
- **Superseded — A.3/A.4 destination:** `08_conclusion.tex` already opens
  `\section{Discussion and Conclusions}` — §8 *is* the Discussion, which Peter had not
  yet read. No new section needed, but A.4 would roughly double a §8 currently written
  as a tight four-paragraph summary. **Still open: does §8 split into a §8 Discussion
  and a §9 Conclusions?**
- **The bootstrap column stays, with corrected wording.** Peter proposed saying the
  intervals look far too small "due to the correlation"; **Task #14 measured that and it
  is false** — bootstrap SD matched the empirical spread over 500 realizations to
  0.94–1.06 *including under strong correlated error*. Correlated errors bias rather than
  inflate sampling variance, and no resampling can expose a bias. His conclusion holds
  (report the D21 range in lieu of error bars); the justification changes. **Three
  quantities must stay distinct:** bootstrap CI ≲ 0.002 °C (correctly small at
  N = 2.89 M), the D21 admissible range σ_AMSR-E ∈ [0.37, 0.45], and the real
  geo-temporal spread 0.30–0.63 across the 24 strata. Conflating any two is the failure
  mode to avoid.
- **Row 3 is variation of the *recovered* σ, not of the true σ** (Peter, 2026-08-07, and
  he is right). Per stratum `σ̂_A² = σ_A² − c`, so a c that varies by region and season
  contaminates the spread. His cited evidence — correlated seasonal changes in sd(A−B)
  and sd(M−B) — does not show it, because **c does not enter V_AB or V_MB at all**, and
  the correlation is inconsistent anyway (within-region seasonal: R4 +0.97, R5 +0.92,
  R2 −0.87; pooled anomalies +0.225). Where it does land is
  `Cov(A−B, M−B) = c + σ_B² = σ̂_B²`, so σ̂_buoy's seasonal swing could be c rather than
  buoy error — **which Task #15 proved untestable with three sources**. Carry it as a
  caveat; quantifying it needs the fourth source.
- **RESOLVED — D20 was never a blocker (D26).** Over this record the month-of-year and
  meteorological DJF definitions select **identical data**: both take Dec 2002–Dec 2010,
  Jan 2003–Jan 2011, Feb 2003–Feb 2011, 27 months, symmetric difference empty. D20
  guessed the gap was "one December's worth at each end"; it is zero, because the record
  begins in July and ends in October so neither end has a partial DJF. The distinction
  bites only for **per-year** strata (Task #13), which the 24-stratum analysis does not
  use. **Nothing now blocks the §6.7 / §7.4 prose.**
- **What survives is interpretation, not grouping.** The seasonal signal is
  hemisphere-dependent — R1/R5/R6 southern, R3 northern — so "JJA" must never be glossed
  as "summer" without naming the region. Task #21 proposes a monthly harmonic fit to
  estimate the annual cycle's amplitude and phase per region, as a supporting result. The Appendix A caveats —
orbit-position boxes are not lat/lon, R4/R5/R6 are a high-wind subsample, R3 mixes
branches, strata are unequally populated — must travel with the numbers.

**Next on the appendix: Peter's read of the draft.** Nothing is blocked on the analysis
lane. Two items are explicitly held at his instruction and should not be actioned
without him:

- **§2 (contribution 2) and §8 (Limitations) still say the satellite σ are lower bounds
  "throughout"** and were never synced with D21's two-sided bracket. This is the one
  substantive gap found in the 2026-08-07 review of D21; the other three findings are
  wording-level and are in `SESSIONS/2026-08-07_1209_EDT_cornillon-laptop.md`, P2.
- **A dangling `\ref{tab:matchup_counts}`** in `LATEX/sections/06_methodology.tex`
  renders as "??" on page 8 of the committed PDF. `tab:filter_cascade` is the only
  candidate. It was fixed and reverted.

**D21 itself was checked and is sound.** The `σ̂_A² = σ_A² − c`, `σ̂_M² = σ_M² − c`,
`σ̂_B² = σ_B² + c` algebra was re-derived independently and every printed number
reproduced from Table 2 (c_max 0.059049, giving σ_A ≤ 0.44601, σ_M ≤ 0.36325,
r_AM ≤ 0.36447). The bracket is not an artefact of evaluating at an endpoint: r(c) is
monotonically increasing in c, so c_max really does give max r_AM.

The two figures below were settled by Peter on 2026-08-06; both are in the drafted
appendix, as Figures A2 and A3. Sources in
`ISSUE_ANALYSES/geo_temporal_sigma_analysis/`:

- `sigma_region_season_maps_all.png` — three 2×2 season quads of the six regions filled
  by σ, one 0.1–0.7 °C scale for all twelve panels, each region annotated with N, μ
  and σ.
- `sigma_appendix_pair.png` — the two-panel scatter: **(a)** σ_MODIS against σ_AMSR-E
  with contours of constant sd(A−M), **(b)** the de-constrained view, sd(A−M) against
  the AMSR-E share σ_A²/(σ_A²+σ_M²). Peter's ruling is that (b) is the figure and (a)
  has to sit beside it, because (a) is what makes (b) intelligible.

**Read `ISSUE_ANALYSES/geo_temporal_sigma_analysis/NOTES_for_appendix.md` before
drafting.** It carries Peter's four interpretations of the scatter — each checked
against the section-2 table, with two of them qualified by the check — his 2026-08-06
correction of the reference-SST mechanism (atmospheric corruption, not detector noise),
and the caveats the appendix must state. The most important of those: **σ_A² + σ_M² =
Var(A−M) is an exact identity**, so most of the r = −0.849 anti-correlation is a
constraint of the estimator rather than a finding. **Do not quote r = −0.849 as a
result**; the defensible number is the AMSR-E share of Var(A−M) and its ordering across
regions — R2 0.51, R4 0.56, R3 0.71, R1 0.80, R5 0.84, R6 0.89.

## Active thread — analysis

Owned by the `ISSUE_ANALYSES/` session; the manuscript lane does not write here.

### Session `fc6f349a` (2026-10-21 to 2026-10-26): latitude bands replace the orbit strata — Task #53

- **Defined by latitude band and day/night, the five orbit-position regions reproduce Table 4**
  to ≤ 0.003 °C (98.3 % of matchups in the same region); 5° zonal profiles, pooled and by
  season, show structure the regions average over (`ISSUE_ANALYSES/geo_vs_orbit_strata/`).
- **Task #53 applied to `LATEX/` (D77)**: 5° bands within ±40°, 10° poleward, by season and
  day/night, replace the orbit-position regions in §5.7, §6.5, §8, §9 and the abstract; 37 → 32
  pages. Fig. `sigma_scatter` (§8) and Appendix A redrawn on latitude bands (P75); 33 pages.
  Awaiting Peter's read. Open: AI-appendix entries p4, p5, p9, i12 describe the removed
  material (Task #47); the `CLAUDE.md` figure map is stale.
- **Bootstrap section removed (D78, 2026-10-27)**: one paragraph at the end of §5.4; the
  Tsamalis sample-size check is now "Sample size" at the end of §5.7. Methodology subsections
  renumber (correlated-error simulation is now §5.5, stratification §5.6).
- **Bootstrap paragraph now ends §5.5 (D79)**: Fig. 3 carries sampling bars for the whole set
  and the smallest stratum; Figs. 10 and 11 carry ±2 bootstrap SD bars. The differences quoted
  in §6.5 and §8 were checked against them (P571): one §8 claim hedged.
- Same session, prose lane, already in `LATEX/`: §5.4 clip-threshold paragraph (4σ numbers,
  clip-induced correlation; `ISSUE_ANALYSES/clip_threshold/`), §5.6 r_AM → 1 sentence corrected,
  Fig. 3 single-panel with typeset labels, Vogelzang & Stoffelen (2012) cited. Open
  placeholder: Zenodo DOI (§5.1, Data Availability).

### Session `1e2b5ee3` (2026-10-19): the masked matchups become the headline — Tasks #48, #49

- **Peter adopted the AMSR-E proximity mask as the headline (D75)** and merged R5 and R6 into
  one full-swath R5 (D76: rows 1–9 in every column; R4 rows 10–19). Task #48 measured the mask:
  σ_AMSR-E 0.370 → 0.321 °C (z −112 to −311), σ_buoy 0.243 → 0.232, σ_MODIS 0.270 → 0.269,
  N 2,948,911 → 2,484,326 (`ISSUE_ANALYSES/proximity_mask_rerun/`).
- **Task #49's analysis is done**: generation `'pcmask5'`, every number and figure, in
  `ISSUE_ANALYSES/masked_five_region_headline/`: `change_list.md` (new Tables 2 and 4; all 452
  numbers, printed against headline, 314 changed), the 13 figures under the manuscript's file
  names, and a README listing the R6-dependent prose that has no number in it.
- **Waiting on the manuscript lane** to apply `change_list.md` and the figures to `LATEX/`, and
  to fix the stale paragraph after "Robustness across estimators" (σ_buoy MAD 0.169) and the
  across-track "0.003" (Peter, P3: yes). Unchecked: what RSS `proximity_confidence` encodes.

### Session `48e37de8` (2026-10-01): scale-explicit algebra, sub-footprint skewness, paper 2

- **Task #40 (`doing`, awaiting review) — `DOCS/three_way_algebra.md` rewritten** as
  `T̃_x = T_x + ε_x` for x = A, `M_A`, `M_10`, `M_1`, B, with mismatches `δ_{x,y}` and
  covariances `c_{x,y}`; §1.1 is now a five-step derivation with `c_{A,M_A}` = 0 as
  assumption 5. Three consequences surfaced: the satellite-ordering immunity needs
  `T_A` = `T_{M_A}`; the §2.5 estimator also needs Cov(`T_A`, `δ_{B,A}`) = 0; the
  measured day/night Δc is Δc + ½ Δ`s_{B,A}²` (caveat added to
  `NOTES_clean_regime_and_delta_c.md`).
- **Task #41 (`doing`) — `ISSUE_ANALYSES/subfootprint_skewness/`.** Every small-minus-large
  difference is skewed; most of it is instrument error. The 1 km MODIS cold tail grows
  with the number of invalid pixels in the 9×9 block; at night in fully clear blocks
  B − `M_1` is symmetric (p1/p99 +0.004 ± 0.020). Open: a daytime clear-block warm tail
  in B − `M_1` (+0.138), and an AMSR-E warm tail in clear sky. Error bars are year-to-year
  SE (the i.i.d. bootstrap understated them ~2.4×). Region/season not controlled.
- **`c_δ` bounded:** on clear blocks, −0.011 ≤ `c_δ` ≤ +0.036 °C² (day), −0.020 ≤ `c_δ` ≤
  +0.038 (night), the upper bound assuming `c_{A,M_1}` = `c_{A,M_A}`. Raw Cov(B,A),
  Cov(B,`M_A`) are ≈ the SST variance and cannot bound scale terms.
- **D61/D62, Task #42 (`todo`):** 1 km work → paper 2, own repository when this paper is
  ready; stays in `ISSUE_ANALYSES/` until then. The matchup MODIS fields carry the
  *corrected* mask (`fix_mask` default 1 in `build_and_fix_orbits.m`), so these results
  describe R2019M; an R2019 comparison needs `qual_sst` on a 9×9 neighbourhood, and the
  bow-tie makes the original-swath 9×9 block not a contiguous square.
- **`DOCS/one_km_modis_findings.md`** collects every 1 km result for porting to paper 2
  and `MODIS_L2_Manuscript`. Its §9 holds two open problems: the daytime clear-block
  warm tail in B − `M_1` (four stratifications planned, not run — water vapour, buoy
  platform, latitude, wind > 6 m/s) and Peter's point that the R2019 MODIS error grows
  with SST.

### Session `3c925aba` (2026-09-27 – 09-29): sub-cell screen, task map, algebra

- **Task #39 (`doing`) — the L2eqa sub-cell fields separate cloud from mismatch.**
  Three-way σ on a grid of 3×3 clear fraction × central-cell std, natural-neighbour
  parquets: at low coverage the std-driven rise goes to `σ_MODIS` (cloud); at full
  coverage it goes to `σ_buoy` (point-versus-area mismatch). Clear-sky `σ_MODIS` is
  0.20–0.23 °C (coverage ≥ 0.4, std 0.05–0.10) against 0.269 pooled — no bootstrap
  interval, and the corner was not fixed in advance. Unexplained: `σ_AMSR-E` is
  0.42–0.52 °C in the lowest std bins. `l2eqa_modis_std_3x3` is computed from the
  *interpolated* `regridded_sst`, over 11 scan lines. All in
  `ISSUE_ANALYSES/modis_subcell_screening/README.md`.
- **Putting it in the manuscript** (body + appendix) was agreed in principle (P12);
  a structure was proposed and **nothing has been written**. The "upper bound" wording
  and the timing relative to Task #38 are unresolved.
- **D60:** no reframe — the paper stays a three-way of all three sources, with AMSR-E
  the emphasis. **`PENDING-TASKS.md`** now maps the open tasks to O1–O4 with a
  keep/park/close proposal; its "Peter's call" column is empty.
- **Figure files renamed by content** (e.g. `cloud_proximity.pdf`, not
  `fig05_…`); includes and `export_appendix_figures.m` updated, build clean, figure
  numbering unchanged. Read numbers from `LATEX/main.aux`, never from file names.
- **`DOCS/three_way_algebra.md`** gained the scale terms (1 km vs 50 km, `d`, `e`,
  `s²`, `c`) and fully worked §3.2–3.3. The `regridded_sst` effective-resolution
  question was handed to `MODIS_L2_Manuscript` (its issue folder
  `regridded_sst_effective_resolution/`).

### The longitude-fixed matchup generation exists — `PCC-matchups_natural_lonfix/` (2026-09-30)

Task #33's fix was done in the `.nc4` archive as `MODIS_L2` Task #14, on `satdat1`: the
longitude pass (2026-09-27) and the regrid pass (2026-09-29), each 48,393 of 48,393 orbits
with none failed. The matchups were then refreshed into D57's new generation,
**`<orbit-archive-share>/AQUA/PCC-matchups_natural_lonfix/matchups_<yyyy>.parquet`**,
2002-2011: 77,980,509 rows, the same rows, columns and types as `PCC-matchups_natural/`.
Only two columns differ: `L2eqa_AMSR_E_SST` (1,403,161 values recovered, 7,144 lost,
2,397,698 changed, max 2.30 degC) and `l2eqa_amsre_wind_speed` (1,560,681 recovered, 8,688
lost). The wind column is refreshed too because it came from a field the regrid rewrote;
a plain rerun of `build_natural_matchups.m` would have left it stale. Detail and the
November 2002 check against a full rebuild: `MODIS_L2`'s `STATUS.md` and
`ISSUE_ANALYSES/amsre_longitude_branch/README.md`.

**Task #38 is under way** (2026-10-08), moving the manuscript onto this generation. D57's
timing question is moot, and the figures question is answered by the inventory in
`ISSUE_ANALYSES/lonfix_regeneration/README.md`.

### The D56 rebuild is complete — all ten years (finished 2026-09-14 18:17 EDT)

**2002 was validated on 2026-09-12 while the run was still going; that validation and
everything below it still stands.** What has changed since is only that the remaining
nine years now exist, so the ten-year analysis Peter deferred can be run.

#### OPEN ASKS — for the next session to put to Peter (2026-09-26)

He asked for these to be carried here rather than answered on `satdat1`, so that a
session on `cornillon-laptop` can read them and re-raise them. **Re-raise them as asks;
none has been answered.**

1. **Per-year or pooled?** "Run the comparison on all ten years at once" has two
   readings and they are different jobs.
   *Per-year for all ten* is what `compare_natural_vs_nearest_sigma.m` already does —
   ten independent comparisons, **~10 minutes measured**, and it shows how the effect
   varies across the record.
   *Pooled, with a single ten-year 3σ clip* is the manuscript's actual convention — the
   script's own header flags that its per-year clip is **not** the published one — but it
   needs a modified script and roughly **40 GB** of memory, most of it the
   `l2eqa_modis_3x3` cell column, which wants reducing to a valid-mask per year before
   pooling.
2. **`DOCS/matchup_rebuild_spec.md` §5 and §6** — the record of what was raised and set
   aside, and what is still open. Peter asked for it, then said he would deal with it
   later. It has not been reviewed, and §5's AMSR-E-coverage entry has since been
   overtaken by Task #32/#33 and D57.
3. **`CLAUDE.md`'s D31 MATLAB invocation is wrong for `satdat1`.** `arch -arm64` fails
   on this Intel machine before MATLAB is reached; the plain
   `/Applications/MATLAB_R2025b.app/bin/matlab` is what works, and R2025b here is
   `maci64`. Asked on 2026-09-09 and never answered. Should the correction be a
   per-machine note in D31, or only in the places that print the command?

**Ask 1 is ANSWERED and both readings have now been run (2026-09-26, `satdat1`).** Per
year first, per D59 (~9 min, none failed); then the pooled ten-year clip at Peter's
request, 8.4 min. Both are written up in
`ISSUE_ANALYSES/natural_neighbour_rebuild/TEN_YEAR_PER_YEAR_COMPARISON.md`. The ~40 GB the
pooled form was estimated to need was avoided rather than paid — the new
`pooled_natural_vs_nearest_sigma.m` streams year by year and collapses `l2eqa_modis_3x3`
to a mask, so peak memory is one year's columns. **Asks 2 and 3 are
still open**; Peter said on 2026-09-26 he would think about them while the run went, so
neither has been actioned and `CLAUDE.md`'s D31 is still wrong for `satdat1`.

The two measurements that decided the machine, kept because they are the record of why the
run happened here:

- **Memory is not the obstacle.** `cornillon-laptop` has **128 GB** of physical RAM
  against the ~40 GB the pooled ten-year clip was estimated to need. So "pooled" is not
  ruled out by the machine.
- **Bandwidth is, and it decides the machine rather than the analysis.** The share reads
  at **3.7 MB/s** from `cornillon-laptop`, measured with `dd` — 314,572,800 bytes in
  85.1 s — against `satdat1`'s 1.4 min for all of 2010 off local disk. The ten parquets
  total 14.4 GiB; the comparison script reads 10 of 50 columns and never touches the block
  columns that dominate file size, so the transfer is well under that, but not by enough
  to change the conclusion. **The ten-year run belongs on `satdat1` under either reading.**

**The recommendation on the record, not adopted:** run per-year for all ten first. It is
already written, it is ~10 min, and it is the only form that exposes the 2002-vs-2010
coverage divergence below. Then decide whether the pooled clip earns a modified script.

All ten `matchups_<yyyy>.parquet` were confirmed present on the share from
`cornillon-laptop` on 2026-09-26, with no `.inprogress` locks.

**Timing and one free result, from answering "how long will it take".** 2010 — the
largest year, 12,272,871 matchups — ran in **1.4 min**, which is what puts all ten at
~10 minutes. Its numbers, iterative-3σ on a per-year clip: σ_AMSR-E **0.3742 → 0.3700**
(−1.1 %), σ_MODIS 0.2784 → 0.2781, σ_buoy 0.2450 → 0.2449; on common rows 0.3721 →
0.3692. `sd(new − old) = 0.0825 °C`, mean +0.0004. All shared inputs `isequaln`-identical.
Saved to `three-way-analysis/natural_vs_nearest_sigma_2010.mat`.

Same direction and much the same size as 2002's −0.9 %. **But the coverage loss differs
sharply between the two years** — 2010 is **9.9 % net** (698,308 lost, 220,791 gained)
against 2002's 16.5 % (114,030 lost, 4,590 gained), and the *gained* count is two orders
of magnitude larger in 2010. That is consistent with Task #33's longitude defect hitting
2002 hardest, since 14 of its 2,309 orbits lose 100 % of their AMSR-E — **not checked**,
and the ten-year run will show the per-year pattern directly.

**Ten years of natural-neighbour matchups are on the share**, in
`PCC-matchups_natural/matchups_<yyyy>.parquet` — **77,980,509 matchups, 14.4 GB, 50
columns each**. Three concurrent jobs, launched 2026-09-11 09:00 EDT, finished in
**3 days 9 h 17 min**; ten years built, **none failed**, no locks left behind.

**Verified:** every year's output row count equals its input exactly, all ten files carry
50 variables, and the superseded `l2eqa_amsre_sst` is absent from all of them. On 2010's
12.3 M rows the new `l2eqa_modis_num_3x3` centre reproduces the existing
`l2eqa_modis_num` with **max|diff| 0**, and the recovered grid axes are orthogonal to
**87.1°** median with a **10.07 × 10.04 km** cell that is flat across the swath — which
is what "L2 equal area" has to mean, and corroborates the seeding lookup's independent
8.2-to-2.5 fall in native pixels per cell from nadir to edge.

**`DOCS/matchup_rebuild_spec.md` is the reference** for the 50 columns, how each is
obtained, and the run's per-year numbers. Its **section 5** records what was raised and
deliberately set aside — the 15.8 % AMSR-E coverage loss, the 50 km radius yielding a
block for only half the matchups, `regridded_sst` not being quality-masked, the absence
of a per-year checkpoint, parquet's cell columns and 5.2× read penalty, and the struct
conversion that was measured and declined — and **section 6** what is still open. Peter
has not yet worked through either.

**How it got here**, all measured on `satdat1` rather than assumed: the January 2003 test
passed at 130.4 min once `MODIS_L2` D20's 0.40 MB/s turned out to be `cornillon-laptop`'s
link; it caught `L2eqa_AMSR_E_SST` being written in raw int16 counts, 200× too large
(`MODIS_L2` `abcd59fc`); and Peter's own suggestion — seed the swath search from the
L2eqa indices, since `native_row = 10 · l2eqa_row − 4` exactly — took throughput to
**3.2×** and is `MODIS_L2` D21. Six columns were added while the L2eqa group was open:
`l2eqa_modis_std_3x3`, `l2eqa_modis_num_3x3`, and the geolocation of block elements 1
and 3.

**`satdat1` is Intel**: `CLAUDE.md`'s D31 `arch -arm64` fails here before MATLAB is
reached, and the plain `/Applications/MATLAB_R2025b.app/bin/matlab` is what works. That
is still uncorrected in `CLAUDE.md`.

**Next, and nothing is in flight. The first item is the one that was waiting on the
run** — Peter's call on 2026-09-12 was to run the comparison over all ten years at once
rather than per year, and the data for that now exists:

1. **Run `compare_natural_vs_nearest_sigma.m` over all ten years.** The 2002 result
   below — σ_AMSR-E 0.3669 → 0.3637 °C, −0.9 % — is a half-year and Peter deliberately
   deferred the rest.
2. **Measure whether σ_AMSR-E's +0.018 slope against ΔT₃ₓ₃ goes to zero.** Recorded
   below as still unmeasured and the more consequential claim, and it was not attempted
   on one half-year.
3. Decide whether the ~35 scripts hard-coding `l2eqa_amsre_sst` or a `matchups_*` path
   are converted in one sweep or on demand.
4. The new `l2eqa_modis_std_3x3` is unused so far — it was added because it bears on
   within-L2eqa-cell variability, which is the cloud-edge story of §7.3.

#### 2002 passed the validation (Task #32, new issue folder)

`ISSUE_ANALYSES/Matlab/compare_natural_vs_nearest_sigma.m` runs the §6.2 cascade on the
old and new parquet for one year and reports three σ triplets — each file on its own
rows, and both on the rows surviving in both. Full numbers in
`ISSUE_ANALYSES/natural_neighbour_rebuild/README.md`.

**Iterative-3σ, 2002 only, per-year clip:** σ_AMSR-E 0.3669 → 0.3637 °C (−0.9 %), σ_MODIS
0.2814 → 0.2801, σ_buoy 0.2401 → 0.2404. sd(natural − nearest) = 0.0862 °C over 548,307
rows with mean −0.0000 — unbiased, and beside the 0.0756 °C measured at field level for
orbit 003521 when D56 was written. All 1,606,530 rows are present in both files in the
same order, and every cascade input other than AMSR-E is `isequaln`-identical, which is
what licenses attributing the whole σ change to the regridding. Post-cascade N falls
61,674 → 61,342, a 0.55 % loss, all of it at stage 3.

**The direction matches the prediction; the magnitude is smaller.** Item 8 above estimated
σ_AMSR-E 0.374 → ~0.367, about 2 % down. Measured is 0.9 % down, consistent with that
estimate having used the field-level sd without allowing for the post-cascade population
being the clear-sky, low-gradient subset where the two regriddings agree best.

**Still unmeasured for this rebuild:** whether σ_AMSR-E's +0.018 slope against ΔT₃ₓ₃ goes
to zero, which is the more consequential claim in item 8 and the control that items 4, 5
and 7 rest on. Not attempted on one half-year.

**The coverage loss now has a number and wants a decision.** The natural-neighbour column
is NaN on **114,030** rows where the nearest-neighbour column had a value, against 4,590
the other way — a 16.5 % net loss of raw AMSR-E coverage, in line with the 15.8 % the spec
had already flagged and set aside. The cascade loses only 438 rows (0.55 %) to it, because
stage 2's 3×3 screen has already removed most, so the σ comparison is unaffected. But the
loss is real, repeats in every year, and will move the manuscript's N. **Not analysed:**
where those rows sit geographically, and whether the 4,590 gained have a benign
explanation.

**Next on this thread:** **not** per-year — Peter's call, 2026-09-12: the analysis will be
run on all ten years at once when processing finishes, which gives confidence in the
rebuilt parquets as a whole. So this waits.

#### The coverage loss is two things, and one of them is a bug (Task #33)

Ten lost rows were diagnosed against the orbit files, reproducing
`regrid_AMSRE_to_L2eqa.m`'s `griddata(...,'natural')` call locally. Write-up in
`ISSUE_ANALYSES/natural_neighbour_rebuild/README.md`.

**8 of 10 are what Peter expected**: natural-neighbour refuses to step over AMSR-E cells
with no retrieval, where nearest-neighbour reaches past them to a good cell further away.
Re-running the interpolation with the NaN-SST samples removed recovers a value within
0.01–0.15 °C of the old one in every one of the eight. Good AMSR-E SST existed within
50 km in all ten cases, so nothing here is a data gap — it is the stencil straddling bad
cells.

**The other 2 are a longitude-convention defect.** `AMSR_E_lon` and `L2eqaLon` are each
stored continuously unwrapped on **independent branches** — orbit 002993 has
[−85.29, 363.74] against [−551.24, −1.77] — and the `griddata` call reconciles neither.
At one matchup the nearest AMSR-E sample is 2,972 km away in the raw frame and 4.5 km
away once unwrapped by 360°. The query is thrown outside the convex hull by the branch
mismatch alone. **14 of 2,309 orbits in 2002 lose 100 % of their AMSR-E matchups**, orbit
000884 among them — all 934,264 of its `L2eqa_AMSR_E_SST` cells are NaN. A 50-row sample
puts 7 of 25 lost rows (28 %, 95 % interval ~12–49 %) on this mechanism against 1 of 25
kept. **The defect is upstream, in the orbit regrid, not in `build_natural_matchups.m`.**

**It costs coverage, not correctness** — checked, because a displaced query could in
principle return a value from the wrong part of the orbit. Against `native_amsre_sst`,
a direct index that cannot be displaced, the new field beats the old on every measure:
sd of difference 0.1312 against 0.1566 °C, rows beyond 3 °C 25 against 105, sd against
the buoy 0.8037 against 0.8109.

**So the σ comparison above stands**, and **the rebuild will not be restarted (D57)**.
The fix goes in later, to a **new parquet filename**, so the two generations coexist and
the numbers are swapped in when the second exists; Peter keeps writing against the
current ones meanwhile. Quantified rather than assumed: dropping all 405 post-cascade rows the new
field loses moves σ_A by −0.0016 °C, and a longitude fix recovers only the
branch-mismatch quarter of that, so ~0.0004 °C. Separately, excluding every post-cascade
row whose AMSR-E value sits more than 0.5 °C from the direct-index `native_amsre_sst`
(104 rows of 61,342; none beyond 3 °C) moves σ_A by −0.0006 °C. Both routes are two
orders of magnitude under the 0.0032 °C the rebuild itself moves σ_A, and the manuscript
reports σ to 0.01 °C. **No reported σ and no discussion changes; only N, which the
rebuild was already going to change anyway.** Task #33 stays open as a `MODIS_L2` defect.

**And the dropped rows turn out to be an argument *for* the rebuild.** Their raw
AMSR-E−buoy sd is **1.90 °C** against 0.50 on the rows the new field keeps, while
MODIS−buoy is nearly unchanged — the fault is specifically in *A*. The natural-neighbour
field is screening out bad AMSR-E, not losing good AMSR-E: these are exactly the places
where nearest-neighbour reached past missing cells for a distant value and got a poor
one.

### The 1 km MODIS three-way — test run done, as two analyses (Task #34)

Swapping the footprint-convolved MODIS for the single 1 km pixel nearest the buoy, so
*M* and *B* share a scale. **Run as two separate analyses**, one per 1 km field, at
Peter's instruction (2026-09-12). 2002, like for like on identical rows:

- `regridded_sst_center`: convolved 0.3646 / 0.2781 / 0.2406 → 1 km 0.3934 / 0.3410 / 0.1821
- `SST_In_center`: convolved 0.3635 / 0.2786 / 0.2402 → 1 km 0.3945 / 0.3691 / 0.1838

**The σ_buoy drop is an artefact of the inversion, not a finding.** The implied pairwise
sds move convolved → 1 km as AMSR-E−MODIS **+0.062** (`regridded`) and **+0.082**
(`SST_In`), AMSR-E−buoy flat as it must be, and MODIS−buoy **+0.019** and **+0.044**.
Putting MODIS on the buoy's scale makes the MODIS–buoy agreement slightly *worse* for
both fields; σ_B falls only because V_AM rose more. The 1 km pixel carries the full 1 km
noise with none of the convolution's averaging.

**The separation is now measured** (`buoy_modis_separation_2002.pdf`): in the analysed
population the pixel sits a **median 0.61 km** from the buoy (`regridded`) and 0.55 km
(`SST_In`), against 7.26 and 5.24 km over all available rows. It is stage 2's 3×3 screen,
not the 50 km search, that makes the scales match — which is also why the distance cut is
nearly a no-op under the full cascade.

**`SST_In_center` is the noisier M** by 0.028 °C in σ_MODIS, the opposite of what its
quality mask suggests, and **the separation does not explain it** — `SST_In` lands closer
to the buoy (81.2 % against 68.0 % within 1 km) and loses anyway. Field and mask remain
confounded. `regridded_sst_center` is the right primary for the manuscript, being the
field the convolved value is built from.

**D58: the stratified work carries `regridded_sst_center` only**, since it is the
convolved value's own source and so differs from it in scale alone, where `SST_In_center`
differs in provenance, quality masking and pixel all at once. `SST_In_center` stays in the
issue README as a 2002 reference point.

Write-up, both distance sweeps and the figure in
`ISSUE_ANALYSES/one_km_modis_three_way/README.md`. Nothing is stratified yet, and the
cloud-edge cut is the one that matters most.

### The rebuild is finished — all ten years, 2026-09-15

`PCC-matchups_natural/` holds 2002–2011 and no `.inprogress` locks. Launched 2026-09-11
15:00 CEST, so the whole record took **just under four days** on three workers.

Measured per-year durations: 2002 10.05 h (half year), 2003 21.04, 2004 22.20, 2006
27.80, 2007 25.23, 2009 31.16, 2010 27.51 h. **A full year is 21–31 h** with three workers
contending. The size model weakened as data accumulated — refitting the six full years
gave hours ≈ 17.6 + 0.019 × MB with residuals of ±2.4 h against ±0.5 h on the first three
points — so file size turned out a poorer predictor than it first looked.

**The share drops without warning and MATLAB does not survive it.** It went away mid-run
twice on 09-13 and again before this session's first read; on one occasion the parquet
reader *crashed* rather than erroring (fault in `libmwparquetcore`), losing a ten-minute
read. The source cache is therefore **per year**: a drop costs one year, and the shell
re-invokes. All ten years cache in about twenty minutes.

The logs in `PCC-matchups_natural/logs/` never received a single write after launch — all
still carry their 2026-09-11 15:00:49 mtime. They were no use at any point.

### The comparison documents, now split in two

`DOCS/three_way_comparisons.md` is **2002 alone** (N = 57,644) and
`DOCS/three_way_comparisons_full_record.md` is **all ten years** (N = 2,787,641), at
Peter's instruction 2026-09-16. Both carry the same six configurations, the same
definitions table naming every parquet column, and bootstrap intervals on every σ. The
full-record one is the version to cite; the 2002 one exists to show the shape of the
comparison on a small fast sample.

**In both, configuration 1 is evaluated only on rows where configuration 2 also has an
AMSR-E value** — the restriction Peter asked for, which the shared row set has enforced
since it was introduced. It is now stated explicitly at the top of each document.

**Headline for the manuscript triplet**, full record, configuration 2 on the shared row
set: σ_AMSR-E **0.3617**, σ_MODIS **0.2641**, σ_buoy **0.2226**. On its own clip and its
own rows the same configuration gives **0.3686 / 0.2697 / 0.2423** over 2,883,194
matchups, which reproduces the published 0.374 / 0.270 / 0.243. The new section 8 of the
full-record document decomposes the gap: −0.003 from the rebuild itself, the rest from
the shared row set.

**The 10 km result survived the full record.** 1 km is worse than 50 km against the buoy
in all ten years under all three clip conventions. 10 km beats 50 km in **eight of ten
years** under the identical-N conventions and in **all ten** under the own clip; 2002 and
2005 are the exceptions and 2005's is a zero, not a reversal. Pooled it barely moved as
years accumulated: −0.0051 at four, −0.0061 at seven, −0.0058 at ten.

**A caution about these files.** On 2026-09-16 `DOCS/three_way_comparisons.md` was found
on disk in its original 2026-09-12 form, with the four-, seven- and ten-year rewrites all
absent. The file is untracked in git, so no git operation reverted it, and the cause is
unknown. Everything was rebuilt from the saved `.mat` results, which were intact. **Worth
committing these documents rather than leaving them untracked.**

**The bootstrap intervals are demonstrably too narrow.** ±0.0004 °C on σ_AMSR-E at
N ≈ 2.8 × 10⁶, against a year-to-year spread of 0.030 °C — **seventy times wider.** Direct
evidence for Task #2 / D12's pseudo-replication concern; until a block bootstrap exists
the between-year spread is the more honest error bar. There is no time trend in it:
σ_AMSR-E is highest in 2007 and lowest in 2004, σ_MODIS highest in 2003 and lowest in
2005.

### The algebra, collected — `DOCS/three_way_algebra.md`

Written 2026-09-16 at Peter's request, because these two facts were scattered through
transcripts and they explain most of what the project turns up.

**§1.2 added 2026-09-16, from Peter's own handwritten derivation.** The three-way
solution is a covariance: the M² and B² terms cancel and the remainder factorises, giving
**`σ̂_A²` = Cov(A − M, A − B)** — each recovered variance is the covariance of the two
differences taken from that instrument's point of view. It makes the formula stop looking
arbitrary, puts the method's three assumptions on one line as the three cross-terms that
must vanish, and yields `σ̂_A²` = `σ_A²` − `c` in a single step. Verified on 2009 to
4 × 10⁻¹⁶. It also records why §6.3 uses variances rather than sums of squares: the sum
form carries the squared biases, and on 2009 the gap is exactly ⟨A−M⟩ × ⟨A−B⟩.

**§1, why the three σ move against each other.** The inversion is a change of variables,
not new information: σ̂_A² + σ̂_M² = V_AM exactly, and likewise for the other two pairs.
Every derivative is ±½, so **each pairwise variance raises the σ² of the two sources that
form it and lowers the third by the same amount.** That is the whole explanation of the
1 km result (σ_buoy falls because V_AM rises), of the two-MODIS triplet (σ_buoy rises
because V_AM collapses), and of why σ_buoy is the fragile one — it is a quarter of the
terms it is assembled from, so it is ~2.6× as sensitive as σ_AMSR-E and moves the
opposite way.

**§2, the covariance term.** σ̂_A² = σ_A² − c, σ̂_M² = σ_M² − c, σ̂_B² = σ_B² **+ c**, which
is D13. An *uncorrelated* problem in one instrument stays in that instrument, so **c is
the only cross-contamination channel**. c ≤ σ̂_B² gives the bracket. **The satellite
ordering is exactly immune to c**, since σ_A² − σ_M² = σ̂_A² − σ̂_M² whatever c is. c is
not identifiable from the three pairwise differences, is identifiable in principle from
the full covariance matrix but not in practice on this data, and only **Δc** between
sub-populations is measurable — ≲0.002 °C² night to day, wind-matched.

### An AMSR-E problem does not leak into the other two σ (Task #36)

Peter's 2026-09-13 proposal — take the headline σ from the cleanest AMSR-E regime, low
latitude and night, because there AMSR-E's problems do not flow into the other
comparisons. **Measured on all ten years; the premise does not hold and the proposal has a
consequence that has to be faced.** Write-up in
`ISSUE_ANALYSES/correlated_uncertainties/NOTES_clean_regime_and_delta_c.md`.

An extra **uncorrelated** AMSR-E error lands entirely on σ_AMSR-E; only c = Cov(a, m) can
reach the other two. Using σ̂_M² − σ̂_B² = (σ_M² − σ_B²) − 2c to difference night against
day — **after removing the stage-4 wind confound, which is the Task #26 trap and which
inflates the apparent effect five- to fiftyfold** — gives **Δc ≲ 0.002 °C²**, and
+0.00025 [−0.0005, +0.0010] in the band where the invariance assumption holds best.

**The direct estimator is confirmed unusable**, as `NOTES_estimating_correlation.md` §3
predicted: its own free check Cov(A,B) = Cov(M,B) fails by +0.24 °C² against a ceiling on
c of 0.059 — four times the range c may occupy. Whether c is large and *constant* remains
open; the four-way collocation is still the route.

**The latitude pattern is physics running the wrong way for leakage.** σ_AMSR-E rises
0.290 → 0.497 from tropical night to high-latitude day while σ_MODIS **falls** 0.294 →
0.207, corr −0.93; leakage through c would move both the same way. And σ_buoy spans 0.147
to 0.316, correlating +0.87 with sd(MODIS − buoy) — it is dominated by representativeness,
not buoy instrument error, which is a result §7.1 should want.

**The consequence: selecting that regime flips the satellite ordering.** All matchups give
σ_AMSR-E 0.369 > σ_MODIS 0.270; < 15° night gives σ_AMSR-E 0.284 **<** σ_MODIS 0.315. Low
latitude at night is the best regime for AMSR-E *and the worst for MODIS* — which is what
contribution S4 already reports.

### The cost of that choice, written out — `DOCS/headline_sigma_options.md` (Task #37)

At Peter's request, 2026-09-15. **B — the < 15° night headline — gains one real thing**:
because c ≤ σ̂_buoy², its smaller σ̂_buoy tightens §7's correlated-error bracket from
σ_AMSR-E ∈ [0.369, 0.441] to **[0.284, 0.320]**, σ_MODIS from [0.270, 0.363] to
[0.315, 0.348], and **r_AM ≤ 0.196 against 0.367**. The satellite σ go from being known to
~0.08 °C to ~0.03 °C.

**It pays with three of the four scientific contributions.** S1's ordering inversion
reverses and B's numbers land close to Gentemann's own; S3 and S4 lose their domain
entirely (R5/R6 are high-latitude daytime; S4 *is* the latitude dependence). **S2 does
survive** — measured 2026-09-16 and in fact a *cleaner* demonstration inside B, where
σ_MODIS rises +0.164 across the cloud-edge bins while σ_AMSR-E moves only +0.009 and
σ_buoy +0.010, against +0.040 and +0.033 outside it. But its floor and ceiling both move
(0.270 → 0.305 and 0.373 → 0.469), so the numerical tie between the ceiling and
Gentemann's L3 σ_MODIS — which §2 offers as the mechanism for the S1 inversion — is lost.
Fifteen of the 24 strata go, and §7's buoy paragraph reverses direction since σ_buoy
0.1475 is *below* Gentemann's 0.20.

**One point worth adding to the paper whichever way this goes:** the satellite ordering is
**exactly immune to c**, since c enters both satellite variances identically, so
σ_A² − σ_M² = σ̂_A² − σ̂_M² regardless — +0.0631 °C² under A, −0.0186 under B. §7 does not
currently say that, and it strengthens S1 as it stands.

**A third option is offered:** keep A as the headline and report B's tightened bracket as
a *stratified* result inside §7's correlated-error paragraph, which keeps S1–S4 and turns
the latitude dependence of the bracket into a finding rather than a choice of sample.

**The decision is Peter's and has not been taken.**

Four threads are open. The first two are related — the second is evidence for the
first — but neither blocks the other. The fourth is the newest and the only one with a
manuscript edit waiting on it.

### 1. The bootstrap in §6.5 — the live agenda (Task #2)

**Peter wants a critical take on whether the §6.5 bootstrap is the right way to
quantify uncertainty on the σ estimates.** This has not been discussed in depth. The
points below are open questions identified from reading the manuscript, staged for that
conversation — **not settled conclusions**, and D12 is explicitly marked under review.

What §6.5 currently does: resample the matchup table with replacement to its original
size N, recompute the three-way solution, repeat B = 1000, report the [2.5, 97.5]
percentile interval; stratified analyses bootstrap independently within each stratum.
Cites Efron & Tibshirani (1986) for the method and Tsamalis (2022) for sample-size
adequacy. The text is explicit that the interval captures **sampling variability only**.

1. **Pseudo-replication / effective sample size.** The row-wise bootstrap treats
   ~2.9 M matchups as independent draws. They almost certainly are not: SST fields and
   retrieval errors are spatially autocorrelated well beyond the 25 km matchup radius,
   the same buoy is sampled repeatedly over time, and atmospheric error is shared
   across nearby matchups. If the effective sample size is far below N, an i.i.d.
   bootstrap **understates** the sampling uncertainty, and the ≲ 0.002 °C width is the
   symptom. A **block / cluster bootstrap** — resampling whole buoys, orbits, 2° cells
   or months rather than rows — is the natural alternative to weigh. Note D7: iterating
   over buoys controls *within-orbit* duplication but not across-time repetition of the
   same buoy.
2. **Is the CI even the dominant uncertainty?** The correlated-error bias in §6.6 is
   8–18% of the σ values — tens of milli-°C, one to two orders of magnitude larger than
   the bootstrap CI. Worth stating the two side by side so a narrow CI is not read as
   "σ is known to ±0.001 °C".
3. **Choice of interval.** Percentile intervals are fine for near-symmetric large-N
   estimators, but σ_buoy shows non-Gaussian structure (the MAD-vs-iterative gap, 0.169
   vs 0.243). If its bootstrap distribution is skewed, a BCa interval could matter
   there. Probably negligible for the satellite σ.
4. **Negative-variance resamples.** Triple collocation can yield σ² < 0, especially in
   sparse strata (spatial cells, tail cloud-edge bins) or under strong shared error.
   Does any resample do so, and how is it handled? Relevant to Figs. 6 and 7 and to the
   CI whiskers in Fig. 3.
5. **Stratified-bootstrap reporting.** The text says N exceeds Tsamalis's floor "in
   every stratum reported" — worth having the per-stratum counts to back that up,
   especially the sparsest 2°×2° cells (masked below 100 matchups) and the 8-invalid
   cloud bin.

**Suggested first move:** decide what quantity the interval is meant to represent —
sampling noise of the estimator, or total uncertainty on the physical σ — then judge
the i.i.d. bootstrap against that goal. Items 1 and 2 are the highest-leverage.

**Measured 2026-08-06, and it narrows the list.** Task #14's Experiment 1 shows that on
synthetic Gaussian triples with genuinely independent matchups, the bootstrap standard
deviation matches the empirical spread of the estimator over 500 independent
realizations to within 0.95–1.05, at every one of ten σ levels and for all three
instruments. **The bootstrap machinery itself is not the problem.** So the suspicion
in item 1 above — that the reported interval is too narrow — cannot be explained by
the resampling scheme in the abstract; it has to come from an assumption the
simulation does not break. That leaves pseudo-replication (item 1's *effective sample
size*, still untested), the heavy tails of §6.4, and correlated satellite errors
(Task #14 Experiment 3, not yet run). Items 3–5 are untouched by this.

### 2a. The southern-hemisphere anomaly is two phenomena, not one (Task #19, 2026-08-14)

Peter's reading — southern, afternoon, austral winter, absent at night, one side only —
was tested against the seasonal accumulators
(`ISSUE_ANALYSES/Python/day_night_swath_asymmetry.py`). It splits in two:

- **A day/night-symmetric elevation** of σ(A−B) at 40–50°S. JJA night 0.589 / 0.594
  against day 0.576 / 0.612. **Not solar**, and the premise that there is no night-time
  anomaly is wrong.
- **A day-only left–right asymmetry** on top of it. Mean right-minus-left over 30–55°S:
  σ +0.022 to +0.084 by day against ≈ 0 at night; **bias +0.104 to +0.285 by day against
  +0.020 to +0.050 at night**. Present in every season; the σ part peaks in **MAM**, not
  JJA.

**Two controls, added 2026-08-14 at Peter's insistence, and they sharpen it:**

- **MODIS shows none of it.** mean(M−B) across-track asymmetry never exceeds 0.024 °C in
  any season on either branch and has no day/night structure, against **+0.124 to
  +0.286 °C by day** for mean(A−B). An order of magnitude, and only AMSR-E has it — so his
  thesis that AMSR-E is unlike MODIS survives the check.
- **Scan tilt is real but does not bite.** The two halves of a row sit ≈1.3° apart in
  latitude (right further from the Equator), but the offset has the **same sign on both
  branches**, so it cannot manufacture a day/night difference, and correcting for it moves
  every number by < 0.02 °C.

**Correction to the first reading:** "≈0 at night" was too strong for JJA (σ asymmetry
+0.028). The **bias** is the cleaner discriminator, day/night ratios 4–14, and JJA is its
*weakest* season. **The story is daylight, not winter.**

**Wind is ruled out on structural grounds, as Peter argued.** Wind, waves and SST
gradients are isotropic across the swath, so they cannot make one half differ from the
other at matched latitude, season and local time. Only viewing geometry can — which also
disposes of instrument heating.

**Glint is suggestive, not established:** corr(|SZA − 55°|, σ asymmetry) = **−0.70** over
16 day-branch cells, but they are not independent so no p-value applies. An earlier
version of the test keyed on the raw σ **failed** — the peak latitude does not track the
Sun — and the signature appears only in the asymmetry.

**Mechanism dropped, 2026-08-14 (Peter's call).** The glint-angle computation is not being
pursued: the evidence was a proxy over non-independent cells, an earlier version of the
test failed outright, and even the full geometry could not separate glint from the
local-solar-time gradient across the swath, both being day-only. **The phenomenon is what
the paper reports** — a daytime across-track bias asymmetry of 0.12–0.29 °C in AMSR-E,
every season, absent at night, absent from MODIS — with the mechanism left to the
follow-up paper on error structure, matching the manuscript's existing posture on the R6
bulge.

Also incidentally: **31 %** of R6/JJA's pooled variance is the across-track bias gradient,
not scatter.

**§6.7's homogeneity claim was corrected the same day.** "drawn to be internally
homogeneous" overclaimed — the boundaries were placed by eye, and within-region sd averages
0.051 °C against 0.108 over the grid, so stratifying removes about half the spread rather
than producing uniform regions. R3 alone spans 0.371–0.783 °C. The section now says so.

### 2. Orbit-position dependence — runnable now, no longer waiting on Peter

Three tasks are open here. They were blocked on Peter running MATLAB; **since 2026-08-09
they are not** — Claude runs MATLAB directly (D31, and see `CLAUDE.md`). Nothing below is
waiting on anyone; it is waiting to be picked up.

- **Task #6** is the only one genuinely mid-flight: 6.1 and 6.2 are done, 6.3 is a
  preview, and the **day/night split of the attribution has not been run**. Steps 3
  and 4 — reproducing the three-way σ pooled versus after removing the
  across-track-position mean, then the seasonal/annual control — are what turn this
  from an observation into a number the manuscript could use. Only after that does a
  manuscript subsection get proposed, and that proposal is approval-gated.
- **Task #8** needs one run to confirm Figure 3 renders as intended.
- **Task #9** needs Peter's runs of `annual_orbit_position_datasets` and
  `seasonal_orbit_position_datasets` — **and two answers**, which are the only things
  in this repo waiting on a decision rather than a computation:
  - **D19**, no orbit sub-sampling (each year/season uses all its matchups rather than
    a fixed 1000/5000 orbits);
  - **D20**, DJF as a month-of-year composite (Dec + Jan + Feb of the *same* calendar
    year) rather than the meteorological Dec(Y) + Jan/Feb(Y+1) winter. **Until this is
    settled, do not describe any seasonal result as "winter".**
- **Task #12 is done** (2026-07-29/30, on `cornillon-laptop`) — the six-region ×
  four-season σ partition above, plus the region overlay on `plot_seasonal_std_maps`.
  Its own open items: bootstrap CIs on the 24 triples, the Task #6.3 σ-impact test per
  region, and a genuinely geographic (lat/lon) version of the partition.
- **Task #13** — the trend and seasonal comparison over the annual/seasonal datasets —
  cannot start until #9's datasets exist.

### 3. Correlated uncertainties — Task #14, all four experiments run

A four-experiment Monte Carlo on how an AMSR-E–MODIS error correlation biases the
three-way σ, and on whether the bootstrap measures the uncertainty honestly. Destined
for an appendix. **All four are run** (2026-08-06); the four PNGs are in
`ISSUE_ANALYSES/correlated_uncertainties/`. Headline: **the bootstrap/empirical SD
ratio stays in 0.94–1.06 in every case, every instrument, every experiment** — the
bootstrap is honest wherever the matchups really are independent. Experiment 3
reproduces Experiment 2 to 1.4 × 10⁻⁴ °C (within its 500-realization noise), which is
the true-SST invariance demonstrated on a figure. Experiment 4 traces the analytic
bias curve; re-run at σ_AMSR-E = 0.42 and σ_MODIS = 0.33 — the values §7.1's buoy bound
implies at a 0.15 °C drifter — its σ_MODIS turns negative between r = 0.78 and 0.89,
against a predicted 0.33/0.42 = 0.786. Code: `ISSUE_ANALYSES/Matlab/correlated_sigma_simulation.m` and
`plot_correlated_sigma_simulation.m`; notes in
`ISSUE_ANALYSES/correlated_uncertainties/README.md`. Renumbered to six on 2026-08-06,
interleaving a sampled-true-SST variant after each of the original three.

- **Experiment 1 is run and its figure approved** (r = 0, σ_AMSR-E sweeping
  0.30 → 0.63): recovered σ tracks the input to ≤ 0.0006 °C, and bootstrap SD /
  empirical SD = 0.95–1.05 throughout. See the addition to thread 1 above — this is
  the result that matters. The σ_AMSR-E upper end was 0.83 in the first run; Peter
  confirmed that was a typo for 0.63 and it has been re-run.
- **Experiments 2–6 are held on two design answers**, which is what this thread is
  now waiting on:
  1. **The true SST cancels identically**, so experiments 2, 4 and 6 as specified are
     exact nulls. Measured, not argued: one fixed set of error draws with real buoy
     SSTs (sd 6.70 °C), a Gaussian field (4.99) and a constant field (0) gives the
     same σ to 5.6 × 10⁻¹⁷ °C. Making the SST matter needs a T-dependent error or an
     estimator solving for per-instrument sensitivities.
  2. **Whether to adopt the instrument/retrieval decomposition** for experiments 5
     and 6 — see Task #14's write-up. It caps the physically reachable error
     correlation at r ≤ 0.67 on Peter's own numbers, and it bounds the correlated-error
     bias by σ̂_B², giving σ_AMSR-E ≤ 0.446 and σ_MODIS ≤ 0.363 °C from the
     manuscript's three headline numbers alone. That would convert §7.1's one-sided
     "lower bounds" hedge into a two-sided bracket.
- **Experiment 5 will substantially duplicate §6.6 / §7.6 / Figure 8.** Peter's ruling
  (2026-08-06) is to go with the new plots because the body is being rearranged anyway.
  Correlated-error sensitivity is contribution 2 of the five, and §2 and §7 mirror each
  other deliberately (D15) — the rearrangement has to preserve that.
- **Peter's per-matchup σ sampling is a separate mechanism** from correlated errors: it
  makes the σ *values* correlated across matchups, leaving the errors conditionally
  independent, so it produces heteroscedasticity and **no** three-way bias. It is the
  right generator for the observed cross-stratum scatter, not for the bias.
- **Task #15's Monte Carlo is done** (2026-08-06),
  `ISSUE_ANALYSES/Matlab/binned_error_correlation.m`. The binning idea is sound and its
  accuracy requirement is now quantified — and no source in this study meets it. Peter's
  identity Corr(SST_A,SST_M) = (Var(T)+Cov)/√((Var(T)+σ_A²)(Var(T)+σ_M²)) is exact
  (0.997621 measured, 0.997621 predicted), but Var(T) = 44.6 °C² swamps a covariance of
  ≤ 0.06, so the whole admissible range moves the raw correlation by 0.000817. Binning
  works only as the within-bin SST variance v → 0, with bias ≈ v/(σ_Aσ_M), needing an
  SST reference good to **0.083 °C**; and **binning on a measurement sets v to that
  measurement's own error variance**, so the buoy inflates r̂ from 0.263 to 0.366 while
  either satellite collapses it to ~0.03. It needs a fourth independent source — the
  four-way collocation in the lower-priority threads below. Details in Task #15.

### 4. The 3x3 homogeneity stratification, and what it settles (Tasks #28-#31)

**Where this stands: Tasks #28, #30 and #31 are done; Task #29 — the §7.1 rewrite —
is the open item.** The chain of results is in
`ISSUE_ANALYSES/Reproduce_manuscript_tables/`, in `estimator_ratio_diagnostics.md`,
`three_way_by_3x3_range.md` and `region_season_low_dT3x3.md`, with nine scripts in
`ISSUE_ANALYSES/Matlab/`. Decisions D45–D50.

**1. The iterative-3σ clip is a satellite clip, not an AMSR-E clip (D45).** It removes
96.1 % of matchups where AMSR-E is the anomalous source, 94.5 % where MODIS is, and by
construction 0 % where the buoy is. That explains every ratio between Table 3's
estimator columns, including why σ_buoy *rises* under clipping. The MODIS
unclipped/clipped ratio of 1.156 sits 30 orbit-cluster bootstrap SD from 1 and, more
usefully, 27 SD above the Gaussian clip-geometry null of 1.0154 — which is identical
for both satellites, so the 1.26/1.16 asymmetry is about tails, not about which pair
the clip used.

**2. The anomalies are a scene property (D46).** Anomalous MODIS and AMSR-E co-occur
4.2× more often than chance and then agree with each other 88 % of the time — the buoy
is the odd measurement out. That rate rises **57-fold** across deciles of local 3×3 SST
heterogeneity, on western-boundary-current fronts, with collocation distance and time
offset flat across every category.

**3. So a homogeneity index was built, and it works.** `dT3x3` = max−min MODIS SST over
the 3×3 L2eqa neighbourhood (30 km). Binned on it, σ_buoy falls from the headline 0.243
to **0.154** °C in the most homogeneous decile and rises to 0.435 in the least, while
σ_AMSR-E moves only 0.379 → 0.391. A cut at `dT3x3 < 0.155` keeps \num{284903}
matchups, so the representativeness contribution can be squeezed hard without running
out of data.

**4. And it answers the AMSR-E question (D50).** Rerunning the 24 strata of Table 4 on
that decile: σ_buoy falls 30–43 % in every region while σ_AMSR-E reshuffles within noise
(scattered in sign, mean +0.0024 °C, rms 0.0137 against 0.0975 for the buoy), and the
R6−R5 JJA contrast **strengthens** from +0.181 to +0.203 °C. The swath structure and the
|latitude| dependence are not point-versus-areal artefacts. All 24 strata keep more than
2,400 matchups; the run carries B = 500 bootstrap CIs.

**5. And the other end of the lever closes it (D51).** The same 24 strata on the
*least* homogeneous decile (`dT3x3` ≥ 0.835 °C, N = \num{289470}, smallest stratum
3,352, B = 500) complete a two-tailed test. Across all matchups, the bottom decile and
the top decile, σ_AMSR-E region means move by at most **0.021 °C** — over a 5.4-fold
change in local SST range — while σ_buoy rises by a factor of **2.8** and σ_MODIS by
1.5–1.9. A one-tailed cut could be read as having merely removed noise; this cannot.
Caution recorded in D51: in the top decile σ_buoy becomes the largest of the three σ in
R1, R3, R5 and R6, which is representativeness dominating the residual rather than buoy
error, and §7.1's hedge must survive any new text.

**Written into the manuscript so far: §6.8 only** (Task #31), defining `dT3x3`, its
distribution and the decile boundaries, with `LATEX/figures/fig10_modis_3x3_range.pdf`.
`main.pdf` rebuilds to 31 pages with no undefined references.

**Next, in order.** (a) Task #29, the §7.1 *Robustness across estimators* rewrite, which
needs two calls from Peter: whether to say σ_buoy is 13–18 % lower under a buoy-aware
clip (D45 live tension), and how to phrase D47's partial reversal of D44. (b) A results
subsection reporting the `dT3x3`-stratified solutions — the Table-4 companion
(`table_region_season_low_dT3x3.tex`) and a figure are already built and staged in the
issue folder, not yet in `LATEX/`. (c) §6.8 does not mention the fixed physical edges
(0.5, 1.0, 1.5, 2.0 °C) used for the Table-3-format tables; it needs a sentence if those
tables go in.

**6. And σ_buoy is linear in ΔT₃ₓ₃, which tightens §7.1's bound (D52, D53).** Solving
each ΔT₃ₓ₃ bin on its own, σ_buoy = 0.118 + 0.244·ΔT₃ₓ₃ °C on fixed 0.05 °C bins over
0.055–1.79 °C, R² = 0.9946. σ_MODIS rises at 0.097 and σ_AMSR-E at 0.018 — flat, again.
The intercept is σ_buoy extrapolated to no gradient across the 3×3, which is an **upper
bound on the buoy instrument error** and roughly half §7.1's headline σ_buoy ≤ 0.24 °C.
Two hedges are built in: ΔT₃ₓ₃ comes from 10 km averages, so sub-10 km structure stays
inside the intercept, and the smallest bin measured sits at 0.055 °C, so the intercept is
read off a line rather than measured. **No floor is resolved** — σ_buoy keeps falling to
0.138 °C at ΔT₃ₓ₃ = 0.080 with no sign of flattening.

**7. Most of that slope is sampling geometry, and the shape is now the open question
(D54).** Nine independent draws from a Gaussian of sd *s* have expected range 2.9700·*s*,
so a patch with max−min = ΔT₃ₓ₃ has *s* = 0.337·ΔT₃ₓ₃, its nine-cell mean scatters by
*s*/3, and one element differs from that mean by √(8/9)·*s* = 0.317·ΔT₃ₓ₃ against a
measured slope of 0.239. At ΔT₃ₓ₃ = 1.79 °C the geometry predicts 0.568 against a
measured 0.586 — representativeness is essentially all of σ_buoy there; at 0.055 °C it
predicts 0.017 against 0.112, so almost none. **The slope is representativeness and the
intercept is not.**

**What is not explained, and is the live scientific question in this thread.** σ_buoy and
σ_MODIS are *linear* in ΔT₃ₓ₃, not quadrature. Two candidates are ruled out by
measurement: it is not the three-way inversion, since sd(M−B) is directly measured and is
itself linear (rms 0.0061 against 0.0172 for the best quadrature form); and it is not a
noise-selection effect, since rebinning on the eight neighbours alone, excluding the
centre cell, leaves every slope unchanged. The working idea is that the buoy's spatial
offset (median 4 km), the temporal offset (median 1.5 h, acting through advection) and
MODIS's footprint-convolution error all scale with the *same* local gradient and so merge
into one term ∝ ΔT₃ₓ₃ rather than adding as independent constants — which also explains
why σ_AMSR-E is flat, AMSR-E being the reference footprint and paying no such penalty.
That accounts for one term being proportional to ΔT₃ₓ₃; it does not explain why the
remainder adds linearly to it. **Next test, not yet run:** bin jointly on ΔT₃ₓ₃ and
collocation distance, and on ΔT₃ₓ₃ and |Δt|. If the slope against ΔT₃ₓ₃ scales with
distance, the mechanism is nailed and D54's unexplained factor of 0.75 falls out with it.

**A trap this thread walked into twice, recorded as D53.** Equal-count deciles cannot
answer a question about curvature. A wide, right-skewed bin reports ⟨σ²⟩^½ over its own
ΔT₃ₓ₃ distribution while the point is drawn at σ(median), which biases it **upward**;
decile 10 spans 0.835–10.285 °C and is 0.056 °C too high, which was the whole of an
apparent convexity. Deciles 1–9 are immune (mean − median ≤ 0.005 °C).
`dT3x3_aggregation_bias.m` predicts the offset to 0.003 °C. Use fixed-width bins for any
question about shape.

**8. An input-provenance problem found 2026-09-04, and it needs a decision before
submission (D56).** The AMSR-E value in `matchups_v2`, and therefore in every σ this
manuscript reports, is `amsreSST_on_modis` from the RSS `.mat` file — a **nearest-
neighbour** regridding. It is not the natural-neighbour `L2eqa_AMSR_E_SST` that the same
orbit's `.nc4` carries and that `regrid_AMSRE_to_L2eqa.m` produces. Confirmed over all
780 matchups of orbit 003521: sd(parquet − `.mat`) = 0.0000 against 0.0756 °C for the
`.nc`. §5 describes "the {\rss} {\amsre} {\sst} field regridded to the {\ac{L2eqa}}
grid" without naming a method, and reads more naturally as the `.nc` field than the one
used.

**Cost to fix is low and the effect is bounded.** Nothing needs regridding — the
natural-neighbour field already exists in every `.nc4`; the matchup extraction has to
read it instead of the `.mat` variable, and the matchups rebuilt. sd(natural − nearest)
= 0.076 °C at the field level bounds the change at ~4 % of σ_AMSR-E's variance, about
2 % in σ and downward, so roughly 0.374 → 0.367. The more consequential change is that
σ_AMSR-E's slope against ΔT₃ₓ₃, now +0.018, should go to about zero, **strengthening**
the flat-σ_AMSR-E control that items 4, 5 and 7 above rest on. **Unchecked:** whether
`l2eqa_amsre_wind_speed`, which drives the cool-skin correction and the diurnal-warming
filter, came from the same `.mat` source.

**Presentation, still being experimented with**Left alone deliberately.** The MODIS-odd hotspots are the Arabian Sea and the 13–19°N
tropical Atlantic dust corridor — an aerosol story rather than a gradient story, not
pursued.

### Lower-priority threads

- **Estimating r_AM**, the AMSR-E–MODIS error cross-correlation, is flagged in the
  paper as the natural next step, via a fourth independent SST source (Pathfinder L2,
  AVHRR/3, or reanalysis) — a four-way collocation. It is the route to a genuinely
  two-sided uncertainty on the satellite σ, and it interacts with the bootstrap
  discussion.
- **Prose cleanup:** prune the commented-out alternates and resolve the `\sout{}`
  fragments before submission.
- **Journal metadata and author affiliations** to finalize at submission.

### A note on lanes

D12 anticipates two concurrent sessions in this checkout — manuscript prose in
`LATEX/sections/**` and analysis in `ISSUE_ANALYSES/**`.

**The split went live on 2026-08-06, at Peter's instruction**, and the active thread is
now three sections: `## Active thread — shared state` (changed only at Peter's
instruction), `## Active thread — prose`, and `## Active thread — analysis`. Each
session rewrites **only its own**, and commits **only the paths its lane touched**.

## Active thread — attribution

**Lane:** Task #47, the GenAI-contribution attribution, **run 2 — from scratch** (D94, from
2026-11-12, session `4b800cc4`). Files: `DOCS/genai_attribution_prompt.md`,
`DOCS/attribution_comparison/run2/`, `ISSUE_ANALYSES/Python/attribution_upload_set_run2.py`.
**Not** `LATEX/`: the markers and Appendix (`14_appendix_ai.tex`) are rewritten from run 2's
result and handed to the manuscript lane. Run 1 (October) is recorded in
`attribution_comparison/SUMMARY.md`; its table and markers are not reused.

**Where it stands.**
- **Upload set:** `run2/upload/` (git-ignored, on `cornillon-laptop`), built at `7b5fc54`:
  stripped PDF, baseline as `.txt`, records, 35 batches; `run2/MANIFEST.md` has the expected
  headings, `run2/REDACTIONS.md` every removal.
- **Claude's stage 1: done.** `run2/claude_stage1.csv`, 80 ideas C01–C80 (35 i, 31 p, 7 E, 2 R,
  5 none), merged by a fresh agent from eight reader ledgers (`run2/claude_ledgers/`).
- **ChatGPT's stage 1: done (2026-11-13).** GPT-6.1 Terra in LibreChat (a university
  account). `run2/chatgpt_stage1.csv`: 91 ideas X01–X91 (57 i, 27 p, 4 E, 1 R, 2 none); 15 of
  them (X77–X91) not located in the manuscript. Batches 02–11 were first skimmed: LibreChat
  hands the model retrieved chunks, and the first/last-heading check missed it. From LOG P963
  every reply listed every `## ` heading, checked by `ISSUE_ANALYSES/Python/check_chatgpt_ledger.py`;
  batches 01–10 were re-read; all 35 pass. Ledgers in `run2/ChatGPT_ledgers/`.
- **ChatGPT's MERGE was narrowed** (LOG P1008–P1009): the logs had left its context, so its CSV
  has id, idea, section, anchor, first appearance, proposer and class only — no splits, prompts
  or evidence (first attempt: `run2/chatgpt_stage1_reply_attempt1.md`). **LibreChat memory is
  on** ("Updated saved memory"): Peter should clear it before stage 2.

- **Common list: done (2026-11-13).** `run2/common/common_list.csv`, 85 ideas K01–K85 (72 matched,
  9 Claude-only, 4 ChatGPT-only; 10 ChatGPT rows not in the manuscript dropped), built by a fresh
  agent from `run2/common/COMMON_BRIEF.md`; no class or split from either model. Notes in
  `common_notes.md`. The run procedure for next time is `DOCS/genai_attribution_procedure.md`.

- **Stage 2 (second read, fixed list K01–K85; LOG P1018).** Prompt: last section of
  `DOCS/genai_attribution_prompt.md`; ChatGPT gets `run2/upload/stage2/ideas.csv`. **Claude's side done
  (2026-11-13):** eight readers (`run2/claude_stage2/`, all 890 headings match) and a fresh scoring agent
  → `run2/claude_stage2.csv` (38 i, 40 p, 6 E, 1 none, 0 R). **ChatGPT's side done
  (2026-11-14):** all 35 batches read and checked (`run2/ChatGPT_stage2/ledger_batch_*.md`), then SCORE →
  `run2/chatgpt_stage2.csv` (37 i, 46 p, 2 E; all rules pass; 72 of 73 quotations verbatim — K84's is
  mis-cited, verbatim in `0912_0738 P6`) and `chatgpt_stage2_notes.md`. LibreChat drops older messages:
  from batch 09–10 ChatGPT could no longer see its earlier ledger or the first prompt, so from batch 13
  each batch message carried the definitions, reply format and latest ledger (`carry_message_*.txt`),
  and SCORE likewise (`score_message.txt`). First look: classes agree on 66 of 85 ideas.

- **Comparison: built (2026-11-14, LOG P1078).** `run2/COMPARISON.md`, generated by
  `ISSUE_ANALYSES/Python/attribution_stage2_comparison.py` from the two stage-2 CSVs: classes agree on
  66 of 85 (kappa 0.59); 19 class disagreements and 8 same-class ideas whose idea shares differ by 25+
  points, each with an empty "Peter's call" cell.

- **Ranked list with proposed calls: built (2026-11-16, LOG P1079).** `run2/RANKED.md`, generated by
  `ISSUE_ANALYSES/Python/attribution_ranked_table.py`: 81 ideas ranked by significance 1–5 (Claude's scoring,
  `run2/significance.csv`, rubric in the file), 4 removed as wording (K03, K10, K12, K17). Four log readers
  proposed calls on the 20 disputed ideas of significance 3 or more (`run2/adjudication/proposals_1–4.md`,
  brief `BRIEF.md`); the 5 disputed ideas of significance 2 were not adjudicated.

- **Idea list: built (2026-11-16, LOG P1080).** `run2/IDEAS.md`, generated by
  `ISSUE_ANALYSES/Python/attribution_idea_list.py`: K01–K85 in order, each with a full title, significance,
  both models' scores, any proposed call and a description written from the manuscript (`run2/ideas/`).

- **Re-ranked (2026-11-16, LOG P1081–P1082).** Significance-2 ideas dropped except K05 and K55 (Peter). Every
  other idea kept only if the assistant found a processing error, proposed a method choice that sets values,
  or originated an unasked result or interpretation; kept ones re-scored by Peter's rule (5 changed the
  Conclusions, 4 changed a value by more than a bootstrap SD, 3 otherwise). `run2/rerank.csv` → `RANKED.md`:
  24 kept (12 at 5, 1 at 4, 11 at 3); 9 drops marked borderline. K05 gets a footnote in the main text.

- **Borderline drops sorted (2026-11-16, LOG P1083)** by Peter's test: a result he asked for and would have
  seen himself is not attributed unless the assistant sorted out complex processing; one he might have missed is.
  K02, K11, K27 restored; K41, K52, K61, K62, K63, K71 stay dropped. Then every other kind-c drop (LOG P1084):
  K13, K38, K42, K56 restored. Then (LOG P1085) a flag of a figure or number contradicting the text is kept only at
  4–5: K02, K27, K38, K56 dropped. `RANKED.md`: 27 kept (12 at 5, 3 at 4, 12 at 3).

- **Marker placement (2026-11-18, LOG P1089).** `run2/placement.csv`: where each idea's marker would go,
  shown as a "Marker, if attributed" line in `IDEAS.md`.

- **Peter's review under way (from 2026-11-20, LOG P1090).** One idea at a time: his call goes in
  `run2/calls.csv` (Peter's call column of `RANKED.md`), his content into the idea's description, and an
  approved idea straight into the manuscript as an `\aic` marker and an appendix C entry. **All run-1 markers
  and entries are removed** (42 markers; entries in git history). Every marker is now a footnote pointing into
  Appendix C, with a link back (D96); `\aic[text]{id}` adds text to it. The journal's two required GenAI
  disclosures are drafted (§5.7 and the Acknowledgments), with the Claude and ChatGPT versions as red placeholders.
  Class upgraded to MDPI v6.5e (D95). Done: K05 (approved, idea share 70%, marker i1, with its own footnote). Marker labels are
  i/p numbered in approval order for now; renumber in manuscript order when the review is complete.

**Review complete (LOG P1119):** 24 contributions are marked, i1–i23 and p1 in manuscript order, each with a
footnote and an Appendix C entry; K13, K45 and K78 were rejected. **Next:** (1) the appendix paragraph "How the
shares were estimated" still says P.C. is reconciling the two models' estimates, which is now done. (2) The public copy, `three-way_SST_error_analysis_manuscript-public`, is published
by `./publish.sh` (D97, D98); before each later publish, read the log text added since the last one and add any
redactions to `DOCS/public_release/redactions.csv`. After stage 2: a project-independent procedure in `claude-config`, and the LibreChat lessons
in `DOCS/genai_attribution_procedure.md`.
