#!/usr/bin/env bash
set -euo pipefail
name=$1
count=$2
test "$(find "$name" -name '*.jpg'|wc -l)" = "$count"
grep -q "R18 $count .*misses 0" "$name.log"
if grep -qE 'ERROR:|FAIL ' "$name.log";then exit 1; fi
ffmpeg -v error -y -threads 2 -framerate 30 -i "$name/%05d.jpg" -an -c:v libx264 -threads 3 -preset veryfast -crf 14 -pix_fmt yuv420p -movflags +faststart "$name.mp4"
ffmpeg -v error -xerror -i "$name.mp4" -f null -
sha256sum "$name.mp4"
