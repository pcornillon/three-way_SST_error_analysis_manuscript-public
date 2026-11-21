# Common list — notes (Task #47, run 2)

**Rows:** 85. **Matched:** 72. **Claude-only:** 9 (C02 C09 C30 C43 C59 C63 C65 C67 C73). **ChatGPT-only:** 4 (X30 X59 X67 X73). **Merged:** 11. **Split:** 8. **Dropped:** 10, all ChatGPT. All 80 Claude rows are used.

Anchors were checked by script, macros expanded.

## Granularity calls
- K05: X08 and X09 into C05.
- K14: X16 and X18 into C13.
- K20: X23 and X24 into C19.
- K28: X31 (notation) into C27 with X29.
- K40: X79 into C38 with X36.
- K42: X05, X37 and X38 into C40.
- K53: X46 into C51 with X50.
- K73: X87 into C69 with X65.
- K66: X76 into C62 with X60.
- K85: X88 into C80 with X75.
- K60: C58 with C56's MODIS half and X56.
- C04 split: AMSR-E data (K04, X07) and MODIS data (K06, X10).
- C56 split: AMSR-E poleward rise (K58, X54) and MODIS tropical maximum (K60).
- X01 split: L2 framing (K01, C01) and convolution (K08, C07).
- X02 split: heavy tails (K36, C34) and clipping (K37, C35).
- X28 split: the exclusion (K26, C26) and the bias figure before the cut (K27, C25).
- X29 split: the model (K28, C27) and the point-footprint term (K29, C29).
- X39 split: sign unknown (K41, C39) and two-sided simulation (K43, C41).
- X43 split: season definition (K47, C45) and seasonal profiles (K64, C61).
- X86 matched to C21 (K22) and X78 to C28 (K31).

## Dropped
- X77: no longitude defect.
- X80: no map-cell bootstrap flags.
- X81: no sub-cell clear-fraction diagnostic.
- X82: no footprint-weighted cloud screen.
- X83: no sub-footprint skewness test.
- X84: no six-region boundaries.
- X85: orbit regions replaced by latitude bands.
- X89: no annual trends.
- X90: no SSES comparison.
- X91: no clip-tail cloud-fraction result.

## Least sure
- **K42:** the ratio result (X38) could be its own row.
- **K74:** X64 is matched to C70 by first appearance. Its anchor opens K73's paragraph.
- **K83:** X73's AMSR-E across-track bias is not in the text; kept as the appendix's across-track solution.
- **K85:** X88 rests on prompt overlap (P276) only.
- **K62:** §6.5, where first stated; Claude used A.
- **K56:** X52's AMSR-E half could belong with K54.
- **K82:** X72 is matched to seasonal dust (C77). Its general-dust sentence belongs to C58.
