"""Generate the AI-contribution appendix and the marker placement list (Task #47, D73).

Reads DOCS/genai_contribution_attribution.md (splits, prompts) and rewrites the placement list
and the appendix in DOCS/ai_contribution_markers.md, between the markers
<!-- GENERATED:BEGIN --> and <!-- GENERATED:END -->. The descriptions and anchors below are
the hand-written part; edit them here, not in the output.

Run from the repo root:  python3 ISSUE_ANALYSES/Python/ai_appendix.py
"""
import re

TABLE = 'DOCS/genai_contribution_attribution.md'
OUT = 'DOCS/ai_contribution_markers.md'

# marker: (section label, file, anchor -- the end of the sentence the marker follows,
#          unique in its file as of 2026-10-14, title, description)
M = {
 'i1': ('sec:datasets_modis', '05_datasets.tex',
        r'regridded to the \ac{L2eqa} grid by natural-neighbour interpolation.',
        r'Natural-neighbour regridding of {\amsre}',
        r"P.C. raised the regridding question and showed that the matchups had used nearest-neighbour values. The assistant found that two processing paths were inconsistent, found a longitude defect in the {\amsre} regridding, showed that natural-neighbour interpolation screens out poor {\amsre} retrievals, and rebuilt the matchups with the natural-neighbour field."),
 'i2': ('sec:methodology_dt3x3', '06_methodology.tex',
        r'in-situ measurement and a footprint-averaged satellite retrieval.',
        r'Stratification by $\Delta T_{3\times 3}$',
        r"P.C. proposed stratifying by $\Delta T_{3\times 3}$, set its aim and wrote the correction formula. The assistant added the lower-bound caveat, identified the 0.005\,$^{\circ}$C quantization of the field, set the clipping convention, and wrote and ran the analysis."),
 'i3': ('sec:results_global', '07_results.tex',
        r'wind speed from a daytime effect concentrated at southern latitudes.',
        r'The comparison with \citet{tsamalis2022clarifications} confounds wind speed with latitude',
        r"P.C. concluded that the two analyses differ in how wind speed is controlled. The assistant identified, from that paper's own figure, that the common 10\,m\,s$^{-1}$ threshold shifts the mean latitude of the night-time collocations, so that test cannot separate wind speed from latitude, and wrote the passage."),
 'i4': ('sec:results_global', '07_results.tex',
        r'than $0.001$\,$^{\circ}$C and $\sigma_{\textrm{buoy}}$ not at all.',
        r'Across-track structure: antisymmetric in {\amsre}$-$buoy, symmetric in {\modis}$-$buoy',
        r"P.C. asked for the orbit-position maps. The assistant proposed separating the left--right antisymmetric from the symmetric across-track structure, found the former in {\amsre}$-$buoy and the latter in {\modis}$-$buoy, and tested the effect on $\sigma$; the first scripts were run by P.C."),
 'i5': ('sec:results_global', '07_results.tex',
        r'those in which {\modis} is, and none of those in which the buoy is.',
        r'Attribution of outliers to the odd observation out',
        r"P.C. proposed a gradient hypothesis for the anomalous matchups. The assistant devised the attribution of each to the observation whose two differences are both large, which shows that the iterative clip removes satellite tails and no buoy tails."),
 'i6': ('sec:results_global', '07_results.tex',
        r'The spread arises instead from amplification.',
        r'The estimator comparison corrected; amplification in $\sigma_{\textrm{buoy}}$',
        r"P.C. brought outside criticism and the ratio framing. The assistant found that the estimators had been compared on populations before and after the clip, identified amplification as the source of the spread in $\sigma_{\textrm{buoy}}$, ran the diagnostics and wrote the paragraph."),
 'i7': ('sec:results_bounds', '07_results.tex',
        r'satellite variances inflates the third by exactly the same amount.',
        r'An upper bound from a non-negative buoy variance',
        r"The assistant proposed, unprompted, bounding the satellite $\sigma$ from above by requiring a non-negative buoy variance (D21); P.C. added the simpler derivation from $\sigma(A-B)$ (D28)."),
 'i8': ('sec:results_wind', '07_results.tex',
        r'that is, before the diurnal-warming exclusion is applied.',
        r'Bias against wind speed shown before the cut',
        r"The assistant found that the published bias-against-wind figure had been drawn after the wind-speed cut it was meant to justify, and redrew it before the cut; P.C. agreed."),
 'i9': ('sec:results_wind', '07_results.tex',
         r'computed separately on the ascending (daytime) and descending (night-time) branches.',
         r'$\sigma_{\scriptsize\amsre}$ against wind speed, day and night matched',
         r"Through P.C.'s questions and objections at each step, the assistant found a selection effect introduced by the 6\,m\,s$^{-1}$ cut and built the wind-matched day/night test."),
 'i10': ('sec:results_cloud', '07_results.tex',
         r'{\modis} neighbourhood (Section~\ref{sec:methodology_cloud}).',
         r'Cloud-edge proximity and $\sigma_{\scriptsize\modis}$',
         r"The idea is the authors' and predates the record. The assistant found that the published figure could not be reproduced by the method the text describes, and adopted a clip applied within each bin (D67, D70), which changed the values reported from 0.27 to 0.37\,$^{\circ}$C."),
 'i11': ('sec:results_spatial', '07_results.tex',
         r'cell averages some 80 1\,km pixels.',
         r'Across-track $\sigma$ for three {\modis} fields',
         r"P.C. posed the questions and framed what is new. The assistant showed that the scale mismatch shifts all three $\sigma$, checked for cloud contamination, and made the figures."),
 'i12': ('sec:results_spatial', '07_results.tex',
         r'observed difference variance $\mathrm{Var}(A-M)$.',
         r'$\sigma_{\scriptsize\amsre}^{2}+\sigma_{\scriptsize\modis}^{2}=\mathrm{Var}(A-M)$',
         r"P.C. asked for the scatter of $\sigma_{\scriptsize\amsre}$ against $\sigma_{\scriptsize\modis}$. The assistant derived the identity unprompted, showed that it forces much of the anti-correlation across strata, and built the plot with the constraint removed."),
 'i13': ('sec:discussion', '08_discussion.tex',
         r'Three quantities should be kept distinct.',
         r'Sampling precision, the bracket and variation kept distinct',
         r"P.C. doubted the bootstrap intervals. The assistant's simulation showed that the bootstrap is honest for what it measures, and the assistant framed the distinction between sampling precision, the bracket from correlated errors, and variation across strata."),
 'i14': ('sec:discussion', '08_discussion.tex',
         r'cannot generate the pattern described here.',
         r'Correlated satellite errors move both satellite $\sigma$ together',
         r"In reply to P.C.'s suggestion that atmospheric errors correlate the two satellite retrievals, the assistant showed that such a correlation lowers both satellite $\sigma$ together and so cannot produce opposite movements."),
 'p1': ('sec:datasets_insitu', '05_datasets.tex',
        r'for ships, depth ambiguity and shore proximity for coastal moorings).',
        r'Ships and coastal moorings excluded',
        r"The idea is the authors' and predates the record. The published standard deviations justifying the exclusion could not be traced; the assistant recomputed them (D69)."),
 'p2': ('sec:methodology_3way', '06_methodology.tex',
        r'and we write its variance $\sigma_{\delta}^{2}$.',
        r'Covariance and representativeness terms in the error model',
        r"P.C. proposed keeping the covariance terms (D38) and the representativeness term $\delta_j$ in the equations; the assistant placed them and carried the consequences through the text."),
 'p3': ('sec:methodology_correlated', '06_methodology.tex',
        r'and not on their absolute scale.',
        r'Correlated-error Monte Carlo',
        r"The experiment is the authors' and predates the record. The assistant derived that the fractional biases depend only on the ratios of the input $\sigma$, merged the two passages describing the experiment, and placed the literature."),
 'p4': ('sec:methodology_stratify', '06_methodology.tex',
        r'scan position and the vertical axis is position within the orbit.',
        r'The two-panel orbit-position figure',
        r"P.C. designed the figure; the assistant set the count floor and colour range and regenerated it."),
 'p5': ('sec:methodology_stratify', '06_methodology.tex',
        r'into the six regions of Table~\ref{tab:strata}.',
        r'Six regions and four seasons',
        r"P.C. designed the regions. The assistant defined the seasons, checked the regions' homogeneity, pooled the years, set the 200-matchup threshold, and wrote and ran the code."),
 'p6': ('sec:methodology_stratify', '06_methodology.tex',
        r'would count July to October ten times and the other months nine.',
        r'A study period of whole seasons',
        r"P.C. proposed restricting the record to whole seasons; the assistant measured the effect (at most 0.004\,$^{\circ}$C) and reran every table and figure."),
 'p7': ('sec:results_bounds', '07_results.tex',
        r'in-situ measurement and a footprint-averaged satellite retrieval.',
        r'Representativeness in $\sigma_{\textrm{buoy}}$',
        r"The idea is the authors' and predates the record. The assistant added a measurement from the matchups in which the buoy is the odd one out (D46), tied the term to $\sigma_{\delta}^{2}$, and gave it its own paragraph."),
 'p8': ('sec:discussion', '08_discussion.tex',
        r'in that difference is amplified where the reference {\sst} is large.',
        r'The reference-{\sst} mechanism for {\modis} in the tropics',
        r"P.C. proposed the mechanism; the assistant checked it against the stratified values and corrected the algebra (the coefficient multiplies $T_{11}-T_{12}$, not $T_{11}$)."),
 'p9': ('sec:discussion', '08_discussion.tex',
        r'is larger in local winter than in local summer.',
        r'$\sigma_{\scriptsize\amsre}$ larger at high latitude and in winter',
        r"P.C.'s observation; the assistant checked it region by region and drafted the text."),
}
REGEN_ROW = 'All numbers regenerated in MATLAB, natural-neighbour'


def table():
    s = open(TABLE).read()
    out = {}
    for r in re.findall(r'<tr style="background:transparent;">(.*?)</tr>', s, re.S):
        t = [re.sub('<[^>]+>', '', x).strip() for x in re.findall(r'<td[^>]*>(.*?)</td>', r, re.S)]
        out[t[2] if t[2][0] in 'ip' else t[0]] = t
    return out


def tex_prompts(cell):
    main, _, miss = cell.partition('; no LOG row:')
    out = main.strip().replace('–', '--')
    if miss.strip():
        out += '; by session: ' + ', '.join(x.strip().replace('_', r'\_') for x in miss.split(','))
    return out


def main():
    T = table()
    # i2 and i12 (R6) removed 2026-10-20 (D76); the rest renumbered i1-i14.
    keys = [f'i{n}' for n in range(1, 15)] + [f'p{n}' for n in range(1, 10)]
    for k in keys:
        f, anchor = M[k][1], M[k][2]
        n = open('LATEX/sections/' + f).read().count(anchor)
        if n != 1:
            print(f'WARNING {k}: anchor found {n} times in {f}')
    place = ['Marker  File                Insert \\aic{<marker>} immediately after this text']
    place += [f'{k:<7} {M[k][1]:<19} {M[k][2]}' for k in keys]
    items = []
    for k in keys:
        t = T[k]
        ih, ic = t[3].split('/')
        wh, wc = t[4].split('/')
        items.append(f"  \\item[\\aicentry{{{k}}}] \\textbf{{{M[k][3]}}} "
                     f"(Section~\\ref{{{M[k][0]}}}). Idea {ih}/{ic}; work {wh}/{wc}. "
                     f"{M[k][4]} Prompts: {tex_prompts(t[6])}.")
    appendix = (r"""\section{Contributions of generative AI}\label{sec:app_ai}

This study was carried out with the assistance of Claude (Anthropic), a
generative-AI model used through the Claude Code command-line tool with access
to the project's files, code and data. Every working session from 21 July 2026
onward was logged: each prompt is recorded verbatim with the assistant's
response, together with a numbered log of decisions (D\textit{n}) and a one-line
index of prompts. These records are public at
\url{https://github.com/pcornillon/three-way_SST_error_analysis_manuscript};
prompt numbers below (P\textit{n}) are the running numbers of its
\texttt{LOG.md}, and prompts not indexed there are given by session and number.
The record covers the work of P.C. with the assistant from that date. It does
not cover the work done before it --- the original analysis pipeline and first
draft, by A.M. --- nor work done outside these sessions; contributions there
cannot be apportioned from the record and are not marked.

% DRAFT -- Peter's wording (D73): must say drafting, not grammar only.
\textbf{Writing.} The assistant drafted much of the text added or rewritten
after 21 July 2026 and edited much of the rest, under the authors' direction;
the authors reviewed and revised all of it. This is not marked in the text.

\textbf{Processing throughout.} Every number, table and figure in this paper
was regenerated by the assistant in MATLAB from the matchup files, under the
authors' direction, replacing the values of the original analysis (prompts """
                + tex_prompts(T[REGEN_ROW][6]) + r"""). This is not marked in the text.

\textbf{Marked contributions.} The superscripts i\textit{n} (ideas) and
p\textit{n} (processing) mark the points at which the assistant's contribution
went beyond this; each is placed where the idea is first developed. For each,
the entry gives two estimated shares, authors/assistant: of the idea, and of the
work (analysis, drafting and revision together). They are judgements made from
the record, rounded to 5\%, not measurements.

\begin{description}
""" + '\n'.join(items) + '\n\\end{description}\n')
    gen = ('<!-- GENERATED:BEGIN by ISSUE_ANALYSES/Python/ai_appendix.py -->\n'
           '**Placement list.** Anchors were taken from the source on 2026-10-14; search for the '
           'text, then insert the marker directly after it.\n\n```\n' + '\n'.join(place) +
           '\n```\n\n## 2. The appendix\n\nA new appendix section in its own file — suggested '
           '`LATEX/sections/14_appendix_ai.tex`, `\\input` after Appendix A in `main.tex`. Not '
           'compiled. Paste the lines between the two rows of dots.\n\n....................\n```\n'
           + appendix + '```\n....................\n<!-- GENERATED:END -->\n')
    s = open(OUT).read()
    s = re.sub(r'<!-- GENERATED:BEGIN.*?<!-- GENERATED:END -->\n', lambda m: gen, s, flags=re.S)
    open(OUT, 'w').write(s)
    print(f'wrote {OUT}: {len(items)} entries')


if __name__ == '__main__':
    main()
