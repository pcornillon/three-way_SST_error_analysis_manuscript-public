#!/usr/bin/env python3
"""Histograms of the 24 region x season three-way sigma triples (Task #12).

Reads the section-2 table of
ISSUE_ANALYSES/geo_temporal_sigma_analysis/RESULTS_region_season_sigma.md
and plots the distribution of sigma_AMSR-E, sigma_MODIS and sigma_buoy over the
24 strata (6 orbit-position regions x 4 seasons).  Shape only -- N = 24 per panel.

Two figures are written: one unweighted (each stratum counts once) and one weighted
by the stratum's matchup count, which is what a randomly drawn matchup would see.

Usage:  python3 plot_region_season_sigma_histograms.py
Writes: ISSUE_ANALYSES/geo_temporal_sigma_analysis/sigma_region_season_histograms.png
        ISSUE_ANALYSES/geo_temporal_sigma_analysis/sigma_region_season_histograms_weighted.png
"""

import re
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).resolve().parent
ISSUE = HERE.parent / "geo_temporal_sigma_analysis"
SRC = ISSUE / "RESULTS_region_season_sigma.md"
OUT = ISSUE / "sigma_region_season_histograms.png"
OUT_W = ISSUE / "sigma_region_season_histograms_weighted.png"

ROW = re.compile(r"^\|\s*(R[1-6])\s*\|\s*(DJF|MAM|JJA|SON)\s*\|")


def read_table(path):
    """Pull (region, season, N, sigma_A, sigma_M, sigma_B) out of the section-2 table."""
    rows = []
    for line in path.read_text().splitlines():
        if not ROW.match(line):
            continue
        f = [c.strip().replace("*", "") for c in line.strip().strip("|").split("|")]
        rows.append((f[0], f[1], int(f[2].replace(",", "")),
                     float(f[6]), float(f[7]), float(f[8])))
    return rows


def wmedian(v, w):
    """Weighted median of v with weights w."""
    o = np.argsort(v)
    v, w = v[o], w[o]
    return v[np.searchsorted(np.cumsum(w) / w.sum(), 0.5)]


def make_figure(sig, weights, out, ylabel, subtitle):
    """Three stacked histograms on common bins; weights=None gives the raw counts."""
    bins = np.arange(0.10, 0.675, 0.025)   # common bins: panels are comparable

    fig, axes = plt.subplots(3, 1, figsize=(7.0, 7.5), sharex=True)
    for ax, (label, v) in zip(axes, sig.items()):
        ax.hist(v, bins=bins, weights=weights,
                color="0.55", edgecolor="black", linewidth=0.6)
        ax.set_ylabel(ylabel)
        med = np.median(v) if weights is None else wmedian(v, weights)
        ax.set_title(
            f"{label}   n = {v.size} strata,  range {v.min():.3f}-{v.max():.3f} "
            f"$^\\circ$C,  median {med:.3f} $^\\circ$C",
            fontsize=10,
        )
        ax.grid(axis="y", linewidth=0.4, alpha=0.5)
        ax.set_axisbelow(True)

    axes[-1].set_xlabel(r"random-error standard deviation $\sigma$ ($^\circ$C)")
    fig.suptitle(
        f"{subtitle}\nsource: RESULTS_region_season_sigma.md §2; "
        "matchups_filtered.parquet, N = 2,892,670",
        fontsize=11,
    )
    fig.tight_layout(rect=[0, 0, 1, 0.92])
    fig.savefig(out, dpi=150)
    print(f"wrote {out}")


def main():
    rows = read_table(SRC)
    if len(rows) != 24:
        raise SystemExit(f"expected 24 table rows, parsed {len(rows)}")
    n = np.array([r[2] for r in rows], dtype=float)
    sig = {
        r"$\sigma_{\mathrm{AMSR-E}}$": np.array([r[3] for r in rows]),
        r"$\sigma_{\mathrm{MODIS}}$": np.array([r[4] for r in rows]),
        r"$\sigma_{\mathrm{buoy}}$": np.array([r[5] for r in rows]),
    }
    if abs(n.sum() - 2_892_670) > 0.5:
        raise SystemExit(f"stratum N sums to {n.sum():.0f}, expected 2,892,670")

    make_figure(
        sig, None, OUT, "count (of 24 strata)",
        "Distribution of three-way $\\sigma$ over 24 strata "
        "(6 orbit-position regions $\\times$ 4 seasons)\nunweighted — each stratum counts once",
    )
    make_figure(
        sig, n / 1e6, OUT_W, "matchups (millions)",
        "Distribution of three-way $\\sigma$ over 24 strata "
        "(6 orbit-position regions $\\times$ 4 seasons)\n"
        "weighted by the stratum's matchup count",
    )


if __name__ == "__main__":
    main()
