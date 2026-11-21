# Task #38 — `.tex` changes, old → new

**Every edit made to the manuscript on 2026-10-09 (session `edc1aecf`), in the order applied.**

Each entry names the file, the section, why it changed and where the new value came from,
then the old and new text. Numbers are from `_lonfix` on the D66 period (Sep 2002 – Aug
2011) unless the reason says otherwise; their runs are listed in `README.md` (Steps 2–5, the
unscripted-numbers table) and in the 2026-10-09 section there. Figures installed in
`LATEX/figures/` are listed at the end. `LATEX/main copy.pdf` (Peter's) is the before-image.

## 1. `05_datasets.tex` — §5 Datasets

**Why:** D66 study period

Old:

```
All three cover the {\amsre} lifetime from July 2002 to October 2011.
```

New:

```
All three cover the {\amsre} lifetime from July 2002 to October 2011; the analysis uses the nine complete years from September 2002 to August 2011 (Section~\ref{sec:methodology_stratify}).
```

## 2. `05_datasets.tex` — §5 Datasets

**Why:** D56/D63: the text must name the AMSR-E field used

Old:

```
The second is the \ac{RSS} {\amsre} {\sst} field regridded to the \ac{L2eqa} grid.
```

New:

```
The second is the \ac{RSS} {\amsre} {\sst} field regridded to the \ac{L2eqa} grid by natural-neighbour interpolation.
```

## 3. `05_datasets.tex` — §5 Datasets

**Why:** D69: traced, recomputed values with the base named

Old:

```
Ships and coastal moored buoys are excluded because, in our matchup set, they show substantially larger pairwise STDs (1.0--2.2\,$^{\circ}$C) than drifters and tropical moorings (0.4--0.6\,$^{\circ}$C),
```

New:

```
Ships and coastal moored buoys are excluded because, in our matchup set, they show substantially larger pairwise standard deviations than drifters and tropical moorings: computed on the matchups that pass every stage of the filter cascade of Section~\ref{sec:methodology_filters} except the platform filter, without outlier rejection, the standard deviation of {\amsre} minus buoy is 1.06--1.11\,$^{\circ}$C for ships and coastal moorings against 0.32--0.52\,$^{\circ}$C for drifters and tropical moorings, and that of {\modis} minus buoy is 0.60--0.78 against 0.35--0.40\,$^{\circ}$C,
```

## 4. `06_methodology.tex` — §6 Methodology

**Why:** _lonfix values (README, unscripted numbers: 1.0048, 0.41 %); duplicated 'indicating' clause fixed as a grammar error

Old:

```
Empirically the resulting matchup table has $\sim 1.003$ matchups per unique buoy observation, indicating that the same buoy is rarely seen by more than one orbit within the 3-hour window, indicating that only about 0.3\% of buoy observations are matched to more than one orbit within the $\pm3$\,h search window.
```

New:

```
Empirically the resulting matchup table has $\sim 1.005$ matchups per unique buoy observation, indicating that the same buoy is rarely seen by more than one orbit: only about 0.4\% of buoy observations are matched to more than one orbit within the $\pm3$\,h search window.
```

## 5. `06_methodology.tex` — §6 Methodology

**Why:** Table 1, D66 cascade

Old:

```
All raw matchups (2002--2011)          & \num{77980509} &        ---   &       --- \\
```

New:

```
All raw matchups (Sep 2002--Aug 2011)  & \num{75050376} &        ---   &       --- \\
```

## 6. `06_methodology.tex` — §6 Methodology

**Why:** Table 1

Old:

```
& \num{45472832} &     41.7\% &     41.7\% \\
```

New:

```
& \num{44014350} &     41.4\% &     41.4\% \\
```

## 7. `06_methodology.tex` — §6 Methodology

**Why:** Table 1

Old:

```
& \num{5684548} &     87.5\% &     92.7\% \\
```

New:

```
& \num{5490449} &     87.5\% &     92.7\% \\
```

## 8. `06_methodology.tex` — §6 Methodology

**Why:** Table 1

Old:

```
& \num{3899026} &     31.4\% &     95.0\% \\
```

New:

```
& \num{4001742} &     27.1\% &     94.7\% \\
```

## 9. `06_methodology.tex` — §6 Methodology

**Why:** Table 1

Old:

```
& \num{2959813} &     24.1\% &     96.2\% \\
```

New:

```
& \num{3012727} &     24.7\% &     96.0\% \\
```

## 10. `06_methodology.tex` — §6 Methodology

**Why:** Table 1

Old:

```
& \num{2892670} &      2.3\% &     96.3\% \\\bottomrule
```

New:

```
& \num{2948911} &      2.1\% &     96.1\% \\\bottomrule
```

## 11. `06_methodology.tex` — §6 Methodology

**Why:** Figure 1 caption: pre-clip N; 'before outlier rejection' added because 'filtered' alone reads as post-clip

Old:

```
on the filtered matchup table ($N=\num{2959813}$).
```

New:

```
on the filtered matchup table before outlier rejection ($N=\num{3012727}$).
```

## 12. `06_methodology.tex` — §6 Methodology

**Why:** Figure 1: excess kurtosis 12.40 (buoy_clip_gaussianity / extra run); factor 4.46 unchanged at ≈4.5

Old:

```
The sample kurtosis is $\approx 17$ and the count
```

New:

```
The sample excess kurtosis is $\approx 12$ and the count
```

## 13. `06_methodology.tex` — §6 Methodology

**Why:** _lonfix: 12.40, 0.747

Old:

```
Quantitatively, the sample kurtosis is approximately 17 (Gaussian: 0), the skewness is approximately 1,
```

New:

```
Quantitatively, the sample excess kurtosis is approximately 12 (Gaussian: 0), the skewness is approximately 0.75,
```

## 14. `06_methodology.tex` — §6 Methodology

**Why:** _lonfix D66: 13 iterations, 2.12 %

Old:

```
the procedure converges in 13 iterations and removes 2.3\% of the pre-clip sample.
```

New:

```
the procedure converges in 13 iterations and removes 2.1\% of the pre-clip sample.
```

## 15. `06_methodology.tex` — §6 Methodology

**Why:** regenerated Figure 2: buoy σ rises then falls below 2σ, it does not contract

Old:

```
All three estimates contract rapidly for thresholds below $2.0\,\sigma$,
```

New:

```
The two satellite estimates contract rapidly for thresholds below $2.0\,\sigma$, and $\sigma_{\textrm{buoy}}$ becomes erratic,
```

## 16. `06_methodology.tex` — §6 Methodology

**Why:** Table 4 _lonfix (R5 JJA)

Old:

```
the smallest of the 24 region\,$\times$\,season strata holds \num{23795} triples.
```

New:

```
the smallest of the 24 region\,$\times$\,season strata holds \num{24436} triples.
```

## 17. `06_methodology.tex` — §6 Methodology

**Why:** D68: threshold stated, _lonfix values

Old:

```
the standard deviation of the per-bin $\sigma(A-B)$ within a region averages $0.051$\,$^{\circ}$C against $0.108$\,$^{\circ}$C over the whole occupied grid, so stratifying removes about half the spread. The regions are not internally uniform, and R3 in particular still spans $0.371$ to $0.783$\,$^{\circ}$C.
```

New:

```
computed over the bins holding at least 200 matchups, the standard deviation of the per-bin $\sigma(A-B)$ within a region averages $0.052$\,$^{\circ}$C against $0.108$\,$^{\circ}$C over the whole occupied grid, so stratifying removes about half the spread. (The 200-matchup minimum keeps the sampling error of a per-bin standard deviation, roughly $\sigma/\sqrt{2(n-1)}$, near $0.02$\,$^{\circ}$C; it excludes 104 bins holding $0.3\%$ of the matchups and affects only this statistic.) The regions are not internally uniform, and R3 in particular still spans $0.375$ to $0.823$\,$^{\circ}$C.
```

## 18. `06_methodology.tex` — §6 Methodology

**Why:** _lonfix N

Old:

```
and all \num{2892670} matchups of the post-clip table fall in exactly one of them.
```

New:

```
and all \num{2948911} matchups of the post-clip table fall in exactly one of them.
```

## 19. `06_methodology.tex` — §6 Methodology

**Why:** Table 2

Old:

```
R1 & 5--25 & 52--59 & \num{304655} & 0.508 & 68$^{\circ}$S--29$^{\circ}$S, night \\
```

New:

```
R1 & 5--25 & 52--59 & \num{314834} & 0.504 & 68$^{\circ}$S--31$^{\circ}$S, night \\
```

## 20. `06_methodology.tex` — §6 Methodology

**Why:** Table 2

Old:

```
R2 & 5--25 & 42--51 & \num{1019540} & 0.351 & 31$^{\circ}$S--28$^{\circ}$N, night \\
```

New:

```
R2 & 5--25 & 42--51 & \num{1025701} & 0.349 & 28$^{\circ}$S--26$^{\circ}$N, night \\
```

## 21. `06_methodology.tex` — §6 Methodology

**Why:** Table 2; day share 0.404

Old:

```
R3 & 5--25 & 20--41 & \num{674341} & 0.508 & 25$^{\circ}$N--79$^{\circ}$N, both (40\% day) \\
```

New:

```
R3 & 5--25 & 20--41 & \num{669687} & 0.507 & 28$^{\circ}$N--79$^{\circ}$N, both (40\% day) \\
```

## 22. `06_methodology.tex` — §6 Methodology

**Why:** Table 2

Old:

```
R4 & 5--25 & line--19 & \num{590339} & 0.377 & 32$^{\circ}$S--27$^{\circ}$N, day \\
```

New:

```
R4 & 5--25 & line--19 & \num{615905} & 0.373 & 29$^{\circ}$S--24$^{\circ}$N, day \\
```

## 23. `06_methodology.tex` — §6 Methodology

**Why:** Table 2

Old:

```
R5 & 5--14 & 3--(line$-1$) & \num{117739} & 0.524 & 66$^{\circ}$S--24$^{\circ}$S, day, left half-swath \\
```

New:

```
R5 & 5--14 & 3--(line$-1$) & \num{124727} & 0.523 & 66$^{\circ}$S--27$^{\circ}$S, day, left half-swath \\
```

## 24. `06_methodology.tex` — §6 Methodology

**Why:** Table 2

Old:

```
R6 & 15--25 & 3--(line$-1$) & \num{186056} & 0.593 & 67$^{\circ}$S--8$^{\circ}$S, day, right half-swath \\
```

New:

```
R6 & 15--25 & 3--(line$-1$) & \num{198057} & 0.590 & 67$^{\circ}$S--11$^{\circ}$S, day, right half-swath \\
```

## 25. `06_methodology.tex` — §6 Methodology

**Why:** D66: rationale for the trimmed period; the old 'no partial season' argument no longer applies

Old:

```
selected on month of year and pooled over the whole record. Over the July 2002--October 2011 span this selection is identical to the meteorological grouping that carries December into the following year: both collect the same 27 months of December, January and February, because the record begins in July and ends in October and so has no partial season at either end.
```

New:

```
selected on month of year and pooled over the whole record. The record used runs from September 2002 to August 2011, so that every season is represented by exactly nine instances (27 months) and no calendar month is counted more often than another; the full {\amsre} record, July 2002 to October 2011, would count July to October ten times and the other months nine. Over this span the month-of-year selection is identical to the meteorological grouping that carries December into the following year, because the record begins and ends on season boundaries.
```

## 26. `06_methodology.tex` — §6 Methodology

**Why:** Table 2

Old:

```
from \num{1019540} matchups in R2 to \num{117739} in R5,
```

New:

```
from \num{1025701} matchups in R2 to \num{124727} in R5,
```

## 27. `06_methodology.tex` — §6 Methodology

**Why:** _lonfix N

Old:

```
$\Delta T_{3\times 3}$ is defined without exception on every one of the \num{2892670} matchups
```

New:

```
$\Delta T_{3\times 3}$ is defined without exception on every one of the \num{2948911} matchups
```

## 28. `06_methodology.tex` — §6 Methodology

**Why:** Figure 5 caption N

Old:

```
over the \num{2892670} matchups of the post-clip table.
```

New:

```
over the \num{2948911} matchups of the post-clip table.
```

## 29. `07_results.tex` — §7.1

**Why:** Task #29 rewrite from D45–D47, numbers re-derived on _lonfix; old paragraph kept commented out

Old:

```
Two patterns in Table~\ref{tab:three_way_summary} are worth flagging. First, for the satellite retrievals the MAD estimator applied to the pre-clip table lands within $0.011\,^{\circ}$C of the iterative-$3\sigma$ estimator applied to the post-clip table ($\sigma_{\scriptsize\amsre}$: $0.363$ vs.\ $0.374\,^{\circ}$C; $\sigma_{\scriptsize\modis}$: $0.269$ vs.\ $0.270\,^{\circ}$C). Rejecting the extreme residuals and declining to weight them therefore reach the same answer, which is the evidence that the clip removes the leverage of the tails without eating into the core. Together with the Q--Q plot of Figure~\ref{fig:residual_distribution}, this indicates that the recovered satellite $\sigma$ are determined primarily by the nearly Gaussian core of the difference distribution and are largely insensitive to the treatment of the relatively small population of extreme residuals. The unclipped variance is meaningfully higher in both cases ($\sigma_{\scriptsize\amsre}: 0.471$, $\sigma_{\scriptsize\modis}: 0.312$), quantifying the variance that the heavy tail would contribute if it were re-interpreted as instrument error. Whether the heavy tails should be interpreted as matchup failures or as part of the measurement error budget is ultimately a methodological choice. %Whether to read the tails as failures or as error is a methodological choice; w%
```

New:

```
Two patterns in Table~\ref{tab:three_way_summary} are worth flagging. First, for the satellite retrievals the MAD estimator applied to the pre-clip table lands within $0.010\,^{\circ}$C of the iterative-$3\sigma$ estimator applied to the post-clip table ($\sigma_{\scriptsize\amsre}$: $0.360$ vs.\ $0.370\,^{\circ}$C; $\sigma_{\scriptsize\modis}$: $0.266$ vs.\ $0.270\,^{\circ}$C), whereas the unclipped variance is meaningfully higher ($\sigma_{\scriptsize\amsre}$: $0.444$, $\sigma_{\scriptsize\modis}$: $0.312\,^{\circ}$C). Rejecting the extreme residuals and declining to weight them therefore reach nearly the same answer, and together with the Q--Q plot of Figure~\ref{fig:residual_distribution} this indicates that the recovered satellite $\sigma$ are determined primarily by the nearly Gaussian core of the difference distribution. Why the clip acts on the satellites and not on the buoy follows from what it selects on. Equation~(\ref{eq:iter_clip}) is applied to $A-M$, a difference that contains no buoy, so it can remove matchups in which either satellite departs from the other two observations but not, by construction, those in which the buoy does. Attributing each anomalous matchup to a source --- the observation whose two differences are both large (robust $|z|>3$) while the third is not --- confirms this: the clip removes $95.0\%$ of the matchups in which {\amsre} is the odd one out, $94.3\%$ of those in which {\modis} is, and none of those in which the buoy is. The heavy tails of Figure~\ref{fig:residual_distribution} are therefore satellite tails, and the ratio of unclipped to clipped $\sigma$ ($1.20$ for {\amsre} and $1.16$ for {\modis}) far exceeds the $1.015$ that the same clip produces on Gaussian errors of the same size. Whether those tails should be interpreted as matchup failures or as part of the measurement error budget is ultimately a methodological choice. We adopt the iterative-$3\sigma$ headline and report the unclipped column so the reader can apply the alternative interpretation. Second, the recovered $\sigma_{\textrm{buoy}}$ varies more between estimators than either satellite value ($0.243$, $0.235$ and $0.174\,^{\circ}$C), and this is not evidence of a non-Gaussian buoy error. Clipped on itself, the buoy-containing difference $M-B$ retains a core with skewness $-0.02$ and excess kurtosis $0.18$, the most nearly Gaussian of the three pairs. The spread arises instead from amplification. By the third line of Equation~(\ref{eq:tc_solution}), $\sigma_{\textrm{buoy}}^{2}$ is a small residual of much larger pairwise variances, so that a one-per-cent error in those variances can change it by as much as $4.6\%$, depending on which pairs are affected and in which direction, against $3.7\%$ for $\sigma_{\scriptsize\modis}^{2}$ and $2.0\%$ for $\sigma_{\scriptsize\amsre}^{2}$. One consequence of the clip's construction should be stated plainly. Because it is a satellite clip, the headline $\sigma_{\textrm{buoy}}=0.243\,^{\circ}$C is computed on a sample from which matchups with an anomalous buoy value have not been removed; clipping instead on $M-B$, on $A-B$, or on all three differences gives $0.211$, $0.207$ and $0.200\,^{\circ}$C, between $13$ and $18\%$ lower. Those matchups are a property of the scene rather than of the buoy: the rate at which the buoy is the odd one out rises from $0.04\%$ in the most homogeneous tenth of the matchups, ranked by the standard deviation of {\modis} {\sst} over the $3\times 3$ neighbourhood, to $1.8\%$ in the least homogeneous tenth, while neither the collocation distance nor the time offset varies between the categories. They are therefore part of the representativeness contribution discussed below, which is one more reason to read the headline buoy value as an upper bound.
```

## 30. `07_results.tex` — §7.1

**Why:** Table 3 N

Old:

```
\shortstack{Iterative $3\sigma$ \vphantom{p}\\All\vphantom{p}\\$(\num{2892670})$}
```

New:

```
\shortstack{Iterative $3\sigma$ \vphantom{p}\\All\vphantom{p}\\$(\num{2948911})$}
```

## 31. `07_results.tex` — §7.1

**Why:** Table 3 N

Old:

```
\shortstack{Iterative $3\sigma$ \vphantom{p}\\Day\vphantom{p}\\$(\num{1162690})$}
```

New:

```
\shortstack{Iterative $3\sigma$ \vphantom{p}\\Day\vphantom{p}\\$(\num{1209518})$}
```

## 32. `07_results.tex` — §7.1

**Why:** Table 3 N

Old:

```
\shortstack{Iterative $3\sigma$ \vphantom{p}\\Night\vphantom{p}\\$(\num{1729980})$}
```

New:

```
\shortstack{Iterative $3\sigma$ \vphantom{p}\\Night\vphantom{p}\\$(\num{1739393})$}
```

## 33. `07_results.tex` — §7.1

**Why:** Table 3 N

Old:

```
\shortstack{Unclipped\\ $(\num{2959813})$}
```

New:

```
\shortstack{Unclipped\\ $(\num{3012727})$}
```

## 34. `07_results.tex` — §7.1

**Why:** Table 3 N

Old:

```
\shortstack{MAD-based\vphantom{p}\\$(\num{2959813})$}
```

New:

```
\shortstack{MAD-based\vphantom{p}\\$(\num{3012727})$}
```

## 35. `07_results.tex` — §7.1

**Why:** Table 3 (replicate_table2, _lonfix D66)

Old:

```
AMSR-E & 0.374 & 0.407 & 0.349 & 0.471 & 0.363 & 0.28 \\
```

New:

```
AMSR-E & 0.370 & 0.403 & 0.345 & 0.444 & 0.360 & 0.28 \\
```

## 36. `07_results.tex` — §7.1

**Why:** Table 3

Old:

```
MODIS & 0.270 & 0.260 & 0.278 & 0.312 & 0.269 & 0.38 \\
```

New:

```
MODIS & 0.270 & 0.259 & 0.278 & 0.312 & 0.266 & 0.38 \\
```

## 37. `07_results.tex` — §7.1

**Why:** Table 3

Old:

```
Buoy & 0.243 & 0.249 & 0.236 & 0.235 & 0.169 & 0.20 \\
```

New:

```
Buoy & 0.243 & 0.248 & 0.236 & 0.235 & 0.174 & 0.20 \\
```

## 38. `07_results.tex` — §7.1

**Why:** _lonfix counts

Old:

```
Of the \num{2892670} triples after the $3\sigma$-clipping, \num{1162690} are daytime matchups and \num{1729980} are nighttime matchups.
```

New:

```
Of the \num{2948911} triples after the $3\sigma$-clipping, \num{1209518} are daytime matchups and \num{1739393} are nighttime matchups.
```

## 39. `07_results.tex` — §7.1

**Why:** Task #6 result (across_track_bias_sigma.m, _lonfix D66)

Old:

```
which is addressed quantitatively by the simulation of Section~\ref{sec:methodology_correlated}. The temporal and spatial stratifications reported below are not limited by sampling uncertainty within strata; differences between strata that exceed $\sim 0.01$\,$^{\circ}$C are statistically significant in the sampling-noise sense.
```

New:

```
which is addressed quantitatively by the simulation of Section~\ref{sec:methodology_correlated}. The temporal and spatial stratifications reported below are not limited by sampling uncertainty within strata; differences between strata that exceed $\sim 0.01$\,$^{\circ}$C are statistically significant in the sampling-noise sense. Nor do the intervals capture systematic error that varies with scan position, which the three-way solution books as random error in whichever instrument carries it. Removing the across-track mean of each pairwise difference, with the along-track (latitude) dependence projected out, lowers $\sigma_{\scriptsize\amsre}$ by $0.001$\,$^{\circ}$C when a single across-track profile is fitted to the whole record and by $0.003$\,$^{\circ}$C when the daytime and night-time branches are fitted separately; $\sigma_{\scriptsize\modis}$ changes by less than $0.001$\,$^{\circ}$C and $\sigma_{\textrm{buoy}}$ not at all. The {\amsre}-minus-buoy profile is $93\%$ antisymmetric about nadir and almost entirely a daytime feature, whereas the {\modis}-minus-buoy profile is $98\%$ symmetric, as expected of a view-angle dependence; the shape of the {\amsre} profile is stable from year to year (correlation $0.84$--$0.97$ between any two years). The effect is therefore negligible for the global values but not within the daytime branch, where removing it lowers $\sigma_{\scriptsize\amsre}$ by $0.007$\,$^{\circ}$C overall and by $0.017$\,$^{\circ}$C in JJA.
```

## 40. `07_results.tex` — §7.1

**Why:** bounds _lonfix: 0.4427, 0.3629, 0.3672

Old:

```
$c \le \hat{\sigma}_{\scriptsize{buoy}}^{2} = 0.059$\,$^{\circ}$C$^{2}$, and hence $\sigma_{\scriptsize\amsre} \le 0.45$\,$^{\circ}$C, $\sigma_{\scriptsize\modis} \le 0.36$\,$^{\circ}$C and $r_{AM} \le 0.36$;
```

New:

```
$c \le \hat{\sigma}_{\scriptsize{buoy}}^{2} = 0.059$\,$^{\circ}$C$^{2}$, and hence $\sigma_{\scriptsize\amsre} \le 0.44$\,$^{\circ}$C, $\sigma_{\scriptsize\modis} \le 0.36$\,$^{\circ}$C and $r_{AM} \le 0.37$;
```

## 41. `07_results.tex` — §7.1

**Why:** 0.15 °C buoy: 0.4165, 0.3304, 0.2651

Old:

```
and hence $\sigma_{\scriptsize\amsre} \le 0.42$\,$^{\circ}$C, $\sigma_{\scriptsize\modis} \le 0.33$\,$^{\circ}$C and $r_{AM} \le 0.26$,
```

New:

```
and hence $\sigma_{\scriptsize\amsre} \le 0.42$\,$^{\circ}$C, $\sigma_{\scriptsize\modis} \le 0.33$\,$^{\circ}$C and $r_{AM} \le 0.27$,
```

## 42. `07_results.tex` — §7.1

**Why:** bracket

Old:

```
$\sigma_{\scriptsize\amsre} \in [0.37, 0.45]$\,$^{\circ}$C
```

New:

```
$\sigma_{\scriptsize\amsre} \in [0.37, 0.44]$\,$^{\circ}$C
```

## 43. `07_results.tex` — §7.1

**Why:** _lonfix 0.4427, 0.3629

Old:

```
Numerically these are $\sigma(A-B)=0.446$ and $\sigma(M-B)=0.363$\,$^{\circ}$C,
```

New:

```
Numerically these are $\sigma(A-B)=0.443$ and $\sigma(M-B)=0.363$\,$^{\circ}$C,
```

## 44. `07_results.tex` — §7.1–7.2

**Why:** Task #24: our results do not support Tsamalis; why (his Section 6.1, Fig. 8b); 0.03 → 0.04 from _lonfix wind-matched gaps 0.044–0.113

Old:

```
at matched wind speed, a daytime excess of $0.03$ to $0.11\,^{\circ}$C persists in every wind bin, and in the three best-populated bins roughly $80\%$ of that excess comes from a single region of the swath, the southern daytime right half-swath (R6, Section~\ref{sec:results_spatial}).
```

New:

```
at matched wind speed, a daytime excess of $0.04$ to $0.11\,^{\circ}$C persists in every wind bin, and in the three best-populated bins roughly $80\%$ of that excess comes from a single region of the swath, the southern daytime right half-swath (R6, Section~\ref{sec:results_spatial}). The two analyses differ in how wind speed is controlled. \citet{tsamalis2022clarifications} compares day and night after applying the same 10\,m\,s$^{-1}$ threshold to both, and notes that doing so moves the mean latitude of the night-time collocations from about $25^{\circ}$S to about $40^{\circ}$S; the comparison therefore equalises latitude as well as wind speed, and it cannot distinguish a dependence on wind speed from a daytime effect concentrated at southern latitudes. Ours holds wind speed fixed within a single latitude band, and it additionally resolves position across the swath, which is where the daytime excess is found to reside.
```

## 45. `07_results.tex` — §7.1–7.2

**Why:** Figure 6 is now the before-cut version (STATUS/Task #38); the 'necessary but not sufficient' claim rested on the after-cut figure and is dropped; the last sentence contradicted §7.1 and is dropped

Old:

```
for the matchups that survive the diurnal-warming filter. The AMSR-E night bias is flat and near zero across the full wind range; the AMSR-E day bias is near zero for $WS > 6$\,m\,s$^{-1}$ but rises to $\sim +1$\,$^{\circ}$C as $WS \to 0$\,m\,s$^{-1}$, indicating that the 6\,m\,s$^{-1}$ cut is necessary but not sufficient to remove all diurnal warming. The MODIS biases show a similar pattern with a small additional offset reflecting the residual of the cool-skin correction. The day-only excess in $\sigma_{\scriptsize\amsre}$ reported in Section~\ref{sec:results_global} is consistent with these residual signatures.
```

New:

```
for the matchups that pass the first three stages of the filter cascade, that is, before the diurnal-warming exclusion is applied. For both satellites the daytime bias rises steeply as the wind speed falls below about 6\,m\,s$^{-1}$, to $\approx +1$\,$^{\circ}$C in the lowest wind bin, while the night-time bias shows no such rise. This is the signature of diurnal warming of the near-surface layer, which both satellites observe and the buoy, measuring at depth, does not, and it is the population that the exclusion of Section~\ref{sec:methodology_dw} removes. Above 6\,m\,s$^{-1}$ the {\modis} biases are close to zero on both branches, whereas the {\amsre} bias decreases with increasing wind speed on both branches and becomes negative above about 10\,m\,s$^{-1}$.
```

## 46. `07_results.tex` — §7.1–7.2

**Why:** Figure 6 caption

Old:

```
\caption{Mean satellite-minus-buoy bias as a function of {\amsre} {\rss} wind speed, for AMSR-E and MODIS, day and night.
```

New:

```
\caption{Mean satellite-minus-buoy bias as a function of {\amsre} {\rss} wind speed, for AMSR-E and MODIS, day and night, for matchups passing the first three stages of the filter cascade, before the diurnal-warming exclusion.
```

## 47. `07_results.tex` — §7.1–7.2

**Why:** _lonfix wind_matched_day_night.mat

Old:

```
from $0.351$ to $0.536$\,$^{\circ}$C at night across the range plotted --- an increase of 53\% ---
```

New:

```
from $0.345$ to $0.523$\,$^{\circ}$C at night across the range plotted --- an increase of 52\% ---
```

## 48. `07_results.tex` — §7.1–7.2

**Why:** _lonfix

Old:

```
by between $0.032$ and $0.113$\,$^{\circ}$C.
```

New:

```
by between $0.044$ and $0.113$\,$^{\circ}$C.
```

## 49. `07_results.tex` — §7.1–7.2

**Why:** _lonfix

Old:

```
the daytime excess over night falls from $+0.066$ to $+0.014$\,$^{\circ}$C in the $6$--$8$\,m\,s$^{-1}$ bin, from $+0.080$ to $+0.010$ in the $8$--$10$ bin and from $+0.113$ to $+0.025$ in the $10$--$12$ bin,
```

New:

```
the daytime excess over night falls from $+0.067$ to $+0.014$\,$^{\circ}$C in the $6$--$8$\,m\,s$^{-1}$ bin, from $+0.079$ to $+0.007$ in the $8$--$10$ bin and from $+0.113$ to $+0.024$ in the $10$--$12$ bin,
```

## 50. `07_results.tex` — §7.1–7.2

**Why:** _lonfix

Old:

```
Bin populations range from \num{4093} to \num{200837} matchups;
```

New:

```
Bin populations range from \num{4231} to \num{215156} matchups;
```

## 51. `07_results.tex` — §7.3–7.4

**Why:** D67 within-bin clip, stated

Old:

```
and apply the remaining filters of Section~\ref{sec:methodology_filters} plus the iterative $3\sigma$ clip;
```

New:

```
and apply the remaining filters of Section~\ref{sec:methodology_filters} plus the iterative $3\sigma$ clip, the latter applied separately within each bin;
```

## 52. `07_results.tex` — §7.3–7.4

**Why:** Figure 8 caption, D67 values

Old:

```
after the iterative $3\sigma$ clip. (Right) Number of matchups in each bin on a log scale. $\sigma_{\scriptsize\modis}$ rises monotonically from $\approx 0.29$\,$^{\circ}$C at 0 invalid cells (fully clear) to $\approx 0.38$\,$^{\circ}$C at 8 invalid cells (cloud-edge),
```

New:

```
after the iterative $3\sigma$ clip applied within each bin. (Right) Number of matchups in each bin on a log scale. $\sigma_{\scriptsize\modis}$ rises monotonically from $\approx 0.27$\,$^{\circ}$C at 0 invalid cells (fully clear) to $\approx 0.37$\,$^{\circ}$C at 8 invalid cells (cloud-edge),
```

## 53. `07_results.tex` — §7.3–7.4

**Why:** D67

Old:

```
First, the $\sigma_{\scriptsize\modis}$ rise from $\approx 0.29\,^{\circ}$C to $\approx 0.38\,^{\circ}$C with NaN count
```

New:

```
First, the $\sigma_{\scriptsize\modis}$ rise from $\approx 0.27\,^{\circ}$C to $\approx 0.37\,^{\circ}$C with NaN count
```

## 54. `07_results.tex` — §7.3–7.4

**Why:** D67

Old:

```
The empirical clear-sky floor of $\sigma_{\scriptsize\modis}\approx 0.29$\,$^{\circ}$C
```

New:

```
The empirical clear-sky floor of $\sigma_{\scriptsize\modis}\approx 0.27$\,$^{\circ}$C
```

## 55. `07_results.tex` — §7.3–7.4

**Why:** 0.270 → 0.373

Old:

```
the $\approx 0.09$\,$^{\circ}$C rise from $0$ to $8$ NaN cells
```

New:

```
the $\approx 0.10$\,$^{\circ}$C rise from $0$ to $8$ NaN cells
```

## 56. `07_results.tex` — §7.3–7.4

**Why:** 0.370 → 0.404 at 3 → 0.414 at 8

Old:

```
Second, $\sigma_{\scriptsize\amsre}$ rises only weakly with the NaN count,
```

New:

```
Second, $\sigma_{\scriptsize\amsre}$ rises less with the NaN count, by $0.04\,^{\circ}$C, most of it over the first three invalid cells,
```

## 57. `07_results.tex` — §7.3–7.4

**Why:** D67 values: 0.243 → 0.279 (the old 0.16 matched neither the published figure, 0.239, nor ours)

Old:

```
from $\approx 0.16$ to $\approx 0.28\,^{\circ}$C,
```

New:

```
from $\approx 0.24$ to $\approx 0.28\,^{\circ}$C,
```

## 58. `07_results.tex` — §7.3–7.4

**Why:** _lonfix lenient: 5,338,202; 0.3798/0.2810/0.2458

Old:

```
The lenient screen increases the matchup count from $2.89\times 10^{6}$ to $5.21\times 10^{6}$ (a factor of $1.8$) and inflates $\sigma_{\scriptsize\modis}$ from $0.270$ to $0.282\,^{\circ}$C ($+0.012$); $\sigma_{\scriptsize\amsre}$ rises from $0.374$ to $0.383\,^{\circ}$C ($+0.009$) and $\sigma_{\textrm{buoy}}$ from $0.243$ to $0.246\,^{\circ}$C ($+0.003$).
```

New:

```
The lenient screen increases the matchup count from $2.95\times 10^{6}$ to $5.34\times 10^{6}$ (a factor of $1.8$) and inflates $\sigma_{\scriptsize\modis}$ from $0.270$ to $0.281\,^{\circ}$C ($+0.011$); $\sigma_{\scriptsize\amsre}$ rises from $0.370$ to $0.380\,^{\circ}$C ($+0.010$) and $\sigma_{\textrm{buoy}}$ from $0.243$ to $0.246\,^{\circ}$C ($+0.003$).
```

## 59. `07_results.tex` — §7.3–7.4

**Why:** D67 bins 1–4: 0.278–0.308

Old:

```
each carry $\sigma_{\scriptsize\modis}$ between $0.28$ and $0.34\,^{\circ}$C,
```

New:

```
each carry $\sigma_{\scriptsize\modis}$ between $0.28$ and $0.31\,^{\circ}$C,
```

## 60. `07_results.tex` — §7.3–7.4

**Why:** D66

Old:

```
plus the matchup count, from July 2002 to October 2011.
```

New:

```
plus the matchup count, from September 2002 to August 2011.
```

## 61. `07_results.tex` — §7.3–7.4

**Why:** D66

Old:

```
and the number of matchups, from July 2002 to October 2011.
```

New:

```
and the number of matchups, from September 2002 to August 2011.
```

## 62. `07_results.tex` — §7.3–7.4

**Why:** _lonfix pooled (sigma_ratio_bootstrap / across_track_bias_sigma)

Old:

```
returns $\sigma_{\scriptsize\amsre}=0.3737$, $\sigma_{\scriptsize\modis}=0.2701$ and $\sigma_{\textrm{buoy}}=0.2429$\,$^{\circ}$C,
```

New:

```
returns $\sigma_{\scriptsize\amsre}=0.3702$, $\sigma_{\scriptsize\modis}=0.2696$ and $\sigma_{\textrm{buoy}}=0.2429$\,$^{\circ}$C,
```

## 63. `07_results.tex` — §7.3–7.4

**Why:** Table 4 _lonfix ranges

Old:

```
$\sigma_{\scriptsize\amsre}$ ranges from $0.296$ to $0.628$\,$^{\circ}$C across the 24 strata --- a factor of more than two --- while $\sigma_{\scriptsize\modis}$ ranges from $0.147$ to $0.313$ and $\sigma_{\textrm{buoy}}$ from $0.179$ to $0.323$\,$^{\circ}$C. The largest single value, $\sigma_{\scriptsize\amsre}=0.628$\,$^{\circ}$C in R6 during JJA, sits in the southern daytime right half-swath; the corresponding left-half stratum R5, at the same latitudes and the same local times, gives $0.447$\,$^{\circ}$C in the same season.
```

New:

```
$\sigma_{\scriptsize\amsre}$ ranges from $0.291$ to $0.623$\,$^{\circ}$C across the 24 strata --- a factor of more than two --- while $\sigma_{\scriptsize\modis}$ ranges from $0.144$ to $0.311$ and $\sigma_{\textrm{buoy}}$ from $0.181$ to $0.322$\,$^{\circ}$C. The largest single value, $\sigma_{\scriptsize\amsre}=0.623$\,$^{\circ}$C in R6 during JJA, sits in the southern daytime right half-swath; the corresponding left-half stratum R5, at the same latitudes and the same local times, gives $0.443$\,$^{\circ}$C in the same season.
```

## 64. `07_results.tex` — §7.4 Table 4

**Why:** Table 4 from region_season_three_way.csv (_lonfix, D66, B=500)

Old:

```
R1 & DJF & \num{97100}  & 0.434 & 0.379 & 0.212 & 0.282 & 0.0012 \\
R1 & MAM & \num{88807}  & 0.466 & 0.413 & 0.216 & 0.313 & 0.0012 \\
R1 & JJA & \num{60627}  & 0.487 & 0.442 & 0.206 & 0.307 & 0.0015 \\
R1 & SON & \num{58121}  & 0.467 & 0.429 & 0.187 & 0.290 & 0.0014 \\
\midrule
R2 & DJF & \num{247453} & 0.415 & 0.297 & 0.289 & 0.190 & 0.0006 \\
R2 & MAM & \num{263946} & 0.419 & 0.296 & 0.298 & 0.183 & 0.0006 \\
R2 & JJA & \num{260238} & 0.418 & 0.304 & 0.287 & 0.188 & 0.0006 \\
R2 & SON & \num{247903} & 0.421 & 0.299 & 0.297 & 0.179 & 0.0006 \\
\midrule
R3 & DJF & \num{104767} & 0.532 & 0.481 & 0.227 & 0.318 & 0.0013 \\
R3 & MAM & \num{144606} & 0.493 & 0.419 & 0.260 & 0.323 & 0.0010 \\
R3 & JJA & \num{234503} & 0.475 & 0.370 & 0.298 & 0.272 & 0.0008 \\
R3 & SON & \num{190465} & 0.475 & 0.395 & 0.264 & 0.303 & 0.0009 \\
\midrule
R4 & DJF & \num{151824} & 0.410 & 0.311 & 0.267 & 0.194 & 0.0008 \\
R4 & MAM & \num{134624} & 0.443 & 0.328 & 0.298 & 0.189 & 0.0009 \\
R4 & JJA & \num{159080} & 0.468 & 0.348 & 0.313 & 0.189 & 0.0008 \\
R4 & SON & \num{144811} & 0.424 & 0.321 & 0.277 & 0.181 & 0.0008 \\
\midrule
R5 & DJF & \num{35713}  & 0.465 & 0.422 & 0.196 & 0.278 & 0.0019 \\
R5 & MAM & \num{30908}  & 0.486 & 0.445 & 0.196 & 0.303 & 0.0022 \\
R5 & JJA & \num{23795}  & 0.490 & 0.447 & 0.200 & 0.305 & 0.0023 \\
R5 & SON & \num{27323}  & 0.469 & 0.432 & 0.183 & 0.276 & 0.0021 \\
\midrule
R6 & DJF & \num{52318}  & 0.471 & 0.426 & 0.200 & 0.269 & 0.0017 \\
R6 & MAM & \num{47640}  & 0.583 & 0.554 & 0.182 & 0.300 & 0.0018 \\
R6 & JJA & \num{41512}  & 0.645 & 0.628 & 0.147 & 0.300 & 0.0018 \\
R6 & SON & \num{44586}  & 0.502 & 0.470 & 0.175 & 0.277 & 0.0017 \\
```

New:

```
R1 & DJF & \num{101620}  & 0.430 & 0.375 & 0.211 & 0.280 & 0.0011 \\
R1 & MAM & \num{92672}   & 0.459 & 0.407 & 0.214 & 0.312 & 0.0012 \\
R1 & JJA & \num{62286}   & 0.483 & 0.437 & 0.205 & 0.305 & 0.0016 \\
R1 & SON & \num{58256}   & 0.461 & 0.421 & 0.188 & 0.286 & 0.0014 \\
\midrule
R2 & DJF & \num{254249}  & 0.412 & 0.292 & 0.290 & 0.192 & 0.0006 \\
R2 & MAM & \num{271762}  & 0.416 & 0.291 & 0.298 & 0.184 & 0.0007 \\
R2 & JJA & \num{257930}  & 0.414 & 0.299 & 0.286 & 0.188 & 0.0006 \\
R2 & SON & \num{241760}  & 0.417 & 0.293 & 0.297 & 0.181 & 0.0006 \\
\midrule
R3 & DJF & \num{107091}  & 0.530 & 0.478 & 0.228 & 0.319 & 0.0012 \\
R3 & MAM & \num{149045}  & 0.489 & 0.414 & 0.262 & 0.322 & 0.0011 \\
R3 & JJA & \num{235974}  & 0.476 & 0.369 & 0.300 & 0.273 & 0.0007 \\
R3 & SON & \num{177577}  & 0.475 & 0.395 & 0.264 & 0.306 & 0.0010 \\
\midrule
R4 & DJF & \num{164690}  & 0.406 & 0.304 & 0.269 & 0.193 & 0.0008 \\
R4 & MAM & \num{145177}  & 0.438 & 0.322 & 0.296 & 0.191 & 0.0009 \\
R4 & JJA & \num{160901}  & 0.463 & 0.343 & 0.311 & 0.186 & 0.0008 \\
R4 & SON & \num{145137}  & 0.422 & 0.316 & 0.280 & 0.181 & 0.0008 \\
\midrule
R5 & DJF & \num{38942}   & 0.463 & 0.420 & 0.196 & 0.276 & 0.0018 \\
R5 & MAM & \num{33775}   & 0.485 & 0.443 & 0.196 & 0.298 & 0.0020 \\
R5 & JJA & \num{24436}   & 0.484 & 0.443 & 0.195 & 0.303 & 0.0023 \\
R5 & SON & \num{27574}   & 0.462 & 0.424 & 0.185 & 0.275 & 0.0022 \\
\midrule
R6 & DJF & \num{57274}   & 0.467 & 0.422 & 0.200 & 0.263 & 0.0015 \\
R6 & MAM & \num{51764}   & 0.577 & 0.549 & 0.178 & 0.295 & 0.0017 \\
R6 & JJA & \num{43276}   & 0.639 & 0.623 & 0.144 & 0.297 & 0.0018 \\
R6 & SON & \num{45743}   & 0.496 & 0.462 & 0.179 & 0.271 & 0.0017 \\
```

## 65. `07_results.tex` — §7.4

**Why:** Task #18: pairwise figure included, with its honest reading (Task #18 entry); correlations recomputed on _lonfix

Old:

```
is a property of the observing geometry rather than of the ocean.

\paragraph{A constraint that must be removed before the table is read.}
```

New:

```
is a property of the observing geometry rather than of the ocean.

Each stratified $\sigma$ is the solution of a three-equation system, so a change in any one pairwise variance is shared among all three recovered values, and part of the structure in Figure~\ref{fig:region_season_maps} may be variance redistributed by the inversion rather than a property of the instrument to which it is assigned. The clearest candidate is $\sigma_{\textrm{buoy}}$, which varies with season in the high-latitude strata and, across all 24, is correlated with $\sigma_{\scriptsize\amsre}$ ($r=0.77$) and anti-correlated with $\sigma_{\scriptsize\modis}$ ($r=-0.71$). Figure~\ref{fig:pairwise_region_season} therefore shows the same strata in terms of measured quantities that involve no inversion: the standard deviations of {\amsre} minus buoy and of {\modis} minus buoy. These are not per-instrument errors either. Under the model of Section~\ref{sec:methodology_3way} each is the root of a sum, $\sigma(X-B)^{2}=\sigma_{X}^{2}+\sigma_{\textrm{buoy}}^{2}+\sigma_{\delta}^{2}$, which contains the buoy and representativeness terms as well as the satellite one. Because $\sigma_{\scriptsize\amsre}$ dominates its sum, $\sigma(A-B)$ follows $\sigma_{\scriptsize\amsre}$ closely across the strata ($r=0.98$), ranging from $0.344$ to $0.690$\,$^{\circ}$C with the same maximum in R6 in JJA; $\sigma(M-B)$ spans only $0.325$ to $0.415$\,$^{\circ}$C and follows $\sigma_{\scriptsize\modis}$ only loosely ($r=0.32$), because $\sigma_{\scriptsize\modis}$ and $\sigma_{\textrm{buoy}}$ are of comparable size and vary in opposite senses. The contrast between the two halves of the southern daytime swath is present in the raw differences --- $\sigma(A-B)=0.537$\,$^{\circ}$C in R5 against $0.690$\,$^{\circ}$C in R6 in JJA, while $\sigma(M-B)$ is $0.360$ and $0.330$\,$^{\circ}$C --- and is therefore not an artefact of the three-way inversion.

\begin{figure}[H]
    \centering
    \includegraphics[width=\textwidth]{figures/sd_pairwise_region_season_maps}
    \caption{As Figure~\ref{fig:region_season_maps}, but for the standard deviations of the measured pairwise differences, {\modis} minus buoy (top) and {\amsre} minus buoy (bottom), in each of the 24 strata. No three-way inversion is involved; each panel value contains the buoy and representativeness variances as well as that of the satellite. Each region is annotated with its matchup count, mean difference and standard deviation. Both rows share one colour scale.}
    \label{fig:pairwise_region_season}
\end{figure}

\paragraph{A constraint that must be removed before the table is read.}
```

## 66. `06_methodology.tex` — §6.8

**Why:** modis_3x3_range_hist _lonfix

Old:

```
the median is $0.355$\,$^{\circ}$C, the quartiles are $0.230$ and $0.550$\,$^{\circ}$C, and the mean, $0.447$\,$^{\circ}$C,
```

New:

```
the median is $0.350$\,$^{\circ}$C, the quartiles are $0.230$ and $0.550$\,$^{\circ}$C, and the mean, $0.446$\,$^{\circ}$C,
```

## 67. `06_methodology.tex` — §6.8

**Why:** _lonfix; share above 3 °C 0.16 %, still '0.2%'

Old:

```
the 99th percentile is $1.775$\,$^{\circ}$C and the largest value in the table is $10.285$\,$^{\circ}$C
```

New:

```
the 99th percentile is $1.765$\,$^{\circ}$C and the largest value in the table is $11.225$\,$^{\circ}$C
```

## 68. `06_methodology.tex` — §6.8

**Why:** decile edges _lonfix

Old:

```
are $0.155$, $0.205$, $0.250$, $0.300$, $0.355$, $0.415$, $0.500$, $0.615$ and $0.835$\,$^{\circ}$C.
```

New:

```
are $0.155$, $0.205$, $0.250$, $0.300$, $0.350$, $0.415$, $0.495$, $0.615$ and $0.830$\,$^{\circ}$C.
```

## 69. `06_methodology.tex` — §6.8

**Why:** _lonfix count of dT3x3 ≤ 0.150

Old:

```
is $\Delta T_{3\times 3} < 0.155$\,$^{\circ}$C and holds \num{284903} matchups. That is $9.85\%$ rather than exactly $10\%$
```

New:

```
is $\Delta T_{3\times 3} < 0.155$\,$^{\circ}$C and holds \num{283648} matchups. That is $9.62\%$ rather than exactly $10\%$
```

## 70. `08_discussion.tex` — §8 Discussion

**Why:** D67

Old:

```
The empirical clear-sky floor ($\sigma_{\scriptsize\modis}\approx 0.29$\,$^{\circ}$C) and cloud-edge rise (up to $\approx 0.38$\,$^{\circ}$C)
```

New:

```
The empirical clear-sky floor ($\sigma_{\scriptsize\modis}\approx 0.27$\,$^{\circ}$C) and cloud-edge rise (up to $\approx 0.37$\,$^{\circ}$C)
```

## 71. `08_discussion.tex` — §8 Discussion

**Why:** Table 4 _lonfix

Old:

```
In those coordinates $\sigma(A-M)$ spans $0.410$ to $0.645$\,$^{\circ}$C and $f_{A}$ spans $0.50$ to $0.95$,
```

New:

```
In those coordinates $\sigma(A-M)$ spans $0.406$ to $0.639$\,$^{\circ}$C and $f_{A}$ spans $0.49$ to $0.95$,
```

## 72. `08_discussion.tex` — §8 Discussion

**Why:** region means of f_A over the four seasons, _lonfix

Old:

```
$f_{A}\approx 0.51$ in R2 and $0.56$ in R4, both tropical; $0.71$ in R3; and $0.80$, $0.84$ and $0.89$ in R1, R5 and R6 respectively.
```

New:

```
$f_{A}\approx 0.50$ in R2 and $0.55$ in R4, both tropical; $0.71$ in R3; and $0.80$, $0.83$ and $0.89$ in R1, R5 and R6 respectively.
```

## 73. `08_discussion.tex` — §8 Discussion

**Why:** _lonfix N

Old:

```
and at $N=\num{2892670}$ they are necessarily narrow;
```

New:

```
and at $N=\num{2948911}$ they are necessarily narrow;
```

## 74. `08_discussion.tex` — §8 Discussion

**Why:** Table 4

Old:

```
$0.287$--$0.298$\,$^{\circ}$C in R2 and $0.267$--$0.313$ in R4, against $0.187$--$0.216$ (R1), $0.183$--$0.200$ (R5) and $0.147$--$0.200$\,$^{\circ}$C (R6).
```

New:

```
$0.286$--$0.298$\,$^{\circ}$C in R2 and $0.269$--$0.311$ in R4, against $0.188$--$0.214$ (R1), $0.185$--$0.196$ (R5) and $0.144$--$0.200$\,$^{\circ}$C (R6).
```

## 75. `08_discussion.tex` — §8 Discussion

**Why:** Table 4; R3 latitude range from Table 2

Old:

```
its $\sigma_{\scriptsize\modis}$ runs $0.227$--$0.298$\,$^{\circ}$C despite spanning $25^{\circ}$N--$79^{\circ}$N
```

New:

```
its $\sigma_{\scriptsize\modis}$ runs $0.228$--$0.300$\,$^{\circ}$C despite spanning $28^{\circ}$N--$79^{\circ}$N
```

## 76. `08_discussion.tex` — §8 Discussion

**Why:** Table 4

Old:

```
$0.296$--$0.304$\,$^{\circ}$C in R2 and $0.311$--$0.348$ in R4, against $0.379$--$0.442$ (R1), $0.370$--$0.481$ (R3), $0.422$--$0.447$ (R5) and $0.426$--$0.628$\,$^{\circ}$C (R6).
```

New:

```
$0.291$--$0.299$\,$^{\circ}$C in R2 and $0.304$--$0.343$ in R4, against $0.375$--$0.437$ (R1), $0.369$--$0.478$ (R3), $0.420$--$0.443$ (R5) and $0.422$--$0.623$\,$^{\circ}$C (R6).
```

## 77. `08_discussion.tex` — §8 Discussion

**Why:** R5 σ_MODIS DJF 0.196 vs JJA 0.195: no longer reversed (was 0.196 vs 0.200)

Old:

```
pronounced in R3 and R6, within noise in R1, and reversed in R5.
```

New:

```
pronounced in R3 and R6, within noise in R1, and absent in R5.
```

## 78. `08_discussion.tex` — §8 Discussion

**Why:** Table 4

Old:

```
$0.426$, $0.554$, $0.628$ and $0.470$\,$^{\circ}$C through DJF, MAM, JJA and SON, a range of $0.202$\,$^{\circ}$C against $0.111$ for the next largest stratum and $0.008$ for R2.
```

New:

```
$0.422$, $0.549$, $0.623$ and $0.462$\,$^{\circ}$C through DJF, MAM, JJA and SON, a range of $0.201$\,$^{\circ}$C against $0.110$ for the next largest stratum and $0.008$ for R2.
```

## 79. `02_contribution.tex` — §2 Contributions

**Why:** D66, _lonfix N

Old:

```
We solve the {\amsre}--{\modis}--buoy system on $2.89\times 10^{6}$ {\Ltwo} triple matchups spanning the full {\amsre} lifetime (July 2002 to October 2011),
```

New:

```
We solve the {\amsre}--{\modis}--buoy system on $2.95\times 10^{6}$ {\Ltwo} triple matchups spanning nine complete years of the {\amsre} record (September 2002 to August 2011),
```

## 80. `02_contribution.tex` — §2 Contributions

**Why:** D67

Old:

```
from $\approx 0.29\,^{\circ}$C in the fully clear neighbourhood
```

New:

```
from $\approx 0.27\,^{\circ}$C in the fully clear neighbourhood
```

## 81. `02_contribution.tex` — §2 Contributions

**Why:** D67

Old:

```
to $\approx 0.38\,^{\circ}$C when the neighbourhood is most contaminated,
```

New:

```
to $\approx 0.37\,^{\circ}$C when the neighbourhood is most contaminated,
```

## 82. `02_contribution.tex` — §2 Contributions

**Why:** 0.37 vs 0.38: 'coincides numerically' no longer exact

Old:

```
The ceiling coincides numerically with the global {\Lthree} $\sigma_{\scriptsize\modis}$ of \citet{gentemann2014three},
```

New:

```
The ceiling is close to the global {\Lthree} $\sigma_{\scriptsize\modis}$ of \citet{gentemann2014three} ($0.38\,^{\circ}$C),
```

## 83. `02_contribution.tex` — §2 Contributions

**Why:** Table 4

Old:

```
$\sigma_{\scriptsize\amsre}$ spans $0.296$ to $0.628\,^{\circ}$C, a factor of more than two, against $0.147$ to $0.313$ for $\sigma_{\scriptsize\modis}$
```

New:

```
$\sigma_{\scriptsize\amsre}$ spans $0.291$ to $0.623\,^{\circ}$C, a factor of more than two, against $0.144$ to $0.311$ for $\sigma_{\scriptsize\modis}$
```

## 84. `02_contribution.tex` — §2 Contributions

**Why:** Table 4

Old:

```
gives $\sigma_{\scriptsize\amsre}=0.628\,^{\circ}$C in JJA against $0.447\,^{\circ}$C in the left half-swath (R5)
```

New:

```
gives $\sigma_{\scriptsize\amsre}=0.623\,^{\circ}$C in JJA against $0.443\,^{\circ}$C in the left half-swath (R5)
```

## 85. `02_contribution.tex` — §2 Contributions

**Why:** Table 4

Old:

```
is smallest in the tropics ($0.296$--$0.348\,^{\circ}$C) and largest at high latitude ($0.379$--$0.628\,^{\circ}$C),
```

New:

```
is smallest in the tropics ($0.291$--$0.343\,^{\circ}$C) and largest at high latitude ($0.369$--$0.623\,^{\circ}$C),
```

## 86. `00_abstract.tex` — Abstract

**Why:** D66

Old:

```
the analysis is conducted on the original {\Ltwo} swath grid for the full {\amsre} record (July 2002 to October 2011).
```

New:

```
the analysis is conducted on the original {\Ltwo} swath grid for nine complete years of the {\amsre} record (September 2002 to August 2011).
```

## 87. `00_abstract.tex` — Abstract

**Why:** _lonfix; 'before rejection' added because the kurtosis is of the pre-clip residual

Old:

```
yield $2.89\times 10^{6}$ triple matchups after iterative $3\sigma$ outlier rejection (residual kurtosis $\approx 17$;
```

New:

```
yield $2.95\times 10^{6}$ triple matchups after iterative $3\sigma$ outlier rejection (residual excess kurtosis $\approx 12$ before rejection;
```

## 88. `00_abstract.tex` — Abstract

**Why:** D67

Old:

```
rising from a clear-sky floor ($\approx 0.29\,^{\circ}$C) to a cloud-edge ceiling ($\approx 0.38\,^{\circ}$C, eight invalid neighbours).
```

New:

```
rising from a clear-sky floor ($\approx 0.27\,^{\circ}$C) to a cloud-edge ceiling ($\approx 0.37\,^{\circ}$C, eight invalid neighbours).
```

## 89. `09_conclusions.tex` — §9 Conclusions

**Why:** D66

Old:

```
for the full {\amsre} record (July 2002 to October 2011).
```

New:

```
for nine complete years of the {\amsre} record (September 2002 to August 2011).
```

## 90. `09_conclusions.tex` — §9 Conclusions

**Why:** _lonfix

Old:

```
yielding $2.89\times 10^{6}$ triple matchups after iterative $3\sigma$ outlier rejection motivated by an empirical residual kurtosis of $\approx 17$.
```

New:

```
yielding $2.95\times 10^{6}$ triple matchups after iterative $3\sigma$ outlier rejection motivated by an empirical residual excess kurtosis of $\approx 12$.
```

## 91. `09_conclusions.tex` — §9 Conclusions

**Why:** 0.444 − 0.370

Old:

```
the unclipped variance is higher by $0.10$\,$^{\circ}$C (\amsre{})
```

New:

```
the unclipped variance is higher by $0.07$\,$^{\circ}$C (\amsre{})
```

## 92. `02_contribution.tex` — §2

**Why:** _lonfix 12.40

Old:

```
is strongly non-Gaussian (kurtosis $\approx 17$);
```

New:

```
is strongly non-Gaussian (excess kurtosis $\approx 12$);
```

## 93. `08_discussion.tex` — §8 (added after the first commit)

**Why:** Peter, 2026-10-09 P3: R6 is southern, so MAM/JJA is austral autumn-winter, not spring-summer

Old:

```
R6 shows a spring--summer maximum in
```

New:

```
R6 shows an austral autumn--winter maximum in
```

## 94. `main.tex` — line numbers (added after the first commit)

**Why:** Peter, 2026-10-09 P3: number every line. `\linenumbers` added after `\begin{document}`; `lineno` is already loaded by `mdpi.cls`, which switches it on only under its `submit` option.

## 95. `07_results.tex` — §7 split (P4, §7.1 split)

**Why:** P4: §7.1 split; the bounds and representativeness paragraphs become their own subsection

Old:

```
\paragraph{Headline $\sigma$ values as lower (upper) bounds.}
```

New:

```
\subsection{Interpreting the headline values: bounds and representativeness}\label{sec:results_bounds}

\paragraph{Headline $\sigma$ values as lower (upper) bounds.}
```

## 96. `07_results.tex` — §7 split (P4, §7.1 split)

**Why:** split

Old:

```
We present the results in four subsections.
```

New:

```
We present the results in five subsections.
```

## 97. `07_results.tex` — §7 split (P4, §7.1 split)

**Why:** split: intro maps the new subsection (D15)

Old:

```
(contribution~\ref{con:l2}, established with the machinery of contributions~\ref{con:tails} and \ref{con:boot} of Section~\ref{sec:contribution});
```

New:

```
(contribution~\ref{con:l2}, established with the machinery of contributions~\ref{con:tails} and \ref{con:boot} of Section~\ref{sec:contribution}); Section~\ref{sec:results_bounds} sets the bounds that the uncorrelated-error assumption places on them and the representativeness contribution to $\sigma_{\textrm{buoy}}$;
```

## 98. `07_results.tex` — §7 split (P4, §7.1 split)

**Why:** re-point

Old:

```
and the bounds that follow from it are drawn in Section~\ref{sec:results_global}.
```

New:

```
and the bounds that follow from it are drawn in Section~\ref{sec:results_bounds}.
```

## 99. `07_results.tex` — §7 split (P4, §7.1 split)

**Why:** re-point

Old:

```
consistent with the representativeness mechanism of Section~\ref{sec:results_global}.
```

New:

```
consistent with the representativeness mechanism of Section~\ref{sec:results_bounds}.
```

## 100. `07_results.tex` — §7 split (P4, §7.1 split)

**Why:** re-point

Old:

```
They are therefore part of the representativeness contribution discussed below,
```

New:

```
They are therefore part of the representativeness contribution discussed in Section~\ref{sec:results_bounds},
```

## 101. `02_contribution.tex` — §2 (P4, §7.1 split)

**Why:** re-point

Old:

```
the buoy disagreement ($0.24$ vs $0.20\,^{\circ}$C) is addressed in Section~\ref{sec:results_global}.
```

New:

```
the buoy disagreement ($0.24$ vs $0.20\,^{\circ}$C) is addressed in Section~\ref{sec:results_bounds}.
```

## 102. `06_methodology.tex` — §6 (P4, §7.1 split)

**Why:** re-point to the new §7.2 (live line only; a commented-out duplicate is left as it was)

Old:

```
this is one of the sub-footprint representativeness contributions returned to in Section~\ref{sec:results_global}.
```

New:

```
this is one of the sub-footprint representativeness contributions returned to in Section~\ref{sec:results_bounds}.
```

## 103. `06_methodology.tex` — §6 (P4, §7.1 split)

**Why:** re-point to the new §7.2 (live line only; a commented-out duplicate is left as it was)

Old:

```
but it is the assumption on which the upper bounds of Section~\ref{sec:results_global} rest,
```

New:

```
but it is the assumption on which the upper bounds of Section~\ref{sec:results_bounds} rest,
```

## 104. `06_methodology.tex` — §6 (P4, §7.1 split)

**Why:** re-point to the new §7.2 (live line only; a commented-out duplicate is left as it was)

Old:

```
--- the lower-bound interpretation adopted in Section~\ref{sec:results_global}.
```

New:

```
--- the lower-bound interpretation adopted in Section~\ref{sec:results_bounds}.
```

## 105. `06_methodology.tex` — §6 (P4, §7.1 split)

**Why:** re-point to the new §7.2 (live line only; a commented-out duplicate is left as it was)

Old:

```
and bounded from the data in Section~\ref{sec:results_global}.
```

New:

```
and bounded from the data in Section~\ref{sec:results_bounds}.
```

## 106. `08_discussion.tex` — §8 (P4, §7.1 split)

**Why:** re-point

Old:

```
deflating the apparent buoy $\sigma$ (Section~\ref{sec:results_global}).
```

New:

```
deflating the apparent buoy $\sigma$ (Section~\ref{sec:results_bounds}).
```

## 107. `08_discussion.tex` — §8 (P4, §7.1 split)

**Why:** re-point

Old:

```
The bracket of Section~\ref{sec:results_global} measures
```

New:

```
The bracket of Section~\ref{sec:results_bounds} measures
```

## Orange marks (P4, Task #45)

Sixteen passages are wrapped in `\superfluous{}` or the `superfluousblock` environment (defined in `LATEX/main.tex`). They are colour only; no words were changed. They are listed in the P4 notes of `SESSIONS/2026-10-09_2020_EDT_cornillon-laptop.md`.

## Figures installed

From `ISSUE_ANALYSES/lonfix_regeneration/figures/` into `LATEX/figures/`:

```
cloud_proximity.pdf                    -> cloud_proximity.pdf          (D67 within-bin clip)
hovmoller.pdf                          -> hovmoller.pdf
iter_sigma_sweep.pdf                   -> iter_sigma_sweep.pdf
modis_3x3_range_hist.pdf               -> modis_3x3_range.pdf
orbit_sigma_pair.pdf                   -> orbit_sigma_pair.pdf
residual_distribution.pdf              -> residual_distribution.pdf
sigma_appendix_pair.pdf                -> sigma_scatter_pair.pdf
sigma_region_season_maps_all.pdf       -> sigma_region_season_maps.pdf
spatial_sigma.pdf                      -> spatial_sigma.pdf
wind_matched_day_night.pdf             -> wind_matched_day_night.pdf
wind_speed_stages13.pdf                -> wind_speed.pdf               (before the diurnal cut)
sd_pairwise_region_season_maps_all.pdf -> sd_pairwise_region_season_maps.pdf   (new, Task #18)
```

`correlated_error_simulation.pdf` is synthetic and unchanged. `three_way_summary.pdf` is inside `\iffalse` and was not touched.
