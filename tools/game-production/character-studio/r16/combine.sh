#!/usr/bin/env bash
set -euo pipefail
test "$(find frames -name '*.jpg'|wc -l)" -eq 4395
ffmpeg -y -v error -framerate 30 -start_number 0 -i frames/%05d.jpg -framerate 30 -start_number 1465 -i frames/%05d.jpg -framerate 30 -start_number 2930 -i frames/%05d.jpg -filter_complex "[0:v]format=rgb24,pad=427:512:0:0:0x212924[a];[1:v]format=rgb24,pad=427:512:0:0:0x212924[b];[2:v]format=rgb24[c];[a][b][c]hstack=inputs=3:shortest=1,format=yuv420p" -frames:v 1465 -c:v libx264 -preset veryfast -crf 14 -movflags +faststart R16-PvE.mp4
ffmpeg -v error -xerror -i R16-PvE.mp4 -f null -
ffprobe -v error -show_entries stream=width,height,nb_frames,r_frame_rate,duration R16-PvE.mp4
