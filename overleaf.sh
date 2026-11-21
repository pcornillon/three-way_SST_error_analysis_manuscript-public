#!/bin/zsh
# overleaf.sh — keep LATEX/ in step with the Overleaf project through Overleaf's own git
# remote. GitHub sync cannot be used: the full repo exceeds Overleaf's 7 MB limit on
# editable text, and Overleaf needs only LATEX/.
#
# Overleaf receives snapshots of LATEX/, not its history (that history is ~470 MB of old
# PDFs). Each snapshot is a commit on Overleaf whose message starts "From GitHub <sha>".
# Overleaf's own edits appear there as "Update on Overleaf." commits; `pull` applies
# everything after the last snapshot to LATEX/ and commits it as
# "LATEX/: Overleaf edits up to <overleaf-sha>", which is how `push` knows they are in.
# No local state: it works from any clone with the token in its Keychain.
#
#   ./overleaf.sh pull   bring Overleaf edits into LATEX/ (before editing the manuscript)
#   ./overleaf.sh push   send the committed LATEX/ to Overleaf (after committing)
#   ./overleaf.sh init   overwrite the Overleaf project with LATEX/, ignoring its edits (one-time)
#
# Authentication: Overleaf git token, user "git", held in the macOS Keychain.
set -e
cd "$(dirname "$0")"
url=https://git.overleaf.com/<overleaf-project-id>
git remote get-url overleaf >/dev/null 2>&1 || git remote add overleaf $url
git fetch -q overleaf main
tip=$(git rev-parse overleaf/main)
base=$(git log -1 --format=%H --grep='^From GitHub ' overleaf/main)
tree=$(git rev-parse HEAD:LATEX)
dirty() { ! git diff --quiet HEAD -- LATEX || ! git diff --cached --quiet -- LATEX; }
# Unmerged paths, or conflict markers in a tracked text file under LATEX/ (committed or not).
conflicted() {
  [[ -n $(git diff --name-only --diff-filter=U -- LATEX) ]] ||
  git grep -q -E '^(<<<<<<< |>>>>>>> )' -- 'LATEX/*.tex' 'LATEX/*.bib' 2>/dev/null ||
  grep -rqsE --include='*.tex' --include='*.bib' '^(<<<<<<< |>>>>>>> )' LATEX
}

case "$1" in
  pull)
    if [[ -z $base ]]; then echo "No snapshot on Overleaf yet: run init." >&2; exit 1; fi
    if [[ $tip == $base ]] || git diff --quiet $base $tip; then
      echo "Overleaf: no edits since the last push."; exit 0
    fi
    if git log -1 --format=%H --grep="Overleaf edits up to $tip" HEAD | grep -q .; then
      echo "Overleaf edits up to ${tip:0:12} are already in LATEX/."; exit 0
    fi
    if dirty; then echo "LATEX/ has uncommitted changes: commit them first." >&2; exit 1; fi
    # A 3-way conflict used to stop the script here under set -e with no message beyond git's
    # whitespace warnings, leaving conflict markers in LATEX/ that were then committed
    # (85f0663, LOG P862). Say so loudly and stop.
    if ! git diff --binary $base $tip | git apply --3way --directory=LATEX || conflicted; then
      echo "" >&2
      echo "CONFLICT: Overleaf's edits clash with LATEX/. Nothing was committed." >&2
      echo "Files with conflict markers:" >&2
      git diff --name-only --diff-filter=U -- LATEX | sed 's/^/  /' >&2
      echo "Resolve them (Overleaf's copy of a file: git show overleaf/main:<path under LATEX/>)," >&2
      echo "then commit with a message containing \"Overleaf edits up to $tip\" so that push accepts it." >&2
      exit 1
    fi
    git commit -q -m "LATEX/: Overleaf edits up to $tip" -- LATEX
    echo "Applied and committed Overleaf edits (${base:0:12}..${tip:0:12}); push to GitHub as usual."
    ;;
  push)
    if conflicted; then
      echo "LATEX/ contains conflict markers or unmerged files: resolve them before pushing." >&2; exit 1
    fi
    # Overleaf sometimes records a version with no content change; that needs no pull.
    if [[ -n $base && $tip != $base ]] && ! git diff --quiet $base $tip && \
       ! git log -1 --format=%H --grep="Overleaf edits up to $tip" HEAD | grep -q .; then
      echo "Overleaf has edits not yet in LATEX/: run pull first." >&2; exit 1
    fi
    dirty && echo "Note: uncommitted changes in LATEX/ are not sent (only HEAD is)."
    if [[ $(git rev-parse "$tip^{tree}") == $tree ]]; then echo "Overleaf already matches LATEX/."; exit 0; fi
    c=$(git commit-tree $tree -p $tip -m "From GitHub $(git rev-parse --short HEAD)")
    git push -q overleaf "${c}:refs/heads/main"
    echo "Pushed LATEX/ at $(git rev-parse --short HEAD) to Overleaf."
    ;;
  init)
    # Overleaf refuses force-pushes; a commit on top of its head whose tree is LATEX/
    # replaces the project's contents just the same.
    c=$(git commit-tree $tree -p $tip -m "From GitHub $(git rev-parse --short HEAD)")
    git push -q overleaf "${c}:refs/heads/main"
    echo "Overleaf project overwritten with LATEX/ at $(git rev-parse --short HEAD)."
    ;;
  *) echo "usage: $0 pull|push|init" >&2; exit 2 ;;
esac
