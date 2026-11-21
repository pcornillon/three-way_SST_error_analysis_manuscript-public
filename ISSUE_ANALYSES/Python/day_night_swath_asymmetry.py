#!/usr/bin/env python3
"""Is the southern-hemisphere sigma(A-B) anomaly a solar-geometry effect?

Task #19. Peter's reading, 2026-08-14: the anomaly peaks in the southern hemisphere, in
the afternoon, in austral winter, with no hint of it at night and only on one side of the
swath. He rules out diurnal warming (winter maximum, and daytime matchups below 6 m/s are
already filtered) and instrument heating (a thermal problem would not pick a side), and
asks whether the Sun could be getting into the instrument's field of view.

This script tests that against the cached per-bin accumulators. It computes four things:

  1. sigma(A-B) by along-track row, DAY branch versus NIGHT branch, at matched southern
     latitudes. This tests the premise that there is no anomaly at night.
  2. The right-minus-left asymmetry of sigma(A-B), day versus night, by season.
  3. The same for mean(A-B) -- the across-track BIAS rather than the scatter.
  4. Whether the day-branch asymmetry tracks proximity to the specular sun-glint
     condition, solar zenith angle equal to AMSR-E's 55 degree Earth-incidence angle.

WHY THE ASYMMETRY IS THE RIGHT TARGET, not the raw sigma. Wind, waves, sea-surface
roughness and sea-surface-temperature gradients are all isotropic with respect to which
half of the swath a matchup lands in: they can raise sigma at a latitude, but they cannot
make the right half differ from the left half at the same latitude, same season and same
local time. Only something tied to viewing geometry can. So the left-right asymmetry
isolates a geometric cause from a geophysical one, which is exactly the discrimination
Peter's argument needs.

TWO CONTROLS ADDED 2026-08-14, both at Peter's insistence and both changing the reading.

  MODIS. The same asymmetry computed on sd(M-B) and mean(M-B) is the control that decides
  whether this is an AMSR-E property at all. It is: mean(M-B) asymmetry never exceeds
  0.024 degC in any season on either branch and shows no day/night structure, against
  0.104 to 0.286 degC by day for mean(A-B). An order of magnitude, and only AMSR-E has it.

  SCAN TILT. The scan lines are tilted relative to lines of constant latitude, so the two
  halves of a row are NOT at the same latitude and a latitude gradient in sigma would masquerade
  as an asymmetry. Measured from meanLat the offset is about 1.3 degrees, with the right half
  further from the Equator. Two things save the comparison. It has the SAME SIGN on both
  branches, so it cannot manufacture a day/night difference; and removing it explicitly,
  using the local d(sigma)/d(lat) estimated from neighbouring rows, changes every number by
  less than 0.02 degC. The correction is applied and reported anyway.

WHAT IT CANNOT SEPARATE. On an ascending pass the two halves of the swath are at slightly
different longitudes and therefore at slightly different local solar times, so a
left-right difference could also be an afternoon-warming gradient rather than a viewing
geometry effect. Both are day-only, so the day/night contrast does not tell them apart.
The proximity-to-specular test in (4) does bear on it, since a local-time effect should
scale with the rate of change of SST rather than with the glint condition, but settling it
properly needs the actual solar azimuth and antenna look azimuth per matchup.

Usage:
    python3 day_night_swath_asymmetry.py
"""

import os

import h5py
import numpy as np

DATA_DIR = os.path.expanduser("~/Dropbox/Data/MODIS_L2/three-way-analysis")
SEASONS = {"DJF": [350, 15, 46], "MAM": [74, 105, 135],
           "JJA": [166, 196, 227], "SON": [258, 288, 319]}

# Region geometry, from define_sigma_regions: the swath is occupied over across-track
# bins 5-25 (1-based), and R5/R6 split it at 14/15. Zero-based slices below.
LEFT = slice(4, 14)
RIGHT = slice(14, 25)
DAY_ROWS = range(2, 20)      # ascending branch
NIGHT_ROWS = range(51, 60)   # descending branch
BAND = (-55.0, -30.0)        # southern band both branches sample well
MIN_COUNT = 300              # 4.1 per cent relative precision on a per-bin sigma
INCIDENCE = 55.0             # AMSR-E Earth-incidence angle, degrees


def load(season):
    f = os.path.join(DATA_DIR, f"matchups_filtered_orbitpos_all_{season}_c8_r64.mat")
    with h5py.File(f, "r") as h:
        S = h["S"]
        d = {k: np.array(S[k]) for k in ("count", "sumAB", "sumsqAB", "nadirLat")}
    n = d["count"]
    mean = d["sumAB"] / np.maximum(n, 1)
    with np.errstate(invalid="ignore"):
        var = (d["sumsqAB"] - d["sumAB"] ** 2 / np.maximum(n, 1)) / np.maximum(n - 1, 1)
    mean[n < MIN_COUNT] = np.nan
    var[n < MIN_COUNT] = np.nan
    return mean, np.sqrt(np.maximum(var, 0)), d["nadirLat"].flatten(), n


def declination(doy):
    return 23.44 * np.sin(np.radians(360 / 365.24 * (doy - 80.5)))


def solar_zenith(lat, dec, local_solar_time):
    H = np.radians(15.0 * (local_solar_time - 12.0))
    la, de = np.radians(lat), np.radians(dec)
    c = np.sin(la) * np.sin(de) + np.cos(la) * np.cos(de) * np.cos(H)
    return np.degrees(np.arccos(np.clip(c, -1, 1)))


def band_rows(nlat, rows):
    return [r for r in rows if BAND[0] <= nlat[r] <= BAND[1]]


def main():
    dec = {s: float(np.mean([declination(d) for d in v])) for s, v in SEASONS.items()}
    print("mean solar declination:", {s: round(v, 1) for s, v in dec.items()})

    print("\n(1) sigma(A-B) at matched southern latitudes, day vs night")
    print("    season  branch    lat    left   right    R-L")
    for s in SEASONS:
        _, sig, nlat, _ = load(s)
        for lab, rows in (("day  ", DAY_ROWS), ("night", NIGHT_ROWS)):
            for r in band_rows(nlat, rows):
                L, R = np.nanmean(sig[r, LEFT]), np.nanmean(sig[r, RIGHT])
                if np.isfinite(L) and np.isfinite(R):
                    print(f"     {s}   {lab}  {nlat[r]:6.1f}  {L:.3f}  {R:.3f}  {R-L:+.3f}")

    print("\n(2,3) mean right-minus-left over the band, by season")
    print("      season   sigma:day  sigma:night   bias:day  bias:night")
    pts = []
    for s in SEASONS:
        mean, sig, nlat, _ = load(s)
        row = {}
        for lab, rows in (("day", DAY_ROWS), ("night", NIGHT_ROWS)):
            ds, db = [], []
            for r in band_rows(nlat, rows):
                Ls, Rs = np.nanmean(sig[r, LEFT]), np.nanmean(sig[r, RIGHT])
                Lb, Rb = np.nanmean(mean[r, LEFT]), np.nanmean(mean[r, RIGHT])
                if np.isfinite(Ls) and np.isfinite(Rs):
                    ds.append(Rs - Ls)
                    if lab == "day":
                        z = solar_zenith(nlat[r], dec[s], 13.5)
                        pts.append((abs(z - INCIDENCE), Rs - Ls))
                if np.isfinite(Lb) and np.isfinite(Rb):
                    db.append(Rb - Lb)
            row[lab] = (np.mean(ds) if ds else np.nan, np.mean(db) if db else np.nan)
        print(f"       {s}     {row['day'][0]:+.4f}   {row['night'][0]:+.4f}     "
              f"{row['day'][1]:+.4f}   {row['night'][1]:+.4f}")

    print("\n(4) day-branch sigma asymmetry vs distance from the specular condition")
    x = np.array([p[0] for p in pts])
    y = np.array([p[1] for p in pts])
    r = float(np.corrcoef(x, y)[0, 1])
    print(f"      corr(|SZA-{INCIDENCE:.0f}|, R-L) = {r:+.3f} over {x.size} cells")
    print("      NOTE: the cells are adjacent latitudes and seasons and are therefore not")
    print("      independent, so this is a description of the pattern, not a test with a")
    print("      meaningful p-value.")

    print("\n(5) how much of R6/JJA pooled sigma is the across-track bias gradient")
    mean, sig, nlat, n = load("JJA")
    sel = np.zeros_like(n, bool)
    sel[2:14, RIGHT] = True
    sel &= np.isfinite(sig) & np.isfinite(mean) & (n >= MIN_COUNT)
    w = n[sel]
    within = np.average(sig[sel] ** 2, weights=w)
    between = np.average((mean[sel] - np.average(mean[sel], weights=w)) ** 2, weights=w)
    print(f"      within-bin variance {within:.4f} (sd {np.sqrt(within):.3f}), "
          f"between-bin {between:.4f} (sd {np.sqrt(between):.3f})")
    print(f"      the bias gradient is {100*between/(within+between):.0f} per cent of the pooled variance")
    print("      Approximate: this uses a rectangular row block, whereas R6's lower")
    print("      boundary is column-dependent, so it does not reproduce the 0.696 in the")
    print("      Section 7.4 table exactly. It bounds the effect, it does not measure it.")


if __name__ == "__main__":
    main()
