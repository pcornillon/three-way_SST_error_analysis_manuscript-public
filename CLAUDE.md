# CLAUDE.md — `three-way_SST_error_analysis_manuscript`

**What:** a Level-2 three-way (triple-collocation) SST error analysis of AMSR-E, MODIS
and in-situ buoys.
**Produces:** a manuscript for MDPI *Remote Sensing* — `LATEX/main.pdf`.
**State:** complete working draft; see `STATUS.md`.

This file is auto-loaded by Claude Code at the start of every session in this repo.
It is the persistent context for the project: what it is, how it is laid out, and the
conventions that are specific to *this* manuscript.

The universal working rules — the spine and its contracts, timestamps, session
protocol, how to write prose for Peter — live in `~/.claude/CLAUDE.md` and load in
every repo. They are **not** repeated here.

**Read in this order before starting work:**

| File | What it holds |
|------|---------------|
| `CLAUDE.md` (this file) | what the project is, the layout, the conventions |
| `STATUS.md` | where things stand right now, ending in the **active thread** |
| `DECISIONS.md` | why the methodology is the way it is — numbered `D##` |
| `TASKS.md` | the work list: numbered tasks with `Status:` lines |
| `PENDING-TASKS.md` | every open task mapped to the paper's four objectives, with a keep/park/close proposal |
| `LOG.md` | one line per prompt, `★` on the substantive ones |

## What this project is

A LaTeX manuscript reporting a **Level-2 (L2) three-way (triple-collocation) error
analysis** of sea surface temperature (SST) from three independent sources over the
full AMSR-E record (**July 2002 – October 2011**, all times UTC):

- **AMSR-E** — passive microwave radiometer on *Aqua*; RSS v7 retrieval
  (`A`, `σ_AMSR-E`).
- **MODIS** — infrared radiometer on *Aqua*; URI **MR2019** L2 product,
  cool-skin-corrected and convolved onto the AMSR-E footprint (`M`, `σ_MODIS`).
- **In-situ buoys** — iQuam v2.10, drifting + tropical moored only (`B`, `σ_buoy`).

The three-way method solves for the random-error standard deviation of each source
without treating any one as truth. Because both satellites fly on *Aqua* with
simultaneous overpasses, the temporal sampling is fixed and the comparison isolates
random measurement error.

**Headline results** (iterative-3σ, N = 495,187 triples): σ_AMSR-E ≈ 0.32 °C,
σ_MODIS ≈ 0.27 °C, σ_buoy ≈ 0.23 °C — correct to the extent that the errors are
uncorrelated; whatever the sign of their correlation, σ_AMSR-E ∈ [0.24, 0.39] and σ_MODIS ∈ [0.175, 0.36] °C (D89, D90).

### The one idea that makes this tractable

**Do it at L2, and the cloud edge becomes visible.** Every prior global
AMSR-E–MODIS–buoy three-way study worked on L3 composites, where remapping averages
cloud-edge contamination into otherwise-clear cells. Staying on the L2 swath grid (D1)
is what makes the paper's central contribution possible: a 3×3 MODIS-neighbourhood
**cloud-edge index** that monotonically predicts σ_MODIS at the single-matchup scale
(≈ 0.29 °C clear-sky floor → ≈ 0.38 °C cloud-edge ceiling). That ceiling numerically
matches the L3 σ_MODIS of Gentemann et al. (2014), which is what explains the L2-vs-L3
inversion in the satellite ordering.

- **Authors:** Arup Mazumder (lead) and Peter Cornillon
  (@uri.edu), Graduate School of Oceanography, URI.
- **Target journal:** MDPI *Remote Sensing* (uses the vendored
  `LATEX/Definitions/mdpi.cls`).
- **GitHub:** `git@github.com:pcornillon/three-way_SST_error_analysis_manuscript.git`,
  branch `main`.

## Layout

```
CLAUDE.md STATUS.md DECISIONS.md TASKS.md LOG.md   the spine
README.md                 human-facing build + editing notes
LATEX/                    everything the manuscript builds from
  main.tex                preamble, journal metadata, title/authors, \input{} of sections
  main.pdf                committed build output
  sections/               one .tex per section, \input{}-ed by main.tex
  figures/                fig01–fig08 PDFs (see the figure map below)
  bib/refs.bib            single merged bibliography (~32 entries)
  Definitions/            vendored MDPI class/style + logos (v6.5e class of 2026-11-09, D95; was D83) — do not edit
ISSUE_ANALYSES/           diagnostic work — <issue>/ folders plus flat Matlab/, Python/
DOCS/                     project-specific documents (empty)
SESSIONS/                 curated session logs, one P## per prompt
PRE_CONVERSION/           the pre-migration spine files, kept unmodified (D13)
resources/ *.prj          MATLAB project metadata — tooling-bound, do not move
```

The five ALL-CAPS folders are the shared spine (`claude-config` D21); they are present
in every project even when empty.

**Number provenance is changing (D63, 2026-10-07).** Until Task #38 is done, the σ
values, filter-cascade counts, cloud-edge bins and correlated-error percentages in the
text come from an external Python pipeline on the nearest-neighbour `matchups_v2`. Task #38
regenerates every one of them in MATLAB, from the natural-neighbour
`PCC-matchups_natural_lonfix/` matchups, with scripts in `ISSUE_ANALYSES/Matlab/`; once it
is done those scripts are the source, and a number is re-derived by re-running them. The
matchup builder itself lives in the `MODIS_L2` repo, not here.

### Section 6 (methodology) subsection map — memorize this

| Label | Subsection |
|-------|------------|
| `sec:methodology_matchups` | 6.1 Matchup construction |
| `sec:methodology_filters` | 6.2 Filter cascade |
| `sec:methodology_cloud` | 3×3 cloud-edge screen |
| `sec:methodology_coolskin` | Cool-skin correction |
| `sec:methodology_dw` | Diurnal-warming exclusion |
| `sec:methodology_3way` | 6.3 Three-way error analysis |
| `sec:methodology_iter_clip` | 6.4 Iterative outlier rejection |
| **`sec:methodology_bootstrap`** | **6.5 Bootstrap confidence intervals** |
| `sec:methodology_correlated` | 6.6 Correlated-error sensitivity simulation |

### Figure map

Figure files are named for their **content, not their number** (2026-09-27): numbers
change whenever a figure is added or removed, and a `figNN_` prefix then lies. **Never
infer a figure's number from anything here** — read it from `LATEX/main.aux`
(`grep 'newlabel{fig:' LATEX/main.aux`) after a build, or cite the label.

| Label | File (`LATEX/figures/`) | Content |
|-------|------------------------|---------|
| `fig:residual_distribution` | `residual_distribution.pdf` | AMSR-E−MODIS residual: histogram / log / Q-Q (kurtosis ≈ 17) |
| `fig:iter_clip` | `iter_sigma_sweep.pdf` | σ vs iterative clip threshold |
| `fig:correlated_sim` | `correlated_error_simulation.pdf` | Recovered σ vs `r_AM` (bias from correlated errors) |
| `fig:orbit_sigma_pair` | `orbit_sigma_pair.pdf` | sd(MODIS−buoy) and sd(AMSR-E−buoy) by orbit position, six strata outlined |
| `fig:dt3x3_hist` | `modis_3x3_range.pdf` | Distribution of `ΔT_3x3` — struck with its section, 2026-11-02 |
| `fig:wind_speed` | `wind_speed.pdf` | Sat−buoy bias vs wind speed (diurnal warming) |
| `fig:wind_matched` | `wind_matched_day_night.pdf` | σ_AMSR-E vs wind speed, 60°S–10°S, day vs night branches |
| `fig:cloud_proximity` | `cloud_proximity.pdf` | σ vs 3×3 invalid-cell count — the L2 result |
| `fig:spatial_sigma` | `spatial_sigma.pdf` | 3°×3° maps of σ per instrument |
| `fig:hovmoller` | `hovmoller_profiles.pdf` | Zonal-mean σ Hovmöller (3° × 2 months) per instrument, each row with its latitude-band profiles (all/day/night, by season); matchup count below. Replaced `zonal_sigma` and `zonal_sigma_season` on 2026-11-02 |
| `fig:sst_wind` | `sigma_sst_wind_map.pdf` | σ_AMSR-E, σ_MODIS and σ_buoy on a buoy-SST (2 °C) × AMSR-E wind (1 m/s) grid, N ≥ 200 (Results; interpreted in Discussion) |
| `fig:region_season_maps` | `sigma_region_season_maps.pdf` | σ by region × season on the orbit grid |
| `fig:sigma_scatter` | `sigma_scatter_fA.pdf` | `f_A` vs σ(A−M) for the 90 latitude-band × season strata — **dropped from the build 2026-11-10 (P836)**, kept inside `\iffalse` in §7.4 |
| `fig:app_midline` | `varAM_midline.pdf` | `σ²_AMSR-E` and `σ²_MODIS` about the midline `V_AM/2` against invalid-cell count, wind and latitude (Appendix C `sec:app_coupling`, 2026-11-10) |
| `fig:app_spread` | `sigma_vs_3x3_spread.pdf` | σ per instrument by decile of the 3×3 L2eqa MODIS SST spread (appendix `sec:app_area_terms`, 2026-11-09) |
| `fig:three_way_summary` | `three_way_summary.pdf` | σ bar chart — inside `\iffalse`, not rendered |

## The matchup dataset

### "The current version" = `pcmask1c`

When Peter says **"the current version"** (of the data or of the manuscript) he means
generation **`pcmask1c`** (D88): the manuscript in `LATEX/` as it stands, and the ten source files
it is built from. Its AMSR-E SST is RSS v7 **without** the Gentemann (2014) vapour correction (#78
is on hold, 2026-11-29). When another generation is adopted, change this paragraph and say so in
`DECISIONS.md`; until then, every other generation is a candidate or a superseded one.

### The one set: the ten source files

`~/Data/three-way/PCC-matchups_natural_pcmask/matchups_yyyy.parquet` (yyyy = 2002…2011; a copy
on the share, `/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask/`). 77,171,957 rows, July
2002 – October 2011, 63 columns (the share copy too, since 2026-12-02). Every table, figure and number of the current version is built
from these by the scripts in `ISSUE_ANALYSES/Matlab/` (`matchup_source('pcmask1c')`). Beyond the
matchup values they carry:

| Column | What it is |
|---|---|
| `cascade_stage` | where each row left the Table 1 cascade (`cascade_stage_codes.m`); **8 = the headline set, 495,187 rows**; 11–18 the same outside September 2002 – August 2011 |
| `buoy_id` | the iQuam `platform_id` (D88) |
| `L2eqa_AMSR_E_SST_nearest`, `cascade_stage_nearest` | nearest-neighbour AMSR-E SST and its cascade (Table 2, Task #74) |
| `l2eqa_amsre_water_vapor`, `l2eqa_amsre_cloud_liquid_water` | AMSR-E vapour and cloud water at the cell (mm; Task #75) |
| `l2eqa_amsre_vapor_correction`, `…_nearest` | the Gentemann (2014) correction — **not used** by the current version |
| `conv_modis_sst_cs` | cool-skin-corrected convolved MODIS SST, the M of every three-way solution (Task #80) |
| `n3x3_nan` | invalid cells in the 3×3 L2eqa MODIS neighbourhood, 0–9 (Task #80) |
| `in_cloudbin` | the row is in the cloud-edge figure's table, 1,413,471 rows (Task #80) |

So the headline set is `cascade_stage == 8`, the pre-clip table `cascade_stage` 7 or 8, and the cloud-edge
table `in_cloudbin`. Earlier states of the files are kept in that folder's `pre_buoy_id/`, `pre_trim/`,
`pre_cascade_stage/`, `pre_nearest/`, `pre_vapor/` and `pre_selfcontained/`.

### Everything else is derived or superseded

| Folder | Status |
|---|---|
| `~/Data/three-way/pcmask1c_derived/` | cached filtered (495,187), pre-clip (502,719) and cloudbin (1,413,471) tables of the current version, built 2026-11-05; they lack the vapour columns |
| `~/Data/three-way/PCC-matchups_natural_pcmask_vapor/`, `pcmask1v_derived/` | #78's vapour-corrected candidate (`pcmask1v`); **never in the manuscript** |
| `~/Dropbox/Data/MODIS_L2/matchups_v2/` | the old nearest-neighbour generation and its derived tables (headline 2,892,670); superseded |
| other `~/Data/three-way/*_derived/` | earlier generations (`lonfix`, `pcmask`, `pcmask1`, `pcmask1b`, `jaxa`, …); superseded |

All matchup and orbit times are **UTC**.

## Conventions

- **Overleaf holds `LATEX/` only, synced by `./overleaf.sh`** (D80; `claude-config` D61), not
  by GitHub sync. The project is `three-way_SST_error_manuscript`
  (`<overleaf-project-url>`). Before editing the manuscript
  run `git pull` then `./overleaf.sh pull`; after committing and pushing, run
  `./overleaf.sh push`. The Overleaf git token is stored locally.
- **Generated `.mat` outputs do not live in the repo.** Diagnostic scripts read and
  write their `.mat` caches in `~/Dropbox/Data/MODIS_L2/three-way-analysis/`, built
  HOME-relative with
  `fullfile(getenv('HOME'),'Dropbox','Data','MODIS_L2','three-way-analysis')` so it
  syncs across machines, and `ISSUE_ANALYSES/**/*.mat` is `.gitignore`d.
  Keep new scripts on that convention: default any output `.mat` into that folder,
  never next to the script.
- **Claude runs MATLAB directly** (D31, 2026-08-09), with this exact invocation:

  ```
  arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "addpath('ISSUE_ANALYSES/Matlab'); ..."
  ```

  Both unusual parts are load-bearing. The plain `matlab` on `PATH` is **R2023a, whose
  licence has expired** — a non-interactive shell reads neither `~/.zshrc` nor
  `~/.zshenv`, so the R2025b path Peter sets there never applies. And R2025b ships only
  `maca64` binaries: without `arch -arm64` the launcher resolves `x86_64` and dies with
  *"No MATLAB bin directory for this machine architecture, ARCH = maci64"*, which looks
  nothing like a version problem. **Every generated result is therefore R2025b.**

  This replaces the former convention that Peter ran all MATLAB. He still may, and a long
  or interactive job is still his; but Claude no longer needs to hand a script over to
  find out whether it works. **Anything Claude has not run is still marked as unrun** —
  that distinction matters more now that most things have been.

  The RSS orbit archive is an SMB share that drops when idle — remount if `.mat`
  lookups start failing. Claude remounts it itself with
  `open 'smb://<user>@<orbit-archive-server>/MODIS_L2_Orbits'` (credentials stored locally; run
  outside the sandbox; reachable only from the university network). It mounts at
  `/Volumes/MODIS_L2_Orbits`, which holds `AQUA/SST_Orbits/` and `AQUA/RSS_Orbits/`.
- **Every LaTeX path below is relative to `LATEX/`**, which is where the build runs.
  The `\input{}`, `\includegraphics{}` and `\bibliography{}` arguments inside the
  source are unchanged by the 2026-08-03 restructure — only the directory you `cd`
  into moved.
- **Edit one section file at a time**; each lives in `LATEX/sections/NN_name.tex`.
- **Figures** are included as `\includegraphics{figures/<name>}`. Drop new figures in
  `LATEX/figures/`.
- **Bibliography:** append BibTeX entries to `LATEX/bib/refs.bib`; loaded via
  `\bibliography{bib/refs}`.
- **Acronyms** use the `acronym` package; instrument shortcuts (`\amsre`, `\modis`,
  `\sst`, `\rss`, `\Ltwo`, `\Lthree`, …) are macros in `LATEX/main.tex`. Reuse them rather
  than typing raw text, so acronym expansion and formatting stay consistent.
  Every acronym goes through `\ac{}` (or its macro, `{\Ltwo}` = `\ac{L2}`, `{\Lthree}` =
  `\ac{L3}`), including `\ac{L2eqa}`; headings use `\acs{}`; `\acresetall` at the top of
  §1 re-defines everything after the abstract, as MDPI requires (2026-10-13).
- **Numbers** use `siunitx` `\num{}` — e.g. `\num{2892670}`.
- **Units:** a σ, bias, difference or bin width is in K; a temperature of the water itself is in °C (D101).
- The manuscript is a *restructured* copy of an original single-file `paper/main.tex`;
  it is content-equivalent but split per section. Some superseded prose is left
  commented out (`%`) beside the current wording — **leave commented alternatives
  unless asked to prune**. `\sout{}` marks struck text, and a few edits-in-progress
  are visible that way.

### Editing etiquette specific to this manuscript

The general rules for writing prose for Peter are in `~/.claude/CLAUDE.md`. Three
things are particular to this paper:

- **There is no contributions section** (D72, 2026-10-13). §2 is out of the build; its
  findings are summarised in §9 and its methods in the last paragraph of §1. Do not
  reintroduce `con:` cross-references.
- **GUM terminology is strict** — *error*, *bias* and *uncertainty* are used in the
  senses fixed in §3 (D16). The whole point of a three-way analysis is to stop
  treating in-situ as truth, and loose terminology undoes that.
- **Three MODIS fields, three names** (Task #46, defined at the end of §5.2): *1 km
  MODIS* (native MR2019), *L2eqa MODIS* (10 km cell averages — the 3×3 neighbourhood
  and `ΔT_3x3` are built on it) and *convolved MODIS* (L2eqa convolved to the AMSR-E
  footprint — every three-way solution). Unqualified `σ_MODIS` means convolved MODIS;
  any other MODIS field is named.
- **Hedging is load-bearing**, not style. The σ are conditional on the uncorrelated-error
  assumption; the estimated values (the paper's word since D91, formerly "recovered") are not bounds (D89), but the sign-free brackets of `eq:tc_upper` and
  `eq:tc_lower` hold for either sign of `c_AM` (D90).

### Pending-task map

`PENDING-TASKS.md` maps every open task to the paper's objectives (O1–O4, listed there)
and says whether it should be kept, parked or closed. **Update it in the same edit as
`TASKS.md`, every time:**

- a task is **opened** → add its row, with the objective it serves and a proposal;
- a task goes **`done`** → remove its row;
- Peter **parks** one → move it to the Parked section, with the date;
- Peter **marks a row** → record his call in the "Peter's call" column, and act on it.

**It never carries a status.** `TASKS.md`'s `Status:` lines stay the only record of
where a task stands, so the two files cannot disagree about it; this file answers only
*why the task exists* and *what to do with it*. It was added on 2026-09-27 because the
first version of the table, given in a session reply, would otherwise have been buried.

## Building the PDF

**From `LATEX/`, not from the repo root** — this changed on 2026-08-03 when the
manuscript sources moved into `LATEX/` (`claude-config` D21):

```
cd LATEX
pdflatex main
bibtex   main
pdflatex main
pdflatex main
```

`LATEX/main.pdf` is committed. Aux files (`*.aux`, `*.log`, `*.out`, `*.fls`,
`*.fdb_latexmk`, `*.synctex.gz`) are build artifacts and are `.gitignore`d.
Regenerate before relying on any cross-reference.

## Diagnostic work

Claude-driven diagnostic work — independent cross-checks, MATLAB reproductions,
exploratory analyses — lives under `ISSUE_ANALYSES/`, **one folder per issue**, each
holding that issue's `*.md` notes and output figures. That keeps exploratory work out
of the manuscript source.

**Every script lives flat in `ISSUE_ANALYSES/Matlab/` or `ISSUE_ANALYSES/Python/`**,
never inside an issue folder (`claude-config` D22) — whether a script will be reused is
not knowable when it is written. The link back is each issue's `README.md`, which
**opens with the functions that issue uses**. Current issues:

| Folder | What it is |
|--------|------------|
| `Reproduce_manuscript_tables/` | the independent MATLAB cross-check of the Python pipeline (D17) |
| `skewed_AMSR-E_MODIS_differences/` | the heavy-tailed A−M residual: cutout case studies |
| `orbit_position_dependence/` | across-track / along-track structure in the differences |
| `geo_temporal_sigma_analysis/` | σ in six σ-homogeneous regions × four seasons (Task #12) |
| `nearest_vs_natural_lonfix/` | effect of nearest vs natural-neighbour AMSR-E on σ, `_lonfix` (§5.2) |
| `modis_sigma_vs_wind/` | why `σ_MODIS` falls with wind (Figure 6b): latitude bands, 1 km homogeneity |
| `amsre_sigma_sst_vs_wind/` | `σ_AMSR-E` on a buoy-SST × wind grid: separating cold water from wind |
| `area_mismatch_terms/` | where the MODIS-coverage and buoy-point area terms land in the three-way solution |
| `sigma_annual_by_latitude/` | annual σ per instrument in 10° latitude bands, 2002–2011, with per-band trends |
| `insitu_platform_types/` | σ of satellite − in-situ by iQuam platform type, and when each type is present |
| `amsre_water_vapour/` | AMSR-E vapour at each matchup; the Gentemann (2014) low-vapour correction (Task #75, D99) |
| `clipped_matchups/` | where and when the iterative 3σ clip removes matchups (Task #77) |
| `insitu_wind/` | Figure 5 with the buoy's own wind instead of AMSR-E's (Task #81) |

An analysis prompt names an issue. If none matches, open a new folder and its
`README.md` and say so; later analyses go there until told otherwise.

## Migration note

This repo was migrated to the shared project standard on 2026-07-31
(`claude-config` Task #9) and restructured onto the five spine folders on 2026-08-03
(`claude-config` Task #19, D21–D30) — `LATEX/`, `ISSUE_ANALYSES/`, `DOCS/`,
`SESSIONS/`, `PRE_CONVERSION/`. The pre-migration spine files are kept unmodified in
`PRE_CONVERSION/` (D13) — read them beside the new ones rather than digging through
git history. The three session transcripts moved from the diagnostic folders into
`SESSIONS/` and were renamed to the dated convention; `PRE_CONVERSION/HANDOFF.md` was
folded into `STATUS.md`'s active thread (D7 — there is no separate handoff file).
