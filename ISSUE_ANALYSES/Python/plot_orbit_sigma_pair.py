#!/usr/bin/env python3
"""Two-panel sd(MODIS-buoy) / sd(AMSR-E-buoy) map for Section 6.7 (Figure 3).

Task #20. A Python reimplementation of ISSUE_ANALYSES/Matlab/plot_orbit_sigma_pair.m.

SECONDARY IMPLEMENTATION. As of 2026-08-09 the MATLAB original is the one that produces
the committed Figure 3, and this script is the fallback (D31, D32). It was written when
``matlab -batch`` appeared to be unusable; the cause turned out to be PATH resolving to an
expired R2023a plus an architecture mismatch, and the working invocation is now
``arch -arm64 /Applications/MATLAB_R2025b.app/bin/matlab -batch "..."``.

It is kept because it is the only route to this figure if the MATLAB licence lapses
again, and because it is an independent check: run under the fixed invocation, the MATLAB
original returns exactly what this script returns -- MODIS-buoy range 0.221-0.531 pooled
0.363, AMSR-E-buoy range 0.260-0.783 pooled 0.446, 7 of 980 bins saturating in each panel.
Keep the two in step; if they ever disagree, the MATLAB one is authoritative.

It reads the same cached accumulator the MATLAB version does,
``matchups_filtered_orbitpos_all_allyr_c8_r64.mat``, which is v7.3 and therefore HDF5 and
therefore readable with h5py. No new computation and no new data: the per-bin standard
deviation is formed from the same running sums, with the same formula, as
MATLAB_ORBIT_POSITION_MAP's private ``std_map``.

    v = (sumsq - sum^2 / n) / (n - 1),   NaN where n < 2

WHAT THE FIGURE IS FOR. Section 6.7 introduces the geo-temporal stratification, and this
figure is the argument for stratifying at all: on a common colour scale sd(MODIS - buoy)
is close to featureless while sd(AMSR-E - buoy) is strongly structured, bright at high
latitude and over the lump right of nadir near 45 S that region R6 isolates. The
variability the stratification goes after is almost entirely AMSR-E's.

sd(A-M) is deliberately not shown. It is the constrained pair -- sigma_A^2 + sigma_M^2 is
identically Var(A-M) -- so putting it beside the other two invites comparing quantities
that are not independent.

AXES ARE ORBIT POSITION, NOT GEOGRAPHY. The horizontal axis is across-track scan position
and the vertical is position within the orbit, so every bin pools all longitudes and the
latitude labels are non-monotonic: each latitude is traversed twice, once ascending (day)
and once descending (night).

NOTE ON ARRAY ORIENTATION. h5py returns MATLAB arrays transposed, so a MATLAB
[nColBins x nRowBins] array arrives here as [nRowBins x nColBins]. That is the orientation
used throughout this file, and it is also the orientation the figure wants -- rows up the
page, columns across -- so no transpose is applied when plotting.

Usage:
    python3 plot_orbit_sigma_pair.py [--out FILE] [--clim LO HI]
"""

import argparse
import os

import h5py
import numpy as np
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from matplotlib.patches import Rectangle  # noqa: E402

DATA_DIR = os.path.expanduser("~/Dropbox/Data/MODIS_L2/three-way-analysis")
ACCUM = "matchups_filtered_orbitpos_all_allyr_c8_r64.mat"
REGIONS = "sigma_regions_c8_r64.mat"

PAIR_LABEL = {"AM": "AMSR-E − MODIS", "AB": "AMSR-E − buoy", "MB": "MODIS − buoy"}


def std_map(S, pair, min_count):
    """Per-bin standard deviation of a pairwise difference, from the running sums."""
    n = np.array(S["count"])
    s1 = np.array(S["sum" + pair])
    s2 = np.array(S["sumsq" + pair])
    with np.errstate(invalid="ignore", divide="ignore"):
        v = (s2 - s1**2 / np.maximum(n, 1)) / np.maximum(n - 1, 1)
    v[n < 2] = np.nan
    v[n < min_count] = np.nan
    return np.sqrt(np.maximum(v, 0))


# Both defaults below were chosen on statistical grounds rather than on how the figure
# looks, which matters because the figure exists to make a contrast and it would be easy
# to tune one into existence.
#
# MIN_COUNT = 300. The relative precision of a standard deviation estimated from n
# samples is about 1/sqrt(2n), so 300 gives 4.1 per cent per bin; 30 would give 13 per
# cent and leaves visibly noisy cells. It drops 980 of the 1142 occupied bins' worth of
# nothing -- the median occupied bin holds 2250 matchups.
#
# CLIM = [0.25, 0.70]. The 1st and 99th percentiles of the pooled two-panel distribution
# at that threshold are 0.261 and 0.674, so this range is essentially that interval
# rounded outward; it saturates 14 of 1960 bins, 0.7 per cent. The MATLAB Figure 3 used
# [0.3 0.7] with a per-panel percentile stretch, which is fine when each panel has its
# own scale but clips roughly a hundred genuinely low MODIS bins once the scale is
# shared -- and a shared scale is the whole point here.


def pooled_std(S, pair):
    n = np.array(S["count"]).sum()
    s1 = np.array(S["sum" + pair]).sum()
    s2 = np.array(S["sumsq" + pair]).sum()
    return float(np.sqrt(max((s2 - s1**2 / max(n, 1)) / max(n - 1, 1), 0)))


def read_regions(path):
    """Region masks and names. R is a MATLAB struct array, stored as object references."""
    out = []
    with h5py.File(path, "r") as h:
        R = h["R"]
        for k in range(R["name"].shape[0]):
            name = "".join(chr(c) for c in np.array(h[R["name"][k, 0]]).flatten())
            mask = np.array(h[R["mask"][k, 0]]).astype(bool)
            cols = np.array(h[R["cols"][k, 0]]).flatten()
            rows = np.array(h[R["rows"][k, 0]]).flatten()
            out.append({"name": name, "mask": mask, "cols": cols, "rows": rows})
    return out


def outline(ax, mask, **kw):
    """Boundary of a logical mask, drawn on cell edges. mask is [rows x cols]."""
    nr, nc = mask.shape
    xs, ys = [], []

    def seg(x0, y0, x1, y1):
        xs.extend([x0, x1, np.nan])
        ys.extend([y0, y1, np.nan])

    for j in range(nr):
        for i in range(nc):
            if not mask[j, i]:
                continue
            if i == 0 or not mask[j, i - 1]:
                seg(i - 0.5, j - 0.5, i - 0.5, j + 0.5)
            if i == nc - 1 or not mask[j, i + 1]:
                seg(i + 0.5, j - 0.5, i + 0.5, j + 0.5)
            if j == 0 or not mask[j - 1, i]:
                seg(i - 0.5, j - 0.5, i + 0.5, j - 0.5)
            if j == nr - 1 or not mask[j + 1, i]:
                seg(i - 0.5, j + 0.5, i + 0.5, j + 0.5)
    ax.plot(xs, ys, **kw)


def lat_str(x):
    if not np.isfinite(x):
        return ""
    return f"{abs(x):.0f}°{'N' if x >= 0 else 'S'}"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=None)
    ap.add_argument("--clim", nargs=2, type=float, default=[0.25, 0.70])
    ap.add_argument("--min-count", type=int, default=300)
    ap.add_argument("--pairs", nargs="+", default=["MB", "AB"])
    args = ap.parse_args()

    out = args.out or os.path.join(
        os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
        "orbit_position_dependence",
        "orbit_sigma_pair.pdf",
    )

    with h5py.File(os.path.join(DATA_DIR, ACCUM), "r") as h:
        S = h["S"]
        fields = {k: np.array(S[k]) for k in
                  ["count", "sumAB", "sumsqAB", "sumMB", "sumsqMB", "sumAM", "sumsqAM",
                   "nadirLat", "meanLat"]}
        meta = {k: np.array(S["meta"][k]).flatten() for k in
                ["colBin", "nColBins", "nRowBins", "nadirPix", "nMatchups"]}

    n_col = int(meta["nColBins"][0])
    n_row = int(meta["nRowBins"][0])
    col_bin = float(meta["colBin"][0])
    nadir_pix = float(meta["nadirPix"][0])
    n_match = int(meta["nMatchups"][0])

    maps = [std_map(fields, p, args.min_count) for p in args.pairs]
    nadir_lat = fields["nadirLat"].flatten()
    mean_lat = fields["meanLat"]

    lo, hi = sorted(args.clim)
    print(f"\n=== Orbit-position sigma pair ===")
    print(f"{ACCUM}  (N = {n_match}, {n_col}x{n_row} bins)")
    for p, F in zip(args.pairs, maps):
        v = F[np.isfinite(F)]
        sat = int((v < lo).sum() + (v > hi).sum())
        note = f"  <-- {sat} of {v.size} bins SATURATE" if sat else ""
        print(f"{PAIR_LABEL[p]:<16} range {v.min():.3f}-{v.max():.3f}  "
              f"pooled {pooled_std(fields, p):.3f}  colour [{lo:.2f} {hi:.2f}]{note}")

    regions = read_regions(os.path.join(DATA_DIR, REGIONS))

    occ = np.isfinite(std_map(fields, "AB", 1))
    c_occ = np.where(occ.any(axis=0))[0]
    r_occ = np.where(occ.any(axis=1))[0]

    fig, axes = plt.subplots(1, len(maps), figsize=(4.3 * len(maps), 7.6),
                             constrained_layout=True)
    axes = np.atleast_1d(axes)

    for k, (ax, p, F) in enumerate(zip(axes, args.pairs, maps)):
        ax.set_facecolor("0.85")
        im = ax.imshow(F, origin="lower", aspect="auto", cmap="jet", vmin=lo, vmax=hi,
                       interpolation="nearest")
        for R in regions:
            outline(ax, R["mask"] & occ, color="k", lw=0.9)
        if k == 0:
            for R in regions:
                ax.text(R["cols"].mean() - 1, R["rows"].mean() - 1, R["name"],
                        ha="center", va="center", fontsize=9, fontweight="bold")

        ax.axvline(nadir_pix / col_bin - 0.5, color="k", lw=1.2)
        ax.contour(mean_lat, levels=[0.0], colors="m", linewidths=1.4)

        ax.set_xlim(c_occ.min() - 0.5, c_occ.max() + 0.5)
        ax.set_ylim(r_occ.min() - 0.5, r_occ.max() + 0.5)
        xt = np.unique(np.linspace(0, n_col - 1, 5).round().astype(int))
        ax.set_xticks(xt)
        ax.set_xticklabels([f"{(i + 0.5) * col_bin - 0.5:.0f}" for i in xt])
        ax.set_xlabel("across-track pixel", fontsize=9)
        if k == 0:
            yt = np.unique(np.linspace(0, n_row - 1, 11).round().astype(int))
            ax.set_yticks(yt)
            ax.set_yticklabels([lat_str(nadir_lat[min(i, nadir_lat.size - 1)]) for i in yt])
            ax.set_ylabel("near-nadir latitude", fontsize=9)
        else:
            ax.set_yticklabels([])
        ax.tick_params(labelsize=8)
        ax.set_title(f"({'ab'[k]})  $\\sigma$({PAIR_LABEL[p]})", fontsize=11)

    cb = fig.colorbar(im, ax=axes.tolist(), location="right", shrink=0.75, pad=0.02)
    cb.set_label("difference standard deviation  [$^\\circ$C]", fontsize=9)
    cb.ax.tick_params(labelsize=8)

    fig.suptitle("Pairwise difference $\\sigma$ by orbit position, "
                 "with the six strata outlined\n"
                 "one colour scale for both panels; black = nadir, magenta = Equator\n"
                 "orbit position, not geography — each bin pools all longitudes",
                 fontsize=10)

    os.makedirs(os.path.dirname(out), exist_ok=True)
    fig.savefig(out, bbox_inches="tight")
    print(f"  wrote {out}\n")


if __name__ == "__main__":
    main()
