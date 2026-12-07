#!/bin/zsh
# publish.sh — push a redacted snapshot of this repo to the public repo (D97).
#
# The public repo, three-way_SST_error_analysis_manuscript-public, receives snapshots of the
# committed tree (HEAD), never this repo's history: that history holds every MDPI-formatted
# main.pdf, and the unredacted logs. Each publish is one commit there whose message starts
# "Snapshot of <sha>". The snapshot is built by ISSUE_ANALYSES/Python/public_snapshot.py,
# which leaves out LATEX/, DOCS/journal_requirements/ and DOCS/public_release/, applies
# DOCS/public_release/redactions.csv and sections.csv, and refuses to publish if anything it
# is meant to remove is still there.
#
#   ./publish.sh          build, check and push
#   ./publish.sh --dry    build and check only; prints the folder it built in
#
# Before each publish, the session-log text added since the last one must be read for
# redactions (D97's live tension); this script cannot do that reading.
set -e
cd "$(dirname "$0")"
remote=git@github.com:pcornillon/three-way_SST_error_analysis_manuscript-public.git
[[ -z $(git status --porcelain --untracked-files=no -- . ':!SESSIONS') ]] || { echo "publish.sh: commit first (uncommitted changes outside SESSIONS/)"; exit 1; }   # untracked files ignored: the snapshot is built from HEAD (LOG P1212)
sha=$(git rev-parse --short HEAD)
work=$(mktemp -d)
python3 ISSUE_ANALYSES/Python/public_snapshot.py "$work/snap"
if [[ $1 == --dry ]]; then echo "built in $work/snap (not pushed)"; exit 0; fi
if git ls-remote "$remote" >/dev/null 2>&1 && [[ -n $(git ls-remote "$remote" refs/heads/main) ]]; then
  git clone -q --depth 1 "$remote" "$work/pub"
else
  git init -q -b main "$work/pub"; git -C "$work/pub" remote add origin "$remote"
fi
rsync -a --delete --exclude .git "$work/snap/" "$work/pub/"
git -C "$work/pub" add -A
if git -C "$work/pub" diff --cached --quiet; then echo "publish.sh: public repo already matches $sha"; exit 0; fi
git -C "$work/pub" commit -q -m "Snapshot of $sha (redacted; see README)"
git -C "$work/pub" push -q origin main
echo "published snapshot of $sha"
