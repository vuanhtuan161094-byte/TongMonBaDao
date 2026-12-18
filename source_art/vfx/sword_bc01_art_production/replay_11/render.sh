#!/usr/bin/env bash
set -euo pipefail
mkdir -p capture ../out
job="$1"
godot --headless -- "$@" >"capture/$job.log" 2>&1
cat "capture/$job.log"
if grep -qE 'ERROR|WARNING' "capture/$job.log"; then exit 1; fi
rate=60
case "$job" in
 trial|crowd) rate=30 ;;
 inspect|check|bench) exit 0 ;;
 views|stills|peaks)
 mkdir -p "../out/$job"
 ./cpu capture/maps.bin "capture/$job.bin" | ffmpeg -loglevel error -y -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 30 -i - -q:v 1 "../out/$job/%02d.jpg"
 exit 0 ;;
esac
./cpu capture/maps.bin "capture/$job.bin" | ffmpeg -v error -y -f rawvideo -pix_fmt rgb24 -s 1280x720 -r "$rate" -i - -threads 2 -pix_fmt yuv420p -c:v libx264 -preset veryfast -crf 15 -movflags +faststart "../out/$job.mp4"
