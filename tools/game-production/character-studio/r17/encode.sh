#!/usr/bin/env bash
set -euo pipefail
which_set=$1
name=$2
test "$(find "$which_set" -name '*.jpg'|wc -l)" = 1465
if test "$which_set" = grid; then grep -q 'R17 DONE 11720' grid.log; else grep -q 'R17 DONE 1465' hero.log; fi
if grep -Eq 'SCRIPT ERROR|R17 MISSING|^ERROR:' "$which_set.log"; then exit 1; fi
ffmpeg -v error -y -threads 2 -framerate 30 -i "$which_set/%05d.jpg" -frames:v 1465 -an -c:v libx264 -threads 3 -preset veryfast -crf 14 -pix_fmt yuv420p -movflags +faststart "$name"
ffmpeg -v error -xerror -i "$name" -f null -
ffprobe -v error -show_entries stream=width,height,nb_frames,duration,avg_frame_rate "$name"
sha256sum "$name"
