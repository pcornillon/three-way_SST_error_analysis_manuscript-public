# skewed_AMSR-E_MODIS_differences

The heavy-tailed AMSR-E − MODIS residual (kurtosis ≈ 17, Fig. 1). This issue pulls the
surrounding SST fields for individual outliers out of the L2eqa orbit archive so the
physical cause of each — unresolved cloud, RFI, rain, representativeness — can be
looked at directly. Supports the §7.1 case studies.

## Functions this issue uses

All scripts live flat in `../Matlab/` (D22), not in this folder.

| Function | What it does |
|----------|--------------|
| `extract_skewed_cutouts.m` | 65×65 AMSR-E and convolved-MODIS cutouts around >3σ A−M matchups: 50 from the positive tail, 50 from the negative |
| `extract_highvar_cutouts.m` | the control case — matchups where A and M *agree* (\|A − M_cs − μ\| < 0.1σ) but the convolved MODIS field is locally variable (33×33 σ > 0.5 °C). Same scene complexity, small difference |
| `clip_tail_cloud_fraction.m` | matchups kept vs removed by the iterative 3σ clip: PDFs of the invalid 1 km fraction of the 3×3 neighbourhood and of the centre cell (`LOG.md` P887) |

Both read the pre-clip table, so `build_preclip_matchups.m` (see
`../Reproduce_manuscript_tables/README.md`) is upstream of them.

## Notes in this folder

- `Analysis_of_Skewed_Differences.md` — the case-study write-up.
- `sigma_of_sigma_June 14.md` — the σ-of-σ note.

`extract_highvar_cutouts` is also where the orbit-position dependence was first
noticed; that line of work continued in `../orbit_position_dependence/`.

## Conventions

- **Generated `.mat` outputs do not live in the repo** — they go to
  `~/Dropbox/Data/MODIS_L2/three-way-analysis/`, and `ISSUE_ANALYSES/**/*.mat` is
  `.gitignore`d.
- **Claude runs MATLAB directly** (`CLAUDE.md`, D31): `arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "..."`. The plain `matlab` on `PATH` is an expired R2023a and R2025b needs the arm64 prefix; both parts are load-bearing. Long or interactive jobs are still Peter's. The RSS orbit
  archive is an SMB share that drops when idle — remount if lookups start failing.
- **Session records are in the repo-root `SESSIONS/`**, not here.

## Is the clipped tail cloud? (2026-11-12, `LOG.md` P887)

Peter's guess: most of the heavy tail removed by the clip is cloud contamination. Run
`run_2026-11-12_clip_tail_cloud_fraction.txt`, generation `pcmask1c`; figure
`figures/clip_tail_cloud_fraction.pdf`. All 502,719 pre-clip matchups have nine valid L2eqa
cells, so the cloud measure is the invalid fraction of the 1 km pixels behind them.

- Kept 495,187, removed 7,532 (1.50 %).
- Invalid fraction of the 3×3, mean / median: kept 0.382 / 0.377, removed 0.434 / 0.445.
  Centre cell: kept 0.346 / 0.247, removed 0.399 / 0.343.
- The share removed is 1.2–1.6 % in each of the nine lowest bins of the 3×3 invalid
  fraction and 2.82 % in the highest (0.769–0.988). The PDFs coincide below about 0.8.
- Reading: only the excess in the cloudiest bin, about (2.82 − 1.35) % × 50,302 ≈ 740 of
  the 7,532, is tied to cloud the mask flags. Cloud the mask misses is invisible to this
  measure, so the test cannot rule it out as the cause of the rest.
