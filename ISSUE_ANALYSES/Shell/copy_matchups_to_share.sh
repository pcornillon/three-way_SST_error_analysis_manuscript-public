#!/bin/sh
# copy_matchups_to_share.sh - copy the laptop's pcmask source matchup files (with buoy_id, trimmed
# to the AMSR-E record) to the orbit share, keeping the share's files in <share>/pre_buoy_id/.
# Each file goes to <name>.part and is renamed when cp succeeds; then SHA-1 of both copies is
# compared. Nothing is deleted. D88, Task #65, LOG.md P740; issue ISSUE_ANALYSES/buoy_id_iquam/.
SRC="$HOME/Data/three-way/PCC-matchups_natural_pcmask"
DST="/Volumes/MODIS_L2_Orbits/AQUA/PCC-matchups_natural_pcmask"
[ -d "$DST" ] || { echo "share not mounted"; exit 1; }
mkdir -p "$DST/pre_buoy_id" || exit 1
for y in 2002 2003 2004 2005 2006 2007 2008 2009 2010 2011; do
    f=matchups_$y.parquet; t0=$(date +%s)
    if [ -f "$DST/$f" ] && [ ! -f "$DST/pre_buoy_id/$f" ]; then mv "$DST/$f" "$DST/pre_buoy_id/$f" || exit 1; fi
    cp "$SRC/$f" "$DST/$f.part" && mv "$DST/$f.part" "$DST/$f" || { echo "$f: copy FAILED"; exit 1; }
    t1=$(date +%s)
    a=$(shasum "$SRC/$f" | cut -d' ' -f1); b=$(shasum "$DST/$f" | cut -d' ' -f1)
    sz=$(stat -f %z "$SRC/$f")
    if [ "$a" = "$b" ]; then r=identical; else r=DIFFERENT; fi
    echo "$f: $sz bytes, copy $((t1 - t0)) s ($(( sz / 1000000 / (t1 - t0 + 1) )) MB/s), sha1 $r ($a)"
    [ "$r" = identical ] || exit 1
done
echo "done: $(date -u '+%Y-%m-%d %H:%M UTC')"
