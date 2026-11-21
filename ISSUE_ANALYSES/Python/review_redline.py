"""Build a red-line LaTeX document of proposed manuscript edits, paragraph by paragraph.

Usage:  python3 ISSUE_ANALYSES/Python/review_redline.py
Writes  DOCS/round2_D_items/round2_D_items.tex (build it there with pdflatex, twice).

Each entry names a section file and the source lines of one paragraph. The paragraph's
*live* text (everything before the first unescaped %) is read from the file as it now
stands, so the document always shows the current manuscript, and each proposed change is
given as (old, new, tag): `old` must occur exactly once in that paragraph; it is shown
struck through in red, `new` in blue, and `tag` (the review item) as a superscript.
Written for LOG P877 (Peter, 2026-11-11: show proposed replacements in whole paragraphs,
with the changes in colour).
"""
import re, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
SEC = ROOT / 'LATEX' / 'sections'
OUT = ROOT / 'DOCS' / 'round2_D_items' / 'round2_D_items.tex'


def live(path, lines):
    L = (SEC / path).read_text().split('\n')
    parts = []
    for n in lines:
        raw = L[n - 1]
        txt = re.split(r'(?<!\\)%', raw)[0]
        # as TeX reads it: leading spaces skipped; a comment eats the end of line, but a
        # space before the % is kept; an uncommented end of line is a space
        parts.append(txt.lstrip() if len(txt) < len(raw) else txt.strip() + ' ')
    return re.sub(r'\s+', ' ', ''.join(parts)).strip()


def redline(text, changes):
    for old, new, tag in changes:
        assert text.count(old) == 1, (tag, old[:60], text.count(old))
        mark = (r'\del{%s}' % old if old else '') + (r'\add{%s}' % new if new else '') + r'\tagD{%s}' % tag
        text = text.replace(old, '\x00%d\x00' % len(mark), 1).replace('\x00%d\x00' % len(mark), mark, 1)
    return text


ITEMS = []  # (heading, note, file, lines, changes)
def item(heading, note, path=None, lines=None, changes=()):
    q = lambda s: s.replace("\\'", "'")   # r'...\'...' keeps the backslash
    ITEMS.append((q(heading), q(note), path, lines, [(q(o), q(n), t) for o, n, t in changes]))


# D36 applied at LOG P883 (Peter's caption point 3).
# Items decided at LOG P879 (D9, D11-D13, D15, D16, D18, D19, D21, D22, D24-D28, D38) removed;
# their text is in git history (commit 019d96b).

# All D items decided by LOG P886 (D30, D31, D33, D34 applied; D37 no change); their entries are in
# git history (commit a003ea4).


PRE = r'''\documentclass[11pt]{article}
\usepackage[margin=2.2cm]{geometry}
\usepackage[T1]{fontenc}
\usepackage{amsmath,amssymb,gensymb,textcomp,siunitx,xcolor,parskip}
\usepackage[normalem]{ulem}
\usepackage{fvextra,newunicodechar}
\fvset{breaklines=true,fontsize=\small,frame=single,framesep=2mm,rulecolor=\color{gray!60},formatcom=\color{black!85}}
\newunicodechar{§}{\S}\newunicodechar{°}{\textdegree}\newunicodechar{²}{\textsuperscript{2}}
\newunicodechar{·}{\textperiodcentered}\newunicodechar{×}{\texttimes}\newunicodechar{δ}{\ensuremath{\delta}}
\newunicodechar{ε}{\ensuremath{\epsilon}}\newunicodechar{σ}{\ensuremath{\sigma}}\newunicodechar{–}{\textendash}
\newunicodechar{…}{\ldots}\newunicodechar{→}{\ensuremath{\rightarrow}}\newunicodechar{−}{\ensuremath{-}}
\newunicodechar{≈}{\ensuremath{\approx}}\newunicodechar{≠}{\ensuremath{\neq}}\newunicodechar{—}{\textemdash}
\newunicodechar{}{\ensuremath{\hat{\sigma}}}
\usepackage{xr}
\externaldocument{../../LATEX/main}
\newcommand{\ac}[1]{\textup{#1}}\newcommand{\acs}[1]{\textup{#1}}\newcommand{\acp}[1]{\textup{#1}s}
\newcommand{\aic}[1]{}\renewcommand{\caption}[1]{\textit{Caption:} #1}
\newcommand{\citet}[1]{\textsf{[#1]}}\newcommand{\citep}[1]{\textsf{[#1]}}
\newcommand{\citealt}[1]{\textsf{[#1]}}\newcommand{\citeauthor}[1]{\textsf{[#1]}}
\newcommand{\amsre}{\ac{AMSR-E}}\newcommand{\modis}{\ac{MODIS}}\newcommand{\sst}{\ac{SST}}
\newcommand{\Ltwo}{\ac{L2}}\newcommand{\Lthree}{\ac{L3}}\newcommand{\sixghz}{$6.93\,{\rm GHz}$}
\newcommand{\del}[1]{{\color{red}\sout{#1}}}
\newcommand{\add}[1]{{\color{blue}#1}}
\newcommand{\query}[1]{{\color{orange}#1}}
\newcommand{\tagD}[1]{\textsuperscript{\,\textcolor{teal}{\textbf{[#1]}}}}
\begin{document}
\section*{Round 2, remaining D items: each paragraph as it would read}
Generated from the section files as they stand (\texttt{ISSUE\_ANALYSES/Python/review\_redline.py}, \texttt{LOG.md} P877).
\del{Struck red} is removed, \add{blue} is added, \query{orange} is a question, and the \textcolor{teal}{\textbf{[tag]}} after each change names the review item.
Each item opens with the reviewer's original entry, verbatim from \texttt{DOCS/manuscript\_review\_2026-11-10.md} (in the box), followed by my note in grey on what I checked, and then the paragraph. Citations appear as their bibliography keys; section, figure and equation numbers are the manuscript's.
Already settled and not shown: D1--D38, with D20 going with the Conclusions (S6). No D items remain open (\texttt{LOG.md} P886).
'''

REVIEW = ROOT / 'DOCS' / 'manuscript_review_2026-11-10.md'


def report(d):
    """The reviewer's entry for item d, verbatim from the review file."""
    m = re.search(r'^### %s · .*?(?=^#{3,4} |\Z)' % d, REVIEW.read_text(), re.S | re.M)
    assert m, d
    return m.group(0).rstrip().replace('σ\u0302', '\uE000')


def main():
    out = [PRE]
    shown = set()
    for heading, note, path, lines, changes in ITEMS:
        out.append(r'\subsection*{%s}' % heading)
        for d in re.findall(r'D\d+', heading):
            if d not in shown:
                shown.add(d)
                out.append('\\begin{Verbatim}\n%s\n\\end{Verbatim}' % report(d))
        out.append(r'{\small\color{gray!70!black}\textbf{My note.} %s}' % note)
        if path:
            out.append(r'\begin{quote}%s\end{quote}' % redline(live(path, lines), changes))
    out.append(r'\end{document}')
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text('\n\n'.join(out) + '\n')
    print('wrote', OUT)

if __name__ == '__main__':
    main()
