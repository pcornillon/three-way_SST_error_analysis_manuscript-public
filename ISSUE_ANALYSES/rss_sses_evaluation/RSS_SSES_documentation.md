# What RSS says its AMSR-E SSES fields are

**For the RSS AMSR-E v7 L2P files used here**
(`*-amsre-remss-l2p-l2b_v07_rNNNNN.dat-v01.nc`, created 2012-02-27, GHRSST GDS v1.0 rev 1.6).
Compiled 2026-11-08 (session `63a191d1`, `satdat1`).

## The fields, as the files describe them

Read with `ncinfo` from `/Volumes/AMSR-E_L2-v7/2005/20050101-amsre-remss-l2p-l2b_v07_r14167.dat-v01.nc`:

| variable | `long_name` | units | storage |
|---|---|---|---|
| `SSES_bias_error` | "SSES bias error" | kelvin | byte, scale 0.01, offset 0, fill −128 |
| `SSES_standard_deviation_error` | "SSES standard deviation" | kelvin | byte, scale 0.01, offset 0.75, fill −128 |
| `proximity_confidence` | "proximity confidence" | — | 1 = Bad, 2 = Suspected Bad, 3 = Unprocessed, 4 = Good |

So the stored s.d. ranges from −0.52 to 2.02 K, in steps of 0.01 K. The one pointer the
file gives to documentation is the global attribute `references: MW SSES Report version 2.0`.
There is no `comment` attribute on either SSES variable.

**The "MW SSES Report version 2.0" was not found.** zenodo, ghrsst.org, remss.com,
PO.DAAC/CMR, the NCEI GDS1 archive and the Wayback Machine were all searched. The summary
below therefore rests on three documents that come near it. None of them is the document the
files cite.

## Sources read

- **A.** GHRSST Data Specification (GDS) v1.0 **rev 1.5**, Donlon et al., 2005 (rev 1.6, which
  the files cite, could not be retrieved). Read via Wayback:
  <https://web.archive.org/web/20160909095625id_/http://ghrsst-pp.metoffice.com/pages/documents/DocumentFiles/GDS-v1.0-rev1.5.doc>
  — WP-ID3.2 and Appendix A1.2.3.3–4.
- **B.** C. Gentemann, "MW SST L2P DATA", Proceedings of the 10th GHRSST Science Team
  Meeting, 2009, pp. 37–39. <https://zenodo.org/records/4700687>
- **C.** Mears, Brewer & Gentemann, "Microwave SST Single Sensor Error Statistics", poster,
  GHRSST-XVIII, June 2017. <https://zenodo.org/records/5163670>. It describes a **newer** SSES
  scheme, introduced after the 2012 files, and is quoted here only for contrast.

Every quote below was checked against text extracted from these documents.

## What the SSES are meant to be

**A statistic of satellite minus in situ, not an error of the satellite alone.** GDS defines
SSES generically as "the mean bias and sd. (Satellite minus in situ) for each
proximity_confidence value" (A). For RSS's microwave SSTs, B says "Errors are determined in a
NRT sense by using collocations with buoys from the GTS network to calculate a 'global' daily
mean bias and standard deviation (STD)."

**The reference data and the collocation window.** A says RSS's near-real-time bias corrections
use in situ data from the GODAE Monterey server: "ship engine room intake, fixed buoy, drifting
buoy, ship hull sensors, and CMAN stations". A collocation is made only for a satellite
observation "within 25 km and 6 hours", and collocations within 200 km of land are excluded (A).

**A daily global value, adjusted by static lookup tables.** B says the daily values "are then
adjusted using static lookup tables based on a priori knowledge of other error sources",
derived from comparisons with moored buoys and interpolated satellite SSTs. Its example figure
shows AMSR-E minus Reynolds as a function of SST and wind speed. A, which is a plan written
before the product existed, names the planned predictors: "geolocation, local time, proximity
to error sources, SST, and wind speed". None of the three sources mentions water vapour, rain or
time since launch as a predictor.

**How the s.d. is built (A).** "The sd. at each pixel is equal to whichever is larger, the
daily NRT buoy sd. or the sd. calculated as a function of scene". The scene term is a root-sum-
square of the sensor NEΔT, emissivity uncertainty, side-lobe contamination and spatial
resolution. A also says the s.d. at microwave resolution minus that at 10 km should be included
as part of the error, i.e. a representativeness term is added, not removed. B says "Individual
retrieval errors are calculated, assuming that errors are independent and additive in a
root-sum-squared sense."

**Nominal ranges (A, Appendix A1.2.3).** Bias "ranging from -1 to 1 K, precision 0.01 K"; s.d.
from "0 to 1.5 K".

## What is *not* said

- **Whether buoy error is removed from the s.d.** Neither A nor B says it is. A raw daily
  satellite-minus-buoy s.d. contains buoy error and collocation mismatch by construction. Only
  the newer scheme (C) says that "the standard deviation is also adjusted for buoy errors by
  subtracting the estimated buoy standard deviation (0.22 C) in quadrature". The 2012 files
  predate it. *Inference, not stated:* the v7 s.d. includes buoy and collocation error.
- **Whether a user should subtract the bias.** Satellite minus in situ implies that the
  corrected SST is SST − bias, but no source says so for these files. *Inference.*
- **Time dependence.** C says its new estimates "no longer depend on time", which implies the
  older ones did, through the daily NRT term. *Inference.*
- **Validation.** No published validation of the per-pixel RSS SSES was found. Gentemann et al.
  (2014, JGR, doi:10.1002/2013JC009716), the three-way AMSR-E/MODIS/in situ study on v7, does
  not mention SSES.

## What it implies for comparing with the three-way `σ_AMSR-E`

*All inference.* The three-way method removes the buoy's error and estimates AMSR-E's random
error alone. The v7 SSES s.d. is (i) satellite minus buoy, (ii) the larger of a daily global
buoy-comparison s.d. and a modelled scene error, and (iii) inflated by a resolution term. On
all three counts it should exceed the three-way `σ_AMSR-E`. If it includes the buoy error, the
fair comparison is with `sqrt(σ_AMSR-E^2 + σ_buoy^2)` plus a collocation term, not with
`σ_AMSR-E`. Because the daily term is global, the SSES s.d. may also track the day more than the
pixel, which would show as year-to-year swings and weak spatial correlation with `σ_AMSR-E`.
