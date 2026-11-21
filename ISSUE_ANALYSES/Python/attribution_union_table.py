"""Build the table of every item Claude contributed to, Claude's ideas and ChatGPT's merged.

Each of Claude's 39 ideas (A01-A39) is one row, carrying the ChatGPT stage-1 ideas
(X01-X159) matched to it. ChatGPT's stage-1 ideas that match none of Claude's, and in
which ChatGPT says the assistant contributed (class other than "none"), get rows of
their own. Scores are the assistant's class, idea share and work share: from
claude.csv and chatgpt.csv (stage 2) for an A row, and from chatgpt_merge.md
(stage 1) for an X-only row. The X -> A matching is Claude's judgement (2026-10-20).

The table replaces whatever sits between the UNION-TABLE markers in SUMMARY.md.

Usage (from the repo root):
    python3 ISSUE_ANALYSES/Python/attribution_union_table.py DOCS/attribution_comparison
"""
import csv
import os
import re
import sys

# ChatGPT stage-1 ideas matched to each of Claude's ideas.
MATCH = {
    "A01": "X01 X04 X14", "A02": "X02", "A03": "X31 X32 X33 X34 X35",
    "A04": "X22 X27 X30", "A05": "X36", "A06": "X37 X38 X39", "A07": "X40 X41 X42",
    "A08": "X46 X47 X48", "A09": "X49 X50", "A10": "X51", "A11": "X52 X53 X55 X57",
    "A12": "X62 X63 X64 X65 X104", "A13": "X67 X68 X69", "A14": "X06 X70 X71",
    "A15": "X79", "A16": "X72 X73 X74",
    "A17": "X76 X77 X78 X80 X81 X82 X83 X134", "A18": "X03",
    "A19": "X84 X85 X86 X87 X88 X89 X90", "A20": "X96", "A21": "X98 X99 X100 X101",
    "A22": "X103 X106 X107 X108", "A23": "X66 X102 X105", "A24": "X13 X15 X91 X92",
    "A25": "X54 X109 X110 X111 X112 X113 X114", "A26": "X58 X59 X115",
    "A27": "X116 X117", "A28": "X94 X118 X119", "A29": "X121 X122 X123 X124 X125 X126",
    "A30": "X127 X128", "A31": "X09 X75 X95 X97 X120 X138",
    "A32": "X10 X136 X155 X156 X157 X158",
    "A33": "X137 X139 X140 X141", "A34": "X129 X130 X131 X132 X133", "A35": "X142",
    "A36": "X143 X148", "A37": "X144", "A38": "X07 X08 X135 X145 X146 X147",
    "A39": "X05 X159",
}

# Descriptions: Claude's ideas from the idea list and Claude's evidence; ChatGPT-only
# ideas from ChatGPT's stage-1 text.
DESC = {
    "A01": "The analysis is done on the L2 swath grid, not on L3 composites, so cloud-edge contamination stays visible. In the baseline; the assistant regenerated its numbers and redrafted the contributions section.",
    "A02": "The abstract and text say that σ_MODIS is the uncertainty of convolved MODIS, not of 1 km pixels. Peter found the overclaim; the assistant found four more instances and reworded five places.",
    "A03": "AMSR-E is regridded to L2eqa by natural-neighbour interpolation rather than nearest neighbour. Peter suspected nearest was used; the assistant found the inconsistent pipelines, the longitude defect and that natural-neighbour screens bad AMSR-E samples.",
    "A04": "MODIS is convolved to the AMSR-E footprint before any three-way solution. A baseline method; the assistant wrote the definition, and ChatGPT adds the footprint centring and orientation.",
    "A05": "Three names for three MODIS fields: 1 km, L2eqa and convolved. Peter proposed naming them; the assistant supplied the scheme and two factual fixes.",
    "A06": "Ships and coastal moorings are excluded from the buoy set. Baseline; the assistant recomputed the platform statistics that justify the exclusion, because the published ones could not be traced.",
    "A07": "At most one matchup per buoy per orbit. Baseline text; the assistant recomputed two numbers.",
    "A08": "The 3×3 all-valid cloud screen, built on L2eqa MODIS. Baseline; the assistant corrected the field it is built on, from convolved to L2eqa, and regenerated the cascade counts.",
    "A09": "The cool-skin correction applied to MODIS. Baseline; text unchanged, re-applied in the regeneration.",
    "A10": "Low-wind daytime matchups are excluded to remove diurnal warming. Baseline; the assistant regenerated the wind figure.",
    "A11": "The three-way equations keep the satellite covariance and the δ (representativeness) terms. Peter proposed both; the assistant placed them and followed through the consequences in the text.",
    "A12": "Iterative 3σ clipping as the estimator for heavy-tailed differences. Baseline; the assistant added the Gaussian benchmark ratio and regenerated the figures and numbers.",
    "A13": "Bootstrap confidence intervals, separating sampling precision from systematic uncertainty. Baseline; the assistant fixed an overclaim and recomputed the interval widths.",
    "A14": "A Monte Carlo of correlated satellite errors turns the σ values into bounds. Baseline; the assistant merged two sections and placed the literature.",
    "A15": "R6 is the west (left-of-track) half-swath. The assistant found the side was wrong; Peter specified the footnote. Removed from the manuscript by the proximity-masked rerun.",
    "A16": "The two-panel orbit-position σ figure. Peter's design; the assistant set the count floor and colour range and rebuilt it.",
    "A17": "Six orbit-position regions × four seasons. Peter designed the regions; the assistant defined the seasons, checked homogeneity, pooled years and set the 200-matchup threshold.",
    "A18": "The study period is trimmed to whole seasons, Sep 2002 – Aug 2011. Peter proposed it; the assistant measured the effect (≤ 0.004 °C) and reran everything.",
    "A19": "Stratifying by ΔT_3x3, the L2eqa 3×3 SST range, as a homogeneity index. Peter's idea; the assistant added the lower-bound caveat, the 0.005 °C quantisation and the clip convention.",
    "A20": "Tsamalis's wind-threshold test confounds wind with latitude. Peter's conclusion; the assistant's explanation, from Tsamalis's Fig. 8b.",
    "A21": "The across-track test: AMSR-E−buoy is odd about nadir, MODIS−buoy even. Peter asked for the orbit-position map; the assistant found the parity split and tested its effect on σ.",
    "A22": "Odd-one-out attribution of outliers; the heavy tails are mostly satellite. Peter's gradient hypothesis; the assistant's attribution method and reading of the satellite clip.",
    "A23": "An audit of the estimator comparison: a cross-table error, and σ_buoy amplified by the inversion. Peter brought the outside critiques; the assistant found the pre/post-clip mismatch and the leverage argument.",
    "A24": "Why the satellite ordering inverts between L2 and L3. Baseline; the assistant softened \"coincides\" to \"is close to\" and corrected premises about Gentemann et al.'s method.",
    "A25": "An upper bound on the satellite σ from non-negative buoy variance. Proposed by the assistant unprompted; Peter added the simpler σ(A−B) route.",
    "A26": "Representativeness error is carried in σ_buoy. Baseline; the assistant tied it to σ_δ², added a measurement and moved the text.",
    "A27": "The bias-vs-wind figure is shown before the diurnal-warming cut. The assistant found the published figure was drawn after the cut; Peter agreed.",
    "A28": "σ_AMSR-E vs wind speed, with day and night matched. Peter questioned each step; the assistant found the 6 m/s selection effect and built the matched test.",
    "A29": "The cloud-edge index predicts σ_MODIS — the paper's L2 result. Baseline; the assistant showed the published figure was irreproducible and chose the within-bin clip (0.27 → 0.37 °C).",
    "A30": "Strict vs lenient 3×3 screening sensitivity. Baseline text; the assistant recomputed N and σ.",
    "A31": "A daytime, AMSR-E-specific west/east half-swath asymmetry in R6. Peter's glint question; the assistant isolated the asymmetry; Peter made it a headline. Removed from the manuscript by the proximity-masked rerun.",
    "A32": "Across-track σ for the three MODIS fields: changing the MODIS scale shifts all three σ. Peter drove the questions and the framing; the assistant's analysis.",
    "A33": "σ_A² + σ_M² = Var(A−M) explains the apparent anti-correlation of the strata. Peter asked for the scatter; the assistant derived the identity unprompted.",
    "A34": "2°×2° σ maps and the Hovmöller diagram. Baseline; the assistant audited the sample sizes behind a caveat and regenerated the figures.",
    "A35": "The bootstrap is honest, and correlated error is a bias, not a variance. Peter doubted the intervals; the assistant's realisation test and \"three quantities\" framing.",
    "A36": "Correlated error moves both satellite σ the same way, so it cannot create opposing patterns. Derived by the assistant in reply to Peter's atmospheric-correlation idea.",
    "A37": "A reference-SST (NLSST) mechanism for the MODIS tropics. Peter's mechanism; the assistant refined the algebra.",
    "A38": "σ_AMSR-E rises with latitude, with a winter maximum. Peter's observation; the assistant checked it region by region.",
    "A39": "Every number regenerated in MATLAB from the natural-neighbour matchups. Peter set the goal; the assistant proposed the route, found the published inconsistencies and did the regeneration.",
    "X16": "Organise the contributions around swath analysis, screening and error assumptions. A writing contribution to §2, which has since been removed from the build (D72).",
    "X19": "Distinguish MODIS pixel noise from spatially coherent retrieval errors, in the MODIS error budget (§3.2). Claude's table omits the error-budget sections as having no assistant contribution.",
    "X20": "Footprint averaging suppresses uncorrelated MODIS pixel noise (§3.2). Same section as the item above.",
    "X21": "Distinguish the native and the footprint-averaged MODIS error budgets (§3.2). ChatGPT classes this one i.",
    "X43": "The matchup table retains neighbourhood, geometry, quality and wind metadata (§5.1).",
    "X44": "The filter cascade's order, descriptions and counts corrected (§5.2). Claude's table counts this inside the regeneration (A39) and the screen (A08).",
    "X45": "Matchups with missing SST or a required wind value are excluded (§5.2.1).",
    "X56": "The three instrument variances are recovered by pairwise inversion (§5.3) — the core of the method.",
    "X60": "The collocation literature is used to qualify the independence assumptions (§5.3).",
    "X61": "Observable pair spreads are distinguished from inferred instrument errors (§5.3).",
    "X93": "Global day/night σ differences are largest for AMSR-E (§6.1).",
    "X149": "An independent fourth source, or a physical model, could constrain the error covariance (§7).",
    "X150": "Prefer the raw MODIS−buoy differences for cautious geographic interpretation (§8).",
    "X151": "The principal findings are consolidated in the conclusions rather than a separate contributions section (§8; D72).",
    "X152": "Extending the framework to successor instruments (§8).",
    "X153": "Releasing the matchup table and cloud index for reuse (§8).",
    "X154": "Acronym definitions standardised across the abstract and main text.",
}

CODE = '<code style="background:transparent; padding:0; border:none; border-radius:0;">{}</code>'


def read_csv(path):
    with open(path, newline="") as f:
        return {r["id"]: r for r in csv.DictReader(f)}


def read_merge(path):
    rows = {}
    for line in open(path, encoding="utf-8"):
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if cells and re.fullmatch(r"X\d+", cells[0]):
            xid, idea, _sec, cls, isplit, wsplit = cells[:6]
            rows[xid] = dict(idea=idea, cls=cls, idea_c=isplit.split("/")[-1],
                             work_c=wsplit.split("/")[-1])
    return rows


def code_subscripts(text):
    """Underscored notation (σ_MODIS, ΔT_3x3) goes in <code>: backticks do not render in an HTML cell."""
    return re.sub(r"([σΔ]\w*_[\w\-]+)", lambda m: CODE.format(m.group(1)), text)


def score(cls, idea_c, work_c):
    return f"{CODE.format(cls)} · {idea_c} · {work_c}"


def main(folder):
    a = read_csv(os.path.join(folder, "claude.csv"))
    b = read_csv(os.path.join(folder, "chatgpt.csv"))
    x = read_merge(os.path.join(folder, "chatgpt_merge.md"))

    matched = {xid for v in MATCH.values() for xid in v.split()}
    unknown = matched - set(x)
    assert not unknown, f"matched IDs not in chatgpt_merge.md: {sorted(unknown)}"
    only_x = [k for k in sorted(x, key=lambda s: int(s[1:]))
              if k not in matched and x[k]["cls"] != "none"]
    missing = [k for k in only_x if k not in DESC]
    assert not missing, f"no description for {missing}"

    rows = []
    for k in sorted(a):
        ids = f"{CODE.format(k)}<br>{' '.join(MATCH[k].split())}"
        rows.append((ids, DESC[k],
                     score(a[k]["class"], a[k]["idea_c"], a[k]["work_c"]),
                     score(b[k]["class"], b[k]["idea_c"], b[k]["work_c"])))
    for k in only_x:
        r = x[k]
        rows.append((CODE.format(k), DESC[k], "",
                     score(r["cls"], r["idea_c"], r["work_c"])))

    out = ['<table style="width: 100%; table-layout: fixed;">',
           "<colgroup>",
           '<col style="width: 5%;">', '<col style="width: 15%;">',
           '<col style="width: 50%;">', '<col style="width: 15%;">',
           '<col style="width: 15%;">',
           "</colgroup>", "<thead>", "<tr>",
           '<th align="right">#</th>', '<th align="left">Items</th>',
           '<th align="left">Description</th>',
           '<th align="left">Claude<br>class · idea · work</th>',
           '<th align="left">ChatGPT<br>class · idea · work</th>',
           "</tr>", "</thead>", "<tbody>"]
    for n, (ids, desc, sa, sb) in enumerate(rows, 1):
        out += ['<tr style="background:transparent;">',
                f'<td align="right">{n}</td>', f"<td>{ids}</td>", f"<td>{code_subscripts(desc)}</td>",
                f"<td>{sa}</td>", f"<td>{sb}</td>", "</tr>"]
    out += ["</tbody>", "</table>"]
    table = "\n".join(out)

    summary = os.path.join(folder, "SUMMARY.md")
    text = open(summary, encoding="utf-8").read()
    begin, end = "<!-- UNION-TABLE:BEGIN -->", "<!-- UNION-TABLE:END -->"
    i, j = text.index(begin) + len(begin), text.index(end)
    open(summary, "w", encoding="utf-8").write(text[:i] + "\n" + table + "\n" + text[j:])
    n_x = sum(len(v.split()) for v in MATCH.values())
    print(f"{len(rows)} rows: {len(a)} Claude ideas carrying {n_x} matched ChatGPT ideas, "
          f"{len(only_x)} ChatGPT-only; ChatGPT ideas classed none: "
          f"{sum(1 for r in x.values() if r['cls'] == 'none')}")


if __name__ == "__main__":
    main(sys.argv[1])
