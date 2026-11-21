# Matchup rebuild — the natural-neighbour parquet

**What the D56 rebuild reads, what it writes, how it is built, and what was
deliberately left undone.**

Source: `matchups_v2/matchups_<yyyy>.parquet` (yyyy = 2002…2011), on the
`MODIS_L2_Orbits` share.
Output: `PCC-matchups_natural/matchups_<yyyy>.parquet`, same share.
Code: `MODIS_L2/ISSUE_ANALYSES/Matlab/build_natural_matchups.m` and
`run_build_natural_matchups.m`.

All matchup and orbit times are UTC. Row and column indices stored in the parquet
are **0-based**; every MATLAB index in this document is 1-based, so the two differ
by one wherever they meet.

---

## 1. The old table — 30 variables

Measured from `matchups_2003.parquet`, 4,037,739 rows. The value column gives the
observed range over that year, or the element count for the one cell column.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 26%;">
<col style="width: 12%;">
<col style="width: 20%;">
<col style="width: 42%;">
</colgroup>
<thead>
<tr>
<th align="left">Variable</th>
<th align="left">Type</th>
<th align="left">Observed</th>
<th align="left">What it is</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_lat</code></td>
<td>double</td>
<td>−78.2 … 81.8</td>
<td>in-situ platform latitude, degrees north</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_lon</code></td>
<td>double</td>
<td>−180 … 180</td>
<td>in-situ platform longitude, degrees east</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_sst</code></td>
<td>double</td>
<td>−3 … 36.8</td>
<td>in-situ SST, °C — the <em>B</em> of the three-way analysis</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_time_unix</code></td>
<td>double</td>
<td>1.041e9 … 1.073e9</td>
<td>in-situ observation time, seconds since 1970-01-01 UTC</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_datetime</code></td>
<td>datetime</td>
<td>—</td>
<td>the same instant as a datetime</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_platform_type</code></td>
<td>int64</td>
<td>1 … 5</td>
<td>iQuam platform class; drifters and tropical moorings are the ones kept downstream</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">buoy_wind_speed</code></td>
<td>double</td>
<td>−1 … 101</td>
<td>in-situ wind speed, m/s; −1 and 101 are sentinels, not measurements</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lat</code></td>
<td>double</td>
<td>−78.21 … 81.84</td>
<td>latitude of the matched L2eqa cell centre</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lon</code></td>
<td>double</td>
<td>−194.8 … 180</td>
<td>longitude of that cell centre. <strong>Not wrapped into [−180, 180)</strong> — values below −180 occur and any distance calculation has to wrap</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_time_unix</code></td>
<td>double</td>
<td>1.041e9 … 1.073e9</td>
<td>satellite observation time, seconds since 1970-01-01 UTC</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_datetime</code></td>
<td>datetime</td>
<td>—</td>
<td>the same instant as a datetime</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">native_amsre_sst</code></td>
<td>double</td>
<td>−2 … 34</td>
<td>AMSR-E SST on its own 243×3956 grid, °C — verified to equal <code style="background:transparent; padding:0; border:none; border-radius:0;">AMSR_E_SST(native_col+1, native_row+1)</code> exactly</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_amsre_sst</code></td>
<td>double</td>
<td>−2 … 34</td>
<td><strong>REMOVED in the new table.</strong> AMSR-E SST on the L2eqa grid, taken from <code style="background:transparent; padding:0; border:none; border-radius:0;">amsreSST_on_modis</code> in the RSS <code style="background:transparent; padding:0; border:none; border-radius:0;">.mat</code>, which is a <em>nearest-neighbour</em> regridding (D56)</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_sst</code></td>
<td>double</td>
<td>−1.755 … 35.25</td>
<td>MODIS SST on the L2eqa grid, °C — the centre of <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_3x3</code></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_3x3</code></td>
<td>cell, 9</td>
<td>—</td>
<td>3×3 neighbourhood of <code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqa_MODIS_SST</code> about the matched cell. Column-major, <strong>across-track index varying fastest</strong>; element 5 is the centre. Verified reproducible by direct indexing, 768 of 768 interior matchups, max|diff| 0</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_conv_modis_sst</code></td>
<td>double</td>
<td>−1.54 … 34.85</td>
<td>MODIS SST convolved with the AMSR-E footprint, on the L2eqa grid — the <em>M</em> of the analysis</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_amsre_wind_speed</code></td>
<td>double</td>
<td>0 … 40.6</td>
<td>AMSR-E wind speed on the L2eqa grid, m/s. Comes from the <code style="background:transparent; padding:0; border:none; border-radius:0;">.nc4</code>, not the <code style="background:transparent; padding:0; border:none; border-radius:0;">.mat</code>, so D56 does not disturb it</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_num</code></td>
<td>double</td>
<td>0 … 110</td>
<td>count of 1 km MODIS pixels contributing to the L2eqa cell</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">distance_km</code></td>
<td>double</td>
<td>0 … 25</td>
<td>buoy to L2eqa cell centre, km. <strong>Hard cap at 25 km</strong>; median 4.04, p99.9 23.8</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">time_diff_hours</code></td>
<td>double</td>
<td>0 … 3</td>
<td>|buoy time − satellite time|, hours; capped at 3</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">native_row</code></td>
<td>int64</td>
<td>−1 … 3842</td>
<td>0-based along-track index into the <strong>AMSR-E</strong> 243×3956 grid; −1 means no AMSR-E pixel</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">native_col</code></td>
<td>int64</td>
<td>−1 … 242</td>
<td>0-based across-track index into the same AMSR-E grid. <strong>Neither of these indexes the 1354×40271 MODIS swath</strong></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_row</code></td>
<td>int64</td>
<td>0 … 4024</td>
<td>0-based along-track index into the L2eqa 232×4027 grid</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_col</code></td>
<td>int64</td>
<td>0 … 231</td>
<td>0-based across-track index into the same L2eqa grid</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_local_hour</code></td>
<td>double</td>
<td>0 … 24</td>
<td>local solar hour at the cell; the distribution is bimodal with an empty gap</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">is_day</code></td>
<td>logical</td>
<td>—</td>
<td>local hour in [6, 18)</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">year</code></td>
<td>int64</td>
<td>2003 … 2004</td>
<td>calendar year of the matchup. <strong>A year file spills into the next year</strong> — orbits that begin on 31 December carry rows dated 1 January</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">month</code></td>
<td>int64</td>
<td>1 … 12</td>
<td>calendar month</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">orbit_number</code></td>
<td>int64</td>
<td>3521 … 8835</td>
<td>URI orbit number; the join key to the swath file</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">orbit_name</code></td>
<td>string</td>
<td>—</td>
<td>the swath file's basename</td>
</tr>
</tbody>
</table>

## 2. The new table — 50 variables

**29 of the 30 carried through unchanged**, in their existing order: everything in
§1 except `l2eqa_amsre_sst`, which is removed. The removal is deliberate rather
than a rename in place, so that no downstream script can silently read the
nearest-neighbour value believing it to be the natural-neighbour one.

**21 added.**

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 27%;">
<col style="width: 13%;">
<col style="width: 60%;">
</colgroup>
<thead>
<tr>
<th align="left">New variable</th>
<th align="left">Type</th>
<th align="left">What it is</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqa_AMSR_E_SST</code></td>
<td>double</td>
<td>AMSR-E SST on the L2eqa grid, °C, read from <code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">/Regrid_to_L2eqa/<wbr>L2eqa_AMSR_E_SST</code> at <code style="background:transparent; padding:0; border:none; border-radius:0;">(l2eqa_col+1, l2eqa_row+1)</code>. This is the <strong>natural-neighbour</strong> regridding and the whole point of D56</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_std_3x3</code></td>
<td>cell, 9</td>
<td>3×3 of <code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">/Regrid_to_L2eqa/<wbr>L2eqa_MODIS_std_SST</code>, °C — the within-cell standard deviation of the contributing 1 km pixels. Same cell, same ordering as <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_3x3</code></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_modis_num_3x3</code></td>
<td>cell, 9</td>
<td>3×3 of <code style="background:transparent; padding:0; border:none; border-radius:0; white-space: normal; overflow-wrap: anywhere;">/Regrid_to_L2eqa/<wbr>L2eqa_MODIS_num_SST</code> — contributing-pixel counts, 0 … 110</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lat_c1</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lon_c1</code></td>
<td>double</td>
<td>geolocation of <strong>block element 1</strong>, the cell at <code style="background:transparent; padding:0; border:none; border-radius:0;">(l2eqa_col−1, l2eqa_row−1)</code>, from <code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqaLat</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">L2eqaLon</code></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lat_c3</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lon_c3</code></td>
<td>double</td>
<td>geolocation of <strong>block element 3</strong>, the cell at <code style="background:transparent; padding:0; border:none; border-radius:0;">(l2eqa_col+1, l2eqa_row−1)</code>. See §4 for why two corners are stored rather than one. <strong>Both corner longitudes inherit the file's unwrapped convention</strong> — observed −304.3 to +220.8, as <code style="background:transparent; padding:0; border:none; border-radius:0;">l2eqa_lon</code> itself runs to −194.8 — so a difference between corners must be wrapped into [−180, 180) before it is used</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_9x9</code></td>
<td>cell, 81</td>
<td>9×9 block of full-resolution <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst</code> centred on the nearest good pixel to the buoy. Column-major; element 41 is the centre. NaN where there is no data, and NaN-padded where the block runs off the array</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst_center</code></td>
<td>double</td>
<td>that centre pixel's SST, °C; equals element 41</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_lat_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_lon_center</code></td>
<td>double</td>
<td>that pixel's geolocation, from <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_latitude</code> / <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_longitude</code></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_row_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_col_center</code></td>
<td>int32</td>
<td>0-based indices of that pixel in the 1354×40271 swath; <strong>−1 when no pixel was found</strong></td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_dist_km</code></td>
<td>double</td>
<td>buoy to that pixel, km; NaN when nothing good lay within 50 km</td>
</tr>
<tr style="background:transparent;">
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_9x9</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_lat_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_lon_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_row_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_col_center</code>,<br><code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In_dist_km</code></td>
<td>as above</td>
<td>the same seven quantities for <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code>, whose geolocation is <code style="background:transparent; padding:0; border:none; border-radius:0;">latitude</code>/<code style="background:transparent; padding:0; border:none; border-radius:0;">longitude</code> — a <strong>different</strong> geolocation from the regridded field, differing by up to 0.15°, so the two searches are independent and generally land on different pixels. Goodness here additionally requires <code style="background:transparent; padding:0; border:none; border-radius:0;">0 ≤ qual_sst ≤ 1</code></td>
</tr>
</tbody>
</table>

## 3. How the file is built

Per year, one process:

1. **Read** `matchups_<yr>.parquet` in full.
2. **Index** the swath files for December of `yr−1`, all of `yr`, and January of
   `yr+1`, keyed by orbit number. The two flanking months matter because an orbit
   beginning in one year carries matchups into the next.
3. **Group** the matchups by `orbit_number` and loop over orbits.
4. For each orbit:
   1. **Stage** the `.nc4` to local scratch. Measured on three fresh orbits: copy
      plus local read is 5.5 s against 10.7 s reading the seven variables directly
      over SMB, so the copy earns its place roughly 2:1. `copyfile` moves ~345 MB
      at about 250 MB/s.
   2. **Read at full resolution**, applying each variable's declared
      `scale_factor`, `add_offset` and `_FillValue`: `regridded_sst`,
      `regridded_longitude`, `regridded_latitude`, `SST_In`, `longitude`,
      `latitude`, `qual_sst`. Windowed reads are not an option — every one of these
      is chunked 1024×1024, so a 191×191 window can straddle four chunks and cost
      more than reading the array once.
   3. **Read from** `/Regrid_to_L2eqa`: `L2eqa_AMSR_E_SST`, `L2eqa_MODIS_std_SST`,
      `L2eqa_MODIS_num_SST`, `L2eqaLat`, `L2eqaLon`. These are 232×4027 and chunked
      full-width, so they are nearly free.
   4. **Build the across-track lookup.** Take one native geolocation column at
      `native_row = 10·r₀ − 4` and, for each of the 232 L2eqa columns, find the
      nearest of its 1,354 pixels. Costs 4–21 ms per orbit.
   5. **Per matchup**, with `c = l2eqa_col+1` and `r = l2eqa_row+1`:
      - `L2eqa_AMSR_E_SST` at `(c, r)` — a direct index, no search.
      - the 3×3 of std and of num at `(c±1, r±1)`, and the two corner
        geolocations. NaN-padded at the grid edge.
      - **seed** the swath search at `(tbl(c), 10·r − 4)`, search ±95 pixels for
        the nearest good `regridded_sst` pixel to the buoy, accept it if within
        50 km, and widen once if the winner lands on the window boundary. Record
        the centre value, its geolocation, its 0-based indices, the distance and
        the 9×9 block.
      - the same for `SST_In`.
   6. **Release** the staged copy.
5. **Assemble and write** `PCC-matchups_natural/matchups_<yr>.parquet`.

Concurrency is by year: several processes are given the same year list and claim
years through lock files in the output directory, which balances better than
dealing years out in advance. `StaleHours` must exceed the longest year run.

### Why the search is seeded rather than swept

The parquet carries no index into the 1354×40271 swath — `native_row` and
`native_col` index the AMSR-E grid — so the pixel has to be found. It does not have
to be found blindly. The L2eqa grid is built from the swath, and the mapping back
is:

- **along track, exact:** `native_row = 10 · l2eqa_row − 4`, fitted independently
  at six across-track columns in two orbits four years apart — slope 10.0000,
  intercept −4.00, **maximum residual 0.00 pixels in all twelve fits**;
- **across track, a 232-entry lookup** stable to ±1 pixel between those orbits,
  strongly nonlinear — 2.5 swath pixels per cell at the edges rising to 8.2 near
  nadir, which is what equal-area binning of 1 km nadir and ~5 km edge pixels must
  produce, and why an earlier linear seed missed by ±60 pixels.

Verified twice. First the two search routines directly, on every matchup of two orbits
and both geolocations — 4,844 comparisons, **identical pixel every time**, identical
found/not-found decision, distances agreeing to 7×10⁻¹⁵, about **10× faster**. Then the
whole program end to end: the pre-change code at `abcd59fc` and the current code, both
run on four orbits of April 2009 — a year neither development test used — 8,142
matchups, **44 of 44 shared columns identical**, no column lost, six added, and
**2.81× faster end to end** (45.1 s against 126.6 s). Implemented in `MODIS_L2`
`81e3f967`; recorded as that repo's D21.

## 4. Why two corners and not one

The L2eqa axes are rotated with respect to latitude and longitude, so a corner is
needed. One is not enough. Writing **u** for the position change per +1 in
`l2eqa_col` and **v** for +1 in `l2eqa_row`, the corner at element 1 sits at
centre − **u** − **v**, so centre and that corner together give only **u** + **v**
— the sum, not the two vectors.

Measured at cell (45, 2446): **u** = (−0.0090, +0.1260) and
**v** = (−0.0890, −0.0170) in (Δlat, Δlon). Their sum is (−0.0980, +0.1090), and
from the sum alone there is no way to tell which of those two very different
directions is across-track. Storing element 3 as well, at centre + **u** − **v**,
recovers both:

```
u = (corner3 − corner1) / 2
v = centre − (corner1 + corner3) / 2
```

That is four numbers rather than the eighteen a full 3×3 of lat and lon would take.

Measured over the whole of 2010 — 12,272,871 rows, of which **97.5 %** have both corners
— and in physical units, wrapping the longitude difference and scaling it by
`cos(lat)`:

- the two axes are **orthogonal to within measurement**: median angle **87.1°**, 5th
  percentile 83.3°, 95th 89.5°;
- the cell is **10 km square**: |u| median **10.07 km**, |v| median **10.04 km**;
- and |u| is **flat across the swath** — 10.06 km within 20 columns of nadir, 10.07 km in
  the outermost bin — which is what "equal area" has to mean, and is the same fact seen
  from the other side as the 8.2-to-2.5 fall in native pixels per cell from nadir to edge
  recorded in §3.

That last agreement is the useful one: a constant 10 km cell divided by a native pixel
that grows from 1 km to 5 km gives exactly the pixel counts the seeding lookup shows, so
two independent measurements of the grid geometry corroborate each other.

Note that the angle must be computed in physical units. In raw (Δlat, Δlon) space the
same data gives a median of 82.1°, and without also wrapping the longitude difference it
gives 23.8° — both artefacts of the coordinates, not of the grid.

## 5. Raised and set aside

Everything here was measured or established, then deliberately not acted on. None
of it blocks the run.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 30%;">
<col style="width: 70%;">
</colgroup>
<thead>
<tr>
<th align="left">Issue</th>
<th align="left">Status</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;">
<td><strong>AMSR-E coverage falls 15.8%</strong></td>
<td>Over matched January 2003 rows the old nearest-neighbour column was finite on 130,382 rows (42.9%) and the new natural-neighbour column on 110,439 (36.3%): <strong>20,636 rows lose their AMSR-E value, 693 gain one</strong>. Peter, 2026-09-09: natural neighbour needs a quasi-grid of neighbours to interpolate where nearest needs only one, so this is expected — do not investigate. <strong>Superseded 2026-09-12: it was investigated after all</strong> (Task #32/#33), and over the whole of 2002 the net loss is <strong>16.5 %</strong>, in line with this. It is two things — mostly the natural-neighbour stencil correctly refusing to step over AMSR-E cells with no retrieval, and partly a <strong>longitude-convention defect</strong> in the upstream orbit regrid, which costs coverage and not correctness. <strong>D57</strong>: the run was not restarted; the fix goes into a new parquet generation later. The dropped rows turn out to argue <em>for</em> the rebuild — their raw AMSR-E−buoy sd is 1.90 °C against 0.50 on the rows kept</td>
</tr>
<tr style="background:transparent;">
<td><strong>Half the matchups get no 9×9 block</strong></td>
<td>151,285 of 303,962 (49.8%) found a good <code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst</code> pixel within 50 km; 166,739 (54.9%) for <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code>. Peter, 2026-09-09: <strong>50 km stands</strong> — there will still be plenty of matchups</td>
</tr>
<tr style="background:transparent;">
<td><strong><code style="background:transparent; padding:0; border:none; border-radius:0;">regridded_sst</code> is not quality-masked</strong></td>
<td>It is <code style="background:transparent; padding:0; border:none; border-radius:0;">masked_sea_surface_temperature</code> with no companion quality variable, so <code style="background:transparent; padding:0; border:none; border-radius:0;">isfinite</code> is the only available goodness test, and it is the right one — 93.623% of the field is <code style="background:transparent; padding:0; border:none; border-radius:0;">_FillValue</code>, nothing sits outside <code style="background:transparent; padding:0; border:none; border-radius:0;">valid_min</code>/<code style="background:transparent; padding:0; border:none; border-radius:0;">valid_max</code>, and there is no second sentinel. But of its non-fill elements, <strong>0.445% sit where <code style="background:transparent; padding:0; border:none; border-radius:0;">qual_sst</code> is QUESTIONABLE and 0.671% where it is BAD</strong>. Whether <code style="background:transparent; padding:0; border:none; border-radius:0;">qual_sst</code>, which belongs to the <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code> geolocation, means anything at the same index on the regridded grid is <strong>not established</strong>. The <code style="background:transparent; padding:0; border:none; border-radius:0;">SST_In</code> search does apply the quality test; the regridded search does not</td>
</tr>
<tr style="background:transparent;">
<td><strong>A year is written once, at the end</strong></td>
<td>There is no per-month checkpoint, so a process that dies at hour 15 loses that whole year. The output-exists guard makes the restart a single re-launch, and no other year is affected</td>
</tr>
<tr style="background:transparent;">
<td><strong>Parquet forces the blocks into cell columns</strong></td>
<td><code style="background:transparent; padding:0; border:none; border-radius:0;">parquetwrite</code> refuses a matrix-valued table variable, so an n×81 matrix is not an option: cells cost 212 MB against 154 MB for 500,000 rows. Reading parquet back is <strong>5.2× slower</strong> than a <code style="background:transparent; padding:0; border:none; border-radius:0;">.mat</code> struct — ~31 s against ~6 s for a year file. Accepted, because the manuscript's σ pipeline is Python and parquet is the interchange format. Writing is not the problem: <code style="background:transparent; padding:0; border:none; border-radius:0;">parquetwrite</code> is ~30% <em>faster</em> than <code style="background:transparent; padding:0; border:none; border-radius:0;">save -v7.3</code>, and both scale linearly to at least 2 M rows</td>
</tr>
<tr style="background:transparent;">
<td><strong>Tables were not replaced by structs</strong></td>
<td>Measured on the real 4,037,739-row table: the orbit-row <code style="background:transparent; padding:0; border:none; border-radius:0;">find</code> is 1.1× and the row subset 1.0×, because both are dominated by the comparison rather than the container. Scalar reads are 6× and appending columns 68×, but in absolute terms the whole conversion would save <strong>~16 s in a multi-hour year run</strong></td>
</tr>
</tbody>
</table>

## 6. Open, and not yet decided

- **The documented MATLAB invocation is wrong on `satdat1`.** `CLAUDE.md`'s D31
  convention and both `REDO THE TEST` sections print `arch -arm64`, which fails on
  this Intel machine with *"arch: Unknown architecture: arm64"* before MATLAB is
  reached. R2025b here is `maci64` and runs natively from the plain path.
- **35 scripts hard-code `l2eqa_amsre_sst` or a `matchups_*` path.** Whether they
  are converted in one sweep or on demand is undecided.
- **The manuscript's numbers are not re-derived** on the natural-neighbour
  matchups. The σ change is bounded at about 2%, with the `dT_3x3` slope expected
  to go to about zero.

## 7. The run — complete

Launched on `satdat1` **2026-09-11 09:00 EDT**, three detached processes claiming years
through the lock files in `PCC-matchups_natural/` — primary blocks 2002–2005, 2006–2008
and 2009–2011, each followed by the full year list so no job idles, `StaleHours` 48.
Three rather than four is `MODIS_L2` D22.

**Finished 2026-09-14 18:17 EDT: 3 days 9 h 17 min, ten years built, none failed.** The
three jobs reported `4 built`, `3 built` and `3 built`, 0 failed, and left no locks
behind.

<table style="width: 100%; table-layout: fixed;">
<colgroup>
<col style="width: 14%;">
<col style="width: 22%;">
<col style="width: 22%;">
<col style="width: 14%;">
<col style="width: 28%;">
</colgroup>
<thead>
<tr>
<th align="left">Year</th>
<th align="right">Matchups in</th>
<th align="right">Matchups out</th>
<th align="right">Size</th>
<th align="right">Build time</th>
</tr>
</thead>
<tbody>
<tr style="background:transparent;"><td>2002</td><td align="right">1,606,530</td><td align="right">1,606,530</td><td align="right">314 MB</td><td align="right">602.7 min</td></tr>
<tr style="background:transparent;"><td>2003</td><td align="right">4,037,739</td><td align="right">4,037,739</td><td align="right">776 MB</td><td align="right">1,262.4 min</td></tr>
<tr style="background:transparent;"><td>2004</td><td align="right">4,707,858</td><td align="right">4,707,858</td><td align="right">919 MB</td><td align="right">1,331.6 min</td></tr>
<tr style="background:transparent;"><td>2005</td><td align="right">6,712,793</td><td align="right">6,712,793</td><td align="right">1.3 GB</td><td align="right">1,455.8 min</td></tr>
<tr style="background:transparent;"><td>2006</td><td align="right">8,200,749</td><td align="right">8,200,749</td><td align="right">1.6 GB</td><td align="right">1,668.0 min</td></tr>
<tr style="background:transparent;"><td>2007</td><td align="right">8,659,236</td><td align="right">8,659,236</td><td align="right">1.6 GB</td><td align="right">1,513.4 min</td></tr>
<tr style="background:transparent;"><td>2008</td><td align="right">10,469,430</td><td align="right">10,469,430</td><td align="right">1.9 GB</td><td align="right">1,611.1 min</td></tr>
<tr style="background:transparent;"><td>2009</td><td align="right">11,159,314</td><td align="right">11,159,314</td><td align="right">2.0 GB</td><td align="right">1,869.2 min</td></tr>
<tr style="background:transparent;"><td>2010</td><td align="right">12,272,871</td><td align="right">12,272,871</td><td align="right">2.2 GB</td><td align="right">1,650.8 min</td></tr>
<tr style="background:transparent;"><td>2011</td><td align="right">10,153,989</td><td align="right">10,153,989</td><td align="right">1.8 GB</td><td align="right">1,357.1 min</td></tr>
<tr style="background:transparent;"><td><strong>total</strong></td><td align="right"><strong>77,980,509</strong></td><td align="right"><strong>77,980,509</strong></td><td align="right"><strong>14.4 GB</strong></td><td align="right"><strong>14,322 job-min</strong></td></tr>
</tbody>
</table>

**Verified after the fact:** every year's output row count equals its input row count
exactly, all ten files carry **50 variables**, and the old `l2eqa_amsre_sst` is absent
from all of them. Spot-checking 2010 in full: `L2eqa_AMSR_E_SST` finite on 35.5 % of rows
over −2.000 to 33.975 °C, `regridded_sst_center` on 55.4 %, `SST_In_center` on 60.4 %,
and the new `l2eqa_modis_num_3x3` centre reproduces the existing `l2eqa_modis_num` with
**max|diff| 0** — an independent confirmation of the L2eqa indexing on 12.3 million rows
rather than on the four orbits of the acceptance test.

Aggregate throughput was **15,988 matchups/min** over the run. The 3.5-day estimate made
16 h in was 4 % long: the later years are denser per orbit, so the fixed per-orbit cost
amortises better as the run proceeds.

**The progress message has been reworded.** It now reads *"N of M matchups processed, K
skipped for a missing or unreadable orbit file"*. Across all ten years K was zero.

**Validation is a separate record.** What the rebuilt files mean for the science —
the σ comparison against the old parquet, the coverage loss, the 1 km MODIS variant —
lives in `ISSUE_ANALYSES/natural_neighbour_rebuild/README.md` and
`ISSUE_ANALYSES/one_km_modis_three_way/README.md`, with the decisions in `DECISIONS.md`
(D57, D58). This file documents only what the rebuild reads and writes.
