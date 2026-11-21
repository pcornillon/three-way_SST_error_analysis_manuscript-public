#!/bin/sh
# get_iquam.sh [NPAR] - download the iQuam v2.10 monthly files for July 2002 - October 2011
# (112 files, ~17 GB) into ~/Data/three-way/iQuam_v2.10/, NPAR at a time (default 8).
#
# Each file is fetched to <name>.part, resumed after a stall (< 20 kB/s for 60 s), and renamed,
# with a <name>.ok marker, only when curl reports a complete transfer. A rerun skips files that
# have a marker and resumes the rest. Prints OK / FAILED per file and a final count; rerun until
# it says 112 of 112. D88, Task #65; issue ISSUE_ANALYSES/buoy_id_iquam/.
#
#   get_iquam.sh --one FILE    fetch one file (used internally by the parallel run)

SELF=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")
U=https://www.star.nesdis.noaa.gov/pub/socd/sst/iquam/v2.10
D="$HOME/Data/three-way/iQuam_v2.10"
mkdir -p "$D" && cd "$D" || exit 1

if [ "$1" = "--one" ]; then
    f=$2
    [ -f "$f.ok" ] && [ -f "$f" ] && { echo "OK $f (already)"; exit 0; }
    [ -f "$f" ] && mv "$f" "$f.part"          # a file from before this script: resume it
    i=0
    while [ $i -lt 40 ]; do
        curl -s -f -C - --speed-limit 20000 --speed-time 60 -o "$f.part" "$U/$f"; rc=$?
        # 0 = complete; 33 / 22 with a 416 = nothing left to fetch
        if [ $rc -eq 0 ] || [ $rc -eq 33 ]; then mv "$f.part" "$f" && touch "$f.ok"; echo "OK $f"; exit 0; fi
        i=$((i + 1)); sleep 5
    done
    echo "FAILED $f (curl $rc)"; exit 1
fi

NPAR=${1:-8}
: > list.txt
y=2002; m=7
while [ $y -lt 2011 ] || { [ $y -eq 2011 ] && [ $m -le 10 ]; }; do
    printf '%04d%02d-STAR-L2i_GHRSST-SST-iQuam-V2.10-v01.0-fv01.0.nc\n' $y $m >> list.txt
    m=$((m + 1)); [ $m -gt 12 ] && { m=1; y=$((y + 1)); }
done
xargs -P "$NPAR" -I{} sh "$SELF" --one {} < list.txt
echo "complete: $(ls *.ok 2>/dev/null | wc -l | tr -d ' ') of $(wc -l < list.txt | tr -d ' ')"
