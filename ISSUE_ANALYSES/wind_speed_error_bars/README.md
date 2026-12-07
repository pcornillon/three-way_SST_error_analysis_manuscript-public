# Error bars on Figure `fig:wind_speed` — `three-way_SST_error_analysis_manuscript`

**Functions:** `ISSUE_ANALYSES/Matlab/plot_wind_speed_bias.m`

Peter, `LOG.md` P785 (2026-11-08): the shaded ±1 SD bands of `fig:wind_speed` show the spread of
the satellite-minus-buoy differences within each wind bin, not the uncertainty of the plotted bin
mean. Error bars of ±1 standard error of the mean, `sd/sqrt(n)`, were added and the markers made
smaller (`MarkerSize` 4); the bands are kept.

Run: `plot_wind_speed_bias('Generation','pcmask1c','Table','stages13','OutDir','ISSUE_ANALYSES/wind_speed_error_bars/figures')`,
output in `run_2026-11-08_wind_speed.txt`. The PDF was copied to `LATEX/figures/wind_speed.pdf`;
the PNG in `figures/` is a viewing copy.

Standard error of the bin mean (°C), from the run log:

```
A_day    min 0.0015  median 0.0075  max 0.1201
A_night  min 0.0017  median 0.0046  max 0.1025
M_day    min 0.0016  median 0.0063  max 0.1073
M_night  min 0.0018  median 0.0042  max 0.0530
```

`sd/sqrt(n)` treats matchups as independent. Matchups of one orbit are not fully independent; for
the global σ the orbit bootstrap gives SDs 1.1–1.2 times the single-matchup value (Section 5.5), so
these bars are somewhat optimistic. Not measured for the bin means.

## P786 (2026-11-08): shading off; Figure `fig:wind_matched` night branch from 0 m/s

**Functions:** also `ISSUE_ANALYSES/Matlab/plot_wind_matched_day_night.m`

- `plot_wind_speed_bias.m`: the ±1 SD bands are off by default (`'Bands'`, Peter). The bias
  paragraph and `fig:wind_speed` moved from Results 6.3 to Section 5.2.4, where they support
  the 6 m/s cut; the figure is now Figure 1.
- `plot_wind_matched_day_night.m`: daytime floor 6 m/s (`'WindFloor'`), night-time floor 0
  (`'NightFloor'`, new), bins `[0 2 4 6 8 10 12 14 20]`. In wind bins a night point without a
  daytime partner biases nothing; the old common floor mattered only for pooled comparisons.

Run log `run_2026-11-08_figs45.txt`. New night-time values below 6 m/s (whole-orbit bootstrap,
B = 200, for the PDF):

```
wind     sigma_AMSR-E  sigma_MODIS   n
0-2      0.311         0.289         20007
2-4      0.286         0.293         45601
4-6      0.275         0.286         78288
6-8      0.303         0.269         83581   (day 0.308 / 0.277, n 114284)
14-20    0.481         0.166          1901   (day 0.478 / 0.165, n 1566)
```

Above 6 m/s, `sigma_AMSR-E` rises by 55 % by day (0.308 -> 0.478) and 59 % at night (0.303 -> 0.481);
`sigma_MODIS` falls by 40 % and 38 %.

## Figure 1 cut at 10 m/s (LOG.md P1208, 2026-12-06)

`wind_speed_stages13_to10.pdf`: Figure 1 (`fig:wind_speed`) redrawn with `plot_wind_speed_bias('Generation','pcmask1c','Table','stages13','XMax',10)`,
to drop the wiggles above 10 m/s (discussed with Chelle Gentemann). A preview only: not installed in `LATEX/figures/`, caption unchanged.
The full 0–20 m/s version is Figure 3 of Gentemann (2014).
