# `footprint_rotation_angle`

**Functions used:** `ISSUE_ANALYSES/Matlab/rotation_angle_vs_latitude.m`.

**Question.** §3.2 says the angle by which the AMSR-E footprint is rotated before convolution
(AMSR-E minus MODIS scan-line normal, `MODIS_L2` `build_angles_and_kernels.m`) depends
essentially only on distance from nadir, so one near-equatorial fit serves all orbits. Peter's
argument: both instruments scan in fixed directions relative to the satellite. Is it so?

**Design.** One orbit, `AQUA_MODIS_orbit_016365_20050601T004316_L2_SST-URI_24-2.nc4`. Normals as in
`build_angles_and_kernels.m`; each L2eqa MODIS cell paired with its nearest AMSR-E sample (not the
same-index AMSR-E scan line, as that code does); circular mean by MODIS along-scan index in bands
of |nadir latitude|: 0–15 (the reference, as in the fit), 25–35, 45–55, 60–70.

**Result** (2026-10-22, R2025b, `cornillon-laptop`; log `run_2026-10-22_1912.txt`).

| band | scan lines | angle range (°) | max diff from 0–15 (°) | rms diff (°) |
|---|---:|---|---:|---:|
| 25–35 | 451 | −75.06 to 75.90 | 0.71 | 0.13 |
| 45–55 | 458 | −75.40 to 76.40 | 2.19 | 0.28 |
| 60–70 | 478 | −77.18 to 77.93 | 5.21 | 0.61 |

Across the interior of the swath (along-scan indices 44–194) the differences are at most
0.37° and have the same pattern in every band, i.e. they are not a latitude trend. The large
maxima are in the outermost few cells, where the angle is steepest (≈ ±75°) and the higher
bands reach slightly further.

**Reading.** Peter is right to within a few tenths of a degree over most of the swath; the
"essentially" in §3.2 covers the edge cells. Whether the edge differences are geometric or an
artefact of the nearest-sample pairing where samples are sparse is not checked. One orbit only.

## Where the edge differences are (P20, same run with pairing distance and AMSR-E index)

The differences above 0.4° are confined to MODIS along-scan indices 36–38 and 196–198. Those
cells are **inside** the AMSR-E swath: they pair with AMSR-E samples 1–7 and 236–243 (the last
few of each 243-sample scan) at 2–4 km, mostly. L2eqa cells beyond the AMSR-E edge are already
excluded (no sample within 15 km) or pair at 7–12 km (indices 34–35, 199–200), and agree.
Two things combine at the scan ends:

- the AMSR-E normal there comes from a one-sided tangent (the ±2-sample window is clipped), and
  the equatorial profile itself is non-monotonic at indices 36–38 (−71.97, −75.12, −73.60°),
  i.e. noisy;
- which MODIS index meets the scan end shifts by about one cell between latitudes (index 36
  pairs with AMSR-E sample 6 at the equator but sample 1 at 60–70°), so the same index samples
  different parts of the noisy end.

So it is most likely an artefact of estimating normals at the AMSR-E scan ends, not a latitude
dependence of the angle. The 9th-order fit used for the kernels smooths over it. Three cells
each side, out of ≈ 165 with AMSR-E coverage.
