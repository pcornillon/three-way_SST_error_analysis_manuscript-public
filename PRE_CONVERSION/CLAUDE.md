# CLAUDE.md

Orientation and working conventions for the **three-way SST error-analysis manuscript**.
Written to help a fresh Claude session (or a new human collaborator) become productive
quickly. Read this first, then `STATUS.md` for where things stand and `DECISIONS.md` for
why the methodology is the way it is.

---

## What this project is

A LaTeX manuscript reporting a **Level-2 (L2) three-way (triple-collocation) error
analysis** of sea surface temperature (SST) from three independent sources over the full
AMSR-E record (**July 2002 – October 2011**):

- **AMSR-E** — passive microwave radiometer on *Aqua*; RSS v7 retrieval (`A`, `σ_AMSR-E`).
- **MODIS** — infrared radiometer on *Aqua*; URI **MR2019** L2 product, cool-skin-corrected
  and convolved onto the AMSR-E footprint (`M`, `σ_MODIS`).
- **In-situ buoys** — iQuam v2.10, drifting + tropical moored only (`B`, `σ_buoy`).

The three-way method solves for the random-error standard deviation of each source without
treating any one as truth. Because both satellites fly on *Aqua* with simultaneous
overpasses, the temporal sampling is fixed and the comparison isolates random measurement
error.

**Headline results** (iterative-3σ, N ≈ 2.89 × 10⁶ triples):
σ_AMSR-E ≈ 0.37 °C, σ_MODIS ≈ 0.27 °C, σ_buoy ≈ 0.24 °C — reported as lower bounds
(satellites) / upper bound (buoy) because of the uncorrelated-error assumption.

**The genuinely L2-specific contribution** is a 3×3 MODIS-neighbourhood *cloud-edge index*
that monotonically predicts σ_MODIS at the single-matchup scale (≈ 0.29 °C clear-sky floor
→ ≈ 0.38 °C cloud-edge ceiling). The ceiling numerically matches the L3 σ_MODIS of
Gentemann et al. (2014), which is the only prior global AMSR-E–MODIS–buoy three-way study
and worked on L3 composites rather than L2 swaths.

- **Authors:** Arup Mazumder (lead) and Peter Cornillon
  (@uri.edu), Graduate School of Oceanography, URI.
- **Target journal:** MDPI *Remote Sensing* (uses the vendored `Definitions/mdpi.cls`).
- **GitHub:** `git@github.com:pcornillon/three-way_SST_error_analysis_manuscript.git` (branch `main`).

---

## Repository layout

```
three-way_SST_error_analysis_manuscript/
├── main.tex                 ← preamble, journal metadata, title/authors, \input{} of sections
├── README.md                ← build instructions + editing conventions (restructured layout notes)
├── CLAUDE.md STATUS.md DECISIONS.md   ← these scaffolding docs
├── Definitions/             ← vendored MDPI class/style + logos (do not edit)
├── figures/                 ← fig01–fig08 PDFs (see figure map below)
├── bib/refs.bib             ← single merged bibliography (~32 entries)
└── sections/                ← one .tex per section, \input{}-ed by main.tex
    ├── 00_abstract.tex      (supplies \abstract{} + \keyword{})
    ├── 01_introduction.tex
    ├── 02_contribution.tex  (five numbered contributions — the paper's spine)
    ├── 03_terminology.tex   (GUM: error / bias / uncertainty)
    ├── 04_background.tex     (MW + IR error budgets; Eqs. amsre_budget, modis_budget_*)
    ├── 05_datasets.tex       (AMSR-E, MODIS/MR2019/L2eqa, iQuam)
    ├── 06_methodology.tex    (matchups → filter cascade → 3-way → clip → BOOTSTRAP → correlated sim)
    ├── 07_results.tex        (global σ, wind, cloud-edge, spatial/Hovmöller, correlated-error)
    ├── 08_conclusion.tex
    ├── 09_backmatter.tex
    └── 10_acronyms.tex
```

Note: the analysis **code / Python pipeline and the matchup notebook live outside this
repo** (this repo is the manuscript only). Results quoted in the text (σ values, filter-
cascade counts, bin statistics) come from that external notebook. If a number needs to be
re-derived or a new figure produced, ask Peter where the current pipeline/notebook lives —
do not assume it is in this repository.

**Claude-driven diagnostic work** (independent cross-checks, MATLAB reproductions,
exploratory analyses) lives under `Claude_diagnostic_analyses/`, organised **one folder per
issue** being addressed — e.g. `Reproduce_manuscript_tables/` and
`skewed_AMSR-E_MODIS_differences/`. Each issue folder holds its own `Matlab/` scripts, `*.md`
notes, and output, keeping exploratory work separate from the manuscript source. See
`STATUS.md` (session log) and `DECISIONS.md` (D17) for what currently lives there.

**Generated `.mat` outputs do NOT live in the repo.** The diagnostic scripts read and write
their `.mat` caches/outputs in **`~/Dropbox/Data/MODIS_L2/three-way-analysis/`** (HOME-relative,
so it syncs across Peter's machines), and `Claude_diagnostic_analyses/**/*.mat` is
`.gitignore`d. Keep new diagnostic scripts on that convention: default any output `.mat` into
that folder (`fullfile(getenv('HOME'), 'Dropbox', 'Data', 'MODIS_L2', 'three-way-analysis')`),
not next to the script. (The `matchups_*.parquet` inputs remain in the sibling `matchups_v2/`
folder; the raw per-orbit `AQUA_RSS_orbit_*.mat` archive is the separate SMB share.)

### Section 6 (methodology) subsection map — memorize this

| Label                              | Subsection                          |
|------------------------------------|-------------------------------------|
| `sec:methodology_matchups`         | 6.1 Matchup construction            |
| `sec:methodology_filters`          | 6.2 Filter cascade                  |
| `sec:methodology_cloud`            |     3×3 cloud-edge screen           |
| `sec:methodology_coolskin`         |     Cool-skin correction            |
| `sec:methodology_dw`               |     Diurnal-warming exclusion       |
| `sec:methodology_3way`             | 6.3 Three-way error analysis        |
| `sec:methodology_iter_clip`        | 6.4 Iterative outlier rejection     |
| **`sec:methodology_bootstrap`**    | **6.5 Bootstrap confidence intervals** |
| `sec:methodology_correlated`       | 6.6 Correlated-error sensitivity sim |

**Section 6.5 (Bootstrap) is the current focus of discussion — see `STATUS.md`.**

### Figure map

| File | Content |
|------|---------|
| `fig01_residual_distribution.pdf` | AMSR-E−MODIS residual: histogram / log / Q-Q (kurtosis ≈ 17) |
| `fig02_iter_sigma_sweep.pdf`      | σ vs iterative clip threshold (stable 2.5–4.0) |
| `fig03_three_way_summary.pdf`     | σ bar chart, all/day/night, with bootstrap CI whiskers |
| `fig04_wind_speed.pdf`            | Sat−buoy bias vs wind speed (diurnal warming) |
| `fig05_cloud_proximity.pdf`       | σ vs 3×3 invalid-cell count (the L2 result) |
| `fig06_spatial_sigma.pdf`         | 2°×2° maps of σ per instrument |
| `fig07_hovmoller.pdf`             | Zonal-mean monthly σ Hovmöller + matchup count |
| `fig08_correlated_error_simulation.pdf` | Recovered σ vs r_AM (bias from correlated errors) |

---

## Building the PDF

From the repo root:

```
pdflatex main
bibtex   main
pdflatex main
pdflatex main
```

`main.pdf` is committed to the repo. Aux files (`*.aux`, `*.log`, `*.out`, `*.fls`,
`*.fdb_latexmk`, `*.synctex.gz`) are build artifacts — a `.gitignore` covers them.

---

## Working conventions

- **Edit one section file at a time**; each lives in `sections/NN_name.tex`.
- **Figures:** `\includegraphics{figures/<name>}` (paths already use `figures/`, not `fig/`).
  Drop new figures in `figures/`.
- **Bibliography:** append BibTeX entries to `bib/refs.bib`; loaded via `\bibliography{bib/refs}`.
- **Acronyms** use the `acronym` package; instrument shortcuts (`\amsre`, `\modis`, `\sst`,
  `\rss`, `\Ltwo`, `\Lthree`, …) are defined as macros in `main.tex`. Reuse them rather than
  typing raw text, so acronym expansion and formatting stay consistent.
- **Numbers** use `siunitx` `\num{}` (e.g. `\num{2892670}`) for thousands separators.
- The manuscript is a *restructured* copy of an original `paper/main.tex` (single-file); it
  is content-equivalent but split per section. Some superseded prose is left commented out
  (`%`) alongside the current wording — leave commented alternatives unless asked to prune.
- `\sout{}` / `soul` marks struck text; a few edits-in-progress are visible this way.

## Editing etiquette for this project

- This is a **manuscript**, not code. Precision of scientific claims matters more than
  anything else. Do not change a reported number, σ value, count, or threshold unless the
  user asks or provides the corrected value with a source — these trace back to an external
  analysis notebook, not to this repo.
- When suggesting text, **match the existing register**: formal, hedged where appropriate
  (the paper is careful to call satellite σ "lower bounds"), and consistent with the GUM
  terminology fixed in Section 3 (error / bias / uncertainty used strictly).
- Keep the five-contribution framing (Section 2) and the results-section ordering in sync —
  they deliberately mirror each other.
- Prefer the device bridge for reading/writing repo files on Peter's laptop; work on staged
  copies in the session workspace and commit finished files back.

## The Matchup Dataset

The results discussed in the manuscript are based on the buoy/AMSR-E/MODIS matchups, which are described in the manuscript. The matchups are in `~/Dropbox/Data/MODIS_L2/matchups_v2/matchups_yyyy.parquet`, where yyyy is the year from 2002 through 2011. The reason for providing these is that some of the issues to be addressed in the manuscript may result in further analysis of the data.

## Where Peter wants to take this next

Peter's stated next step is a critical discussion of **the bootstrap method in Section 6.5**
and whether it is the right way to quantify uncertainty on the σ estimates for AMSR-E,
MODIS, and in-situ. `STATUS.md` records the open questions already identified; treat that as
the live agenda.
