# Results vs Discussion vs Appendix — review of `07_results.tex`

Read-only review, 2026-11-02. Only live text was read (lines starting `%` and `\iffalse … \fi` blocks ignored). Files: `LATEX/main.tex`, `LATEX/sections/07_results.tex`, `08_discussion.tex`, `13_appendix_across_track.tex`; `06_methodology.tex` only for labels.

**Note on appendices:** `12_appendix_region_season.tex` is **not** `\input` in `main.tex` (commented out: "RETIRED 2026-08-07 (Task #20)"). The only live science appendix is `13_appendix_across_track.tex` (Appendix A, `sec:app_across_track`). Any "appendix" destination below other than Appendix A means a **new** appendix.

## Overall recommendation

The co-author is right, and the problem is concentrated rather than diffuse. About half of the live prose in §7 is interpretation, and most of it sits in three places: (1) the literature comparison in `sec:results_global` (Gentemann ordering inversion, O'Carroll/Tsamalis comparison and `tab:aatsr_comparison`), which is pure Discussion and is partly **duplicated** by the first paragraph of §8; (2) `sec:results_bounds`, whose title already says "Interpreting" — its reasoning belongs in §8, though its bracket numbers are results; and (3) the mechanism sentences attached to each measured pattern (wind, cloud edge, MODIS/buoy maps, coupling identity). Moving those, each with a one-sentence result stub left behind, would make §7 a clean report of measurements and give §8 a natural structure: comparison with L3/AATSR studies → bounds and representativeness → mechanisms (wind, cloud edge, spatial pattern) → reading the stratified values → limitations. Only two things are genuinely appendix material: the across-track MODIS paragraph (fold into existing Appendix A) and the sample-size/triangle-threshold detail in `sec:results_spatial` (better in §6 or a short new appendix). Conversely, §8 currently contains new results (the `f_A` numbers, `fig:sigma_scatter`, and the seasonal winter/summer numbers) that either move to §7 or are accepted as "results introduced in Discussion" — a choice for the authors.

## Ranked moves (most consequential first)

### 1. Literature comparison with AATSR studies, plus `tab:aatsr_comparison` → Discussion
- **Subsection:** Global three-way errors (`sec:results_global`)
- **Start quote:** "The two earlier three-way analyses of {\amsre} used the \ac{AATSR}, on \textit{Envisat}"
- **Length:** ~5 sentences, the whole of `tab:aatsr_comparison`, then the following paragraph beginning "Over all latitudes both published values exceed our upper bound" (~8 sentences). ~13 sentences + table.
- **What it does:** compares our σ_AMSR-E with O'Carroll et al. (2008) and Tsamalis & Saunders (2018); explains the difference by sampling latitude, footprint averaging, 3 h time separation, correlated error, AATSR dual-view.
- **Destination:** §8, new opening topic "Comparison with earlier three-way analyses", next to the existing Gentemann paragraph.
- **Why:** comparison with prior literature plus attribution of differences is Discussion by definition.
- **Stub?** Optional. If the north/south of 35°S night-time values (0.297, 0.409) are wanted as results, keep one sentence in §7; the table itself can travel with the discussion. Note `tab:aatsr_comparison` is also cited from the AMSR-E paragraph of `sec:results_spatial`.

### 2. Gentemann L2/L3 ordering inversion → Discussion, merged with §8 first paragraph (duplication)
- **Subsection:** Global three-way errors
- **Start quote:** "The most striking difference between the Gentemann estimates and our headline values"
- **Length:** ~5 sentences, plus the following paragraph "The higher buoy $\sigma$ in the present study has two likely sources" (~4 sentences).
- **What it does:** explains the inverted satellite ordering and the higher buoy σ by L3 cloud contamination and unmatched satellite areas.
- **Destination:** §8 first paragraph ("The present analysis and that of \citet{gentemann2014three} differ in their inputs"), which already gives "Three mechanisms drive the divergence". Merge the two into one paragraph.
- **Why:** pure mechanism + literature comparison, and currently said twice (§7 says two causes, §8 says three — they should be reconciled in one place).
- **Stub?** No; the Gentemann column already sits in `tab:three_way_summary`. A half-sentence "the satellite ordering is the reverse of that of Gentemann et al. (2014)" can stay if wanted.

### 3. `sec:results_bounds` reasoning → Discussion; keep only the bracket numbers in Results
- **Subsection:** Interpreting the headline values: bounds and representativeness
- **Start quote:** "Under the standard assumption of mutually uncorrelated errors the recovered $\sigma$ values are unbiased."
- **Length:** whole subsection, ~13 sentences in three paragraphs.
- **What it does:** argues why satellite σ are lower bounds and buoy σ an upper bound (physical expectation of `r_AM`), derives the bracket, and explains the representativeness term and how the clip leaves it in `σ_buoy`.
- **Destination:** §8, a "Bounds and representativeness" topic; this also absorbs the duplicate in the `\superfluous{}` limitations paragraph at the end of §8 ("We accordingly interpret … as lower bounds").
- **Why:** the subsection's own title says "Interpreting"; the reasoning is Discussion.
- **Stub needed:** Yes. Leave in Results the measured numbers: the bootstrap SD (0.0002–0.0003 °C), `σ(A−B)=0.396`, `σ(M−B)=0.355` °C, the resulting bracket `σ_AMSR-E ∈ [0.32, 0.40]`, `σ_MODIS ∈ [0.27, 0.36]`, `r_AM ≤ 0.38`, and the buoy-difference-clip value "lowers $\sigma_{\textrm{buoy}}$ to $0.194$--$0.202\,^{\circ}$C". Several other subsections cite `sec:results_bounds` for the representativeness mechanism — those references would retarget to §8.

### 4. Day–night paragraph with the Tsamalis (2022) comparison → Discussion (and an inconsistency)
- **Subsection:** Global three-way errors
- **Start quote:** "\citet{tsamalis2022clarifications}, re-analysing the triples of \citet{tsamalis2018quality}, finds"
- **Length:** ~5 sentences (from that quote to "finds no such daytime effect").
- **What it does:** compares our day–night handling of wind with Tsamalis (2022) and argues theirs confounds wind with latitude.
- **Destination:** §8, with the wind-mechanism material (item 5).
- **Why:** method comparison with prior work.
- **Stub needed:** Keep the first three sentences (counts, imbalance due to DW exclusion, day–night differences ≈0.02 vs ≤0.01 °C) as the result.
- **Flag (content, not placement):** this paragraph says "over $60^{\circ}$S--$10^{\circ}$S, at matched wind speed, the daytime and night-time values differ by between $-0.03$ and $+0.01$" and "Ours holds wind speed fixed within a single latitude band", but the live caption of `fig:wind_matched` says "over all latitudes" and §7.3 says the branches "agree to within $0.01$". The 60°S–10°S wording appears to be left over from the earlier version of the figure (the commented P130 caption). Worth checking whichever way the paragraph moves.

### 5. Wind hypotheses for σ_AMSR-E rise and σ_MODIS fall → Discussion
- **Subsection:** Residual diurnal warming as a function of wind speed
- **Start quote:** "We hypothesize that the rise in $\sigma_{\amsre}$ is due to the dependence"
- **Length:** ~4 sentences (through "would produce (Equation~(\ref{eq:tc_bias}))").
- **What it does:** surface-roughness emissivity for AMSR-E; mixing for MODIS; the weaker evidence from 20° bands and the alternative (wind-dependent satellite covariance).
- **Destination:** §8 mechanisms section, new "Wind speed" paragraph.
- **Why:** explicitly labelled hypotheses — Discussion.
- **Stub needed:** Yes — the preceding sentence "$\sigma_{\amsre}$ rises monotonically by $\approx 55$\% on both branches and $\sigma_{\modis}$ falls on both by $\approx 35$\%" stays, and the sentence "At matched wind speed the daytime and night-time $\sigma_{\amsre}$ agree to within $0.01$" stays as a result (its "consistent with … high-wind subsample" clause is a short reading and can stay or move). The "(not shown)" 20° band result could alternatively go to an appendix if the authors want to show it.

### 6. Cloud-edge misclassification interpretation → Discussion
- **Subsection:** Cloud-edge proximity
- **Start quote:** "The rise is attributable to misclassification error, which is not confined to the bins"
- **Length:** ~4 sentences (to "likely smaller than $\approx 0.27$").
- **What it does:** attributes the σ_MODIS rise to cloud misclassification and argues the 0-NaN bin is not truly clear, so true clear-sky error < 0.27 °C.
- **Destination:** §8, cloud-edge paragraph — the `\superfluous{}` paragraph "The {\Ltwo} analysis is necessary not for the global numbers but for the cloud-edge result" is already there to receive it.
- **Why:** attribution and inference beyond the measurement.
- **Stub needed:** Yes — keep "the $\sigma_{\scriptsize\modis}$ rise from $\approx 0.27\,^{\circ}$C to $\approx 0.37\,^{\circ}$C with NaN count" and the fact that every retained matchup has a valid central cell. The second and third observations ("as expected", "consistent with the representativeness mechanism") are short readings — leave.
- **Minor:** the opening two sentences of the subsection ("The cloud mask of the {\modis} {\sst} product does not catch every cloud", citing Kilpatrick 2019) are motivation already covered by `sec:methodology_cloud`; they could be cut to a pointer. Low priority.

### 7. Coupling of the three solutions and Equation `eq:tc_identity` → Discussion (or the identity to §6.3)
- **Subsection:** Spatial and spatio-temporal structure
- **Start quote:** "The stratified values must be read with the coupling of the three solutions in mind."
- **Length:** ~7 sentences plus Equation `eq:tc_identity`.
- **What it does:** shows the satellite variances sum to `Var(A−M)`, reports cross-strata correlations (`r=0.72`, `−0.57`, `−0.78`, `0.85`, `0.96`, `0.30`) and explains them.
- **Destination:** §8 "reading the stratified values" paragraph that begins "Equation~(\ref{eq:tc_identity}) constrains the two recovered satellite variances", which already depends on it. The identity itself is algebra and could equally sit in `sec:methodology_3way`.
- **Why:** it is a guide to interpretation; it already ends by deferring to §8 ("taken up in Section~\ref{sec:discussion}").
- **Stub?** If the correlation coefficients are considered results, one sentence listing them can stay; otherwise none.

### 8. MODIS spatial-pattern attributions → Discussion (and consolidate with §8)
- **Subsection:** Spatial and spatio-temporal structure
- **Start quote:** "both regions long associated with atmospheric aerosols (Saharan and Asian dust)" and "Besides aerosol, the atmospheric correction is degraded principally by water vapour"
- **Length:** ~3 sentences of attribution within the MODIS paragraph.
- **What it does:** attributes the tropical maximum to aerosol, water vapour and low wind; attributes the day–night sign to wind.
- **Destination:** §8 paragraph "$\sigma_{\scriptsize\modis}$ is largest in the tropics and smallest at high southern latitude", which offers a different candidate (reference-SST scaling). The two explanations are currently in two sections and do not mention each other.
- **Why:** mechanism; and the reader currently meets competing explanations 10 pages apart.
- **Stub:** keep the measured pattern and numbers (0.33 °C at 0–5°N, 0.16–0.21 °C south of 40°S, night exceeds day by 0.009–0.033 °C).

### 9. AMSR-E spatial paragraph — literature-consistency sentence and day–night attribution
- **Subsection:** Spatial and spatio-temporal structure
- **Wind / cold-water sentence beginning "We attribute the rise in part to wind speed":** handled elsewhere.
- **Other candidates in the same paragraph:** the opening comparison "consistent with the increase in {\amsre} error with latitude found by \citet{gentemann2014three}" (~1 long sentence; literature comparison → §8 with item 1) and the closing clause "the sign expected from the same wind-speed dependence" (short reading; can stay).
- **Stub:** the measured numbers (0.26–0.27 °C 15°S–25°N, 0.41–0.43 °C beyond 40°, day exceeds night by 0.013–0.030 °C) stay.

### 10. Across-track MODIS paragraph → existing Appendix A
- **Subsection:** Spatial and spatio-temporal structure
- **Start quote:** "The {\modis} random error is also structured across the swath"
- **Length:** ~4 sentences.
- **What it does:** reports the nadir-to-edge rise of σ_MODIS from the Appendix A figure and infers spatially coherent retrieval error.
- **Destination:** body of `13_appendix_across_track.tex`, which currently has only a set-up paragraph and a figure — no results text at all. The "retrieval errors as opposed to instrument errors" inference could instead join the §8 MODIS-mechanism paragraph (item 8), which makes the same footprint-averaging argument.
- **Why:** the figure it describes is already in the appendix; robustness/supporting detail.
- **Stub needed:** one sentence in §7 pointing to Appendix A (e.g. that σ_MODIS rises from nadir to swath edge, 0.27 to 0.39 °C at 15°S–15°N).

### 11. Sample-size threshold and red-triangle rule → §6 or new appendix
- **Subsection:** Spatial and spatio-temporal structure
- **Start quote:** "The map, the Hovm\"oller plots and one latitude-band stratum"
- **Length:** ~4 sentences (to "the $\sigma$ they carry is the least certain").
- **What it does:** justifies the 200-matchup threshold against Tsamalis's recommended 500 and defines the bootstrap-width triangle marking.
- **Destination:** `sec:methodology_stratify` (it is a method choice), or a short new appendix on sample-size/bootstrap reliability.
- **Why:** method detail a reader of the main argument can skip; the captions already define the triangles.
- **Stub:** keep "No recovered variance is negative in any band" and the 2005 buoy-network step.

### 12. Buoy spatial attribution — leave, or move the mechanism clause
- **Subsection:** Spatial and spatio-temporal structure
- **Start quote:** "recall that the spatial mismatch between the areal samples of the satellite-borne instruments"
- **Length:** one clause.
- **Recommendation:** (c) leave — it is the minimal reading needed. If item 3 moves the representativeness argument to §8, retarget the cross-reference.

### 13. Robustness-to-estimator paragraph — leave, trim last clause
- **Subsection:** Global three-way errors
- **Start quote:** "Table~\ref{tab:three_way_summary} shows that the headline values are robust"
- **Recommendation:** (c) leave. The final inference ("indicates that the recovered satellite $\sigma$ are set by the nearly Gaussian core") is a minimal reading. Low priority.

### 14. Diurnal-warming bias paragraph — leave
- **Subsection:** Residual diurnal warming as a function of wind speed
- **Start quote:** "This is the signature of diurnal warming of the near-surface layer"
- **Recommendation:** (c) leave — one-sentence reading needed to understand the figure. The AMSR-E negative bias above 10 m/s is reported without explanation, correctly.

## Things in §8 that are results

1. **`f_A` and `σ(A−M)` numbers** — §8 paragraph beginning "Equation~(\ref{eq:tc_identity}) constrains": "$\sigma(A-M)$ spans $0.365$ to $0.496$", "$f_{A}$ spans $0.40$ at $0^{\circ}$--$5^{\circ}$N to $0.90$". New measured quantities, reported only in §8.
2. **`fig:sigma_scatter` and its numbers** — "Figure~\ref{fig:sigma_scatter} shows the same construction for the 91 band--season strata": `f_A` 0.29–0.95, `r=0.83` with latitude. A new figure introduced in Discussion. Either move figure + numbers to §7 (end of `sec:results_spatial`, alongside item 7's correlations) and keep only the "better read in two coordinates" argument in §8, or accept it as a discussion figure.
3. **Seasonal contrast numbers** — "In every band poleward of $30^{\circ}$ $\sigma_{\scriptsize\amsre}$ is larger in local winter than in local summer" and "$\sigma_{\scriptsize\modis}$ is smaller in local winter in every band north of $30^{\circ}$N, by $0.03$ to $0.13$". These seasonal findings do not appear in §7 at all. They belong in the §7 spatial subsection (seasonal profiles, `fig:hovmoller` c/f/i), with §8 keeping the mechanism and the correlated-error argument.
4. **Band ranges restated** — "$0.27$--$0.33$\,$^{\circ}$C in every band between $20^{\circ}$S and $20^{\circ}$N" (MODIS) and "$0.41$--$0.47$\,$^{\circ}$C in every band poleward of $40^{\circ}$" (AMSR-E). Restatement is fine in Discussion, but the MODIS 20°S–20°N range is not stated in §7, and the AMSR-E range (0.41–0.47) is quoted differently from §7 (0.41–0.43 plus 0.47 for 70°S–60°S). Make §7 the source and have §8 cite it.

## Not reviewed / not done

- No prose rewritten and no repo file edited.
- `\superfluous{}` passages in §8 were treated as live text (they compile), but they are already marked for possible removal; I did not propose fates for them beyond noting where they overlap.
- `06_methodology.tex` was read only for labels; I did not check whether §6 itself contains results.
