"""Plot Claude's estimate of the assistant's share of an idea against ChatGPT's.

Only ideas on which the two attributions agree on the class are plotted, one point
per idea, coloured and shaped by that class. Ideas at the same coordinates share one
point and one label. Ideas where either model gave NA are left out and listed.

Usage (from the repo root):
    python3 ISSUE_ANALYSES/Python/plot_attribution_idea_share.py \
        DOCS/attribution_comparison/claude.csv DOCS/attribution_comparison/chatgpt.csv \
        DOCS/attribution_comparison/idea_share_agreed.pdf
"""
import csv
import sys
from collections import defaultdict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

# Class order and colours: categorical slots 1-4 of the dataviz reference palette.
CLASSES = [("i", "#2a78d6", "o", "i — idea"),
           ("p", "#eb6834", "s", "p — processing"),
           ("R", "#1baf7a", "^", "R — regeneration"),
           ("E", "#eda100", "D", "E — writing")]


def read(path):
    with open(path, newline="") as f:
        return {r["id"]: r for r in csv.DictReader(f)}


def share(x):
    try:
        return float(x)
    except ValueError:
        return None


def main(claude_csv, chatgpt_csv, out):
    a, b = read(claude_csv), read(chatgpt_csv)
    groups = defaultdict(list)   # (class, x, y) -> ids
    skipped = []
    for k in sorted(a):
        if k not in b or a[k]["class"] != b[k]["class"]:
            continue
        x, y = share(a[k]["idea_c"]), share(b[k]["idea_c"])
        if x is None or y is None:
            skipped.append(k)
            continue
        groups[(a[k]["class"], x, y)].append(k)

    fig, ax = plt.subplots(figsize=(6.4, 6.0))
    ax.fill_between([0, 100], [-10, 90], [10, 110], color="#000000", alpha=0.05, lw=0)
    ax.plot([0, 100], [0, 100], color="#52514e", lw=1, ls="--", zorder=1)
    # Ideas of different classes at one coordinate: nudge the markers apart and give
    # the coordinate a single label.
    at = defaultdict(list)       # (x, y) -> [(class, ids)]
    for (c, x, y), ids in groups.items():
        at[(x, y)].append((c, ids))
    order = [c for c, *_ in CLASSES]
    nudge = {}
    for (x, y), members in at.items():
        members.sort(key=lambda m: order.index(m[0]))
        for j, (c, _) in enumerate(members):
            nudge[(c, x, y)] = 2.0 * (j - (len(members) - 1) / 2)
    n = 0
    for cls, colour, marker, label in CLASSES:
        pts = [(x, y, ids) for (c, x, y), ids in groups.items() if c == cls]
        if not pts:
            continue
        n_cls = sum(len(ids) for _, _, ids in pts)
        n += n_cls
        ax.scatter([p[0] + nudge[(cls, p[0], p[1])] for p in pts], [p[1] for p in pts],
                   s=[40 + 30 * (len(p[2]) - 1) for p in pts],
                   c=colour, marker=marker, edgecolors="#fcfcfb", linewidths=1.5,
                   label=f"{label} ({n_cls})", zorder=3)
    for (x, y), members in at.items():
        ids = sorted(i for _, m in members for i in m)
        ax.annotate(", ".join(ids), (x + 2.0 * (len(members) - 1) / 2, y),
                    xytext=(6, 14) if len(ids) > 2 else (6, 4), textcoords="offset points",
                    fontsize=7, color="#0b0b0b", zorder=4)
    ax.set_xlim(-3, 103)
    ax.set_ylim(-3, 103)
    ax.set_aspect("equal")
    ax.set_xlabel("Claude's estimate: assistant share of the idea (%)")
    ax.set_ylabel("ChatGPT's estimate: assistant share of the idea (%)")
    ax.set_title(f"Assistant share of the idea, {n} ideas where the class agrees",
                 fontsize=10)
    ax.grid(color="#e6e5e0", lw=0.6)
    ax.set_axisbelow(True)
    for s in ("top", "right"):
        ax.spines[s].set_visible(False)
    ax.legend(loc="upper left", frameon=False, fontsize=8)
    note = "Dashed: equal estimates; band: within 10 points."
    if skipped:
        note += f"  Left out (NA): {', '.join(skipped)}."
    fig.text(0.01, 0.01, note, fontsize=7, color="#52514e")
    fig.tight_layout(rect=(0, 0.03, 1, 1))
    fig.savefig(out)
    fig.savefig(out.rsplit(".", 1)[0] + ".png", dpi=150)
    print(f"plotted {n} ideas in {len(groups)} points; left out (NA): {skipped}")
    for (c, x, y), ids in sorted(groups.items(), key=lambda g: (g[0][0], g[0][1], g[0][2])):
        print(f"  {c}  Claude {x:3.0f}  ChatGPT {y:3.0f}  {', '.join(ids)}")


if __name__ == "__main__":
    main(*sys.argv[1:4])
