# buoy_id_iquam

**Functions used:** `ISSUE_ANALYSES/Shell/get_iquam.sh`; `iquam_join_test.m`, `iquam_same_id_pairs.m`, `build_buoy_id_lookup.m`,
`buoy_id_of.m`, `one_per_buoy_per_orbit.m` (`'Rule','id'`), `add_buoy_id_to_matchups.m`,
`trim_matchups_to_amsre_record.m` — all in
`ISSUE_ANALYSES/Matlab/`; `ISSUE_ANALYSES/Shell/copy_matchups_to_share.sh`.

Task #65, D88 (2026-11-05, `LOG.md` P730). Peter: recover the buoy IDs from iQuam rather than
infer the buoy from its track (D87).

## Test on September 2005 (`cornillon-laptop`, R2025b; numbers read from the run output)

iQuam v2.10, `200509-STAR-L2i_GHRSST-SST-iQuam-V2.10-v01.0-fv01.0.nc` (1,204,679 records; carries
`platform_id`, `deploy_id`, `platform_type`, time, position, SST). `pcmask1b` pre-clip matchups of
the month: 5,246 (types 2 and 3).

- Every matchup matched an iQuam record on exact key (time s, lat/lon 1e-3°); platform type
  agreed for all; buoy SST equals iQuam SST − 273.15 exactly.
- 10 keys match more than one iQuam record; 8 of them carry two different IDs.
- 1,023 distinct IDs (7-digit WMO numbers).
- 355 orbit × ID groups still hold more than one matchup (334 pairs, 19 triples, 2 of four):
  378 matchups (7 %) that D87 should have removed. Their report-time difference is a median
  1.0 h (8 at 0 h, 33 under 0.1 h); separation a median 9.9 km; implied speed a median 2.5 m/s
  (p10 1.4, p90 8.5). The example ID 1400552 sits at one position for hours and then moves: the
  reported position is stale between fixes, so the 1 m/s rule cannot link these.

## Full run — split between `satdat1` and the laptop (2026-11-05, `LOG.md` P733)

The matchup files (15.4 GB) are only on `cornillon-laptop`; the iQuam files (≈ 17 GB) are best
downloaded on `satdat1`, whose network is fast. Neither set is copied. Only the keys travel, through
Dropbox (`~/Dropbox/Data/MODIS_L2/three-way-analysis/iquam_buoy_id/`):

- **Keys, done on the laptop:** `build_buoy_id_lookup('Mode','export')` wrote `keys_2002…2011.mat`:
  66,462,460 distinct buoy reports, all platform types, 315 MB
  (`run_2026-11-05_export_keys.txt`). Key = time (s), lat and lon (1e-3°), platform type.
  On September 2005 every key of every platform type (1, 2, 3, 4, 5, 8) matches an iQuam record,
  with or without the type (`run_2026-11-05_type_test.txt`).
- **`satdat1`:** (1) `git pull`; (2) `ISSUE_ANALYSES/Shell/get_iquam.sh 8` until it prints
  `complete: 112 of 112`; (3) wait until all ten `keys_<yyyy>.mat` are in the Dropbox folder with
  the sizes of the export log; (4) `build_buoy_id_lookup('Mode','match')` (one job), logged to
  `run_<date>_match.txt` here. Each year should match ≈ 100 % of keys; below 99 % in any year,
  stop and tell Peter. It writes `buoy_id_<yyyy>.mat` and `buoy_ids.mat` to the same Dropbox
  folder. Commit the log, push, and stop.
- **Laptop, once `buoy_id_<yyyy>.mat` have synced back:** the steps below, generation `'pcmask1c'`.

MATLAB as in `CLAUDE.md`; every MATLAB job in its own `-batch`, logged to `run_<date>_*.txt` in
this folder. **Run independent jobs in parallel** (background shell jobs, `wait` between stages),
fewer at once if memory is short.

1. **Build, three jobs in parallel** (they read the source files independently):
   `filter_matchups('Generation','pcmask1c')`, `build_preclip_matchups('Generation','pcmask1c','Rebuild',true)`,
   `build_cloudbin_matchups('Generation','pcmask1c','Rebuild',true)`. Check that the cloudbin
   table's 0-NaN stratum equals the pre-clip table row for row, and that the cascade's
   "one per buoy" row removes more than `pcmask1b`'s 25.7 % (the test month says ≈ 7 % of the
   `pcmask1b` matchups more).
2. **Figures and numbers, in parallel:** `run_pcmask1_figures([], 'pcmask1c')`;
   `unscripted_text_numbers('Generation','pcmask1c')`; `modis_scale_sigma('pcmask1c')`;
   `buoy_clip_gaussianity('Generation','pcmask1c')`; `sigma_buoy_sources('Generation','pcmask1c')`;
   `lonfix_natural_vs_nearest_sigma([],[],'pcmask1c')`; `pcmask1_season_means('pcmask1c')`.
   When `run_pcmask1_figures` has finished: `pcmask1_text_numbers('pcmask1c')` and
   `stratum_bootstrap_bounds(500,'pcmask1c')`. `buoy_clip_gaussianity` and `sigma_buoy_sources`
   overwrite `Reproduce_manuscript_tables/buoy_clip_qq.pdf` and
   `amsre_sigma_sst_vs_wind/sigma_buoy_sources.pdf`: restore both with `git checkout`. Platform
   SDs of §4 to four decimals where a value sits on a rounding edge (as in
   `../one_per_buoy_per_orbit/run_2026-11-05_precision.txt`).
3. **`fig:correlated_sim`:** `N_FULL, N_SMALL` in `ISSUE_ANALYSES/Python/correlated_error_simulation_fig.py`
   to the new clipped total and the smallest latitude band × day/night stratum; run it to
   `LATEX/figures/correlated_error_simulation.pdf`; re-derive the crossover `r_AM` (it was ≳ 0.30).
4. **Manuscript:** `git pull`, `./overleaf.sh pull`; revise every number from `pcmask1b` to
   `pcmask1c` with `ISSUE_ANALYSES/Python/tex_tagged_edit.py`, tag
   `P<n> (D88, buoy IDs from iQuam)`. The map is every line carrying `%P727` in
   `LATEX/sections/*.tex`, plus the cascade table. In §5.1 "Matchup construction", in the
   paragraph with "A drifting buoy reporting about once an hour", replace the last sentence ("The
   matchup tables carry no buoy identifier, so two matchups of one orbit are taken to come from
   the same buoy when …plus 2\,km.") with one saying that the buoy is identified by its iQuam
   platform identifier, recovered by matching each report to the iQuam record with the same time
   and position — a draft for Peter. Re-measure "matchups per unique buoy observation". Wording
   that changes a claim is an ask, not an edit. Install the figures from `figures/_raw/` here as
   in step 3 of `../one_per_buoy_per_orbit/README.md`.
5. **Check:** build the PDF from `LATEX/` (pdflatex, bibtex, pdflatex ×2), no undefined
   references; grep live text for surviving `pcmask1b` totals (524,662; 532,641).
6. **Record:** this README (run table, change list against `pcmask1b`), D88 "Where", `TASKS.md`
   #65, `PENDING-TASKS.md` if #65 closes, `STATUS.md`, `LOG.md`, the session log. Commit only the
   paths touched, push, `./overleaf.sh push`.
7. **Report to Peter:** the change list; claims whose substance moved (asks); a reread list by
   section heading and searchable quote, Introduction through Results.

## Done on `satdat1` (2026-11-05, session `7decf036`, `LOG.md` P734)

The matchup files were on `satdat1` after all, on the orbit share
(`/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask`, symlinked to
`~/Data/three-way/PCC-matchups_natural_pcmask`). The laptop's key upload stalled at 4 of 10, so the
lookup ran in `'full'` mode here; its per-year key counts equal `run_2026-11-05_export_keys.txt`
exactly. MATLAB R2025b without `arch -arm64` (`satdat1` is x86_64, its R2025b is `maci64`); Python
`/opt/anaconda3/bin/python` (the system `python3` lacks matplotlib).

| Log | What |
|---|---|
| `run_2026-11-05_lookup.txt`, `…_lookup_2011_months.txt` | first lookup, pre-148185d code (key without platform type), local output — superseded |
| `run_2026-11-05_match.txt` | `build_buoy_id_lookup('Mode','full')`: 100 % of keys matched in 2002–2010; 2011 92.0 % |
| `run_2026-11-05_match_2011_months.txt` | 2011 unmatched type-2/3 rows are all November–December (outside D66 and the download) |
| `run_2026-11-05_build_filtered.txt`, `…_preclip.txt`, `…_cloudbin.txt` | the three builds, in parallel |
| `run_2026-11-05_cloudbin_check.txt` | cloudbin 0-NaN stratum = pre-clip table row for row (502,719) |
| `run_2026-11-05_all_figures.txt` | `run_pcmask1_figures([], 'pcmask1c')`: Tables 3–4, every data figure |
| `run_2026-11-05_text_numbers.txt` | `pcmask1_text_numbers` |
| `run_2026-11-05_unscripted.txt`, `…_modis_scale.txt`, `…_buoy_clip.txt`, `…_buoy_sources.txt`, `…_stratum_bootstrap.txt`, `…_natural_vs_nearest.txt`, `…_season_means.txt` | the other number scripts |
| `run_2026-11-05_correlated_sim.txt` | `correlated_error_simulation_fig.py`, N 495,187 and 232 |

Not rerun on `pcmask1c`: the four-decimal platform-SD check (rounding ties were resolved from full
precision instead) and the "most uniform tenth" check (`run_2026-11-05_buoy_uniform_tenth.txt` in
`../one_per_buoy_per_orbit/`): Discussion "0.13--0.21" stays on `pcmask1b`.
`buoy_clip_qq.pdf` and `sigma_buoy_sources.pdf` restored with `git checkout`.

**Change list against `pcmask1b`** (tag `%P734 (D88, buoy IDs from iQuam)`):

- Cascade: one per cell 716,948 → one per buoy 502,719 (29.9 % removed; was 532,641, 25.7 %) →
  clip 495,187 (1.50 %), 9 iterations (was 8). Matchups per unique buoy observation 1.0001.
- Headline σ 0.317 / 0.270 / 0.233 °C (was 0.318 / 0.271 / 0.235); abstract and conclusions
  `σ_buoy` ≈ 0.24 → ≈ 0.23; N 5.25×10⁵ → 4.95×10⁵.
- Bounds: c 0.054, upper `σ_AMSR-E` 0.40 → 0.39 (sd(A−B) 0.3933), upper `σ_MODIS` 0.36, `r_AM` ≤ 0.39
  unchanged; bracket [0.32, 0.39].
- Residual: skewness 0.25 → 0.24, kurtosis ≈ 12 and tail factor 3.6 unchanged; 4σ alternative re-measured.
- Orbit/matchup bootstrap factor 1.2 / 1.1 → 1.15–1.17 global, 1.02–1.05 map cells (drafted
  "1.1--1.2 … about 1.0"); correlated-error crossover `r_AM` ≳ 0.30 unchanged.
- Sample sizes: 70°S–60°S branches 232 / 366; the same five band–season strata below 500; map 421 of
  746, Hovmöller 227 of 680, SST × wind 22 of 106.
- Results §7: Table 3, day/night, wind bins, bands and seasons, strata scatter re-measured.
- Discussion: night-time AATSR table, mean latitude 0.9°N → 0.3°N, wind-matched day–night gap
  −0.003 to +0.006, buoy values 0.233, drifting-buoy σ 0.24, buoy-clip range 0.192–0.201.
- Platform SDs (§4 "In-situ buoys"): ships and coastal moorings 0.59–0.86 / 0.54–0.86.
- §6.1: the track-rule sentence replaced by the iQuam identifier (draft for Peter).

## Peter's answers to the `satdat1` asks; laptop follow-up (2026-11-05, `LOG.md` P737)

Asks 1–2 kept (σ_buoy ≈ 0.23; upper σ_AMSR-E bound 0.39). Ask 3 reworded: "…for the global
values; for the cells of the map … the understatement is negligible". Ask 5: Peter wants the ID in
the matchup tables, so `one_per_buoy_per_orbit(...,'Rule','id')` now adds a `buoy_id` column (the
iQuam `platform_id`), and the §6.1 sentence says each matchup carries it (draft).

- `pcmask1c` tables rebuilt on `cornillon-laptop` with the column (`run_2026-11-05_laptop_*.txt`):
  counts identical to `satdat1` (716,948 → 502,719 → 495,187, 9 iterations; cloudbin 1,413,471).
  `buoy_id` is filled in every row; 4,415 distinct IDs in the filtered table, no ID twice in one
  orbit (cloudbin repeats only across NaN-count strata, by design).
- Hovmöller figure: layout 10 columns (Hovmöller 5, profile pair 5; was 5 and 4 of 9), dashed
  labelled lines at 25°N and 25°S on every profile panel (`run_2026-11-05_laptop_hovmoller.txt`).
- Ask 4 (`run_2026-11-05_laptop_modis_winter_summer.txt`): `σ_MODIS` JJA − DJF, north of 30°N, in
  SDs of the difference: 30–35N 3.9, 35–40N 5.7, 40–50N 6.3, 50–60N 3.2, 60–70N 0.8, 70–80N 1.5.
  The ±2 SD bars of the figure overlap at 60–70N (DJF 0.137–0.247, JJA 0.183–0.256) and at 70–80N.

## The ID written into the source matchup files (2026-11-05, `LOG.md` P738)

Peter: the ID is one more iQuam column and belongs in the matchup tables. `add_buoy_id_to_matchups.m`
added `buoy_id` (iQuam `platform_id`) to the ten `matchups_<yyyy>.parquet` in
`~/Data/three-way/PCC-matchups_natural_pcmask/` on `cornillon-laptop`
(`run_2026-11-05_add_buoy_id_2002.txt`, `…_a.txt`, `…_b.txt`, `…_c.txt`). Each new file was read
back and all 52 original columns compared with the original (identical in every year); the
originals are in `pre_buoy_id/` there. Every row of 2002–2010 has an ID; 2011 lacks one in 808,552
rows (7.96 %), all in November–December 2011, after the iQuam download and outside the study
period. The copy on the `satdat1` orbit share (`/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask`)
is not yet done.

Hovmöller figure, P738: the 25° lines are ordinary grid lines (ticks at ±25), labelled 25°N / 25°S
on the left of the seasonal panels only; the profile pairs are placed by hand just right of each
colorbar, with a narrower gap; legends below.

## Source files trimmed to the AMSR-E record (2026-11-05, `LOG.md` P739)

Peter: remove the rows outside the period covered by AMSR-E. `trim_matchups_to_amsre_record.m`
dropped, on `cornillon-laptop`, the rows whose `year`/`month` fall outside July 2002 – October 2011
(`run_2026-11-05_trim_laptop.txt`). Only the 2011 file had any: 808,552 rows, November–December
2011, none with a finite AMSR-E or convolved-MODIS SST and none with a buoy ID. The kept rows were
read back and compared column by column; the untrimmed file is in `pre_trim/`. Every remaining row
of the ten files has a `buoy_id`.

No number in the paper changes: every analysis already keeps only Sep 2002 – Aug 2011 (D66,
`READ_MATCHUP_YEAR` with `S.period`), and the cascade's first row (75,050,376, "Sep 2002–Aug 2011")
counts that window. Measured before trimming (P739, scratch `span.m`): November 2011 559,074 rows
and December 249,478, all without AMSR-E or MODIS; October 2011 has 7,523 finite AMSR-E values
(AMSR-E stopped on 4 October).

Hovmöller figure, P739: the seasonal panels' left labels now read 50°S, 25°S, 0°, 25°N, 50°N
(`run_2026-11-05_laptop_hovmoller_labels.txt`).

The orbit-share copy has neither `buoy_id` nor the trim yet. Mounting the share from
`cornillon-laptop` on 2026-11-05 failed (keychain mount: authentication error), so no copy was
attempted.

## The share copy replaced by the laptop's files (2026-11-05, `LOG.md` P740)

Peter chose to copy rather than rerun on `satdat1`, and mounted the share. The ten share files were
first checked equal in size to the laptop's `pre_buoy_id/` originals (all ten the same), then moved
to `/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/pre_buoy_id/` (a rename on the
share, nothing deleted). `copy_matchups_to_share.sh` copied each laptop file (with `buoy_id`,
trimmed) to `<name>.part`, renamed it, and compared SHA-1 of the two copies
(`run_2026-11-05_copy_to_share.txt`). The share has no `pre_trim/`: its `pre_buoy_id/` holds the
untrimmed originals already.

Result (⚙ after P743, finished 2026-11-06 04:07 UTC): all ten files copied at about 4.7 MB/s
(54 min of copying, plus the checksum reads) and SHA-1 identical to the laptop files. The share
and the laptop now hold the same source matchups: `buoy_id` in every row, trimmed to July 2002 –
October 2011. The share's originals are in its `pre_buoy_id/`.
