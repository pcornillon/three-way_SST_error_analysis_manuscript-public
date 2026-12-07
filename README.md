# `three-way_SST_error_analysis_manuscript`

**This is the public copy of a private working repository.** It holds everything in that
repository except the `LATEX/` folder, which contains the manuscript's sources and its
build, and `DOCS/journal_requirements/`, which holds a copy of the journal's template: MDPI's
terms for its LaTeX template do not allow it to be redistributed. The manuscript itself will
be available from the journal once published. Also left out are the lists of what was
redacted (`DOCS/public_release/`), since they quote it, the publisher's PDF of a cited paper, and one file of personal notes on the attribution. Everything else (the spine files,
`SESSIONS/`, `ISSUE_ANALYSES/` and the rest of `DOCS/`) is here, with some
personal remarks, internal network addresses and private links replaced by bracketed
placeholders such as `[redacted: personal]`. Nothing about the paper's ideas, processing or
writing has been removed.

The contents of this public copy are licensed under CC BY 4.0 (`LICENSE`).

A Level-2 three-way (triple-collocation) error analysis of sea surface temperature from
AMSR-E, MODIS and in-situ buoys, over the full AMSR-E record (July 2002 – October 2011).
The product is a manuscript for MDPI *Remote Sensing*: `LATEX/main.pdf`.

`CLAUDE.md` is the project context. `STATUS.md` says where things stand; `LOG.md` is the
quickest way to see what has been done.

## Layout

```
CLAUDE.md STATUS.md DECISIONS.md TASKS.md LOG.md   the spine files
README.md                    this file
LATEX/                       everything the manuscript builds from
ISSUE_ANALYSES/              diagnostic work — one folder per issue, plus flat Matlab/
DOCS/                        empty
SESSIONS/                    curated session logs, one P## entry per prompt
PRE_CONVERSION/              the pre-migration spine files, kept unmodified
resources/ *.prj             MATLAB project metadata — leave to MATLAB
```

The ALL-CAPS folders are the shared project spine and are present in every one of
Peter's Claude projects, empty or not. This layout dates from 2026-08-03; before that,
the manuscript sources sat at the repo root.

### `LATEX/`

```
LATEX/
├── main.tex                    ← preamble + journal metadata + \input{sections/*}
├── main.pdf                    ← committed build output
├── Definitions/                ← MDPI class, style, logo files (vendored)
├── figures/                    ← fig01–fig08
├── bib/
│   └── refs.bib                ← merged from paper/ref.bib + paper/ref_bias_paper.bib (32 entries, no duplicates)
└── sections/
    ├── 00_abstract.tex
    ├── 01_introduction.tex
    ├── 02_contribution.tex
    ├── 03_terminology.tex
    ├── 04_background.tex
    ├── 05_datasets.tex
    ├── 06_methodology.tex
    ├── 07_results.tex
    ├── 08_conclusion.tex
    ├── 09_backmatter.tex
    └── 10_acronyms.tex
```

Paths *inside* the LaTeX source are relative to `LATEX/` and were not rewritten when the
folder moved — only the directory you build from changed.

### `ISSUE_ANALYSES/`

One folder per investigation, holding that issue's notes and output figures:
`Reproduce_manuscript_tables/`, `skewed_AMSR-E_MODIS_differences/`,
`orbit_position_dependence/`, `geo_temporal_sigma_analysis/`.

**Every script lives flat in `ISSUE_ANALYSES/Matlab/`**, never inside an issue folder —
whether a script will be reused is not knowable when it is written. Each issue's
`README.md` opens with the functions that issue uses, and is the link back.

Generated `.mat` outputs do not live in the repo. They go to
`~/Dropbox/Data/MODIS_L2/three-way-analysis/`.

## Build

From `LATEX/`:

```
cd LATEX
pdflatex main
bibtex   main
pdflatex main
pdflatex main
```

`main.pdf` is committed and currently builds clean. Aux files are `.gitignore`d.
Regenerate before relying on any cross-reference.

## Overleaf

The Overleaf project `three-way_SST_error_manuscript` holds the contents of `LATEX/` only. It is
kept in step with this repository by `overleaf.sh`, through Overleaf's own git remote rather than
GitHub sync, which cannot handle the full repository:

```
./overleaf.sh pull    # bring Overleaf edits into LATEX/ and commit them
./overleaf.sh push    # send the committed LATEX/ to Overleaf
```

Edits made in Overleaf reach GitHub only after a `pull` and a `git push`.

## Editing conventions

- Edit one section file at a time; figure references inside use `figures/<name>`.
- Adding a figure: drop the file in `LATEX/figures/`, then
  `\includegraphics{figures/<name>}` from the relevant section.
- Adding a BibTeX entry: append to `LATEX/bib/refs.bib`. The bibliography is loaded as
  `\bibliography{bib/refs}` in `main.tex`.
- Adding a section: create `LATEX/sections/NN_<name>.tex` and add the matching
  `\input{sections/NN_<name>}` line in `main.tex`.
- Some superseded prose is left commented out (`%`) beside the current wording, and a
  few `\sout{}` fragments mark struck text. **Leave commented alternatives unless asked
  to prune them.**

## History

The manuscript is a restructured copy of an original single-file `paper/main.tex` —
content-equivalent, split per section. That restructure did the following:

- `fig/` → `figures/`, with all `\includegraphics{fig/...}` paths rewritten.
- `ref.bib` + `ref_bias_paper.bib` → `bib/refs.bib` (concatenated, duplicate check
  passed).
- Body content split out of `main.tex` into 11 files under `sections/`, leaving
  `main.tex` with only the preamble, journal metadata, title/author block and the
  `\input{}` statements.

No content or figure was deleted, and the original `paper/` folder is untouched.

The repo was later migrated onto the shared project spine (2026-07-31) and restructured
onto the spine folders (2026-08-03). The pre-migration spine files are in
`PRE_CONVERSION/`.
